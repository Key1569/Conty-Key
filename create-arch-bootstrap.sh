#!/usr/bin/env bash

# Dependencies: curl tar gzip grep coreutils zstd sed
# Root rights are required
source settings.sh

check_command_available() {
	for cmd in "$@"; do
		if ! command -v "$cmd" >&-; then
			echo "$cmd is required!"
			exit 1
		fi
	done
}
check_command_available curl gzip grep sha256sum tar zstd sed

if [ $EUID != 0 ]; then
	echo "Root rights are required!"
	exit 1
fi

script_dir="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
bootstrap="${script_dir}"/root.x86_64

mount_chroot () {
	mount -o bind "${bootstrap}" "${bootstrap}"
	mount -t proc /proc "${bootstrap}"/proc
	mount -t sysfs sys "${bootstrap}"/sys
	mount -o bind /dev "${bootstrap}"/dev
	mount -o bind /dev/pts "${bootstrap}"/dev/pts
	mount -o bind /dev/shm "${bootstrap}"/dev/shm

	rm -f "${bootstrap}"/etc/resolv.conf
	cp /etc/resolv.conf "${bootstrap}"/etc/resolv.conf
	cp "${script_dir}"/settings.sh "${bootstrap}"/conty_settings.sh

	mkdir -p "${bootstrap}"/run/shm
}

unmount_chroot () {
	umount -l "${bootstrap}"
	for fs in proc sys dev/pts dev/shm dev; do
		umount "${bootstrap}"/"${fs}"
	done
}

run_in_chroot () {
	if [ -n "${CHROOT_AUR}" ]; then
		chroot --userspec=aur:aur "${bootstrap}" /usr/bin/env LANG=en_US.UTF-8 TERM=xterm PATH="/bin:/sbin:/usr/bin:/usr/sbin" "$@"
	else
		chroot "${bootstrap}" /usr/bin/env LANG=en_US.UTF-8 TERM=xterm PATH="/bin:/sbin:/usr/bin:/usr/sbin" "$@"
	fi
}

install_packages () {
	source /conty_settings.sh
	echo "Checking if packages are present in the repos, please wait..."

	declare -a bad_pkglist
	mapfile -t bad_pkglist < <(comm -23 \
									<(printf '%s\n' "${PACKAGES[@]}" | sort -u) \
									<(pacman -Slq | sort -u))
	if [ "${#bad_pkglist[@]}" -gt 0 ]; then
		echo "These packages are not available in arch repositories: " "${bad_pkglist[@]}"
		exit 1
	fi

	for i in {1..10}; do
		if pacman --noconfirm --needed -S "${PACKAGES[@]}" || [ "$?" -gt 127 ]; then
			break
		fi
	done

}

install_aur_packages () {
	cd /home/aur

	echo "Checking if packages are present in the AUR, please wait..."
	for p in ${aur_pkgs}; do
		if ! paru --clonedir /home/aur -a -G "${p}" &>/dev/null; then
			bad_aur_pkglist="${bad_aur_pkglist} ${p}"
		else
			good_aur_pkglist="${good_aur_pkglist} ${p}"
		fi
	done

	if [ -n "${bad_aur_pkglist}" ]; then
		echo ${bad_aur_pkglist} > /home/aur/bad_aur_pkglist.txt
	fi

	for i in {1..10}; do
		if paru --noconfirm --sync --removemake --skipreview --useask --clonedir /home/aur --builddir /home/aur -a ${good_aur_pkglist}; then
			break
		fi
	done
}

generate_pkg_licenses_file () {
	pacman -Qi | grep -E '^Name|Licenses' |  cut -d ":" -f 2 | paste -d ' ' - - > /pkglicenses.txt
}

generate_localegen () {
	printf '%s\n' "${LOCALES[@]}" > locale.gen
}

generate_mirrorlist () {
	printf '%s\n' "$MIRRORLIST" > mirrorlist
}

unset proxy
if [ -n "${DOWNLOAD_PROXY}" ]; then
	proxy=(-x "${DOWNLOAD_PROXY}")

	export http_proxy="${DOWNLOAD_PROXY}"
	export https_proxy="${DOWNLOAD_PROXY}"
	export HTTP_PROXY="${DOWNLOAD_PROXY}"
	export HTTPS_PROXY="${DOWNLOAD_PROXY}"
fi

cd "${script_dir}" || exit 1

if [ ! -f sha256sums.txt ] || [ ! -f archlinux-bootstrap-x86_64.tar.zst ]; then
	curl ${proxy[@]} -#LO "$BOOTSTRAP_SHA256SUM_FILE_URL" || (echo "Failed to download sha256sums.txt file"; exit 1)

	grep archlinux-bootstrap-x86_64.tar.zst sha256sums.txt > _
	mv -f _ sha256sums.txt

	for link in "${BOOTSTRAP_DOWNLOAD_URLS[@]}"; do
		echo "Downloading Arch Linux bootstrap from $link"
		curl ${proxy[@]} -#LO "$link"

		echo "Verifying the integrity of the bootstrap"
		if sha256sum -c sha256sums.txt &>/dev/null; then
			bootstrap_is_good=1
			break
		fi
		echo "Download failed, trying again with different mirror"
	done

	if [ -z "${bootstrap_is_good}" ]; then
		echo "Bootstrap download failed or its checksum is incorrect"
		rm -f archlinux-bootstrap-x86_64.tar.zst sha256sums.txt
		exit 1
	fi
fi

# Unmount first just in case
unmount_chroot

rm -rf "${bootstrap}"
zstd -dc archlinux-bootstrap-x86_64.tar.zst | tar -xf -

mount_chroot

generate_localegen

if command -v reflector 1>/dev/null; then
	echo "Generating mirrorlist..."
	reflector --connection-timeout 10 --download-timeout 10 --protocol https --score 10 --sort rate --save mirrorlist
	reflector_used=1
else
	generate_mirrorlist
fi

rm "${bootstrap}"/etc/locale.gen
mv locale.gen "${bootstrap}"/etc/locale.gen

if [ ! -f mirrorlist ]; then
	generate_mirrorlist
	reflector_used=0
fi

if [ -f mirrorlist ]; then
	rm "${bootstrap}"/etc/pacman.d/mirrorlist
	mv mirrorlist "${bootstrap}"/etc/pacman.d/mirrorlist
fi

#if [ -n "${DOWNLOAD_PROXY}" ]; then
#	sed "s,#XferCommand = /usr/bin/curl -L -C - -f -o %o %u,XferCommand = /usr/bin/curl ${proxy[0]} ${proxy[1]} -L -C - -f -o %o %u," "${bootstrap}"/etc/pacman.conf > _
#	mv -f _ "${bootstrap}"/etc/pacman.conf
#fi

sed 's/#DisableSandboxSyscalls/#DisableSandboxSyscalls\nDisableSandbox/' "${bootstrap}"/etc/pacman.conf > _
mv -f _ "${bootstrap}"/etc/pacman.conf

{
	echo
	echo "[multilib]"
	echo "Include = /etc/pacman.d/mirrorlist"
} >> "${bootstrap}"/etc/pacman.conf

run_in_chroot pacman-key --init
run_in_chroot pacman-key --populate archlinux

# Add Chaotic-AUR repo
if ! run_in_chroot pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com; then
	chaotic_keyring_extract_dir="${bootstrap}/tmp/chaotic-keyring"
	mkdir -p "${chaotic_keyring_extract_dir}"
	curl -L --retry 3 -o "${chaotic_keyring_extract_dir}/chaotic-keyring.pkg.tar.zst" "https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst"
	tar -xf "${chaotic_keyring_extract_dir}/chaotic-keyring.pkg.tar.zst" -C "${chaotic_keyring_extract_dir}"
	run_in_chroot pacman-key --add /tmp/chaotic-keyring/usr/share/pacman/keyrings/chaotic.gpg
	rm -rf "${chaotic_keyring_extract_dir}"
fi

run_in_chroot pacman-key --lsign-key 3056513887B78AEB

if ! run_in_chroot pacman --noconfirm -U \
	 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst' \
	 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst'; then
	echo "Seems like Chaotic-AUR keyring or mirrorlist is currently unavailable"
	echo "Please try again later"
	exit 1
fi

{
	echo
	echo "[chaotic-aur]"
	echo "Include = /etc/pacman.d/chaotic-mirrorlist"
} >> "${bootstrap}"/etc/pacman.conf

# Do not install unneeded files (man pages and Nvidia firmwares)
sed 's/#NoExtract   =/NoExtract   = usr\/lib\/firmware\/nvidia\/\* usr\/share\/man\/\*/' "${bootstrap}"/etc/pacman.conf > _
mv -f _ "${bootstrap}"/etc/pacman.conf

run_in_chroot pacman -Sy archlinux-keyring --noconfirm
run_in_chroot pacman -Su --noconfirm

if [ -n "$ENABLE_ALHP_REPO" ]; then
	run_in_chroot pacman --noconfirm --needed -S alhp-keyring alhp-mirrorlist
	sed "s/#\[multilib\]/#/" "${bootstrap}"/etc/pacman.conf > _
	mv -f _ "${bootstrap}"/etc/pacman.conf
	sed "s/\[core\]/\[core-x86-64-v${ALHP_FEATURE_LEVEL}\]\nInclude = \/etc\/pacman.d\/alhp-mirrorlist\n\n\[extra-x86-64-v${ALHP_FEATURE_LEVEL}\]\nInclude = \/etc\/pacman.d\/alhp-mirrorlist\n\n\[core\]/" "${bootstrap}"/etc/pacman.conf > _
	mv -f _ "${bootstrap}"/etc/pacman.conf
	sed "s/\[multilib\]/\[multilib-x86-64-v${ALHP_FEATURE_LEVEL}\]\nInclude = \/etc\/pacman.d\/alhp-mirrorlist\n\n\[multilib\]/" "${bootstrap}"/etc/pacman.conf > _
	mv -f _ "${bootstrap}"/etc/pacman.conf
	run_in_chroot pacman -Syu --noconfirm
fi

date -u +"%d-%m-%Y %H:%M (DMY UTC)" > "${bootstrap}"/version

# These packages are required for the self-update feature to work properly
run_in_chroot pacman --noconfirm --needed -S base reflector squashfs-tools fakeroot

# Regenerate the mirrorlist with reflector if reflector was not used before
if [ -z "${reflector_used}" ]; then
	echo "Generating mirrorlist..."
	run_in_chroot reflector --connection-timeout 10 --download-timeout 10 --protocol https --score 10 --sort rate --save /etc/pacman.d/mirrorlist
 	run_in_chroot pacman -Syu --noconfirm
fi

export -f install_packages
if ! run_in_chroot bash -c install_packages; then
	unmount_chroot
	exit 1
fi

if [ "${#AUR_PACKAGES[@]}" -ne 0 ]; then
	run_in_chroot pacman --noconfirm --needed -S base-devel paru
	run_in_chroot useradd -m -G wheel aur
	echo "%wheel ALL=(ALL:ALL) NOPASSWD: ALL" >> "${bootstrap}"/etc/sudoers

	for p in "${AUR_PACKAGES[@]}"; do
		aur_pkgs="${aur_pkgs} aur/${p}"
	done
	export aur_pkgs

	export -f install_aur_packages
	CHROOT_AUR=1 HOME=/home/aur run_in_chroot bash -c install_aur_packages
	mv "${bootstrap}"/home/aur/bad_aur_pkglist.txt "${bootstrap}"/opt
	rm -rf "${bootstrap}"/home/aur
fi

run_in_chroot pacman -Rdd --noconfirm linux mkinitcpio mkinitcpio-busybox

run_in_chroot locale-gen

echo "Generating package info, please wait..."

# Generate a list of installed packages
run_in_chroot pacman -Q > "${bootstrap}"/pkglist.x86_64.txt

# Generate a list of licenses of installed packages
export -f generate_pkg_licenses_file
run_in_chroot bash -c generate_pkg_licenses_file

sed 's/DownloadUser = alpm/#DownloadUser = alpm/' "${bootstrap}"/etc/pacman.conf > _
mv -f _ "${bootstrap}"/etc/pacman.conf


unmount_chroot

# Clear pacman package cache
rm -f "${bootstrap}"/var/cache/pacman/pkg/*

# Install Kron4ek's Wine Staging-TkG WoW64 portable build as the system Wine.
WINE_VERSION="12.0-rc2"
WINE_ARCHIVE="wine-${WINE_VERSION}-staging-tkg-amd64-wow64"
WINE_TARBALL="${WINE_ARCHIVE}.tar.xz"
WINE_RELEASE_URL="https://github.com/Kron4ek/Wine-Builds/releases/download/${WINE_VERSION}/${WINE_TARBALL}"
WINE_SHA256="8d51dd93311d1c4cac463e6ea46ed7438335653db4e577ad98fcabf53da096b1"
WINE_TMP_DIR="${bootstrap}/tmp/wine-tkg-download"
WINE_INSTALL_DIR="${bootstrap}/opt/wine-tkg-staging-wow64"
mkdir -p "${WINE_TMP_DIR}" "${WINE_INSTALL_DIR}"
echo "Downloading Kron4ek Wine Staging-TkG ${WINE_VERSION} WoW64..."
if ! curl -fL --retry 3 -o "${WINE_TMP_DIR}/${WINE_TARBALL}" "${WINE_RELEASE_URL}"; then
	echo "ERROR: Wine Staging-TkG ${WINE_VERSION} portable download failed."
	exit 1
fi
if ! printf '%s  %s\n' "${WINE_SHA256}" "${WINE_TMP_DIR}/${WINE_TARBALL}" | sha256sum -c -; then
	echo "ERROR: Wine Staging-TkG ${WINE_VERSION} checksum verification failed."
	exit 1
fi
if ! tar -tf "${WINE_TMP_DIR}/${WINE_TARBALL}" > "${WINE_TMP_DIR}/archive-files.txt"; then
	echo "ERROR: Wine Staging-TkG ${WINE_VERSION} archive is corrupt."
	exit 1
fi
for wine_archive_entry in \
	"${WINE_ARCHIVE}/bin/wine" \
	"${WINE_ARCHIVE}/bin/winecfg" \
	"${WINE_ARCHIVE}/bin/wineserver" \
	"${WINE_ARCHIVE}/share/applications/wine.desktop" \
	"${WINE_ARCHIVE}/lib/wine/i386-windows/" \
	"${WINE_ARCHIVE}/lib/wine/x86_64-windows/" \
	"${WINE_ARCHIVE}/lib/wine/x86_64-unix/"; do
	if ! grep -Fxq "${wine_archive_entry}" "${WINE_TMP_DIR}/archive-files.txt"; then
		echo "ERROR: Wine Staging-TkG archive is missing ${wine_archive_entry}."
		exit 1
	fi
done
if grep -q "^${WINE_ARCHIVE}/lib/wine/i386-unix/" "${WINE_TMP_DIR}/archive-files.txt"; then
	echo "ERROR: Wine Staging-TkG WoW64 archive unexpectedly includes i386-unix."
	exit 1
fi
if ! tar -xf "${WINE_TMP_DIR}/${WINE_TARBALL}" \
	-C "${WINE_INSTALL_DIR}" --strip-components=1; then
	echo "ERROR: Could not extract Wine Staging-TkG into /opt/wine-tkg-staging-wow64."
	exit 1
fi

# Expose Wine's standard tools in PATH without installing 32-bit Unix libraries.
for wine_tool in \
	function_grep.pl msidb msiexec notepad regedit regsvr32 widl wine wineboot \
	winebuild winecfg wineconsole winecpp winedbg winedump winefile wineg++ \
	winegcc winemaker winemine winepath wineserver wmc wrc; do
	wine_tool_path="${WINE_INSTALL_DIR}/bin/${wine_tool}"
	if [ -x "${wine_tool_path}" ]; then
		if [ -e "${bootstrap}/usr/bin/${wine_tool}" ] \
			&& [ ! -L "${bootstrap}/usr/bin/${wine_tool}" ]; then
			echo "ERROR: Refusing to replace existing /usr/bin/${wine_tool}."
			exit 1
		fi
		ln -sfn "/opt/wine-tkg-staging-wow64/bin/${wine_tool}" \
			"${bootstrap}/usr/bin/${wine_tool}"
	fi
done
if [ -d "${WINE_INSTALL_DIR}/lib/wine/i386-unix" ]; then
	echo "ERROR: Wine Staging-TkG WoW64 installation contains i386-unix."
	exit 1
fi
if ! grep -Fq "application/x-ms-dos-executable" \
	"${WINE_INSTALL_DIR}/share/applications/wine.desktop"; then
	echo "ERROR: Wine desktop entry is missing the Windows executable MIME type."
	exit 1
fi
install -D -m 644 "${WINE_INSTALL_DIR}/share/applications/wine.desktop" \
	"${bootstrap}/usr/share/applications/wine.desktop"
if ! chroot "${bootstrap}" update-desktop-database -q /usr/share/applications; then
	echo "ERROR: Could not update the desktop application database for Wine."
	exit 1
fi
if ! wine_version_output=$(chroot "${bootstrap}" /usr/bin/wine --version) \
	|| [[ "${wine_version_output}" != wine-12.0rc2* ]]; then
	echo "ERROR: Expected Wine ${WINE_VERSION}, got ${wine_version_output:-no version output}."
	exit 1
fi
if chroot "${bootstrap}" pacman -Qq | grep -Eq '^lib32-'; then
	echo "ERROR: Conty bootstrap unexpectedly contains 32-bit Linux library packages."
	exit 1
fi
rm -rf "${WINE_TMP_DIR}"
echo "Wine Staging-TkG ${WINE_VERSION} WoW64 installed as system Wine."

# Create some empty files and directories
# This is needed for bubblewrap to be able to bind real files/dirs to them
# later in the conty-start.sh script
mkdir "${bootstrap}"/media
mkdir "${bootstrap}"/initrd
mkdir -p "${bootstrap}"/usr/share/steam/compatibilitytools.d
touch "${bootstrap}"/etc/asound.conf
touch "${bootstrap}"/etc/localtime
chmod 755 "${bootstrap}"/root

# Enable full font hinting
rm -f "${bootstrap}"/etc/fonts/conf.d/10-hinting-slight.conf
ln -s /usr/share/fontconfig/conf.avail/10-hinting-full.conf "${bootstrap}"/etc/fonts/conf.d

# --- Inicio: Instalación de winetricks (sin dependencia de wine) ---
echo "Downloading winetricks from upstream..."
curl -L --retry 3 -f -o "${bootstrap}"/usr/bin/winetricks \
    https://raw.githubusercontent.com/Winetricks/winetricks/master/src/winetricks
chmod +x "${bootstrap}"/usr/bin/winetricks

# Verificación opcional: que el script sea válido y tenga tamaño razonable
if [ ! -s "${bootstrap}"/usr/bin/winetricks ] || ! head -1 "${bootstrap}"/usr/bin/winetricks | grep -q '^#!/'; then
    echo "ERROR: winetricks download failed or file is corrupt"
    exit 1
fi
echo "winetricks installed at /usr/bin/winetricks"
# --- Fin: Instalación de winetricks ---

# --- Start: Heronite installation (always latest version) ---
echo "Fetching latest Heronite release info from GitHub API..."

HERONITE_TAG=$(curl -sL --retry 3 https://api.github.com/repos/RafaelGoulartB/Heronite/releases/latest \
    | jq -r '.tag_name')

if [ -z "$HERONITE_TAG" ] || [ "$HERONITE_TAG" = "null" ]; then
    echo "ERROR: Could not determine the latest Heronite version from GitHub."
    exit 1
fi

HERONITE_VERSION="${HERONITE_TAG#v}"
HERONITE_PKG="heronite-${HERONITE_VERSION}-1-x86_64.pkg.tar.zst"
HERONITE_URL="https://github.com/RafaelGoulartB/Heronite/releases/download/${HERONITE_TAG}/${HERONITE_PKG}"
HERONITE_TMP="${bootstrap}/tmp/${HERONITE_PKG}"

echo "Latest version detected: ${HERONITE_VERSION}"
echo "Downloading Heronite ${HERONITE_VERSION} from GitHub releases..."

curl -L --retry 3 -f -o "${HERONITE_TMP}" "${HERONITE_URL}"

if [ ! -s "${HERONITE_TMP}" ] || ! file "${HERONITE_TMP}" | grep -q 'Zstandard'; then
    echo "ERROR: Heronite download failed or file is corrupt"
    exit 1
fi

# --- BEGIN: Make bootstrap a mountpoint so pacman can determine root ---
echo "Making ${bootstrap} a mountpoint for pacman..."
mount --bind "${bootstrap}" "${bootstrap}"
# --- END: Make bootstrap a mountpoint ---

# --- BEGIN: Mount virtual filesystems for pacman ---
echo "Mounting virtual filesystems for chroot..."
mount -t proc /proc "${bootstrap}/proc"
mount --rbind /sys "${bootstrap}/sys"
mount --rbind /dev "${bootstrap}/dev"
mount --rbind /run "${bootstrap}/run"
# Ensure /etc/mtab exists (symlink to /proc/self/mounts is standard)
if [ ! -e "${bootstrap}/etc/mtab" ]; then
    ln -sf /proc/self/mounts "${bootstrap}/etc/mtab"
fi
# --- END: Mount virtual filesystems ---

echo "Installing Heronite package into the bootstrap..."
chroot "${bootstrap}" pacman -U --noconfirm "/tmp/${HERONITE_PKG}"

# --- BEGIN: Cleanup mounts ---
echo "Unmounting virtual filesystems..."
umount -R "${bootstrap}/run"  || true
umount -R "${bootstrap}/dev"  || true
umount -R "${bootstrap}/sys"  || true
umount -R "${bootstrap}/proc" || true
umount    "${bootstrap}"      || true   # <-- Desmonta el bind mount raíz
# --- END: Cleanup mounts ---

rm -f "${HERONITE_TMP}"

echo "Heronite ${HERONITE_VERSION} installed successfully (binary: /usr/bin/heronite-rs)"
# --- End: Heronite installation ---

clear
echo "Done"

if [ -f "${bootstrap}"/opt/bad_aur_pkglist.txt ]; then
	echo
	echo "These packages are either not in the AUR or yay failed to download their"
	echo "PKGBUILDs:"
	cat "${bootstrap}"/opt/bad_aur_pkglist.txt
	rm "${bootstrap}"/opt/bad_aur_pkglist.txt
fi

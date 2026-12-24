# shellcheck shell=bash disable=2034

# Packages to install
# You can add packages that you want and remove packages that you don't need
# Apart from packages from the official Arch repos, you can also specify
# packages from the Chaotic-AUR repo
PACKAGES=(
	# audio
	alsa-lib lib32-alsa-lib alsa-plugins lib32-alsa-plugins libpulse
	lib32-libpulse alsa-tools alsa-utils pipewire lib32-pipewire pipewire-pulse
	pipewire-jack lib32-pipewire-jack sndio lib32-sndio
	# core
	xorg-xwayland qt6-wayland wayland lib32-wayland qt5-wayland xorg-server-xephyr gamescope
	# video
	mesa lib32-mesa vulkan-radeon lib32-vulkan-radeon
	vulkan-intel lib32-vulkan-intel vulkan-swrast lib32-vulkan-swrast
	vulkan-icd-loader lib32-vulkan-icd-loader vulkan-mesa-layers
	lib32-vulkan-mesa-layers libva-intel-driver lib32-libva-intel-driver
	intel-media-driver mesa-utils vulkan-tools libva-utils lib32-mesa-utils
	# wine
	freetype2 lib32-freetype2 libxft lib32-libxft
	flex fluidsynth ibus lib32-fontconfig
	libxrandr lib32-libxrandr xorg-xrandr libldap lib32-libldap
	mpg123 libxcomposite lib32-libxcomposite lib32-libxkbcommon-x11
	libxi lib32-libxi libxinerama lib32-libxinerama libxss lib32-libxss libxrender lib32-libxrender
	libxslt openal gcc-libs lib32-gcc-libs libxext lib32-libxext libxfixes lib32-libxfixes
	glibc lib32-glibc libx11 lib32-libx11 libxcursor lib32-libxcursor
	libxau lib32-libxau libxcb lib32-libxcb libxdmcp lib32-libxdmcp
	krb5 lib32-krb5 libpulse lib32-libpulse alsa-plugins lib32-libxml2
	lib32-alsa-plugins alsa-lib lib32-alsa-lib gnutls lib32-gnutls
	giflib gst-libav gst-plugins-ugly lib32-libxdamage vpl-gpu-rt
	gst-plugins-bad gst-plugins-bad-libs gst-plugin-va lib32-libxxf86vm
	gst-plugins-base-libs gst-plugins-base gst-plugins-good gstreamer
	libpng lib32-libpng v4l-utils ocl-icd lib32-ocl-icd lib32-libxkbcommon
	libpng lib32-libpng avisynthplus frei0r-plugins intel-media-sdk ladspa
	libgpg-error lib32-libgpg-error libjpeg-turbo lib32-libjpeg-turbo
	libgcrypt lib32-libgcrypt ncurses lib32-ncurses ocl-icd lib32-ocl-icd
	libxcrypt-compat lib32-libxcrypt-compat libva lib32-libva sqlite lib32-sqlite
	gtk3 lib32-gtk3 vulkan-icd-loader lib32-vulkan-icd-loader lib32-libdecor
	# Wine's winebus uses SDL2 for gamepad mapping; use native SDL2, not SDL2-compat
	sdl2 sdl3 lib32-sdl3 vkd3d lib32-vkd3d libgphoto2 gst-plugin-opencv
	libnm lib32-libnm libcanberra gst-plugin-gtk gst-plugin-hip gst-plugin-msdk
	cabextract wget gamemode lib32-gamemode mangohud lib32-mangohud lib32-libxi
	# development
	base-devel git
	# gaming
	python-protobuf pango cairo lib32-pango lib32-cairo at-spi2-core
	glib2 lib32-glib2 libxtst lib32-libxtst
	retroarch retroarch-assets-ozone libretro-beetle-psx-hw
	libretro-blastem libretro-bsnes libretro-dolphin
	libretro-gambatte libretro-melonds libretro-mgba libretro-nestopia
	libretro-parallel-n64 libretro-picodrive libretro-ppsspp
	libretro-yabause lsfg-vk-git protonplus umu-launcher
	# extra
	nano ttf-dejavu ttf-liberation mpv pcmanfm lutris
	btop speedcrunch gpicview openbox vlc vlc-plugins-all gst-plugin-pipewire
	yt-dlp minizip gnome-themes-extra
	ffmpegthumbnailer tmux libisoburn libxi fastfetch xapp
)

# If you want to install AUR packages, specify them in this variable
AUR_PACKAGES=(
    gtk2-ng-git lib32-gtk2 onlyoffice-bin lib32-giflib lib32-libcanberra
    wine-tkg-staging-wow64-bin lib32-sdl2
    lib32-libevdev lib32-ffmpeg
)

# ALHP is a repository containing packages from the official Arch Linux
# repos recompiled with -O3, LTO and optimizations for modern CPUs for
# better performance
#
# When this repository is enabled, most of the packages from the official
# Arch Linux repos will be replaced with their optimized versions from ALHP
#
# Set this variable to any value if you want to enable this repository
ENABLE_ALHP_REPO=true

# Feature levels for ALHP. Available feature levels are 2 and 3
# For level 2 you need a CPU with SSE4.2 instructions
# For level 3 you need a CPU with AVX2 instructions
ALHP_FEATURE_LEVEL=2

# Locales to configure in the image
LOCALES=(
	'ar_EG.UTF-8 UTF-8'
	'en_US.UTF-8 UTF-8'
	'en_GB.UTF-8 UTF-8'
	'en_CA.UTF-8 UTF-8'
	'en_SG.UTF-8 UTF-8'
	'es_MX.UTF-8 UTF-8'
	'zh_CN.UTF-8 UTF-8'
	'fr_FR.UTF-8 UTF-8'
	'ru_RU.UTF-8 UTF-8'
	'ru_UA.UTF-8 UTF-8'
	'es_ES.UTF-8 UTF-8'
	'de_DE.UTF-8 UTF-8'
	'pt_BR.UTF-8 UTF-8'
	'it_IT.UTF-8 UTF-8'
	'id_ID.UTF-8 UTF-8'
	'ja_JP.UTF-8 UTF-8'
	'bg_BG.UTF-8 UTF-8'
	'pl_PL.UTF-8 UTF-8'
	'da_DK.UTF-8 UTF-8'
	'ko_KR.UTF-8 UTF-8'
	'tr_TR.UTF-8 UTF-8'
	'hu_HU.UTF-8 UTF-8'
	'cs_CZ.UTF-8 UTF-8'
	'bn_IN UTF-8'
	'hi_IN UTF-8'
)

# Content of pacman mirrorrlist file before reflector is installed and used to fetch new one
# shellcheck disable=2016
MIRRORLIST='
Server = https://fastly.mirror.pkgbuild.com/$repo/os/$arch
Server = https://de.arch.mirror.kescher.at/$repo/os/$arch
Server = https://at.arch.niranjan.co/$repo/os/$arch
Server = https://mirror.moson.org/arch/$repo/os/$arch
Server = https://arch.jensgutermuth.de/$repo/os/$arch
Server = https://de.arch.niranjan.co/$repo/os/$arch
Server = https://umea.mirror.pkgbuild.com/$repo/os/$arch
Server = https://mirror.osbeck.com/archlinux/$repo/os/$arch
Server = https://ams.nl.mirrors.bjg.at/arch/$repo/os/$arch
Server = https://mirror.lcarilla.de/archlinux/$repo/os/$arch
Server = https://mirror.pseudoform.org/$repo/os/$arch
Server = https://mirror.cyberbits.eu/archlinux/$repo/os/$arch
'

# Enable this variable to use the system-wide mksquashfs/mkdwarfs instead
# of those provided by the Conty project
USE_SYS_UTILS=0

# Supported compression algorithms: lz4, zstd, gzip, xz, lzo
# These are the algorithms supported by the integrated squashfuse
# However, your squashfs-tools (mksquashfs) may not support some of them
SQUASHFS_COMPRESSOR="zstd"
SQUASHFS_COMPRESSOR_ARGUMENTS=(-b 1M -comp "${SQUASHFS_COMPRESSOR}" -Xcompression-level 19)

# Uncomment these variables if your mksquashfs does not support zstd or
# if you want faster compression/decompression (at the cost of compression ratio)
#SQUASHFS_COMPRESSOR="lz4"
#SQUASHFS_COMPRESSOR_ARGUMENTS=(-b 256K -comp "${SQUASHFS_COMPRESSOR}" -Xhc)

# Set to any value to Use DwarFS instead of SquashFS
USE_DWARFS=true
DWARFS_COMPRESSOR_ARGUMENTS=(
	-l7 -C zstd:level=19 --metadata-compression null
	-S 19 -B 1 --order=path
	-W 12 -w 4 --no-history-timestamps --no-create-timestamp
)

# Specify the proxy server that you want to use to download files and packages
# This can be specified like protocol://address (for example, socks5://127.0.0.1)
DOWNLOAD_PROXY=

# List of links to arch bootstrap archive
# Conty will try to download each one of them sequentially
BOOTSTRAP_DOWNLOAD_URLS=(
	'https://umea.mirror.pkgbuild.com/iso/latest/archlinux-bootstrap-x86_64.tar.zst'
	'https://de.arch.mirror.kescher.at/iso/latest/archlinux-bootstrap-x86_64.tar.zst'
	'https://de.arch.niranjan.co/iso/latest/archlinux-bootstrap-x86_64.tar.zst'
	'https://mirror.moson.org/arch/iso/latest/archlinux-bootstrap-x86_64.tar.zst'
	'https://fastly.mirror.pkgbuild.com/iso/latest/archlinux-bootstrap-x86_64.tar.zst'
)

# sha256sums.txt file to verify downloaded bootstrap archive with
BOOTSTRAP_SHA256SUM_FILE_URL='https://umea.mirror.pkgbuild.com/iso/latest/sha256sums.txt'

# Set to any value to use an existing image if it exists
# Otherwise the script will always create a new image
USE_EXISTING_IMAGE=

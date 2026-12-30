# shellcheck shell=bash disable=2034

# Packages to install
# You can add packages that you want and remove packages that you don't need
# Apart from packages from the official Arch repos, you can also specify
# packages from the Chaotic-AUR repo
PACKAGES=(
	# audio
	alsa-lib alsa-plugins libpulse
	alsa-tools alsa-utils pipewire pipewire-pulse
	pipewire-jack sndio
	# core
	xorg-xwayland qt6-wayland wayland qt5-wayland xorg-server-xephyr gamescope
	# video
	mesa vulkan-radeon
	vulkan-intel vulkan-swrast
	vulkan-icd-loader vulkan-mesa-layers
	libva-intel-driver
	intel-media-driver mesa-utils vulkan-tools libva-utils
	# gstreamer
	gstreamer gst-plugins-base gst-plugins-base-libs
	gst-plugins-good gst-plugins-bad gst-plugins-bad-libs
	gst-plugins-ugly gst-libav gst-python gst-devtools
	# gst-editing-services triggers a documented Wine GStreamer prefix hang.
	gst-devtools-libs gst-rtsp-server
	gstreamer-docs gst-webrtc-signalling-server gst-plugin-pipewire
	gst-plugin-va gst-plugin-qsv gst-plugin-msdk gst-plugin-hip
	gst-plugin-wpe2 gst-plugin-gtk gst-plugin-gtk4 gst-plugin-qmlgl
	gst-plugin-qml6 gst-plugin-opencv gst-plugin-libcamera gst-plugin-onnx
	gst-plugin-aws gst-plugin-cdg gst-plugin-claxon gst-plugin-fallbackswitch
	gst-plugin-ffv1 gst-plugin-gif gst-plugin-gopbuffer gst-plugin-hlssink3
	gst-plugin-hsv gst-plugin-json gst-plugin-lewton gst-plugin-livesync
	gst-plugin-mpegtslive gst-plugin-originalbuffer gst-plugin-quinn
	gst-plugin-raptorq gst-plugin-rav1e gst-plugin-regex
	gst-plugin-reqwest gst-plugin-rsaudiofx gst-plugin-rsclosedcaption
	gst-plugin-rsfile gst-plugin-rsflv gst-plugin-rsinter gst-plugin-rsonvif
	gst-plugin-rspng gst-plugin-rsrtp gst-plugin-rsrtsp gst-plugin-rstracers
	gst-plugin-rsvideofx gst-plugin-rswebp gst-plugin-rswebrtc gst-plugin-sodium
	gst-plugin-spotify gst-plugin-textahead gst-plugin-textwrap gst-plugin-threadshare
	gst-plugin-togglerecord gst-plugin-webrtchttp gst-plugin-dav1d gst-plugin-elevenlabs
	gst-plugin-hlsmultivariantsink gst-plugin-skia gst-plugin-speechmatics gst-plugin-streamgrouper
	gst-plugin-uriplaylistbin gst-plugin-burn gst-plugin-csound gst-plugin-debugseimetainserter
	gst-plugin-deepgram gst-plugin-demucs gst-plugin-icecast gst-plugin-isobmff gst-plugin-rsanalytics
	gst-plugin-rsaudioparsers gst-plugin-textaccumulate gst-plugin-whisper
	# wine
	freetype2 libxft
	flex fluidsynth ibus
	libxrandr xorg-xrandr libldap
	mpg123 libxcomposite
	libxi libxinerama libxss libxrender
	libxslt openal gcc-libs libxext libxfixes
	glibc libx11 libxcursor
	libxau libxcb libxdmcp
	krb5 libpulse alsa-plugins
	giflib vpl-gpu-rt
	libpng v4l-utils ocl-icd
	libpng avisynthplus frei0r-plugins intel-media-sdk ladspa
	libgpg-error libjpeg-turbo
	libgcrypt ncurses ocl-icd
	libxcrypt-compat libva sqlite
	gtk3 vulkan-icd-loader
	sdl2-compat sdl3 libgphoto2
	# Wine portable needs FFmpeg 4.4 SONAMEs and these optional Unix drivers.
	ffmpeg4.4 libpcap pcsclite sane libusb libxkbcommon
	libnm libcanberra
	cabextract wget gamemode mangohud
	# development
	base-devel git
	# gaming
	python-protobuf pango cairo at-spi2-core
	glib2 libxtst
	retroarch retroarch-assets-ozone libretro-beetle-psx-hw
	libretro-blastem libretro-bsnes libretro-dolphin
	libretro-gambatte libretro-melonds libretro-mgba libretro-nestopia
	libretro-parallel-n64 libretro-picodrive libretro-ppsspp
	libretro-yabause lsfg-vk-git
	# extra
	nano ttf-dejavu ttf-liberation mpv pcmanfm lutris
	btop speedcrunch gpicview openbox xdg-utils
	yt-dlp minizip gnome-themes-extra
	ffmpegthumbnailer tmux libisoburn libxi fastfetch xapp
)

# If you want to install AUR packages, specify them in this variable
AUR_PACKAGES=(
    gtk2-ng-git onlyoffice-bin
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

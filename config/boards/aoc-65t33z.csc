# Amlogic A311D2 4GB LPDDR4 eMMC GbE HDMI
BOARD_NAME="65T33Z"
BOARD_VENDOR="aoc"
BOARDFAMILY="meson-s4t7"
KERNEL_TARGET="edge"
KERNEL_TEST_TARGET="edge"
BOARD_MAINTAINER="retro98boy"
INTRODUCED="2025"
OVERLAY_PREFIX="t7-a311d2"
BOOTCONFIG="65t33z_defconfig"
KHADAS_BOARD_ID="65t33z"
# U-Boot selects the DTB from the detected 4GB/8GB memory size.
PACKAGE_LIST_BOARD="alsa-ucm-conf"

function pre_install_kernel_debs__aoc-65t33z_boot_args() {
	run_host_command_logged echo "extraargs=net.ifnames=0 no_console_suspend mem_sleep_default=s2idle" >> "${SDCARD}"/boot/armbianEnv.txt
}

function post_family_tweaks_bsp__aoc-65t33z() {
	display_alert "${BOARD}" "Installing ALSA UCM configuration files" "info"

	install -Dm644 "${SRC}/packages/bsp/corelab-tvpro/CORELAB-TVPRO.conf" \
		"${destination}/usr/share/alsa/ucm2/Amlogic/axg-sound-card/CORELAB-TVPRO.conf"
	install -Dm644 "${SRC}/packages/bsp/corelab-tvpro/CORELAB-TVPRO-HiFi.conf" \
		"${destination}/usr/share/alsa/ucm2/Amlogic/axg-sound-card/CORELAB-TVPRO-HiFi.conf"
	mkdir -p "${destination}/usr/share/alsa/ucm2/conf.d/axg-sound-card"
	ln -sf ../../Amlogic/axg-sound-card/CORELAB-TVPRO.conf \
		"${destination}/usr/share/alsa/ucm2/conf.d/axg-sound-card/CORELAB-TVPRO.conf"
}

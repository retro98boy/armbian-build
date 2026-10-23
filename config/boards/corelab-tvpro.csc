# Amlogic A311D2 4GB/8GB LPDDR4 eMMC GbE SDIO Wi-Fi/BT HDMI
BOARD_NAME="TVPro"
BOARD_VENDOR="corelab"
BOARDFAMILY="meson-s4t7"
KERNEL_TARGET="edge"
KERNEL_TEST_TARGET="edge"
BOARD_MAINTAINER="retro98boy"
INTRODUCED="2025"
OVERLAY_PREFIX="t7-a311d2"
BOOTCONFIG="tvpro_defconfig"
KHADAS_BOARD_ID="tvpro"
# U-Boot selects the DTB from the detected 4GB/8GB memory size.
PACKAGE_LIST_BOARD="alsa-ucm-conf ir-keytable"

function pre_install_kernel_debs__corelab-tvpro_boot_args() {
	run_host_command_logged echo "extraargs=net.ifnames=0 no_console_suspend mem_sleep_default=s2idle" >> "${SDCARD}"/boot/armbianEnv.txt
}

function pre_customize_image__corelab-tvpro() {
	display_alert "${BOARD}" "Setting up AP6256 firmware symlinks" "info"

	if [ -f "${SDCARD}/lib/firmware/brcm/BCM4345C5.hcd" ]; then
		ln -sfv BCM4345C5.hcd \
			"${SDCARD}/lib/firmware/brcm/BCM4345C5.corelab,tvpro.hcd"
	fi
	if [ -f "${SDCARD}/lib/firmware/brcm/brcmfmac43456-sdio.bin" ]; then
		ln -sfv brcmfmac43456-sdio.bin "${SDCARD}/lib/firmware/brcm/brcmfmac43456-sdio.corelab,tvpro.bin"
	fi
	if [ -f "${SDCARD}/lib/firmware/brcm/brcmfmac43456-sdio.txt" ]; then
		ln -sfv brcmfmac43456-sdio.txt "${SDCARD}/lib/firmware/brcm/brcmfmac43456-sdio.corelab,tvpro.txt"
	fi
	if [ -f "${SDCARD}/lib/firmware/brcm/brcmfmac43456-sdio.clm_blob" ]; then
		ln -sfv brcmfmac43456-sdio.clm_blob "${SDCARD}/lib/firmware/brcm/brcmfmac43456-sdio.corelab,tvpro.clm_blob"
	fi
}

function post_family_tweaks_bsp__corelab-tvpro() {
	display_alert "${BOARD}" "Installing ALSA UCM configuration files" "info"

	install -Dm644 "${SRC}/packages/bsp/corelab-tvpro/CORELAB-TVPRO.conf" \
		"${destination}/usr/share/alsa/ucm2/Amlogic/axg-sound-card/CORELAB-TVPRO.conf"
	install -Dm644 "${SRC}/packages/bsp/corelab-tvpro/CORELAB-TVPRO-HiFi.conf" \
		"${destination}/usr/share/alsa/ucm2/Amlogic/axg-sound-card/CORELAB-TVPRO-HiFi.conf"
	mkdir -p "${destination}/usr/share/alsa/ucm2/conf.d/axg-sound-card"
	ln -sf ../../Amlogic/axg-sound-card/CORELAB-TVPRO.conf \
		"${destination}/usr/share/alsa/ucm2/conf.d/axg-sound-card/CORELAB-TVPRO.conf"

	display_alert "${BOARD}" "Installing IR udev rule" "info"
	install -Dm644 "${SRC}/packages/bsp/corelab-tvpro/65-corelab-tvpro-ir.rules" \
		"${destination}/usr/lib/udev/rules.d/65-corelab-tvpro-ir.rules"
}

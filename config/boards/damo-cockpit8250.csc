# Qualcomm QCS8250 LPDDR5 UFS USB3 Type-C DP Alt Mode WiFi6 BT5.1 1000BASE-T1 GMSL2
declare -g BOARD_NAME="Cockpit8250"
declare -g BOARD_VENDOR="alibaba"
declare -g BOARD_MAINTAINER="retro98boy"
declare -g INTRODUCED="2025"
declare -g BOARDFAMILY="uefi-arm64-dt"
declare -g KERNEL_TARGET="edge"
declare -g KERNEL_TEST_TARGET="edge"
declare -g EXTRAWIFI="no"

declare -g BOOTCONFIG="none"
declare -g BOOT_FDT_FILE="qcom/sm8250-damo-cockpit8250.dtb"
declare -g GRUB_CMDLINE_LINUX_DEFAULT="rootwait quiet video=efifb:off efi=noruntime console=ttyMSM0,115200n8"
declare -g UEFISIZE=512
enable_extension "grub-with-dtb"
enable_extension "grub-ufs"

declare -g PACKAGE_LIST_BOARD="alsa-ucm-conf bluez python3 v4l-utils"

# Use the full firmware, complete linux-firmware plus Armbian's (for qcom/a650_sqe.fw)
declare -g BOARD_FIRMWARE_INSTALL="-full"

function extension_prepare_config__900_damo-cockpit8250() {
	# The base and P1 device trees share the same model and compatible strings.
	# Disable Stubble so it cannot replace the DTB that GRUB selects.
	declare -g KERNEL_DO_STUBBLE="no"
}

function post_family_tweaks_bsp__damo-cockpit8250() {
	local bsp="${SRC}/packages/bsp/damo-cockpit8250"
	local gadget="${SRC}/packages/bsp/usb-gadget-network"
	local bluetooth="${SRC}/packages/bsp/generate-bt-mac-addr"
	local units="${destination}/usr/lib/systemd/system"
	local ucm="${destination}/usr/share/alsa/ucm2"

	display_alert "$BOARD" "Installing USB gadget network scripts and service" "info"
	install -Dm755 -t "${destination}/usr/local/bin" \
		"${gadget}/setup-usbgadget-network.sh" "${gadget}/remove-usbgadget-network.sh"
	install -Dm644 -t "${units}" "${gadget}/usbgadget-rndis.service"

	display_alert "$BOARD" "Installing camera rules, service and setup script" "info"
	install -Dm644 -t "${destination}/usr/lib/udev/rules.d" "${bsp}/90-damo-cockpit8250-camera.rules"
	install -Dm644 -t "${units}" "${bsp}/damo-cockpit8250-camera@.service"
	install -Dm755 -t "${destination}/usr/libexec" "${bsp}/damo-cockpit8250-camera-setup"

	display_alert "$BOARD" "Installing Bluetooth MAC address script and service" "info"
	install -Dm755 -t "${destination}/usr/local/bin" "${bluetooth}/bt-fixed-mac.sh"
	install -Dm644 -t "${units}" "${bluetooth}/bt-fixed-mac.service"

	display_alert "$BOARD" "Installing ALSA UCM configuration files" "info"
	install -Dm644 -t "${ucm}/Qualcomm/sm8250" \
		"${bsp}/damo-cockpit8250-HiFi.conf" "${bsp}/damo-cockpit8250.conf"
	mkdir -p "${ucm}/conf.d/sm8250"
	ln -sfv ../../Qualcomm/sm8250/damo-cockpit8250.conf \
		"${ucm}/conf.d/sm8250/damo-cockpit8250.conf"

	display_alert "$BOARD" "Installing initramfs hook for firmware" "info"
	install -Dm755 -t "${destination}/etc/initramfs-tools/hooks" "${bsp}/damo-cockpit8250-firmware"
}

function post_family_tweaks__damo-cockpit8250() {
	chroot_sdcard systemctl enable bt-fixed-mac.service
}

function post_armbian_repo_customize_image__damo-cockpit8250() {
	do_with_retries 3 chroot_sdcard_apt_get_install unudhcpd
	# The shared service uses NCM despite its legacy RNDIS name.
	chroot_sdcard systemctl enable usbgadget-rndis.service
}

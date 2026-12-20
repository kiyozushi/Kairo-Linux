#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="kairo-linux"
iso_label="KAIRO_010"
iso_publisher="Kairo Project"
iso_application="Kairo Linux Live Environment"
iso_version="0.1.0"
install_dir="arch"
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '3' '-b' '1M' '-processors' '4')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')
kernel_params_aarch64="clk_ignore_unused pd_ignore_unused arm64.nopauth"
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/root/.automated_script.sh"]="0:0:755"
  ["/root/.gnupg"]="0:0:700"
  ["/usr/local/bin/choose-mirror"]="0:0:755"
  ["/usr/local/bin/Installation_guide"]="0:0:755"
  ["/usr/local/bin/livecd-sound"]="0:0:755"
  ["/etc/skel/.local/share/kairo-desktop/Kairo-Dotfiles/scripts/kairo-start"]="0:0:755"
  ["/etc/skel/.local/share/kairo-desktop/Kairo-Dotfiles/scripts/kairo-terminal"]="0:0:755"
)

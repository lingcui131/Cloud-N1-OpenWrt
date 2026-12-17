#!/bin/bash
set -e

cat > .config <<'EOF'
CONFIG_TARGET_armsr=y
CONFIG_TARGET_armsr_armv8=y
CONFIG_TARGET_armsr_armv8_DEVICE_generic=y
CONFIG_TARGET_ROOTFS_TARGZ=y
CONFIG_CCACHE=y

CONFIG_PACKAGE_luci=y
CONFIG_PACKAGE_luci-compat=y
CONFIG_PACKAGE_luci-lib-ipkg=y
CONFIG_LUCI_LANG_zh_Hans=y

CONFIG_PACKAGE_firewall4=y
CONFIG_PACKAGE_kmod-tun=y
CONFIG_PACKAGE_kmod-inet-diag=y
CONFIG_PACKAGE_kmod-nft-tproxy=y
CONFIG_PACKAGE_kmod-nft-socket=y
CONFIG_PACKAGE_kmod-dummy=y
CONFIG_PACKAGE_ip-full=y
CONFIG_PACKAGE_curl=y
CONFIG_PACKAGE_ca-bundle=y
CONFIG_PACKAGE_yq=y
CONFIG_PACKAGE_unzip=y
CONFIG_PACKAGE_block-mount=y
CONFIG_PACKAGE_kmod-fs-ext4=y
CONFIG_PACKAGE_kmod-fs-ntfs3=y
CONFIG_PACKAGE_kmod-fs-exfat=y
CONFIG_PACKAGE_kmod-usb-storage=y

CONFIG_PACKAGE_dockerd=y
CONFIG_PACKAGE_docker-compose=y
CONFIG_PACKAGE_luci-app-dockerman=y
EOF

PLUGINS=(
  luci-app-cupsd
  luci-app-frpc
  luci-app-frps
  luci-app-dufs
  luci-app-homeassistant
  luci-app-iptvhelper
  luci-app-kaiplus
  luci-app-hermes
  lucky
  luci-app-lucky
  natmapt
  luci-app-natmapt
  luci-app-fastnet
  luci-app-p910nd
  luci-app-openvpn-plus
  luci-app-openvpn-server
  luci-app-oaf
  luci-app-nlbwmon
  luci-app-parentcontrol
  luci-app-run
  automount
  btop
  luci-app-zerotier
  luci-app-qbittorrent
  luci-app-store
  luci-app-substore
  luci-app-timewol
  luci-app-taskplan
  tailscale
  luci-app-tailscale-community
  easytier
  luci-app-easytier
  luci-app-cifs-mount
  luci-app-adguardhome
  luci-app-airplay2
  luci-app-cpulimit
  luci-app-kodexplorer
  luci-app-mosdns
  luci-app-ipsec-vpnd
  luci-app-rclone
  rclone-webui-react
  luci-app-transmission
  luci-app-ttyd
  nikki
  luci-app-nikki
  kmod-wireguard
  wireguard-tools
  luci-proto-wireguard
)

THEMES=(
  luci-theme-vantage
  luci-i18n-vantage-theme-zh-cn
  luci-app-vantage
  luci-theme-argon
  luci-app-argon-config
  luci-theme-argon-dark
  luci-theme-argon-light
  luci-theme-maofan
  luci-theme-footstrap
  luci-theme-carbon
  luci-theme-7dollar
  luci-theme-bootstrap
  luci-theme-bootstrap-dark
  luci-theme-shadcn
  luci-theme-shadcn-ui
  luci-theme-aurora
  luci-theme-uniwrt
  luci-theme-glass
  luci-theme-liquid
  luci-theme-noobwrt
  luci-theme-fluent
  luci-theme-rmm
  luci-theme-luxe
  luci-theme-alpha
  luci-theme-alpha-config
  luci-theme-spectra
  luci-theme-kucat
  luci-app-kucat-config
  luci-theme-openmptcprouter
  luci-theme-routerich
  luci-theme-teleofis
  luci-theme-lightblue
  luci-theme-material
  luci-theme-material3
)

for pkg in "${PLUGINS[@]}" "${THEMES[@]}"; do
  echo "CONFIG_PACKAGE_${pkg}=y" >> .config
  if [[ "$pkg" == luci-app-* ]]; then
    app_name="${pkg#luci-app-}"
    echo "CONFIG_PACKAGE_luci-i18n-${app_name}-zh-cn=y" >> .config
  fi
done

echo "# CONFIG_PACKAGE_mihomo is not set" >> .config
echo "# CONFIG_PACKAGE_mihomo-alpha is not set" >> .config

make defconfig

echo "================ 最终生效包校验 ================"
for pkg in "${PLUGINS[@]}" "${THEMES[@]}"; do
  if grep -q "^CONFIG_PACKAGE_${pkg}=y$" .config; then
    echo "[OK]      $pkg"
  else
    echo "[MISSING] $pkg"
  fi
done

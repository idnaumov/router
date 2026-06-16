#!/bin/sh
# Порт твоего apk-скрипта на opkg. Арх: aarch64_cortex-a53.
# Passwall2 26.4.5-1 (ipk) + argon 2.3.2 (последний с ipk).
# Запускать от root на роутере.

# базовые пакеты (на opkg dnsmasq-full конфликтует с dnsmasq — сначала сносим)
opkg update
opkg remove dnsmasq
opkg install luci luci-ssl unzip dnsmasq-full kmod-nft-socket kmod-nft-tproxy

# системный тюнинг (одинаково для opkg/apk)
uci set system.@system[0].zonename='Europe/Moscow'
uci set system.@system[0].timezone='MSK-3'
uci commit system
uci set network.globals.packet_steering='2'
uci commit network
uci set firewall.@defaults[0].flow_offloading='1'
uci set firewall.@defaults[0].flow_offloading_hw='0'
uci commit firewall
/etc/init.d/sysntpd enable
/etc/init.d/sysntpd restart
/etc/init.d/uhttpd enable
/etc/init.d/uhttpd restart

# --- Passwall 2 (ipk) ---
mkdir -p /tmp/passwall2/pkgs
cd /tmp/passwall2

wget -O luci-app-passwall2.ipk \
  https://github.com/Openwrt-Passwall/openwrt-passwall2/releases/download/26.4.5-1/luci-app-passwall2_26.4.5-r1_all.ipk

wget -O passwall_packages_ipk_aarch64_cortex-a53.zip \
  https://github.com/Openwrt-Passwall/openwrt-passwall2/releases/download/26.4.5-1/passwall_packages_ipk_aarch64_cortex-a53.zip

unzip -o passwall_packages_ipk_aarch64_cortex-a53.zip -d /tmp/passwall2/pkgs

# сначала зависимости (xray-core, geoview и т.д.), потом сам luci-app
cd /tmp/passwall2/pkgs
opkg install ./*.ipk
cd /tmp/passwall2
opkg install ./luci-app-passwall2.ipk

# --- тема argon (2.3.2 — последняя с ipk) ---
mkdir -p /tmp/argon
cd /tmp/argon
wget -O luci-theme-argon.ipk \
  https://github.com/jerrykuku/luci-theme-argon/releases/download/v2.3.2/luci-theme-argon_2.3.2-r20250207_all.ipk
opkg install ./luci-theme-argon.ipk
uci set luci.main.mediaurlbase='/luci-static/argon'
uci commit luci

# рестарт сервисов и ребут
/etc/init.d/network restart
/etc/init.d/firewall restart
/etc/init.d/dnsmasq restart
/etc/init.d/uhttpd restart
reboot

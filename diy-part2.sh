#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Modify default IP
#sed -i 's/192.168.1.1/192.168.50.5/g' package/base-files/files/bin/config_generate

# Modify default theme
sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile

# Modify hostname
#sed -i 's/OpenWrt/P3TERX-Router/g' package/base-files/files/bin/config_generate

# Replace HomeProxy/sing-box and add PassWall from the maintained kenzok8/small feed.
if [ -d feeds/small/luci-app-homeproxy ] && [ -d feeds/small/sing-box ] && [ -d feeds/small/luci-app-passwall ]; then
  rm -rf feeds/luci/applications/luci-app-homeproxy feeds/packages/net/sing-box feeds/luci/applications/luci-app-passwall
  cp -a feeds/small/luci-app-homeproxy feeds/luci/applications/luci-app-homeproxy
  cp -a feeds/small/sing-box feeds/packages/net/sing-box
  cp -a feeds/small/luci-app-passwall feeds/luci/applications/luci-app-passwall
  # Fix HomeProxy client page passing raw host data instead of the Hosts object.
  HOME_PROXY_CLIENT=feeds/luci/applications/luci-app-homeproxy/htdocs/luci-static/resources/view/homeproxy/client.js
  if [ ! -f "$HOME_PROXY_CLIENT" ]; then
    echo "ERROR: HomeProxy client page not found: $HOME_PROXY_CLIENT" >&2
    exit 1
  fi
  if grep -Fq 'data[2]?.hosts' "$HOME_PROXY_CLIENT"; then
    sed -i 's/data\[2\]?\.hosts/data[2]/g' "$HOME_PROXY_CLIENT"
    if grep -Fq 'data[2]?.hosts' "$HOME_PROXY_CLIENT"; then
      echo "ERROR: failed to patch HomeProxy client page" >&2
      exit 1
    fi
  fi
else
  echo "ERROR: required HomeProxy/sing-box/luci-app-passwall packages not found in kenzok8/small" >&2
  exit 1
fi

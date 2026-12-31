# SPDX-License-Identifier: GPL-2.0-only
#
# Adds an "Open AdGuard Home" button to the stock luci-app-adguardhome page.
# Does not modify any file owned by luci-app-adguardhome.

include $(TOPDIR)/rules.mk

PKG_VERSION:=1.0.0
PKG_RELEASE:=1

LUCI_TITLE:=LuCI button to open the AdGuard Home web interface
LUCI_DEPENDS:=+luci-app-adguardhome
LUCI_PKGARCH:=all

PKG_MAINTAINER:=Ryan Blake
PKG_LICENSE:=GPL-2.0-only

include $(TOPDIR)/feeds/luci/luci.mk

# call BuildPackage - OpenWrt buildroot signature

#!/bin/sh
# Build the OpenWrt 25.x .apk without the SDK.
# Needs apk-tools v3 (apk mkpkg). Usage: ./build.sh   or   APK=/path/to/apk ./build.sh
set -e
cd "$(dirname "$0")"

NAME=luci-app-adguardhome-webui
VER=$(sed -n 's/^PKG_VERSION:=//p' Makefile)-r$(sed -n 's/^PKG_RELEASE:=//p' Makefile)
APK=${APK:-apk}
STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT

mkdir -p "$STAGE/www" "$STAGE/lib/apk/packages"
cp -r htdocs/luci-static "$STAGE/www/"
cp -r root/. "$STAGE/"
(cd "$STAGE" && find . -type f | sed 's#^\.##' | grep -v '^/lib/apk/' | sort) \
	> "$STAGE/lib/apk/packages/$NAME.list"

mkdir -p dist
"$APK" mkpkg \
	--info "name:$NAME" --info "version:$VER" \
	--info "description:LuCI button to open the AdGuard Home web interface" \
	--info "arch:noarch" --info "license:GPL-2.0-only" --info "origin:$NAME" \
	--info "url:https://github.com/RyanBlakeIT/$NAME" --info "maintainer:Ryan Blake" \
	--info "depends:luci-app-adguardhome luci-base rpcd-mod-ucode" \
	--script "post-install:scripts/post-install" \
	--script "post-upgrade:scripts/post-install" \
	--script "post-deinstall:scripts/post-install" \
	--files "$STAGE" --output "dist/$NAME-$VER.apk"

echo "built dist/$NAME-$VER.apk"

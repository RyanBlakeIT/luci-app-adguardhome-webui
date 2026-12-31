#!/bin/sh
# Manual install of luci-app-adguardhome-webui on OpenWrt (no SDK needed).
# Run on the router from inside the extracted folder:  sh install.sh
set -e

cd "$(dirname "$0")"

FILES="
/www/luci-static/resources/view/adguardhome/webui.js
/usr/share/luci/menu.d/zz-luci-app-adguardhome-webui.json
/usr/share/rpcd/acl.d/luci-app-adguardhome-webui.json
/usr/share/rpcd/ucode/luci.adguardhome-webui
"

[ -f /usr/share/luci/menu.d/luci-app-adguardhome.json ] || {
	echo "luci-app-adguardhome is not installed. Install it first:  apk add luci-app-adguardhome"
	exit 1
}

mkdir -p /www/luci-static/resources/view/adguardhome
mkdir -p /usr/share/rpcd/ucode
cp htdocs/luci-static/resources/view/adguardhome/webui.js /www/luci-static/resources/view/adguardhome/
cp root/usr/share/luci/menu.d/zz-luci-app-adguardhome-webui.json /usr/share/luci/menu.d/
cp root/usr/share/rpcd/acl.d/luci-app-adguardhome-webui.json /usr/share/rpcd/acl.d/
cp root/usr/share/rpcd/ucode/luci.adguardhome-webui /usr/share/rpcd/ucode/
for f in $FILES; do chmod 0644 "$f"; done

# Keep the files across sysupgrade (they are not owned by a package).
for f in $FILES; do
	grep -qxF "$f" /etc/sysupgrade.conf 2>/dev/null || echo "$f" >> /etc/sysupgrade.conf
done

/etc/init.d/rpcd restart
sleep 1
rm -f /tmp/luci-indexcache*
rm -rf /tmp/luci-modulecache

echo "Installed. Detected AdGuard Home web UI:"
ubus call luci.adguardhome-webui getUrlInfo || true
echo "Reload Services -> AdGuard Home in LuCI (Ctrl+F5)."

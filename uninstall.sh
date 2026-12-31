#!/bin/sh
# Removes a manual install of luci-app-adguardhome-webui.
# (If you installed the .apk package instead, use:  apk del luci-app-adguardhome-webui)

FILES="
/www/luci-static/resources/view/adguardhome/webui.js
/usr/share/luci/menu.d/zz-luci-app-adguardhome-webui.json
/usr/share/rpcd/acl.d/luci-app-adguardhome-webui.json
/usr/share/rpcd/ucode/luci.adguardhome-webui
"

for f in $FILES; do
	rm -f "$f"
	sed -i "\#^$f\$#d" /etc/sysupgrade.conf 2>/dev/null
done

/etc/init.d/rpcd restart
sleep 1
rm -f /tmp/luci-indexcache*
rm -rf /tmp/luci-modulecache

echo "Removed. LuCI is back to the stock AdGuard Home page."

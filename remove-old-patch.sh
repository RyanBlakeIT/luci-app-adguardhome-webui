#!/bin/sh
# One-time cleanup of the earlier Python string-patch approach:
#   /etc/adguardhome-webui-patch.py + /etc/init.d/adguardhome-webui
# and restores the stock config.js from the luci-app-adguardhome package.

if [ -x /etc/init.d/adguardhome-webui ]; then
	/etc/init.d/adguardhome-webui disable 2>/dev/null
fi

rm -f /etc/init.d/adguardhome-webui /etc/rc.d/S99adguardhome-webui /etc/adguardhome-webui-patch.py

for f in /etc/adguardhome-webui-patch.py /etc/init.d/adguardhome-webui /etc/rc.d/S99adguardhome-webui; do
	sed -i "\#^$f\$#d" /etc/sysupgrade.conf 2>/dev/null
done

# Put back the unmodified config.js. (Harmless if this fails: the plugin
# detects the old button and won't add a second one.)
if apk fix --reinstall luci-app-adguardhome; then
	echo "Stock config.js restored."
else
	echo "Could not reinstall luci-app-adguardhome; the old patched config.js stays until its next upgrade."
fi

rm -f /tmp/luci-indexcache*
rm -rf /tmp/luci-modulecache

echo "Old patch removed."

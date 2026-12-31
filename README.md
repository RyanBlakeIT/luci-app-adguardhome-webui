# luci-app-adguardhome-webui

Adds an **Open AdGuard Home** button to the stock **Services → AdGuard Home**
page in OpenWrt's LuCI, so you can jump straight to the AdGuard Home web
interface.

Built for OpenWrt 25.12.x with the official `luci-app-adguardhome` package.

## Features

- **No patching.** None of `luci-app-adguardhome`'s files are modified, so
  upgrading that package can't break or undo this one.
- **Auto-detects the address.** It reads AdGuard Home's own config file. If
  HTTPS is enabled it links to `https://<router>:<port_https>/`; otherwise it
  links to the plain HTTP port. Only the scheme and port are sent to the
  browser, never credentials.
- **Optional override** for a custom hostname or reverse-proxy URL.
- **Clean removal.** Uninstall it and the stock page comes back unchanged.

## Install

Download the `.apk` from the [latest release](../../releases/latest), copy it to
the router, then run:

```sh
apk add --allow-untrusted /tmp/luci-app-adguardhome-webui-*.apk
```

The package isn't signed, which is why `--allow-untrusted` is needed. LuCI's
cache is cleared and rpcd is restarted automatically. Hard-refresh
**Services → AdGuard Home** and the button appears under the service status.

Check what address it detected:

```sh
ubus call luci.adguardhome-webui getUrlInfo
```

Remove it with:

```sh
apk del luci-app-adguardhome-webui
```

### Manual install (no package)

If you'd rather not use the `.apk`, clone or download this repository to the
router and run `sh install.sh`. That copies the files into place and adds them to
`/etc/sysupgrade.conf` so they survive sysupgrade. Remove them with
`sh uninstall.sh`. Use either the package or the manual install, not both.

## Override the URL

```sh
touch /etc/config/adguardhome_webui
uci set adguardhome_webui.main=webui
uci set adguardhome_webui.main.url='https://adguard.example.lan:8443/'
uci commit adguardhome_webui
```

Delete the option (or the file) to go back to auto-detection.

## How it works

LuCI's menu entries can be overridden by a later `menu.d` file. This package's
`zz-luci-app-adguardhome-webui.json` points the AdGuard Home menu item at a small
wrapper view, `view/adguardhome/webui.js`.

LuCI creates a view as soon as it's required, so the wrapper requires the stock
`view/adguardhome/config.js`, which renders exactly as normal (its own
Save & Apply, status polling, and so on). The wrapper renders nothing itself; it
waits for the stock form to appear and adds a "Web Interface" row to it.

The address comes from an rpcd ucode plugin, `luci.adguardhome-webui`. It reads
the YAML path from `uci adguardhome.config.config_file` and returns only the
scheme and port.

## Migrating from the old Python patch

If you used an earlier approach that string-patched `config.js` with
`/etc/adguardhome-webui-patch.py` and an `/etc/init.d/adguardhome-webui` boot
script, run `sh remove-old-patch.sh` first. It removes those files and their
`sysupgrade.conf` entries and tries to restore the stock `config.js`. If that
restore fails, nothing breaks: the plugin detects the old button and won't add a
second one.

## Building

**Without the SDK:** with apk-tools v3 installed (`apk mkpkg`):

```sh
./build.sh                       # or: APK=/path/to/apk ./build.sh
# output: dist/luci-app-adguardhome-webui-<version>.apk
```

**With the OpenWrt 25.12 SDK:**

```sh
cp -r luci-app-adguardhome-webui <sdk>/package/
cd <sdk>
./scripts/feeds update luci && ./scripts/feeds install luci-base luci-app-adguardhome
make package/luci-app-adguardhome-webui/compile V=s
```

## License

GPL-2.0-only, the same as `luci-app-adguardhome`. See [LICENSE](LICENSE).

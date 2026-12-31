'use strict';
'require view';
'require rpc';
'require view.adguardhome.config as stockView';

/*
 * Wrapper for the stock luci-app-adguardhome page.
 *
 * LuCI instantiates a view as soon as it is required, so requiring
 * view.adguardhome.config above renders the stock page into #view exactly
 * as if it had been opened directly (its own Save/Apply buttons, status
 * polling, etc). This view does not render anything itself; it waits for
 * the stock form to appear and adds a "Web Interface" row to it.
 *
 * Nothing on disk belonging to luci-app-adguardhome is modified, so package
 * upgrades of luci-app-adguardhome cannot break or undo this.
 */

const ROW_ID = 'adguardhome-webui-row';

const callUrlInfo = rpc.declare({
	object: 'luci.adguardhome-webui',
	method: 'getUrlInfo',
	expect: { }
});

function buildUrl(info) {
	if (info?.override)
		return info.override;

	const scheme = info?.scheme || 'http';
	const port = +info?.port || 3000;
	const host = window.location.hostname;
	const hostPart = host.indexOf(':') !== -1 ? '[' + host + ']' : host;
	const isDefault = (scheme === 'https' && port === 443) || (scheme === 'http' && port === 80);

	return scheme + '://' + hostPart + (isDefault ? '' : ':' + port) + '/';
}

function alreadyHasButton(root) {
	if (document.getElementById(ROW_ID))
		return true;

	/* Older string-patched config.js may still carry its own button. */
	for (const a of root.querySelectorAll('a.cbi-button'))
		if (a.textContent.trim() === _('Open AdGuard Home'))
			return true;

	return false;
}

function inject(root, url) {
	if (alreadyHasButton(root))
		return true;

	const section = root.querySelector('.cbi-map .cbi-section');
	if (!section)
		return false;

	const target = section.querySelector('.cbi-section-node') || section;

	target.appendChild(E('div', { 'class': 'cbi-value', 'id': ROW_ID }, [
		E('label', { 'class': 'cbi-value-title' }, _('Web Interface')),
		E('div', { 'class': 'cbi-value-field' }, [
			E('a', {
				'class': 'btn cbi-button cbi-button-action',
				'href': url,
				'target': '_blank',
				'rel': 'noopener noreferrer'
			}, _('Open AdGuard Home')),
			E('div', { 'class': 'cbi-value-description' }, url)
		])
	]));

	return true;
}

return view.extend({
	/* Deliberately not calling super: the stock view owns #view. */
	__init__() {
		const root = document.getElementById('view');
		if (!root)
			return;

		const urlPromise = L.resolveDefault(callUrlInfo(), {}).then(buildUrl);

		urlPromise.then((url) => {
			if (inject(root, url))
				return;

			const observer = new MutationObserver(() => {
				if (inject(root, url))
					observer.disconnect();
			});

			observer.observe(root, { childList: true, subtree: true });

			/* Give up quietly if the stock page never renders a form. */
			window.setTimeout(() => observer.disconnect(), 60000);
		});
	},

	render() {
		return null;
	}
});

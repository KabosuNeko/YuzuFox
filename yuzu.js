// YuzuFox: promotions that policies.json cannot turn off.

// about:addons: the Recommendations page and the suggestions in the extension list
pref("extensions.getAddons.showPane", false);
pref("extensions.htmlaboutaddons.recommendations.enabled", false);

// about:protections: the mobile app card and the VPN banner
pref("browser.contentblocking.report.show_mobile_app", false);
pref("browser.vpn_promo.enabled", false);

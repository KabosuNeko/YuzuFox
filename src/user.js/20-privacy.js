// -----------------------------------------------------------------------------
// PRIVACY
// -----------------------------------------------------------------------------

// [SOURCE: Betterfox] [NOTE: enable HTTPS-Only mode]
user_pref("dom.security.https_only_mode", true);

// [SOURCE: Arkenfox] [NOTE: disable HTTP background probe]
user_pref("dom.security.https_only_mode_send_http_background_request", false);

// [SOURCE: Betterfox] [NOTE: ETP strict mode (enables FPP on known tracking lists without breaking canvas globally)]
user_pref("browser.contentblocking.category", "strict");

// [SOURCE: YuzuFox] [NOTE: keep Mozilla's fixes for major site breakage in Strict mode, which setting the category from user.js turns off]
user_pref("privacy.trackingprotection.allow_list.baseline.enabled", true);

// [SOURCE: Betterfox] [NOTE: send Global Privacy Control signal (matches the Betterfox crowd's Sec-GPC header)]
user_pref("privacy.globalprivacycontrol.enabled", true);

// [SOURCE: Arkenfox + Betterfox] [NOTE: disable CSP reporting]
user_pref("security.csp.reporting.enabled", false);

// [SOURCE: Arkenfox + Betterfox] [NOTE: disable search and form history]
user_pref("browser.formfill.enable", false);

// [SOURCE: YuzuFox] [NOTE: disable address and credit card autofill]
user_pref("extensions.formautofill.addresses.enabled", false);
user_pref("extensions.formautofill.creditCards.enabled", false);

// [SOURCE: Arkenfox + Betterfox] [NOTE: disable formless and private browsing password capture]
user_pref("signon.formlessCapture.enabled", false);
user_pref("signon.privateBrowsingCapture.enabled", false);

// [SOURCE: Arkenfox] [NOTE: disable password autofill]
user_pref("signon.autofillForms", false);

// [SOURCE: Arkenfox + Betterfox] [NOTE: block cross-origin subresource HTTP auth prompts]
user_pref("network.auth.subresource-http-auth-allow", 1);

// [SOURCE: Betterfox] [NOTE: preserve pasted text without truncation]
user_pref("editor.truncate_user_pastes", false);

// [SOURCE: Arkenfox + Betterfox] [NOTE: always show Punycode for IDNs]
user_pref("network.IDN_show_punycode", true);

// [SOURCE: Arkenfox + Betterfox] [NOTE: disable PDF.js scripting]
user_pref("pdfjs.enableScripting", false);

// [SOURCE: Betterfox] [NOTE: use BeaconDB for geolocation]
user_pref("geo.provider.network.url", "https://beacondb.net/v1/geolocate");


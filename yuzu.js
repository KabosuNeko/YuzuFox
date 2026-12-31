// YuzuFox: what policies.json cannot do. These are defaults, so Settings and about:config still win.

// --- Speed ---
// Load more files at once from HTTP/1.1 servers
pref("network.http.max-persistent-connections-per-server", 10);
// Keep more canvas images on the GPU (MB). Pages that draw hundreds of images overflow the default 256
pref("gfx.canvas.accelerated.cache-size", 512);
// Unload unused tabs when memory is almost full. Windows does this already, Linux does not
pref("browser.tabs.unloadOnLowMemory", true);

// --- Promotions ---
pref("extensions.getAddons.showPane", false);
pref("extensions.htmlaboutaddons.recommendations.enabled", false);
pref("browser.contentblocking.report.show_mobile_app", false);
pref("browser.urlbar.trending.featureGate", false);
pref("browser.urlbar.groupLabels.enabled", false);
pref("browser.aboutConfig.showWarning", false);
pref("sidebar.visibility", "hide-launcher");

// --- Privacy ---
// Strict tracking protection is in policies.json, because it cannot be a default here
// Ask websites not to sell or share your data
pref("privacy.globalprivacycontrol.enabled", true);
// Do not tick "send report" for you when a tab crashes
pref("browser.tabs.crashReporting.sendReport", false);
// Do not send what you type in the address bar to the search engine
pref("browser.search.suggest.enabled", false);
// Do not save what you type into forms and search boxes
pref("browser.formfill.enable", false);
// Fill in saved passwords only after a click, so scripts on a page cannot read them before
pref("signon.autofillForms", false);
// Do not offer to save passwords from private windows or pages without a login form
pref("signon.formlessCapture.enabled", false);
pref("signon.privateBrowsingCapture.enabled", false);

// --- Security ---
// Do not let embedded content from other sites ask for a login
pref("network.auth.subresource-http-auth-allow", 1);
// Show details on certificate errors
pref("browser.xul.error_pages.expert_bad_cert", true);

// --- Downloads ---
pref("browser.download.manager.addToRecentDocs", false);
pref("browser.download.alwaysOpenPanel", false);
pref("browser.download.open_pdf_attachments_inline", true);

// --- Interface ---
// Allow userChrome.css and userContent.css
pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
// Tabs: open next to the current one, keep the window when the last one closes
pref("browser.tabs.insertAfterCurrent", true);
pref("browser.tabs.closeWindowWithLastTab", false);
pref("browser.tabs.loadUILinkInTab", true);
pref("browser.tabs.loadUILinkInBackground", true);
pref("browser.bookmarks.openInTabClosesMenu", false);
// Find in page: highlight every match and dim the rest
pref("findbar.highlightAll", true);
pref("findbar.modalHighlight", true);
pref("view_source.wrap_long_lines", true);
// Keep text you copied when an editor would otherwise cut a long paste
pref("editor.truncate_user_pastes", false);
// Linux: middle-click scrolls, Alt alone does not open the menu
pref("general.autoScroll", true);
pref("browser.tabs.searchclipboardfor.middleclick", false);
pref("ui.key.menuAccessKeyFocuses", false);
// Block every video that starts by itself, not only those with sound
pref("media.autoplay.default", 5);

// --- Smooth scrolling ---
pref("general.smoothScroll.msdPhysics.enabled", true);
pref("general.smoothScroll.msdPhysics.continuousMotionMaxDeltaMS", 12);
pref("general.smoothScroll.msdPhysics.motionBeginSpringConstant", 200);
pref("general.smoothScroll.msdPhysics.regularSpringConstant", 250);
pref("general.smoothScroll.msdPhysics.slowdownMinDeltaMS", 25);
pref("general.smoothScroll.msdPhysics.slowdownMinDeltaRatio", "2.0");
pref("general.smoothScroll.msdPhysics.slowdownSpringConstant", 250);
// Scroll three times as far per wheel step (percent)
pref("mousewheel.default.delta_multiplier_y", 300);

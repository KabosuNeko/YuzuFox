// -----------------------------------------------------------------------------
// STARTUP & QUIET SESSION
// -----------------------------------------------------------------------------

// [SOURCE: Betterfox] [NOTE: write session state every 60 seconds]
user_pref("browser.sessionstore.interval", 60000);

// [SOURCE: Betterfox] [NOTE: load pinned tabs on demand when restoring session]
user_pref("browser.sessionstore.restore_pinned_tabs_on_demand", true);

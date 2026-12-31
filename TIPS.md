# Tips

What each setting does, and what to do when something goes wrong. Costs are listed only where there is one.

## Preferences

These are the defaults in `yuzu.js`. You can change all of them in `about:config`.

### Speed

| Preference | What it does | Cost |
| :--- | :--- | :--- |
| `network.http.max-persistent-connections-per-server` | Loads up to 10 files at once from an HTTP/1.1 server, not 6. A page with 60 files loaded 15% sooner | No gain over HTTP/2 |
| `gfx.canvas.accelerated.cache-size` | Keeps 512 MB of canvas images on the GPU, not 256. Pages with hundreds of images stay smooth | More GPU memory, and canvas text can draw slower |
| `browser.tabs.unloadOnLowMemory` | Unloads unused tabs when memory is almost full. Windows already does this | An unloaded tab loads again when you return to it |

### Promotions

| Preference | What it does | Cost |
| :--- | :--- | :--- |
| `extensions.getAddons.showPane`, `extensions.htmlaboutaddons.recommendations.enabled` | Hides recommended add-ons | |
| `browser.contentblocking.report.show_mobile_app` | Hides the mobile app banner in `about:protections` | |
| `browser.urlbar.trending.featureGate` | Hides trending searches | |
| `browser.urlbar.groupLabels.enabled` | Hides headings such as "Firefox Suggest" in the address bar | |
| `browser.aboutConfig.showWarning` | Skips the warning page of `about:config` | |
| `sidebar.visibility` | Hides the strip of sidebar icons | Open the sidebar from the toolbar or a shortcut |

### Privacy

| Preference | What it does | Cost |
| :--- | :--- | :--- |
| `privacy.globalprivacycontrol.enabled` | Asks websites not to sell or share your data | Websites can see it, and many ignore it |
| `browser.tabs.crashReporting.sendReport` | Leaves "send report" unticked when a tab crashes | |
| `browser.search.suggest.enabled` | Does not send what you type to the search engine before you press Enter | No search suggestions |
| `browser.formfill.enable` | Does not remember what you type into forms and search boxes | |
| `signon.autofillForms` | Fills in passwords saved in Firefox only after you click the field. Other password managers are not affected | One more click to log in |
| `signon.formlessCapture.enabled`, `signon.privateBrowsingCapture.enabled` | Does not offer to save passwords from private windows or pages without a login form | Add those in `about:logins` |

### Security

| Preference | What it does | Cost |
| :--- | :--- | :--- |
| `network.auth.subresource-http-auth-allow` | Content from another site cannot open a login prompt that looks like it belongs to the page | A page that relies on it will not load that content |
| `browser.xul.error_pages.expert_bad_cert` | Shows the details on certificate error pages right away | The button to continue is one click closer too |

### Downloads, interface, and scrolling

These are my taste.

| Preference | What it does | Cost |
| :--- | :--- | :--- |
| `browser.download.manager.addToRecentDocs` | Keeps downloads out of the system's recent files | |
| `browser.download.alwaysOpenPanel` | Does not open the download panel for every download | |
| `browser.download.open_pdf_attachments_inline` | Opens PDF files in Firefox even when the website asks to download them | One more click to save |
| `toolkit.legacyUserProfileCustomizations.stylesheets` | Loads `userChrome.css` and `userContent.css` | |
| `browser.tabs.insertAfterCurrent` | Opens new tabs next to the current one | |
| `browser.tabs.closeWindowWithLastTab` | Keeps the window when you close the last tab | |
| `browser.tabs.loadUILinkInTab`, `browser.tabs.loadUILinkInBackground`, `browser.bookmarks.openInTabClosesMenu` | Opens bookmarks and history in background tabs, and keeps the bookmark menu open after a middle-click or Ctrl-click | |
| `findbar.highlightAll`, `findbar.modalHighlight` | Find in page marks every match and dims the rest | |
| `view_source.wrap_long_lines` | Wraps long lines in View Source | |
| `editor.truncate_user_pastes` | Does not cut text you paste into a field with a length limit | You shorten it yourself |
| `general.autoScroll`, `browser.tabs.searchclipboardfor.middleclick` | Middle-click scrolls the page, and on the new tab button does not search for the clipboard text. Already so on Windows | |
| `ui.key.menuAccessKeyFocuses` | Pressing Alt alone does not open the menu bar | Use F10 |
| `media.autoplay.default` | Blocks every video that starts by itself, not only those with sound | You click play |
| `general.smoothScroll.msdPhysics.*` | Scrolls with a softer, longer motion | The page stops about 880 ms after a wheel step, not 200 ms |
| `mousewheel.default.delta_multiplier_y` | Scrolls three times as far per step | Also applies to touchpads. Maps can move too fast |

For Firefox's own scrolling, set `general.smoothScroll.msdPhysics.enabled` to `false` and `mousewheel.default.delta_multiplier_y` to `100`.

## Policies

These are in `policies.json`. Telemetry, studies, tracking protection, the Terms of Use, the "What's New" page, and the default browser check are locked: you cannot change them in Settings. [Mozilla's reference](https://firefox-admin-docs.mozilla.org/reference/policies/) describes each policy.

| Policy | What it does | Cost |
| :--- | :--- | :--- |
| `DefaultSerialGuardSetting` | Keeps Web Serial available, which Firefox turns off when any policy file exists. Firefox still asks before a website can use a device | |
| `DisableTelemetry` | Turns off usage data | |
| `DisableFirefoxStudies` | No studies | |
| `DisableRemoteImprovements` | No feature rollouts between updates | You can miss a fix sent that way |
| `SkipTermsOfUse` | Skips the Terms of Use and Privacy Notice at startup | Firefox records them as accepted |
| `OverridePostUpdatePage` | No "What's New" tab after an update | |
| `DontCheckDefaultBrowser` | Does not ask to be the default browser | |
| `NoDefaultBookmarks` | New profiles start without Mozilla's bookmarks | |
| `EnableTrackingProtection` | Sets tracking protection to [Strict](#standard-or-strict), with Mozilla's fixes for broken sites | A page can break now and then |
| `AIControls` | Blocks AI features, except translation | Also blocks speech recognition and image descriptions in PDF files. Allow them in Settings, under **AI Controls** |
| `SearchEngines` | Makes DuckDuckGo the default. Adds Startpage (type `sp` and a space) and DuckDuckGo Lite (`dl`) | |
| `FirefoxSuggest` | No Firefox Suggest results in the address bar | |
| `FirefoxHome` | Removes sponsored tiles, stories, weather, and widgets from the new tab page | |
| `UserMessaging` | No onboarding, tips, or Mozilla product pages | The Firefox Labs page is gone too |
| `ExtensionSettings` | Installs uBlock Origin, also in private windows. You can turn it off | About 6% lower Speedometer score |

## Left out on purpose

| Idea | Why not |
| :--- | :--- |
| Turn off the disk cache | A page loaded three times slower after a restart |
| Raise the canvas cache to 4096 MB | Drew images three times slower than 512 MB |
| Compile JavaScript earlier | About 7% lower Speedometer score |
| Force video decoding on the GPU | Firefox already does it where the driver works |
| Turn off Safe Browsing | You lose warnings about phishing and malware |
| HTTPS-Only mode | Firefox already tries HTTPS first |
| Set uBlock's filter lists | A policy would undo your own choice at every start |

## Standard or Strict

YuzuFox sets Firefox's own **Strict** mode, in all windows. It:

- blocks known trackers, also where uBlock Origin is off
- removes tracking codes from links
- does not tell a website the full address of the page you came from
- deletes data of sites that only redirect you. A login service you only pass through can forget you
- shows websites fewer CPU cores and, on Windows, Ubuntu, and Fedora, fewer fonts

When Mozilla adds something to Strict, you get it with the Firefox update.

**If a website breaks,** click the shield in the address bar and turn protection off for that site. This should be rare, because Mozilla's fixes for broken sites stay on.

**Settings shows Strict, but you cannot change it there.** Firefox accepts Strict from a configuration file only if it is locked. To choose for yourself, close Firefox, delete the `EnableTrackingProtection` block from [`policies.json`](#installation-details), and start Firefox again. It goes back to Standard. The installers put the block back when you update; pacman keeps your version.

## uBlock Origin

The default lists are enough for most people. To add one, open uBlock's dashboard, go to **Filter lists**, tick it, and click **Apply changes**.

- **EasyList/uBO – Cookie Notices** hides cookie banners. A site that waits for your answer can stop working.
- **Regions, languages** has lists for local ads, for example **ABPVN List** for Vietnamese. uBlock turns one on by itself only if it matches the language of Firefox.

Do not install a second ad blocker.

**If a website breaks,** click uBlock's icon, then the power button, and reload. If that helps, turn off the list you added last.

## Settings Older Versions Changed

YuzuFox 162.0.2 and older set about 190 preferences. Many now go back to Firefox's defaults. To keep the most noticeable ones, put these in your own `user.js`:

```js
user_pref("dom.security.https_only_mode", true);                 // HTTPS-Only mode
user_pref("extensions.formautofill.addresses.enabled", false);   // No address autofill
user_pref("extensions.formautofill.creditCards.enabled", false); // No card autofill
// Do not send details of downloaded programs to Google. Firefox then misses new malware
user_pref("browser.safebrowsing.downloads.remote.enabled", false);
```

Google and Bing stay hidden until you click **Restore Default Search Engines** in `about:preferences#search`.

### Remove leftover values

Old values can stay in your profile. The installers clean them up when they find the old `user.js`. If you use the AUR package, or that file is already gone, close Firefox and run this once ([download the script first](README.md#install)):

```bash
bash install.sh --reset-prefs                                          # Linux
powershell -ExecutionPolicy Bypass -File .\install.ps1 -ResetPrefs     # Windows
```

It saves the original as `prefs.js.yuzubak`, removes YuzuFox's old `user.js`, and turns `user-overrides.js` into your own `user.js`. A setting you chose yourself is reset too if an older YuzuFox set the same value, so check password saving, notifications, location, and the home page afterwards.

## Installation details

| | `policies.json` | `yuzu.js` |
| :--- | :--- | :--- |
| **Linux** | `/etc/firefox/policies/` | `/etc/firefox/defaults/pref/` |
| **Windows** | `Program Files\Mozilla Firefox\distribution\` | `Program Files\Mozilla Firefox\browser\defaults\preferences\` |

**Your own `user.js`** goes in your profile folder, which `about:support` shows. Restart Firefox after you change it.

**"Your browser is being managed by your organization."** Firefox says this about any `policies.json`. Nobody else controls your browser.

**Preview.** `bash install.sh --dry-run`, or `-DryRun` on Windows, shows what would be installed.

**Backups.** Files the installers replace are saved as `.yuzubak`, and uninstalling restores them. Updates keep the previous YuzuFox version as `.yuzuprev-<date>`, which you can delete.

**Windows.** Reinstalling Firefox deletes `policies.json`. Run the script again afterwards.

**Snap.** Not tested.

**CachyOS.** `yuzufox-git` replaces `cachyos-firefox-settings`, which turns Safe Browsing off. To use [`firefox-pure`](https://packages.cachyos.org/package/cachyos/x86_64/firefox-pure), install `yuzufox-git` first, because `firefox-pure` pulls in that package by default. Its security updates can arrive later than those of `firefox`.

**NVIDIA on Linux.** Firefox turns hardware video decoding off there. If yours works, for example with `nvidia-vaapi-driver`, add this to your `user.js`, and remove it if videos crash or look broken:

```js
user_pref("media.hardware-video-decoding.force-enabled", true);
```

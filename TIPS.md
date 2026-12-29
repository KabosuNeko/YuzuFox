# Tips

The [README](README.md) is the short version. This page has the reasons, the numbers, and the fixes.

- [Why these preferences](#why-these-preferences)
- [Why not more](#why-not-more)
- [Standard or Strict](#standard-or-strict)
- [uBlock Origin](#ublock-origin)
- [Settings Older Versions Changed](#settings-older-versions-changed)
- [Installation details](#installation-details)
- [Everyday tips](#everyday-tips)
- [Development](#development)

## Why these preferences

A preference stays in `yuzu.js` when its value differs from Firefox's default, Firefox still reads it, and it has a benefit we can measure or a reason we can state. The tables compare with Firefox 162.0.2, on Linux unless a row says otherwise.

The Evidence column uses three words:

- **Measured**: we tested it. The numbers are in [Measurements](#measurements) or the linked commit.
- **Source**: the reason follows from what Firefox's code does. The link shows the code.
- **Taste**: no evidence that it is better, only personal preference. A link shows what it does.

### Speed

| Preference | What it changes | Why | Cost | Evidence |
| :--- | :--- | :--- | :--- | :--- |
| `network.http.max-persistent-connections-per-server` | Downloads up to 10 files at once from an HTTP/1.1 server, not 6 | Our test page with many small files loaded sooner | More load on that server. No gain over HTTP/2 in our test | Measured. [Default][conn] |
| `gfx.canvas.accelerated.cache-size` | Keeps up to 512 MB of canvas images on the GPU, not 256 | Our test page with hundreds of images stayed smooth | More GPU memory. Canvas text drawn afterwards was slower | Measured. [2255134], [default][canvas] |
| `browser.tabs.unloadOnLowMemory` | Unloads unused tabs when memory is almost full. Already on in Windows, off on Linux | Firefox gives memory back before the system runs out | An unloaded tab loads again when you return to it | Measured. [5d7dba7], [how it works][unloaddoc] |

### Promotions

| Preference | What it changes | Why | Cost | Evidence |
| :--- | :--- | :--- | :--- | :--- |
| `extensions.getAddons.showPane`, `extensions.htmlaboutaddons.recommendations.enabled` | Hides recommended add-ons in `about:addons` | They are promotions | You look for add-ons yourself | Source: [page][showpane], [list][recs] |
| `browser.contentblocking.report.show_mobile_app` | Hides the mobile app banner in `about:protections` | It is a promotion | None found | [Source][mobile] |
| `browser.urlbar.trending.featureGate` | Hides trending searches from your search engine | They are not your searches | None found. Matters only in a separate search bar or if you turn search suggestions on | [Source][trending] |
| `browser.urlbar.groupLabels.enabled` | Hides headings such as "Firefox Suggest" between address bar results | A shorter list | Result types are harder to tell apart | **Taste**. [Source][labels] |
| `browser.aboutConfig.showWarning` | Skips the warning page of `about:config` | One click less | No reminder that you can break things there | **Taste**. [Default][acwarn] |
| `sidebar.visibility` | Hides the strip of sidebar icons | More room for the page | Open the sidebar from the toolbar or a shortcut | **Taste**. [Values][sidebar] |

### Privacy

| Preference | What it changes | Why | Cost | Evidence |
| :--- | :--- | :--- | :--- | :--- |
| `privacy.fingerprintingProtection` | Uses the fingerprinting protection of private windows in normal windows too | Websites see 8 or 4 CPU cores instead of the real number. On Windows, Ubuntu, and Fedora they also see fewer fonts; on Arch and CachyOS that part [does nothing][fonts] | Websites may use fewer cores, and cannot use fonts you installed where fonts are hidden | Measured. [71aceb5], [targets][fpp], [cores][hw] |
| `browser.search.suggest.enabled` | Does not send what you type to the search engine before you press Enter | Half-typed text stays on your computer | No search suggestions | [Source][allowsug] |
| `browser.formfill.enable` | Does not remember what you type into forms and search boxes | Others who use the computer cannot see it | You type it again | Source: [default][formfill] |
| `signon.formlessCapture.enabled`, `signon.privateBrowsingCapture.enabled` | Offers less often to save passwords from pages without a login form, and never from private windows | Fewer wrong or unwanted saved logins | Add those logins by hand in `about:logins` | Source: [no form][formless], [private][pbcapture] |

### Security

| Preference | What it changes | Why | Cost | Evidence |
| :--- | :--- | :--- | :--- | :--- |
| `network.auth.subresource-http-auth-allow` | Content embedded from another site cannot open a login prompt | You could mistake it for the login of the page you are on. Firefox already blocks this for images | A page that relies on such a prompt will not load that content | [Source][auth] |
| `browser.xul.error_pages.expert_bad_cert` | Shows the details on certificate error pages right away | You see what is wrong without a click | The button to continue is one click closer too | **Taste**. [Source][badcert] |

### Downloads

| Preference | What it changes | Why | Cost | Evidence |
| :--- | :--- | :--- | :--- | :--- |
| `browser.download.manager.addToRecentDocs` | Does not add downloads to the system's list of recent files | The list stays yours | You will not find them there | **Taste**. [Source][recent] |
| `browser.download.alwaysOpenPanel` | Does not open the download panel for every download | Less in the way | Watch the toolbar button instead | **Taste**. [Default][panel] |
| `browser.download.open_pdf_attachments_inline` | Opens PDF files in Firefox even when the website asks to download them | Read first, save if you need to | One more click to save | **Taste**. [Bug 1772569][bugpdf], [source][pdf] |

### Interface

All of this is taste.

| Preference | What it changes | Why | Cost | Evidence |
| :--- | :--- | :--- | :--- | :--- |
| `toolkit.legacyUserProfileCustomizations.stylesheets` | Loads `userChrome.css` and `userContent.css` | Lets you restyle Firefox | Your styles can break after an update | **Taste**. [Default][chrome] |
| `browser.tabs.insertAfterCurrent` | New tabs open next to the current one | Related tabs stay together | New tabs are not at the end | **Taste**. [Default][insert] |
| `browser.tabs.closeWindowWithLastTab` | Closing the last tab keeps the window | No accidental exit | Close the window itself to quit | **Taste**. [Default][closewin] |
| `browser.tabs.loadUILinkInTab`, `browser.tabs.loadUILinkInBackground`, `browser.bookmarks.openInTabClosesMenu` | Bookmarks and history open in background tabs, and the bookmark menu stays open after a middle-click or Ctrl-click | Open several in a row | You switch to the tab yourself | **Taste**. [Source][uilink], [background][uibg], [menu][bmmenu] |
| `findbar.highlightAll`, `findbar.modalHighlight` | Find in page marks every match and dims the rest | Matches are easier to spot | The page is darker while you search | **Taste**. [All][findall], [dimming][findmodal] |
| `view_source.wrap_long_lines` | Wraps long lines in View Source | No sideways scrolling | Lines no longer match the file | **Taste**. [Default][wrap] |
| `editor.truncate_user_pastes` | Does not cut text you paste into a field with a length limit | You see that the text is too long, instead of losing the end | You shorten it yourself | **Taste**. [Source][paste] |
| `general.autoScroll`, `browser.tabs.searchclipboardfor.middleclick` | Middle-click scrolls the page, and middle-click on the new tab button does not search for the clipboard text. Already so on Windows | Same behavior on both systems | The new tab button no longer opens what you copied | **Taste**. [Scrolling][autoscroll], [button][middle] |
| `ui.key.menuAccessKeyFocuses` | Pressing Alt alone does not open the menu bar | No accidental menu | Use F10 | **Taste**. [Source][alt] |
| `media.autoplay.default` | Blocks every video that starts by itself. Firefox blocks only those with sound | Nothing moves until you want it to | You click play, also on sites where silent videos are useful | **Taste**. [Values][autoplay] |

### Smooth scrolling

| Preference | What it changes | Why | Cost | Evidence |
| :--- | :--- | :--- | :--- | :--- |
| `general.smoothScroll.msdPhysics.` `enabled`, `continuousMotionMaxDeltaMS`, `motionBeginSpringConstant`, `regularSpringConstant`, `slowdownMinDeltaMS`, `slowdownMinDeltaRatio`, `slowdownSpringConstant` | Scrolls with a softer, longer motion | It feels smoother to me | The page stops later: about 880 ms after one wheel step, against about 200 ms by default | **Taste**. [Defaults][msd], [source][msdcode] |
| `mousewheel.default.delta_multiplier_y` | Scrolls three times as far per step | Less turning of the wheel | It also applies to touchpads, and websites can see the larger steps. Maps and other pages that use the wheel can move too fast | **Taste**. [Default][wheel], [source][wheelcode] |

To go back, open `about:config` and set `general.smoothScroll.msdPhysics.enabled` to `false`, and `mousewheel.default.delta_multiplier_y` to `100`.

### Policies

`policies.json` keeps the removal of promotions, telemetry, and AI in one place. Each name links to Mozilla's reference. Unlike `yuzu.js`, a policy can lock a setting: telemetry, studies, the Terms of Use, the "What's New" page, and the default browser check cannot be changed in Settings.

| Policy | What it does | Cost | Code |
| :--- | :--- | :--- | :--- |
| [`DefaultSerialGuardSetting`][d_DefaultSerialGuardSetting] | Keeps Web Serial available. Firefox turns it off when any policy file exists, and websites can see that. Firefox still asks before a website can use a device | None found | [Reason][serial], [policy][p_DefaultSerialGuardSetting] |
| [`DisableTelemetry`][d_DisableTelemetry] | Turns off usage data and locks it | Mozilla does not learn how you use Firefox | [Source][p_DisableTelemetry] |
| [`DisableFirefoxStudies`][d_DisableFirefoxStudies] | No studies, no recommended extensions or features | You do not take part in tests | [Source][p_DisableFirefoxStudies] |
| [`DisableRemoteImprovements`][d_DisableRemoteImprovements] | Turns off feature rollouts between updates | You can miss a fix sent that way | [Source][p_DisableRemoteImprovements] |
| [`SkipTermsOfUse`][d_SkipTermsOfUse] | Skips the Terms of Use and Privacy Notice at startup | Firefox records them as accepted without showing them | [Source][p_SkipTermsOfUse] |
| [`OverridePostUpdatePage`][d_OverridePostUpdatePage] | No "What's New" tab after an update | You do not see what changed | [Source][p_OverridePostUpdatePage] |
| [`DontCheckDefaultBrowser`][d_DontCheckDefaultBrowser] | Does not ask to be the default browser | Set it yourself in Settings | [Source][p_DontCheckDefaultBrowser] |
| [`NoDefaultBookmarks`][d_NoDefaultBookmarks] | New profiles start without Mozilla's bookmarks | None found | [Source][p_NoDefaultBookmarks] |
| [`AIControls`][d_AIControls] | Blocks AI features until you allow them. Translation stays | This includes the chatbot, link previews, tab group suggestions, speech recognition, and image descriptions in PDF files | [Source][p_AIControls] |
| [`SearchEngines`][d_SearchEngines] | Makes DuckDuckGo the default. Adds Startpage and DuckDuckGo Lite | Results differ from Google's. **Taste** | [Source][p_SearchEngines] |
| [`FirefoxSuggest`][d_FirefoxSuggest] | No Firefox Suggest results in the address bar | No unsponsored ones either | [Source][p_FirefoxSuggest] |
| [`FirefoxHome`][d_FirefoxHome] | Removes sponsored tiles, stories, weather, and widgets from the new tab page | Turn on what you miss in the page's settings | [Source][p_FirefoxHome] |
| [`UserMessaging`][d_UserMessaging] | No onboarding, tips, or Mozilla product pages | You find new features yourself. The Firefox Labs page is gone too | [Source][p_UserMessaging] |
| [`ExtensionSettings`][d_ExtensionSettings] | Installs uBlock Origin, also in private windows. You can turn it off | About 6% lower Speedometer score in our test | [Source][p_ExtensionSettings] |

### Measurements

Firefox 162.0.2 on one laptop (Intel i5-12450H, 16 GB, Linux), December 2026. The numbers describe that laptop, not yours. The canvas rows ran on its Intel GPU, the others without a real GPU. The canvas results are summarized in [2255134]; raw results are not in this repository.

| Test | Before | After |
| :--- | :--- | :--- |
| 10 connections: first load of a page with 60 files over HTTP/1.1 | 397 ms and 396 ms | 335 ms and 336 ms, 15% less. Over HTTP/2: no change |
| Disk cache turned **off**: load after a restart | 121 ms | 389 ms |
| uBlock Origin added: Speedometer 3.1, higher is better | 26.8 | 25.1 |
| Canvas cache 512: 400 images of 512x512, per frame | about 120 ms | 7.5 ms |
| Canvas cache 512: text drawn after those images, per frame | 3 ms | **12 ms** |
| Smooth scrolling: time until the page stops after one wheel step | about 200 ms | **about 880 ms** |
| Fingerprinting protection: CPU cores a website sees | 12 | 8 |

The connection row is this preference alone. Runs with the rest of YuzuFox on top took 21% to 24% less, and one odd run 34%.

In Speedometer, YuzuFox and default Firefox scored the same when both had uBlock Origin. We do not claim that YuzuFox uses less memory: our runs disagreed too much.

## Why not more

We tried or read about these and left them out.

| Idea | Why not | Evidence |
| :--- | :--- | :--- |
| Turn off the disk cache | Pages load again from the network after every restart, about three times slower in our test | [Measured](#measurements) |
| Raise the canvas cache to 4096 MB | Drew images three times slower than 512 MB in our test | [2255134] |
| Compile JavaScript earlier | Lower [JIT thresholds][jit] scored about 7% less in Speedometer: 21.7 instead of 23.3 | Measured on the same laptop, in a separate run |
| Force video decoding on the GPU | Firefox does it already, except on drivers it knows to be broken and on NVIDIA under Linux | [Source][gfxinfo] |
| Other cache and network changes from older versions | No difference in Speedometer or on the 60-file page | Measured on the same laptop |
| Keep files you open in the temporary folder | If you edit such a file and save it, the changes can be gone after a restart | [Source][tmpdir] |
| Global Privacy Control in normal windows | Websites can see it, and default Firefox sends it only in private windows | [71aceb5] |
| Turn off Safe Browsing | You lose warnings about phishing and malware | [What it checks for downloads][apprep] |
| HTTPS-Only mode | Firefox already tries HTTPS first. HTTPS-Only adds a warning page for the rest | [Source][httpsfirst] |
| Set uBlock's filter lists | It undoes your own choice at every start | [Below](#why-yuzufox-does-not-set-these-for-you) |

If you want one of them anyway, add it to your own `user.js`. For example, to turn on Global Privacy Control, which asks websites not to sell or share your data:

```js
user_pref("privacy.globalprivacycontrol.enabled", true);
```

## Standard or Strict

Tracking protection stays at Standard, Firefox's default. YuzuFox already turns on one part of Strict, the fingerprinting protection, and uBlock Origin blocks most trackers.

Strict still adds things that YuzuFox does not turn on. It [does the following][strict] in all windows:

- blocks known trackers, including social media and email trackers, from Firefox's own list and a second, stricter one
- stops a website from asking for the full address of the page you came from
- removes tracking codes from links
- clears data of sites that only redirect you ("bounce trackers")

**Choose Standard** if you want websites to work. On 17 popular websites, Strict blocked little beyond uBlock Origin, but that little included Facebook, AddToAny, and OneSignal scripts. This was a small sample.

**Choose Strict** if you want a second layer and do not mind fixing a page now and then: `about:preferences#privacy`. It breaks less than it used to: Firefox keeps a list of exceptions, called [Fix major site issues][strictex], and it is on by default. If a site still breaks, click the shield in the address bar and turn protection off for that site.

Firefox can add slight noise when a website reads back a canvas image. That is [part of Standard][bfpp], so turning off `privacy.fingerprintingProtection` does not remove it. If an image editor shows wrong colors, setting `privacy.baselineFingerprintingProtection` to `false` as well should help, but we have not tested it.

## uBlock Origin

The default lists should be enough for most people. They already [block ads, trackers, and known malicious sites][ubassets]. On ten popular websites, five of them Vietnamese, the lists below made little difference except for cookie banners. This was a small sample.

To add a list, open uBlock's dashboard, go to **Filter lists**, tick it, and click **Apply changes**.

| List | Turn it on if | Cost |
| :--- | :--- | :--- |
| **AdGuard/uBO – URL Tracking Protection** | You want tracking codes removed from links | None seen on the ten sites. We did not test links with tracking codes |
| **EasyList/uBO – Cookie Notices** | Cookie banners bother you. It hid two of the three we met | A site that waits for your answer can stop working |
| Your language, under **Regions, languages**, for example **ABPVN List** for Vietnamese | You still see ads on local sites. ABPVN blocked a few more requests on two of five Vietnamese sites | None seen |

At its first start, uBlock turns a regional list on by itself if it [matches the language of Firefox's interface][ublang]. An English Firefox does not get ABPVN.

Leave the others off unless something bothers you: lists for social widgets and annoyances can hide share buttons, comments, and support chat. One ad blocker is enough. uBlock's author [warns against adding a second one][ubreadme].

### Why YuzuFox does not set these for you

uBlock has no "only the first time" option for filter lists. A policy [writes its lists again][ubpolicy] at every start: in our test with uBlock 1.78.2, a list added by hand was gone after a restart. The defaults leave the choice with you.

### When a website breaks

1. Click uBlock's icon, then the power button, to turn it off for that site. Reload.
2. If that helps, turn off the list you added last, and turn uBlock on again for the site.

## Settings Older Versions Changed

YuzuFox 162.0.2 and older set about 190 preferences. Many now go back to Firefox's defaults. To keep the most noticeable ones, put these in a `user.js` in your profile folder (`about:support` shows it):

```js
user_pref("dom.security.https_only_mode", true);                 // HTTPS-Only mode
user_pref("signon.autofillForms", false);                        // Fill in passwords only after a click
user_pref("extensions.formautofill.addresses.enabled", false);   // No address autofill
user_pref("extensions.formautofill.creditCards.enabled", false); // No card autofill
```

Also different:

- Tracking protection goes from Strict back to Standard.
- Pinned tabs load at startup again.
- uBlock Origin keeps the extra lists that older versions turned on.
- Google and Bing stay hidden until you click **Restore Default Search Engines** in `about:preferences#search`.

### Download checks

When a downloaded program is not on Firefox's local lists, Firefox [sends][apprep] its address, name, size, and hash to Google Safe Browsing. Older versions turned that off. Google then learns less about your downloads, but Firefox no longer warns about new or unknown malware. Phishing and malware protection for websites stays on either way.

```js
user_pref("browser.safebrowsing.downloads.remote.enabled", false);
```

### Remove leftover values

Older versions put a `user.js` in your profile, and Firefox copied its values into `prefs.js`. The installers remove that `user.js`, turn `user-overrides.js` into your own `user.js`, and reset the old values. They save the original as `prefs.js.yuzubak`.

The AUR package cannot change profiles, and the installers can no longer tell once the old `user.js` is gone. In both cases, close Firefox and run this once. If you do not have the script, [download it first](README.md#install).

```bash
bash install.sh --reset-prefs                                          # Linux
powershell -ExecutionPolicy Bypass -File .\install.ps1 -ResetPrefs     # Windows
```

This also removes YuzuFox's old `user.js` (saved as `user.js.yuzuprev`) and turns `user-overrides.js` into your `user.js`, if they are still there. Otherwise it changes only `prefs.js`, and it keeps values that are also in your own `user.js`. If you chose a setting yourself and an older YuzuFox set the same value, it is reset too. Check password saving, notifications, location, and the home page afterwards. Do not delete `prefs.js`: it also holds your own settings.

## Installation details

| | `policies.json` | `yuzu.js` |
| :--- | :--- | :--- |
| **Does** | Removes promotions and AI, adds uBlock Origin and search engines | Everything else, as defaults you can change |
| **Linux** | `/etc/firefox/policies/` | `/etc/firefox/defaults/pref/` |
| **Windows** | `Program Files\Mozilla Firefox\distribution\` | `Program Files\Mozilla Firefox\browser\defaults\preferences\` |

Your own `user.js` belongs in your profile folder, which `about:support` shows. Restart Firefox after you change it. YuzuFox does not write to profiles, except to clean up after older versions.

**"Your browser is being managed by your organization."** Firefox says this in Settings about any `policies.json`. Nobody else controls your browser.

**Try it first.** `bash install.sh --dry-run` and `-DryRun` on Windows print the files that would be installed, without writing. `--yes` and `-Yes` skip the question when you uninstall. On Windows, `-ExecutionPolicy Bypass` allows only that one run.

**Backups.** The installers save files they replace as `.yuzubak`, and uninstalling restores them. When an update replaces YuzuFox's own files, the previous version stays next to them as `.yuzuprev-<date>`, in case you had edited it. Delete those when you no longer need them. Files that did not come from YuzuFox are left in place.

**Windows.** Reinstalling Firefox with its installer deletes `policies.json`. Run the script again afterwards.

**Snap and Flatpak.** Snap Firefox is allowed to read `/etc/firefox`, but we have not tested it. Flatpak Firefox reads [another folder][sysprefs], so YuzuFox does not work there.

**CachyOS.** `yuzufox-git` replaces `cachyos-firefox-settings`, which turns Safe Browsing off completely. [`firefox-pure`](https://packages.cachyos.org/package/cachyos/x86_64/firefox-pure) pulls in that package by default, so install `yuzufox-git` first, then run `sudo pacman -S firefox-pure` and answer `y` when pacman asks to replace `firefox`. It runs only on Wayland. Its updates, including security fixes, can arrive later than those of `firefox`; compare with `pacman -Si firefox firefox-pure`.

The `firefox` package comes with two settings that `firefox-pure` leaves to other packages: where to [find spelling dictionaries][dict], and to use the system language. If spell checking has no dictionary there, add these to your own `user.js`. We have not tested this with `firefox-pure`.

```js
user_pref("spellchecker.dictionary_path", "/usr/share/hunspell");
user_pref("intl.locale.requested", "");
```

## Everyday tips

**AI features.** Blocked, not locked. Allow the ones you want in Settings, under **AI Controls**.

**Search.** DuckDuckGo is the default. Pick another engine in `about:preferences#search`, and Firefox keeps your choice. Type `sp` or `dl` and a space before a search to use Startpage or DuckDuckGo Lite.

**DNS.** YuzuFox leaves DNS alone. Change it in `about:preferences#privacy`.

**Autoplay.** YuzuFox blocks every video that starts by itself. Change this for all sites in `about:preferences#privacy`, under **Autoplay**. To allow them on one site, click the permissions icon left of the address, find **Autoplay**, and choose **Allow Audio and Video**.

**Is the GPU decoding video?** Open `about:support` and look for hardware decoding under **Media**. Or play a 4K video and watch the GPU: `sudo intel_gpu_top` shows a `Video` bar on Intel, `nvtop` shows `DEC` on NVIDIA and AMD.

**NVIDIA on Linux.** Firefox [turns hardware decoding off][gfxinfo] there. If yours works, for example with `nvidia-vaapi-driver`, add this line, and remove it if videos crash or look broken:

```js
user_pref("media.hardware-video-decoding.force-enabled", true);
```

**Older GPUs.** If YouTube uses a lot of CPU because the GPU cannot decode VP9 or AV1, the [enhanced-h264ify](https://addons.mozilla.org/firefox/addon/enhanced-h264ify/) extension makes YouTube send H.264 instead.

## Development

```bash
python3 scripts/check_firefox.py   # Check against the latest stable Firefox
python3 scripts/test_checks.py     # Self-check for the script above, no network
```

`check_firefox.py` reads the Firefox release sources and fails when a preference or policy was renamed, removed, or has the wrong type. CI runs it when the configuration, installers, or scripts change, and every week to catch new Firefox releases.

[2255134]: https://github.com/KabosuNeko/YuzuFox/commit/2255134d55d0d7bd66988c0e4f6cd6948fcbbe70
[5d7dba7]: https://github.com/KabosuNeko/YuzuFox/commit/5d7dba7ebe1479083e19c11ea8804302397eb0a9
[71aceb5]: https://github.com/KabosuNeko/YuzuFox/commit/71aceb5400f3752efa8a9b252458c6d3dc93c179
[acwarn]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/app/profile/firefox.js#L3229
[allowsug]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/urlbar/UrlbarProviderSearchSuggestions.sys.mjs#L160
[alt]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/dom/xul/MenuBarListener.cpp#L129
[apprep]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/toolkit/components/reputationservice/ApplicationReputation.cpp#L1636
[auth]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/modules/libpref/init/StaticPrefList.yaml#L14979
[autoscroll]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/app/profile/firefox.js#L256
[autoplay]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/dom/media/autoplay/nsIAutoplay.idl#L13
[badcert]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/toolkit/content/net-error-card.mjs#L686
[bfpp]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/toolkit/components/resistfingerprinting/RFPTargetsDefaultBaseline.inc#L8
[bmmenu]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/app/profile/firefox.js#L1327
[bugpdf]: https://bugzilla.mozilla.org/show_bug.cgi?id=1772569
[canvas]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/modules/libpref/init/StaticPrefList.yaml#L7537
[chrome]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/modules/libpref/init/all.js#L3729
[closewin]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/app/profile/firefox.js#L1152
[conn]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/modules/libpref/init/all.js#L1136
[d_AIControls]: https://firefox-admin-docs.mozilla.org/reference/policies/aicontrols/
[d_DefaultSerialGuardSetting]: https://firefox-admin-docs.mozilla.org/reference/policies/defaultserialguardsetting/
[d_DisableFirefoxStudies]: https://firefox-admin-docs.mozilla.org/reference/policies/disablefirefoxstudies/
[d_DisableRemoteImprovements]: https://firefox-admin-docs.mozilla.org/reference/policies/disableremoteimprovements/
[d_DisableTelemetry]: https://firefox-admin-docs.mozilla.org/reference/policies/disabletelemetry/
[d_DontCheckDefaultBrowser]: https://firefox-admin-docs.mozilla.org/reference/policies/dontcheckdefaultbrowser/
[d_ExtensionSettings]: https://firefox-admin-docs.mozilla.org/reference/policies/extensionsettings/
[d_FirefoxHome]: https://firefox-admin-docs.mozilla.org/reference/policies/firefoxhome/
[d_FirefoxSuggest]: https://firefox-admin-docs.mozilla.org/reference/policies/firefoxsuggest/
[d_NoDefaultBookmarks]: https://firefox-admin-docs.mozilla.org/reference/policies/nodefaultbookmarks/
[d_OverridePostUpdatePage]: https://firefox-admin-docs.mozilla.org/reference/policies/overridepostupdatepage/
[d_SearchEngines]: https://firefox-admin-docs.mozilla.org/reference/policies/searchengines/
[d_SkipTermsOfUse]: https://firefox-admin-docs.mozilla.org/reference/policies/skiptermsofuse/
[d_UserMessaging]: https://firefox-admin-docs.mozilla.org/reference/policies/usermessaging/
[dict]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/extensions/spellcheck/hunspell/glue/mozHunspell.cpp#L242
[findall]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/modules/libpref/init/all.js#L487
[findmodal]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/toolkit/modules/FinderHighlighter.sys.mjs#L379
[formfill]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/modules/libpref/init/all.js#L3012
[formless]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/toolkit/components/passwordmgr/LoginManagerChild.sys.mjs#L2246
[fpp]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/toolkit/components/resistfingerprinting/RFPTargetsDefault.inc#L8
[gfxinfo]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/widget/gtk/GfxInfo.cpp#L1289
[httpsfirst]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/modules/libpref/init/StaticPrefList.yaml#L5250
[hw]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/dom/workers/RuntimeService.cpp#L2141
[insert]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/app/profile/firefox.js#L1162
[jit]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/modules/libpref/init/StaticPrefList.yaml#L9860
[labels]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/urlbar/content/UrlbarView.mjs#L3265
[middle]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/app/profile/firefox.js#L1267
[mobile]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/protections/content/protections.mjs#L436
[msd]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/modules/libpref/init/StaticPrefList.yaml#L7356
[msdcode]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/layout/generic/ScrollAnimationMSDPhysics.cpp#L111
[p_AIControls]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L158
[p_DefaultSerialGuardSetting]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L1098
[p_DisableFirefoxStudies]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L1297
[p_DisableRemoteImprovements]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L1399
[p_DisableTelemetry]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L1457
[p_DontCheckDefaultBrowser]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L1593
[p_ExtensionSettings]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L1814
[p_FirefoxHome]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L2029
[p_FirefoxSuggest]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L2138
[p_NoDefaultBookmarks]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L2602
[p_OverridePostUpdatePage]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L2641
[p_SearchEngines]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L3403
[p_SkipTermsOfUse]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L3795
[p_UserMessaging]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/enterprisepolicies/Policies.sys.mjs#L3881
[panel]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/app/profile/firefox.js#L976
[paste]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/editor/libeditor/TextEditSubActionHandler.cpp#L769
[pbcapture]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/toolkit/components/passwordmgr/LoginManagerChild.sys.mjs#L2409
[pdf]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/uriloader/base/nsURILoader.cpp#L446
[recent]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/toolkit/components/downloads/DownloadPlatform.cpp#L146
[recs]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/modules/libpref/init/all.js#L3129
[serial]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/toolkit/components/enterprisepolicies/EnterprisePoliciesParent.sys.mjs#L162
[showpane]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/toolkit/mozapps/extensions/content/aboutaddons-utils.mjs#L90
[sidebar]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/app/profile/firefox.js#L2369
[strict]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/app/profile/firefox.js#L2843
[strictex]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/locales/en-US/browser/preferences/preferences.ftl#L1734
[sysprefs]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/modules/libpref/Preferences.cpp#L6309
[tmpdir]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/uriloader/exthandler/nsExternalHelperAppService.cpp#L424
[trending]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/urlbar/UrlbarProviderSearchSuggestions.sys.mjs#L651
[fonts]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/gfx/thebes/gfxFcPlatformFontList.cpp#L2248
[ubassets]: https://github.com/gorhill/uBlock/blob/1.78.2/assets/assets.json
[ublang]: https://github.com/gorhill/uBlock/blob/1.78.2/src/js/storage.js#L1476
[ubpolicy]: https://github.com/gorhill/uBlock/blob/1.78.2/src/js/storage.js#L1408
[ubreadme]: https://github.com/gorhill/uBlock/blob/1.78.2/README.md
[uibg]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/app/profile/firefox.js#L1172
[uilink]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/places/PlacesUIUtils.sys.mjs#L908
[unloaddoc]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/browser/components/tabbrowser/docs/tab-unloading.md#L3
[wheel]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/modules/libpref/init/all.js#L1819
[wheelcode]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/dom/events/EventStateManager.cpp#L7890
[wrap]: https://github.com/mozilla-firefox/firefox/blob/FIREFOX_162_0_2_RELEASE/modules/libpref/init/StaticPrefList.yaml#L20859

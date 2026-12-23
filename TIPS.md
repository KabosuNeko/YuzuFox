# Tips

Put your own preferences in `user-overrides.js` in your profile folder, then rerun the installer. With the AUR package, which does not manage your profile, use the profile's `user.js` instead. `about:support` shows the profile folder.

---

## Settings Older Versions Changed

YuzuFox 162.0.2 and older set these. Add the ones you want to keep:

```js
user_pref("browser.contentblocking.category", "strict");               // Tracking protection: Strict
user_pref("dom.security.https_only_mode", true);                       // HTTPS-Only mode
user_pref("signon.autofillForms", false);                              // Fill in passwords only after a click
user_pref("browser.search.suggest.enabled", false);                    // No search suggestions
user_pref("general.smoothScroll.msdPhysics.enabled", true);            // Smoother scrolling
user_pref("clipboard.autocopy", false);                                // Linux: selecting text does not copy it
user_pref("general.autoScroll", true);                                 // Middle-click autoscroll
user_pref("browser.tabs.closeWindowWithLastTab", false);               // Keep the window open
```

Strict tracking protection is a built-in choice that many people use, but it can break websites. If one breaks, click the shield icon in the address bar and turn protection off for that site.

### Download checks

When a downloaded program is not on Firefox's local lists, Firefox sends its URL, name, size, and hash to Google Safe Browsing. Older versions of YuzuFox turned that off. Doing so is a trade: Google learns less about your downloads, and Firefox no longer warns about new or unknown malware. Phishing and malware protection for websites is not affected.

```js
user_pref("browser.safebrowsing.downloads.remote.enabled", false);
```

---

## uBlock Origin

One ad blocker is enough. Several at once use more memory and break websites, and unusual extensions make your browser easier to recognize.

YuzuFox enables uBlock's default lists and these four: AdGuard URL Tracking Protection, both Cookie Notices lists, and uBlock filters - Annoyances. They follow the Enhanced setup in [yokoffing's guide](https://github.com/yokoffing/filterlists#setup-examples). Two groups from that guide are left out:

- **Social Widgets** can hide share buttons, embedded posts, and comments.
- **EasyList - Annoyances** blocks things like support chat and notifications.

Websites can test what gets blocked, so every extra list also makes your browser a little easier to recognize.

> [!IMPORTANT]
> uBlock applies the `selectedFilterLists` from `policies.json` again at every start, so lists you enable only in its dashboard are reset. To choose lists yourself, remove the `3rdparty` block from the installed `policies.json`, or add the list's name to `selectedFilterLists`. Rerunning the installer downloads a fresh file and keeps yours as `policies.json.yuzuprev`.

#### Regional lists
Domestic websites (news, video streaming, forums in Vietnam, Germany, Russia, Japan, etc.) frequently use local advertising networks that bypass global English rules.

Add the list for your language to `selectedFilterLists` in the installed `policies.json`, for example `"VIE-1"` for ABPVN List or `"DEU-0"` for EasyList Germany, then restart Firefox.

---

## AI Features

`AIControls` blocks AI features by default without locking them. Allow the ones you want in Firefox's settings, under AI Controls.

---

## Video and Performance

YuzuFox does not tune caches or networking. In tests with Firefox 162, the changes older versions made did not affect the Speedometer score, and turning the disk cache off, as other configurations do, made pages load about three times slower after a restart.

### Verifying Hardware Video Decoding
To confirm that your GPU is decoding video rather than consuming CPU:
1. Open `about:support` in Firefox.
2. Under **Graphics**, verify **Compositing** is `WebRender` and hardware decoding flags show `Supported`.
3. Under Linux terminal, play a 4K 60fps YouTube video and inspect GPU activity:
   - Intel: `sudo intel_gpu_top` (observe the `Video` bar).
   - NVIDIA / AMD: `nvtop` (observe the `DEC` percentage).

> [!NOTE]
> Firefox uses hardware decoding by default, except on drivers it knows to be broken, and on Linux that includes NVIDIA. If yours works, for example with `nvidia-vaapi-driver`, add `user_pref("media.hardware-video-decoding.force-enabled", true);` to `user-overrides.js`. Remove it again if you see crashes, artifacts, or playback failures.

> [!TIP]
> **Older iGPUs (H.264 fallback)**: If your CPU spikes to 100% on YouTube because an older GPU lacks native VP9/AV1 hardware decoding, install the [enhanced-h264ify](https://addons.mozilla.org/firefox/addon/enhanced-h264ify/) extension to force YouTube to serve lightweight H.264 streams that your GPU handles natively.

### Media Autoplay Exceptions
Firefox already blocks media from playing audio automatically. YuzuFox leaves this default alone.

To allow media to autoplay on streaming sites (YouTube, Twitch, Spotify):
1. Open the target website.
2. Click the **permissions icon** (left of the address bar, next to the padlock).
3. Find **Autoplay** and select **Allow Audio and Video**.

---

## DNS over HTTPS

YuzuFox leaves DNS at Firefox's defaults. Change it in `about:preferences#privacy`.

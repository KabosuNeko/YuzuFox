# Tips

Put your own preferences in a `user.js` in your profile folder and restart Firefox. `about:support` shows the folder. YuzuFox does not touch this file.

---

## Settings Older Versions Changed

YuzuFox 162.0.2 and older set these. Add the ones you want to keep:

```js
user_pref("dom.security.https_only_mode", true);                 // HTTPS-Only mode
user_pref("signon.autofillForms", false);                        // Fill in passwords only after a click
user_pref("extensions.formautofill.addresses.enabled", false);   // No address autofill
user_pref("extensions.formautofill.creditCards.enabled", false); // No card autofill
```

### Download checks

When a downloaded program is not on Firefox's local lists, Firefox sends its URL, name, size, and hash to Google Safe Browsing. Older versions of YuzuFox turned that off. Doing so is a trade: Google learns less about your downloads, and Firefox no longer warns about new or unknown malware. Phishing and malware protection for websites is not affected.

```js
user_pref("browser.safebrowsing.downloads.remote.enabled", false);
```

---

## Privacy

Tracking protection stays at Firefox's default, Standard. uBlock Origin already blocks most trackers: on 17 popular websites, Strict on top of it blocked little more, but it also blocked Facebook, AddToAny, and OneSignal scripts. Its other gain, stronger fingerprinting protection, is already on in YuzuFox: websites see a common number of CPU cores and slightly changed canvas images. If an image editor or a similar website shows wrong colors, set `privacy.fingerprintingProtection` to `false` in `about:config`.

To use Strict anyway, choose **Strict** in `about:preferences#privacy`. If a website then breaks, click the shield icon in the address bar and turn protection off for that site.

Global Privacy Control asks websites not to sell or share your data. It is off, as in Firefox's default, because websites can see it and few honor it. To send it:

```js
user_pref("privacy.globalprivacycontrol.enabled", true);
```

DuckDuckGo is the default search engine. Pick another one in `about:preferences#search`; Firefox keeps your choice. Type `sp` or `dl` before a search to use Startpage or DuckDuckGo Lite.

---

## uBlock Origin

One ad blocker is enough. Several at once use more memory and break websites, and unusual extensions make your browser easier to recognize.

YuzuFox installs uBlock with its default lists. To change them, open uBlock's dashboard, go to **Filter lists**, and click **Apply changes**. Useful extras:

- **Cookie notices** hides cookie banners. A few websites stop working until you answer the banner.
- **AdGuard URL Tracking Protection** removes tracking codes from links.
- **Regions, languages** has lists for local ad networks, for example ABPVN List for Vietnamese websites.

Leave the others off unless something bothers you. Social widget and annoyance lists can hide share buttons, comments, and support chat.

---

## AI Features

`AIControls` blocks AI features by default without locking them. Allow the ones you want in Firefox's settings, under AI Controls.

---

## Video and Performance

In tests with Firefox 162, allowing 10 connections per server made the first load of a page with 60 files about 15% faster over HTTP/1.1. The other cache and network changes in older versions made no difference on that page or in Speedometer. Turning the disk cache off, as other configurations do, made the page load about three times slower after a restart.

### Verifying Hardware Video Decoding
To confirm that your GPU is decoding video rather than consuming CPU:
1. Open `about:support` in Firefox.
2. Under **Graphics**, verify **Compositing** is `WebRender` and hardware decoding flags show `Supported`.
3. Under Linux terminal, play a 4K 60fps YouTube video and inspect GPU activity:
   - Intel: `sudo intel_gpu_top` (observe the `Video` bar).
   - NVIDIA / AMD: `nvtop` (observe the `DEC` percentage).

> [!NOTE]
> Firefox uses hardware decoding by default, except on drivers it knows to be broken, and on Linux that includes NVIDIA. If yours works, for example with `nvidia-vaapi-driver`, add `user_pref("media.hardware-video-decoding.force-enabled", true);` to your `user.js`. Remove it again if you see crashes, artifacts, or playback failures.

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

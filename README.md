<div align="center">
  <img src="https://github.com/user-attachments/assets/cffdbb1c-2676-4df8-94fb-0369edbb86bd" alt="YuzuFox Logo" width="140" />
  <h1>YuzuFox</h1>
  <p>A fast, clean Firefox configuration for Linux and Windows. It removes ads, promotions, telemetry, and AI features, adds uBlock Origin, and balances privacy with websites that work.</p>
  <p>
    <a href="https://aur.archlinux.org/packages/yuzufox-git"><img src="https://img.shields.io/aur/version/yuzufox-git?color=1793d1&label=AUR&style=flat-square" alt="AUR" /></a>
    <a href="https://www.mozilla.org/firefox"><img src="https://img.shields.io/badge/Target-Firefox_Gecko-e66000?style=flat-square" alt="Firefox" /></a>
    <a href="https://github.com/KabosuNeko/YuzuFox/blob/main/LICENSE"><img src="https://img.shields.io/badge/License-MIT-a3be8c?style=flat-square" alt="License" /></a>
  </p>
</div>

---

## What it does

- **Removes** telemetry, studies, sponsored tiles and stories, weather, widgets, sponsored suggestions, onboarding, feature promotions, and the VPN and mobile app banners.
- **Blocks AI features** by default. Page translation stays available because it runs on your device. You can allow the others again in Firefox's settings.
- **Installs uBlock Origin** with its default lists. You can change its settings or disable it.
- **Protects privacy** with uBlock Origin, Firefox's fingerprinting protection, and DuckDuckGo as the default search engine. Search suggestions and form history are off. Tracking protection stays at Standard, because Strict blocked little more in our tests and can break websites.
- **Improves the interface**: smooth scrolling, new tabs next to the current one, middle-click scrolling, a shorter address bar, `userChrome.css` support, and more.
- **Keeps Firefox fast**: up to 10 connections per HTTP/1.1 server. The disk cache stays on, because turning it off makes pages load again from the network after every restart.
- **Leaves alone** Safe Browsing, certificate checks, updates, and DNS.

| | `policies.json` | `yuzu.js` |
| :--- | :--- | :--- |
| **Does** | Debloat, uBlock Origin, search engines | Everything else, as defaults you can change in Firefox |
| **Linux** | `/etc/firefox/policies/` | `/etc/firefox/defaults/pref/` |
| **Windows** | `Program Files\Mozilla Firefox\distribution\` | `Program Files\Mozilla Firefox\browser\defaults\preferences\` |

Both files apply to every profile. YuzuFox does not write to your profiles.

> [!NOTE]
> Firefox shows "Your browser is being managed by your organization" in its settings. That is how it reports any `policies.json`.
>
> Firefox also turns Web Serial off when a policy file exists, which websites can detect. `DefaultSerialGuardSetting` turns it back on; Firefox still asks before a site can use a device.

---

## Installation

Close Firefox before running any installation commands.

### Arch Linux / CachyOS (AUR)

```bash
paru -S yuzufox-git
# or
yay -S yuzufox-git
```

The package applies to every profile. It replaces `cachyos-firefox-settings`, which turns Safe Browsing off completely.

[`firefox-pure`](https://packages.cachyos.org/package/cachyos/x86_64/firefox-pure) pulls in `cachyos-firefox-settings` by default. Install `yuzufox-git` first, then `sudo pacman -S firefox-pure`, and answer `y` when pacman asks to replace `firefox`. It runs only on Wayland, and its updates, including security fixes, can arrive later than those of `firefox`; compare the versions with `pacman -Si firefox firefox-pure` first.

### Other Linux distributions

```bash
curl -fsSL https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main/install.sh -o install.sh
bash install.sh
```

```bash
bash install.sh --dry-run     # Print target paths without writing
bash install.sh --uninstall   # Remove YuzuFox
```

> [!NOTE]
> **Snap** Firefox is allowed to read `/etc/firefox`, but YuzuFox has not been tested with it.
> **Flatpak** Firefox does not read that folder, so YuzuFox does not work there.

### Windows (PowerShell)

Open an Administrator PowerShell prompt:

```powershell
irm https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main/install.ps1 -OutFile install.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

`-ExecutionPolicy Bypass` allows this one run only. The flags are `-DryRun` and `-Uninstall`.

Reinstalling Firefox with its installer deletes `policies.json`; run this script again afterwards.

### Your own preferences

Change them in Firefox's settings or `about:config`, or put them in a `user.js` in your profile folder (`about:support` shows it). They win over `yuzu.js`. See [TIPS.md](TIPS.md) for examples.

---

## Updating & Uninstalling

Rerun the installer, or update the AUR package with `paru -Syu --devel`.

> [!IMPORTANT]
> **Coming from 162.0.2 or older?** YuzuFox used to set about 190 preferences and now sets about 40. HTTPS-Only mode, blocked password autofill, and a few smaller settings go back to Firefox's defaults; [TIPS.md](TIPS.md#settings-older-versions-changed) shows how to keep them. Tracking protection goes from Strict back to Standard, and pinned tabs load at startup again.
>
> uBlock keeps the extra lists older versions turned on. Google and Bing stay hidden until you click **Restore Default Search Engines** in `about:preferences#search`.
>
> YuzuFox also no longer puts a `user.js` in your profiles. The installers remove the old one and turn `user-overrides.js` into your own `user.js`. Firefox had copied the old values into `prefs.js`; the ones YuzuFox set are reset, and the original is saved as `prefs.js.yuzubak`.
>
> The AUR package cannot do this, and neither can the installers once the old `user.js` is gone. In that case, close Firefox and run this once:
>
> ```bash
> bash install.sh --reset-prefs                                          # Linux
> powershell -ExecutionPolicy Bypass -File .\install.ps1 -ResetPrefs     # Windows
> ```
>
> It changes only `prefs.js`, and keeps values you also have in your own `user.js`. A setting you chose yourself is reset too if an older YuzuFox set the same value, so check password saving, notifications, location, and the home page afterwards.

To uninstall:

```bash
# Linux
bash install.sh --uninstall

# Windows
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall

# Arch Linux package
sudo pacman -R yuzufox-git
```

The installers back up files they replace as `.yuzubak`, and uninstalling restores them. When an update replaces YuzuFox's own files, the previous version stays next to them as `.yuzuprev-<date>`, in case you had edited it. Delete those when you no longer need them. Files that did not come from YuzuFox are left in place.

---

## Development

```bash
python3 scripts/check_firefox.py   # Check against the latest stable Firefox
python3 scripts/test_checks.py     # Self-check for the script above, no network
```

`check_firefox.py` reads the Firefox release sources and fails when a preference or policy was renamed, removed, or has the wrong type. CI runs it on every push, and weekly to catch new Firefox releases.

---

## Credits

- [Betterfox](https://github.com/yokoffing/Betterfox)
- [Arkenfox user.js](https://github.com/arkenfox/user.js)
- [cachyos-firefox-settings](https://github.com/CachyOS/CachyOS-PKGBUILDS/tree/master/cachyos-firefox-settings)

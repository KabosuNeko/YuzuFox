<div align="center">
  <img src="https://github.com/user-attachments/assets/cffdbb1c-2676-4df8-94fb-0369edbb86bd" alt="YuzuFox Logo" width="140" />
  <h1>YuzuFox</h1>
  <p>A small Firefox configuration for Linux, Windows, and macOS. It removes ads, promotions, telemetry, and AI features, adds uBlock Origin, and leaves the rest of Firefox at its defaults.</p>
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
- **Installs uBlock Origin** with its default lists plus URL tracking, cookie notices, and uBlock's annoyances list. You can disable it.
- **Keeps Firefox's defaults** for tracking protection, Safe Browsing, DNS, caches, networking, and the search engine. Tuning them made no measurable difference, broke websites, or made the browser easier to recognize.

| File | Path | Purpose |
| :--- | :--- | :--- |
| `policies.json` | Linux: `/etc/firefox/policies/`<br>macOS: `Firefox.app/Contents/Resources/distribution/`<br>Windows: `Program Files\Mozilla Firefox\distribution\` | Everything above |
| `yuzu.js` | `browser/defaults/preferences/` in the Firefox folder | Four promotions that policies cannot turn off |
| `user.js` | Your profile folder | Empty; the installers append your own `user-overrides.js` to it |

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

[`firefox-pure`](https://packages.cachyos.org/package/cachyos/x86_64/firefox-pure) pulls in `cachyos-firefox-settings` by default. Install `yuzufox-git` first, then `sudo pacman -S firefox-pure`, and answer `y` when pacman asks to replace `firefox`.

### Linux & macOS

```bash
curl -fsSL https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main/install.sh -o install.sh
bash install.sh
```

```bash
bash install.sh --system-only   # policies.json + yuzu.js only (sudo)
bash install.sh --profiles-only # user.js + user-overrides.js only (no root)
bash install.sh --all           # Use every profile without asking
bash install.sh --dry-run       # Print target paths without writing
bash install.sh --uninstall     # Remove YuzuFox
```

> [!NOTE]
> **Snap** Firefox gets `policies.json` but cannot load `yuzu.js`.
> **Flatpak** Firefox reads neither file, so YuzuFox does not change it.

### Windows (PowerShell)

Open an Administrator PowerShell prompt:

```powershell
irm https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main/install.ps1 -OutFile install.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

`-ExecutionPolicy Bypass` allows this one run only. The flags are `-SystemOnly`, `-ProfilesOnly`, `-All`, `-DryRun`, and `-Uninstall`.

### Your own preferences

Put them in `user-overrides.js` in your profile folder (`about:support` shows it) and rerun the installer. It appends them to `user.js`, so they survive updates. With the AUR package, use a `user.js` in your profile instead. See [TIPS.md](TIPS.md) for examples.

---

## Updating & Uninstalling

Rerun the installer, or update the AUR package with `paru -Syu --devel`.

> [!IMPORTANT]
> **Coming from 162.0.2 or older?** YuzuFox used to set about 190 preferences and now sets four.
> - Existing profiles keep DuckDuckGo as their search engine. New profiles start with Firefox's default; pick another in `about:preferences#search`.
> - Tracking protection goes back to Standard, and HTTPS-Only mode, smooth scrolling, and interface tweaks go back to Firefox's defaults. [TIPS.md](TIPS.md#settings-older-versions-changed) shows how to keep them.
> - Firefox had copied the old values into your profile's `prefs.js`. The installers reset the ones YuzuFox set and save the original as `prefs.js.yuzubak`.

To uninstall:

```bash
# Linux / macOS
bash install.sh --uninstall --all

# Windows
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall -All

# Arch Linux package
sudo pacman -R yuzufox-git
```

The installers back up existing files as `.yuzubak`. Uninstalling restores `policies.json` and `yuzu.js` from those backups; to restore your own `user.js`, rename `user.js.yuzubak` back. Files that did not come from YuzuFox are left in place.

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

<div align="center">
  <img src="https://github.com/user-attachments/assets/cffdbb1c-2676-4df8-94fb-0369edbb86bd" alt="YuzuFox Logo" width="140" />
  <h1>YuzuFox</h1>
  <p>Tuned Firefox configuration for Linux, Windows, and macOS. Focuses on hardware acceleration, RAM caching, telemetry removal, and sane privacy without breaking daily web compatibility.</p>
  <p>
    <a href="https://aur.archlinux.org/packages/yuzufox-git"><img src="https://img.shields.io/aur/version/yuzufox-git?color=1793d1&label=AUR&style=flat-square" alt="AUR" /></a>
    <a href="https://www.mozilla.org/firefox"><img src="https://img.shields.io/badge/Target-Firefox_Gecko-e66000?style=flat-square" alt="Firefox" /></a>
    <a href="https://github.com/KabosuNeko/YuzuFox/blob/main/LICENSE"><img src="https://img.shields.io/badge/License-MIT-a3be8c?style=flat-square" alt="License" /></a>
  </p>
</div>

---

## Architecture

YuzuFox separates configuration into three layers:

| Layer | Path | Purpose |
| :--- | :--- | :--- |
| **System Defaults**<br>`yuzu.js` | Linux: `/usr/lib/firefox/browser/defaults/preferences/yuzu.js`<br>macOS: `Firefox.app/.../defaults/preferences/yuzu.js`<br>Windows: `Program Files\\Mozilla Firefox\\browser\\defaults\\preferences\\yuzu.js` | Hardware video decoding (VA-API/GPU), WebRender, 256 MB RAM cache (disables disk cache wear), network buffers, and permanently locks out Mozilla telemetry, AI features, studies, and sponsored tiles. |
| **Enterprise Policy**<br>`policies.json` | Linux: `/etc/firefox/policies/policies.json`<br>macOS: `Firefox.app/.../distribution/policies.json`<br>Windows: `Program Files\\Mozilla Firefox\\distribution\\policies.json` | Deploys uBlock Origin out of the box, removes built-in search engine clutter, sets DuckDuckGo default, and disables Mozilla onboarding/promotional popups. |
| **Profile Overrides**<br>`user.js` | `~/.mozilla/firefox/<profile>/user.js`<br>`~/Library/Application Support/Firefox/Profiles/<profile>/user.js`<br>`%APPDATA%\\Mozilla\\Firefox\\Profiles\\<profile>\\user.js` | Per-profile tuning: Strict ETP, Fingerprinting Protection (FPP), query parameter stripping, CRLite revocation (OCSP disabled), and UI tweaks. Can be replaced or extended per profile. |

> [!NOTE]
> `--profiles-only` / `-ProfilesOnly` applies only the profile layer. System defaults (telemetry/AI locks) and enterprise policies (uBlock, search engines, popup suppression) are skipped; use the full install or `--system-only` for those.

---

## Key Tweaks

- **In-Memory Caching (`browser.cache.disk.enable = false`)**: Directs page cache entirely to RAM with a 256 MB limit. Avoids disk I/O latency and SSD write wear.
- **Telemetry & Sponsored Purge**: Locks Normandy, Shield studies, PingCentre, Activity Stream ads, Pocket, and the Firefox 159 AI Controls surface (chat, link previews, Smart Window, translations, tab groups).
- **ETP Strict & Fingerprint Parity**: Employs Mozilla's native Enhanced Tracking Protection (ETP) Strict mode with Total Cookie Protection (dFPI) and Fingerprinting Protection (FPP, which already includes canvas randomization) to isolate trackers, matching the Betterfox baseline with no extra spoofing extensions.
- **Clean New Tab & CSS Theming**: Retains the search bar and your own Top Sites shortcuts while purging sponsored tiles, Pocket, and AI clutter. Fully compatible with custom `userContent.css` themes.
- **Query Stripping**: Removes tracking tokens (`fbclid`, `gclid`, `mc_eid`, `twclid`, etc.) on navigation.
- **Security Baseline**: Offline CRLite certificate revocation, safe TLS renegotiation, and disabled speculative pre-connections.
- **Linux & Wayland Polish**: Native XDG Desktop Portal file picker, Alt key menu focus suppression, and middle-click autoscroll.
- **Fluid Scrolling & Ergonomics**: Mass-Spring-Damper (MSD) physics simulation buffers motion curves in real time for fluid inertia scrolling without frame stutter.
- **Password & Form Safety**: Form history harvesting is disabled (`browser.formfill.enable = false`) to prevent hidden-field credential scraping. Standard password saving remains enabled, while silent autofill is blocked until direct user interaction.

---

## Installation

Close Firefox before running any installation commands.

### Arch Linux / CachyOS (AUR)

```bash
paru -S yuzufox-git
# or
yay -S yuzufox-git
```

> [!NOTE]
> The AUR package installs `yuzu.js`, `user.js` (as system defaults in `/usr/lib/firefox/browser/defaults/preferences/user.js`), and `policies.json` entirely system-wide (`provides=('firefox-settings')`). All existing and newly created profiles automatically inherit the entire configuration out-of-the-box—no profile scripts required. If you prefer applying YuzuFox only to specific profiles rather than system-wide, please use the [interactive script](#linux--macos-interactive-script) below instead of the AUR package.

> [!TIP]
> **Using Wayland? Pair YuzuFox with `firefox-pure` (CachyOS)**
>
> [`firefox-pure`](https://packages.cachyos.org/package/cachyos/x86_64/firefox-pure) is an ultra-fast, Wayland-only Firefox build by the CachyOS team with `-O3`, PGO, cross-language LTO, and all Mozilla telemetry purged at compile time. *(This is completely optional — if you are using X11 or simply prefer standard Firefox, you can skip this).* It is no longer on the AUR, so you need the [CachyOS repositories](https://wiki.cachyos.org/features/optimized_repos/) enabled.
>
> **Why replace `cachyos-firefox-settings`?**  
> `cachyos-firefox-settings` is rarely updated, leaving several preferences outdated. Notably, it completely disables Safe Browsing. While I understand the privacy rationale behind that choice, disabling Safe Browsing entirely for daily use is ill-advised for most users and actually makes your browser fingerprint significantly more unique. No disrespect intended whatsoever — YuzuFox was heavily inspired by CachyOS's work in the first place, and YuzuFox aims to keep those performance gains while modernizing security and privacy for a daily driver.
>
> By default, `firefox-pure` pulls in `cachyos-firefox-settings`, which conflicts with YuzuFox. To install YuzuFox on `firefox-pure`:
> 1. **Install `yuzufox-git` first**:
>    ```bash
>    paru -S yuzufox-git   # or: yay -S yuzufox-git
>    ```
>    *(If you don't have Firefox yet, this will pull regular Firefox as a dependency).*
> 2. **Then install `firefox-pure`**:
>    ```bash
>    sudo pacman -S firefox-pure
>    ```
> 3. Pacman will prompt that `firefox-pure` conflicts with `firefox`. Press **`y`** to remove regular Firefox. It will replace it with `firefox-pure` and keep YuzuFox without pulling in `cachyos-firefox-settings`.

### Linux & macOS (Interactive Script)

```bash
curl -fsSL https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main/install.sh -o install.sh
bash install.sh
```

Flags:
```bash
bash install.sh                 # Interactive profile selection
bash install.sh --all           # Apply to all detected profiles
bash install.sh --system-only   # System-wide (yuzu.js + policies.json, requires sudo)
bash install.sh --profiles-only # Profile user.js only (no root)
bash install.sh --dry-run       # Print target paths without writing
bash install.sh --uninstall     # Clean up installed files
```

*Your own `user.js` is backed up as `user.js.yuzubak`. Updates save the previous
YuzuFox version as `user.js.yuzuprev` and leave that backup alone.* System-wide
`policies.json` and `yuzu.js` are backed up the same way before being replaced;
uninstalling restores those backups.

**Your own preferences** go in `user-overrides.js` next to `user.js` in the profile
folder. Both installers append it to `user.js`, so your changes survive updates.
Rerun the installer after editing it.

> [!NOTE]
> On Linux the system installer auto-detects `/usr/lib/firefox`,
> `/usr/lib64/firefox`, and the `firefox-esr` equivalents. Policies always go to
> `/etc/firefox/policies`, which ESR reads too.
>
> **Snap** Firefox gets `policies.json` and `user.js`, but cannot load `yuzu.js`.
> **Flatpak** Firefox gets `user.js` only, because it reads neither system file.

### Windows (PowerShell)

Open an Administrator PowerShell prompt:

```powershell
irm https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main/install.ps1 -OutFile install.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Windows blocks scripts by default; `-ExecutionPolicy Bypass` allows this one run only.
To use the flags below, add them to the end of that command.

Flags:
```powershell
.\install.ps1 -All              # Apply to all profiles
.\install.ps1 -SystemOnly       # System defaults and policies only
.\install.ps1 -ProfilesOnly     # user.js only
.\install.ps1 -Uninstall        # Remove installed configurations
```

---

## Updating & Uninstallation

### Updating

To update, rerun the installer script or pull the latest package from AUR (`paru -Syu --devel`).

> [!IMPORTANT]
> **Updating YuzuFox?**  
> Firefox copies preferences from `user.js` into your profile's `prefs.js` on startup. If a newer YuzuFox version drops a preference, `prefs.js` keeps the old value until you reset it. After updating with the script, compare the previous and new files in your profile folder:
> ```bash
> diff user.js.yuzuprev user.js
> ```
> For each preference that was removed, open `about:config`, search for it, and click the reset arrow.
>
> **Do not delete `prefs.js`.** It also holds your own Firefox settings and the internal IDs that link extensions to their stored data, so deleting it can make extension data (userscripts, styles, settings) unreachable.

### Uninstallation

To uninstall:

```bash
# Linux / macOS
bash install.sh --uninstall --all

# Windows
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall -All

# Arch Linux package
sudo pacman -R yuzufox-git
```

To restore your old profile settings, rename `user.js.yuzubak` back to `user.js`.
System-wide backups (`policies.json.yuzubak`, `yuzu.js.yuzubak`) are restored automatically.

---

## Development

The root `user.js` is generated from modular source files inside `src/user.js/`:

```
src/user.js/
├── 00-header.js
├── 10-network.js
├── 20-privacy.js
├── 30-security.js
├── 40-telemetry-connections.js
├── 50-ui-qol.js
└── 60-os-specific.js
```

Do not edit `user.js` directly. Modify the appropriate file in `src/user.js/` and build:

```bash
# Compile user.js and update user.js.lock
python3 build.py

# Validate sync in CI
python3 build.py --check
```

### Firefox compatibility checks

`scripts/check_firefox.py` fetches the Firefox release sources and verifies that
every pref in `user.js`/`yuzu.js` still exists (and flags prefs that were renamed
or removed since the previous release), that `policies.json` validates against
that release's policy schema, and that every policy and property we set is still
implemented in its `Policies.sys.mjs`. Search engine names in `SearchEngines`
are checked against the release's search config dump. Prefs whose default lives
outside `all.js` / `firefox.js` / `StaticPrefList.yaml` are listed with a reason
in `scripts/firefox_pref_allowlist.json`; stale entries there also fail the check.

```bash
# Check against the latest stable Firefox
python3 scripts/check_firefox.py

# Check a specific release, or fail when a newer Firefox is out
python3 scripts/check_firefox.py --version 159.0 --previous 158.0
python3 scripts/check_firefox.py --require-current-version
```

CI runs the check on every push and weekly, so a Firefox rename or a deprecated
policy fails the build instead of silently doing nothing.

---

## Technical Notes

- **DNS**: YuzuFox leaves DNS handling to your operating system: `policies.json` turns Firefox's built-in DoH off by default (`network.trr.mode = 5`, not locked). If you want DoH inside the browser, configure it in `about:preferences#privacy` or check [TIPS.md](TIPS.md).
- **Safe Browsing**: Standard local hash checks for malware and phishing remain active. Only remote binary upload reputation (`browser.safebrowsing.downloads.remote.enabled`) is disabled to prevent sending download filenames to Google.
- **Hardware Resources**: With in-memory caching and larger network buffers, expect Firefox to use somewhat more RAM under heavy browsing: up to 256 MB for the page cache, plus larger media and canvas caches. See [TIPS.md](TIPS.md) for low-memory tuning.

---

## Credits

- [Betterfox](https://github.com/yokoffing/Betterfox)
- [Arkenfox user.js](https://github.com/arkenfox/user.js)
- [cachyos-firefox-settings](https://github.com/CachyOS/CachyOS-PKGBUILDS/tree/master/cachyos-firefox-settings)

<div align="center">
  <img src="https://github.com/user-attachments/assets/cffdbb1c-2676-4df8-94fb-0369edbb86bd" alt="YuzuFox logo" width="140" />
  <h1>YuzuFox</h1>
  <p>A small Firefox configuration for Linux and Windows.</p>
  <p>
    <a href="https://aur.archlinux.org/packages/yuzufox-git"><img src="https://img.shields.io/aur/version/yuzufox-git?color=1793d1&label=AUR&style=flat-square" alt="AUR version" /></a>
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-a3be8c?style=flat-square" alt="MIT license" /></a>
  </p>
</div>

A small Firefox configuration for daily use: fast, no bloat, and enough privacy for most people. Websites keep working, and the few that break take one click to fix.

## Why YuzuFox

Many Firefox configurations change hundreds of settings. Some of those only repeat Firefox's defaults, some no longer do anything, and some break websites or slow pages down. A long list is hard to maintain, and every extra change can make your browser easier to recognize.

YuzuFox did this too, with about 190 preferences. Now it has about 40, and a setting stays only if it:

- differs from Firefox's default
- still works in the current Firefox
- does something you can notice or measure

Some of them are my taste, such as how tabs, downloads, and scrolling behave. [TIPS.md](TIPS.md) says what each one does.

**YuzuFox is not for you if privacy matters more than everything else.** It blocks trackers, but it does not hide your IP address or make you anonymous. Look at [Tor Browser](https://www.torproject.org/), [Mullvad Browser](https://mullvad.net/browser), or [Arkenfox](https://github.com/arkenfox/user.js) instead.

## What it does

- **Removes** telemetry, studies, sponsored content, onboarding, and promotions.
- **Blocks AI features** until you allow them. Page translation stays, because it runs on your device.
- **Installs uBlock Origin**, with its [default lists](TIPS.md#ublock-origin).
- **Protects privacy** with Firefox's Strict tracking protection, Global Privacy Control, and DuckDuckGo. Search suggestions and form history are off.
- **Changes the interface** a little: softer and faster scrolling, no videos that start by themselves, new tabs next to the current one, middle-click scrolling, `userChrome.css`.
- **Leaves alone** Safe Browsing, certificate checks, updates, and DNS.

## Install

Close Firefox first. The files apply to every profile.

**Arch Linux, CachyOS**

```bash
paru -S yuzufox-git   # or: yay -S yuzufox-git
```

**Other Linux distributions** (Flatpak Firefox does not work, because it cannot read `/etc/firefox`)

```bash
curl -fsSL https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main/install.sh -o install.sh
bash install.sh
```

**Windows**, in an Administrator PowerShell

```powershell
irm https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main/install.ps1 -OutFile install.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

## Make it yours

`yuzu.js` only sets defaults. Change anything in Settings, `about:config`, or your own `user.js`, and your choice wins.

A few things in `policies.json` are locked, such as telemetry and Strict tracking protection. You can [remove Strict](TIPS.md#standard-or-strict) if you do not want it.

**If a website breaks,** click the shield in the address bar and turn protection off for that site. [More steps](TIPS.md#if-a-website-breaks) if that does not help.

## Update and uninstall

To update, run the installer again, or `paru -Syu --devel` on Arch. To uninstall:

```bash
sudo pacman -R yuzufox-git                                          # Arch Linux, CachyOS
bash install.sh --uninstall                                         # Other Linux
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall   # Windows
```

Coming from 162.0.2 or older? Some settings go back to Firefox's defaults, and old values can stay in your profile: [read this first](TIPS.md#settings-older-versions-changed).

## Credits

Built on ideas from [Betterfox](https://github.com/yokoffing/Betterfox), [Arkenfox](https://github.com/arkenfox/user.js), and [cachyos-firefox-settings](https://github.com/CachyOS/CachyOS-PKGBUILDS/tree/master/cachyos-firefox-settings). [MIT license](LICENSE).

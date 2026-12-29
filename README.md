<div align="center">
  <img src="https://github.com/user-attachments/assets/cffdbb1c-2676-4df8-94fb-0369edbb86bd" alt="YuzuFox logo" width="140" />
  <h1>YuzuFox</h1>
  <p>A small Firefox configuration for Linux and Windows.</p>
  <p>
    <a href="https://aur.archlinux.org/packages/yuzufox-git"><img src="https://img.shields.io/aur/version/yuzufox-git?color=1793d1&label=AUR&style=flat-square" alt="AUR version" /></a>
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-a3be8c?style=flat-square" alt="MIT license" /></a>
  </p>
</div>

Most Firefox configurations change far more than they need to. That makes them hard to read and harder to maintain. YuzuFox changes a setting only when there is a reason, and [writes the reason down](TIPS.md#why-these-preferences).

Not every reason is technical. More than half of the preferences are my taste in how tabs, downloads, and scrolling behave, and they are marked that way.

## What it does

- **Removes** telemetry, studies, sponsored content, onboarding, and promotions.
- **Blocks AI features** until you allow them. Page translation stays, because it runs on your device.
- **Installs uBlock Origin** with its default lists. [They should be enough for most people](TIPS.md#ublock-origin).
- **Protects privacy** with Firefox's fingerprinting protection and DuckDuckGo. Search suggestions and form history are off.
- **Changes the interface** a little: softer and faster scrolling, no videos that start by themselves, new tabs next to the current one, middle-click scrolling, `userChrome.css`.
- **Leaves alone** Safe Browsing, certificate checks, updates, and DNS.

## Why so few

YuzuFox used to set about 190 preferences. Now it sets 42. Most of the others repeated Firefox's defaults or a policy, did nothing we could measure, or made the browser easier to recognize.

Some popular tweaks even make things worse. In our test, turning off the disk cache made a page load about three times slower after a restart. [TIPS.md](TIPS.md#why-not-more) has the numbers, including the bad ones.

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

`yuzu.js` only sets defaults. Change anything in Settings, `about:config`, or your own `user.js`, and your choice wins. Tracking protection stays at Standard; if you prefer Strict, [pick it in Settings](TIPS.md#standard-or-strict).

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

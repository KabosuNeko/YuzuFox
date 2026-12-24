# YuzuFox

A small Firefox configuration: `policies.json`, `yuzu.js`, and two installers. `TIPS.md` holds the reason for every preference.

## Goals, by weight

Less bloat 30, performance 25, working websites and easy maintenance 25, a fingerprint that is not too unique 20.

## Adding or removing a preference

- It must differ from Firefox's default, still exist in stable Firefox, and have a measurement or a clear reason.
- Update the tables in `TIPS.md` in the same change.
- Use `policies.json` for telemetry, promotions, AI, search engines, and extensions. Use `yuzu.js` for everything else: it only sets defaults, so the user can always change them.

## Settled decisions

Reopen one only with new evidence.

- Tracking protection is Standard, not Strict: Strict blocked little beyond uBlock and can break websites.
- `privacy.fingerprintingProtection` is set on its own: it gives that part of Strict without the blocking.
- Global Privacy Control stays at Firefox's default (private windows only): websites can see the change.
- The disk cache stays on: without it, pages load from the network after every restart.
- Safe Browsing stays on: turning it off removes phishing and malware warnings.
- uBlock's lists are not set by policy: that overwrites the user's choice at every start.
- There is no `user.js`: that file belongs to the user.

## Traps

- `main` is the release: the installers and the AUR package read it directly.
- The installers recognize their own files by `// YuzuFox` in `yuzu.js` and `policies.json`. Keep that text.
- `.yuzubak` is always the user's original file. Never overwrite it with a YuzuFox version.
- Change `install.sh` and `install.ps1` together. A changed path also needs a new PKGBUILD on the AUR.
- Do not write to profiles, except for the existing cleanup of old versions.
- Tags follow the Firefox version. If only YuzuFox changes, raise the second number (157.0, 157.1). pacman sorts 162.1 above 162.0.3, so after 162.1 the next tag is 162.2 or 163.0.

## Before you report done

```bash
python3 scripts/check_firefox.py && python3 scripts/test_checks.py
python3 -m json.tool policies.json >/dev/null
bash -n install.sh && shellcheck install.sh && ./install.sh --dry-run
```

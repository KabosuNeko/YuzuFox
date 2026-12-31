# YuzuFox

A small Firefox configuration: `policies.json`, `yuzu.js`, and two installers. `TIPS.md` says what each setting does and what it costs. The reasons and test results are in the commit messages.

## Goals, by weight

Privacy, including a fingerprint that is not too unique 30, less bloat 25, working websites and easy maintenance 25, performance 20.

## Adding or removing a preference

- It must differ from Firefox's default, still exist in stable Firefox, and have a measurement or a clear reason.
- Update the tables in `TIPS.md` in the same change: what it does, and its cost if there is one. Test details and source links go in the commit message.
- Use `policies.json` for telemetry, promotions, AI, search engines, extensions, and tracking protection. Use `yuzu.js` for everything else: it only sets defaults, so the user can always change them.

## Settled decisions

Reopen one only with new evidence.

- YuzuFox is for daily use: fast, simple, and private enough for most people. It is not for users who put privacy above everything else; do not add settings for them.
- When in doubt, leave it out. Every extra setting needs maintenance and can make the browser easier to recognize. Remove a setting when nobody would notice that it is gone.
- Moderate privacy. A website that breaks now and then is acceptable if the user can fix it in one click.
- Tracking protection is Strict, through the `EnableTrackingProtection` policy, so that it follows Mozilla's changes to Strict. The policy locks the choice in Settings; that is accepted. `browser.contentblocking.category` as a default in `yuzu.js` does nothing: Firefox resets it to Standard at startup.
- Firefox's exceptions for broken sites stay on. That needs `Locked` in the policy: without it, Firefox turns the convenience exceptions off at every start.
- Global Privacy Control is on: websites can see it, but it breaks nothing.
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

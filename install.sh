#!/usr/bin/env bash
#
# YuzuFox installer: yuzu.js + policies.json, system-wide (sudo).
#
# Supported platforms:
#   Linux  (distro packages and Snap)
#   macOS  (Firefox.app in /Applications)
#   Windows is NOT covered here — use install.ps1 instead.
#
# Paths:
#   Linux  /etc/firefox/policies/policies.json
#          /etc/firefox/defaults/pref/yuzu.js
#   macOS  /Applications/Firefox.app/Contents/Resources/distribution/policies.json
#          /Applications/Firefox.app/Contents/Resources/browser/defaults/preferences/yuzu.js
#
# Your own prefs go in <profile>/user.js, which YuzuFox does not touch. A user.js
# from an older YuzuFox is removed.
#
# Usage:
#   ./install.sh               install or update
#   ./install.sh --dry-run     preview without writing anything
#   ./install.sh --uninstall   remove YuzuFox (add --yes to skip the question)

set -euo pipefail

# YUZUFOX_REPO_URL lets CI install the files of the commit under test.
REPO_URL="${YUZUFOX_REPO_URL:-https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main}"
POLICIES_URL="$REPO_URL/policies.json"
PREFS_URL="$REPO_URL/yuzu.js"

say() { echo ":: $*"; }
say_note() { echo "    $*"; }
die() { echo "!!! Error: $*" >&2; exit 1; }

SYSTEM_TMP=""
cleanup() {
    [ -n "$SYSTEM_TMP" ] && rm -rf "$SYSTEM_TMP"
    return 0
}
trap cleanup EXIT

usage() {
    sed -n '2,22p' "$0" 2>/dev/null | grep -v '^#!' | sed 's/^# \{0,1\}//'
    exit 0
}

# --- Flags -------------------------------------------------------------------
DRY_RUN=0
UNINSTALL=0
YES=0
while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        --uninstall) UNINSTALL=1 ;;
        --yes|--all) YES=1 ;;   # --all: name used by older versions
        --system-only) ;;       # what every install does now
        -h|--help) usage ;;
        *) die "Unknown option: $1" ;;
    esac
    shift
done

# --- Detect OS ---------------------------------------------------------------
detect_os() {
    case "$(uname -s)" in
        Linux)  echo "linux" ;;
        Darwin) echo "macos" ;;
        *)      echo "unsupported" ;;
    esac
}

OS="$(detect_os)"
[ "$OS" = "unsupported" ] && {
    echo "!!! Error: unsupported OS '$(uname -s)'." >&2
    echo "    YuzuFox supports Linux and macOS here." >&2
    echo "    On Windows use install.ps1 instead." >&2
    exit 1
}

case "$OS" in
    linux)
        # Firefox reads this folder after its own, and updates do not touch it.
        PREFS_DEST="/etc/firefox/defaults/pref/yuzu.js"
        # Firefox derives this from its application name, so ESR reads it too.
        POLICIES_DEST="/etc/firefox/policies/policies.json"
        ;;
    macos)
        APP_DIR="/Applications/Firefox.app"
        POLICIES_DEST="$APP_DIR/Contents/Resources/distribution/policies.json"
        PREFS_DEST="$APP_DIR/Contents/Resources/browser/defaults/preferences/yuzu.js"
        ;;
esac

# --- Prerequisites ------------------------------------------------------------
for cmd in curl pgrep; do
    command -v "$cmd" &>/dev/null || die "'$cmd' is required but not installed."
done

if [ "$DRY_RUN" != "1" ]; then
    command -v sudo &>/dev/null || die "'sudo' is required."
fi

if [ "$OS" = "macos" ] && [ ! -d "/Applications/Firefox.app" ]; then
    die "/Applications/Firefox.app not found. Firefox must be installed first."
fi

# Firefox profile locations; every one that exists is used.
MOZ_DIRS=(
  "$HOME/.mozilla/firefox"
  "${XDG_CONFIG_HOME:-$HOME/.config}/mozilla/firefox"
  "$HOME/snap/firefox/common/.mozilla/firefox"
  "$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox"
  "$HOME/.var/app/org.mozilla.firefox/config/mozilla/firefox"
  "$HOME/Library/Application Support/Firefox"
)
PROFILES_INI_CANDIDATES=(
  "${MOZ_DIRS[0]}/profiles.ini"
  "${MOZ_DIRS[1]}/profiles.ini"
  "${MOZ_DIRS[2]}/profiles.ini"
  "${MOZ_DIRS[3]}/profiles.ini"
  "${MOZ_DIRS[4]}/profiles.ini"
  "${MOZ_DIRS[5]}/profiles.ini"
)

# -----------------------------------------------------------------------------
# Parse profiles.ini into global arrays: PROFILE_NAME[], PROFILE_PATH[]
# Path is relative to the profiles.ini dir (or absolute when IsRelative=0).
# -----------------------------------------------------------------------------
read_profiles() {
    local ini profiles_dir name path rel
    PROFILE_NAME=()
    PROFILE_PATH=()
    for ini in "${PROFILES_INI_CANDIDATES[@]}"; do
        [ -f "$ini" ] || continue
        profiles_dir=$(dirname "$ini")
        name=""; path=""; rel="1"
        while IFS= read -r line || [ -n "$line" ]; do
            case "$line" in
                "[Profile"*)
                    [ -n "$name" ] && [ -n "$path" ] && add_profile "$name" "$path"
                    name=""; path=""; rel="1"
                    ;;
                "Name="*) name="${line#Name=}" ;;
                "IsRelative="*) rel="${line#IsRelative=}" ;;
                "Path="*)
                    path="${line#Path=}"
                    if [ "$rel" = "1" ]; then
                        path="$profiles_dir/$path"
                    fi
                    ;;
            esac
        done < "$ini"
        [ -n "$name" ] && [ -n "$path" ] && add_profile "$name" "$path"
    done
    [ "${#PROFILE_NAME[@]}" -gt 0 ]
}

add_profile() { PROFILE_NAME+=("$1"); PROFILE_PATH+=("$2"); }

# --- System-wide actions ------------------------------------------------------
# Text found in YuzuFox's user.js, yuzu.js and policies.json (since August 2026). Our own files
# go to .yuzuprev, so .yuzubak always holds what the user had before YuzuFox.
YUZU_MARKER='AUTO-GENERATED from src/user.js|// YuzuFox|DuckDuckGo Lite'

backup_system_file() {
  local dest="$1" bak="$1.yuzubak"
  if sudo test -f "$dest"; then
    if sudo grep -qsE "$YUZU_MARKER" "$dest"; then bak="$dest.yuzuprev"; fi
    sudo cp -f "$dest" "$bak"
    say_note "[~] Existing $(basename "$dest") backed up to $bak"
  fi
}

restore_system_file() {
  local dest="$1"
  if sudo test -f "$dest" && ! sudo grep -qsE "$YUZU_MARKER" "$dest"; then
    say_note "[!] Kept $dest: it is not a YuzuFox file"
    return 0
  fi
  # Older installers could back up YuzuFox's own file; never restore that.
  if sudo test -f "$dest.yuzubak" && ! sudo grep -qsE "$YUZU_MARKER" "$dest.yuzubak"; then
    sudo mv -f "$dest.yuzubak" "$dest"
    say_note "[~] Restored $dest from backup"
  else
    sudo rm -f "$dest"
    sudo rm -f "$dest.yuzubak"
  fi
  sudo rm -f "$dest.yuzuprev"
}

# Older installers wrote yuzu.js into the Firefox folder, and the ESR policy where Firefox
# never reads it.
LEGACY_FILES=(
  /usr/lib/firefox/browser/defaults/preferences/yuzu.js
  /usr/lib64/firefox/browser/defaults/preferences/yuzu.js
  /usr/lib/firefox-esr/browser/defaults/preferences/yuzu.js
  /usr/lib64/firefox-esr/browser/defaults/preferences/yuzu.js
  /opt/firefox/browser/defaults/preferences/yuzu.js
  /usr/local/lib/firefox/browser/defaults/preferences/yuzu.js
  /etc/firefox-esr/policies/policies.json
)

remove_legacy_files() {
  local f
  [ "$OS" = "linux" ] || return 0
  for f in "${LEGACY_FILES[@]}"; do
    if sudo grep -qsE "$YUZU_MARKER" "$f"; then
      restore_system_file "$f"
      say_note "[~] Removed the old $f"
    fi
  done
}

install_system() {
  say "Downloading configuration files..."
  SYSTEM_TMP=$(mktemp -d)
  curl -fsSL "$POLICIES_URL" -o "$SYSTEM_TMP/policies.json" || die "Failed to download policies.json"
  curl -fsSL "$PREFS_URL" -o "$SYSTEM_TMP/yuzu.js" || die "Failed to download yuzu.js"

  say "Installing [$OS] (requires sudo)..."
  backup_system_file "$POLICIES_DEST"
  sudo mkdir -p "$(dirname "$POLICIES_DEST")"
  sudo cp -f "$SYSTEM_TMP/policies.json" "$POLICIES_DEST"
  backup_system_file "$PREFS_DEST"
  sudo mkdir -p "$(dirname "$PREFS_DEST")"
  sudo cp -f "$SYSTEM_TMP/yuzu.js" "$PREFS_DEST"
  # mktemp and a strict umask would leave these unreadable for other users
  sudo chmod 644 "$POLICIES_DEST" "$PREFS_DEST"
  remove_legacy_files
}

uninstall_system() {
  say "Restoring or removing files (requires sudo)..."
  restore_system_file "$POLICIES_DEST"
  restore_system_file "$PREFS_DEST"
  remove_legacy_files
}

# --- Profiles used by older versions ------------------------------------------
# Firefox copies user.js into prefs.js, where the values outlive it. Drop the ones YuzuFox set
# (same name and value) unless they are also in the file given as $2.
reset_old_prefs() {
  local dir="$1" keep="$2" tmp
  [ -f "$dir/prefs.js" ] || return 0
  tmp=$(mktemp "$dir/prefs.js.XXXXXX")
  awk 'FILENAME == ARGV[1] { if (/^user_pref\(/) old[$0]; next }
       FILENAME == ARGV[2] { delete old[$0]; next }
       !($0 in old)' "$dir/user.js" "$keep" "$dir/prefs.js" > "$tmp"
  if ! cmp -s "$tmp" "$dir/prefs.js"; then
    cp -pf "$dir/prefs.js" "$dir/prefs.js.yuzubak"
    cat "$tmp" > "$dir/prefs.js"
    say_note "[~] Reset old YuzuFox values in prefs.js (backup: prefs.js.yuzubak)"
  fi
  rm -f "$tmp"
}

# YuzuFox no longer writes to profiles: take out its user.js and hand user-overrides.js back
# as the user's own user.js.
clean_profiles() {
  local p keep
  read_profiles || return 0
  for p in "${PROFILE_PATH[@]}"; do
    grep -qsE "$YUZU_MARKER" "$p/user.js" || continue
    keep=/dev/null
    [ -f "$p/user-overrides.js" ] && keep="$p/user-overrides.js"
    reset_old_prefs "$p" "$keep"
    cp -f "$p/user.js" "$p/user.js.yuzuprev"
    rm -f "$p/user.js"
    if [ -f "$p/user-overrides.js" ]; then
      mv "$p/user-overrides.js" "$p/user.js"
      say_note "[~] $p: user-overrides.js is now your user.js"
    else
      say_note "[~] $p: removed YuzuFox's old user.js"
    fi
  done
}

# --- Main ---------------------------------------------------------------------
if [ "$DRY_RUN" = "1" ]; then
  ACTION="install"
  [ "$UNINSTALL" = "1" ] && ACTION="restore or remove"
  say "[DRY-RUN] [$OS] Would $ACTION:"
  say_note "$POLICIES_DEST"
  say_note "$PREFS_DEST"
  exit 0
fi

if pgrep -x firefox &>/dev/null || pgrep -x firefox-esr &>/dev/null; then
  die "Firefox is running. Please close it first."
fi

if [ "$UNINSTALL" = "1" ]; then
  if [ "$YES" != "1" ]; then
    [ -t 0 ] || die "cannot ask for confirmation: stdin is not a terminal. Use --yes."
    read -rp ":: Remove YuzuFox and restore the files it replaced? [y/N] " confirm
    case "$confirm" in y|Y) ;; *) say "Aborted."; exit 1 ;; esac
  fi
  uninstall_system
else
  install_system
fi
clean_profiles
say "Done. Restart Firefox to apply."

#!/usr/bin/env bash
#
# YuzuFox — one installer for everything:
#   1. system-wide settings (yuzu.js + policies.json, sudo)
#   2. your own prefs       (user.js + user-overrides.js, pick profiles, no sudo)
#
# Supported platforms:
#   Linux  (distro-packaged Firefox)
#   macOS  (Firefox.app in /Applications)
#   Windows is NOT covered here — use install.ps1 instead.
#
# Paths (verified against Mozilla admin docs + cachyos-firefox-settings):
#   policies.json:
#     Linux  /etc/firefox/policies/policies.json
#     macOS  /Applications/Firefox.app/Contents/Resources/distribution/policies.json
#   yuzu.js (defaults/preferences):
#     Linux  /usr/lib/firefox/browser/defaults/preferences/yuzu.js
#     macOS  /Applications/Firefox.app/Contents/Resources/browser/defaults/preferences/yuzu.js
#
# Put your own prefs in <profile>/user-overrides.js; they are appended to user.js.
#
# Usage:
#   ./install.sh                   install system settings + ask for profiles
#   ./install.sh --system-only     system-wide settings only
#   ./install.sh --profiles-only   per-profile user.js only
#   ./install.sh --dry-run         preview without writing anything
#   ./install.sh --uninstall       remove system settings + user.js

set -euo pipefail

# YUZUFOX_REPO_URL lets CI install the files of the commit under test.
REPO_URL="${YUZUFOX_REPO_URL:-https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main}"
POLICIES_URL="$REPO_URL/policies.json"
PREFS_URL="$REPO_URL/yuzu.js"
USERJS_URL="$REPO_URL/user.js"

say() { echo ":: $*"; }
say_note() { echo "    $*"; }
die() { echo "!!! Error: $*" >&2; exit 1; }

SYSTEM_TMP=""
USERJS_TMP=""
cleanup() {
    [ -n "$SYSTEM_TMP" ] && rm -rf "$SYSTEM_TMP"
    [ -n "$USERJS_TMP" ] && rm -rf "$USERJS_TMP"
    return 0
}
trap cleanup EXIT

usage() {
    sed -n '2,27p' "$0" 2>/dev/null | grep -v '^#!' | sed 's/^# \{0,1\}//'
    exit 0
}

# --- Flags -------------------------------------------------------------------
DRY_RUN=0
UNINSTALL=0
ALL=0
MODE="all"   # all | system | profiles
while [ $# -gt 0 ]; do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        --uninstall) UNINSTALL=1 ;;
        --system-only) MODE="system" ;;
        --profiles-only) MODE="profiles" ;;
        --all) ALL=1 ;;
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

# Locate the Firefox installation on distros that do not use /usr/lib/firefox.
detect_linux_prefs_dir() {
    local dir
    for dir in \
        /usr/lib/firefox \
        /usr/lib64/firefox \
        /usr/lib/firefox-esr \
        /usr/lib64/firefox-esr \
        /opt/firefox \
        /usr/local/lib/firefox; do
        # omni.ja ships with every build; the preferences directory may not exist
        # yet, or may be left over from an install that wrote to the wrong place.
        if [ -f "$dir/omni.ja" ]; then
            printf '%s\n' "$dir/browser/defaults/preferences"
            return 0
        fi
    done
    return 1
}

# Fail fast when we would need to prompt but stdin is not a terminal
# (e.g. `curl ... | bash` consumes stdin, so read -rp never sees the
# keyboard). Suggest the two non-interactive escapes.
require_tty() {
    [ -t 0 ] || die "cannot prompt: stdin is not a terminal (curl | bash). Use --all, or download and run locally: curl -fsSL -o yuzufox-install.sh $REPO_URL/install.sh && bash yuzufox-install.sh"
}

PREFS_FOUND=1
OS="$(detect_os)"
[ "$OS" = "unsupported" ] && {
    echo "!!! Error: unsupported OS '$(uname -s)'." >&2
    echo "    YuzuFox supports Linux and macOS here." >&2
    echo "    On Windows use install.ps1 instead." >&2
    exit 1
}

case "$OS" in
    linux)
        if PREFS_DIR=$(detect_linux_prefs_dir); then
            PREFS_DEST="$PREFS_DIR/yuzu.js"
        else
            # Snap, Flatpak or a custom location: only used to clean up on uninstall.
            PREFS_FOUND=0
            PREFS_DEST="/usr/lib/firefox/browser/defaults/preferences/yuzu.js"
        fi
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

# Root is only needed for system-wide writes; --profiles-only and dry runs work
# in rootless containers and on systems without sudo.
if [ "$MODE" != "profiles" ] && [ "$DRY_RUN" != "1" ]; then
    command -v sudo &>/dev/null || die "'sudo' is required for system-wide changes."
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

# -----------------------------------------------------------------------------
# Ask which profiles to touch; fills SELECTED_IDX[].
# -----------------------------------------------------------------------------
select_profiles() {
  local i selection
  if [ "$ALL" = "1" ]; then
    SELECTED_IDX=("${!PROFILE_NAME[@]}")
    return
  fi
  require_tty
  say "Available Firefox profiles:"
  for i in "${!PROFILE_NAME[@]}"; do
    if [ -d "${PROFILE_PATH[$i]}" ]; then
      say_note "[$((i+1))] ${PROFILE_NAME[$i]}  (${PROFILE_PATH[$i]})"
    else
      say_note "[$((i+1))] ${PROFILE_NAME[$i]}  (missing: ${PROFILE_PATH[$i]})"
    fi
  done
  echo
  read -rp "    Select profile numbers to install to (space separated, or 'all'): " selection
  case "$selection" in
      "" ) die "No selection given." ;;
      all) SELECTED_IDX=("${!PROFILE_NAME[@]}") ;;
      *)
          SELECTED_IDX=()
          for n in $selection; do
              case "$n" in
                  *[!0-9]*|"") die "Invalid selection: $n" ;;
                  *)
                      if [ "$n" -ge 1 ] 2>/dev/null && [ "$n" -le "${#PROFILE_NAME[@]}" ]; then
                          :
                      else
                          die "Out of range: $n"
                      fi
                      ;;
              esac
              SELECTED_IDX+=("$((n-1))")
          done
          ;;
  esac
}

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

PREFS_SKIP_NOTE="No distro-packaged Firefox found (Snap, Flatpak or custom location): yuzu.js skipped."

install_system() {
  say "Downloading configuration files..."
  SYSTEM_TMP=$(mktemp -d)
  curl -fsSL "$POLICIES_URL" -o "$SYSTEM_TMP/policies.json" || die "Failed to download policies.json"
  curl -fsSL "$PREFS_URL" -o "$SYSTEM_TMP/yuzu.js" || die "Failed to download yuzu.js"

  say "Installing system-wide [$OS] (requires sudo)..."
  backup_system_file "$POLICIES_DEST"
  sudo mkdir -p "$(dirname "$POLICIES_DEST")"
  sudo cp -f "$SYSTEM_TMP/policies.json" "$POLICIES_DEST"
  if [ "$PREFS_FOUND" = "0" ]; then
    say_note "[!] $PREFS_SKIP_NOTE"
    say_note "policies.json installed. Restart Firefox to apply."
    return 0
  fi
  backup_system_file "$PREFS_DEST"
  sudo mkdir -p "$(dirname "$PREFS_DEST")"
  sudo cp -f "$SYSTEM_TMP/yuzu.js" "$PREFS_DEST"
  say_note "Settings installed. Restart Firefox to apply."
}

uninstall_system() {
  echo "    This will restore (or remove) the YuzuFox system files:"
  echo "    - $POLICIES_DEST"
  echo "    - $PREFS_DEST"
  if [ "$ALL" != "1" ]; then
    require_tty
    read -rp "    Continue? [y/N] " confirm
    if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
      say_note "Aborted."
      return 1
    fi
  fi
  say "Restoring or removing files (requires sudo)..."
  restore_system_file "$POLICIES_DEST"
  restore_system_file "$PREFS_DEST"
  # Older installers wrote the ESR policy here, where Firefox never reads it.
  local legacy="/etc/firefox-esr/policies/policies.json"
  if sudo grep -qsE "$YUZU_MARKER" "$legacy"; then
    restore_system_file "$legacy"
  fi
  say_note "Done."
}

# --- Per-profile actions ------------------------------------------------------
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

install_profiles() {
  say "Downloading user.js..."
  USERJS_TMP=$(mktemp -d)
  curl -fsSL "$USERJS_URL" -o "$USERJS_TMP/user.js" || die "Failed to download user.js"

  select_profiles
  for i in "${SELECTED_IDX[@]}"; do
    p="${PROFILE_PATH[$i]}"
    [ -d "$p" ] || { say_note "[!] Skipped missing profile ${PROFILE_NAME[$i]} ($p)"; continue; }
    if [ -f "$p/user.js" ]; then
      bak="user.js.yuzubak"
      if grep -qE "$YUZU_MARKER" "$p/user.js"; then
        bak="user.js.yuzuprev"
        keep=/dev/null
        [ -f "$p/user-overrides.js" ] && keep="$p/user-overrides.js"
        reset_old_prefs "$p" "$keep"
      fi
      cp -f "$p/user.js" "$p/$bak"
      say_note "[~] Existing user.js backed up to $bak"
    fi
    # cp would write through a symlink, into the dotfiles it points at
    rm -f "$p/user.js"
    cp -f "$USERJS_TMP/user.js" "$p/user.js"
    if [ -f "$p/user-overrides.js" ]; then
      { echo; cat "$p/user-overrides.js"; } >> "$p/user.js"
      say_note "[+] Appended user-overrides.js"
    fi
    say_note "[+] Installed ${PROFILE_NAME[$i]} ($p/user.js)"
  done
  say "user.js installed to selected profiles. Restart Firefox to apply."
}

uninstall_profiles() {
  select_profiles
  for i in "${SELECTED_IDX[@]}"; do
    f="${PROFILE_PATH[$i]}/user.js"
    if [ -f "$f" ] && ! grep -qE "$YUZU_MARKER" "$f"; then
      say_note "[!] Kept $f: it is not a YuzuFox file"
    elif [ -f "$f" ]; then
      keep=/dev/null
      [ -f "${PROFILE_PATH[$i]}/user-overrides.js" ] && keep="${PROFILE_PATH[$i]}/user-overrides.js"
      reset_old_prefs "${PROFILE_PATH[$i]}" "$keep"
      rm -f "$f"
      say_note "[+] Removed $f"
    else
      say_note "[~] No user.js in ${PROFILE_PATH[$i]}"
    fi
  done
  say "Done. Restart Firefox to apply."
}

# --- Main ---------------------------------------------------------------------

# curl | bash consumes stdin, so any read prompt would silently get EOF.
# Fail fast BEFORE touching the system: if we will need to ask anything
# (profile picker, or the uninstall confirmation) and stdin is not a
# terminal and the caller did not pass --all, refuse to start.
if [ "$ALL" != "1" ] && [ ! -t 0 ] && { [ "$MODE" != "system" ] || [ "$UNINSTALL" = "1" ]; }; then
  require_tty
fi

if [ "$DRY_RUN" != "1" ] && { pgrep -x firefox &>/dev/null || pgrep -x firefox-esr &>/dev/null; }; then
  die "Firefox is running. Please close it first."
fi

DRY_ACTION="install"
[ "$UNINSTALL" = "1" ] && DRY_ACTION="restore or remove"

if [ "$MODE" != "profiles" ]; then
  if [ "$DRY_RUN" = "1" ]; then
    say "[DRY-RUN] [$OS] Would $DRY_ACTION:"
    say_note "    - $POLICIES_DEST"
    if [ "$PREFS_FOUND" = "1" ]; then
      say_note "    - $PREFS_DEST"
    else
      say_note "[!] $PREFS_SKIP_NOTE"
    fi
  elif [ "$UNINSTALL" = "1" ]; then
    say "YuzuFox [$OS] — Uninstall system settings"
    uninstall_system
  else
    install_system
  fi
fi

if [ "$MODE" != "system" ]; then
  if read_profiles; then
    if [ "$DRY_RUN" = "1" ]; then
      say "[DRY-RUN] Would $DRY_ACTION user.js in:"
      select_profiles
      for idx in "${SELECTED_IDX[@]}"; do
        say_note "  $(basename "${PROFILE_PATH[$idx]}")/user.js"
      done
      exit 0
    elif [ "$UNINSTALL" = "1" ]; then
      say "Uninstall per-profile user.js"
      uninstall_profiles
    else
      install_profiles
    fi
  else
    if [ "$MODE" = "profiles" ]; then
      die "No profiles.ini found (tried: ${PROFILES_INI_CANDIDATES[*]})"
    fi
    say_note "[!] No Firefox profiles found — skipped per-profile user.js (system-wide was applied)."
  fi
fi
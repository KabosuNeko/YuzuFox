<#
.SYNOPSIS
Install or uninstall YuzuFox on Windows.

.DESCRIPTION
Requires Administrator. Firefox must not be running.
  policies.json  -> %ProgramFiles%\Mozilla Firefox\distribution\policies.json
  yuzu.js        -> %ProgramFiles%\Mozilla Firefox\browser\defaults\preferences\yuzu.js

Your own prefs go in <profile>\user.js, which YuzuFox does not touch. A user.js from
an older YuzuFox is removed.

.PARAMETER DryRun
Show the paths, write nothing.

.PARAMETER Uninstall
Remove YuzuFox instead of installing.

.PARAMETER ResetPrefs
Only remove values that older versions left in prefs.js. Does not need Administrator.

.PARAMETER Yes
Skip the uninstall confirmation. -All is the name older versions used.

.EXAMPLE
irm https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main/install.ps1 -OutFile install.ps1
.\install.ps1

.EXAMPLE
.\install.ps1 -Uninstall
#>
param(
    [switch]$DryRun,
    [switch]$Uninstall,
    [switch]$ResetPrefs,
    [Alias("All")][switch]$Yes
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# YUZUFOX_REPO_URL lets CI install the files of the commit under test.
$RepoUrl      = if ($env:YUZUFOX_REPO_URL) { $env:YUZUFOX_REPO_URL } else { "https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main" }
$PoliciesUrl  = "$RepoUrl/policies.json"
$PrefsUrl     = "$RepoUrl/yuzu.js"
$OldPrefsUrl  = "$RepoUrl/old-prefs.txt"
$Stamp        = Get-Date -Format "yyyyMMdd-HHmmss"

function Say     { Write-Host ":: $args" }
function SayNote { Write-Host "    $args" }

function Fail([string]$Message) {
    Write-Host "!!! Error: $Message" -ForegroundColor Red
    exit 1
}

# --- Helpers ------------------------------------------------------------
function Find-FirefoxDir {
    $candidates = @(
        "${env:ProgramFiles}\Mozilla Firefox",
        "${env:ProgramFiles(x86)}\Mozilla Firefox",
        "${env:LOCALAPPDATA}\Mozilla Firefox"
    )
    foreach ($d in $candidates) {
        if (Test-Path "$d\firefox.exe") { return $d }
        if (Test-Path "$d\distribution\policies.json") { return $d }
    }
    return ""
}

# Text found in YuzuFox's user.js, yuzu.js and policies.json (since August 2026).
function Test-YuzuFile([string]$Path) {
    [bool](Select-String -LiteralPath $Path -SimpleMatch -Quiet -Pattern "AUTO-GENERATED from src/user.js", "// YuzuFox", "DuckDuckGo Lite")
}

# Our own files go to .yuzuprev-<date>, never overwritten or deleted because they may hold the
# user's edits, so .yuzubak always holds what the user had before YuzuFox.
function Backup-ExistingFile([string]$Dest, [string]$New) {
    if (Test-Path -LiteralPath $Dest) {
        if ((Get-FileHash -LiteralPath $Dest).Hash -eq (Get-FileHash -LiteralPath $New).Hash) { return }
        $bak = if (Test-YuzuFile $Dest) { "$Dest.yuzuprev-$Stamp" } else { "$Dest.yuzubak" }
        Copy-Item -Force -LiteralPath $Dest $bak
        SayNote "[~] Existing $(Split-Path -Leaf $Dest) backed up to $bak"
    }
}

function Restore-SystemFile([string]$Dest) {
    if ((Test-Path -LiteralPath $Dest) -and -not (Test-YuzuFile $Dest)) {
        SayNote "[!] Kept ${Dest}: it is not a YuzuFox file"
        return
    }
    # Older installers could back up YuzuFox's own file; never restore that.
    if ((Test-Path "$Dest.yuzubak") -and -not (Test-YuzuFile "$Dest.yuzubak")) {
        Move-Item -Force "$Dest.yuzubak" $Dest
        SayNote "[~] Restored $Dest from backup"
    }
    else {
        Remove-Item -Force -ErrorAction SilentlyContinue $Dest, "$Dest.yuzubak"
    }
}

# Firefox copies user.js into prefs.js, where the values outlive it. Drop the ones YuzuFox set
# (same name and value, listed in $List) unless they are also in $KeepFile.
function Reset-OldPref([string]$Dir, [string]$List, [string]$KeepFile) {
    $prefs = Join-Path $Dir "prefs.js"
    if (-not (Test-Path -LiteralPath $prefs)) { return }
    $utf8 = New-Object System.Text.UTF8Encoding $false
    $keep = @()
    if (Test-Path -LiteralPath $KeepFile) { $keep = [IO.File]::ReadAllLines($KeepFile, $utf8) }
    $old = @([IO.File]::ReadAllLines($List, $utf8) |
        Where-Object { $_.StartsWith("user_pref(") -and $keep -cnotcontains $_ })
    $lines = [IO.File]::ReadAllLines($prefs, $utf8)
    $new = @($lines | Where-Object { $old -cnotcontains $_ })
    if ($new.Count -eq $lines.Count) { return }
    $bak = "$prefs.yuzubak"
    if (Test-Path -LiteralPath $bak) { $bak = "$bak-$Stamp" }
    Copy-Item -LiteralPath $prefs $bak
    [IO.File]::WriteAllLines($prefs, [string[]]$new, $utf8)
    SayNote "[~] Reset old YuzuFox values in prefs.js (backup: $bak)"
}

function Check-Elevated {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]$identity
    $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-ProfileDir {
    $ini = "$env:APPDATA\Mozilla\Firefox\profiles.ini"
    if (-not (Test-Path $ini)) { return }
    $relative = $true
    foreach ($line in Get-Content -Encoding UTF8 $ini) {
        if ($line -match '^\s*\[') { $relative = $true }
        elseif ($line -match '^\s*IsRelative=(.+)$') { $relative = $Matches[1].Trim() -eq '1' }
        elseif ($line -match '^\s*Path=(.+)$') {
            if ($relative) { Join-Path (Split-Path -Parent $ini) $Matches[1].Trim() } else { $Matches[1].Trim() }
        }
    }
}

# YuzuFox no longer writes to profiles: take out its user.js and hand user-overrides.js back
# as the user's own user.js.
function Clear-OldProfile {
    foreach ($dir in Get-ProfileDir) {
        $userJs = Join-Path $dir "user.js"
        if (-not (Test-Path -LiteralPath $userJs) -or -not (Test-YuzuFile $userJs)) { continue }
        $overrides = Join-Path $dir "user-overrides.js"
        Reset-OldPref $dir $userJs $overrides
        Copy-Item -Force -LiteralPath $userJs "$userJs.yuzuprev"
        Remove-Item -Force -LiteralPath $userJs
        if (Test-Path -LiteralPath $overrides) {
            Move-Item -LiteralPath $overrides $userJs
            SayNote "[~] ${dir}: user-overrides.js is now your user.js"
        }
        else { SayNote "[~] ${dir}: removed YuzuFox's old user.js" }
    }
}

# For profiles whose old user.js is already gone. Only on request: it also resets a value the
# user chose if an older YuzuFox set the same one.
function Reset-AllPref {
    $list = Join-Path $env:TEMP "yuzufox-old-prefs.txt"
    Invoke-WebRequest -Uri $OldPrefsUrl -OutFile $list -UseBasicParsing
    try { foreach ($dir in Get-ProfileDir) { Reset-OldPref $dir $list (Join-Path $dir "user.js") } }
    finally { Remove-Item -Force $list -ErrorAction SilentlyContinue }
}

# --- Main ---------------------------------------------------------------
$FirefoxDir = Find-FirefoxDir
if (-not $FirefoxDir) {
    if (-not $DryRun) { Fail "Firefox not found (default location). Install it first." }
    $FirefoxDir = "${env:ProgramFiles}\Mozilla Firefox"
}
$PoliciesDest = Join-Path $FirefoxDir "distribution\policies.json"
$PrefsDest    = Join-Path $FirefoxDir "browser\defaults\preferences\yuzu.js"

if ($DryRun) {
    $action = if ($Uninstall) { "restore or remove" } else { "install" }
    Say "[DRY-RUN] Would ${action}:"
    SayNote $PoliciesDest
    SayNote $PrefsDest
    exit 0
}

if (Get-Process firefox -ErrorAction SilentlyContinue) { Fail "Firefox is running. Please close it first." }
if ($ResetPrefs) {
    Clear-OldProfile
    Reset-AllPref
    Say "Done."
    exit 0
}
if (-not (Check-Elevated)) { Fail "Administrator rights required. Run this from an Administrator PowerShell." }

if ($Uninstall) {
    if (-not $Yes -and (Read-Host ":: Remove YuzuFox and restore the files it replaced? [y/N]") -notmatch '^[yY]') {
        Say "Aborted."
        exit 1
    }
    foreach ($dest in $PoliciesDest, $PrefsDest) { Restore-SystemFile $dest }
}
else {
    $tmp = Join-Path $env:TEMP "yuzufox"
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    try {
        Say "Downloading configuration files..."
        Invoke-WebRequest -Uri $PoliciesUrl -OutFile "$tmp\policies.json" -UseBasicParsing
        Invoke-WebRequest -Uri $PrefsUrl    -OutFile "$tmp\yuzu.js"       -UseBasicParsing
        Say "Installing to $FirefoxDir..."
        foreach ($dest in $PoliciesDest, $PrefsDest) {
            $new = Join-Path $tmp (Split-Path -Leaf $dest)
            Backup-ExistingFile $dest $new
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
            Copy-Item -Force $new $dest
        }
    }
    finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
}

Clear-OldProfile
Say "Done. Restart Firefox to apply."
exit 0

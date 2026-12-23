<#
.SYNOPSIS
Install or uninstall YuzuFox on Windows - system-wide settings + per-profile user.js.

.DESCRIPTION
System-wide (requires Administrator):
  policies.json  -> %ProgramFiles%\Mozilla Firefox\distribution\policies.json
  yuzu.js        -> %ProgramFiles%\Mozilla Firefox\browser\defaults\preferences\yuzu.js

Per-profile (Firefox must not be running):
  user.js        -> picked profiles under %APPDATA%\Mozilla\Firefox\Profiles\
  Your own prefs in <profile>\user-overrides.js are appended to user.js.

.PARAMETER DryRun
Preview paths and profiles, write nothing.

.PARAMETER Uninstall
Remove settings instead of installing.

.PARAMETER SystemOnly
System-wide yuzu.js + policies.json only (skip per-profile user.js).

.PARAMETER ProfilesOnly
Per-profile user.js only (no Administrator needed).

.PARAMETER All
Use every profile without asking, and skip the uninstall confirmation (non-interactive).

.EXAMPLE
irm https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main/install.ps1 -OutFile install.ps1
.\install.ps1

.EXAMPLE
.\install.ps1 -DryRun

.EXAMPLE
.\install.ps1 -Uninstall

.EXAMPLE
.\install.ps1 -ProfilesOnly
#>
param(
    [switch]$DryRun,
    [switch]$Uninstall,
    [switch]$SystemOnly,
    [switch]$ProfilesOnly,
    [switch]$All
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# YUZUFOX_REPO_URL lets CI install the files of the commit under test.
$RepoUrl      = if ($env:YUZUFOX_REPO_URL) { $env:YUZUFOX_REPO_URL } else { "https://raw.githubusercontent.com/KabosuNeko/YuzuFox/main" }
$PoliciesUrl  = "$RepoUrl/policies.json"
$PrefsUrl     = "$RepoUrl/yuzu.js"
$UserJsUrl    = "$RepoUrl/user.js"

function Say     { Write-Host ":: $args" }
function SayNote { Write-Host "    $args" }

# --- Mode ---------------------------------------------------------------
if ($SystemOnly)    { $Mode = "system" }
elseif ($ProfilesOnly) { $Mode = "profiles" }
else                { $Mode = "all" }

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

# Our own files go to .yuzuprev, so .yuzubak always holds what the user had before YuzuFox.
function Backup-ExistingFile([string]$Dest) {
    if (Test-Path -LiteralPath $Dest) {
        $bak = if (Test-YuzuFile $Dest) { "$Dest.yuzuprev" } else { "$Dest.yuzubak" }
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
    Remove-Item -Force -ErrorAction SilentlyContinue "$Dest.yuzuprev"
}

# Firefox copies user.js into prefs.js, where the values outlive it. Drop the ones YuzuFox set
# (same name and value) unless they are also in user-overrides.js.
function Reset-OldPref([string]$Dir) {
    $prefs = Join-Path $Dir "prefs.js"
    if (-not (Test-Path -LiteralPath $prefs)) { return }
    $utf8 = New-Object System.Text.UTF8Encoding $false
    $keep = @()
    $overrides = Join-Path $Dir "user-overrides.js"
    if (Test-Path -LiteralPath $overrides) { $keep = [IO.File]::ReadAllLines($overrides, $utf8) }
    $old = @([IO.File]::ReadAllLines((Join-Path $Dir "user.js"), $utf8) |
        Where-Object { $_.StartsWith("user_pref(") -and $keep -cnotcontains $_ })
    $lines = [IO.File]::ReadAllLines($prefs, $utf8)
    $new = @($lines | Where-Object { $old -cnotcontains $_ })
    if ($new.Count -eq $lines.Count) { return }
    Copy-Item -Force -LiteralPath $prefs "$prefs.yuzubak"
    [IO.File]::WriteAllLines($prefs, [string[]]$new, $utf8)
    SayNote "[~] Reset old YuzuFox values in prefs.js (backup: prefs.js.yuzubak)"
}

function Check-Elevated {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]$identity
    $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# ==========================================================================
#   SYSTEM-WIDE
# ==========================================================================
if (-not $DryRun -and (Get-Process firefox -ErrorAction SilentlyContinue)) {
    Write-Host "!!! Error: Firefox is running. Please close it first." -ForegroundColor Red
    exit 1
}

$DryAction = if ($Uninstall) { "restore or remove" } else { "install" }

if ($Mode -ne "profiles") {
    # Dry-run never needs elevation - just preview paths
    if ($DryRun) {
        $FirefoxDir = Find-FirefoxDir
        if (-not $FirefoxDir) { $FirefoxDir = "${env:ProgramFiles}\Mozilla Firefox" }
        $PoliciesDest = Join-Path $FirefoxDir "distribution\policies.json"
        $PrefsDest    = Join-Path $FirefoxDir "browser\defaults\preferences\yuzu.js"
        Say "YuzuFox [Windows]  -  Firefox: $FirefoxDir"
        Say "[DRY-RUN] Would ${DryAction}:"
        SayNote "$PoliciesDest"
        SayNote "$PrefsDest"
    }
    elseif ($Uninstall) {
        $isAdmin = Check-Elevated
        if (-not $isAdmin) {
            if ($Mode -eq "system") {
                Write-Host "!!! Error: Administrator rights required for system-wide." -ForegroundColor Red
                Write-Host "    Use -ProfilesOnly for per-profile only, or re-run elevated." -ForegroundColor Red
                exit 1
            }
            Write-Host "!! Warning: Not elevated - skipping system-wide uninstall (policies.json + yuzu.js)." -ForegroundColor Yellow
        }
        else {
            $FirefoxDir = Find-FirefoxDir
            if (-not $FirefoxDir) {
                Write-Host "!!! Error: Firefox not found (default location). Install it first." -ForegroundColor Red
                if ($Mode -eq "system") { exit 1 }
                Write-Host "    Skipping system-wide; continuing to per-profile..." -ForegroundColor Yellow
            }
            else {
                $PoliciesDest = Join-Path $FirefoxDir "distribution\policies.json"
                $PrefsDest    = Join-Path $FirefoxDir "browser\defaults\preferences\yuzu.js"
                Say "YuzuFox [Windows]  -  Firefox: $FirefoxDir"
                Say "Uninstall system settings - this will remove:"
                SayNote "$PoliciesDest"
                SayNote "$PrefsDest"
                $c = if ($All) { "y" } else { Read-Host "    Continue? [y/N]" }
                if ($c -notmatch '^[yY]') {
                    Say "Aborted."
                    if ($Mode -eq "system") { exit 1 }
                }
                else {
                    foreach ($dest in @($PoliciesDest, $PrefsDest)) { Restore-SystemFile $dest }
                    SayNote "System-wide settings removed."
                }
            }
        }
    }
    else {
        $isAdmin = Check-Elevated
        if (-not $isAdmin) {
            if ($Mode -eq "system") {
                Write-Host "!!! Error: Administrator rights required for system-wide." -ForegroundColor Red
                Write-Host "    Use -ProfilesOnly for per-profile only, or re-run elevated." -ForegroundColor Red
                exit 1
            }
            Write-Host "!! Warning: Not elevated - skipping system-wide settings (policies.json + yuzu.js)." -ForegroundColor Yellow
            Write-Host "    Install user.js per-profile only; re-run elevated for the full install." -ForegroundColor Yellow
        }
        else {
            $FirefoxDir = Find-FirefoxDir
            if (-not $FirefoxDir) {
                Write-Host "!!! Error: Firefox not found (default location). Install it first." -ForegroundColor Red
                if ($Mode -eq "system") { exit 1 }
                Write-Host "    Skipping system-wide; continuing to per-profile..." -ForegroundColor Yellow
            }
            else {
                $PoliciesDest = Join-Path $FirefoxDir "distribution\policies.json"
                $PrefsDest    = Join-Path $FirefoxDir "browser\defaults\preferences\yuzu.js"
                Say "YuzuFox [Windows]  -  Firefox: $FirefoxDir"
                $tmp = Join-Path $env:TEMP "yuzufox-sys"
                New-Item -ItemType Directory -Force -Path $tmp | Out-Null
                try {
                    Say "Downloading system configuration..."
                    Invoke-WebRequest -Uri $PoliciesUrl -OutFile "$tmp\policies.json" -UseBasicParsing
                    Invoke-WebRequest -Uri $PrefsUrl    -OutFile "$tmp\yuzu.js"     -UseBasicParsing
                    Say "Installing system-wide (requires Administrator)..."
                    foreach ($dest in @($PoliciesDest, $PrefsDest)) { Backup-ExistingFile $dest }
                    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $PoliciesDest) | Out-Null
                    Copy-Item -Force "$tmp\policies.json" $PoliciesDest
                    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $PrefsDest) | Out-Null
                    Copy-Item -Force "$tmp\yuzu.js" $PrefsDest
                    SayNote "System settings installed."
                }
                finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
            }
        }
    }
}

# ==========================================================================
#   PER-PROFILE  user.js
# ==========================================================================
if ($Mode -ne "system") {
    $profilesIni = "$env:APPDATA\Mozilla\Firefox\profiles.ini"
    if (-not (Test-Path $profilesIni)) {
        if ($Mode -eq "profiles") {
            Write-Host "!!! Error: No profiles.ini at $profilesIni" -ForegroundColor Red
            exit 1
        }
        SayNote "[!] No Firefox profiles found - skipping per-profile user.js (system-wide was applied)."
    }
    else {
        $profilesDir = Split-Path -Parent $profilesIni
        $Profiles = [System.Collections.Generic.List[PSObject]]::new()
        $inProfile = $false; $pName = ""; $pPath = ""; $pRel = $true

        foreach ($line in Get-Content $profilesIni) {
            $t = $line.Trim()
            if ($t -match '^\[Profile') {
                if ($pName -and $pPath) {
                    if ($pRel) { $pPath = Join-Path $profilesDir $pPath }
                    $Profiles.Add([PSCustomObject]@{Name=$pName; Path=$pPath})
                }
                $pName = ""; $pPath = ""; $pRel = $true
            }
            elseif ($t -match '^Name=(.+)$')       { $pName = $Matches[1] }
            elseif ($t -match '^Path=(.+)$')       { $pPath = $Matches[1] }
            elseif ($t -match '^IsRelative=(.+)$') { $pRel = ($Matches[1] -eq '1') }
        }
        if ($pName -and $pPath) {
            if ($pRel) { $pPath = Join-Path $profilesDir $pPath }
            $Profiles.Add([PSCustomObject]@{Name=$pName; Path=$pPath})
        }

        if ($Profiles.Count -eq 0) {
            if ($Mode -eq "profiles") {
                Write-Host "!!! Error: No profiles found in $profilesIni" -ForegroundColor Red
                exit 1
            }
            SayNote "[!] No Firefox profiles found - skipping per-profile user.js (system-wide was applied)."
        }
        else {
            # --- Selection ---------------------------------------------------
            $Selected = @()
            if ($DryRun) {
                Say "[DRY-RUN] Would $DryAction user.js in:"
                for ($i = 0; $i -lt $Profiles.Count; $i++) {
                    $p = $Profiles[$i]
                    $ex = if (-not $Uninstall -and (Test-Path (Join-Path $p.Path "user.js"))) { " [backup -> user.js.yuzubak]" } else { "" }
                    SayNote "[$($i+1)] $($p.Name)  ($($p.Path))$ex"
                }
                Say "Done."; exit 0
            }

            if ($All) {
                for ($i = 0; $i -lt $Profiles.Count; $i++) { $Selected += $i }
            }
            else {
                Say "Available profiles:"
                for ($i = 0; $i -lt $Profiles.Count; $i++) {
                    $p = $Profiles[$i]
                    $ex = if ($Uninstall -and (Test-Path (Join-Path $p.Path "user.js"))) { " [has user.js]" }
                          elseif (-not $Uninstall -and (Test-Path (Join-Path $p.Path "user.js"))) { " [backup -> user.js.yuzubak]" }
                          else { "" }
                    SayNote "[$($i+1)] $($p.Name)  ($($p.Path))$ex"
                }
                ""
                $sel = Read-Host "    Select profile numbers (space separated, or 'all')"
                if (-not $sel) { Write-Host "!!! Error: No selection given." -ForegroundColor Red; exit 1 }
                if ($sel -eq "all") {
                    for ($i = 0; $i -lt $Profiles.Count; $i++) { $Selected += $i }
                }
                else {
                    foreach ($n in ($sel -split '\s+')) {
                        if ($n -match '^\d+$' -and [int]$n -ge 1 -and [int]$n -le $Profiles.Count) {
                            $Selected += ([int]$n - 1)
                        }
                        else { Write-Host "!!! Error: Invalid: $n" -ForegroundColor Red; exit 1 }
                    }
                }
            }

            # --- Act ---------------------------------------------------------
            if ($Uninstall) {
                foreach ($i in $Selected) {
                    $f = Join-Path $Profiles[$i].Path "user.js"
                    if ((Test-Path $f) -and -not (Test-YuzuFile $f)) { SayNote "[!] Kept ${f}: it is not a YuzuFox file" }
                    elseif (Test-Path $f) { Reset-OldPref $Profiles[$i].Path; Remove-Item -Force $f; SayNote "[+] Removed $f" }
                    else               { SayNote "[~] No user.js in $($Profiles[$i].Path)" }
                }
                Say "Done. Restart Firefox to apply."
            }
            else {
                $tmp = Join-Path $env:TEMP "yuzufox-usr"
                New-Item -ItemType Directory -Force -Path $tmp | Out-Null
                try {
                    Say "Downloading user.js..."
                    try {
                        Invoke-WebRequest -Uri $UserJsUrl -OutFile "$tmp\user.js" -UseBasicParsing
                    }
                    catch {
                        Write-Host "!!! Error: Could not download user.js from $UserJsUrl" -ForegroundColor Red
                        Write-Host "    $($_.Exception.Message)" -ForegroundColor Red
                        exit 1
                    }

                    foreach ($i in $Selected) {
                        $p = $Profiles[$i]
                        if (-not (Test-Path $p.Path)) {
                            SayNote "[!] Skipped missing profile $($p.Name) ($($p.Path))"; continue
                        }
                        $dest = Join-Path $p.Path "user.js"

                        if ((Test-Path -LiteralPath $dest) -and (Test-YuzuFile $dest)) { Reset-OldPref $p.Path }
                        Backup-ExistingFile $dest
                        # Copy-Item could write through a symlink, into the dotfiles it points at
                        Remove-Item -Force -ErrorAction SilentlyContinue -LiteralPath $dest
                        Copy-Item -Force "$tmp\user.js" $dest
                        $overrides = Join-Path $p.Path "user-overrides.js"
                        if (Test-Path $overrides) {
                            Add-Content -Path $dest -Encoding UTF8 -Value ("`n" + (Get-Content -Raw -Encoding UTF8 $overrides))
                            SayNote "[+] Appended user-overrides.js"
                        }
                        SayNote "[+] Installed $($p.Name) ($dest)"
                    }
                    Say "user.js installed to selected profiles. Restart Firefox to apply."
                }
                finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
            }
        }
    }
}

if ($DryRun) { exit 0 }
Say "Done. Restart Firefox to apply."
exit 0
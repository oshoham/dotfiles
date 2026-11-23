# Installs mise (via winget) and Cmder 1.3.26 Full, then sets up a Cmder shortcut that uses
# the chezmoi-managed config in ~/cmder_cfg. Runs once per machine on `chezmoi apply`
# (after the config files are written). Safe to rerun: each step skips what's already there.

$ErrorActionPreference = 'Stop'

$CmderVersion = 'v1.3.26'
$CmderZipSha256 = 'F00D7FBCC7A5EC41151D68176E14AF7B006E67384D6ADB9E5F80B11EBECDF65B'
$CmderRoot = 'C:\cmder'
$CmderCfg = Join-Path $env:USERPROFILE 'cmder_cfg'

# --- mise -------------------------------------------------------------------------------
# Update later with `winget upgrade jdx.mise`, not `mise self-update`: with a winget install,
# self-update leaves the shim template out of date (jdx/mise discussion #14736).
$mise = Get-Command mise -ErrorAction SilentlyContinue
if (-not $mise) {
    Write-Host 'Installing mise with winget...'
    winget install --id jdx.mise --exact --source winget --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { throw "winget install jdx.mise failed ($LASTEXITCODE)" }
    $miseExe = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links\mise.exe'
} else {
    $miseExe = $mise.Source
}

# ~/.config/mise/config.toml (managed by chezmoi) sets windows_shim_mode = "file";
# --force rebuilds any existing .exe shims as .cmd shims.
Write-Host 'Installing mise tools and rebuilding shims...'
& $miseExe install
if ($LASTEXITCODE -ne 0) { throw "mise install failed ($LASTEXITCODE)" }
& $miseExe reshim --force
if ($LASTEXITCODE -ne 0) { throw "mise reshim failed ($LASTEXITCODE)" }

# --- Cmder ------------------------------------------------------------------------------
if (-not (Test-Path (Join-Path $CmderRoot 'Cmder.exe'))) {
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ("cmder-" + [guid]::NewGuid())
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        $zip = Join-Path $tmp 'cmder.zip'
        $url = "https://github.com/cmderdev/cmder/releases/download/$CmderVersion/cmder.zip"
        Write-Host "Downloading Cmder $CmderVersion..."
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
        $hash = (Get-FileHash $zip -Algorithm SHA256).Hash
        if ($hash -ne $CmderZipSha256) { throw "cmder.zip SHA-256 mismatch: got $hash" }
        Write-Host "Extracting to $CmderRoot..."
        Expand-Archive -Path $zip -DestinationPath $CmderRoot
    } finally {
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
} else {
    Write-Host "Cmder already installed at $CmderRoot, skipping."
}

# --- Shortcut ---------------------------------------------------------------------------
# `/c <dir>` makes Cmder use <dir>\config for user_profile, aliases, Clink and ConEmu settings,
# so the config survives Cmder upgrades. Pin this Start menu entry to the taskbar if you like.
$startMenu = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
$lnkPath = Join-Path $startMenu 'Cmder.lnk'
$shell = New-Object -ComObject WScript.Shell
$lnk = $shell.CreateShortcut($lnkPath)
$lnk.TargetPath = Join-Path $CmderRoot 'Cmder.exe'
$lnk.Arguments = "/c `"$CmderCfg`""
$lnk.WorkingDirectory = $env:USERPROFILE
$lnk.IconLocation = (Join-Path $CmderRoot 'Cmder.exe') + ',0'
$lnk.Save()
Write-Host "Created Start menu shortcut: $lnkPath"

Write-Host 'Done. Open Cmder from the Start menu shortcut.'

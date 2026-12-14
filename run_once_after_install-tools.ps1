# Windows: installs Clink and Starship for Rex's cmd tabs (~/.config/cmd/init.cmd) and the
# Starship prompt in PowerShell and Bash, and the GitHub CLI (gh), whose login supplies the
# token in .npmrc and .upmconfig.toml. Runs once per machine on `chezmoi apply`, after the
# config files are written. Safe to rerun: each step skips what's already there.

$ErrorActionPreference = 'Stop'

function Install-WingetPackage([string]$Id) {
    Write-Host "Installing $Id with winget..."
    winget install --id $Id --exact --source winget --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { throw "winget install $Id failed ($LASTEXITCODE)" }
}

# --- Clink ------------------------------------------------------------------------------
# Same folders init.cmd looks in.
function Find-ClinkBat {
    foreach ($dir in @("${env:ProgramFiles(x86)}\clink", "$env:ProgramFiles\clink", "$env:LOCALAPPDATA\Programs\clink")) {
        $bat = Join-Path $dir 'clink.bat'
        if (Test-Path $bat) { return $bat }
    }
}

if (-not (Find-ClinkBat)) {
    Install-WingetPackage 'chrisant996.Clink'
    $clinkBat = Find-ClinkBat
    if (-not $clinkBat) { throw 'Clink was installed, but clink.bat is not in any folder init.cmd checks.' }
    # The installer can turn on autorun, which loads Clink into every cmd.exe (Cmder's too).
    # Only Rex's cmd tabs should load it, from init.cmd, so turn autorun off for this user.
    & $clinkBat autorun uninstall
} else {
    Write-Host 'Clink already installed, skipping.'
}

# --- Starship ---------------------------------------------------------------------------
if (-not (Get-Command starship -ErrorAction SilentlyContinue) -and
    -not (Test-Path "$env:ProgramFiles\starship\bin\starship.exe")) {
    Install-WingetPackage 'Starship.Starship'
} else {
    Write-Host 'Starship already installed, skipping.'
}

# --- GitHub CLI -------------------------------------------------------------------------
if (-not (Get-Command gh -ErrorAction SilentlyContinue) -and
    -not (Test-Path "$env:ProgramFiles\GitHub CLI\gh.exe")) {
    Install-WingetPackage 'GitHub.cli'
    Write-Host 'Then log in: gh auth login, and add the packages scope: gh auth refresh -s read:packages'
} else {
    Write-Host 'GitHub CLI already installed, skipping.'
}

Write-Host 'Done. Open a new terminal so the PATH changes take effect, then run `rex config reload`.'

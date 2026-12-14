# Puts ~/.local/bin (git-crypt, see .chezmoiexternal.toml) on the user PATH if it isn't there.
# Runs once per machine on `chezmoi apply`. Safe to rerun.

$ErrorActionPreference = 'Stop'
$localBin = Join-Path $env:USERPROFILE '.local\bin'
$key = Get-Item 'HKCU:\Environment'
# Unexpanded, so entries like %USERPROFILE%\... stay as they are.
$raw = $key.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
$entries = $raw -split ';' | Where-Object { $_ -ne '' }

$present = $entries | Where-Object {
    [Environment]::ExpandEnvironmentVariables($_).TrimEnd('\') -ieq $localBin
}
if ($present) {
    Write-Host "$localBin is already on the user PATH."
    exit 0
}

Set-ItemProperty -Path $key.PSPath -Name Path -Value ((@($entries) + $localBin) -join ';') -Type ExpandString
# Tell running programs that the environment changed.
[Environment]::SetEnvironmentVariable('CHEZMOI_PATH_REFRESH', $null, 'User')
Write-Host "Added $localBin to the user PATH. Open a new terminal to use it."

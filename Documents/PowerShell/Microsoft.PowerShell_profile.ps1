# PowerShell 7 profile (managed by chezmoi). Cmder's PowerShell tasks start with -NoProfile,
# so this only affects other terminals (Rex, Windows Terminal, VS Code).

if (Get-Command mise -ErrorAction SilentlyContinue) {
    mise activate pwsh | Out-String | Invoke-Expression
}

# In Rex, mark each prompt (OSC 133;A) and report the current folder (OSC 7).
# Starship calls Invoke-Starship-PreCommand just before it draws the prompt.
if ($env:REX_BLOCK) {
    function Invoke-Starship-PreCommand {
        $loc = $executionContext.SessionState.Path.CurrentLocation
        $codes = "`e]133;A`e\"
        if ($loc.Provider.Name -eq 'FileSystem') {
            $url = ([System.Uri]$loc.ProviderPath).AbsoluteUri -replace '^file:///', "file://$env:COMPUTERNAME/"
            $codes += "`e]7;$url`e\"
        }
        $host.UI.Write($codes)
    }
}

if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (&starship init powershell)
}

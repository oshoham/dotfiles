# dotfiles

Personal dotfiles, managed with [chezmoi](https://www.chezmoi.io/).

## What's in here

| Source path | Installs to | What it is |
|---|---|---|
| `dot_bashrc` | `~/.bashrc` | Bash prompt (Starship where installed), aliases, `mise activate bash` |
| `dot_gitconfig` | `~/.gitconfig` | Git aliases and settings (Zed as editor) |
| `dot_vimrc` | `~/.vimrc` | Vim settings |
| `dot_config/mise/config.toml` | `~/.config/mise/config.toml` | Global [mise](https://mise.jdx.dev/) tools (Node) and settings |
| `AppData/Roaming/Zed/` | `%APPDATA%\Zed\` | Zed settings (a template, see below) and keymap |
| `cmder_cfg/config/` | `~/cmder_cfg/config/` | [Cmder](https://cmder.app/) config: profiles, aliases, Clink and ConEmu settings |
| `run_once_after_install-mise-cmder.ps1` | (runs once) | Installs mise and Cmder on Windows |
| `dot_config/starship.toml` | `~/.config/starship.toml` | [Starship](https://starship.rs/) prompt for cmd, PowerShell and Bash |
| `AppData/Roaming/rex/init.lua` | `%APPDATA%\rex\init.lua` | [Rex](https://www.superlogical.com/rex/docs/what-is-rex) config: a "New cmd Tab" action |
| `dot_config/cmd/init.cmd` | `~/.config/cmd/init.cmd` | Startup for Rex's cmd tabs: PATH, `ls` alias, Clink |
| `dot_config/clink/` | `~/.config/clink/` | Clink settings and scripts for Rex's cmd tabs |
| `Documents/PowerShell/Microsoft.PowerShell_profile.ps1` | `$PROFILE` | PowerShell 7 profile: mise, Starship |
| `run_once_after_install-clink-starship.ps1` | (runs once) | Installs Clink and Starship on Windows |
| `.chezmoiexternal.toml` | `~/.local/bin/git-crypt.exe` | [git-crypt](https://github.com/AGWA/git-crypt) 0.7.0, downloaded from its GitHub release (Windows) |
| `run_once_after_add-local-bin-to-path.ps1` | (runs once) | Puts `~/.local/bin` on the user PATH (Windows) |

The Windows-only parts (`AppData/`, `Documents/`, `cmder_cfg/`, `.config/cmd/`,
`.config/clink/`, the install scripts) are skipped on other operating systems; see
`.chezmoiignore`.

## Setting up a new machine (Windows)

1. Install chezmoi:

   ```powershell
   winget install twpayne.chezmoi
   ```

2. Pull the dotfiles and apply them:

   ```powershell
   chezmoi init --apply oshoham
   ```

   This clones the repo to `~/.local/share/chezmoi`, writes the files above into your home
   folder, and then runs `run_once_after_install-mise-cmder.ps1`, which:

   - installs mise with `winget install jdx.mise` (if it isn't installed),
   - runs `mise install` and `mise reshim --force`,
   - downloads Cmder 1.3.26 Full into `C:\cmder` (if it isn't there) and checks its SHA-256,
   - creates a Start menu shortcut, **Cmder**, that runs `Cmder.exe /c "%USERPROFILE%\cmder_cfg"`.

   The script runs once per machine. To run it again, use `chezmoi state delete-bucket --bucket=scriptState`
   and then `chezmoi apply`.

3. Open a new terminal so the PATH changes from winget take effect, then start Cmder from the
   Start menu shortcut (pin it to the taskbar if you like). Always launch Cmder with
   `/c "%USERPROFILE%\cmder_cfg"`, or it won't find this config.

4. Optional: add machine-specific data (see [Local data](#local-data)).

## Local data

Some settings shouldn't be in a public repo. Those come from the local chezmoi config,
`~/.config/chezmoi/chezmoi.toml`, which is not part of this repo:

```toml
[data]
# Inserted into Zed's settings.json as-is. Include the trailing comma.
zed_ssh_connections = '''
  "ssh_connections": [
    {
      "host": "example-host",
      "username": "me",
      "args": [],
      "projects": [{ "paths": ["/path/on/remote"] }]
    }
  ],'''
```

Without it, Zed's settings are written without any SSH connections.

## Day-to-day use

| Task | Command |
|---|---|
| See what differs between home and the repo | `chezmoi status` / `chezmoi diff` |
| Pull a change you made in your home folder into the repo | `chezmoi re-add <file>` |
| Edit a file in the repo, then apply it | `chezmoi edit <file>` then `chezmoi apply` |
| Get changes from GitHub on another machine | `chezmoi update` |
| Commit and push | `chezmoi cd`, then use git as usual |

Things to know:

- **Templates:** files ending in `.tmpl` (Zed's `settings.json.tmpl`) can't be updated with
  `chezmoi re-add`. Edit the `.tmpl` file in the repo instead.
- **ConEmu rewrites `user-ConEmu.xml`** whenever it saves settings (window size and position
  included), so `chezmoi status` often shows it as changed. `chezmoi re-add` it when you want to
  keep the changes.
- **Cmder tasks start in `E:\`.** On a machine without an `E:` drive, change the start folder in
  Cmder's settings (Startup → Tasks).
- **Updating mise:** use `winget upgrade jdx.mise`, not `mise self-update`. With a winget install,
  self-update leaves the shim template out of date.
- **git-crypt lives in `~/.local/bin`** (`git-crypt.exe`). On Windows, `chezmoi apply` downloads
  it from the official 0.7.0 release (the newest with a Windows build) and checks it against the
  SHA-256 in `.chezmoiexternal.toml`; to update it, change the URL and checksum there.
  `run_once_after_add-local-bin-to-path.ps1` puts `~/.local/bin` on the user PATH (`.bashrc`
  adds it for Bash). Cmder's folders (`C:\cmder\bin`, `C:\cmder\vendor\git-for-windows\cmd`)
  are not on PATH; Cmder adds them itself when it starts, and Git comes from
  `C:\Program Files\Git`.

## How the Cmder + mise setup works

- mise uses **file-mode shims** (`windows_shim_mode = "file"`). The default `.exe` shims exit on
  Ctrl-C while the program underneath keeps running, which locks up the terminal
  ([jdx/mise#10663](https://github.com/jdx/mise/discussions/10663)).
- `cmder_cfg/config/mise_path.lua` is a Clink hook for Cmder's cmd tabs. mise has no
  `mise activate` for cmd, so on each directory change the hook runs `mise bin-paths` and puts
  the real tool folders first on PATH, with the shims behind them as a fallback. That way
  `npm.cmd` runs in the tab itself, where Clink can answer the "Terminate batch job (Y/N)?"
  prompt (`cmd.auto_answer = answer_yes` in `clink_settings`). It only sets PATH; mise `[env]`
  variables aren't applied in cmd tabs. After editing a version file without changing
  directory, run any `mise` command to refresh.
- PowerShell tabs use `mise activate pwsh` from `user_profile.ps1`.
- `cmder_prompt_config.lua` sets the prompt's `λ` to a visible color (Cmder 1.3.26's default is
  near-black on a dark background).

## How the Rex setup works

- Rex's default shell stays PowerShell (Rex has no setting to change it on Windows).
  `AppData/Roaming/rex/init.lua` adds a **New cmd Tab** action, in the command palette and on
  Ctrl+Shift+Alt+T, which runs `cmd.exe /k "%USERPROFILE%\.config\cmd\init.cmd"`. Rex doesn't
  watch `init.lua`: after `chezmoi apply`, run `rex config reload`.
- `init.cmd` replaces Cmder's `init.bat`: it sets PATH (mise shims first; Android SDK and Git's
  `usr\bin` Unix tools last, so the Windows `find`/`sort`/`link` still win), defines the `ls`
  alias and loads Clink with `~/.config/clink` as its profile folder. Clink isn't set to autorun,
  so plain `cmd.exe` windows don't load it.
- `~/.config/clink` holds the same `mise_path.lua` hook as the Cmder config, `cmd.auto_answer`,
  the Starship loader and `rex_cwd.lua`.
- Rex tracks each tab's folder only if the shell reports it. In Rex tabs, each shell sends the
  codes for that: OSC 133 prompt marks (from Clink's `terminal.shell_integration` in cmd, and
  from the Starship pre-prompt hooks in PowerShell and Bash) and OSC 7 with the current folder.
- Starship's config leaves out the language modules: they'd run tools like `node --version`
  through mise's shims at every prompt.

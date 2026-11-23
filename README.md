# dotfiles

Personal dotfiles, managed with [chezmoi](https://www.chezmoi.io/).

## What's in here

| Source path | Installs to | What it is |
|---|---|---|
| `dot_bashrc` | `~/.bashrc` | Bash prompt, aliases, `mise activate bash` |
| `dot_gitconfig` | `~/.gitconfig` | Git aliases and settings (Zed as editor) |
| `dot_vimrc` | `~/.vimrc` | Vim settings |
| `dot_config/mise/config.toml` | `~/.config/mise/config.toml` | Global [mise](https://mise.jdx.dev/) tools (Node) and settings |
| `AppData/Roaming/Zed/` | `%APPDATA%\Zed\` | Zed settings (a template, see below) and keymap |
| `cmder_cfg/config/` | `~/cmder_cfg/config/` | [Cmder](https://cmder.app/) config: profiles, aliases, Clink and ConEmu settings |
| `run_once_after_install-mise-cmder.ps1` | (runs once) | Installs mise and Cmder on Windows |

The Windows-only parts (`AppData/`, `cmder_cfg/`, the install script) are skipped on other
operating systems; see `.chezmoiignore`.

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

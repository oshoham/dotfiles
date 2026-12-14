# dotfiles

Personal dotfiles, managed with [chezmoi](https://www.chezmoi.io/).

## What's in here

| Source path | Installs to | What it is |
|---|---|---|
| `dot_bashrc` | `~/.bashrc` | Bash prompt (Starship where installed), aliases, `mise activate bash` |
| `dot_zshrc` | `~/.zshrc` | zsh (macOS's default shell): `~/.local/bin` on PATH, mise, Starship (not on Windows) |
| `dot_gitconfig` | `~/.gitconfig` | Git aliases and settings (Zed as editor) |
| `dot_config/git/ignore` | `~/.config/git/ignore` | Global gitignore |
| `dot_vimrc` | `~/.vimrc` | Vim settings |
| `private_dot_npmrc.tmpl` | `~/.npmrc` | npm login for the `@local-projects` packages on GitHub Packages, using your `gh` token (see [Package logins](#package-logins-npmrc-and-upmconfigtoml)) |
| `private_dot_upmconfig.toml.tmpl` | `~/.upmconfig.toml` | The same login for Unity's package manager |
| `.chezmoitemplates/gh-token` | (used by templates) | Prints `gh auth token`, or nothing without gh |
| `.chezmoitemplates/gh-scopes` | (used by `.chezmoiignore`) | Prints your `gh` login's scopes, to check for `read:packages` |
| `dot_config/mise/config.toml` | `~/.config/mise/config.toml` | Global [mise](https://mise.jdx.dev/) tools (Node) and settings |
| `AppData/Roaming/Zed/` | `%APPDATA%\Zed\` | Zed settings (a template, see below) and keymap |
| `cmder_cfg/config/` | `~/cmder_cfg/config/` | [Cmder](https://cmder.app/) config: profiles, aliases, Clink and ConEmu settings |
| `run_once_after_install-mise-cmder.ps1` | (runs once) | Installs mise and Cmder on Windows |
| `dot_config/starship.toml` | `~/.config/starship.toml` | [Starship](https://starship.rs/) prompt for cmd, PowerShell and Bash |
| `AppData/Roaming/rex/init.lua` | `%APPDATA%\rex\init.lua` | [Rex](https://www.superlogical.com/rex/docs/what-is-rex) config: a "New cmd Tab" action |
| `AppData/Local/Superlogical/Rex/modify_config.ini` | `%LOCALAPPDATA%\Superlogical\Rex\config.ini` | Edits only parts of the Rex app's settings: the Command Prompt menu entries, the color palette and transparency (see below) |
| `AppData/Local/Superlogical/Rex/palettes/cmder.ini` | `%LOCALAPPDATA%\Superlogical\Rex\palettes\cmder.ini` | Cmder's colors as a Rex palette |
| `dot_config/cmd/init.cmd` | `~/.config/cmd/init.cmd` | Startup for Rex's cmd tabs: PATH, `ls` alias, Clink |
| `dot_config/clink/` | `~/.config/clink/` | Clink settings and scripts for Rex's cmd tabs |
| `Documents/PowerShell/Microsoft.PowerShell_profile.ps1` | `$PROFILE` | PowerShell 7 profile: mise, Starship |
| `Documents/WindowsPowerShell/Microsoft.PowerShell_profile.ps1` | Windows PowerShell 5 `$PROFILE` | `mise activate pwsh` |
| `run_once_after_install-tools.ps1` | (runs once) | Installs Clink, Starship and the GitHub CLI on Windows |
| `.chezmoiexternal.toml` | `~/.local/bin/git-crypt(.exe)` | [git-crypt](https://github.com/AGWA/git-crypt) from its GitHub releases: 0.7.0 on Windows, 0.8.0 on Linux x86_64 |
| `run_once_after_add-local-bin-to-path.ps1` | (runs once) | Puts `~/.local/bin` on the user PATH (Windows) |
| `run_once_after_install-tools.sh` | (runs once) | macOS and Linux: installs mise and its tools, Starship, the GitHub CLI; on macOS, git-crypt with Homebrew |

The Windows-only parts (`AppData/`, `Documents/`, `cmder_cfg/`, `.config/cmd/`,
`.config/clink/`, the `.ps1` install scripts) are skipped on other operating systems, and the
`.sh` install script is skipped on Windows; see `.chezmoiignore`.

## Setting up a new machine (macOS or Linux)

1. Install chezmoi and apply the dotfiles (see [chezmoi's install page](https://www.chezmoi.io/install/)):

   ```sh
   sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply oshoham
   ```

   This writes the files above into your home folder, downloads git-crypt into
   `~/.local/bin` on Linux x86_64, and runs `run_once_after_install-tools.sh`, which:

   - installs mise with its official installer (`curl https://mise.run | sh`) into
     `~/.local/bin`, if it isn't installed,
   - runs `mise install`,
   - installs Starship if it isn't installed: with Homebrew on macOS (when `brew` is there),
     otherwise with its official installer into `~/.local/bin`,
   - installs the GitHub CLI if it isn't installed: with Homebrew where `brew` is there,
     otherwise (Linux) the latest release into `~/.local/bin`, checked against its checksums,
   - on macOS, installs git-crypt with `brew install git-crypt` (git-crypt's releases have no
     macOS build).

2. Open a new shell. `.bashrc` (bash) or `.zshrc` (zsh, the macOS default) puts
   `~/.local/bin` on PATH, activates mise and starts the Starship prompt.

3. For the `@local-projects` packages, log in to GitHub and run `chezmoi apply` again (see
   [Package logins](#package-logins-npmrc-and-upmconfigtoml)).

Linux machines that aren't x86_64 don't get git-crypt from chezmoi: its releases only have an
x86_64 Linux build.

## Package logins (.npmrc and .upmconfig.toml)

`~/.npmrc` (npm) and `~/.upmconfig.toml` (Unity) log in to GitHub Packages for the
`@local-projects` packages. Neither file's token is in this repo: both are templates that fill
in your GitHub CLI login's token (`gh auth token`) on each `chezmoi apply`.

- The login needs the `read:packages` scope. Once per machine, in a new terminal after the
  first `chezmoi apply` has installed `gh`:

  ```sh
  gh auth login -s read:packages
  chezmoi apply
  ```

  If `gh` is already logged in without that scope, add it with
  `gh auth refresh -h github.com -s read:packages` instead of logging in again.

- Until `gh` is installed and logged in with `read:packages`, chezmoi leaves both files alone
  (`.chezmoiignore`, using `.chezmoitemplates/gh-scopes`), so the first `chezmoi apply` on a new
  machine skips them. This check asks GitHub, so it also skips them when GitHub can't be
  reached; existing files stay as they are.
- If you log in to `gh` again, its token changes: run `chezmoi apply` to update both files.
- The token in these files is your whole `gh` login, which can also access your repositories,
  not a token limited to packages. On macOS and Linux both files are readable only by you
  (`private_`).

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

4. For the `@local-projects` packages, log in to GitHub and run `chezmoi apply` again (see
   [Package logins](#package-logins-npmrc-and-upmconfigtoml)).

5. Optional: add machine-specific data (see [Local data](#local-data)).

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
- **Updating mise:** on Windows, use `winget upgrade jdx.mise`, not `mise self-update`. With a
  winget install, self-update leaves the shim template out of date. On macOS and Linux (the
  official installer), `mise self-update` is fine.
- **git-crypt lives in `~/.local/bin`** (except on macOS, where Homebrew installs it). `chezmoi
  apply` downloads it from the official releases (0.7.0 on Windows, the newest with a Windows
  build; 0.8.0 on Linux x86_64) and checks it against the SHA-256 in `.chezmoiexternal.toml`;
  to update it, change the URL and checksum there.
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
- The Rex app's own New Tab menu comes from `%LOCALAPPDATA%\Superlogical\Rex\config.ini`, which
  the app also writes (settings you change in Rex land there). `modify_config.ini` is a chezmoi
  modify template: it only sets the `command` of `[shells.cmd]` and `[shells.cmd_admin]` to run
  `init.cmd`, selects the `cmder` palette as the dark palette, turns off
  `adaptive_color_palette` (which would otherwise change those colors) and
  `use_system_accent_color` (so selections and Rex's accent come from the palette, not the
  Windows accent color), and leaves the rest of the file alone. It also makes the window see-through, as close to Cmder as Rex allows:
  `window_backdrop = acrylic` (the default, `mica`, only shows a tint of the wallpaper, not the
  windows behind), transparent terminals and `background_opacity = 0.8`. Rex only has those two
  backdrops, and acrylic blurs what's behind, so it's never as clear as ConEmu's transparency.
  The template rewrites these settings on every `chezmoi apply`: change the opacity in
  `modify_config.ini`, not in Rex's settings.
- `palettes/cmder.ini` has Cmder's colors, reordered from ConEmu's Windows console order into
  terminal order. One change: Cmder's bright black was the background color (`#1c1c1c`), which
  made grey text invisible, so it's `#7c7c7c` (ConEmu's own extended bright black). The palette
  is only the dark one: if Windows is in light mode, Rex uses its default light palette. The file's header says it is going away, so
  a Rex update may move or drop these settings: if Command Prompt tabs open without the Starship
  prompt or the colors change, check `chezmoi status`/`chezmoi apply`, and use the "New cmd
  Tab" action meanwhile.
- `init.cmd` replaces Cmder's `init.bat`: it sets PATH (mise shims first; Android SDK and Git's
  `usr\bin` Unix tools last, so the Windows `find`/`sort`/`link` still win), defines the `ls`
  alias and loads Clink with `~/.config/clink` as its profile folder. Clink isn't set to autorun,
  so plain `cmd.exe` windows don't load it.
- `~/.config/clink` holds the same `mise_path.lua` hook as the Cmder config, `cmd.auto_answer`,
  the Starship loader and `rex_cwd.lua`. Its `clink_settings` replaces all of Clink's default
  colors that are fixed 256-color or full-color codes (vivid, and ignoring the terminal
  palette) with plain color names, so the input line uses the Cmder palette.
- Rex tracks each tab's folder only if the shell reports it. In Rex tabs, each shell sends the
  codes for that: OSC 133 prompt marks (from Clink's `terminal.shell_integration` in cmd, and
  from the Starship pre-prompt hooks in PowerShell and Bash) and OSC 7 with the current folder.
- Starship's config leaves out the language modules: they'd run tools like `node --version`
  through mise's shims at every prompt.

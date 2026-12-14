#!/bin/sh
# macOS and Linux: installs mise and the tools in ~/.config/mise/config.toml, Starship (the
# prompt in .bashrc and .zshrc), the GitHub CLI, and on macOS git-crypt (its GitHub releases have no macOS
# build; Linux gets it from .chezmoiexternal.toml).
# Runs once per machine on `chezmoi apply`, after the config files are written. Safe to rerun:
# each step skips what's already there. Windows uses the .ps1 install scripts instead.

set -eu

has() { command -v "$1" >/dev/null 2>&1; }
is_mac() { [ "$(uname -s)" = Darwin ]; }

# --- mise -------------------------------------------------------------------------------
# The official installer (https://mise.jdx.dev/installing-mise.html) puts mise in
# ~/.local/bin, which .bashrc and .zshrc add to PATH.
if has mise; then
    mise=$(command -v mise)
elif [ -x "$HOME/.local/bin/mise" ]; then
    mise="$HOME/.local/bin/mise"
else
    echo 'Installing mise...'
    curl -fsSL https://mise.run | sh
    mise="$HOME/.local/bin/mise"
fi

echo 'Installing mise tools...'
"$mise" install

# --- Starship ---------------------------------------------------------------------------
# Homebrew on macOS; otherwise Starship's official installer (https://starship.rs/guide/)
# into ~/.local/bin, so it needs no sudo.
if ! has starship && [ ! -x "$HOME/.local/bin/starship" ]; then
    if is_mac && has brew; then
        echo 'Installing Starship with Homebrew...'
        brew install starship
    else
        echo 'Installing Starship...'
        mkdir -p "$HOME/.local/bin"
        curl -fsSL https://starship.rs/install.sh | sh -s -- --yes --bin-dir "$HOME/.local/bin"
    fi
fi

# --- GitHub CLI (gh) --------------------------------------------------------------------
# Its login supplies the token in .npmrc and .upmconfig.toml. Homebrew on macOS; on Linux,
# the latest official release (https://github.com/cli/cli/releases), checked against its
# published checksums, into ~/.local/bin, so it needs no sudo.
install_gh_release() {
    case "$(uname -m)" in
        x86_64 | amd64) arch=amd64 ;;
        aarch64 | arm64) arch=arm64 ;;
        *) echo "No gh release for $(uname -m); install gh yourself." >&2; return 0 ;;
    esac
    tag=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/cli/cli/releases/latest)
    version=${tag##*/v}
    name="gh_${version}_linux_${arch}"
    tmp=$(mktemp -d)
    base="https://github.com/cli/cli/releases/download/v${version}"
    curl -fsSL -o "$tmp/$name.tar.gz" "$base/$name.tar.gz"
    curl -fsSL -o "$tmp/checksums.txt" "$base/gh_${version}_checksums.txt"
    (cd "$tmp" && grep " $name.tar.gz\$" checksums.txt | sha256sum -c -)
    tar -xzf "$tmp/$name.tar.gz" -C "$tmp"
    mkdir -p "$HOME/.local/bin"
    cp "$tmp/$name/bin/gh" "$HOME/.local/bin/gh"
    rm -rf "$tmp"
}

if ! has gh && [ ! -x "$HOME/.local/bin/gh" ]; then
    if has brew; then
        echo 'Installing the GitHub CLI with Homebrew...'
        brew install gh
    elif is_mac; then
        echo 'Homebrew not found; install the GitHub CLI yourself (brew install gh).' >&2
    else
        echo 'Installing the GitHub CLI...'
        install_gh_release
    fi
    echo 'Then log in: gh auth login, and add the packages scope: gh auth refresh -s read:packages'
fi

# --- git-crypt (macOS) ------------------------------------------------------------------
if is_mac && ! has git-crypt; then
    if has brew; then
        echo 'Installing git-crypt with Homebrew...'
        brew install git-crypt
    else
        echo 'Homebrew not found; install git-crypt yourself (brew install git-crypt).' >&2
    fi
fi

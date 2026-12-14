#!/bin/sh
# macOS and Linux: installs mise and the tools in ~/.config/mise/config.toml, Starship (the
# prompt in .bashrc and .zshrc), and on macOS git-crypt (its GitHub releases have no macOS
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

# --- git-crypt (macOS) ------------------------------------------------------------------
if is_mac && ! has git-crypt; then
    if has brew; then
        echo 'Installing git-crypt with Homebrew...'
        brew install git-crypt
    else
        echo 'Homebrew not found; install git-crypt yourself (brew install git-crypt).' >&2
    fi
fi

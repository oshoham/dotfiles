#!/bin/sh
# macOS and Linux: installs mise and the tools in ~/.config/mise/config.toml, and on macOS
# git-crypt (its GitHub releases have no macOS build; Linux gets it from .chezmoiexternal.toml).
# Runs once per machine on `chezmoi apply`, after the config files are written. Safe to rerun:
# each step skips what's already there. Windows uses the .ps1 install scripts instead.

set -eu

# --- mise -------------------------------------------------------------------------------
# The official installer (https://mise.jdx.dev/installing-mise.html) puts mise in
# ~/.local/bin, which .bashrc adds to PATH.
if command -v mise >/dev/null 2>&1; then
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

# --- git-crypt (macOS) ------------------------------------------------------------------
if [ "$(uname -s)" = Darwin ] && ! command -v git-crypt >/dev/null 2>&1; then
    if command -v brew >/dev/null 2>&1; then
        echo 'Installing git-crypt with Homebrew...'
        brew install git-crypt
    else
        echo 'Homebrew not found; install git-crypt yourself (brew install git-crypt).' >&2
    fi
fi

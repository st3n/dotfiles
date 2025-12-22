#!/bin/bash

# stow_dotfiles.sh
# Stow all configs from dotfiles/stow

set -euo pipefail

DOTFILES_DIR="$HOME/configs/dotfiles"
STOW_DIR="$DOTFILES_DIR/stow"

echo "Stowing dotfiles..."

cd "$STOW_DIR"

# Stow all directories (based on your tree: bash, byobu, fzf, git, gnome, kitty, nvim, skhd, ssh, terminator, tmux, vscode, yabai, zsh)
# Note: skhd and yabai are macOS-specific; they won't harm but may not apply on Linux
stow -v -t "$HOME" bash fzf git gnome kitty nvim skhd ssh tmux vscode zsh

# If you added more (e.g., for extensions), stow them here

echo "Dotfiles stowed."

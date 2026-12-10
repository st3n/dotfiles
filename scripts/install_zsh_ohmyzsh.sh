#!/bin/bash

# install_zsh_ohmyzsh.sh
# Install Zsh and Oh My Zsh. Safe to re-run.

set -euo pipefail

echo "Installing Zsh and Oh My Zsh..."

if ! command -v zsh &>/dev/null; then
  sudo apt install -y zsh
fi

ZSH_PATH="$(command -v zsh)"

if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" --unattended
else
  echo "Oh My Zsh already installed, skipping."
fi

# Set Zsh as default shell if not already
if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$ZSH_PATH" ]; then
  sudo chsh -s "$ZSH_PATH" "$USER"
fi

echo "Zsh and Oh My Zsh installed."

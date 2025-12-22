#!/bin/bash

# install_zsh_ohmyzsh.sh
# Install Zsh and Oh My Zsh

set -euo pipefail

echo "Installing Zsh and Oh My Zsh..."

# Zsh is installed in packages, but confirm
if ! command -v zsh &>/dev/null; then
  sudo apt install -y zsh
fi

# Install Oh My Zsh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" --unattended

# Set Zsh as default shell if not already
if [ "$SHELL" != "/usr/bin/zsh" ]; then
  chsh -s $(which zsh)
fi

echo "Zsh and Oh My Zsh installed."

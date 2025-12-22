#!/bin/bash

# Main installation script
# Run this as the user (not root) after cloning the dotfiles repo.
# Assumes Ubuntu/Debian-based system with apt.
# Adjust paths as needed; assumes dotfiles repo is cloned to ~/configs

set -euo pipefail

DOTFILES_DIR="$HOME/configs/dotfiles"
SCRIPTS_DIR="$DOTFILES_DIR/scripts"

echo "Starting installation..."

# 1. Install base packages and utils
bash "$SCRIPTS_DIR/install_packages.sh"

# 2. Install Zsh and Oh My Zsh
bash "$SCRIPTS_DIR/install_zsh_ohmyzsh.sh"

# 3. Install Zsh plugins
bash "$SCRIPTS_DIR/install_plugins.sh"

# 4. Stow dotfiles
bash "$SCRIPTS_DIR/stow_dotfiles.sh"

# 5. Set desktop background
bash "$SCRIPTS_DIR/set_background.sh"

# 6. Setup GNOME extensions and settings
bash "$SCRIPTS_DIR/setup_gnome.sh"

echo "Installation complete! Restart your terminal or run 'source ~/.zshrc'."
echo "For GNOME changes, log out and log back in if needed."

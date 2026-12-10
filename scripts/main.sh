#!/bin/bash

# Main installation script
# Run this as the user (not root) after cloning the dotfiles repo.
# Assumes Ubuntu/Debian-based system with apt.
# The repo location is detected from this script's own path, so it works
# wherever the repo was cloned (no hardcoded ~/configs/dotfiles assumption).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DOTFILES_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
SCRIPTS_DIR="$DOTFILES_DIR/scripts"

echo "Starting installation from $DOTFILES_DIR ..."

# 1. Install base packages and utils
bash "$SCRIPTS_DIR/install_packages.sh"

# 2. Install Zsh and Oh My Zsh
bash "$SCRIPTS_DIR/install_zsh_ohmyzsh.sh"

# 3. Install Zsh plugins
bash "$SCRIPTS_DIR/install_plugins.sh"

# 3b. Hyprland desktop, NVIDIA driver, Google Chrome
bash "$SCRIPTS_DIR/install_hyprland.sh"

# 4. Stow dotfiles
bash "$SCRIPTS_DIR/stow_dotfiles.sh"

# 5. Sync yazi + Neovim plugins, create the local secrets file
bash "$SCRIPTS_DIR/post_install.sh"

# 6. Set desktop background (GNOME only; skips quietly elsewhere)
bash "$SCRIPTS_DIR/set_background.sh"

# 7. Setup GNOME extensions and settings (GNOME only; skips quietly elsewhere)
bash "$SCRIPTS_DIR/setup_gnome.sh"

echo "Installation complete! Restart your terminal or run 'exec zsh'."
echo "For GNOME changes, log out and log back in if needed."

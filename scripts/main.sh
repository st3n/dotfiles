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

# 6. GTK dark theme + Papirus icons for the Hyprland session (needs a user session bus; non-fatal)
bash "$SCRIPTS_DIR/setup_hyprland_theme.sh" || echo "Skipped Hyprland GTK theme (no session bus); re-run scripts/setup_hyprland_theme.sh after logging in."

# 7-8. GNOME-only extras. Non-fatal: a failed extension download must not abort the install.
bash "$SCRIPTS_DIR/set_background.sh" || echo "Skipped: set_background.sh failed"
bash "$SCRIPTS_DIR/setup_gnome.sh" || echo "Skipped: setup_gnome.sh failed (GNOME only)"

echo "Installation complete! Restart your terminal or run 'exec zsh'."
echo "For GNOME changes, log out and log back in if needed."

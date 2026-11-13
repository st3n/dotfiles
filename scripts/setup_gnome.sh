#!/bin/bash

# setup_gnome.sh
# Setup GNOME extensions, themes, and settings
# Assumes you have added dconf dump to dotfiles (e.g., stow/gnome/.config/gnome-settings.dconf)
# For extensions: install via extension-manager or script
# Your tar.gz files suggest backups; extract if needed

set -euo pipefail

if ! command -v gnome-shell >/dev/null 2>&1; then
  echo "GNOME not detected. Skipping GNOME setup."
  exit 0
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$SCRIPT_DIR/.." && pwd)}"

echo "Setting up GNOME..."

# Install required tools
sudo apt install -y gnome-shell-extensions dconf-editor

# Load dconf settings (from your gnome-settings.dconf)
DCONF_FILE="$DOTFILES_DIR/stow/gnome/.config/gnome-settings.dconf" # Add this file to stow/gnome if not there
if [ -f "$DCONF_FILE" ]; then
  dconf load / <"$DCONF_FILE"
else
  echo "Warning: dconf file not found. Add it to dotfiles."
fi

# Install and enable extensions (based on your config: tiling-assistant, perhaps others)
# Use extension UUIDs; find via extensions.gnome.org or your backup

# Example for tiling-assistant (UUID: tiling-assistant@leohonardo.com)
EXTENSION_DIR="$HOME/.local/share/gnome-shell/extensions"
mkdir -p "$EXTENSION_DIR"

# If you have a tar.gz backup, extract
if [ -f "$DOTFILES_DIR/stow/gnome/extensions.tar.gz" ]; then
  tar -xzf "$DOTFILES_DIR/stow/gnome/extensions.tar.gz" -C "$EXTENSION_DIR"
fi

# Install tiling-assistant if not present
if [ ! -d "$EXTENSION_DIR/tiling-assistant@leohonardo.com" ]; then
  # Download latest or from repo; adjust
  curl -L https://extensions.gnome.org/extension-data/tiling-assistantleohonardo.com.vXX.shell-extension.zip -o /tmp/tiling.zip # Replace XX with version
  unzip /tmp/tiling.zip -d "$EXTENSION_DIR/tiling-assistant@leohonardo.com"
  rm /tmp/tiling.zip
fi

# Enable extensions
gnome-extensions enable tiling-assistant@leohonardo.com
# Add more: e.g., user-themes@gnome-shell-extensions.gcampax.github.com if needed

# Setup theme (Otis from your tar.gz)
THEME_DIR="$HOME/.themes"
mkdir -p "$THEME_DIR"

if [ -f "$DOTFILES_DIR/stow/gnome/themes.tar.gz" ]; then
  tar -xzf "$DOTFILES_DIR/stow/gnome/themes.tar.gz" -C "$THEME_DIR"
fi

# Set shell theme via gsettings (enable user-themes extension first)
gsettings set org.gnome.shell.extensions.user-theme name 'Otis' # Adjust name

echo "GNOME setup complete. Restart GNOME shell (Alt+F2, r) or log out."

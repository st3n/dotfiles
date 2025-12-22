#!/bin/bash

# set_background.sh
# Set GNOME desktop background to christmas PNG from Pictures

set -euo pipefail

echo "Setting desktop background..."

# Assume filename is 'christmas.png' in ~/Pictures; adjust if different
DOTFILES_DIR="$HOME/configs/dotfiles"
BACKGROUND_PATH="$DOTFILES_DIR/pictures/christmas.png"

if [ ! -f "$BACKGROUND_PATH" ]; then
  echo "Warning: $BACKGROUND_PATH not found. Skipping background set."
  exit 0
fi

gsettings set org.gnome.desktop.background picture-uri "file://$BACKGROUND_PATH"
gsettings set org.gnome.desktop.background picture-options 'zoom' # or 'scaled', etc.")

echo "Background set."

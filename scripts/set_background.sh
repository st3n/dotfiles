#!/bin/bash

# set_background.sh
# Set GNOME desktop background to christmas PNG from Pictures

set -euo pipefail

echo "Setting desktop background..."

if ! command -v gsettings >/dev/null 2>&1; then
  echo "gsettings not found (not a GNOME session?). Skipping background set."
  exit 0
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$SCRIPT_DIR/.." && pwd)}"
BACKGROUND_PATH="$DOTFILES_DIR/pictures/christmas.png"

if [ ! -f "$BACKGROUND_PATH" ]; then
  echo "Warning: $BACKGROUND_PATH not found. Skipping background set."
  exit 0
fi

gsettings set org.gnome.desktop.background picture-uri "file://$BACKGROUND_PATH"
gsettings set org.gnome.desktop.background picture-options 'zoom' # or 'scaled', etc.")

echo "Background set."

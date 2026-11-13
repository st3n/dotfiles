#!/bin/bash

# install_packages.sh
# Install essential packages via apt. Safe to re-run.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing base packages..."

sudo apt update
sudo apt install -y \
  stow \
  ripgrep \
  fd-find \
  eza \
  git \
  curl \
  zsh \
  kitty \
  python3-pip \
  build-essential \
  libssl-dev \
  zlib1g-dev \
  libbz2-dev \
  libreadline-dev \
  libsqlite3-dev \
  wget \
  llvm \
  libncursesw5-dev \
  xz-utils \
  tk-dev \
  libxml2-dev \
  libxmlsec1-dev \
  libffi-dev \
  liblzma-dev \
  neovim \
  gnome-tweaks \
  gnome-shell-extension-manager

# Install fzf from GitHub latest release (skip if already present)
if [ ! -d "$HOME/.fzf" ]; then
  echo "Installing fzf from GitHub..."
  git clone --depth 1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
  "$HOME/.fzf/install" --all --no-update-rc
else
  echo "fzf already present at ~/.fzf, skipping clone."
fi

# Install herdr (terminal workspace manager for AI coding agents: herdr.dev)
# Uses the vendored installer so the fetch URL lives in a reviewable script,
# not inlined here. It verifies a SHA-256 checksum against herdr's release
# manifest before installing anything.
if ! command -v herdr >/dev/null 2>&1; then
  echo "Installing herdr..."
  sh "$SCRIPT_DIR/vendor/herdr-install.sh"
else
  echo "herdr already installed, skipping."
fi

# Nerd font for powerlevel10k/kitty (skip if already installed)
if ! fc-list | grep -qi "JetBrainsMono Nerd Font"; then
  echo "Installing JetBrainsMono Nerd Font..."
  TMP_FONT_DIR="$(mktemp -d)"
  curl -L https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/JetBrainsMono.zip -o "$TMP_FONT_DIR/JetBrainsMono.zip"
  unzip -q "$TMP_FONT_DIR/JetBrainsMono.zip" -d "$TMP_FONT_DIR/extracted"
  mkdir -p "$HOME/.local/share/fonts"
  mv "$TMP_FONT_DIR"/extracted/*.ttf "$HOME/.local/share/fonts/"
  fc-cache -f
  rm -rf "$TMP_FONT_DIR"
else
  echo "JetBrainsMono Nerd Font already installed, skipping."
fi

echo "Packages installed."

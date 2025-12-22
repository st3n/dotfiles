#!/bin/bash

# install_packages.sh
# Install essential packages via apt

set -euo pipefail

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
  neovim

# Install fzf from GitHub latest release
#
echo "Installing fzf from GitHub..."
git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
~/.fzf/install

# Recommended for Kitty: install some fonts and utils if needed
# e.g., nerd fonts for powerlevel10k
curl -L https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/JetBrainsMono.zip -o /tmp/JetBrainsMono.zip
unzip /tmp/JetBrainsMono.zip -d /tmp/JetBrainsMono
mkdir -p ~/.local/share/fonts
mv /tmp/JetBrainsMono/*.ttf ~/.local/share/fonts/
fc-cache -fv
rm -rf /tmp/JetBrainsMono /tmp/JetBrainsMono.zip

# Install gnome-tweaks and extension manager if not present
sudo apt install -y gnome-tweaks gnome-shell-extension-manager

echo "Packages installed."

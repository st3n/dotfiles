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
  golang-go nodejs npm rustc cargo \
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
  tmux \
  diffr \
  xclip \
  unzip \
  zoxide \
  bat \
  tree \
  file \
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

# Neovim: apt ships 0.9, too old for LazyVim (needs 0.11+). Use the release
# tarball in /opt, which is where .zshrc expects it on PATH.
if [ ! -x /opt/nvim-linux-x86_64/bin/nvim ]; then
  if [ "$(uname -m)" = "x86_64" ]; then
    echo "Installing Neovim to /opt/nvim-linux-x86_64 ..."
    NVIM_TMP="$(mktemp -d)"
    curl -fsSL https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz -o "$NVIM_TMP/nvim.tar.gz"
    sudo tar -xzf "$NVIM_TMP/nvim.tar.gz" -C /opt
    rm -rf "$NVIM_TMP"
  else
    echo "Neovim: unsupported arch $(uname -m); install 0.11+ manually."
  fi
else
  echo "Neovim already installed, skipping."
fi

# yazi and glow (no apt package on Ubuntu 24.04): snap, as on the main machine
if command -v snap >/dev/null 2>&1; then
  command -v yazi >/dev/null 2>&1 || sudo snap install yazi --classic
  command -v glow >/dev/null 2>&1 || sudo snap install glow
else
  echo "snap not found: install yazi and glow manually."
fi

# lazygit (Ctrl-G in zsh) is not in Ubuntu's apt repos: install the release binary
if ! command -v lazygit >/dev/null 2>&1; then
  case "$(uname -m)" in
    x86_64) LG_ARCH=x86_64 ;;
    aarch64) LG_ARCH=arm64 ;;
    *) LG_ARCH="" ;;
  esac
  if [ -n "$LG_ARCH" ]; then
    echo "Installing lazygit..."
    LG_TMP="$(mktemp -d)"
    LG_VERSION="$(curl -fsSL https://api.github.com/repos/jesseduffield/lazygit/releases/latest | grep -Po '"tag_name": *"v\K[^"]*')"
    curl -fsSL "https://github.com/jesseduffield/lazygit/releases/download/v${LG_VERSION}/lazygit_${LG_VERSION}_Linux_${LG_ARCH}.tar.gz" -o "$LG_TMP/lazygit.tar.gz"
    tar -xzf "$LG_TMP/lazygit.tar.gz" -C "$LG_TMP" lazygit
    mkdir -p "$HOME/.local/bin"
    install "$LG_TMP/lazygit" "$HOME/.local/bin/lazygit"
    rm -rf "$LG_TMP"
  else
    echo "lazygit: unsupported arch $(uname -m), install it manually."
  fi
else
  echo "lazygit already installed, skipping."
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

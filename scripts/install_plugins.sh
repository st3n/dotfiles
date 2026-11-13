#!/bin/bash

# install_plugins.sh
# Install Zsh custom plugins/themes. Safe to re-run — skips anything already
# cloned. Only plugins actually enabled in stow/zsh/.zshrc's plugins=() are
# listed here; keep the two in sync.

set -euo pipefail

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

echo "Installing Zsh plugins..."

clone_if_missing() {
  local dest="$1" repo="$2"
  if [ ! -d "$dest" ]; then
    git clone --depth 1 "$repo" "$dest"
  else
    echo "  already present: $dest"
  fi
}

clone_if_missing "$ZSH_CUSTOM/plugins/zsh-z" https://github.com/agkozak/zsh-z.git
clone_if_missing "$ZSH_CUSTOM/plugins/zsh-autosuggestions" https://github.com/zsh-users/zsh-autosuggestions.git
clone_if_missing "$ZSH_CUSTOM/themes/powerlevel10k" https://github.com/romkatv/powerlevel10k.git
clone_if_missing "$ZSH_CUSTOM/plugins/fzf-tab" https://github.com/Aloxaf/fzf-tab.git
clone_if_missing "$ZSH_CUSTOM/plugins/fast-syntax-highlighting" https://github.com/zdharma-continuum/fast-syntax-highlighting.git
clone_if_missing "$ZSH_CUSTOM/plugins/forgit" https://github.com/wfxr/forgit.git

# herdr (herdr.dev) ships its own oh-my-zsh plugin at
# $ZSH_CUSTOM/plugins/herdr, installed/updated by the herdr binary itself
# (see install_packages.sh) the first time it runs — nothing to clone here.
# The `herdr` entry in plugins=() is a safe no-op if herdr isn't installed.

echo "Plugins installed."

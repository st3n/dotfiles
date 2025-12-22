#!/bin/bash

# install_plugins.sh
# Install Zsh plugins (adjusted from your original install.sh)

set -euo pipefail

echo "Installing Zsh plugins..."

# Define ZSH_CUSTOM
ZSH_CUSTOM="${ZSH_CUSTOM:-~/.oh-my-zsh/custom}"

# zsh-autocomplete
git clone https://github.com/marlonrichert/zsh-autocomplete.git "$ZSH_CUSTOM/plugins/zsh-autocomplete"

# zsh-z
git clone https://github.com/agkozak/zsh-z.git "$ZSH_CUSTOM/plugins/zsh-z"

# zsh-syntax-highlighting
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

# zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-autosuggestions.git "$ZSH_CUSTOM/plugins/zsh-autosuggestions"

# powerlevel10k
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$ZSH_CUSTOM/themes/powerlevel10k"

# fzf-tab
git clone https://github.com/Aloxaf/fzf-tab.git "$ZSH_CUSTOM/plugins/fzf-tab"

# fast-syntax-highlighting
git clone https://github.com/zdharma-continuum/fast-syntax-highlighting.git "$ZSH_CUSTOM/plugins/fast-syntax-highlighting"

# forgit
git clone https://github.com/wfxr/forgit.git "$ZSH_CUSTOM/plugins/forgit"

# Additional: powerline (assuming tmux-powerline or similar, but since p10k is installed, skip if not needed)
# If you mean tmux-powerline, add here if in stow

# Update .zshrc to enable plugins (assuming you'll stow it later, but add if needed)
# sed -i 's/plugins=(git)/plugins=(git zsh-autosuggestions zsh-syntax-highlighting zsh-autocomplete zsh-z fzf-tab fast-syntax-highlighting forgit)/' ~/.zshrc

echo "Plugins installed."

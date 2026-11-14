#!/bin/bash

# post_install.sh
# Run after stowing: sync plugin managers and create the local secrets file.
# Safe to re-run.

set -euo pipefail

if command -v ya >/dev/null 2>&1; then
  echo "Installing yazi plugins/flavors from package.toml ..."
  ya pkg install
else
  echo "yazi not found, skipping yazi plugins."
fi

if command -v nvim >/dev/null 2>&1; then
  echo "Syncing Neovim plugins (lazy.nvim) ..."
  nvim --headless "+Lazy! sync" +qa
else
  echo "nvim not found, skipping plugin sync."
fi

SECRETS="$HOME/.config/zsh/secrets.zsh"
if [ ! -f "$SECRETS" ]; then
  mkdir -p "$(dirname "$SECRETS")"
  cat > "$SECRETS" <<'TEMPLATE'
# Machine-local secrets, sourced by .zshrc. Never tracked in git.
# export LITELLM_API_KEY="..."
TEMPLATE
  chmod 600 "$SECRETS"
  echo "Created $SECRETS (add your API keys there)."
fi

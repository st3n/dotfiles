#!/bin/bash

# stow_dotfiles.sh
# Stow all configs from dotfiles/stow onto $HOME, idempotently.
# Any real (non-symlink) file that would conflict with a package is backed
# up first, so re-running this never clobbers a fresh machine's defaults
# or in-progress edits.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$(cd "$SCRIPT_DIR/.." && pwd)}"
STOW_DIR="$DOTFILES_DIR/stow"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d%H%M%S)"

# Packages to deploy on Linux. Left out on purpose: skhd/yabai (macOS only),
# gnome/terminator (optional), ssh (stale, and would never overwrite the live
# ~/.ssh/config).
PACKAGES=(bash bin charybdis chrome fzf git herdr hypr kitty nvim swaync tmux vscode waybar yazi zsh)

echo "Ensuring XDG base directories exist..."
mkdir -p \
  "${XDG_CONFIG_HOME:-$HOME/.config}" \
  "${XDG_DATA_HOME:-$HOME/.local/share}" \
  "${XDG_CACHE_HOME:-$HOME/.cache}" \
  "${XDG_STATE_HOME:-$HOME/.local/state}" \
  "$HOME/.local/share/zsh" \
  "$HOME/.local/bin"

# Pre-create dirs that apps fill with runtime junk (sockets, logs, caches).
# Otherwise stow "folds" them into one symlink to the repo and that junk lands
# in the repo; with these present it links only the files inside.
mkdir -p "$HOME/.config/herdr" "$HOME/.config/Code/User"

echo "Stowing dotfiles from $STOW_DIR ..."

backup_conflicts() {
  local pkg="$1" pkg_dir="$STOW_DIR/$1" rel target backed_up=0
  while IFS= read -r -d '' f; do
    rel="${f#"$pkg_dir"/}"
    target="$HOME/$rel"
    if [ -e "$target" ] || [ -L "$target" ]; then
      # Resolve by realpath, not just "is $target itself a symlink": when a
      # whole package directory is already symlinked (e.g. ~/.config/fzf ->
      # the repo), files under it aren't themselves symlinks, only their
      # parent is — comparing realpaths catches that case too and avoids
      # mistaking repo content (reached through the dir symlink) for a
      # real conflicting file.
      if [ "$(readlink -f "$target" 2>/dev/null)" = "$(readlink -f "$f")" ]; then
        continue # already resolves to this exact repo file
      fi
      mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
      mv "$target" "$BACKUP_DIR/$rel"
      echo "  backed up $target -> $BACKUP_DIR/$rel"
      backed_up=1
    fi
  done < <(find "$pkg_dir" -type f -print0)
  if [ "$backed_up" = 1 ]; then
    echo "  (conflicts for '$pkg' moved aside before stowing)"
  fi
}

cd "$STOW_DIR"
for pkg in "${PACKAGES[@]}"; do
  [ -d "$pkg" ] || { echo "  skip '$pkg' (package not found)"; continue; }
  backup_conflicts "$pkg"
done

stow -v -R -t "$HOME" "${PACKAGES[@]}"

if [ -d "$BACKUP_DIR" ]; then
  echo "Pre-existing files backed up under $BACKUP_DIR"
fi
echo "Dotfiles stowed."

#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
CONFIG_DIR="$DOTFILES_DIR/stow/vscode/.config/Code/User"

if [ "$EUID" -eq 0 ]; then
  echo "Run as your normal user; sudo is used only for APT." >&2
  exit 1
fi

sudo -v
if command -v snap >/dev/null && snap list code >/dev/null 2>&1; then
  echo "VS Code is installed via Snap. Remove it with 'sudo snap remove code', then retry." >&2
  exit 1
fi

sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg stow
TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TEMP_DIR"' EXIT
curl --fail --silent --show-error --location https://packages.microsoft.com/keys/microsoft.asc \
  --output "$TEMP_DIR/microsoft.asc"
gpg --batch --dearmor --output "$TEMP_DIR/microsoft.gpg" "$TEMP_DIR/microsoft.asc"
sudo install -m 644 "$TEMP_DIR/microsoft.gpg" /usr/share/keyrings/microsoft-vscode.gpg
cat > "$TEMP_DIR/vscode.sources" <<EOF
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: $(dpkg --print-architecture)
Signed-By: /usr/share/keyrings/microsoft-vscode.gpg
EOF
sudo install -m 644 "$TEMP_DIR/vscode.sources" /etc/apt/sources.list.d/vscode.sources
printf 'code code/add-microsoft-repo boolean false\n' | sudo debconf-set-selections
sudo apt-get update
sudo apt-get install -y code

mkdir -p "$HOME/.config/Code/User"
BACKUP_DIR="$HOME/.dotfiles-backup/vscode-$(date +%Y%m%d%H%M%S)"
for config_file in settings.json keybindings.json extensions.txt; do
  source_file="$CONFIG_DIR/$config_file"
  target_file="$HOME/.config/Code/User/$config_file"
  if [ "$(readlink -f "$target_file" 2>/dev/null || true)" = "$source_file" ]; then
    if [ -L "$target_file" ]; then
      rm "$target_file"
    fi
    continue
  fi
  if [ -e "$target_file" ] || [ -L "$target_file" ]; then
    mkdir -p "$BACKUP_DIR"
    mv "$target_file" "$BACKUP_DIR/$config_file"
  fi
done
stow --dir="$DOTFILES_DIR/stow" --target="$HOME" --no-folding --restow vscode

while IFS= read -r extension || [ -n "$extension" ]; do
  [ -n "$extension" ] || continue
  /usr/bin/code --install-extension "$extension" --force
done < "$CONFIG_DIR/extensions.txt"

/usr/bin/code --version
/usr/bin/code --list-extensions --show-versions
echo "VS Code installed from Microsoft's stable APT repository; settings link to dotfiles."
echo "Open a notebook and select your existing numlab or pydata kernel."
echo "Future updates: sudo apt update && sudo apt install --only-upgrade code"

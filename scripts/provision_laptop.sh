#!/bin/bash
# Provision a NEW laptop from THIS (old) machine over SSH. Run it from the old machine.
#
#   scripts/provision_laptop.sh user@host            # all automatic steps (see below)
#   scripts/provision_laptop.sh user@host chrome-key # AFTER you logged in to Hyprland once
#   scripts/provision_laptop.sh user@host finish     # remove the temporary sudo rule
#   scripts/provision_laptop.sh user@host check      # read-only status report
#   scripts/provision_laptop.sh user@host sshkeys dotfiles   # any subset of steps, in any order
#
# Steps (default "all" = keys sshkeys dotfiles install ai chrome):
#   keys       install this machine's public key on the laptop (asks the laptop password once)
#   sshkeys    copy ~/.ssh (private keys + config; NOT authorized_keys/known_hosts.old/sockets)
#   dotfiles   rsync this repo to ~/dotfiles on the laptop
#   install    run ./install.sh there (apt, zsh, Hyprland, NVIDIA open driver, Chrome, stow, ...)
#   ai         Claude Code + Codex: current binaries, settings, hooks, plugins, rules, secrets.zsh
#   chrome     Chrome profile (caches excluded)           [close Chrome here first]
#   chrome-key Chrome "Safe Storage" key -> laptop keyring  [needs a graphical login there]
#   finish     delete /etc/sudoers.d/99-setup-tmp
#
# Prerequisites on the laptop (one time, on its own console):
#   sudo apt install -y openssh-server && sudo systemctl enable --now ssh
#   echo 'USER ALL=(ALL) NOPASSWD:ALL' | sudo tee /etc/sudoers.d/99-setup-tmp && sudo chmod 440 /etc/sudoers.d/99-setup-tmp
# (the sudo rule is temporary; `finish` removes it). Secrets are streamed over SSH and never printed.
set -euo pipefail

TARGET="${1:?usage: provision_laptop.sh user@host [step ...]}"; shift || true
STEPS=("$@"); [ ${#STEPS[@]} -eq 0 ] && STEPS=(all)
KEY="${KEY:-$HOME/.ssh/ed25519-personal}"          # key used to reach the laptop
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SSH_OPTS=(-i "$KEY" -o StrictHostKeyChecking=accept-new -o ControlMaster=no)
rssh() { ssh "${SSH_OPTS[@]}" "$TARGET" "$@"; }
rsy()  { rsync -a -e "ssh ${SSH_OPTS[*]}" "$@"; }
say()  { printf '\n\033[1;35m==> %s\033[0m\n' "$*"; }

RHOME=""; remote_home() { [ -n "$RHOME" ] || RHOME="$(rssh 'printf %s "$HOME"')"; }
# rewrite this machine's $HOME to the laptop's in text configs
rewrite_paths() { remote_home; rssh "grep -rIl '$HOME' $* 2>/dev/null | xargs -r sed -i 's#$HOME#$RHOME#g'" || true; }

need_sudo() {
  rssh 'sudo -n true' 2>/dev/null && return 0
  cat >&2 <<EOM
The laptop user has no passwordless sudo. On the laptop console run:
  echo '${TARGET%@*} ALL=(ALL) NOPASSWD:ALL' | sudo tee /etc/sudoers.d/99-setup-tmp && sudo chmod 440 /etc/sudoers.d/99-setup-tmp
then re-run this script.
EOM
  exit 1
}

step_keys() {
  say "SSH key login"
  if rssh -o BatchMode=yes true 2>/dev/null; then echo "key login already works"
  else ssh-copy-id -i "$KEY.pub" "$TARGET"; fi
}

step_sshkeys() {
  say "Copy ~/.ssh"
  rssh 'mkdir -p ~/.ssh && chmod 700 ~/.ssh'
  rsy --exclude authorized_keys --exclude control --exclude agent --exclude 'known_hosts.old' "$HOME/.ssh/" "$TARGET:.ssh/"
  rssh 'chmod 600 ~/.ssh/* 2>/dev/null; chmod 644 ~/.ssh/*.pub ~/.ssh/config 2>/dev/null; mkdir -p ~/.ssh/control ~/.ssh/agent; true'
}

step_dotfiles() {
  say "Copy dotfiles repo to ~/dotfiles"
  rsy "$REPO/" "$TARGET:dotfiles/"
}

step_install() {
  say "Run install.sh on the laptop (this takes a while; log: ~/install.log)"
  need_sudo
  rssh 'cd ~/dotfiles && (nohup ./install.sh > ~/install.log 2>&1 < /dev/null &); sleep 3'
  while rssh 'pgrep -f "[s]cripts/main.sh" >/dev/null'; do sleep 15; done
  rssh 'tail -15 ~/install.log'
}

step_ai() {
  say "Claude Code + Codex"
  remote_home
  local claude codex rel
  claude="$(readlink -f "$HOME/.local/bin/claude")"; codex="$(readlink -f "$HOME/.local/bin/codex")"
  rel="$(dirname "$(dirname "$codex")")"
  rssh 'mkdir -p ~/.local/bin ~/.local/share/claude/versions ~/.codex/packages/standalone/releases ~/.claude ~/.config/zsh'
  rsy "$claude" "$TARGET:.local/share/claude/versions/"
  rsy "$rel" "$TARGET:.codex/packages/standalone/releases/"
  rsy "$HOME/.claude/settings.json" "$HOME/.claude/hooks" "$HOME/.claude/plugins" "$TARGET:.claude/"
  for f in CLAUDE.md agents commands skills; do [ -e "$HOME/.claude/$f" ] && rsy "$HOME/.claude/$f" "$TARGET:.claude/"; done
  rsy "$HOME/.claude.json" "$TARGET:.claude.json"
  rsy "$HOME/.codex/config.toml" "$HOME/.codex/hooks.json" "$HOME/.codex/herdr-agent-state.sh" "$HOME/.codex/rules" \
      "$HOME/.codex/skills" "$HOME/.codex/version.json" "$TARGET:.codex/" 2>/dev/null || true
  [ -f "$HOME/.config/zsh/secrets.zsh" ] && rsy "$HOME/.config/zsh/secrets.zsh" "$TARGET:.config/zsh/secrets.zsh"
  rssh "ln -sfn ~/.local/share/claude/versions/$(basename "$claude") ~/.local/bin/claude
        ln -sfn ~/.codex/packages/standalone/releases/$(basename "$rel")/bin/codex ~/.local/bin/codex
        chmod 600 ~/.config/zsh/secrets.zsh ~/.claude.json ~/.codex/config.toml ~/.claude/settings.json 2>/dev/null; true"
  rewrite_paths '~/.claude/settings.json ~/.claude.json ~/.claude/hooks ~/.claude/plugins/*.json ~/.codex/config.toml ~/.codex/hooks.json ~/.codex/herdr-agent-state.sh'
  rssh '~/.local/bin/claude --version; ~/.local/bin/codex --version'
}

step_chrome() {
  say "Chrome profile (caches excluded)"
  pgrep -x chrome >/dev/null && { echo "Close Chrome on THIS machine first (profile must not be in use)." >&2; exit 1; }
  rssh 'pgrep -x chrome >/dev/null' && { echo "Close Chrome on the laptop first." >&2; exit 1; }
  rssh 'mkdir -p ~/.config/google-chrome'
  rsy --exclude Cache --exclude 'Code Cache' --exclude GPUCache --exclude GraphiteDawnCache --exclude GrShaderCache \
      --exclude ShaderCache --exclude GPUPersistentCache --exclude 'Crash Reports' --exclude 'BrowserMetrics*' \
      --exclude DeferredBrowserMetrics --exclude CacheStorage --exclude ScriptCache --exclude 'Singleton*' \
      "$HOME/.config/google-chrome/" "$TARGET:.config/google-chrome/"
}

step_chrome_key() {
  say "Chrome Safe Storage key -> laptop login keyring (streamed, never printed)"
  local rd st
  rd='import sys,gi
gi.require_version("Secret","1")
from gi.repository import Secret
s=Secret.Schema.new("chrome_libsecret_os_crypt_password_v2",Secret.SchemaFlags.NONE,{"application":Secret.SchemaAttributeType.STRING})
p=Secret.password_lookup_sync(s,{"application":"chrome"},None)
assert p,"no Chrome key in the local keyring"
sys.stdout.write(p)'
  st='import sys,gi
gi.require_version("Secret","1")
from gi.repository import Secret
s=Secret.Schema.new("chrome_libsecret_os_crypt_password_v2",Secret.SchemaFlags.NONE,{"application":Secret.SchemaAttributeType.STRING})
p=sys.stdin.read(); assert p
print("stored:",Secret.password_store_sync(s,{"application":"chrome"},Secret.COLLECTION_DEFAULT,"Chrome Safe Storage",p,None))'
  python3 -I -c "$rd" | rssh "DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/\$(id -u)/bus python3 -I -c \"\$(echo $(printf %s "$st" | base64 -w0) | base64 -d)\""
}

step_finish() { say "Remove temporary sudo rule"; rssh 'sudo -n rm -f /etc/sudoers.d/99-setup-tmp && echo removed'; }

step_check() {
  say "Status of $TARGET"
  rssh 'echo "sudo (passwordless): $(sudo -n true 2>/dev/null && echo yes || echo no)"
        echo "gpu: $(nvidia-smi --query-gpu=name,driver_version --format=csv,noheader 2>&1 | head -1)"
        echo "modeset/fbdev: $(sudo -n sh -c "cat /sys/module/nvidia_drm/parameters/modeset /sys/module/nvidia_drm/parameters/fbdev" 2>/dev/null | tr "\n" " ")"
        for c in Hyprland waybar swaync hyprlock google-chrome-stable claude codex stow kbmap; do printf "%-20s %s\n" $c "$(command -v $c >/dev/null 2>&1 || [ -x ~/.local/bin/$c ] && echo ok || echo MISSING)"; done
        echo "default shell: $(getent passwd $USER | cut -d: -f7)"
        echo "chrome key in keyring: $(DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$(id -u)/bus secret-tool search application chrome 2>/dev/null | grep -c label)"'
}

run() { case "$1" in
  all) for s in keys sshkeys dotfiles install ai chrome; do run "$s"; done
       say "Done. Next: reboot the laptop (NVIDIA modules), log in via GDM > gear > Hyprland, then:"
       echo "  $0 $TARGET chrome-key && $0 $TARGET finish" ;;
  keys) step_keys;; sshkeys) step_sshkeys;; dotfiles) step_dotfiles;; install) step_install;; ai) step_ai;;
  chrome) step_chrome;; chrome-key) step_chrome_key;; finish) step_finish;; check) step_check;;
  *) echo "unknown step: $1" >&2; exit 2;;
esac; }
for s in "${STEPS[@]}"; do run "$s"; done

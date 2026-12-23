#!/usr/bin/env bash
# Install the NVIDIA clock lock on beast. Run: sudo system/nvidia-clock-lock/install.sh [--remove]
set -eu
[ "$(id -u)" -eq 0 ] || { echo "run with sudo" >&2; exit 1; }
d=$(cd "$(dirname "$0")" && pwd)
unit=nvidia-clock-lock.service

if [ "${1:-}" = --remove ]; then
  systemctl disable "$unit"
  rm -f "/etc/systemd/system/$unit"
  systemctl daemon-reload
  nvidia-smi -rgc
  nvidia-smi -rmc
  exit 0
fi

install -m 0644 "$d/$unit" "/etc/systemd/system/$unit"
systemctl daemon-reload
systemctl enable "$unit"
systemctl start "$unit"
journalctl -u "$unit" -n 8 --no-pager

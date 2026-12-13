#!/usr/bin/env bash
# Install the tty-fb-map root helper, its systemd unit and udev rule. Run: sudo system/tty-fb/install.sh
set -eu
[ "$(id -u)" -eq 0 ] || { echo "run with sudo" >&2; exit 1; }
d=$(cd "$(dirname "$0")" && pwd)
install -m 0755 -o root -g root "$d/tty-fb-map" /usr/local/sbin/tty-fb-map
install -m 0644 "$d/tty-fb-map.service" /etc/systemd/system/tty-fb-map.service
install -m 0644 "$d/99-tty-fb-map.rules" /etc/udev/rules.d/99-tty-fb-map.rules
systemctl daemon-reload
systemctl enable tty-fb-map.service
udevadm control --reload
systemctl start tty-fb-map.service
journalctl -u tty-fb-map.service -n 3 --no-pager

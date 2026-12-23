#!/usr/bin/env bash
# Install the boot crash report. Run: sudo system/boot-crash-report/install.sh [--remove]
set -eu
[ "$(id -u)" -eq 0 ] || { echo "run with sudo" >&2; exit 1; }
d=$(cd "$(dirname "$0")" && pwd)

if [ "${1:-}" = --remove ]; then
  systemctl disable boot-crash-report.service
  systemctl --global disable boot-crash-notify.service
  rm -f /usr/local/bin/boot-crash-report /etc/systemd/system/boot-crash-report.service \
    /etc/systemd/user/boot-crash-notify.service
  systemctl daemon-reload
  exit 0
fi

install -m 0755 "$d/boot-crash-report" /usr/local/bin/boot-crash-report
install -m 0644 "$d/boot-crash-report.service" /etc/systemd/system/boot-crash-report.service
install -m 0644 "$d/boot-crash-notify.service" /etc/systemd/user/boot-crash-notify.service
systemctl daemon-reload
systemctl enable boot-crash-report.service
systemctl --global enable boot-crash-notify.service
systemctl start boot-crash-report.service

#!/usr/bin/env bash
# Build upstream hyprlock into /usr/local/bin. Ubuntu 26.04 ships 0.9.2, which aborts on NVIDIA when every
# monitor is gone around suspend/resume. Run: sudo system/hyprlock/install.sh [--remove]
set -eu
[ "$(id -u)" -eq 0 ] || { echo "run with sudo" >&2; exit 1; }
ver=0.9.6
sha256=7f653b87765bcfff7c1f8e04af326a7e73bbcacd1fb7d4436f6a16624a2247bb
bin=/usr/local/bin/hyprlock

if [ "${1:-}" = --remove ]; then
  rm -f "$bin"
  exit 0
fi

# the hyprlock package stays installed: it provides /etc/pam.d/hyprlock
apt-get install -y --no-install-recommends hyprlock \
  cmake g++ pkg-config curl hyprwayland-scanner libwayland-dev wayland-protocols libhyprlang-dev \
  libhyprutils-dev libhyprgraphics-dev libsdbus-c++-dev libpam0g-dev libdrm-dev libgbm-dev libcairo2-dev \
  libpango1.0-dev libxkbcommon-dev libegl-dev libgles-dev libopengl-dev

build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
curl -fsSL -o "$build/src.tar.gz" "https://github.com/hyprwm/hyprlock/archive/refs/tags/v$ver.tar.gz"
echo "$sha256  $build/src.tar.gz" | sha256sum -c -
tar -xzf "$build/src.tar.gz" -C "$build" --strip-components=1
chown -R nobody "$build"
runuser -u nobody -- cmake -S "$build" -B "$build/build" -DCMAKE_BUILD_TYPE=Release
runuser -u nobody -- cmake --build "$build/build" -j "$(nproc)"
install -m 0755 "$build/build/hyprlock" "$bin"
"$bin" --version

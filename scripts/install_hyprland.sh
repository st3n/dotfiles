#!/bin/bash
# Hyprland desktop + NVIDIA (open kernel modules, needed for Blackwell) + Google Chrome.
# Ubuntu 26.04. Idempotent. Run as your user.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

sudo apt-get update
sudo apt-get install -y nvidia-driver-595-open libnvidia-egl-wayland1 nvidia-vaapi-driver
sudo apt-get remove -y nvidia-driver-580 2>/dev/null || true

want="hyprland hyprlock hypridle hyprpaper waybar fuzzel mako-notifier grim slurp wl-clipboard cliphist
brightnessctl playerctl pavucontrol network-manager-gnome polkit-kde-agent-1
xdg-desktop-portal-hyprland xdg-desktop-portal-gtk qt6-wayland vainfo mesa-va-drivers pipewire wireplumber
fonts-font-awesome xwayland nwg-look blueman gnome-keyring libsecret-tools
hyprland-qtutils hyprpolkitagent sway-notification-center imagemagick papirus-icon-theme chafa btop jq fd-find bat"
have=""
for p in $want; do apt-cache show "$p" >/dev/null 2>&1 && have="$have $p" || echo "skip (not in apt): $p"; done
sudo apt-get install -y $have

if ! command -v google-chrome-stable >/dev/null; then
  d="$(mktemp -d)"
  curl -fsSL -o "$d/chrome.deb" https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
  sudo apt-get install -y "$d/chrome.deb"
fi

# NVIDIA setup per https://wiki.hypr.land/0.45.0/Nvidia/ (Ubuntu equivalents)
# NB: do NOT install the separate libnvidia-egl-gbm1 on Ubuntu: it conflicts with libnvidia-gl-NNN (which already ships the GBM backend) and apt removes the driver.
sudo apt-get install -y libnvidia-egl-wayland1 nvidia-vaapi-driver
echo 'options nvidia_drm modeset=1 fbdev=1' | sudo tee /etc/modprobe.d/nvidia.conf >/dev/null
for m in nvidia nvidia_modeset nvidia_uvm nvidia_drm; do
  grep -qx "$m" /etc/initramfs-tools/modules || echo "$m" | sudo tee -a /etc/initramfs-tools/modules >/dev/null
done
sudo update-initramfs -u

# Stable, colon-free names for both GPUs (AQ_DRM_DEVICES splits on ':', card numbers change between boots).
sudo tee /etc/udev/rules.d/61-gpu-names.rules >/dev/null <<'RULE'
SUBSYSTEM=="drm", KERNEL=="card[0-9]*", SUBSYSTEMS=="pci", ATTRS{vendor}=="0x1002", SYMLINK+="dri/amd-igpu"
SUBSYSTEM=="drm", KERNEL=="card[0-9]*", SUBSYSTEMS=="pci", ATTRS{vendor}=="0x10de", SYMLINK+="dri/nvidia-gpu"
RULE
sudo rm -f /etc/udev/rules.d/61-amd-igpu.rules
sudo udevadm control --reload && sudo udevadm trigger --subsystem-match=drm --action=change

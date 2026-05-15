#!/usr/bin/env bash
# Run inside the CachyOS VM after installation to install all dependencies
# and link the repo. Assumes virtiofs is mounted at ~/fuleco-shell.
set -euo pipefail

REPO="$HOME/fuleco-shell"
MOUNT_TAG="fuleco-shell"

# ── Mount shared repo ─────────────────────────────────────────────────────
mkdir -p "$REPO"
if ! mountpoint -q "$REPO"; then
    sudo mount -t virtiofs "$MOUNT_TAG" "$REPO"
    echo "Mounted $MOUNT_TAG at $REPO"
fi

# Add to /etc/fstab for persistence
if ! grep -q "$MOUNT_TAG" /etc/fstab; then
    echo "$MOUNT_TAG  $REPO  virtiofs  defaults  0  0" | sudo tee -a /etc/fstab
fi

# ── CachyOS packages (pacman) ─────────────────────────────────────────────
sudo pacman -Syu --noconfirm

# Hyprland + ecosystem
sudo pacman -S --noconfirm --needed \
    hyprland hypridle hyprpaper \
    quickshell \
    ghostty \
    dolphin \
    fuzzel \
    nushell \
    foot \
    pipewire wireplumber \
    playerctl brightnessctl \
    grim slurp wl-clipboard \
    gradia \
    qt6-base qt6-declarative qt6-wayland \
    cmake ninja clang \
    ttf-jetbrains-mono-nerd \
    noto-fonts noto-fonts-emoji

# AUR: Oswald + quickshell if not in repos
if command -v paru &>/dev/null; then
    paru -S --noconfirm --needed \
        ttf-oswald \
        quickshell-git 2>/dev/null || true
fi

# ── Link dotfiles ─────────────────────────────────────────────────────────
cd "$REPO"
nu install.nu --force

# ── Set up Hyprland to start on login (TTY1) ─────────────────────────────
PROFILE="$HOME/.bash_profile"
if ! grep -q "exec Hyprland" "$PROFILE" 2>/dev/null; then
    cat >> "$PROFILE" <<'PROFILE_EOF'

# Auto-start Hyprland on TTY1
if [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
    exec Hyprland
fi
PROFILE_EOF
    echo "Added Hyprland autostart to $PROFILE"
fi

echo ""
echo "Done. Reboot and log in on TTY1 to start Hyprland."
echo "  sudo reboot"

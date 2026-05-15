#!/usr/bin/env bash
# Run inside the CachyOS VM (or real machine) after installation.
# Installs paru, all dependencies, links dotfiles, and builds plugins.
set -euo pipefail

REPO="$HOME/fuleco-shell"
MOUNT_TAG="fuleco-shell"

# ── Mount shared repo (VM only — skip on bare metal) ─────────────────────
if systemd-detect-virt --quiet 2>/dev/null; then
    mkdir -p "$REPO"
    if ! mountpoint -q "$REPO"; then
        sudo mount -t virtiofs "$MOUNT_TAG" "$REPO" 2>/dev/null || {
            echo "virtiofs mount failed — clone the repo manually:"
            echo "  git clone https://github.com/fulecorafa/fuleco-shell $REPO"
            exit 1
        }
        echo "Mounted $MOUNT_TAG at $REPO"
    fi
    if ! grep -q "$MOUNT_TAG" /etc/fstab; then
        echo "$MOUNT_TAG  $REPO  virtiofs  defaults  0  0" | sudo tee -a /etc/fstab
    fi
fi

[[ -d "$REPO" ]] || { echo "Repo not found at $REPO. Clone it first."; exit 1; }

# ── System update ─────────────────────────────────────────────────────────
sudo pacman -Syu --noconfirm

# ── Install paru (AUR helper) ─────────────────────────────────────────────
if ! command -v paru &>/dev/null; then
    echo "Installing paru..."
    sudo pacman -S --noconfirm --needed git base-devel
    tmpdir=$(mktemp -d)
    git clone --depth=1 https://aur.archlinux.org/paru-bin.git "$tmpdir/paru-bin"
    (cd "$tmpdir/paru-bin" && makepkg -si --noconfirm)
    rm -rf "$tmpdir"
    echo "paru installed."
fi

# ── Pacman packages ───────────────────────────────────────────────────────
sudo pacman -S --noconfirm --needed \
    hyprland hypridle hyprpaper hyprlock \
    xdg-desktop-portal-hyprland \
    ghostty \
    dolphin xdg-utils \
    nushell \
    pipewire pipewire-pulse pipewire-alsa wireplumber \
    playerctl brightnessctl \
    grim slurp wl-clipboard \
    libnotify \
    qt6-base qt6-declarative qt6-wayland qt6-svg qt6-5compat \
    cmake ninja clang \
    ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji \
    git \
    helix \
    jujutsu \
    code

# ── AUR packages via paru ─────────────────────────────────────────────────
paru -S --noconfirm --needed --skipreview \
    quickshell-git \
    ghostty \
    ttf-oswald \
    gradia \
    visual-studio-code-bin

# ── Build and install the fuleco-shell package ────────────────────────────
echo "Building fuleco-shell package..."
(cd "$REPO/pkg" && makepkg -si --noconfirm)

# ── Run user setup ────────────────────────────────────────────────────────
fuleco-shell-setup

echo ""
echo "Done. Reboot and log in on TTY1 to start Hyprland."
echo "  sudo reboot"

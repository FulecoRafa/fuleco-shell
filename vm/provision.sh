#!/usr/bin/env bash
# Run inside the CachyOS VM after installation.
# Installs all dependencies, clones the repo, links dotfiles, builds plugins.
set -euo pipefail

REPO="$HOME/fuleco-shell"
REPO_URL="https://github.com/fulecorafa/fuleco-shell"

# ── Clone repo (first run) ────────────────────────────────────────────────
if [[ ! -d "$REPO" ]]; then
    echo "Cloning fuleco-shell..."
    git clone "$REPO_URL" "$REPO"
fi

# ── System update ─────────────────────────────────────────────────────────
sudo pacman -Syu --noconfirm

# ── Install paru (AUR helper) ─────────────────────────────────────────────
if ! command -v paru &>/dev/null; then
    sudo pacman -S --noconfirm --needed git base-devel
    tmpdir=$(mktemp -d)
    git clone --depth=1 https://aur.archlinux.org/paru-bin.git "$tmpdir/paru-bin"
    (cd "$tmpdir/paru-bin" && makepkg -si --noconfirm)
    rm -rf "$tmpdir"
fi

# ── Pacman packages ───────────────────────────────────────────────────────
sudo pacman -S --noconfirm --needed \
    hyprland hypridle hyprpaper hyprlock \
    xdg-desktop-portal-hyprland \
    dolphin xdg-utils \
    nushell \
    pipewire pipewire-pulse pipewire-alsa wireplumber \
    playerctl brightnessctl \
    grim slurp wl-clipboard \
    libnotify \
    qt6-base qt6-declarative qt6-wayland qt6-svg qt6-5compat \
    cmake ninja clang \
    ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji \
    git openssh \
    helix jujutsu \
    avahi nss-mdns

# ── AUR packages ──────────────────────────────────────────────────────────
paru -S --noconfirm --needed --skipreview \
    quickshell-git \
    ghostty \
    ttf-oswald \
    gradia \
    visual-studio-code-bin \
    wayvnc

# ── avahi (mDNS) — enables `ssh user@cachyos-dev.local` from host ─────────
sudo systemctl enable --now avahi-daemon

# Configure nsswitch to resolve .local via avahi
if ! grep -q "mdns_minimal" /etc/nsswitch.conf; then
    sudo sed -i 's/^hosts:.*/hosts: mymachines mdns_minimal [NOTFOUND=return] resolve [!UNAVAIL=return] files myhostname dns/' \
        /etc/nsswitch.conf
fi

# ── SSH server ────────────────────────────────────────────────────────────
sudo systemctl enable --now sshd

# ── Hyprland: software rendering for VM (no GPU) ─────────────────────────
ENV_FILE="/etc/environment"
for var in "WLR_RENDERER_ALLOW_SOFTWARE=1" "WLR_NO_HARDWARE_CURSORS=1"; do
    grep -qF "$var" "$ENV_FILE" 2>/dev/null || echo "$var" | sudo tee -a "$ENV_FILE"
done

# ── Build and install the fuleco-shell package ────────────────────────────
(cd "$REPO/pkg" && makepkg -si --noconfirm)

# ── Run user setup ────────────────────────────────────────────────────────
fuleco-shell-setup

echo ""
echo "Done. Next steps:"
echo "  1. Reboot: sudo reboot"
echo "  2. Log in on TTY1 and run: Hyprland"
echo "  3. From the host: bash vm/sync.sh --restart"
echo ""
echo "For VNC access to the desktop, inside the VM run:"
echo "  wayvnc 0.0.0.0 5900"
echo "Then connect from Windows with any VNC client to <vm-ip>:5900"

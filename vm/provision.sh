#!/usr/bin/env bash
# Run from the NixOS installer after cloning fuleco-shell.
# Partitions /dev/sda with disko and installs the fuleco-shell-vm host.
set -euo pipefail

NIX_CONFIG_URL="${NIX_CONFIG_URL:-https://github.com/fulecorafa/nix-config}"
FULECO_SHELL_URL="${FULECO_SHELL_URL:-https://github.com/fulecorafa/fuleco-shell}"
WORKDIR="${WORKDIR:-/tmp/fuleco-nixos-install}"
NIX_CONFIG_DIR="$WORKDIR/nix-config"
FULECO_SHELL_DIR="$WORKDIR/fuleco-shell"

if [[ ${EUID:-$(id -u)} -ne 0 ]]; then
    echo "Run this script as root: sudo bash vm/provision.sh"
    exit 1
fi

export NIX_CONFIG="experimental-features = nix-command flakes"

mkdir -p "$WORKDIR"
nix-shell -p git --run "git clone '$NIX_CONFIG_URL' '$NIX_CONFIG_DIR'"
nix-shell -p git --run "git clone '$FULECO_SHELL_URL' '$FULECO_SHELL_DIR'"

cd "$NIX_CONFIG_DIR"

echo "WARNING: the next step erases /dev/sda. Press Ctrl-C now if that is not the VM disk."
lsblk /dev/sda
read -r -p "Type /dev/sda to continue: " confirmation
[[ "$confirmation" == "/dev/sda" ]] || exit 1

nix run github:nix-community/disko -- \
    --mode disko --flake .#fuleco-shell-vm
nixos-install --flake .#fuleco-shell-vm --no-root-passwd

echo "Installation finished. Remove/eject the ISO and reboot."
echo "VM user: fuleco / initial password: fuleco"

#!/usr/bin/env bash
# Boot CachyOS ISO for installation (first-time only)
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
DISK="$DIR/cachyos.qcow2"
ISO="$DIR/cachyos.iso"
REPO_ROOT="$(cd "$DIR/.." && pwd)"

[[ -f "$DISK" ]] || { echo "Run create-disk.sh first."; exit 1; }
[[ -f "$ISO"  ]] || { echo "Run download-iso.sh first."; exit 1; }

exec qemu-system-x86_64 \
    -name "fuleco-shell-dev" \
    -machine type=q35,accel=hvf \
    -cpu host \
    -smp 4 \
    -m 8G \
    -drive file="$DISK",if=virtio,format=qcow2 \
    -cdrom "$ISO" \
    -boot order=dc \
    -vga virtio \
    -display cocoa,zoom-to-fit=on \
    -device virtio-net-pci,netdev=net0 \
    -netdev "user,id=net0,hostfwd=tcp::2222-:22" \
    -audiodev coreaudio,id=snd0 \
    -device ich9-intel-hda \
    -device hda-output,audiodev=snd0 \
    -usb -device usb-tablet \
    "$@"

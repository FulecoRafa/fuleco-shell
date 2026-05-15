#!/usr/bin/env bash
# Create a qcow2 disk image for the VM
set -euo pipefail

if ! command -v qemu-img &>/dev/null; then
    echo "qemu-img not found. Install QEMU first:"
    echo "  brew install qemu"
    exit 1
fi

DIR="$(cd "$(dirname "$0")" && pwd)"
DISK="$DIR/cachyos.qcow2"
SIZE="${1:-40G}"

if [[ -f "$DISK" ]]; then
    echo "Disk already exists at $DISK — delete it to recreate."
    exit 0
fi

qemu-img create -f qcow2 "$DISK" "$SIZE"
echo "Created $DISK ($SIZE)"

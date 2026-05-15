#!/usr/bin/env bash
# Boot CachyOS ISO for installation (first-time only)
set -euo pipefail

if ! command -v qemu-system-x86_64 &>/dev/null; then
    echo "qemu-system-x86_64 not found. Install QEMU first:"
    echo "  brew install qemu"
    exit 1
fi

DIR="$(cd "$(dirname "$0")" && pwd)"
DISK="$DIR/cachyos.qcow2"
ISO="$DIR/cachyos.iso"

[[ -f "$DISK" ]] || { echo "Run create-disk.sh first."; exit 1; }
[[ -f "$ISO"  ]] || { echo "Run download-iso.sh first."; exit 1; }

# ── UEFI firmware (OVMF ships with brew qemu) ────────────────────────────
OVMF_CODE_PATHS=(
    "/opt/homebrew/Cellar/qemu/$(ls /opt/homebrew/Cellar/qemu/ 2>/dev/null | tail -1)/share/qemu/edk2-x86_64-code.fd"
    "/opt/homebrew/share/qemu/edk2-x86_64-code.fd"
    "/usr/local/share/qemu/edk2-x86_64-code.fd"
)
OVMF_CODE=""
for p in "${OVMF_CODE_PATHS[@]}"; do
    [[ -f "$p" ]] && { OVMF_CODE="$p"; break; }
done
[[ -n "$OVMF_CODE" ]] || { echo "OVMF firmware not found. Try: brew reinstall qemu"; exit 1; }

# Writable NVRAM vars — persists boot entries across reboots
OVMF_VARS="$DIR/ovmf-vars.fd"
if [[ ! -f "$OVMF_VARS" ]]; then
    VARS_TEMPLATE="$(dirname "$OVMF_CODE")/edk2-i386-vars.fd"
    [[ -f "$VARS_TEMPLATE" ]] || { echo "OVMF vars template not found."; exit 1; }
    cp "$VARS_TEMPLATE" "$OVMF_VARS"
fi

# ── Accelerator ──────────────────────────────────────────────────────────
if [[ "$(uname -m)" == "arm64" ]]; then
    echo "Apple Silicon: running x86_64 via TCG (slow — installation may take a while)."
    echo "For faster dev iteration consider UTM: https://mac.getutm.app"
    echo ""
    ACCEL_ARGS=(-accel tcg -cpu qemu64)
else
    ACCEL_ARGS=(-accel hvf -cpu host)
fi

exec qemu-system-x86_64 \
    -name "fuleco-shell-install" \
    -machine type=q35 \
    "${ACCEL_ARGS[@]}" \
    -smp 4 \
    -m 8G \
    -drive if=pflash,format=raw,readonly=on,file="$OVMF_CODE" \
    -drive if=pflash,format=raw,file="$OVMF_VARS" \
    -drive file="$DISK",if=virtio,format=qcow2 \
    -device virtio-scsi-pci,id=scsi0 \
    -drive file="$ISO",if=none,id=cdrom0,media=cdrom,readonly=on \
    -device scsi-cd,bus=scsi0.0,drive=cdrom0,bootindex=1 \
    -vga virtio \
    -display cocoa,zoom-to-fit=on \
    -device virtio-net-pci,netdev=net0 \
    -netdev "user,id=net0,hostfwd=tcp::2222-:22" \
    -audiodev coreaudio,id=snd0 \
    -device ich9-intel-hda \
    -device hda-output,audiodev=snd0 \
    -usb -device usb-tablet \
    "$@"

#!/usr/bin/env bash
# Boot the installed VM with virtiofs repo share + SSH forwarding
set -euo pipefail

if ! command -v qemu-system-x86_64 &>/dev/null; then
    echo "qemu-system-x86_64 not found. Install QEMU first:"
    echo "  brew install qemu"
    exit 1
fi

DIR="$(cd "$(dirname "$0")" && pwd)"
DISK="$DIR/cachyos.qcow2"
REPO_ROOT="$(cd "$DIR/.." && pwd)"
SOCKET="$DIR/virtiofsd.sock"

[[ -f "$DISK" ]] || { echo "Run create-disk.sh + boot-install.sh first."; exit 1; }

# ── UEFI firmware ────────────────────────────────────────────────────────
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

OVMF_VARS="$DIR/ovmf-vars.fd"
[[ -f "$OVMF_VARS" ]] || { echo "ovmf-vars.fd not found — run boot-install.sh first."; exit 1; }

# ── Accelerator: HVF only works for x86 guests on Intel Macs ────────────
ARCH="$(uname -m)"
if [[ "$ARCH" == "arm64" ]]; then
    echo "Apple Silicon detected — x86_64 guests run via TCG (software emulation)."
    echo "For better performance, use UTM: https://mac.getutm.app"
    echo ""
    ACCEL_ARGS=(-accel tcg -cpu qemu64)
else
    ACCEL_ARGS=(-accel hvf -cpu host)
fi

# ── virtiofsd (repo share) ────────────────────────────────────────────────
# macOS QEMU ships virtiofsd; if not present, install via brew:
#   brew install --HEAD virtiofsd  OR  use 9pfs fallback below

if command -v virtiofsd &>/dev/null; then
    echo "Starting virtiofsd for $REPO_ROOT..."
    rm -f "$SOCKET"
    virtiofsd \
        --socket-path="$SOCKET" \
        --shared-dir="$REPO_ROOT" \
        --cache=auto \
        --sandbox=namespace \
        &
    VIRTIOFSD_PID=$!
    trap "kill $VIRTIOFSD_PID 2>/dev/null; rm -f $SOCKET" EXIT
    sleep 0.5   # let socket appear

    SHARE_ARGS=(
        -chardev "socket,id=char0,path=$SOCKET"
        -device "vhost-user-fs-pci,chardev=char0,tag=fuleco-shell"
        -object "memory-backend-memfd,id=mem,size=8G,share=on"
        -numa "node,memdev=mem"
    )
else
    echo "virtiofsd not found — falling back to 9pfs (slower, no inotify)"
    SHARE_ARGS=(
        -virtfs "local,path=$REPO_ROOT,mount_tag=fuleco-shell,security_model=passthrough,id=fs0"
    )
fi

# ── QEMU ─────────────────────────────────────────────────────────────────
exec qemu-system-x86_64 \
    -name "fuleco-shell-dev" \
    -machine type=q35 \
    "${ACCEL_ARGS[@]}" \
    -smp 4 \
    -m 8G \
    -drive if=pflash,format=raw,readonly=on,file="$OVMF_CODE" \
    -drive if=pflash,format=raw,file="$OVMF_VARS" \
    -drive file="$DISK",if=virtio,format=qcow2 \
    -vga virtio \
    -display cocoa,zoom-to-fit=on \
    -device virtio-net-pci,netdev=net0 \
    -netdev "user,id=net0,hostfwd=tcp::2222-:22" \
    -audiodev coreaudio,id=snd0 \
    -device ich9-intel-hda \
    -device hda-output,audiodev=snd0 \
    -usb -device usb-tablet \
    "${SHARE_ARGS[@]}" \
    "$@"

#!/usr/bin/env bash
# Sync the repo to the CachyOS VM via rsync over SSH.
# Optionally restarts quickshell inside the VM after syncing.
#
# Usage:
#   bash vm/sync.sh              # sync only
#   bash vm/sync.sh --restart    # sync + restart quickshell
#
# VM host resolution order:
#   1. VM_HOST env var
#   2. ~/.config/fuleco-vm file
#   3. cachyos-dev.local (mDNS, requires avahi inside the VM)
#
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$DIR/.." && pwd)"

VM_USER="${VM_USER:-user}"
VM_PORT="${VM_PORT:-22}"
CONFIG_FILE="$HOME/.config/fuleco-vm"

if [[ -n "${VM_HOST:-}" ]]; then
    : # already set via env
elif [[ -f "$CONFIG_FILE" ]]; then
    VM_HOST="$(cat "$CONFIG_FILE" | tr -d '[:space:]')"
else
    VM_HOST="cachyos-dev.local"
fi

SSH_OPTS="-p $VM_PORT -o StrictHostKeyChecking=no -o ConnectTimeout=5"

echo "Syncing to $VM_USER@$VM_HOST:~/fuleco-shell/ ..."
rsync -az --delete \
    -e "ssh $SSH_OPTS" \
    --exclude=".git/" \
    --exclude="vm/" \
    "$REPO_ROOT/" \
    "$VM_USER@$VM_HOST:~/fuleco-shell/"

echo "Sync done."

if [[ "${1:-}" == "--restart" ]]; then
    echo "Restarting quickshell..."
    ssh $SSH_OPTS "$VM_USER@$VM_HOST" \
        'pkill -x quickshell 2>/dev/null; sleep 0.3; WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-1} nohup quickshell -c fuleco >/tmp/qs.log 2>&1 &'
    echo "Quickshell restarted (logs: /tmp/qs.log)"
fi

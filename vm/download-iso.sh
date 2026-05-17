#!/usr/bin/env bash
# Download the latest CachyOS ISO into vm/
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
ISO_FILE="$DIR/cachyos.iso"

if [[ -f "$ISO_FILE" ]]; then
    echo "ISO already exists at $ISO_FILE -- delete it to re-download."
    exit 0
fi

ISO_URL="https://sourceforge.net/projects/cachyos-arch/files/cachyos-desktop-linux-260426.iso/download"

echo "Downloading CachyOS ISO (~3.1 GB)..."
curl -fL --progress-bar "$ISO_URL" -o "$ISO_FILE"

# Sanity check: must be at least 500 MB
SIZE=$(wc -c < "$ISO_FILE")
if [[ "$SIZE" -lt 524288000 ]]; then
    rm -f "$ISO_FILE"
    echo "Download looks wrong (only ${SIZE} bytes)."
    echo "Download manually from: https://sourceforge.net/projects/cachyos-arch/files/"
    exit 1
fi

echo "Saved to $ISO_FILE ($(du -h "$ISO_FILE" | cut -f1))"

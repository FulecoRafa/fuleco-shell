#!/usr/bin/env bash
# Download the latest CachyOS ISO into vm/
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
ISO_URL="https://mirror.cachyos.org/ISO/cachyos-x86_64-latest.iso"
ISO_FILE="$DIR/cachyos.iso"

if [[ -f "$ISO_FILE" ]]; then
    echo "ISO already exists at $ISO_FILE — delete it to re-download."
    exit 0
fi

echo "Downloading CachyOS ISO..."
curl -L --progress-bar "$ISO_URL" -o "$ISO_FILE"
echo "Saved to $ISO_FILE"

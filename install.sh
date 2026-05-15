#!/usr/bin/env bash
# fuleco-shell dotfile installer (bash fallback)
# Symlinks dotfiles/ entries to ~/.config

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$SCRIPT_DIR/dotfiles"
CONFIG_DIR="${HOME}/.config"

DRY_RUN=0
FORCE=0

for arg in "$@"; do
    case $arg in
        --dry-run|-n) DRY_RUN=1 ;;
        --force|-f)   FORCE=1   ;;
    esac
done

if [[ ! -d "$DOTFILES_DIR" ]]; then
    echo "Error: dotfiles dir not found: $DOTFILES_DIR"
    exit 1
fi

for src in "$DOTFILES_DIR"/*/; do
    [[ -d "$src" ]] || continue
    name="$(basename "$src")"
    dst="$CONFIG_DIR/$name"

    if [[ $DRY_RUN -eq 1 ]]; then
        echo "[dry-run] link $src -> $dst"
        continue
    fi

    if [[ -e "$dst" || -L "$dst" ]]; then
        if [[ $FORCE -eq 1 ]]; then
            echo "[overwrite] removing $dst"
            rm -rf "$dst"
        else
            echo "[skip] $dst already exists (use --force to overwrite)"
            continue
        fi
    fi

    ln -s "$src" "$dst"
    echo "[linked] $src -> $dst"
done

echo "Done."

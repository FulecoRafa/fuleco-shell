#!/bin/sh
# Rasterise the scalable SVGs into the fixed-size PNG buckets of a theme.
#   ./build-png.sh <theme-dir> <hex-colour> [sizes...]
# The SVGs use fill="currentColor"; this bakes <hex-colour> in before rendering.
set -eu

THEME="${1:?usage: build-png.sh <theme-dir> <hex-colour> [sizes...]}"
COLOR="${2:?usage: build-png.sh <theme-dir> <hex-colour> [sizes...]}"
shift 2
SIZES="${*:-16 22 24 32 48 64}"

if command -v rsvg-convert >/dev/null 2>&1; then RASTER=rsvg
elif command -v magick        >/dev/null 2>&1; then RASTER=magick
elif command -v convert       >/dev/null 2>&1; then RASTER=convert
elif command -v inkscape      >/dev/null 2>&1; then RASTER=inkscape
else
  echo "build-png.sh: no rasteriser found (need rsvg-convert, magick, convert or inkscape)" >&2
  exit 3
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

count=0
for svg in "$THEME"/scalable/*/*.svg; do
  [ -e "$svg" ] || continue
  cat="$(basename "$(dirname "$svg")")"
  base="$(basename "$svg" .svg)"
  flat="$TMP/$base.svg"
  sed "s/currentColor/$COLOR/g" "$svg" > "$flat"
  for s in $SIZES; do
    out="$THEME/${s}x${s}/$cat"
    mkdir -p "$out"
    case "$RASTER" in
      rsvg)     rsvg-convert -w "$s" -h "$s" -o "$out/$base.png" "$flat" ;;
      magick)   magick -background none "$flat" -resize "${s}x${s}" "$out/$base.png" ;;
      convert)  convert -background none "$flat" -resize "${s}x${s}" "$out/$base.png" ;;
      inkscape) inkscape "$flat" -w "$s" -h "$s" -o "$out/$base.png" >/dev/null 2>&1 ;;
    esac
    count=$((count + 1))
  done
done

echo "build-png.sh: wrote $count PNGs into $THEME using $RASTER"

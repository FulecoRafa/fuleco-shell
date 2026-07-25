#!/bin/sh
# Fuleco icon theme installer. POSIX sh, idempotent, no network access.
#   ./install.sh                 -> ~/.local (or /usr/local when run as root)
#   ./install.sh --system        -> /usr
#   ./install.sh --prefix DIR    -> DIR/share/...
#   DESTDIR=/tmp/pkg ./install.sh --system   (staged packaging)
# Exit codes: 0 ok · 2 bad usage · 4 source tree incomplete
set -eu

THEMES="Fuleco Fuleco-Light"
WANT_PNG=1
PREFIX=""
DESTDIR="${DESTDIR:-}"

usage() {
  sed -n "2,9p" "$0" | sed "s/^# \{0,1\}//"
}

while [ $# -gt 0 ]; do
  case "$1" in
    --prefix)     PREFIX="${2:?--prefix needs a directory}"; shift 2 ;;
    --prefix=*)   PREFIX="${1#*=}"; shift ;;
    --user)       PREFIX="$HOME/.local"; shift ;;
    --system)     PREFIX="/usr"; shift ;;
    --dark-only)  THEMES="Fuleco"; shift ;;
    --light-only) THEMES="Fuleco-Light"; shift ;;
    --no-png)     WANT_PNG=0; shift ;;
    -h|--help)    usage; exit 0 ;;
    *) echo "install.sh: unknown option $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [ -z "$PREFIX" ]; then
  if [ "$(id -u)" = "0" ]; then PREFIX="/usr/local"; else PREFIX="$HOME/.local"; fi
fi

SRC="$(cd "$(dirname "$0")" && pwd)"
[ -d "$SRC/Fuleco/scalable" ] || { echo "install.sh: $SRC/Fuleco/scalable missing" >&2; exit 4; }

ICONROOT="$DESTDIR$PREFIX/share/icons"
DATAROOT="$DESTDIR$PREFIX/share/fuleco-shell"

echo "==> installing into $ICONROOT"
for t in $THEMES; do
  [ -d "$SRC/$t" ] || continue
  rm -rf "$ICONROOT/$t"
  mkdir -p "$ICONROOT/$t"
  cp -R "$SRC/$t/." "$ICONROOT/$t/"
  echo "    $t"
done

if [ "$WANT_PNG" = "1" ]; then
  for t in $THEMES; do
    [ -d "$ICONROOT/$t" ] || continue
    case "$t" in
      Fuleco-Light) c="#14140e" ;;
      *)            c="#f1f1e3" ;;
    esac
    if sh "$SRC/build-png.sh" "$ICONROOT/$t" "$c" 2>/dev/null; then :; else
      echo "    (no rasteriser: $t ships scalable SVG only)"
    fi
  done
fi

mkdir -p "$DATAROOT/icons" "$DATAROOT/qml"
cp "$SRC/manifest.yaml" "$DATAROOT/icons/manifest.yaml"
cp "$SRC/icons.json"    "$DATAROOT/icons/icons.json"
cp "$SRC/FIcon.qml"     "$DATAROOT/qml/FIcon.qml"
echo "==> manifest + FIcon.qml in $DATAROOT"

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  for t in $THEMES; do
    [ -d "$ICONROOT/$t" ] && gtk-update-icon-cache -q -f -t "$ICONROOT/$t" 2>/dev/null || true
  done
  echo "==> icon cache refreshed"
fi

echo
echo "Done. To activate:"
echo "  GTK  : gsettings set org.gnome.desktop.interface icon-theme Fuleco"
echo "  KDE  : kwriteconfig6 --file kdeglobals --group Icons --key Theme Fuleco && kbuildsycoca6"
echo "  Qt   : export QT_ICON_THEME=Fuleco"

#!/bin/sh
set -eu
PREFIX="${1:-}"
if [ -z "$PREFIX" ]; then
  if [ "$(id -u)" = "0" ]; then PREFIX="/usr/local"; else PREFIX="$HOME/.local"; fi
fi
rm -rf "$PREFIX/share/icons/Fuleco" "$PREFIX/share/icons/Fuleco-Light"
rm -rf "$PREFIX/share/fuleco-shell/icons" "$PREFIX/share/fuleco-shell/qml/FIcon.qml"
echo "removed Fuleco icon theme from $PREFIX"

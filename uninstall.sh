#!/bin/sh
# Remove convert-menu and all file manager entries it created.
set -eu
PREFIX="${PREFIX:-$HOME/.local}"
BIN="$PREFIX/bin/convert-menu"
[ -x "$BIN" ] && "$BIN" --remove all || true
rm -f "$BIN"
echo "convert-menu removed (log file, if any: ~/.cache/convert-menu.log)"

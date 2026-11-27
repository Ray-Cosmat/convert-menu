#!/bin/sh
# Smoke tests for convert-menu. Cases whose tools are missing are skipped, not failed.
#   sh tests/smoke.sh              (uses ../convert-menu, or $CONVERT_MENU)
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
CM="${CONVERT_MENU:-$HERE/../convert-menu}"
RUN="python3 $CM"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

# keep tests hermetic: no real notifications / config dirs
export XDG_CONFIG_HOME="$WORK/cfg" XDG_DATA_HOME="$WORK/data" XDG_CACHE_HOME="$WORK/cache"
export CONVERT_MENU_LANG=en
mkdir -p files && cd files

PASS=0; FAIL=0; SKIP=0
ok()   { PASS=$((PASS+1)); echo "  ok    $1"; }
bad()  { FAIL=$((FAIL+1)); echo "  FAIL  $1"; }
skip() { SKIP=$((SKIP+1)); echo "  skip  $1"; }

# --- fixtures (made with ffmpeg / ImageMagick when available) ---
have() { command -v "$1" >/dev/null 2>&1; }
if have ffmpeg; then
    ffmpeg -loglevel error -f lavfi -i color=c=red:s=64x64 -frames:v 1 -y pic.png
    ffmpeg -loglevel error -f lavfi -i sine=frequency=440:duration=1 -y tone.mp3
    ffmpeg -loglevel error -f lavfi -i testsrc=duration=1:size=160x120:rate=10 \
           -f lavfi -i sine=duration=1 -shortest -pix_fmt yuv420p -y clip.mp4
fi
printf '# Title\n\nSome **bold** text.\n\n- one\n- two\n' > note.md
printf 'a,b,c\n1,2,3\n' > table.csv

# convert SRC FORMAT  -> expects SRC's stem + .FORMAT to appear
convert() {
    src=$1; fmt=$2; stem=${src%.*}
    [ -f "$src" ] || { skip "$src -> $fmt (no fixture)"; return; }
    if ! $RUN --list "$src" 2>/dev/null | tr ' ' '\n' | grep -qx "$fmt"; then
        skip "$src -> $fmt (not offered: tool missing)"; return
    fi
    rm -f "$stem.$fmt"
    if $RUN --to "$fmt" "$src" >/dev/null 2>err.txt && [ -s "$stem.$fmt" ]; then
        ok "$src -> $fmt"
    else
        bad "$src -> $fmt: $(tail -n 1 err.txt)"
    fi
}

echo "conversions:"
convert pic.png jpg
convert pic.png webp
convert pic.png pdf
convert tone.mp3 ogg
convert tone.mp3 flac
convert clip.mp4 mp3
convert clip.mp4 gif
convert clip.mp4 webm
convert note.md html
convert note.md docx
convert note.md epub
convert note.docx md
convert note.docx pdf
convert table.csv xlsx
convert note.pdf png
convert note.pdf txt

echo "naming:"
if [ -f pic.png ] && $RUN --list pic.png | grep -qw jpg; then
    $RUN --to jpg pic.png >/dev/null 2>&1
    [ -s "pic (1).jpg" ] && ok "existing file is never overwritten (pic (1).jpg)" \
                         || bad "collision handling"
else skip "collision handling"; fi

echo "errors:"
echo "not an image" > broken.png
if $RUN --list broken.png >/dev/null 2>&1; then
    $RUN --to jpg broken.png >/dev/null 2>&1 && bad "broken file should fail" \
        || { ls -a | grep -q '\.partial' && bad "leftover .partial file" || ok "broken file fails cleanly"; }
else skip "broken file"; fi

echo "file manager entries:"
$RUN --integrate all >/dev/null 2>&1 && ok "--integrate all" || bad "--integrate all"
n=$(find "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" -type f | wc -l)
[ "$n" -ge 7 ] && ok "entry files created ($n)" || bad "entry files created ($n)"
python3 - "$XDG_CONFIG_HOME" <<'PY' && ok "Ski JSON and Thunar XML are valid" || bad "generated files invalid"
import json, sys, glob, xml.etree.ElementTree as ET
base = sys.argv[1]
for f in glob.glob(base + "/ski/actions/*.json"):
    json.load(open(f))
ET.parse(base + "/Thunar/uca.xml")
PY
echo '{"name":"mine","command":"true"}' > "$XDG_CONFIG_HOME/ski/actions/mine.json"
$RUN --remove all >/dev/null 2>&1
left=$(grep -rl "managed by convert-menu" "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" 2>/dev/null | wc -l)
[ "$left" -eq 0 ] && [ -f "$XDG_CONFIG_HOME/ski/actions/mine.json" ] \
    && ok "--remove all (foreign entries untouched)" || bad "--remove all"

echo
echo "passed: $PASS   failed: $FAIL   skipped: $SKIP"
[ "$FAIL" -eq 0 ]

#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION=4.3
CACHE="${HOME}/.cache/mithai-godot-${VERSION}"
mkdir -p "$CACHE"
BASE="https://github.com/godotengine/godot-builds/releases/download/${VERSION}-stable"
if [ ! -x "$CACHE/godot" ]; then
  curl -fL --retry 3 "$BASE/Godot_v${VERSION}-stable_linux.x86_64.zip" -o "$CACHE/editor.zip"
  unzip -oq "$CACHE/editor.zip" -d "$CACHE"
  mv "$CACHE/Godot_v${VERSION}-stable_linux.x86_64" "$CACHE/godot"
  chmod +x "$CACHE/godot"
fi
TEMPLATES="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/${VERSION}.stable"
if [ ! -f "$TEMPLATES/web_nothreads_release.zip" ]; then
  curl -fL --retry 3 "$BASE/Godot_v${VERSION}-stable_export_templates.tpz" -o "$CACHE/templates.tpz"
  unzip -oq "$CACHE/templates.tpz" 'templates/web*' -d "$CACHE"
  mkdir -p "$TEMPLATES"
  cp "$CACHE"/templates/web* "$TEMPLATES/"
fi
"$CACHE/godot" --headless --editor --import --path . --quit
"$CACHE/godot" --headless --path . --script res://tests/board_test.gd
"$CACHE/godot" --headless --path . --quit-after 5 2>&1 | tee "$CACHE/smoke.log"
if grep -E 'SCRIPT ERROR|Parse Error|ERROR:' "$CACHE/smoke.log"; then exit 1; fi
mkdir -p build/web
"$CACHE/godot" --headless --path . --export-release Web build/web/index.html
test -s build/web/index.html
test -s build/web/index.wasm
test -s build/web/index.pck
find build/web -type f -size +26214400c -print | tee "$CACHE/oversize.log"
test ! -s "$CACHE/oversize.log"

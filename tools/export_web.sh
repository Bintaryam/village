#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
mkdir -p build/web
touch build/.gdignore

"${GODOT_BIN:-godot}" --headless --path . --export-release Web build/web/index.html
cp web/notices/GODOT-LICENSE.txt web/notices/GODOT-COPYRIGHT.txt build/web/

for file in index.html index.js index.wasm index.pck; do
  test -s "build/web/$file" || { echo "Missing Web export file: $file" >&2; exit 1; }
done

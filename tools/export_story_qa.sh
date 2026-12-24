#!/usr/bin/env bash
# Isolated, non-published fixture for real browser UI and storage checks.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/story-qa
test ! -e scripts/story/visual_fixture.gd
backup="$(mktemp build/story-scene.XXXXXX)"
cp scenes/world/world.tscn "$backup"
cleanup() {
  cp "$backup" scenes/world/world.tscn
  rm -f "$backup" scripts/story/visual_fixture.gd scripts/story/visual_fixture.gd.uid
}
trap cleanup EXIT
cp tests/visual_story.gd scripts/story/visual_fixture.gd
python3 - <<'PY'
from pathlib import Path
p = Path('scenes/world/world.tscn')
source = p.read_text()
assert source.count('res://scripts/world/world.gd') == 1
p.write_text(source.replace('res://scripts/world/world.gd', 'res://scripts/story/visual_fixture.gd'))
PY
# Register the transient script UID before the scene is packed.
"${GODOT_BIN:-godot}" --headless --path . --editor --import
"${GODOT_BIN:-godot}" --headless --path . --export-release Web build/story-qa/index.html

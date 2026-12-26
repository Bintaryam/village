#!/usr/bin/env bash
# Films store/art/trailer.mp4 inside the game at 384 × 216 and enlarges it exactly five times. Needs ffmpeg and a display.
set -euo pipefail
cd "$(dirname "$0")/.."
raw="$(mktemp -d)"; run=(); [[ -n "${DISPLAY:-}" ]] || run=(xvfb-run -a -s "-screen 0 800x600x24")
"${run[@]}" "${GODOT_BIN:-godot}" --path . --rendering-driver opengl3 --resolution 384x216 --fixed-fps 60 --disable-vsync --write-movie "$raw/raw.avi" --script res://tools/trailer.gd > "$raw/log" 2>&1
ffmpeg -v error -y -i "$raw/raw.avi" -vf "scale=1920:1080:flags=neighbor,format=yuv420p" -af "loudnorm=I=-18:TP=-2" -c:v libx264 -crf 20 -preset medium -movflags +faststart -c:a aac -b:a 160k -ar 48000 store/art/trailer.mp4
rm -r "$raw"

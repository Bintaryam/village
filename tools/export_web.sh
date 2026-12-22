#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
web_output="${WEB_OUTPUT_DIR:-build/web}"
mkdir -p "$web_output"
touch build/.gdignore
preset_backup="$(mktemp build/export-presets.XXXXXX)"
cp export_presets.cfg "$preset_backup"
cleanup() { cp "$preset_backup" export_presets.cfg; rm -f "$preset_backup"; }
trap cleanup EXIT
if [[ "${RED_ISLAND_PRODUCTION:-0}" == "1" ]]; then
  python3 - <<'PY'
from pathlib import Path
p=Path('export_presets.cfg')
p.write_text(p.read_text().replace('custom_features=""','custom_features="production"',1))
PY
fi
"${GODOT_BIN:-godot}" --headless --path . --export-release Web "$web_output/index.html"
cp web/notices/GODOT-LICENSE.txt web/notices/GODOT-COPYRIGHT.txt "$web_output/"
python3 - "$web_output/index.html" <<'PY'
from pathlib import Path
import subprocess,sys
commit=subprocess.check_output(['git','rev-parse','--short','HEAD'],text=True).strip()
if subprocess.run(['git','diff','--quiet']).returncode: commit+='-dirty'
p=Path(sys.argv[1])
p.write_text(p.read_text().replace('</head>','<meta name="red-island-build" content="'+commit+'">\n</head>'))
PY
for file in index.html index.js index.wasm index.pck; do
  test -s "$web_output/$file" || { echo "Missing Web export file: $file" >&2; exit 1; }
done

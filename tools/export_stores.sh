#!/usr/bin/env bash
# Builds every store version into build/. Nothing here uploads anything.
# Usage: tools/export_stores.sh [Linux Windows "Windows Demo" macOS iOS Android "Android Play Store"]
# Android needs the Android SDK and a release key: see store/RELEASE_CHECKLIST.md.
set -uo pipefail
cd "$(dirname "$0")/.."
godot="${GODOT_BIN:-godot}"; mkdir -p build; touch build/.gdignore; status=0
[[ $# -gt 0 ]] || set -- Linux Windows "Windows Demo" macOS iOS
for name in "$@"; do
	target="$(python3 -c "
import configparser,sys
c=configparser.RawConfigParser(strict=False); c.read('export_presets.cfg')
print(next(c[s]['export_path'].strip('\"') for s in c.sections() if c[s].get('name')=='\"'+sys.argv[1]+'\"'))" "$name")"
	mkdir -p "$(dirname "$target")"
	# The credits are only question marks, so the engine notices travel as files.
	cp web/notices/GODOT-LICENSE.txt web/notices/GODOT-COPYRIGHT.txt assets/fonts/OFL.txt "$(dirname "$target")/"
	if "$godot" --headless --path . --export-release "$name" "$target" >"build/export.log" 2>&1 && [[ -e "$target" ]]; then echo "built  $name: $target ($(du -sh "$(dirname "$target")" | cut -f1))"
	else echo "FAILED $name"; grep -E "ERROR|error" build/export.log | head -8; status=1; fi
done
exit $status

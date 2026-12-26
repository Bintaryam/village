#!/usr/bin/env bash
# Plays every ending from the title, and once more reloading at every chapter. Runs in parallel.
set -u
cd "$(dirname "$0")/.."
godot="${GODOT_BIN:-godot}"; log="$(mktemp -d)"; status=0; pids=()
run() { local name="$1"; shift; XDG_DATA_HOME="$log/$name" "$godot" --headless --path . --fixed-fps 60 --script res://tests/bot.gd -- "$@" >"$log/$name.log" 2>&1; }
run slack route=slack & pids+=($!)
run juma route=juma & pids+=($!)
run self route=self & pids+=($!)
run whole route=whole & pids+=($!)
run reload route=juma reload --save-test & pids+=($!)
for pid in "${pids[@]}"; do wait "$pid" || status=1; done
for name in slack juma self whole reload; do
	echo "== $name"; grep -E "BOT|ERROR" "$log/$name.log" | sort | uniq -c
	if grep -q "SCRIPT ERROR" "$log/$name.log" || ! grep -q " 0 failures" "$log/$name.log"; then status=1; grep -A3 "SCRIPT ERROR" "$log/$name.log" | head -20; fi
done
echo "logs in $log"
exit $status

extends RefCounted
## Everything the story remembers. Scenes are atomic: a save is always a quiet moment between them.
const PATH := "user://the_red_island.json"
const TEST_PATH := "user://the_red_island_test.json"
const VERSION := 1
var flags: Dictionary = {}
var journal: Array = []
var phase := "prologue"
var minutes := 1074.0
var zone := "village"
var at := Vector2(712,465)
var enabled := true
var testing := false

func path() -> String:
	return TEST_PATH if testing else PATH

func has(key: String) -> bool:
	return bool(flags.get(key,false))

func count(key: String) -> int:
	return int(flags.get(key,0))

func set_flag(key: String, value: Variant = true) -> void:
	flags[key] = value

func note(id: String) -> bool:
	if id in journal: return false
	journal.append(id)
	return true

func snapshot() -> Dictionary:
	return {"game":"the_red_island","version":VERSION,"phase":phase,"minutes":minutes,"zone":zone,"at":[at.x,at.y],"flags":flags.duplicate(true),"journal":journal.duplicate()}

## Unknown flags and notes are kept or skipped, never a reason to lose somebody's evening.
func apply(data: Dictionary, phases: Array) -> bool:
	if data.get("game")!="the_red_island" or not data.get("phase") is String or not data.phase in phases: return false
	if not data.get("flags") is Dictionary or not data.get("journal") is Array: return false
	if not data.get("zone") is String or not data.zone.is_valid_identifier(): return false
	var spot: Variant = data.get("at")
	if not spot is Array or spot.size()!=2: return false
	for value in spot:
		if not (value is float or value is int) or not is_finite(float(value)): return false
	var time: Variant = data.get("minutes",420.0)
	phase = data.phase
	flags = data.flags.duplicate(true)
	for key: String in flags:
		if flags[key] is float: flags[key] = int(flags[key])
	journal.clear()
	for id in data.journal:
		if id is String and not id in journal: journal.append(id)
	minutes = float(time) if (time is float or time is int) and is_finite(float(time)) else 420.0
	zone = data.zone
	at = Vector2(spot[0],spot[1])
	return true

func write() -> bool:
	if not enabled: return true
	var target := path()
	var file := FileAccess.open(target+".tmp",FileAccess.WRITE)
	if file==null: return false
	file.store_string(JSON.stringify(snapshot()))
	var failed := file.get_error()!=OK
	file.close()
	if failed: return false
	if FileAccess.file_exists(target):
		DirAccess.remove_absolute(target+".bak")
		DirAccess.rename_absolute(target,target+".bak")
	return DirAccess.rename_absolute(target+".tmp",target)==OK

func read(phases: Array) -> bool:
	if not enabled: return false
	for candidate in [path(),path()+".bak"]:
		if not FileAccess.file_exists(candidate): continue
		var parser := JSON.new()
		if parser.parse(FileAccess.get_file_as_string(candidate))!=OK: continue
		if parser.data is Dictionary and apply(parser.data,phases): return true
	return false

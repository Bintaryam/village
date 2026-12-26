extends RefCounted
## What is remembered between sittings. Dreams are never saved half way: you always wake at home.
const PATH := "user://red_island_dreams.json"
const TEST_PATH := "user://red_island_dreams_test.json"
const ITEMS := ["lamp","wet","small","cloth","static","donkey","shadow","perfume","cup","shell","pearl"]
const RARES := {"crowd":40,"tv":60,"double":80,"prints":100,"cushions":150,"guest":300,"shore":500}
var testing := false
var enabled := true
var data: Dictionary = fresh()

static func fresh() -> Dictionary:
	return {"game":"red_island_dreams","items":[],"held":"","nights":0,"visits":{},"seen":[],"rare":[],"stairs":false,"ending":"","tv":false,"bed":["dates_sleep",145,116],"met":0,"sat":false,"ended":0,"caught":false,"quiet":[],"nameless":false,"knows":{}}

func path() -> String:
	return TEST_PATH if testing else PATH

## Keeps only what has the right shape. A damaged file never stops the game.
func apply(found: Variant) -> bool:
	if not found is Dictionary or found.get("game")!="red_island_dreams": return false
	var next := fresh()
	for key: String in next:
		var value: Variant = found.get(key,next[key])
		if next[key] is int and value is float and is_finite(value): next[key] = int(value)
		elif typeof(value)==typeof(next[key]): next[key] = value
	next.items = next.items.filter(func(id): return id in ITEMS)
	if not next.held in next.items: next.held = ""
	var bed: Array = next.bed
	if bed.size()!=3 or not bed[0] is String or not FileAccess.file_exists("res://data/zones/%s.json" % bed[0]) or not (bed[1] is float or bed[1] is int) or not (bed[2] is float or bed[2] is int): next.bed = fresh().bed
	data = next
	return true

func write() -> bool:
	if not enabled: return true
	var target := path()
	var file := FileAccess.open(target+".tmp",FileAccess.WRITE)
	if file==null: return false
	file.store_string(JSON.stringify(data))
	var failed := file.get_error()!=OK
	file.close()
	if failed: return false
	if FileAccess.file_exists(target):
		DirAccess.remove_absolute(target+".bak")
		DirAccess.rename_absolute(target,target+".bak")
	return DirAccess.rename_absolute(target+".tmp",target)==OK

func read() -> bool:
	if not enabled: return false
	# The first visit to the test address starts from the ordinary save, and leaves it alone.
	for candidate in [path(),path()+".bak"]+([PATH] if testing else []):
		if not FileAccess.file_exists(candidate): continue
		var parser := JSON.new()
		if parser.parse(FileAccess.get_file_as_string(candidate))==OK and apply(parser.data): return true
	return false

func erase() -> void:
	# The ending that was reached stays on the title for ever.
	var kept := [data.ending,data.nameless]
	data = fresh()
	data.ending = kept[0]
	data.nameless = kept[1]
	write()

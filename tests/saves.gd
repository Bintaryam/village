extends SceneTree
## Saves must survive damage, strangers and old versions, and never touch somebody else's file.
const STATE := preload("res://scripts/story/state.gd")
const PHASES := preload("res://scripts/story/story.gd").PHASES
const OLD := "user://red_island_autosave.json"
var failures := 0

func check(ok: bool, what: String) -> void:
	if ok: return
	failures += 1
	push_error(what)

func put(path: String, text: String) -> void:
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(text)
	file.close()

func clean() -> void:
	for path in [STATE.PATH,STATE.TEST_PATH]:
		for ending in ["",".bak",".tmp"]: DirAccess.remove_absolute(path+ending)

func _initialize() -> void:
	if OS.get_environment("XDG_DATA_HOME")=="":
		push_error("Set XDG_DATA_HOME to a disposable folder before running this test")
		quit(1)
		return
	clean()
	put(OLD,"an older game")
	var state := STATE.new()
	check(not state.read(PHASES),"No save reads as no save")
	state.phase = "d2_food"
	state.flags = {"cups":3,"alya_line":true}
	state.journal = ["one_man"]
	state.zone = "weaver"
	state.at = Vector2(150,140)
	check(state.write(),"Save writes")
	var other := STATE.new()
	check(other.read(PHASES) and other.phase=="d2_food" and other.count("cups")==3 and other.at==Vector2(150,140),"Save returns what was written")
	check(other.flags.cups is int,"Whole numbers stay whole")
	state.phase = "d2_supper"
	state.write()
	put(STATE.PATH,"{ half a sa")
	check(other.read(PHASES) and other.phase=="d2_food","A torn save falls back to the one before")
	var data := state.snapshot()
	data.flags["from_the_future"] = {"a":1}
	data.journal = ["one_man","never_written",7]
	data["extra"] = true
	put(STATE.PATH,JSON.stringify(data))
	check(other.read(PHASES) and other.phase=="d2_supper" and other.journal.size()==2,"Unknown flags and notes do not lose the save")
	DirAccess.remove_absolute(STATE.PATH+".bak")
	for damage: Dictionary in [{"phase":"d9_moon"},{"game":"other"},{"at":[1]},{"at":["x",2]},{"zone":"../secrets"},{"flags":[]},{"journal":{}}]:
		var bad := data.duplicate(true)
		bad.merge(damage,true)
		put(STATE.PATH,JSON.stringify(bad))
		check(not other.read(PHASES),"Refuses %s" % damage)
	state.testing = true
	state.write()
	check(FileAccess.file_exists(STATE.TEST_PATH),"Test sessions use their own file")
	check(FileAccess.get_file_as_string(OLD)=="an older game","Older saves are left alone")
	clean()
	DirAccess.remove_absolute(OLD)
	if failures==0: print("Save test passed.")
	quit(1 if failures else 0)

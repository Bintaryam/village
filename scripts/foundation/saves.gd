extends RefCounted
## One autosave, three manual slots, separate test storage. Invalid originals are retained.
const LEGACY_DONE := "user://red_island_legacy_done_v4"
var enabled := true
var debug_session := false
var protected_autosave := false
var error := ""

func path(slot: String) -> String:
	return "user://red_island_%s_v4.json" % ("debug" if debug_session else slot)

func read_slot(slot: String) -> Dictionary:
	if not enabled or slot not in ["autosave","1","2","3"]: return {}
	var file := path(slot)
	if not FileAccess.file_exists(file): return {}
	var parser := JSON.new()
	var parsed := parser.parse(FileAccess.get_file_as_string(file))
	var raw = parser.data if parsed==OK else null
	if not raw is Dictionary or raw.get("version")!=4:
		error = "Save is damaged or incompatible; the file was kept."
		if slot=="autosave": protected_autosave = true
		return {}
	return raw

func exists(slot: String) -> bool:
	return enabled and slot in ["autosave","1","2","3"] and FileAccess.file_exists(path(slot))

func write_slot(slot: String, data: Dictionary, confirmed := false) -> bool:
	if slot not in ["autosave","1","2","3"]: return false
	if not enabled: return true
	if slot!="autosave" and debug_session:
		error = "Manual slots are unavailable in a test session."
		return false
	if slot=="autosave" and protected_autosave and not confirmed: return false
	if slot!="autosave" and exists(slot) and not confirmed: return false
	var target := path(slot)
	var file := FileAccess.open(target+".tmp",FileAccess.WRITE)
	if file==null:
		error = "Browser storage is unavailable."
		return false
	file.store_string(JSON.stringify(data))
	if file.get_error()!=OK:
		file.close()
		error = "Save storage is full or unavailable. Previous data was kept."
		return false
	file.close()
	if FileAccess.file_exists(target):
		DirAccess.remove_absolute(target+".bak")
		if DirAccess.rename_absolute(target,target+".bak")!=OK: return false
	if DirAccess.rename_absolute(target+".tmp",target)!=OK:
		if FileAccess.file_exists(target+".bak"): DirAccess.rename_absolute(target+".bak",target)
		error = "The save could not be written. Previous data was kept."
		return false
	if slot=="autosave": protected_autosave = false
	if not debug_session:
		var marker := FileAccess.open(LEGACY_DONE,FileAccess.WRITE)
		if marker: marker.store_string("v4")
	return true

func delete_slot(slot: String) -> void:
	if not enabled or debug_session or slot not in ["autosave","1","2","3"]: return
	DirAccess.remove_absolute(path(slot))
	DirAccess.remove_absolute(path(slot)+".bak")
	if slot=="autosave": protected_autosave = false

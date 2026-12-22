extends RefCounted
## Versioned local state, with chronological authored observations shared by every trigger.
signal discovery_added(entry: Dictionary)
const SAVE_PATH := "user://red_island_v3.json"
var entered: Dictionary = {}
var houses: Dictionary = {}
var events: Dictionary = {}
var conversations: Dictionary = {}
var entries: Array = []
var elapsed := 0.0
var arrival := 0.0
var dispersal := 0.0
var muted := false
var definitions: Dictionary = {}
var storage_enabled := true
var storage_ok := true

func has_discovery(id: String) -> bool:
	for entry: Dictionary in entries:
		if entry.id == id: return true
	return false

func discover(id: String) -> bool:
	if not definitions.has(id) or has_discovery(id): return false
	var entry: Dictionary = definitions[id].duplicate(true)
	entry.id = id
	entry.timestamp = int(Time.get_unix_time_from_system()*1000.0)
	entry.sequence = entries.size()+1
	entries.append(entry)
	discovery_added.emit(entry)
	return true

func allowed(definition: Dictionary) -> bool:
	for key: String in definition.get("requires",[]):
		if not events.get(key,false): return false
	for key: String in definition.get("unless",[]):
		if events.get(key,false): return false
	for key: String in definition.get("requires_discoveries",[]):
		if not has_discovery(key): return false
	for key: String in definition.get("unless_discoveries",[]):
		if has_discovery(key): return false
	return true

func save_game(zone_id: String, at: Vector2) -> void:
	if not storage_enabled: return
	var file := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	storage_ok = file != null
	if file:
		file.store_string(JSON.stringify({"version":3,"entered":entered,"houses":houses,"events":events,"conversations":conversations,"entries":entries,"elapsed":elapsed,"arrival":arrival,"dispersal":dispersal,"muted":muted,"zone":zone_id,"at":[at.x,at.y]}))
		file.close()

func restore() -> Dictionary:
	if not storage_enabled or not FileAccess.file_exists(SAVE_PATH): return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not data is Dictionary or data.get("version") != 3: return {}
	for key in ["entered","houses","events","conversations"]:
		if not data.get(key) is Dictionary: return {}
		for value in data[key].values():
			if not value is bool: return {}
	for key in ["elapsed","arrival","dispersal"]:
		if not (data.get(key) is float or data.get(key) is int): return {}
		if not is_finite(float(data[key])) or data[key] < 0: return {}
	if not data.get("entries") is Array: return {}
	var clean: Array = []
	var seen: Dictionary = {}
	for entry in data.entries:
		if not entry is Dictionary or not definitions.has(str(entry.get("id",""))): return {}
		if seen.has(entry.id): return {}
		if not (entry.get("timestamp") is float or entry.get("timestamp") is int): return {}
		if not is_finite(float(entry.timestamp)) or entry.timestamp < 0: return {}
		if entry.get("sequence") != clean.size()+1: return {}
		var authored: Dictionary = definitions[entry.id].duplicate(true)
		authored.merge({"id":entry.id,"timestamp":entry.timestamp,"sequence":clean.size()+1})
		clean.append(authored)
		seen[entry.id] = true
	var id = data.get("zone")
	var at = data.get("at")
	if not id is String or not id.is_valid_identifier() or not FileAccess.file_exists("res://data/zones/%s.json" % id): return {}
	if not at is Array or at.size() != 2: return {}
	for value in at:
		if not (value is float or value is int) or not is_finite(float(value)): return {}
	entered = data.entered
	houses = data.houses
	events = data.events
	conversations = data.conversations
	entries = clean
	elapsed = float(data.elapsed)
	arrival = float(data.arrival)
	dispersal = float(data.dispersal)
	muted = data.get("muted") == true
	return {"zone":id,"at":Vector2(at[0],at[1])}

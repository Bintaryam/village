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
var clock: RefCounted
var known_names: Dictionary = {}
var environment: Dictionary = {}
var last_sleep_night := -999

func has_discovery(id: String) -> bool:
	for entry: Dictionary in entries:
		if entry.id == id: return true
	return false

func discover(id: String) -> bool:
	if not definitions.has(id) or has_discovery(id): return false
	var entry: Dictionary = definitions[id].duplicate(true)
	entry.id = id
	entry.timestamp = int(clock.minutes*60) if clock!=null else 0
	entry.game_time = clock.stamp().duplicate(true) if clock!=null else null
	if entry.has("named_summary") and known_names.get(entry.get("name_id",""),false): entry.summary = entry.named_summary
	entry.sequence = entries.size()+1
	entries.append(entry)
	discovery_added.emit(entry)
	return true

func knows(ids: Array) -> bool:
	for id in ids:
		if not has_discovery(id): return false
	return true

func mirror_ready() -> bool:
	return knows(["deck_dream","crew_room","salem_cord_reply"])

func allowed(definition: Dictionary) -> bool:
	for key: String in definition.get("requires_talk",[]):
		if not conversations.get(key,false): return false
	for key: String in definition.get("unless_talk",[]):
		if conversations.get(key,false): return false
	for key: String in definition.get("requires",[]):
		if not events.get(key,false): return false
	for key: String in definition.get("unless",[]):
		if events.get(key,false): return false
	for key: String in definition.get("requires_discoveries",[]):
		if not has_discovery(key): return false
	for key: String in definition.get("unless_discoveries",[]):
		if has_discovery(key): return false
	return true

func snapshot(zone_id: String, at: Vector2) -> Dictionary:
	return {"narrative":13,"version":4,"entered":entered.duplicate(),"houses":houses.duplicate(),"events":events.duplicate(),"conversations":conversations.duplicate(),"entries":entries.duplicate(true),"elapsed":elapsed,"arrival":arrival,"dispersal":dispersal,"muted":muted,"zone":zone_id,"at":[at.x,at.y],"known_names":known_names.duplicate(),"environment":environment.duplicate(true),"last_sleep_night":last_sleep_night}

func restore() -> Dictionary:
	if not storage_enabled or not FileAccess.file_exists(SAVE_PATH): return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(SAVE_PATH))!=OK: return {}
	var data = parser.data
	return load_snapshot(data) if data is Dictionary else {}

func load_snapshot(data: Dictionary) -> Dictionary:
	if data.get("version")!=3 and data.get("version")!=4: return {}
	for key in ["entered","houses","events","conversations"]:
		if not data.get(key) is Dictionary: return {}
		for value in data[key].values():
			if not value is bool: return {}
	for key in ["elapsed","arrival","dispersal"]:
		if not (data.get(key) is float or data.get(key) is int): return {}
		if not is_finite(float(data[key])) or data[key] < 0: return {}
	if not data.get("entries") is Array: return {}
	var legacy: bool = data.get("narrative",0) < 13
	var clean: Array = []
	var ordinal := 0
	var seen: Dictionary = {}
	for entry in data.entries:
		ordinal += 1
		if not entry is Dictionary or not entry.has("id"): return {}
		if legacy and entry.id in RETIRED: continue
		if not definitions.has(str(entry.id)): return {}
		if seen.has(entry.id): return {}
		if not (entry.get("timestamp") is float or entry.get("timestamp") is int): return {}
		if not is_finite(float(entry.timestamp)) or entry.timestamp < 0: return {}
		if entry.get("sequence") != ordinal: return {}
		var authored: Dictionary = definitions[entry.id].duplicate(true)
		authored.merge({"id":entry.id,"timestamp":entry.timestamp,"sequence":clean.size()+1})
		var stamp = entry.get("game_time")
		if stamp!=null:
			if not stamp is Dictionary: return {}
			for key in ["day","hour","minute"]:
				if not (stamp.get(key) is int or stamp.get(key) is float) or stamp[key]!=int(stamp[key]) or stamp[key]<0: return {}
			if stamp.hour>23 or stamp.minute>59 or not stamp.get("period") is String: return {}
		authored.game_time = null if stamp==null else {"day":int(stamp.day),"hour":int(stamp.hour),"minute":int(stamp.minute),"period":stamp.period}
		if entry.get("summary")==authored.get("named_summary",""):
			authored.summary = entry.summary
		elif entry.id == "returned_sailor" and str(entry.get("summary","")).begins_with("Rashid has returned"):
			authored.summary = authored.named_summary
		clean.append(authored)
		seen[entry.id] = true
	var id = data.get("zone")
	var at = data.get("at")
	if not id is String or not id.is_valid_identifier() or id == "endless_sea": return {}
	if not FileAccess.file_exists(preload("res://scripts/world/world.gd").zone_path(id)): return {}
	if not at is Array or at.size() != 2: return {}
	for value in at:
		if not (value is float or value is int) or not is_finite(float(value)): return {}
	var names = data.get("known_names",{})
	if not names is Dictionary or not data.get("environment",{}) is Dictionary: return {}
	for value in names.values():
		if not value is bool: return {}
	var last = data.get("last_sleep_night",-999)
	if not (last is int or last is float) or last!=int(last): return {}
	known_names = names.duplicate()
	environment = data.get("environment",{}).duplicate(true)
	last_sleep_night = int(last)
	entered = data.entered
	houses = data.houses
	events = data.events
	conversations = data.conversations
	entries = clean
	elapsed = float(data.elapsed)
	arrival = float(data.arrival)
	dispersal = float(data.dispersal)
	muted = data.get("muted") == true
	if legacy:
		# Keep earned objects, times and unaffected memories. Replay changed testimony.
		for key in ["crew_context","rescue","reckoning","pearl_purpose","merchant_clue","identify_pearl","sailor_awake","sailor_dream","sailor_salem","sea_context","rashed_pearl","salem_expedition","salem_diving_cord","hamad_greeting"]:
			conversations.erase(key)
		for key in ["finale_agreed","final_sea_entered","pearl_handoff","pearl_spent","game_completed","transformation_completed","pearl_identified"]:
			events.erase(key)
		if id in ["final_sea","dwelling","dhow"]: return {"zone":"village","at":Vector2(509,510)}
	return {"zone":id,"at":Vector2(at[0],at[1])}

const RETIRED := ["salem_account","salem_cord_reply","deck_dream","crew_room","deck_visit","crew_goods","deck_tools","deck_detail","signal_reply","rescue_account","dwelling_visit","two_places","rashed_mark","reef_coral","confession","pearl_lead","merchant_clue","shell_cache","pearl_identified","rashed_informed","dock_agreement","final_sea_visit","final_juma","final_bilal","final_majid","final_context","final_choice","last_shore"]

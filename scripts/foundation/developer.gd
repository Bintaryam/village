extends RefCounted
## Checkpoints are data, not teleports. Normal saves are never used by test sessions.
const CHAPTERS := ["Rest","Attachment","Permission","Excavation","Mirror locked","Mirror","Sleeping mats","Diving equipment","Empty deck","Last fragment","Salem doubt","Dwelling","Alya memories","Obaid account","Perfume night","Midday pen","Tawi and falcon","Aisha and dates","Dukhoon at home","Maritime song","Donkey feeding"]
const ENDINGS := ["Box locked","Box unlocked","Pearl acquired","Dock ready","Final sea","Follower","Theft","Release","Transformation","Dock collapse","Trapped swimmer","Boat one","Boat two","Boat three","Last image","Title","Credits"]
var app: Node2D
var normal_snapshot: Dictionary = {}
var active := false
var normal_protected := false

func enabled() -> bool:
	return ProjectSettings.get_setting("red_island/development_tools",false) and not OS.has_feature("production")

func begin() -> void:
	if not enabled() or app.story.world.zone_id == "endless_sea": return
	if active: return
	normal_snapshot = app.capture().duplicate(true)
	normal_protected = app.saves.protected_autosave
	app.saves.protected_autosave = false
	active = true
	app.saves.debug_session = true

func exit_session() -> void:
	if not active: return
	active = false
	app._save_pending = false
	app.story.investigations.rest_override = 0.0
	app.saves.debug_session = false
	app.saves.protected_autosave = normal_protected
	app.apply_snapshot(normal_snapshot)
	normal_snapshot.clear()

func preset(definition: Dictionary) -> void:
	if not enabled(): return
	begin()
	if not active: return
	var fresh: RefCounted = app.story.STATE.new()
	var data: Dictionary = fresh.snapshot(definition.get("zone",app.config.home_room),Vector2(191,137))
	for key in ["events","conversations","houses","entered","arrival","dispersal","elapsed","known_names","at"]:
		if definition.has(key): data[key] = definition[key].duplicate(true) if definition[key] is Dictionary or definition[key] is Array else definition[key]
	data.clock_minutes = definition.get("minutes",420)
	data.clock_frozen = false
	data.storage = {}
	app.apply_snapshot(data)
	for observation: Dictionary in definition.get("discoveries",[]):
		app.clock.minutes = observation.minutes
		app.story.state.discover(observation.id)
	app.clock.minutes = definition.get("minutes",420)
	app.story.save_checkpoint()

func chapter(label: String) -> void:
	if not active or (label not in CHAPTERS and label not in ENDINGS): return
	preset(app.config.checkpoints[4])
	var state: RefCounted = app.story.state
	var zone := "village"
	var at := Vector2(662,576)
	var memories := []
	state.environment.keeper_walk = 1.0
	state.environment.sailor_walk = 1.0
	state.events.rashed_awake = label!="Rest"
	if label=="Rest": app.story.investigations.begin_rest()
	if label in ["Rest","Attachment"]:
		zone = "fisher"
		at = Vector2(109,149)
	elif label=="Permission":
		zone = "weaver"
		at = Vector2(209,145)
		memories = ["aisha_shovel"]
	elif label in ["Tawi and falcon","Aisha and dates","Dukhoon at home","Maritime song","Donkey feeding"]:
		match label:
			"Tawi and falcon": at = Vector2(411,389)
			"Aisha and dates":
				zone = "weaver"
				at = Vector2(155,150)
			"Dukhoon at home":
				zone = "pearl_family"
				at = Vector2(235,127)
			"Maritime song":
				at = Vector2(662,576)
				memories = ["salem_account"]
			"Donkey feeding": at = Vector2(212,412)
	elif label=="Midday pen":
		at = Vector2(220,412)
		app.clock.set_hour(12)
	elif label=="Mirror locked":
		zone = "fisher_store"
		at = Vector2(188,94)
	elif label=="Box locked":
		zone = "merchant_store"
		at = Vector2(204,107)
	else:
		state.environment.shovel = true
		memories = ["aisha_shovel","borrowed_shovel"]
		if label in ["Alya memories","Obaid account","Perfume night"]:
			state.environment.alya_savings = true
			state.events.alya_savings_returned = true
			memories.append_array(["waiting_return","three_stones","alya_savings","savings_returned"])
			at = Vector2(650,612)
			if label!="Alya memories": memories.append("alya_animals")
			if label=="Obaid account": at = Vector2(204,415)
			if label=="Perfume night":
				memories.append("night_path")
				app.clock.set_hour(21)
		elif label=="Excavation": at = Vector2(304,565)
		else:
			state.environment.sailor_bundle = true
			state.environment.living_coral = true
			memories.append_array(["mentor","knot","deck_dream","float_story","salem_account","crew_work","warning","sailor_bundle","salem_cord_reply","living_coral","missing_crew","crew_room"])
			zone = "fisher_store"
			at = Vector2(188,94)
			if label!="Mirror":
				zone = "dhow"
				memories.append("deck_visit")
				at = Vector2(112,122)
				if label!="Sleeping mats":
					memories.append("crew_goods")
					at = Vector2(234,96)
				if label not in ["Sleeping mats","Diving equipment"]:
					memories.append("deck_tools")
					at = Vector2(161,106)
				if label in ["Last fragment","Salem doubt","Dwelling"] or label in ENDINGS:
					memories.append("deck_detail")
					at = Vector2(195,144)
				if label in ["Salem doubt","Dwelling"] or label in ENDINGS:
					memories.append("turned")
					at = Vector2(662,576)
					zone = "village"
				if label=="Dwelling" or label in ENDINGS:
					memories.append_array(["doubt","rescue_account","dwelling_visit"])
					zone = "dwelling"
					at = Vector2(192,136)
			if label in ENDINGS:
				memories.append_array(["two_places","rashed_mark","reef_coral","pearl_rule","confession","merchant_clue"])
				zone = "merchant_store"
				at = Vector2(204,107)
				if label!="Box unlocked":
					state.environment.pearl_cache = true
					memories.append_array(["shell_cache","pearl_found"])
					zone = "village"
					at = Vector2(716,465)
				var beat := ENDINGS.find(label)-4
				if beat>=0:
					state.events.final_sea_entered = true
					memories.append("final_sea_visit")
					zone = "final_sea"
					at = Vector2(119,160)
					if beat>0:
						memories.append("final_juma")
						state.environment.last_beat = beat
						for i in range(1,beat+1): state.events[app.story.finale.FLAGS[i]] = true
						if beat>=3: memories.append("lost_light")
	for id in memories: state.discover(id)
	for key in app.story.content.dialogues:
		var rewards: Array = app.story.content.dialogues[key].get("discoveries",[])
		if rewards.size() and state.knows(rewards): state.conversations[key] = true
	app.story.install_checkpoint({"zone":zone,"at":at})
	app.story.save_checkpoint()

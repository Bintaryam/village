extends RefCounted
## Checkpoints are data, not teleports. Normal saves are never used by test sessions.
const ENDINGS := ["Unopened cache","Early pearl","Identified pearl","Rashed informed","Dock ready","Final sea","After release","Transformation","Completed game"]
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
	if not active: return
	preset(app.config.checkpoints[4])
	if label in ENDINGS:
		ending_checkpoint(label)
		return
	var state: RefCounted = app.story.state
	var zone := "village"
	var at := Vector2(662,607)
	var memories := []
	state.environment.keeper_walk = 1.0
	state.environment.sailor_walk = 1.0
	state.events.rashed_awake = true
	if label in ["Alya memories","Obaid account","Jasmine night","Midday pen"]:
		at = Vector2(220,412)
		app.clock.set_hour(12)
		if label != "Midday pen":
			state.environment.shovel = true
			state.environment.alya_savings = true
			state.events.alya_savings_returned = true
			memories = ["borrowed_shovel","three_stones","alya_savings","savings_returned"]
			if label != "Alya memories": memories.append("alya_animals")
			if label != "Obaid account": at = Vector2(650,612)
			if label == "Jasmine night":
				memories.append("night_path")
				app.clock.set_hour(21)
	else:
		state.environment.shovel = true
		state.environment.sailor_bundle = true
		state.conversations.sailor_awake = true
		state.conversations.sailor_salem = true
		memories = ["borrowed_shovel","sailor_bundle","salem_account","salem_cord_reply","deck_dream"]
		if label != "Crew context": memories.append("crew_room")
		if label == "Mirror":
			zone = "fisher_store"
			at = Vector2(188,94)
		elif label != "Crew context":
			zone = "dhow"
			at = Vector2(178,127)
			memories.append_array(["deck_visit","deck_detail","crew_goods"])
			if label != "Dhow signal": memories.append("signal_reply")
			if label in ["Confrontation","Revelations","Pearl lead"]:
				zone = "fisher"
				at = Vector2(109,149)
			if label in ["Dwelling","Revelations","Pearl lead"]:
				memories.append("rescue_account")
				at = Vector2(294,117) if zone=="dhow" else at
			if label in ["Revelations","Pearl lead"]:
				memories.append_array(["dwelling_visit","two_places","rashed_mark","reef_coral"])
			if label == "Pearl lead": memories.append_array(["confession","pearl_lead"])
	for id in memories: state.discover(id)
	for key in app.story.content.dialogues:
		var entries: Array = app.story.content.dialogues[key].get("discoveries",[])
		if entries.size() and entries[-1] in memories: state.conversations[key] = true
	app.story.world._install_zone(app.story.world._read_zone(zone),at)
	app.story.save_checkpoint()

func ending_checkpoint(label: String) -> void:
	var state: RefCounted = app.story.state
	var index := ENDINGS.find(label)
	var zone := "merchant"
	var at := Vector2(265,135)
	var memories := ["borrowed_shovel"]
	state.environment.shovel = true
	state.environment.sailor_walk = 1.0
	state.events.rashed_awake = true
	if index != 1:
		memories.append_array(["salem_account","salem_cord_reply","deck_dream","crew_room","deck_visit","deck_detail","crew_goods","signal_reply","rescue_account","dwelling_visit","two_places","rashed_mark","reef_coral","confession","pearl_lead","merchant_clue","shell_cache"])
	if index >= 1:
		state.environment.pearl_cache = true
		memories.append("pearl_found")
	if index >= 2:
		state.events.pearl_shown_salem = true
		state.events.pearl_identified = true
		memories.append("pearl_identified")
		zone = "fisher"
		at = Vector2(109,149)
	if index >= 3:
		state.events.pearl_shown_rashed = true
		memories.append("rashed_informed")
	if index >= 4:
		state.events.finale_agreed = true
		memories.append("dock_agreement")
		zone = "village"
		at = Vector2(704,465)
	if index >= 5:
		state.events.final_sea_entered = true
		memories.append("final_sea_visit")
		if index <= 6:
			zone = "final_sea"
			at = Vector2(119,160)
	if index >= 6:
		state.events.pearl_handoff = true
		state.events.pearl_spent = true
		memories.append_array(["final_juma","final_bilal","final_majid","final_context","final_choice"])
	if index == 8:
		state.events.transformation_completed = true
		state.events.game_completed = true
		memories.append("last_shore")
	for id: String in memories: state.discover(id)
	for key in app.story.content.dialogues:
		var entries: Array = app.story.content.dialogues[key].get("discoveries",[])
		if not entries.is_empty() and entries[-1] in memories: state.conversations[key] = true
	app.story.world._install_zone(app.story.world._read_zone(zone),at)
	app.story.save_checkpoint()

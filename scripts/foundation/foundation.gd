extends Node2D
const CLOCK := preload("res://scripts/foundation/clock.gd")
const STORAGE := preload("res://scripts/foundation/storage.gd")
const SAVES := preload("res://scripts/foundation/saves.gd")
const SLEEP := preload("res://scripts/foundation/sleep.gd")
const LIGHT := preload("res://scripts/foundation/atmosphere.gd")
const PANEL := preload("res://scripts/ui/list_panel.gd")
const DEVELOPER := preload("res://scripts/foundation/developer.gd")
const PREFERENCES := preload("res://scripts/foundation/preferences.gd")
var settings := PREFERENCES.new()
var story: Node2D
var config: Dictionary
var clock: RefCounted
var storage: RefCounted
var saves: RefCounted
var sleep: RefCounted
var developer: RefCounted
var panel: Control
var lighting: Node2D
var focused := true
var _was_hidden := false
var _save_pending := false
var _checkpoint_elapsed := 0.0
var _storage_notice_shown := false
var _confirm_action := ""
var _gesture_count := 0
var _gesture_time := 0.0
var _chest: Sprite2D

func setup(owner_story: Node2D) -> void:
	story = owner_story
	config = JSON.parse_string(FileAccess.get_file_as_string("res://data/story/foundation.json"))
	clock = CLOCK.new()
	clock.config = config
	storage = STORAGE.new()
	storage.definitions = config.items
	saves = SAVES.new()
	saves.enabled = story.state.storage_enabled
	if saves.enabled: settings.load_settings()
	apply_settings()
	storage.changed.connect(autosave)
	sleep = SLEEP.new()
	sleep.config = config
	developer = DEVELOPER.new()
	developer.app = self
	story.state.clock = clock
	panel = Control.new()
	panel.set_script(PANEL)
	story.world.get_node("HUD").add_child(panel)
	panel.chosen.connect(command)
	panel.dismissed.connect(close_panel)
	story.ui.menu_requested.connect(pause_menu)
	story.ui.clock = clock
	story.ui.version = ProjectSettings.get_setting("application/config/version","")
	if OS.has_feature("web") and developer.enabled(): story.ui.build_id = str(JavaScriptBridge.eval("document.querySelector('meta[name=red-island-build]')?.content || ''"))
	lighting = Node2D.new()
	lighting.set_script(LIGHT)
	lighting.clock = clock
	lighting.world = story.world
	add_child(lighting)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("document.addEventListener('visibilitychange',()=>{window.redIslandHidden=document.hidden;});window.redIslandHidden=document.hidden;")

func location(id: String) -> String:
	return config.locations.get(id,id.replace("_"," ").capitalize())

func capture() -> Dictionary:
	var data: Dictionary = story.state.snapshot(story.world.zone_id,story.world.player.position)
	data.clock_minutes = clock.minutes
	data.clock_frozen = clock.frozen
	data.storage = storage.quantities.duplicate()
	data.location = location(story.world.zone_id)
	data.game_time = clock.stamp()
	return data

func apply_snapshot(data: Dictionary) -> bool:
	if not (data.get("clock_minutes",420) is int or data.get("clock_minutes",420) is float): return false
	var minutes := float(data.get("clock_minutes",420))
	if not is_finite(minutes) or minutes<0 or minutes>144000000: return false
	if not data.get("storage",{}) is Dictionary or not storage.valid(data.get("storage",{})): return false
	var checkpoint: Dictionary = story.state.load_snapshot(data)
	if checkpoint.is_empty(): return false
	clock.minutes = minutes
	clock.frozen = data.get("clock_frozen",false)==true
	storage.quantities = data.get("storage",{}).duplicate()
	story.state.houses.erase(config.home)
	story.state.entered.erase(config.home)
	story.install_checkpoint(checkpoint)
	return true

func restore() -> bool:
	var data: Dictionary = saves.read_slot("autosave")
	if not data.is_empty():
		if apply_snapshot(data):
			migrate_audio_preference(data)
			return true
		saves.protected_autosave = true
		saves.error = "Autosave is invalid. The original has been kept."
		return false
	if saves.exists("autosave"): return false
	var newest: Dictionary = {}
	var latest := -1
	for slot in ["1","2","3"]:
		var candidate: Dictionary = saves.read_slot(slot)
		var modified := int(FileAccess.get_modified_time(saves.path(slot))) if not candidate.is_empty() else 0
		if not candidate.is_empty() and modified > latest:
			newest = candidate
			latest = modified
	if not newest.is_empty() and apply_snapshot(newest):
		migrate_audio_preference(newest)
		autosave()
		return true
	# Legacy journal: preserve original file and never fabricate historical in-game times.
	if story.state.storage_enabled and not FileAccess.file_exists(saves.LEGACY_DONE) and FileAccess.file_exists(story.STATE.SAVE_PATH):
		var parser := JSON.new()
		var parsed := parser.parse(FileAccess.get_file_as_string(story.STATE.SAVE_PATH))
		var legacy = parser.data if parsed==OK else null
		if legacy is Dictionary and apply_snapshot(legacy):
			migrate_audio_preference(legacy)
			story.ui.notify("Previous journal restored. Older observation times are unknown.")
			return true
	return false

func migrate_audio_preference(data: Dictionary) -> void:
	if not settings.loaded and data.get("muted",false) == true:
		change_setting("muted",true)

func stable() -> bool:
	return is_instance_valid(story.world.player) and not story.world._transitioning and story.world.zone_id != "endless_sea" and story.ui.mode in ["","panel","notebook","storage"] and not (story.event.started() and not story.event.completed() and story.state.arrival < float(story.content.event.arrival_seconds))

func save_at(zone_id: String, at: Vector2) -> void:
	var data := capture()
	data.zone = zone_id
	data.at = [at.x, at.y]
	if not saves.write_slot("autosave", data):
		story.ui.notify(saves.error if saves.error != "" else "The previous autosave has been kept.")
	elif saves.enabled and OS.has_feature("web") and not OS.is_userfs_persistent() and not _storage_notice_shown:
		_storage_notice_shown = true
		story.ui.notify("This browser can only keep progress for this session.")

func autosave() -> void:
	if not stable():
		_save_pending = true
		return
	_save_pending = false
	_checkpoint_elapsed = 0.0
	save_at(story.world.zone_id, story.world.player.position)

func apply_settings() -> void:
	story.audio.settings = settings.values
	story.audio.muted = settings.values.muted
	story.ui.typewriter = settings.values.typewriter

func change_setting(key: String, value: Variant) -> void:
	settings.values[key] = value
	apply_settings()
	if saves.enabled and settings.save_settings() != OK:
		story.ui.notify("Settings could not be saved on this device.")

func _process(delta: float) -> void:
	if not is_instance_valid(story) or not is_instance_valid(story.world.player): return
	var hidden := bool(JavaScriptBridge.eval("document.hidden")) if OS.has_feature("web") else false
	var active: bool = delta<.5 and focused and not hidden and not _was_hidden and story.ui.mode=="" and not story.world._transitioning
	_was_hidden = hidden
	var previous_minutes: float = clock.minutes
	clock.tick(minf(delta,.1),active and story.world.zone_id not in ["endless_sea","final_sea"])
	story.investigations.advance_rest(clock.minutes - previous_minutes)
	if active and story.world.zone_id != "endless_sea":
		_checkpoint_elapsed += delta
		if _checkpoint_elapsed >= 30.0 and stable(): autosave()
	story.ui.testing = developer.active
	if _save_pending and stable() and story.ui.mode=="": autosave()
	if _chest!=null and is_instance_valid(_chest):
		_chest.texture = load("res://assets/home/mandoos_open.png" if story.ui.mode=="storage" else "res://assets/home/mandoos_closed.png")
		_chest.offset.y = -_chest.texture.get_height()*.5
	_gesture_time = maxf(0,_gesture_time-delta)
	if _gesture_time==0: _gesture_count = 0

func on_zone() -> void:
	_chest = null
	if story.world.zone_id==config.home_room:
		_chest = Sprite2D.new()
		_chest.position = Vector2(256,77)
		_chest.offset.y = -12
		_chest.texture = load("res://assets/home/mandoos_closed.png")
		story.world.zone.get_node("Foreground").add_child(_chest)
		story._points.mandoos = {"id":"mandoos","at":[244,90],"label":"My Mandoos","text":""}
		story._points.bed = {"id":"bed","at":[145,106],"label":"My sleeping mat","text":""}

func prepare(data: Dictionary) -> Dictionary:
	if data.id not in [config.home_room,"village"]: return data
	var result := data.duplicate(true)
	if data.id==config.home_room:
		var kept: Array = []
		for prop: Dictionary in result.props:
			if not (str(prop.texture).ends_with("/chest.png") and prop.at[0]>240): kept.append(prop)
		result.props = kept
	else:
		result.props.append({"texture":"res://assets/home/home_mat.png","at":[335,207]})
	return result

var at_start := false
var can_continue := false

func open_start_menu(restored: bool) -> void:
	at_start = true
	can_continue = restored
	start_menu()

func start_menu() -> void:
	var rows: Array = []
	if can_continue:
		rows.append(row("resume","Continue",location(story.world.zone_id)+"  ·  "+clock.format_stamp(clock.stamp())))
	rows.append(row("new_game","New Game","Begin in the village"))
	rows.append(row("settings","Settings","Audio and dialogue"))
	if saves.error != "": rows.append(row("",saves.error,"",true))
	open_panel("Red Island",rows)
	panel.show_title()

func leave_start() -> void:
	at_start = false
	if story.state.entries.is_empty(): story.ui.notify("Walk with the pad / WASD. Inspect with diamond / E.")
	close_panel()

func open_panel(title: String, rows: Array, mode := "panel") -> void:
	story.ui.mode = mode
	story.ui.book.visible = false
	story._lock(true)
	panel.show_list(title,rows)

func close_panel() -> void:
	if at_start:
		start_menu()
		return
	if story.finale.stage==12 and story.state.events.get("game_completed",false) and not developer.active:
		show_credits()
		return
	panel.visible = false
	story.ui.close()

func row(id: String, label: String, detail := "", disabled := false) -> Dictionary:
	return {"id":id,"label":label,"detail":detail,"disabled":disabled}

func pause_menu() -> void:
	if story.world._transitioning: return
	var rows := [row("resume","Resume"), row("settings","Settings","Audio and dialogue"), row("restart","Restart Game","Reset testing only" if developer.active else "Start a new playthrough",story.world.zone_id == "endless_sea")]
	if developer.enabled() and story.world.zone_id != "endless_sea":
		rows.append(row("dev","Developer tools","Testing session" if developer.active else "Separate from normal saves"))
	if story.state.events.get("game_completed",false): rows.append(row("credits","Replay credits"))
	open_panel("Red Island | "+story.ui.version,rows)

func show_credits() -> void:
	open_panel("Red Island  |  The Last Pearl",[
		row("","Creative direction","Bintaryam",true),
		row("","Inspired by the Emirates’ pearling heritage","Godot Engine",true),
		row("restart","Restart Game"),row("dev:exit","Exit testing") if developer.active else row("","", "",true)])

func settings_menu() -> void:
	var rows: Array = []
	var labels := {"music":"Music", "ambience":"Ambience", "effects":"Sound Effects"}
	for key: String in labels:
		rows.append(row("volume:"+key, labels[key], "%d%%" % roundi(float(settings.values[key])*100)))
	rows.append(row("typewriter","Typewriter: "+("On" if settings.values.typewriter else "Off")))
	rows.append(row("sound","All audio: "+("Muted" if settings.values.muted else "On")))
	rows.append(row("pause","Back"))
	open_panel("Settings",rows)

func confirm(id: String, text: String) -> void:
	_confirm_action = id
	open_panel(text,[row("confirm","Confirm"),row("cancel","Cancel")])

func command(id: String) -> void:
	if id=="confirm":
		var action := _confirm_action
		_confirm_action = ""
		execute(action)
	elif id=="cancel":
		if _confirm_action in ["final_crossing"]:
			_confirm_action = ""
			close_panel()
		elif at_start: start_menu()
		elif story.finale.stage==12: show_credits()
		else: pause_menu()
	elif id=="new_game" and (can_continue or saves.protected_autosave): confirm("new_game","Replace this playthrough?")
	elif id=="restart": confirm(id,"Restart and reset this playthrough?")
	elif id=="sleep": confirm("sleep_now","Rest until you wake?")
	else: execute(id)

func execute(id: String) -> void:
	if id.begins_with("topic:"):
		close_panel()
		story.start_dialogue(id.trim_prefix("topic:"))
	elif id=="final_crossing":
		close_panel()
		story.finale.enter()
	elif id=="credits": show_credits()
	elif id=="resume":
		if at_start: leave_start()
		else: close_panel()
	elif id=="pause":
		if at_start: start_menu()
		else: pause_menu()
	elif id=="new_game":
		if can_continue or saves.protected_autosave:
			at_start = false
			execute("restart")
			story.ui.notify("Walk with the pad / WASD. Inspect with diamond / E.")
		else:
			leave_start()
			autosave()
	elif id=="settings": settings_menu()
	elif id=="sound":
		story._toggle_sound()
		settings_menu()
	elif id=="typewriter":
		change_setting("typewriter", not settings.values.typewriter)
		settings_menu()
	elif id.begins_with("volume:"):
		var key := id.get_slice(":",1)
		var rows: Array = []
		for level in [0,25,50,75,100]:
			rows.append(row("level:%s:%d" % [key,level],"%d%%" % level))
		open_panel("Volume",rows)
	elif id.begins_with("level:"):
		change_setting(id.get_slice(":",1),float(id.get_slice(":",2))/100)
		settings_menu()
	elif id=="restart":
		if developer.active:
			developer.preset(config.checkpoints[0])
		else:
			var fresh: RefCounted = story.STATE.new()
			var data: Dictionary = fresh.snapshot(config.home_room,Vector2(191,137))
			data.clock_minutes = 420
			apply_snapshot(data)
			saves.protected_autosave = false
		close_panel()
		autosave()
	elif id=="mandoos":
		story.play("wood")
		var rows: Array = []
		for key: String in storage.quantities:
			var item: Dictionary = storage.definitions[key]
			var item_row := row("item:"+key,"%s x%d" % [item.name,storage.quantities[key]],item.description)
			item_row.icon = item.icon
			rows.append(item_row)
		if rows.is_empty(): rows.append(row("","Empty","A place for things worth keeping.",true))
		open_panel("My Mandoos",rows,"storage")
	elif id.begins_with("item:"):
		var item: Dictionary = storage.definitions[id.trim_prefix("item:")]
		open_panel(item.name,[row("mandoos","Back to storage",item.description)],"storage")
	elif id=="bed":
		if not clock.is_night(): story.ui.notify("I'm not tired yet.")
		elif not sleep.allowed(clock,story.state.last_sleep_night): story.ui.notify("I've already rested this night.")
		else: command("sleep")
	elif id=="sleep_now": perform_sleep()
	elif id=="dev": dev_menu()
	elif id.begins_with("dev:"): dev_command(id.trim_prefix("dev:"))

func perform_sleep() -> void:
	if not sleep.allowed(clock,story.state.last_sleep_night) or story.world._transitioning: return
	var night: int = clock.night_id()
	var hours: int = sleep.duration()
	story.world._transitioning = true
	close_panel()
	story.world.player.movement_enabled = false
	await story.world._fade_to(1,.5).finished
	clock.minutes += hours*60
	story.investigations.advance_rest(hours*60)
	story.state.last_sleep_night = night
	await story.world._fade_to(0,.7).finished
	story.world._transitioning = false
	story.world.player.movement_enabled = story.ui.mode==""
	story.ui.notify("I didn't sleep particularly well." if hours==3 else "The house is quiet as I wake.")
	autosave()

func dev_menu() -> void:
	if not developer.enabled(): return
	if not developer.active:
		open_panel("Developer testing",[row("dev:enter","Enter test session","Normal saves remain untouched"),row("resume","Return to game")])
	else:
		open_panel("Testing | separate save",[row("dev:checkpoints","Story checkpoints"),row("dev:time","Time controls"),row("dev:travel","Travel"),row("dev:investigate","Investigations and audio"),row("dev:clear","Clear test notebook"),row("dev:retrigger","Retrigger gathering"),row("dev:summary","Inspect test state"),row("dev:reset","Reset test playthrough"),row("dev:exit","Exit testing","Return to your normal game")])

func dev_command(id: String) -> void:
	if not developer.enabled(): return
	if id=="enter":
		developer.begin()
		dev_menu()
	elif id=="exit":
		developer.exit_session()
		close_panel()
	elif not developer.active: return
	elif id=="checkpoints":
		var rows: Array = []
		for point: Dictionary in config.checkpoints: rows.append(row("dev:preset:"+point.id,point.name))
		for label in DEVELOPER.CHAPTERS:
			rows.append(row("dev:chapter:"+label,label))
		rows.append(row("dev:ending","Finale checkpoints"))
		open_panel("Test checkpoint",rows)
	elif id=="ending":
		var rows: Array = []
		for label: String in DEVELOPER.ENDINGS:
			rows.append(row("dev:chapter:"+label,label))
		open_panel("Finale checkpoints",rows)
	elif id.begins_with("chapter:"):
		close_panel()
		developer.chapter(id.trim_prefix("chapter:"))
	elif id.begins_with("preset:"):
		for point: Dictionary in config.checkpoints:
			if point.id==id.trim_prefix("preset:"): developer.preset(point)
		close_panel()
	elif id in ["reset","retrigger"]:
		developer.preset(config.checkpoints[0 if id=="reset" else 2])
		close_panel()
	elif id=="time":
		var rows: Array = []
		for entry: Dictionary in config.periods: rows.append(row("dev:hour:"+str(int(entry.hour)),entry.id))
		rows.append_array([row("dev:+hour","Advance one hour"),row("dev:+day","Advance one day"),row("dev:freeze","Resume clock" if clock.frozen else "Freeze clock"),row("dev:sleep","Reset sleep eligibility")])
		open_panel("Test clock",rows)
	elif id.begins_with("hour:"):
		clock.set_hour(float(id.get_slice(":",1)))
		close_panel()
	elif id in ["+hour","+day","freeze","sleep"]:
		if id in ["+hour","+day"]:
			var jump := 60 if id=="+hour" else 1440
			clock.minutes += jump
			story.investigations.advance_rest(jump)
		if id=="freeze": clock.frozen = not clock.frozen
		if id=="sleep": story.state.last_sleep_night = -999
		dev_command("time")
	elif id=="travel":
		open_panel("Test travel",[row("dev:go:"+config.home_room,"My home / safe spawn"),row("dev:go:shore","Shoreline"),row("dev:go:well","Well square"),row("dev:go:merchant","Merchant courtyard"),row("dev:go:weaver","Weaver courtyard"),row("dev:go:fisher","Fisher courtyard")])
	elif id.begins_with("go:"):
		var target := id.trim_prefix("go:")
		story.world.open_zone("village" if target in ["shore","well"] else target,"well_square" if target=="well" else ("arrival" if target=="shore" else "view"))
		if target=="shore": story.world.move_player_to(Vector2(654,608))
		close_panel()
	elif id=="clear":
		story.state.entries.clear()
		story.ui.entries = story.state.entries
		dev_menu()
	elif id=="investigate" or id.begins_with("branch:"):
		branch_tools(id.trim_prefix("branch:"))
	elif id=="summary":
		var rows := [row("dev","Back"),row("","Ending beat "+str(story.finale.stage),"Pearl held: "+str(story.finale.has_pearl()),true)]
		for actor in story.investigations.TOPICS:
			for topic in story.investigations.topics(actor): rows.append(row("",story.person_name(actor),topic,true))
		for key in story.state.events: rows.append(row("",key,str(story.state.events[key]),true))
		for key in story.state.conversations: rows.append(row("",key,"Spoken",true))
		open_panel("Knowledge and topics",rows)

func branch_tools(id: String) -> void:
	var branch: Node2D = story.investigations
	if id=="investigate":
		open_panel("Investigation testing",[
			row("dev:branch:populated","Populated village"), row("dev:branch:home","Khalfan’s courtyard"),
			row("dev:branch:default","Khalfan: resting"), row("dev:branch:evidence","Khalfan: evidence response"),
			row("dev:branch:rest_info","Rest: %.1f minutes left" % branch.rest_remaining()),
			row("dev:branch:rest_duration","Toggle test duration (30 / 90 min)"),
			row("dev:branch:rest_skip","Advance rest clock"),
			row("dev:branch:salem_account","Toggle Salem account"),
			row("dev:branch:voices","Character voices"), row("dev:branch:audio","Music and footsteps"),
			row("dev:branch:sea","Visit Endless Sea"), row("dev:branch:reset_sea","Reset dock encounter"),
			row("dev:branch:shovel","Toggle shovel"), row("dev:branch:dig","Visit burial sites"),
			row("dev:branch:excavation","Excavation checkpoints and state"),
			row("dev:branch:reset_dig","Reset buried finds"), row("dev:branch:item","Toggle test collectible"),
			row("dev:branch:donkeys","Visit donkey enclosure"), row("dev:branch:midday","Donkeys at midday"),
			row("dev:branch:state","Inspect discoveries")])
		return
	if id.begins_with("excavation"):
		excavation_testing(id.trim_prefix("excavation").trim_prefix(":"))
		return
	if id == "rest_info":
		return
	if id == "rest_duration":
		branch.rest_override = 30.0 if branch.rest_override != 30.0 else 90.0
		branch_tools("investigate")
		return
	if id == "rest_skip":
		var minutes: float = branch.rest_remaining()
		clock.minutes += minutes
		branch.advance_rest(minutes)
		branch_tools("investigate")
		return
	if id == "salem_account":
		if story.state.has_discovery("salem_account"):
			_remove_memory("salem_account")
			story.state.conversations.erase("salem_expedition")
		else:
			story.state.discover("salem_account")
			story.state.conversations.salem_expedition = true
		branch_tools("investigate")
		return
	if id == "voices":
		var rows: Array = []
		for actor: String in story.characters: rows.append(row("dev:branch:voice:"+actor,story.person_name(actor)))
		open_panel("Voice previews",rows)
		return
	if id.begins_with("voice:"):
		story._babble(id.trim_prefix("voice:"))
		return
	if id == "audio":
		var rows: Array = []
		for sample in ["theme","night","undertow","cry","collapse","sand","stone","wood_step","rug","dig"]:
			rows.append(row("dev:branch:play:"+sample,sample.replace("_"," ").capitalize()))
		open_panel("Audio previews",rows)
		return
	if id.begins_with("play:"):
		story.audio.preview(id.trim_prefix("play:"))
		return
	if id == "state":
		var rows := [row("","Dock encounter: "+str(story.state.events.get("endless_sea.completed",false)),"Shovel: "+str(branch.has_shovel()),true)]
		for entry: Dictionary in story.state.entries: rows.append(row("",entry.title,entry.id,true))
		open_panel("Observed in this test",rows)
		return
	if id == "populated" or not branch.settled():
		developer.preset(config.checkpoints[4])
		story.state.environment.sailor_walk = 1.0
	match id:
		"home","default","evidence":
			story.state.environment.sailor_walk = 1.0
			story.world.open_zone(branch.data.sailor.home,"view")
			if id == "default":
				for key in ["rashed_visited", "rashed_resting", "rashed_awake"]:
					story.state.events.erase(key)
				for key in ["sailor_refusal", "sailor_awake", "sailor_salem", "sailor_dream"]:
					story.state.conversations.erase(key)
				_remove_memory("deck_dream")
			if id == "evidence":
				story.state.conversations.erase("sailor_evidence")
				story.state.discover("sailor_bundle")
		"sea":
			close_panel()
			branch.sea.travel(true)
			return
		"reset_sea":
			story.state.events.erase("endless_sea.completed")
			_remove_memory("endless_sea")
			_branch_travel(Vector2(704,465))
		"shovel":
			story.state.environment.shovel = not branch.has_shovel()
			branch.refresh_excavation()
		"dig":
			_branch_travel(Vector2(322,565))
		"reset_dig":
			for spot: Dictionary in branch.data.burials:
				reset_excavation(spot)
			branch.refresh_excavation()
		"item":
			if storage.quantities.has("shell_fossil"): storage.quantities.erase("shell_fossil")
			else: storage.add("shell_fossil")
		"donkeys","midday":
			clock.set_hour(12 if id=="midday" else 8)
			_branch_travel(Vector2(220,412))
	close_panel()
	if id in ["default","evidence"]: story.start_dialogue("sailor_refusal" if id=="default" else "sailor_evidence")
	autosave()

func excavation_testing(action: String) -> void:
	if not developer.enabled() or not developer.active: return
	var branch: Node2D = story.investigations
	const PATH := "dev:branch:excavation:"
	if action.is_empty():
		var rows := [
			row(PATH+"play:alya_burial_lead", "Alya’s first lead"),
			row(PATH+"play:aisha_shovel", "Aisha and the shovel"),
			row(PATH+"yard", "Visit shovel courtyard", "Borrowed: %s" % branch.has_shovel()),
			row(PATH+"toggle", "Grant or remove shovel"),
			row(PATH+"play:alya_savings_return", "Return the savings"),
			row(PATH+"play:salem_coral", "Show coral to Salem"),
			row(PATH+"play:rashed_coral", "Show coral to Khalfan"),
			row(PATH+"both", "Checkpoint: both coral responses heard"),
			row(PATH+"complete", "Checkpoint: all sites excavated"),
			row(PATH+"inspect", "Inspect evidence and Mandoos"),
			row(PATH+"dialogue", "Reset excavation conversations"),
		]
		for spot: Dictionary in branch.data.burials:
			rows.append(row(PATH+"site:"+spot.id, spot.name, spot.ownership))
		rows.append(row("dev:time", "Set the game clock"))
		rows.append(row("dev:investigate","Back"))
		open_panel("Excavation testing",rows)
		return
	if action == "inspect":
		var rows: Array = []
		for spot: Dictionary in branch.data.burials:
			rows.append(row("",spot.name, "%s · Excavated: %s" % [spot.ownership, story.state.environment.get(spot.id,false)],true))
		for id in ["alya_savings_returned","coral_shown_salem","coral_shown_rashed"]:
			rows.append(row("",id,str(story.state.events.get(id,false)),true))
		for id in ["salem_coral","rashed_coral"]:
			rows.append(row("",id+" response heard",str(story.state.conversations.get(id,false)),true))
		for id: String in storage.quantities:
			rows.append(row("",storage.definitions[id].name,"Mandoos × %d" % storage.quantities[id],true))
		for entry: Dictionary in story.state.entries:
			rows.append(row("",entry.title,entry.id,true))
		rows.append(row("dev:branch:excavation","Back"))
		open_panel("Test evidence and ownership",rows)
		return
	var verb := action.get_slice(":",0)
	var target := action.get_slice(":",1)
	for spot: Dictionary in branch.data.burials:
		if spot.id != target: continue
		match verb:
			"site":
				open_panel(spot.name,[row(PATH+"go:"+target,"Visit site"),
					row(PATH+"grant:"+target,"Grant discovery"),
					row(PATH+"reset:"+target,"Reset site and discovery"),
					row("dev:branch:excavation","Back")])
				return
			"go":
				_branch_travel(story.EVENT.point(spot.at) + Vector2(0,12))
				close_panel()
				return
			"grant": branch.record_excavation(spot)
			"reset": reset_excavation(spot)
		branch.refresh_excavation()
		autosave()
		excavation_testing("site:"+target)
		return
	if not branch.settled() and (verb == "play" or action in ["complete","both","dialogue"]):
		developer.preset(config.checkpoints[4])
	match action:
		"yard":
			story.world.open_zone(branch.data.shovel.zone,"view")
			close_panel()
			return
		"toggle":
			story.state.environment.shovel = not branch.has_shovel()
		"complete":
			story.state.environment.shovel = true
			for spot: Dictionary in branch.data.burials: branch.record_excavation(spot)
		"both":
			for spot: Dictionary in branch.data.burials:
				if spot.id == "living_coral": branch.record_excavation(spot)
			for id in ["salem_coral", "rashed_coral"]:
				story.investigations.dialogue_started(id)
				story._conversation_finished(id)
		"dialogue":
			for id in ["alya_burial_lead","aisha_shovel","alya_savings_return","salem_coral","rashed_coral","salem_diving_cord","sailor_evidence"]:
				reset_excavation_dialogue(id)
	if verb == "play":
		reset_excavation_dialogue(target)
		var dialogue: Dictionary = story.content.dialogues[target]
		for spot: Dictionary in branch.data.burials:
			if spot.memory in dialogue.get("requires_discoveries",[]): branch.record_excavation(spot)
		for prerequisite in dialogue.get("requires_discoveries",[]): story.state.discover(prerequisite)
		match target:
			"aisha_shovel": story.world.open_zone("weaver","view")
			"rashed_coral":
				story.state.environment.sailor_walk = 1.0
				story.state.events.rashed_resting = false
				story.state.events.rashed_awake = true
				story.state.events.rashed_visited = true
				story.state.conversations.sailor_refusal = true
				story.world.open_zone(branch.data.sailor.home,"view")
			_: _branch_travel(Vector2(659,590))
		close_panel()
		story.start_dialogue(target)
		return
	branch.refresh_excavation()
	autosave()
	excavation_testing("")

func reset_excavation(spot: Dictionary) -> void:
	story.state.environment.erase(spot.id)
	_remove_memory(spot.memory)
	if spot.has("item"): storage.quantities.erase(spot.item)
	match spot.id:
		"alya_savings": reset_excavation_dialogue("alya_savings_return")
		"sailor_bundle":
			reset_excavation_dialogue("sailor_evidence")
			reset_excavation_dialogue("salem_diving_cord")
		"living_coral":
			reset_excavation_dialogue("salem_coral")
			reset_excavation_dialogue("rashed_coral")

func reset_excavation_dialogue(id: String) -> void:
	var dialogue: Dictionary = story.content.dialogues[id]
	story.state.conversations.erase(id)
	for event_id: String in dialogue.get("events",[]): story.state.events.erase(event_id)
	story.state.events.erase(dialogue.get("on_start_event",""))
	for memory: String in dialogue.get("discoveries",[]): _remove_memory(memory)

func _branch_travel(at: Vector2) -> void:
	story.world._install_zone(story.world._read_zone("village"),at)

func _remove_memory(id: String) -> void:
	for index in range(story.state.entries.size()-1,-1,-1):
		if story.state.entries[index].id == id: story.state.entries.remove_at(index)
	for index in range(story.state.entries.size()): story.state.entries[index].sequence = index+1

func _input(event: InputEvent) -> void:
	if at_start: return
	if not developer.enabled() or story.world._transitioning or story.world.zone_id == "endless_sea": return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F8 and story.ui.mode in ["","panel"]:
		dev_menu()
		get_viewport().set_input_as_handled()
	var at := Vector2(-1,-1)
	if event is InputEventScreenTouch and event.pressed and not event.canceled: at = event.position
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: at = event.position
	if story.ui.mode=="" and Rect2(140,197,145,19).has_point(at):
		_gesture_count += 1
		_gesture_time = 3
		if _gesture_count>=5:
			_gesture_count = 0
			dev_menu()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT]: focused = false
	if what in [NOTIFICATION_APPLICATION_FOCUS_IN,NOTIFICATION_WM_WINDOW_FOCUS_IN]:
		focused = true
		_was_hidden = true

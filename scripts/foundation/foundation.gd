extends Node2D
const CLOCK := preload("res://scripts/foundation/clock.gd")
const STORAGE := preload("res://scripts/foundation/storage.gd")
const SAVES := preload("res://scripts/foundation/saves.gd")
const SLEEP := preload("res://scripts/foundation/sleep.gd")
const LIGHT := preload("res://scripts/foundation/atmosphere.gd")
const PANEL := preload("res://scripts/ui/list_panel.gd")
const DEVELOPER := preload("res://scripts/foundation/developer.gd")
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
		if apply_snapshot(data): return true
		saves.protected_autosave = true
		saves.error = "Autosave is invalid; it was kept. Manual slots are available."
		return false
	if saves.exists("autosave"): return false
	# Legacy journal: preserve original file and never fabricate historical in-game times.
	if story.state.storage_enabled and not FileAccess.file_exists(saves.LEGACY_DONE) and FileAccess.file_exists(story.STATE.SAVE_PATH):
		var parser := JSON.new()
		var parsed := parser.parse(FileAccess.get_file_as_string(story.STATE.SAVE_PATH))
		var legacy = parser.data if parsed==OK else null
		if legacy is Dictionary and apply_snapshot(legacy):
			story.ui.notify("Previous journal restored. Older observation times are unknown.")
			return true
	return false

func stable() -> bool:
	return is_instance_valid(story.world.player) and not story.world._transitioning and story.ui.mode!="dialogue" and not (story.event.started() and not story.event.completed() and story.state.arrival<float(story.content.event.arrival_seconds))

func manual_stable() -> bool:
	return stable() and not (story.event.completed() and story.state.dispersal<float(story.content.event.dispersal_seconds))

func autosave() -> void:
	if not stable():
		_save_pending = true
		return
	_save_pending = false
	if not saves.write_slot("autosave",capture()):
		story.ui.notify(saves.error if saves.error!="" else "Autosave retained. Use a manual slot or manage saves.")

func _process(delta: float) -> void:
	if not is_instance_valid(story) or not is_instance_valid(story.world.player): return
	var hidden := bool(JavaScriptBridge.eval("document.hidden")) if OS.has_feature("web") else false
	var active: bool = delta<.5 and focused and not hidden and not _was_hidden and story.ui.mode=="" and not story.world._transitioning
	_was_hidden = hidden
	clock.tick(minf(delta,.1),active)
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
		story._points.mandoos = {"id":"mandoos","at":[244,90],"label":"My mandoos","text":""}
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

func open_panel(title: String, rows: Array, mode := "panel") -> void:
	story.ui.mode = mode
	story.ui.book.visible = false
	story._lock(true)
	panel.show_list(title,rows)

func close_panel() -> void:
	panel.visible = false
	story.ui.close()

func row(id: String, label: String, detail := "", disabled := false) -> Dictionary:
	return {"id":id,"label":label,"detail":detail,"disabled":disabled}

func pause_menu() -> void:
	if story.world._transitioning: return
	var rows := [row("resume","Resume"),row("save","Save Game","Three manual slots",not manual_stable() or developer.active),row("load","Load Game","Autosave and manual slots",developer.active),row("sound","Sound: off" if story.state.muted else "Sound: on"),row("delete","Manage saved games","",developer.active),row("restart","Restart","Reset testing only" if developer.active else "Manual saves will be kept")]
	if developer.enabled(): rows.append(row("dev","Developer tools", "Testing session" if developer.active else "Separate from normal saves"))
	open_panel("Red Island | "+story.ui.version,rows)

func slots(saving: bool, deleting := false) -> void:
	var rows: Array = []
	for id in (["1","2","3"] if saving else ["autosave","1","2","3"]):
		var data: Dictionary = saves.read_slot(id)
		var detail := "Empty"
		if saves.exists(id):
			if not data.get("game_time") is Dictionary or not data.get("game_time",{}).has_all(["day","hour","minute"]): data = {}
			else:
				for key in ["day","hour","minute"]:
					var value = data.get("game_time",{}).get(key)
					if not (value is float or value is int) or not is_finite(float(value)) or value<0: data = {}
			detail = "Invalid / incompatible (kept)" if data.is_empty() else CLOCK.format_stamp(data.get("game_time",clock.stamp()))+" | "+str(data.get("location","Village"))
		rows.append(row(("delete:" if deleting else ("write:" if saving else "load:"))+id,"Autosave" if id=="autosave" else "Slot "+id,detail,(not saving and (not saves.exists(id) or (not deleting and data.is_empty())))))
	open_panel("Delete saved game" if deleting else ("Save Game" if saving else "Load Game"),rows)

func confirm(id: String, text: String) -> void:
	_confirm_action = id
	open_panel(text,[row("confirm","Confirm"),row("cancel","Cancel")])

func command(id: String) -> void:
	if id=="confirm":
		var action := _confirm_action
		_confirm_action = ""
		execute(action)
	elif id=="cancel": pause_menu()
	elif id.begins_with("write:"):
		if not manual_stable(): return
		if saves.exists(id.get_slice(":",1)): confirm(id,"Overwrite this save?")
		else: execute(id)
	elif id.begins_with("load:"): confirm(id,"Load and leave this moment?")
	elif id.begins_with("delete:"): confirm(id,"Delete this saved game?")
	elif id=="restart": confirm(id,"Restart? Autosave will be replaced.")
	elif id=="sleep": confirm("sleep_now","Rest until you wake?")
	else: execute(id)

func execute(id: String) -> void:
	if id=="resume": close_panel()
	elif id=="save": slots(true)
	elif id=="load": slots(false)
	elif id=="delete":
		if not developer.active: slots(false,true)
	elif id=="sound":
		story._toggle_sound()
		pause_menu()
	elif id.begins_with("write:"):
		if not manual_stable() or developer.active: return
		var ok: bool = saves.write_slot(id.get_slice(":",1),capture(),true)
		close_panel()
		story.ui.notify("Game saved." if ok else saves.error)
	elif id.begins_with("load:"):
		if developer.active or story.world._transitioning: return
		var data: Dictionary = saves.read_slot(id.get_slice(":",1))
		if not data.is_empty() and apply_snapshot(data):
			close_panel()
			autosave()
		else: story.ui.notify("Cannot load this save. Its file was kept.")
	elif id.begins_with("delete:"):
		saves.delete_slot(id.get_slice(":",1))
		slots(false,true)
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
		open_panel("My mandoos",rows,"storage")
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
		open_panel("Testing | separate save",[row("dev:checkpoints","Story checkpoints"),row("dev:time","Time controls"),row("dev:travel","Travel"),row("dev:clear","Clear test notebook"),row("dev:retrigger","Retrigger gathering"),row("dev:summary","Inspect test state"),row("dev:reset","Reset test playthrough"),row("dev:exit","Exit testing","Return to your normal game")])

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
		open_panel("Test checkpoint",rows)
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
		if id=="+hour": clock.minutes += 60
		if id=="+day": clock.minutes += 1440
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
	elif id=="summary":
		open_panel("Test state",[row("","Completed: "+str(story.event.completed()),"Gathering started: "+str(story.event.started()),true),row("","Visits: %d | Memories: %d" % [story.state.houses.size(),story.state.entries.size()],CLOCK.format_stamp(clock.stamp()),true),row("dev","Back")])

func _input(event: InputEvent) -> void:
	if not developer.enabled() or story.world._transitioning: return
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

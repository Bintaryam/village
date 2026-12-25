extends Node2D
## Small integration layer for interaction, configured events, dialogue and local memory.
const STATE := preload("res://scripts/story/game_state.gd")
const EVENT := preload("res://scripts/story/scripted_event.gd")
const UI := preload("res://scripts/story/story_ui.gd")
const AUDIO := preload("res://scripts/story/coastal_audio.gd")
const INVESTIGATIONS := preload("res://scripts/story/investigations.gd")
const CONTROL := preload("res://scripts/input/interact_control.gd")
var world: Node2D
var state: RefCounted
var event: RefCounted
var ui: Control
var audio: Node2D
var control: Control
var content: Dictionary
var characters: Dictionary
var foundation: Node2D
var investigations: Node2D
var voyage: Node2D
var finale: Node2D
var nearest := ""
var _points: Dictionary = {}
var _marker: Line2D
var _hint: Label
var _cooldown := 0.0
var _touch_was_visible := false

func setup(owner_world: Node2D) -> void:
	world = owner_world
	content = JSON.parse_string(FileAccess.get_file_as_string("res://data/story/opening.json"))
	characters = JSON.parse_string(FileAccess.get_file_as_string("res://data/story/characters.json"))
	for actor: Dictionary in content.event.actors:
		actor.merge(characters[actor.id],true)
		actor.label = person_name(actor.id)
	state = STATE.new()
	state.definitions = content.discoveries
	state.storage_enabled = DisplayServer.get_name()!="headless" and not "--test" in OS.get_cmdline_user_args()
	event = EVENT.new()
	event.config = content.event
	event.state = state
	event.world = world
	audio = Node2D.new()
	audio.set_script(AUDIO)
	add_child(audio)
	audio.crowd.position = EVENT.point(content.event.observation_at)
	control = Control.new()
	control.set_script(CONTROL)
	control.position = Vector2(326,152)
	control.size = Vector2(48,48)
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.get_node("HUD").add_child(control)
	control.activated.connect(interact)
	ui = Control.new()
	ui.set_script(UI)
	for id: String in characters: ui.voice_profiles[id] = characters[id].voice
	world.get_node("HUD").add_child(ui)
	ui.conversation_finished.connect(_conversation_finished)
	ui.line_changed.connect(_speaker_changed)
	ui.lock_changed.connect(_lock)
	ui.sound_requested.connect(_toggle_sound)
	ui.babble_requested.connect(_babble)
	ui.babble_stopped.connect(audio.stop_voice)
	state.discovery_added.connect(_discovered)
	_marker = Line2D.new()
	_marker.z_index = 5
	_marker.width = 1
	_marker.default_color = Color("fff3d8")
	_marker.points = PackedVector2Array([Vector2(0,-3),Vector2(3,0),Vector2(0,3),Vector2(-3,0),Vector2(0,-3)])
	add_child(_marker)
	_hint = Label.new()
	_hint.position = Vector2(100,2)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint.size = Vector2(136,28)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size",10)
	_hint.add_theme_color_override("font_color",Color("fff3d8"))
	_hint.add_theme_color_override("font_shadow_color",Color("302f28"))
	_hint.add_theme_constant_override("shadow_offset_x",1)
	_hint.add_theme_constant_override("shadow_offset_y",1)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.get_node("HUD").add_child(_hint)
	foundation = load("res://scripts/foundation/foundation.gd").new()
	add_child(foundation)
	foundation.setup(self)
	investigations = INVESTIGATIONS.new()
	add_child(investigations)
	investigations.setup(self)
	voyage = preload("res://scripts/story/voyage.gd").new()
	add_child(voyage)
	voyage.setup(self)
	finale = preload("res://scripts/story/finale.gd").new()
	finale.story = self
	add_child(finale)

func person_name(id: String) -> String:
	var person: Dictionary = characters.get(id,{})
	return str(person.get("name",id))+(" ("+str(person.role)+")" if person.get("role","")!="" else "")

func restore() -> bool:
	var restored: bool = foundation.restore()
	if not restored and foundation.saves.error!="": ui.notify(foundation.saves.error)
	return restored

func install_checkpoint(checkpoint: Dictionary) -> void:
	ui.entries = state.entries
	var data: Dictionary = world._read_zone(checkpoint.zone)
	var at: Vector2 = checkpoint.at
	var safe := Rect2(0,0,data.size[0],data.size[1]).has_point(at)
	var feet := Rect2(at - Vector2(3,5),Vector2(6,5))
	for solid: Array in data.solids:
		if Rect2(solid[0],solid[1],solid[2],solid[3]).intersects(feet): safe = false
	for door: Dictionary in data.doors:
		if Rect2(door.rect[0]-5,door.rect[1]-5,door.rect[2]+10,door.rect[3]+10).has_point(at): safe = false
	if not safe:
		var fallback: Array = data.markers.get("arrival",data.markers.get("view",[]))
		if fallback.size()==2:
			at = EVENT.point(fallback)
		else:
			data = world._read_zone("village")
			at = Vector2(584,470)
	world._install_zone(data,at)

func prepare(data: Dictionary) -> Dictionary:
	data = foundation.prepare(data)
	if data.id!="village": return data
	var result := data.duplicate(true)
	var props: Array = []
	# The original dhow is the arriving vessel; the other harbour craft remain untouched.
	for prop: Dictionary in result.props:
		if not str(prop.texture).contains("/dhow_") and not str(prop.texture).ends_with("/donkey.png"): props.append(prop)
	result.props = props
	return result

func on_zone() -> void:
	_points.clear()
	ui.toast_below_scene = world.zone_id in ["dhow","dwelling","fisher_store"]
	for data: Dictionary in content.inspections.get(world.zone_id,[]): _points[data.id] = data
	nearest = ""
	_hint.text = ""
	_marker.visible = false
	event.install()
	foundation.on_zone()
	investigations.on_zone()
	voyage.on_zone()
	finale.on_zone()

func on_travel(from: String, to: String) -> void:
	event.transition(from,to)

func _process(delta: float) -> void:
	if not is_instance_valid(world.player): return
	_cooldown = maxf(0,_cooldown-delta)
	var active: bool = delta < .5 and foundation.focused and not foundation._was_hidden and ui.mode == "" and not world._transitioning
	if not investigations.sea.active() and not finale.active():
		if event.tick(minf(delta,.1),active):
			ui.notify(content.event.arrival_notice)
			save_checkpoint()
	if not finale.active(): investigations.tick(minf(delta,.1),active)
	finale.tick()
	audio.tick(delta,world,event.started() and not event.completed(),ui.mode=="dialogue")
	_update_nearest()

func _update_nearest() -> void:
	nearest = ""
	var closest := 27.0
	var at := Vector2.ZERO
	var title := ""
	if ui.mode=="" and not world._transitioning and not investigations.sea.active():
		for key: String in _points:
			var point: Vector2 = EVENT.point(_points[key].at)
			var distance: float = world.player.position.distance_to(point)
			if distance<closest:
				closest = distance
				nearest = key
				at = point
				title = _points[key].label
		var available: Dictionary = investigations.residents.duplicate()
		if world.zone_id=="village" and event.started() and state.arrival>=float(content.event.arrival_seconds):
			for key: String in event.actors:
				if not event.completed() or content.followups.has(key):
					available[key] = event.actors[key]
		for key: String in available:
			var actor: Node2D = available[key]
			if not actor.visible: continue
			var distance: float = world.player.position.distance_to(actor.position)
			if distance < closest:
				closest = distance
				nearest = "npc:" + key
				at = actor.position
				title = investigations.conversation_prompt(key, actor.label) if event.completed() else "Listen to the gathering"

		var prompt: String = voyage.nearest()
		if prompt != "":
			nearest = "voyage"
			title = prompt
			at = voyage.target
	_marker.visible = nearest != "" and _points.get(nearest, {}).get("marker", true)
	_marker.position = at-Vector2(0,31)
	_hint.text = title
	_hint.visible = ui.mode==""
	control.available = nearest!=""
	control.visible = ui.mode=="" and not investigations.sea.active() and not finale.cinematic
	control.queue_redraw()
	if ui.mode!="" and finale.stage!=6: world._touch.visible = false

func interact() -> void:
	if _cooldown>0 or ui.mode!="" or world._transitioning: return
	_cooldown = .35
	if nearest.begins_with("npc:"):
		var actor_id := nearest.trim_prefix("npc:")
		if event.completed(): investigations.converse(actor_id)
		else: start_dialogue(content.event.conversation)
	elif nearest == "voyage":
		voyage.interact()
	elif nearest in ["bed","mandoos"]:
		foundation.execute(nearest)
	elif finale.interact(nearest) or investigations.interact(nearest):
		return
	elif _points.has(nearest):
		ui.notify(inspection_text(_points[nearest]))
		for id: String in _points[nearest].get("discoveries",[]): state.discover(id)

func inspection_text(point: Dictionary) -> String:
	if event.started() and not event.completed() and point.has("arrival"): return point.arrival
	if foundation.clock.is_night() and point.has("night"): return point.night
	if investigations.settled() and point.has("settled"): return point.settled
	return point.text

func start_dialogue(id: String) -> bool:
	if not content.dialogues.has(id) or ui.mode!="": return false
	var data: Dictionary = content.dialogues[id].duplicate(true)
	for line: Dictionary in data.lines:
		if line.has("presence"):
			var index := 3 if finale.flag("final_sea_entered") else (0 if investigations.progress()<1 else (2 if finale.flag("rashed_awake") else 1))
			line.text = line.presence[index]+" Before the voyage my husband buried our savings."
		if line.has("period_text"):
			line.text = line.period_text.get(foundation.clock.period(),line.text)
		if line.has("after_talk") and state.conversations.get(line.after_talk,false):
			line.text = line.after_text
		if line.has("after_event") and state.events.get(line.after_event,false):
			line.text = line.after_text
		if line.has("after_discovery") and state.has_discovery(line.after_discovery):
			line.text = line.after_text
		if characters.has(line.get("actor","")): line.speaker = person_name(line.actor)
	if not state.allowed(data) or (not data.get("repeatable",true) and state.conversations.get(id,false)): return false
	if id==content.event.conversation: state.discover(content.event.observation_discovery)
	investigations.dialogue_started(id)
	ui.start(id,data)
	return true

func _conversation_finished(id: String) -> void:
	var data: Dictionary = content.dialogues[id]
	state.conversations[id] = true
	for key: String in data.get("events",[]): state.events[key] = true
	for key: String in data.get("discoveries",[]): state.discover(key)
	if id == "aisha_shovel": investigations.refresh_excavation()
	_cooldown = .4
	save_checkpoint()

func _speaker_changed(id: String) -> void:
	event.speaker = id
	if characters.has(id): state.known_names[id] = true

func _discovered(entry: Dictionary) -> void:
	ui.entries = state.entries
	ui.notify("Notebook: "+entry.title)
	save_checkpoint()

func _lock(locked: bool) -> void:
	if not is_instance_valid(world.player): return
	if locked and world.player.movement_enabled:
		_touch_was_visible = world._touch.visible
	elif not locked:
		world._touch.visible = _touch_was_visible
	world._camera.offset = Vector2(0,64 if ui.mode=="dialogue" else 0)
	world.player.movement_enabled = not locked and not world._transitioning
	world.player.velocity = Vector2.ZERO
	if not locked:
		world.player._held_at_arrival = world.player.movement_input.read_direction()
		world._touch.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	_cooldown = .3

func play(id: String, volume := -14.0) -> void:
	audio.play(id,volume)

func _babble(actor_id: String) -> void:
	audio.voice(characters.get(actor_id, {}).get("voice","man"))

func _toggle_sound() -> void:
	foundation.change_setting("muted", not audio.muted)

func save_checkpoint() -> void:
	if is_instance_valid(world.player): foundation.autosave()

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(world) and is_instance_valid(world.player) and not world._transitioning:
		save_checkpoint()

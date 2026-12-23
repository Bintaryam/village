extends Node2D
const NPC := preload("res://scenes/npc/npc.tscn")
const EVENT := preload("res://scripts/story/scripted_event.gd")
const SEA := preload("res://scripts/story/endless_sea.gd")
const SURFACE := preload("res://scripts/story/sea_surface.gd")
const DIG := preload("res://assets/investigation/shovel.png")
var story: Node2D
var data: Dictionary
var sea: RefCounted
var residents: Dictionary = {}
var donkeys: Array[Sprite2D] = []
var props: Node2D
var active_time := 0.0
var _populated := false
var _digging := false
var rest_override := 0.0

func setup(owner: Node2D) -> void:
	story = owner
	data = JSON.parse_string(FileAccess.get_file_as_string("res://data/story/investigations.json"))
	story.content.dialogues.merge(data.dialogues)
	story.content.discoveries.merge(data.discoveries)
	sea = SEA.new()
	sea.story = story

func settled() -> bool:
	return story.event.completed() and story.state.dispersal >= float(story.content.event.dispersal_seconds)

func on_zone() -> void:
	residents.clear()
	donkeys.clear()
	_populated = false
	if is_instance_valid(props):
		props.queue_free()
	props = Node2D.new()
	props.z_index = -1
	story.world.zone.add_child(props)
	if sea.active():
		props.set_script(SURFACE)
		return
	refresh_excavation()
	if settled(): populate()

func populate() -> void:
	_populated = true
	var zone_id: String = story.world.zone_id
	for person: Dictionary in data.residents:
		if person.zone == zone_id: add_resident(person)
	if zone_id == data.sailor.home and progress() >= 1:
		add_resident({"id":"sailor","at":data.sailor.at,"talk":["sailor_evidence","sailor_after_evidence","sailor_home"]})
	if zone_id == "village":
		set_point("donkey_count", [220,403], "Count the donkeys")
		for i in range(data.donkeys.size()):
			var sprite := Sprite2D.new()
			sprite.texture = load("res://assets/investigation/donkey_%d.png" % (i % 3))
			sprite.offset = Vector2(0,-10)
			sprite.flip_h = i % 2 == 1
			story.world.zone.get_node("Foreground").add_child(sprite)
			donkeys.append(sprite)

func add_resident(person: Dictionary) -> void:
	var actor := NPC.instantiate()
	var definition := person.duplicate(true)
	definition.merge(story.characters[person.id], true)
	definition.label = story.person_name(person.id)
	actor.configure(definition)
	story.world.zone.get_node("Foreground").add_child(actor)
	var at := EVENT.point(person.at)
	actor.pose(at, at + Vector2.DOWN, 0)
	residents[person.id] = actor

func progress() -> float:
	return clampf(float(story.state.environment.get("sailor_walk", 0.0)), 0.0, 1.0)

func tick(delta: float, walking_time: bool) -> void:
	sea.tick()
	if sea.active() or not settled(): return
	if walking_time:
		active_time += delta
		var environment: Dictionary = story.state.environment
		environment.sailor_rest = minf(float(data.sailor.departure_delay), float(environment.get("sailor_rest", 0)) + delta)
		if environment.sailor_rest >= float(data.sailor.departure_delay) and progress() < 1:
			environment.sailor_walk = minf(1.0, progress() + delta / 12.0)
			if progress() >= 1:
				if story.world.zone_id == data.sailor.home and not residents.has("sailor"):
					add_resident({"id":"sailor","at":data.sailor.at,"talk":["sailor_evidence","sailor_after_evidence","sailor_home"]})
				story.save_checkpoint()
	if not _populated: populate()
	var sailor: Node2D = story.event.actors.get("sailor")
	if is_instance_valid(sailor) and progress() > 0:
		if progress() >= 1:
			sailor.queue_free()
			story.event.actors.erase("sailor")
		else:
			var at := EVENT.path_at(data.sailor.route, progress())
			sailor.pose(at, story.world.player.position, delta)
	for actor: Node2D in residents.values():
		var at := EVENT.point(actor.definition.at)
		at.x += sin(active_time * .8 + at.y) * float(actor.definition.get("pace",0))
		actor.speaking = story.event.speaker == actor.actor_id
		actor.pose(at, story.world.player.position, delta)
	for i in range(donkeys.size()):
		var donkey := donkeys[i]
		donkey.position = EVENT.point(data.donkeys[i]) + Vector2(round(sin(active_time * .22 + i) * 3.0), 0)
		donkey.visible = i < animal_count()

func animal_count() -> int:
	return 5 if story.foundation.clock.period() == "Midday" else 6

func rest_remaining() -> float:
	var duration := rest_override if rest_override > 0.0 else float(data.sailor.rest_minutes)
	return maxf(0.0, duration - float(story.state.environment.get("rashed_rest_elapsed", 0.0)))

func advance_rest(game_minutes: float) -> void:
	var state: RefCounted = story.state
	if not state.events.get("rashed_resting", false) or game_minutes <= 0.0:
		return
	state.environment.rashed_rest_elapsed = float(state.environment.get("rashed_rest_elapsed", 0.0)) + game_minutes
	if rest_remaining() <= 0.0:
		state.events.rashed_resting = false
		state.events.rashed_awake = true
		story.save_checkpoint()

func home_conversation() -> String:
	var state: RefCounted = story.state
	if not state.conversations.get("sailor_refusal", false):
		return "sailor_refusal"
	if not state.events.get("rashed_awake", false):
		return "sailor_resting"
	if not state.conversations.get("sailor_awake", false):
		return "sailor_awake"
	if state.has_discovery("salem_account") and not state.conversations.get("sailor_salem", false):
		return "sailor_salem"
	if not state.conversations.get("sailor_dream", false):
		return "sailor_dream"
	return ""

func dialogue_started(id: String) -> void:
	var shown: String = story.content.dialogues[id].get("on_start_event", "")
	if not shown.is_empty():
		story.state.events[shown] = true
	if id != "sailor_refusal" or story.state.events.get("rashed_visited", false):
		return
	story.state.events.rashed_visited = true
	story.state.events.rashed_resting = true
	story.state.environment.rashed_rest_started = story.foundation.clock.minutes
	story.state.environment.rashed_rest_elapsed = 0.0

func talk(actor_id: String) -> String:
	if actor_id == "fisherman":
		return available_dialogue(["salem_coral", "salem_expedition", "salem_diving_cord"])
	if actor_id == "sailor" and residents.has("sailor"):
		if story.state.events.get("rashed_awake", false):
			var coral := available_dialogue(["rashed_coral"])
			if coral != "": return coral
		var topic := home_conversation()
		if topic != "":
			return topic
	var options: Array = []
	if residents.has(actor_id): options = residents[actor_id].definition.talk
	elif actor_id == "waiting_woman":
		options = ["woman_waiting", "alya_burial_lead", "alya_savings_return", "alya_ordinary"]
	elif actor_id == "sailor": options = ["rashed_coral", "sailor_evidence", "sailor_after_evidence"]
	var unseen := available_dialogue(options)
	if unseen != "": return unseen
	for id: String in options:
		var dialogue: Dictionary = story.content.dialogues.get(id, {})
		if not dialogue.is_empty() and dialogue.get("repeatable",true) and story.state.allowed(dialogue): return id
	return ""

func available_dialogue(options: Array) -> String:
	for id: String in options:
		var dialogue: Dictionary = story.content.dialogues.get(id, {})
		if not dialogue.is_empty() and story.state.allowed(dialogue) and not story.state.conversations.get(id, false):
			return id
	return ""

func conversation_prompt(actor_id: String, actor_label: String) -> String:
	if actor_id in ["sailor", "fisherman", "waiting_woman"]:
		match talk(actor_id):
			"salem_coral": return "Show coral to Salem"
			"rashed_coral": return "Show coral to Rashed"
			"alya_savings_return": return "Return savings to Alya"
	return actor_label

func set_point(id: String, at: Array, label: String, marker := true) -> void:
	story._points[id] = {"id":id, "at":at, "label":label, "marker":marker}

func has_shovel() -> bool:
	return story.state.environment.get("shovel",false) == true

func refresh_excavation() -> void:
	if not is_instance_valid(props) or sea.active(): return
	for child: Node in props.get_children():
		props.remove_child(child)
		child.queue_free()
	if story.world.zone_id == data.shovel.zone:
		story._points.erase("shovel")
		if not has_shovel():
			add_prop("shovel", data.shovel.at)
			set_point("shovel", data.shovel.at, "Borrow Aisha’s shovel", false)
	if story.world.zone_id == "village":
		add_prop("mooring_post", data.mooring_post)
		for sign: Dictionary in data.signs:
			add_sign(sign)
		for spot: Dictionary in data.burials:
			var dug: bool = story.state.environment.get(spot.id, false)
			var sprite := add_prop("excavated" if dug else str(spot.art), spot.at)
			sprite.name = StringName(spot.id)
			var label: String = spot.label
			if dug:
				label = "Excavated sand"
			elif has_shovel():
				label = "Dig · " + label
			set_point(spot.id, spot.at, label, false)

func add_sign(sign: Dictionary) -> void:
	var plaque := PanelContainer.new()
	plaque.name = StringName(sign.id)
	plaque.z_index = 2
	plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var wood := StyleBoxFlat.new()
	wood.bg_color = Color("644633")
	wood.border_color = Color("aa8058")
	wood.set_border_width_all(1)
	wood.content_margin_left = 4
	wood.content_margin_right = 4
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = "\n".join(sign.lines)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color("fff1ce"))
	plaque.add_theme_stylebox_override("panel", wood)
	plaque.add_child(label)
	props.add_child(plaque)
	plaque.position = (EVENT.point(sign.at) - plaque.get_combined_minimum_size() / 2.0).round()

func add_prop(id: String, at: Array) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = StringName(id)
	sprite.texture = load("res://assets/investigation/%s.png" % id)
	sprite.position = EVENT.point(at)
	props.add_child(sprite)
	return sprite

func interact(id: String) -> bool:
	if id == "shovel":
		if not has_shovel():
			story.state.environment.shovel = true
			story.state.discover("borrowed_shovel")
			refresh_excavation()
			story.ui.notify("I borrowed the courtyard shovel.")
			story.save_checkpoint()
		else: story.ui.notify("I already have the shovel.")
		return true
	if id == "donkey_count":
		var count := animal_count()
		if count == 6: story.state.discover("count_six")
		elif story.state.has_discovery("count_six") or story.state.has_discovery("keeper_five"):
			story.state.discover("count_midday")
		story.ui.notify("I count %d donkeys." % count)
		return true
	for spot: Dictionary in data.burials:
		if spot.id != id: continue
		if story.state.environment.get(id,false): story.ui.notify("I already dug here.")
		elif not has_shovel(): story.ui.notify(spot.hint)
		elif not _digging: dig(spot)
		return true
	return false

func dig(spot: Dictionary) -> void:
	_digging = true
	var world: Node2D = story.world
	story.ui.mode = "digging"
	story._lock(true)
	var tool := Sprite2D.new()
	tool.texture = DIG
	tool.position = world.player.position + Vector2(8,-9)
	tool.z_index = 3
	world.zone.add_child(tool)
	var motion := tool.create_tween()
	motion.tween_property(tool,"rotation",-.7,.18)
	motion.tween_property(tool,"rotation",.55,.18)
	motion.tween_callback(story.audio.play.bind("dig",-12.0))
	motion.tween_property(tool,"position:y",tool.position.y + 5,.25)
	await motion.finished
	tool.queue_free()
	record_excavation(spot)
	refresh_excavation()
	var reveal := Sprite2D.new()
	reveal.texture = load("res://assets/investigation/%s.png" % spot.find)
	reveal.position = EVENT.point(spot.at)
	reveal.z_index = 2
	world.zone.add_child(reveal)
	var rise := reveal.create_tween()
	rise.tween_property(reveal, "position:y", reveal.position.y - 13.0, .19)
	rise.tween_interval(.40)
	rise.tween_property(reveal, "modulate:a", 0.0, .20)
	await rise.finished
	reveal.queue_free()
	story.ui.close()
	story.ui.notify(spot.feedback)
	_digging = false
	story.save_checkpoint()

func record_excavation(spot: Dictionary) -> void:
	if story.state.environment.get(spot.id, false): return
	story.state.environment[spot.id] = true
	if spot.has("item"): story.foundation.storage.add(spot.item)
	story.state.discover(spot.memory)

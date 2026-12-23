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
	props = Node2D.new()
	props.z_index = -1
	story.world.zone.add_child(props)
	if sea.active():
		props.set_script(SURFACE)
		return
	if settled(): populate()

func populate() -> void:
	_populated = true
	var zone_id: String = story.world.zone_id
	for person: Dictionary in data.residents:
		if person.zone == zone_id: add_resident(person)
	if zone_id == data.sailor.home and progress() >= 1:
		add_resident({"id":"sailor","at":data.sailor.at,"talk":["sailor_evidence","sailor_after_evidence","sailor_home"]})
	if zone_id == data.shovel.zone:
		set_point("shovel", data.shovel.at, "Borrow shovel")
	if zone_id == "village":
		for spot: Dictionary in data.burials:
			set_point(spot.id, spot.at, spot.label)
		set_point("donkey_count", [220,403], "Count the donkeys")
		for i in range(data.donkeys.size()):
			var sprite := Sprite2D.new()
			sprite.texture = load("res://assets/investigation/donkey_%d.png" % (i % 3))
			sprite.offset = Vector2(0,-10)
			sprite.flip_h = i % 2 == 1
			story.world.zone.get_node("Foreground").add_child(sprite)
			donkeys.append(sprite)
	draw_props()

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
	if id != "sailor_refusal" or story.state.events.get("rashed_visited", false):
		return
	story.state.events.rashed_visited = true
	story.state.events.rashed_resting = true
	story.state.environment.rashed_rest_started = story.foundation.clock.minutes
	story.state.environment.rashed_rest_elapsed = 0.0

func talk(actor_id: String) -> String:
	if actor_id == "fisherman" and not story.state.conversations.get("salem_expedition", false):
		return "salem_expedition"
	if actor_id == "sailor" and residents.has("sailor"):
		var topic := home_conversation()
		if topic != "":
			return topic
	var options: Array = []
	if residents.has(actor_id): options = residents[actor_id].definition.talk
	elif actor_id == "waiting_woman": options = ["woman_waiting", "alya_ordinary"]
	elif actor_id == "sailor": options = ["sailor_evidence", "sailor_after_evidence"]
	for id: String in options:
		var dialogue: Dictionary = story.content.dialogues.get(id, {})
		if not dialogue.is_empty() and story.state.allowed(dialogue) and not story.state.conversations.get(id, false): return id
	for id: String in options:
		var dialogue: Dictionary = story.content.dialogues.get(id, {})
		if not dialogue.is_empty() and dialogue.get("repeatable",true) and story.state.allowed(dialogue): return id
	return ""

func set_point(id: String, at: Array, label: String) -> void:
	story._points[id] = {"id":id, "at":at, "label":label}

func has_shovel() -> bool:
	return story.state.environment.get("shovel",false) == true

func draw_props() -> void:
	if not is_instance_valid(props): return
	for child: Node in props.get_children(): child.queue_free()
	if story.world.zone_id == data.shovel.zone and not has_shovel():
		add_prop("shovel", data.shovel.at)
	if story.world.zone_id == "village":
		for spot: Dictionary in data.burials:
			var image: String = "excavated" if story.state.environment.get(spot.id,false) else spot.id
			add_prop(image,spot.at)

func add_prop(id: String, at: Array) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/investigation/%s.png" % id)
	sprite.position = EVENT.point(at)
	props.add_child(sprite)

func interact(id: String) -> bool:
	if id == "shovel":
		if not has_shovel():
			story.state.environment.shovel = true
			draw_props()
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
		elif not has_shovel(): story.ui.notify("Loose sand. I’ll need a shovel.")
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
	story.state.environment[spot.id] = true
	if spot.has("item"): story.foundation.storage.add(spot.item)
	story.state.discover(spot.memory)
	draw_props()
	story.ui.close()
	story.ui.notify(spot.feedback)
	_digging = false
	story.save_checkpoint()

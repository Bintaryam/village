extends Node2D
const NPC := preload("res://scenes/npc/npc.tscn")
const EVENT := preload("res://scripts/story/scripted_event.gd")
const SEA := preload("res://scripts/story/endless_sea.gd")
const SURFACE := preload("res://scripts/story/sea_surface.gd")
const DIG := preload("res://assets/investigation/shovel.png")
var story: Node2D
var data: Dictionary
var sea: RefCounted
var pearl: Dictionary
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
	var chapter: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/story/last_pearl.json"))
	pearl = chapter.cache
	story.content.dialogues.merge(chapter.dialogues)
	story.content.discoveries.merge(chapter.discoveries)
	story.content.discoveries.merge(data.discoveries)
	sea = SEA.new()
	sea.story = story

func settled() -> bool:
	return story.event.completed() and story.state.dispersal >= float(story.content.event.dispersal_seconds)

func on_zone() -> void:
	var clock: RefCounted = story.foundation.clock
	var env: Dictionary = story.state.environment
	trail = clampf(float(env.get("jasmine_trail",0)),0,1) if clock.is_night() and int(env.get("jasmine_night",-999)) == clock.night_id() else 0.0
	shadow = null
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
	install_animals()
	if settled(): populate()
	install_pearl_agreement()

func install_pearl_agreement() -> void:
	if story.world.zone_id == data.sailor.home and story.state.has_discovery("rashed_informed") and not story.state.events.get("finale_agreed",false):
		set_point("pearl_agree",[109,147],"Agree to meet at the dock",false)

func populate() -> void:
	_populated = true
	var zone_id: String = story.world.zone_id
	for person: Dictionary in data.residents:
		if person.zone == zone_id: add_resident(person)
	if zone_id == data.sailor.home and progress() >= 1 and not story.state.events.get("finale_agreed",false):
		add_resident({"id":"sailor","at":data.sailor.at,"talk":["sailor_evidence","sailor_after_evidence","sailor_home"]})

func install_animals() -> void:
	if story.world.zone_id == "village":
		var tracks := Node2D.new()
		story.world.zone.add_child(tracks)
		tracks.draw.connect(func():
			for i in 7:
				tracks.draw_arc(Vector2(178+i*6,389+i%2*4),2,0,PI,6,Color("a47a55"))
			tracks.draw_rect(Rect2(175,391,4,7),Color("774627"))
			tracks.draw_rect(Rect2(175,393,4,2),Color("d9a976")))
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
	for i in range(donkeys.size()):
		var animal := donkeys[i]
		var origin := EVENT.point(data.donkeys[i])
		animal.position = origin + Vector2(round(sin(story.state.elapsed * .22 + i) * 3.0), 0)
		if i == 5:
			var fraction := 1.0 if animal_count()==6 else 0.0
			if delta>0: fraction = move_toward(animal.modulate.a,fraction,delta*.7)
			animal.modulate.a = fraction
			animal.position.y -= round((1-fraction)*38)
			animal.visible = fraction>0
		elif animal_count()==5:
			animal.flip_h = i%2==0
		else:
			animal.flip_h = i%2==1
	if progress() >= 1: begin_rest()
	if walking_time and settled():
		advance_keeper(delta)
	if sea.active() or not settled(): return
	if walking_time:
		active_time += delta
		var environment: Dictionary = story.state.environment
		environment.sailor_rest = minf(float(data.sailor.departure_delay), float(environment.get("sailor_rest", 0)) + delta)
		if environment.sailor_rest >= float(data.sailor.departure_delay) and progress() < 1:
			environment.sailor_walk = minf(1.0, progress() + delta / 12.0)
			if progress() >= 1:
				environment.home_walk = 0.0 if story.world.zone_id == data.sailor.home else 1.0
				begin_rest()
				if story.world.zone_id == data.sailor.home and not residents.has("sailor") and not story.state.events.get("finale_agreed",false):
					add_resident({"id":"sailor","at":data.sailor.at,"talk":["sailor_evidence","sailor_after_evidence","sailor_home"]})
				story.save_checkpoint()
	if not _populated: populate()
	follow_jasmine(delta if walking_time else 0.0)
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
		if actor.actor_id == "sailor":
			var env: Dictionary = story.state.environment
			env.home_walk = minf(1.0,float(env.get("home_walk",1.0)) + (delta/4.0 if walking_time else 0.0))
			at = EVENT.path_at([[228,162],[195,140],[109,133]],env.home_walk)
		if actor.actor_id == "keeper":
			at = EVENT.path_at([[339,354],[339,380],[285,405],[204,404]],float(story.state.environment.get("keeper_walk",0)))
		at.x += sin(active_time * .8 + at.y) * float(actor.definition.get("pace",0))
		actor.speaking = story.event.speaker == actor.actor_id
		actor.pose(at, story.world.player.position, delta)

const WALK := [[650,621],[647,590],[608,546],[568,517],[532,514],[414,513],[407,382],[339,380]]
var trail := 0.0
var shadow: Polygon2D

func follow_jasmine(delta: float) -> void:
	if story.world.zone_id != "village": return
	var actor: Node2D = story.event.actors.get("waiting_woman")
	if not is_instance_valid(actor): return
	var clock: RefCounted = story.foundation.clock
	var state: RefCounted = story.state
	if not state.has_discovery("night_path") or not clock.is_night() or state.has_discovery("night_reveal"):
		trail = move_toward(trail,0,delta/15)
		state.environment.erase("jasmine_trail")
		state.environment.erase("jasmine_night")
		if is_instance_valid(shadow): shadow.hide()
		if trail>0: actor.pose(EVENT.path_at(WALK,trail),story.world.player.position,delta)
		return
	var player: Vector2 = story.world.player.position
	var at := EVENT.path_at(WALK,trail)
	if player.distance_to(at)<80 and delta>0:
		if trail==0: story.ui.notify("Jasmine, here by the salt water…")
		trail = minf(1,trail+delta/16)
		state.environment.jasmine_trail = trail
		state.environment.jasmine_night = clock.night_id()
	actor.pose(at,EVENT.path_at(WALK,trail+.01),delta)
	if trail<1: return
	if not state.has_discovery("night_reveal") and not is_instance_valid(shadow):
		story.ui.notify("Jasmine again. There’s no wind in this lane.")
	if not is_instance_valid(shadow):
		shadow = Polygon2D.new()
		shadow.polygon = PackedVector2Array([Vector2(-5,0),Vector2(5,0),Vector2(21,-25),Vector2(15,-30)])
		shadow.color = Color("281e40cd")
		story.world.zone.add_child(shadow)
		story.play("wood",-10)
	shadow.show()
	shadow.position = at+Vector2(sin(active_time*3)*5,0)
	if player.distance_to(at)<35 and delta>0: story.start_dialogue("night_voice")

func advance_keeper(delta: float) -> void:
	var env: Dictionary = story.state.environment
	env.keeper_walk = minf(1.0,float(env.get("keeper_walk",0.0))+delta/5.0)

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
	if not state.events.get("rashed_awake",false) and not state.conversations.get("sailor_refusal", false):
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
	if id == "identify_pearl": story.state.events.pearl_shown_salem = true
	if id == "rashed_pearl": story.state.events.pearl_shown_rashed = true
	if id == "coral_truth": story.state.events.coral_shown_rashed = true
	if id == "sailor_refusal":
		story.state.events.rashed_visited = true
		begin_rest()

func begin_rest() -> void:
	if story.state.events.get("rashed_awake",false) or story.state.events.get("rashed_resting",false): return
	story.state.events.rashed_resting = true
	story.state.environment.rashed_rest_started = story.foundation.clock.minutes
	story.state.environment.rashed_rest_elapsed = 0.0
	story.state.environment.rashed_deadline = story.foundation.clock.minutes + rest_remaining()

func state_after_rescue() -> bool:
	return story.state.has_discovery("rescue_account")

func talk(actor_id: String) -> String:
	if actor_id == "waiting_woman" and story.state.has_discovery("night_reveal"): return "alya_after_night"
	if actor_id == "fisherman":
		return available_dialogue(["identify_pearl","merchant_clue","salem_coral","salem_expedition","salem_diving_cord","crew_context"])
	if actor_id == "sailor" and residents.has("sailor"):
		if story.state.events.get("rashed_awake", false):
			var coral := available_dialogue(["rashed_pearl","rescue","coral_truth","reckoning","pearl_purpose"] if state_after_rescue() else ["rashed_coral","rescue"])
			if coral != "": return coral
		var topic := home_conversation()
		if topic != "":
			return topic
	var options: Array = []
	if residents.has(actor_id): options = residents[actor_id].definition.talk
	elif actor_id == "waiting_woman":
		options = ["woman_waiting", "alya_burial_lead", "alya_savings_return", "alya_memory","alya_after_night", "alya_ordinary"]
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
			"crew_context": return "Tell Salem about the dream"
			"salem_diving_cord": return "Show Salem the diving cord"
			"sailor_dream": return "Ask what Rashed remembers"
			"merchant_clue": return "Ask about the old pearl"
			"reckoning": return "Ask about the two cups"
			"pearl_purpose": return "Ask why he came back"
			"rescue": return "Ask about the cut lashings"
			"coral_truth": return "Ask about the coral"
			"identify_pearl": return "Show the pearl to Salem"
			"rashed_pearl": return "Show Rashed the pearl"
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

	if story.world.zone_id == "merchant":
		var dug: bool = story.state.environment.get(pearl.id,false)
		add_prop("shell_marker",pearl.at)
		set_point(pearl.id,pearl.at,"Excavated sand" if dug else ("Dig beside the shell stone" if has_shovel() else pearl.label),false)
	elif story.world.zone_id == "merchant_store":
		add_prop("shell_marker",[204,103])
		set_point("pearl_box",[204,103],"Examine the old pearl box")

func add_prop(id: String, at: Array) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = StringName(id)
	sprite.texture = load("res://assets/investigation/%s.%s" % [id,"svg" if id=="shell_marker" else "png"])
	sprite.position = EVENT.point(at)
	props.add_child(sprite)
	return sprite

func interact(id: String) -> bool:
	if id == "pearl_box":
		story.state.discover("shell_cache")
		story.ui.notify("Empty. The note reads: “My finest pearl rests beneath the shell stone outside.”")
		return true
	if id == pearl.id:
		if story.state.environment.get(id,false): story.ui.notify("I already dug here.")
		elif not has_shovel(): story.ui.notify(pearl.hint)
		elif not _digging: dig(pearl)
		return true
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
		else:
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
	reveal.texture = load("res://assets/investigation/%s.%s" % [spot.find,"svg" if spot.id==pearl.id else "png"])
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

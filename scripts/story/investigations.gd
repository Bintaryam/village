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
	visitor = null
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
	if story.world.zone_id == "village":
		set_point("falcon_scene",[393,377],"Look by the brazier",false)
	if story.world.zone_id == "weaver":
		set_point("basket_scene",[138,137],"Look at the date basket",false)
	if story.world.zone_id == "pearl_family":
		set_point("dukhoon",[235,108],"Notice the incense",false)

func populate() -> void:
	_populated = true
	var zone_id: String = story.world.zone_id
	for person: Dictionary in data.residents:
		if person.zone == zone_id: add_resident(person)
	if zone_id == data.sailor.home and progress() >= 1:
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
				if story.world.zone_id == data.sailor.home and not residents.has("sailor"):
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

const WALK := [[650,621],[647,590],[608,546],[568,517],[532,514],[414,513],[407,382],[339,380],[339,352]]
var trail := 0.0
var shadow: Polygon2D
var visitor: Node2D

func follow_jasmine(delta: float) -> void:
	var clock: RefCounted = story.foundation.clock
	var state: RefCounted = story.state
	var player: Vector2 = story.world.player.position
	var eligible: bool = state.has_discovery("night_path") and clock.is_night() and not state.has_discovery("night_reveal")
	if story.world.zone_id=="weaver":
		if not eligible or trail<1:
			if is_instance_valid(visitor): visitor.hide()
			if is_instance_valid(shadow): shadow.hide()
			return
		if not is_instance_valid(visitor):
			visitor = NPC.instantiate()
			var profile: Dictionary = story.characters.waiting_woman.duplicate()
			profile.id = "waiting_woman"
			profile.label = "Alya"
			visitor.configure(profile)
			story.world.zone.get_node("Foreground").add_child(visitor)
			shadow = Polygon2D.new()
			shadow.color = Color("291c43cb")
			story.world.zone.add_child(shadow)
			story.ui.notify("Not the Dukhoon from home. This fragrance is sharper." if state.events.get("dukhoon_known",false) else "A sharp perfume. The yard has gone very still.")
		var at := Vector2(242,121)
		visitor.pose(at,Vector2.RIGHT+at,delta)
		shadow.position = at
		var end := (player-at).limit_length(41)+Vector2(0,sin(active_time*4)*4)
		shadow.polygon = PackedVector2Array([Vector2(-4,0),Vector2(4,0),end+Vector2(6,-4),end+Vector2(-4,-6)])
		if player.distance_to(at)<37 and delta>0:
			state.environment.perfume_night = clock.night_id()
			story.start_dialogue("night_voice")
		return
	if story.world.zone_id!="village": return
	var actor: Node2D = story.event.actors.get("waiting_woman")
	if not is_instance_valid(actor): return
	actor.visible = not (clock.is_night() and state.environment.get("perfume_night",-999)==clock.night_id())
	if not eligible:
		trail = 0
		state.environment.erase("jasmine_trail")
		return
	var at := EVENT.path_at(WALK,trail)
	if player.distance_to(at)<80 and delta>0 and trail<1:
		if trail==0: story.ui.notify("A perfume I don’t know. Alya is walking inland.")
		trail = minf(1,trail+delta/16)
		state.environment.jasmine_trail = trail
		state.environment.jasmine_night = clock.night_id()
		if trail==1: story.ui.notify("She slipped into Aisha’s courtyard.")
	actor.pose(at,EVENT.path_at(WALK,trail+.01),delta)
	actor.visible = trail<1

func advance_keeper(delta: float) -> void:
	var env: Dictionary = story.state.environment
	env.keeper_walk = minf(1.0,float(env.get("keeper_walk",0.0))+delta/5.0)

func animal_count() -> int:
	return 5 if story.foundation.clock.period() == "Midday" else 6

func rest_remaining() -> float:
	var duration := rest_override if rest_override > 0.0 else float(data.sailor.rest_minutes)
	var start := float(story.state.environment.get("rashed_rest_started",story.foundation.clock.minutes))
	return maxf(0.0, duration - maxf(0.0,story.foundation.clock.minutes-start))

func advance_rest(game_minutes: float) -> void:
	var state: RefCounted = story.state
	if not state.events.get("rashed_resting", false) or game_minutes <= 0.0:
		return
	state.environment.rashed_rest_elapsed = maxf(0,story.foundation.clock.minutes - state.environment.get("rashed_rest_started",story.foundation.clock.minutes))
	if rest_remaining() <= 0.0:
		state.events.rashed_resting = false
		state.events.rashed_awake = true
		story.save_checkpoint()

func home_conversation() -> String:
	return talk("sailor")

func dialogue_started(id: String) -> void:
	var shown: String = story.content.dialogues[id].get("on_start_event", "")
	if not shown.is_empty():
		story.state.events[shown] = true
	if id == "work_song": story.play("motif",-22)
	if id == "sailor_awake": story.play("pour",-23)
	if id in ["basket","sort","well_story","sailor_awake","donkey_feed"]:
		var textures := {"basket":"basket","sort":"rope","well_story":"jar_glaze","sailor_awake":"dallah","donkey_feed":"basket"}
		var prop := Sprite2D.new()
		prop.texture = load("res://assets/furniture/"+textures[id]+".png")
		prop.position = story.world.player.position+Vector2(9,-6)
		prop.z_index = 2
		story.world.zone.add_child(prop)
		var lift := prop.create_tween()
		lift.tween_property(prop,"position:y",prop.position.y-6,.35)
		lift.tween_property(prop,"rotation",.25,.25)
		lift.tween_property(prop,"rotation",0,.3)
		story.ui.conversation_finished.connect(func(_key):
			if is_instance_valid(prop): prop.queue_free(),CONNECT_ONE_SHOT)
	if id == "identify_pearl": story.state.events.pearl_shown_salem = true
	if id == "sailor_refusal":
		story.state.events.rashed_visited = true
		begin_rest()

func begin_rest() -> void:
	if story.state.events.get("rashed_awake",false) or story.state.events.get("rashed_resting",false): return
	story.state.events.rashed_resting = true
	story.state.environment.rashed_rest_started = story.foundation.clock.minutes
	story.state.environment.rashed_rest_elapsed = 0.0
	story.state.environment.rashed_deadline = story.foundation.clock.minutes + rest_remaining()

const TOPICS := {
	"fisherman":["identify_pearl","merchant_clue","salem_doubt","salem_expedition","sort","work_song","sea_tale","salem_diving_cord","crew_context","salem_coral"],
	"sailor":["reckoning","rescue","sailor_awake","basket","sailor_salem","sailor_dream","float","thanks","rashed_coral","sailor_evidence"],
	"waiting_woman":["woman_waiting","alya_burial_lead","alya_savings_return","alya_memory","alya_after_night"],
	"woman_question":["aisha_shovel","family","family_return"],
	"villager_space":["well_story","perfume","trade_story","hamad_greeting"],
	"man_waiting":["rumour"], "child_question":["boy","reply","midday_heat"], "keeper":["obaid_memory","keeper_hello","donkey_feed"]
}

func topics(actor: String) -> Array:
	var state: RefCounted = story.state
	if actor=="waiting_woman" and state.has_discovery("night_reveal"): return ["alya_after_night"]
	if actor=="sailor":
		if not residents.has(actor): return ["sailor_rest"]
		if not state.events.get("rashed_awake",false):
			return ["sailor_resting" if state.conversations.get("sailor_refusal",false) else "sailor_refusal"]
	var result := []
	for id: String in TOPICS.get(actor,[]):
		if state.conversations.get(id,false): continue
		if state.allowed(story.content.dialogues[id]): result.append(id)
	return result

func fallback(actor: String) -> String:
	match actor:
		"fisherman":
			if story.state.has_discovery("doubt"): return "salem_guard"
			return "salem_wait"
		"sailor":
			if story.state.has_discovery("confession"): return "guarded"
			if story.state.has_discovery("rescue_account"): return "uneasy"
			return "sailor_home"
		"waiting_woman": return "alya_after_night" if story.state.has_discovery("night_reveal") else "alya_ordinary"
		"woman_question": return "aisha_repeat"
		"villager_space": return "elder_rest"
	return residents[actor].definition.talk[-1] if residents.has(actor) else ""

func talk(actor: String) -> String:
	var choices := topics(actor)
	return choices[0] if choices.size() else fallback(actor)

func conversation_prompt(actor: String, label: String) -> String:
	var options := topics(actor)
	if options.size()>1: return label+" · Talk"
	if options.size(): return story.content.dialogues[options[0]].get("topic",label)
	return label

func converse(actor: String) -> void:
	var options := topics(actor)
	if options.size()<2:
		story.start_dialogue(talk(actor))
		return
	var rows := []
	for id: String in options:
		rows.append(story.foundation.row("topic:"+id,story.content.dialogues[id].get("topic","Talk")))
	story.foundation.open_panel(story.person_name(actor),rows)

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
		if not has_shovel() and story.state.has_discovery("aisha_shovel"):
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

	if story.world.zone_id == "merchant" and story.state.has_discovery("shell_cache"):
		var dug: bool = story.state.environment.get(pearl.id,false)
		add_prop("shell_marker",pearl.at)
		set_point(pearl.id,pearl.at,"Excavated sand" if dug else ("Dig beside the shell stone" if has_shovel() else pearl.label),false)
	elif story.world.zone_id == "merchant_store":
		set_point("pearl_box",[204,95],"Examine the pearl box" if story.state.has_discovery("merchant_clue") else "Storage box",false)

func add_prop(id: String, at: Array) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = StringName(id)
	sprite.texture = load("res://assets/investigation/%s.%s" % [id,"svg" if id=="shell_marker" else "png"])
	sprite.position = EVENT.point(at)
	props.add_child(sprite)
	return sprite

func interact(id: String) -> bool:
	var state: RefCounted = story.state
	if id == "well" and settled():
		story.play("pour",-20)
		state.events.tawi_drawn = true
		story.ui.notify("The worn rope slips through my hands. The water is cold.")
		story.save_checkpoint()
		return true
	if id in ["falcon_scene","basket_scene"]:
		if settled() and not state.events.get("theft",false):
			var topic := "falcon_joke" if id=="falcon_scene" else "basket_joke"
			if story.start_dialogue(topic): return true
		story.ui.notify("A falcon rests on the wall." if id=="falcon_scene" else "Soft dates in a palm-frond basket.")
		return true
	if id == "dukhoon":
		state.events.dukhoon_known = true
		story.ui.notify("Dukhoon. The incense has settled into the folded cloth beside the burner.")
		story.save_checkpoint()
		return true
	if id == "pearl_box":
		if story.state.environment.get(pearl.id,false): story.ui.notify("The box is empty.")
		elif not story.state.has_discovery("merchant_clue"): story.ui.notify("A little box with a faded lining.")
		else:
			story.state.discover("shell_cache")
			story.ui.notify("Sand in the lining. Shell grit too, like the loose patch beside the shell stone just outside.")
		return true
	if id == pearl.id and story.state.has_discovery("shell_cache"):
		if story.state.environment.get(id,false): story.ui.notify("I already dug here.")
		elif not has_shovel(): story.ui.notify(pearl.hint)
		elif not _digging: dig(pearl)
		return true
	if id == "shovel" and story.world.zone_id == data.shovel.zone and story.state.has_discovery("aisha_shovel"):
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
	if spot.id==pearl.id and not story.state.has_discovery("shell_cache"): return
	if story.state.environment.get(spot.id, false): return
	story.state.environment[spot.id] = true
	if spot.has("item"): story.foundation.storage.add(spot.item)
	story.state.discover(spot.memory)

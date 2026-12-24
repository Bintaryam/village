extends Node2D
## The optional dock visit has its own zone and recovery rules.
const NPC := preload("res://scenes/npc/npc.tscn")
const SURFACE := preload("res://scripts/story/sea_surface.gd")
const DOCK := Vector2(704,465)
const RASHED_DOCK := Vector2(722,463)
const SEA_RASHED := Vector2(350,160)
const HANDOFF := Vector2(334,160)
const SEA_POINTS := {
	"final_juma":[157,154], "final_bilal":[216,169], "final_majid":[273,154],
	"final_handoff":[334,160], "final_exit":[83,160]
}
const MEMORIES := {
	"final_juma":"Rashed: That’s Juma. He carved a comb for his daughter.",
	"final_bilal":"Rashed: Bilal. His mother kept patching that cap.",
	"final_majid":"Rashed: Majid. He used to wake us by tapping his cup on the rail."
}
const PRESENCE := preload("res://assets/investigation/presence.png")
const TRANSFORMATION := preload("res://assets/investigation/transformation.png")
var story: Node2D
var departure: Node2D
var presence: Sprite2D
var pearl_light: Sprite2D
var cinematic := false
var skip := false

func active() -> bool:
	return story.world.zone_id == "final_sea"

func has_pearl() -> bool:
	return story.state.environment.get("pearl_cache",false) and not flag("pearl_spent")

func flag(id: String) -> bool:
	return story.state.events.get(id,false)

func on_zone() -> void:
	departure = null
	presence = null
	pearl_light = null
	var world: Node2D = story.world
	if active():
		var water := Node2D.new()
		water.set_script(SURFACE)
		water.z_index = -1
		world.zone.add_child(water)
		add_rashed(SEA_RASHED)
		if not flag("pearl_spent"):
			presence = Sprite2D.new()
			presence.texture = PRESENCE
			presence.position = Vector2(438,150)
			world.zone.add_child(presence)
			pearl_light = Sprite2D.new()
			pearl_light.texture = preload("res://assets/investigation/last_pearl.svg")
			pearl_light.position = SEA_RASHED + Vector2(9,-14)
			pearl_light.scale = Vector2(.55,.55)
			world.zone.add_child(pearl_light)
		for id: String in SEA_POINTS:
			var label: String = {"final_juma":"Look over the rail","final_bilal":"Look into the water","final_majid":"Look over the rail","final_handoff":"Speak to Rashed","final_exit":"Return to the village"}[id]
			story.investigations.set_point(id,SEA_POINTS[id],label,false)
	elif world.zone_id == "village" and flag("finale_agreed") and not flag("transformation_completed"):
		add_rashed(RASHED_DOCK)
		if flag("pearl_spent"):
			finish_ending.call_deferred()
		elif has_pearl():
			story.investigations.set_point("final_enter",[722,463],"Open the crossing with Rashed",false)

func add_rashed(at: Vector2) -> void:
	departure = NPC.instantiate()
	var profile: Dictionary = story.characters.sailor.duplicate(true)
	profile.id = "sailor"
	profile.label = story.person_name("sailor")
	departure.configure(profile)
	story.world.zone.get_node("Foreground").add_child(departure)
	departure.pose(at,at+Vector2.RIGHT,0)

func tick() -> void:
	if not active() or story.world._transitioning or story.ui.mode != "": return
	if story.world.player.position.x < 90: leave()

func interact(id: String) -> bool:
	if id in MEMORIES and active():
		story.state.discover(id)
		story.ui.notify(MEMORIES[id])
		return true
	match id:
		"final_enter":
			story.foundation.confirm("final_crossing","Cross with Rashed?")
		"final_handoff":
			request_handoff()
		"final_exit":
			leave()
		_:
			return false
	return true

func enter() -> void:
	var world: Node2D = story.world
	if world._transitioning or world.zone_id != "village" or world.player.position.distance_to(RASHED_DOCK)>28:
		return
	if not (flag("finale_agreed") and flag("pearl_identified") and has_pearl()): return
	world._transitioning = true
	world.player.movement_enabled = false
	story.audio.fade_village()
	await world._fade_to(1.0,.55).finished
	world.open_zone("final_sea")
	world.player.movement_enabled = false
	story.state.events.final_sea_entered = true
	story.state.discover("final_sea_visit")
	await world._fade_to(0.0,.62).finished
	unlock()

func request_handoff() -> void:
	if not active() or story.world.player.position.distance_to(HANDOFF)>28: return
	if flag("pearl_spent"):
		story.ui.notify("The light is gone. The way back is along the dock.")
		return
	if not story.state.has_discovery("final_context"):
		if not story.start_dialogue("sea_context"):
			story.ui.notify("Look over the rails. Rashed recognizes the people in the water.")
		return
	story.foundation.confirm("release_pearl","Hand over the pearl? Only one can leave.")

func release() -> void:
	var world: Node2D = story.world
	if not active() or world._transitioning or world.player.position.distance_to(HANDOFF)>28: return
	if not (has_pearl() and flag("final_sea_entered") and story.state.has_discovery("final_context")): return
	# Persist both flags and the eyewitness entry in the same snapshot.
	world._transitioning = true
	world.player.movement_enabled = false
	story.state.events.pearl_handoff = true
	story.state.events.pearl_spent = true
	story.state.discover("final_choice")
	story.foundation.save_at("final_sea",Vector2(334,160))
	story.ui.notify("Rashed turns toward her. The light goes out. The others keep swimming.")
	var extinguish := create_tween().set_parallel(true)
	for sprite in [presence,pearl_light]:
		if is_instance_valid(sprite):
			extinguish.tween_property(sprite,"modulate:a",0.0,1.4)
	if extinguish.is_running(): await extinguish.finished
	unlock()

func leave() -> void:
	var world: Node2D = story.world
	if not active() or world._transitioning: return
	world._transitioning = true
	world.player.movement_enabled = false
	await world._fade_to(1.0,.52).finished
	world._install_zone(world._read_zone("village"),DOCK,Vector2.RIGHT)
	world.player.movement_enabled = false
	story.foundation.save_at("village",DOCK)
	await world._fade_to(0.0,.6).finished
	unlock()
	if flag("pearl_spent"): finish_ending()

func finish_ending() -> void:
	var world: Node2D = story.world
	if world._transitioning or world.zone_id != "village" or not flag("pearl_spent") or flag("transformation_completed"): return
	world._transitioning = true
	world.player.movement_enabled = false
	var had_touch: bool = world._touch.visible
	world._touch.hide()
	story.ui.cinematic = true
	story.ui.quiet_scene = true
	story.ui.queue_redraw()
	cinematic = true
	skip = false
	if is_instance_valid(departure): departure.hide()
	var figure := Sprite2D.new()
	figure.texture = TRANSFORMATION
	figure.hframes = 6
	figure.position = RASHED_DOCK + Vector2(0,-16)
	figure.z_index = 5
	world.zone.add_child(figure)
	await beat(.85)
	for frame in range(1,6):
		if skip: break
		figure.frame = frame
		if frame >= 4: figure.position.x += 8
		await beat(.26)
	if not skip:
		var sink := create_tween().set_parallel(true)
		sink.tween_property(figure,"position",figure.position+Vector2(21,7),.65)
		sink.tween_property(figure,"modulate:a",0.0,.65)
		await beat(.65)
	figure.queue_free()
	await beat(1.1)
	await world._fade_to(1.0,.38).finished
	cinematic = false
	story.ui.cinematic = false
	story.ui.quiet_scene = false
	story.state.events.transformation_completed = true
	story.state.events.game_completed = true
	story.state.discover("last_shore")
	story.foundation.save_at("village",DOCK)
	unlock()
	world._touch.visible = had_touch
	story.foundation.show_credits()
	# The fade remains behind the credits, then lifts on the village.
	await world._fade_to(0.0,.5).finished

func beat(seconds: float) -> void:
	var until := Time.get_ticks_msec()+roundi(seconds*1000)
	while not skip and Time.get_ticks_msec()<until:
		await get_tree().process_frame

func unlock() -> void:
	story.world._transitioning = false
	story.world.player.movement_enabled = story.ui.mode == ""
	story.save_checkpoint()

func _input(input: InputEvent) -> void:
	if not cinematic: return
	if (input is InputEventKey and input.pressed and not input.echo and input.keycode in [KEY_SPACE,KEY_E,KEY_ESCAPE]) or (input is InputEventScreenTouch and input.pressed) or (input is InputEventMouseButton and input.pressed):
		skip = true
		get_viewport().set_input_as_handled()

extends SceneTree
var world
var story
var branch
var foundation
var failures: Array[String] = []

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	world = load("res://scenes/world/world.tscn").instantiate()
	root.add_child(world)
	await process_frame
	story = world.story
	foundation = story.foundation
	branch = story.investigations
	world.open_zone("village")
	check(branch.residents.is_empty() and branch.donkeys.is_empty(), "Empty before the gathering")
	world.move_player_to(Vector2(728,465))
	world.player.velocity = Vector2.RIGHT * 74
	branch.sea.tick()
	check(world.zone_id=="village" and not world._transitioning, "Dock threshold inactive before gathering")
	world.move_player_to(Vector2(584,470))
	world.player.velocity = Vector2.ZERO
	story.state.events["shoreline_gathering.started"] = true
	story.state.events["shoreline_gathering.completed"] = true
	story.state.arrival = 12
	story.state.dispersal = 18
	branch.on_zone()
	check(branch.residents.has("keeper") and branch.donkeys.size()==6,"Post-gathering village repopulates")
	var geometry: Dictionary = world._read_zone("village")
	for i in range(61):
		var point: Vector2 = story.EVENT.path_at(branch.data.sailor.route,float(i)/60.0)
		for rectangle: Array in geometry.solids:
			check(not Rect2(rectangle[0],rectangle[1],rectangle[2],rectangle[3]).grow(2).has_point(point),"Rashed’s route clears village solids")
	check(not story.state.has_discovery("count_six"),"Visibility alone doesn't log an animal count")
	foundation.clock.set_hour(8)
	branch.interact("donkey_count")
	check(story.state.has_discovery("count_six"),"Ordinary six-donkey observation")
	foundation.clock.set_hour(12)
	branch.tick(0,false)
	check(not branch.donkeys[5].visible and branch.animal_count()==5,"Only five donkeys at Al Gayla")
	branch.interact("donkey_count")
	check(story.state.has_discovery("count_midday"),"Separate comparison observation")
	check(not story.state.allowed(story.content.dialogues.sailor_evidence),"Evidence reply starts unavailable")
	branch.interact("sailor_bundle")
	check(not story.state.has_discovery("sailor_bundle"),"Shovel required")
	world.open_zone("fisher","view")
	branch.interact("shovel")
	world.open_zone("village")
	branch.interact("sailor_bundle")
	await pause(.8)
	check(story.state.has_discovery("sailor_bundle") and foundation.storage.quantities.is_empty(),"Owned evidence stays separate from collectible storage")
	branch.interact("loose_button")
	await pause(.8)
	branch.interact("loose_button")
	check(foundation.storage.quantities.get("pewter_button",0)==1,"Unclaimed find goes into storage once")
	check(story.state.allowed(story.content.dialogues.sailor_evidence),"Physical evidence unlocks response without clue dialogue")
	story.state.environment.sailor_rest = 25
	branch.tick(13,true)
	world.open_zone("fisher","view")
	check(branch.residents.has("sailor") and branch.talk("sailor")=="sailor_refusal","Rashed settles at home and asks to rest")
	var before_rest: float = foundation.clock.minutes
	check(story.start_dialogue("sailor_refusal"),"First visit starts refusal")
	await pause(.3)
	check(foundation.clock.minutes == before_rest and branch.rest_remaining() == 90.0,"Dialogue pauses clock and rest")
	story.ui.advance()
	story.ui.advance()
	check(story.state.events.get("rashed_resting",false),"Rest remains active after refusal")
	branch.advance_rest(30.0)
	var resting: Dictionary = story.state.snapshot(world.zone_id,world.player.position)
	story.state.environment.erase("rashed_rest_elapsed")
	check(not story.state.load_snapshot(resting).is_empty() and is_equal_approx(branch.rest_remaining(),60.0),"Rest survives a snapshot reload")
	branch.advance_rest(60.0)
	check(branch.home_conversation()=="sailor_awake","Rashed wakes without Salem")
	story._conversation_finished("sailor_awake")
	check(branch.home_conversation()=="sailor_dream","Dream available after awake conversation")
	story._conversation_finished("salem_expedition")
	check(branch.home_conversation()=="sailor_salem","Salem account unlocks separate reply")
	story._conversation_finished("sailor_salem")
	check(branch.home_conversation()=="sailor_dream","Salem reply does not consume dream")
	story._conversation_finished("sailor_dream")
	check(story.state.has_discovery("deck_dream") and not story.state.discover("deck_dream"),"Dream discovery is deduplicated")
	check(branch.talk("sailor")=="sailor_evidence","Earlier evidence remains available")
	check(story.start_dialogue("sailor_evidence"),"Starts the unlocked conversation")
	story.ui.advance()
	check(story.ui.line_index==0 and story.ui.dialogue_text.visible_characters==-1,"First press instantly completes typewriter")
	story.ui.wait = 0
	story.ui.advance()
	check(story.ui.mode=="" and story.state.has_discovery("sailor_evidence"),"Second press advances and records response")
	check(branch.talk("sailor")=="sailor_after_evidence","Repeat response after evidence")
	world.open_zone("village")
	world.move_player_to(Vector2(728,465))
	world.player.velocity = Vector2.RIGHT * 74
	foundation.clock.frozen = true
	var time: float = foundation.clock.minutes
	branch.sea.tick()
	await pause(1.8)
	check(world.zone_id=="endless_sea" and world.player.movement_enabled,"Walking into threshold enters controllable dock")
	check(not story.state.has_discovery("endless_sea"),"Discovery waits for return")
	check(not foundation.stable(),"No persistent save from the liminal scene")
	check(foundation.clock.minutes==time,"Sea preserves entry time")
	world.move_player_to(Vector2(114,160))
	await pause(1.9)
	check(world.zone_id=="village" and world.player.position.x<725,"Returning lands outside threshold")
	check(story.state.events.get("endless_sea.completed",false) and story.state.has_discovery("endless_sea"),"One-time dock event is recorded on return")
	check(story.state.entries[-1].game_time==foundation.clock.stamp(),"Discovery stamped with the entry time")
	world.move_player_to(Vector2(728,465))
	world.player.velocity = Vector2.RIGHT * 74
	branch.sea.tick()
	check(not world._transitioning,"Dock remains normally accessible")
	var snapshot: Dictionary = foundation.capture()
	check(foundation.apply_snapshot(snapshot),"Round-trip populated village save")
	check(story.state.environment.shovel and foundation.storage.quantities.pewter_button==1,"Shovel, digs and collection persist")
	world.queue_free()
	await process_frame
	for failure in failures: push_error(failure)
	if failures.is_empty(): print("Investigations passed: independent branches, evidence, counts, typing, return, time, storage and replay protection.")
	quit(0 if failures.is_empty() else 1)

func pause(seconds: float) -> void:
	await create_timer(seconds).timeout

func check(value: bool, description: String) -> void:
	if not value: failures.append(description)

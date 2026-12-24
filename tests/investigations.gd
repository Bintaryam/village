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
	check(branch.residents.is_empty() and branch.donkeys.size()==6, "Empty before the gathering")
	check(not branch.props.has_node("aisha_sign"), "No permanent plaques")
	for spot: Dictionary in branch.data.burials:
		check(branch.props.has_node(spot.id) and story._points.has(spot.id), "Clue exists from the start: " + str(spot.id))
		var at: Vector2 = story.EVENT.point(spot.at)
		world.move_player_to(at + Vector2(-18, 0))
		story._update_nearest()
		check(story.nearest == spot.id and not story._marker.visible, "Clue is within approach range with no floating marker: " + str(spot.id))
	world.open_zone("weaver","view")
	check(branch.props.has_node("shovel") and not branch.has_shovel(), "The shovel is visible from the start")
	world.open_zone("village")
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
	check_legacy_save()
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
	check(story.ui.toast.contains("shovel"), "Approaching loose sand tells the player which tool is needed")
	world.open_zone("weaver","view")
	branch.interact("shovel")
	world.open_zone("village")
	branch.interact("sailor_bundle")
	await pause(1.6)
	check(story.state.has_discovery("sailor_bundle") and foundation.storage.quantities.is_empty(),"Owned evidence stays separate from collectible storage")
	branch.interact("shell_fossil")
	await pause(1.6)
	branch.interact("shell_fossil")
	check(foundation.storage.quantities.get("shell_fossil",0)==1,"Unclaimed find goes into storage once")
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
	await check_buried_things()
	world.move_player_to(Vector2(728,465))
	world.player.velocity = Vector2.RIGHT * 74
	foundation.clock.frozen = true
	var time: float = foundation.clock.minutes
	branch.sea.tick()
	await pause(1.8)
	check(world.zone_id=="endless_sea" and world.player.movement_enabled,"Walking into threshold enters controllable dock")
	check(not story.state.has_discovery("endless_sea_swimmers"),"Discovery waits for return")
	check(not foundation.stable(),"No persistent save from the liminal scene")
	check(foundation.clock.minutes==time,"Sea preserves entry time")
	world.move_player_to(Vector2(114,160))
	await pause(1.9)
	check(world.zone_id=="village" and world.player.position.x<725,"Returning lands outside threshold")
	check(story.state.events.get("endless_sea.completed",false) and story.state.has_discovery("endless_sea_swimmers"),"One-time dock event is recorded on return")
	check(story.state.entries[-1].game_time==foundation.clock.stamp(),"Discovery stamped with the entry time")
	world.move_player_to(Vector2(728,465))
	world.player.velocity = Vector2.RIGHT * 74
	branch.sea.tick()
	check(not world._transitioning,"Dock remains normally accessible")
	var snapshot: Dictionary = foundation.capture()
	check(foundation.apply_snapshot(snapshot),"Round-trip populated village save")
	check(story.state.environment.shovel and foundation.storage.quantities.shell_fossil==1,"Shovel, digs and collection persist")
	check(story.state.environment.get("living_coral",false) and story.state.events.get("alya_savings_returned",false), "Coral and ownership persist")
	world.open_zone("fisher_store","view")
	world.move_player_to(Vector2(188,94))
	story.voyage.interact()
	await pause(.9)
	check(world.zone_id=="dhow","Mirror crossing")
	check(foundation.apply_snapshot(foundation.capture()),"Deck reload")
	story.voyage.signal_line("long")
	check(story.voyage.pulls==0,"Wrong signal resets")
	for pull in ["short","long","short"]: story.voyage.signal_line(pull)
	for point in [Vector2(161,106),Vector2(112,122)]:
		world.move_player_to(point)
		story.voyage.interact()
	check(not story.state.allowed(story.content.dialogues.rescue),"Context required")
	story.state.discover("salem_cord_reply")
	check(finish_topic("crew_context"),"Salem connects the evidence")
	world.move_player_to(Vector2(68,108))
	story.voyage.interact()
	await pause(.9)
	check(world.zone_id=="fisher_store" and finish_topic("rescue"),"Safe return and confrontation")
	world.open_zone("dhow","hatch")
	story.voyage.interact()
	await pause(.9)
	check(world.zone_id=="dwelling","Hatch opens after account")
	for point in [Vector2(135,108),Vector2(202,103),Vector2(257,112)]:
		world.move_player_to(point)
		story.voyage.interact()
	check(finish_topic("reckoning") and finish_topic("pearl_purpose") and story.state.has_discovery("pearl_lead"),"Dwelling unlocks lead")
	foundation.developer.begin()
	foundation.developer.chapter("Jasmine night")
	check(world.player.position == Vector2(650,612),"Night checkpoint begins on walkable beach")
	foundation.clock.set_hour(10)
	branch.follow_jasmine(.1)
	check(not story.state.has_discovery("night_reveal"),"Missed night does not mark encounter witnessed")
	foundation.clock.minutes += 1440
	foundation.clock.set_hour(21)
	branch.follow_jasmine(1.0)
	var night_snapshot: Dictionary = foundation.capture()
	var night_trail: float = branch.trail
	check(night_trail>0 and foundation.apply_snapshot(night_snapshot) and is_equal_approx(branch.trail,night_trail),"Following Alya survives a reload on the same night")
	branch.follow_jasmine(17)
	world.move_player_to(Vector2(339,382))
	branch.follow_jasmine(.1)
	check(story.ui.mode=="dialogue","Independent night encounter")
	story.ui.close()
	story._conversation_finished("night_voice")
	check(branch.talk("waiting_woman")=="alya_after_night","Alya has an ordinary conversation after the encounter")
	world.queue_free()
	await process_frame
	for failure in failures: push_error(failure)
	if failures.is_empty(): print("Investigations passed: independent branches, evidence, counts, typing, return, time, storage and replay protection.")
	quit(0 if failures.is_empty() else 1)

func check_legacy_save() -> void:
	var original: Dictionary = foundation.capture()
	story.state.environment.loose_button = true
	story.state.environment.sailor_bundle = true
	story.state.discover("loose_button")
	story.state.discover("sailor_bundle")
	story.state.discover("endless_sea")
	foundation.storage.add("pewter_button")
	var legacy: Dictionary = foundation.capture()
	check(foundation.apply_snapshot(legacy), "An old save with all legacy discoveries still loads")
	check(story.state.environment.loose_button and story.state.environment.sailor_bundle, "Existing excavation flags survive")
	check(foundation.storage.quantities.get("pewter_button",0)==1 and not foundation.storage.quantities.has("shell_fossil"), "An owned pewter button remains a pewter button")
	check(story.state.has_discovery("loose_button") and not story.state.has_discovery("endless_sea_swimmers"), "Earlier witnesses retain their original encounter and collectible history")
	check(foundation.apply_snapshot(original), "Fresh test state restored")

func check_buried_things() -> void:
	# Dig before asking either villager. Ownership is documented only on return.
	branch.interact("alya_savings")
	await pause(1.6)
	check(story.state.has_discovery("alya_savings") and not story.state.has_discovery("three_stones"), "Savings can be found before Alya’s lead")
	check(foundation.storage.quantities.size()==1, "Alya’s gold never goes to the Mandoos")
	check(finish_topic("woman_waiting") and branch.talk("waiting_woman")=="alya_burial_lead", "Alya’s original follow-up leads naturally into the digging branch")
	check(finish_topic("alya_burial_lead") and branch.talk("waiting_woman")=="alya_savings_return", "Alya offers the return after an early dig")
	check(finish_topic("alya_savings_return") and story.state.events.get("alya_savings_returned",false), "Returning the savings records ownership")
	check(not story.start_dialogue("alya_savings_return"), "Savings return cannot be repeated")
	world.open_zone("weaver","view")
	check(branch.talk("woman_question")=="aisha_shovel" and finish_topic("aisha_shovel"), "Borrowing the shovel early does not consume Aisha’s account")
	world.open_zone("village")
	branch.interact("living_coral")
	await pause(1.6)
	check(story.state.has_discovery("living_coral") and not story.state.events.has("coral_shown_salem"), "Finding coral and showing it are separate")
	check(foundation.storage.quantities.size()==1 and not foundation.storage.quantities.has("living_coral"), "Coral is retained evidence rather than collectible loot")
	var found: Dictionary = foundation.capture()
	for order: Array in [["fisherman","sailor"], ["sailor","fisherman"]]:
		check(foundation.apply_snapshot(found.duplicate(true)), "Coral discovery survives loading")
		for actor: String in order:
			var id := "salem_coral" if actor=="fisherman" else "rashed_coral"
			if actor=="sailor": world.open_zone("fisher","view")
			else: world.open_zone("village")
			check(branch.talk(actor)==id, "Coral topic available in either order: "+id)
			check(finish_topic(id), "Coral conversation completes: "+id)
		check(story.state.conversations.salem_coral and story.state.conversations.rashed_coral, "Responses are tracked separately")
		check(story.state.events.coral_shown_salem and story.state.events.coral_shown_rashed, "Actual sharing is recorded")
		check(story.state.has_discovery("living_coral") and not story.state.discover("living_coral"), "Showing coral neither consumes nor duplicates it")
		check(story.state.entries[-1].game_time == foundation.clock.stamp(), "The reaction is stamped in game time")
	world.open_zone("village")
	var normal: Dictionary = foundation.capture()
	foundation.developer.begin()
	foundation.excavation_testing("reset:living_coral")
	check(not story.state.has_discovery("living_coral") and not story.state.events.has("coral_shown_salem"), "Debug reset removes linked coral state")
	foundation.dev_command("exit")
	check(story.state.entries == normal.entries and story.state.environment == normal.environment, "Debug excavation changes do not leak into the normal playthrough")

func finish_topic(id: String) -> bool:
	if not story.start_dialogue(id): return false
	for line: Dictionary in story.content.dialogues[id].lines:
		if story.ui.dialogue_text.visible_characters >= 0:
			story.ui.advance()
		story.ui.wait = 0.0
		story.ui.advance()
	return story.ui.mode == ""

func pause(seconds: float) -> void:
	await create_timer(seconds).timeout

func check(value: bool, description: String) -> void:
	if not value: failures.append(description)

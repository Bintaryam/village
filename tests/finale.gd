extends SceneTree
## Exercise the mandatory route without developer presets or optional discoveries.
var world
var story
var branch
var app
var failures: Array[String] = []

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)

func finish_dialogue() -> void:
	for step in 60:
		if story.ui.mode != "dialogue": return
		story.ui.wait = 0
		story.ui.advance()
	check(false,"Dialogue failed to close")

func talk(actor: String, expected: String) -> void:
	var topic: String = branch.talk(actor)
	check(topic == expected, "Expected %s, offered %s" % [expected, topic])
	check(story.start_dialogue(topic), "Start " + topic)
	finish_dialogue()

func reload_state() -> void:
	var data: Dictionary = JSON.parse_string(JSON.stringify(app.capture()))
	check(app.apply_snapshot(data), "Saved state loads in " + str(data.zone))
	check(world.zone_id == data.zone, "Restore the saved zone")

func visit(at: Vector2) -> void:
	world.move_player_to(at)
	story.voyage.interact()

func reach_lead() -> void:
	world.open_zone("village")
	for house in ["merchant","weaver","fisher"]:
		story.on_travel("village",house)
		story.on_travel(house,"village")
	story.event.tick(12.0,true)
	check(story.start_dialogue("gathering"), "House visits unlock the gathering")
	finish_dialogue()
	story.event.tick(18.0,true)
	branch.tick(30.0,true)
	if not branch.has_shovel():
		talk("waiting_woman","woman_waiting")
		talk("waiting_woman","alya_burial_lead")
		world.open_zone("weaver","view")
		talk("woman_question","aisha_shovel")
		branch.interact("shovel")
		check(story.state.has_discovery("aisha_shovel") and branch.has_shovel(),"Shovel can be borrowed after hearing the clue")
		world.open_zone("village")
	talk("fisherman","salem_expedition")
	branch.interact("sailor_bundle")
	await create_timer(1.6).timeout
	talk("fisherman","salem_diving_cord")
	branch.advance_rest(90.0)
	world.open_zone("fisher","view")
	talk("sailor","sailor_awake")
	talk("sailor","sailor_salem")
	talk("sailor","sailor_dream")
	world.open_zone("village")
	talk("fisherman","crew_context")
	world.open_zone("fisher_store","view")
	visit(Vector2(188,94))
	await create_timer(.9).timeout
	check(world.zone_id=="dhow","Reach the deck")
	visit(Vector2(161,106))
	visit(Vector2(112,122))
	for x in [178,219,178]: visit(Vector2(x,130))
	visit(Vector2(68,108))
	await create_timer(.9).timeout
	world.open_zone("fisher","view")
	talk("sailor","rescue")
	world.open_zone("dhow","hatch")
	story.voyage.interact()
	await create_timer(.9).timeout
	check(world.zone_id=="dwelling","Reach the dwelling")
	for point in [Vector2(135,108),Vector2(202,103),Vector2(257,112)]: visit(point)
	world.open_zone("fisher","view")
	talk("sailor","reckoning")
	talk("sailor","pearl_purpose")
	check(story.state.has_discovery("pearl_lead"),"Pearl lead available")

func dig_cache() -> void:
	world.open_zone("merchant","view")
	world.move_player_to(Vector2(265,135))
	story._update_nearest()
	check(story.nearest=="pearl_cache","Cache approachable in courtyard")
	branch.interact("pearl_cache")
	await create_timer(1.6).timeout
	check(story.state.environment.get("pearl_cache",false),"Persistent pearl evidence")
	check(story.state.has_discovery("pearl_found"),"Discovery registered")
	check(not story.state.events.get("pearl_identified",false),"Possession alone does not identify it")
	check(app.storage.quantities.is_empty(),"Pearl stays out of personal storage")
	reload_state()
	var before: int = story.state.entries.size()
	branch.interact("pearl_cache")
	check(story.ui.mode=="" and story.state.entries.size()==before,"No repeated excavation")

func investigate(early: bool) -> void:
	if early:
		await dig_cache()
		check(not story.start_dialogue("identify_pearl"),"No early identification")
	await reach_lead()
	world.open_zone("village")
	talk("fisherman","merchant_clue")
	if not early:
		world.open_zone("merchant_store","view")
		branch.interact("pearl_box")
		check(story.state.has_discovery("shell_cache"),"Merchant note read")
		await dig_cache()
		world.open_zone("village")
	talk("fisherman","identify_pearl")
	check(story.state.events.get("pearl_identified",false),"Salem identifies the find")
	world.open_zone("fisher","view")
	talk("sailor","rashed_pearl")
	check(story.state.has_discovery("rashed_informed"),"Rashed sees the pearl")
	check(not story.state.events.get("finale_agreed",false),"Conversation alone cannot imply consent")

func play_ending() -> void:
	app.confirm("pearl_agree","Agree to meet at the dock?")
	app.command("cancel")
	check(not story.state.events.get("finale_agreed",false),"Cancel dock agreement")
	app.confirm("pearl_agree","Agree to meet at the dock?")
	app.command("confirm")
	check(story.state.events.get("finale_agreed",false),"Explicit dock agreement")
	world.open_zone("village")
	world.move_player_to(Vector2(704,465))
	story._update_nearest()
	check(story.nearest=="final_enter","Dock interaction is reachable")
	await create_timer(.5).timeout
	story.interact()
	app.command("confirm")
	await create_timer(1.35).timeout
	check(world.zone_id=="final_sea" and story.finale.has_pearl(),"Pearl opens the way without being spent")
	var sea_time: float = app.clock.minutes
	world.move_player_to(Vector2(216,172))
	reload_state()
	check(world.player.position==Vector2(216,172),"Legal position at the rail survives reload")
	await create_timer(.2).timeout
	check(is_equal_approx(app.clock.minutes,sea_time),"Clock stays frozen")
	await story.finale.leave()
	check(world.zone_id=="village" and story.finale.has_pearl(),"Can leave and postpone")
	await story.finale.enter()
	for swimmer in ["final_juma","final_bilal","final_majid"]: story.finale.interact(swimmer)
	world.move_player_to(Vector2(334,160))
	story.finale.request_handoff()
	finish_dialogue()
	check(story.state.has_discovery("final_context"),"Crew evidence leads to Rashed’s choice")
	story.finale.request_handoff()
	app.command("cancel")
	check(story.finale.has_pearl(),"Cancel preserves pearl")
	story.finale.request_handoff()
	app.command("confirm")
	await create_timer(1.55).timeout
	check(not story.finale.has_pearl() and story.state.has_discovery("final_choice"),"One release consumes the pearl")
	reload_state()
	await story.finale.release()
	check(not story.finale.has_pearl(),"Reload cannot restore a spent pearl")
	world._touch.show()
	await story.finale.leave()
	await process_frame
	check(story.finale.cinematic,"Returning starts the transformation")
	var pending: Dictionary = app.capture()
	check(not story.state.events.get("game_completed",false),"The transformation is resumable")
	story.finale.skip = true
	await create_timer(1.1).timeout
	check(story.state.events.get("game_completed",false) and app.panel.title.contains("Last Pearl"),"Completion opens credits")
	app.close_panel()
	check(world._touch.visible,"Credits restore the touch controls")
	reload_state()
	check(story.state.events.get("game_completed",false) and not story.finale.cinematic,"Completed save does not replay release or transformation")
	check(app.apply_snapshot(pending),"Restore interrupted shoreline scene")
	await process_frame
	check(story.finale.cinematic,"Interrupted shoreline scene resumes safely")
	story.finale.skip = true
	await create_timer(1.1).timeout
	check(story.state.events.get("game_completed",false),"Recovered ending completes")

func run() -> void:
	world = load("res://scenes/world/world.tscn").instantiate()
	root.add_child(world)
	await process_frame
	story = world.story
	app = story.foundation
	branch = story.investigations
	story.ui.typewriter = false
	world.open_zone("merchant","view")
	branch.interact("pearl_cache")
	check(not story.state.has_discovery("pearl_found"),"Requires shovel")
	var start: Dictionary = app.capture()
	world.open_zone("weaver","view")
	branch.interact("shovel")
	await investigate(true)
	check(app.apply_snapshot(start),"Rewind for alternate discovery order")
	await investigate(false)
	await play_ending()
	world.queue_free()
	await process_frame
	if failures.is_empty(): print("Finale progression passed.")
	quit(0 if failures.is_empty() else 1)

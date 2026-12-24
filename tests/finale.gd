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
	world.open_zone("weaver","view")
	branch.interact("shovel")
	var start: Dictionary = app.capture()
	await investigate(true)
	check(app.apply_snapshot(start),"Rewind for alternate discovery order")
	await investigate(false)
	world.queue_free()
	await process_frame
	if failures.is_empty(): print("Finale progression passed.")
	quit(0 if failures.is_empty() else 1)

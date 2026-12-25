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
	var topic: String = expected
	check(topic in branch.topics(actor), "Expected %s, offered %s" % [expected, topic])
	check(story.start_dialogue(topic), "Start " + topic)
	finish_dialogue()

func reload_state() -> void:
	var data: Dictionary = JSON.parse_string(JSON.stringify(app.capture()))
	check(app.apply_snapshot(data), "Saved state loads in " + str(data.zone))
	check(world.zone_id == data.zone, "Restore the saved zone")

func visit(at: Vector2) -> void:
	world.move_player_to(at)
	story.voyage.interact()

func route_order(values: Array) -> Array:
	if "--reverse-route" in OS.get_cmdline_user_args():
		values.reverse()
	return values

func run() -> void:
	world = load("res://scenes/world/world.tscn").instantiate()
	root.add_child(world)
	await process_frame
	story = world.story
	branch = story.investigations
	app = story.foundation
	story.ui.typewriter = false
	check(world.zone_id=="dates_sleep","Fresh home")
	world.open_zone("merchant_store","view")
	branch.interact("pearl_box")
	check(not story.state.has_discovery("shell_cache"),"Mundane box")
	world.open_zone("fisher_store","view")
	visit(Vector2(188,94))
	check(not world._transitioning,"Ordinary mirror")
	check(world.player.test_move(world.player.global_transform,Vector2(0,-18)),"Cannot walk behind the mirror")
	for actor in branch.TOPICS:
		for key in branch.TOPICS[actor]:
			check(story.content.dialogues.has(key),"Valid topic "+key)
	world.open_zone("village")
	for house in route_order(["merchant","weaver","fisher"]):
		story.on_travel("village",house)
		story.on_travel(house,"village")
	story.event.tick(12,true)
	check(story.start_dialogue("gathering"),"Opening")
	finish_dialogue()
	story.event.tick(18,true)
	app.clock.minutes = 1432
	branch.tick(30,true)
	talk("fisherman","salem_expedition")
	talk("waiting_woman","woman_waiting")
	talk("waiting_woman","alya_burial_lead")
	world.open_zone("weaver","view")
	check(not story._points.has("shovel"),"Permission required even with lead")
	talk("woman_question","aisha_shovel")
	talk("woman_question","family")
	branch.interact("shovel")
	reload_state()
	check(not story._points.has("shovel") and branch.has_shovel(),"No duplicate shovel")
	world.open_zone("village")
	for id in route_order(["alya_savings","living_coral","sailor_bundle"]):
		branch.interact(id)
		await create_timer(1.65).timeout
		reload_state()
		check(story.state.has_discovery(id),"Dug "+id)
	talk("waiting_woman","alya_savings_return")
	talk("child_question","boy")
	check(not branch.topics("villager_space").has("well_story"),"Draw water before offering it")
	branch.interact("well")
	reload_state()
	check(branch.topics("villager_space").has("well_story"),"Tawi activity survives reload")
	talk("villager_space","well_story")
	talk("villager_space","perfume")
	talk("fisherman","sort")
	talk("fisherman","work_song")
	check(story.state.events.get("work_song_heard",false),"Maritime recognition follows completed conversation")
	talk("fisherman","sea_tale")
	talk("fisherman","salem_diving_cord")
	world.open_zone("fisher","view")
	check(branch.rest_remaining()>0,"Rest in progress")
	reload_state()
	app.clock.minutes+=100
	branch.advance_rest(100)
	check(story.state.events.rashed_awake,"Wake across midnight")
	for id in ["sailor_awake","basket","thanks","sailor_salem","sailor_dream","float"]: talk("sailor",id)
	check(not story.state.mirror_ready(),"Missing context")
	world.open_zone("village")
	talk("child_question","reply")
	talk("fisherman","crew_context")
	world.open_zone("fisher_store","view")
	reload_state()
	visit(Vector2(188,94))
	await create_timer(.85).timeout
	check(world.zone_id=="dhow","Mirror")
	reload_state()
	check(not story.voyage.available("turned"),"Premature fragment")
	var fragments := route_order([Vector2(234,96),Vector2(112,122),Vector2(161,106)])
	for at in fragments:
		visit(at)
		reload_state()
	visit(Vector2(195,144))
	check(story.state.has_discovery("turned"),"Independent fragments")
	visit(Vector2(68,108))
	await create_timer(.8).timeout
	check(world.zone_id=="fisher_store","Mirror return")
	world.open_zone("weaver","view")
	talk("woman_question","family_return")
	world.open_zone("fisher","view")
	talk("sailor","rescue")
	world.open_zone("dhow","passage")
	story.voyage.interact()
	await create_timer(.8).timeout
	check(world.zone_id=="dwelling","Passage")
	reload_state()
	for at in route_order([Vector2(135,106),Vector2(202,102),Vector2(257,113)]): visit(at)
	visit(Vector2(191,78))
	check(story.state.has_discovery("pearl_rule"),"Rule learned")
	visit(Vector2(192,137))
	await create_timer(.8).timeout
	check(world.zone_id=="dhow","Safe return")
	world.open_zone("fisher","view")
	talk("sailor","reckoning")
	check(not story.state.allowed(story.content.dialogues.merchant_clue),"Salem needs to hear evidence")
	world.open_zone("village")
	talk("fisherman","salem_doubt")
	talk("fisherman","merchant_clue")
	world.open_zone("merchant_store","view")
	branch.interact("pearl_box")
	world.open_zone("merchant","view")
	reload_state()
	branch.interact("pearl_cache")
	await create_timer(1.7).timeout
	reload_state()
	check(story.finale.has_pearl(),"Pearl persists")
	check(not story.state.has_discovery("count_six") and not story.state.has_discovery("endless_sea_swimmers"),"No optional blockers")
	var legacy: Dictionary = app.capture()
	legacy.erase("narrative")
	var fresh: Dictionary = app.capture()
	check(app.apply_snapshot(legacy) and story.finale.has_pearl() and not story.state.has_discovery("merchant_clue"),"Legacy ownership without false testimony")
	check(app.apply_snapshot(fresh),"Restore")
	world.open_zone("village")
	world.move_player_to(Vector2(716,465))
	await story.finale.enter()
	check(story.finale.active() and story.finale.has_pearl(),"Entry does not spend")
	reload_state()
	await story.finale.leave()
	await story.finale.enter()
	story.finale.interact("rescue_point")
	check(story.finale.stage==0,"Mentor first")
	story.finale.interact("final_juma")
	story.finale.interact("rescue_point")
	for i in range(1,13):
		reload_state()
		check(story.finale.stage==i,"Resume beat "+str(i))
		check(story.finale.has_pearl()==(i<2),"Ownership")
		check(story.finale.flag("pearl_spent")== (i>=3),"Single release")
		if i<12:
			story.finale.elapsed = 20
			await process_frame
			await process_frame
	check(story.finale.flag("game_completed") and app.panel.visible,"Credits")
	app.execute("restart")
	check(world.zone_id=="dates_sleep" and story.state.entries.is_empty() and world.player.visible,"Fresh restart")
	world.queue_free()
	await process_frame
	if failures.is_empty(): print("Narrative 13 fresh route, alternate testimony, mirror, dwelling, pearl, 12 reloads and credits passed.")
	quit(0 if failures.is_empty() else 1)

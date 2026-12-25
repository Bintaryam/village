extends SceneTree
const WORLD := preload("res://scenes/world/world.tscn")
var world
var story
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	world = WORLD.instantiate()
	root.add_child(world)
	current_scene = world
	await steps(3)
	story = world.story
	story.ui.typewriter = false
	world.open_zone("village")
	check(not story.state.allowed({"requires_discoveries":["returned_sailor"]}),"Discovery-conditioned dialogue is initially unavailable")
	check(not story.event.started() and story.event.actors.is_empty(),"Opening is empty")
	var well: Dictionary = story._points.well
	check(story.inspection_text(well)==well.text,"Quiet well before the gathering")
	story.foundation.clock.set_hour(22)
	check(story.inspection_text(well)==well.night,"Night inspection follows game time")
	story.foundation.clock.set_hour(7)
	check(story.prepare(world._read_zone("weaver_family"))==world._read_zone("weaver_family"),"No alternate geometry")
	var life: Node2D = world.zone.get_children().filter(func(node): return node.get_script()==preload("res://scripts/world/village_life.gd"))[0]
	world.move_player_to(life.PERCHES[0])
	life._process(.1)
	check(life.birds[0].z_index==3,"Bird lifts above the roofs")
	world.move_player_to(Vector2(584,470))
	life._process(6.1)
	check(life.birds[0].z_index==0,"Bird lands in ordinary Y sort")
	# Count actual courtyard enter/exit transitions, including rooms and repeat visits.
	await travel("merchant","gate")
	check(story.state.houses.is_empty(),"Entry alone doesn't count as completed visit")
	await travel("merchant_majlis","court")
	await travel("merchant","majlis")
	await travel("village","merchant_gate")
	check(story.state.houses.size()==1,"One compound despite multiple rooms")
	check(ids()==["empty_village"],"First notebook observation")
	await travel("merchant","gate")
	await travel("village","merchant_gate")
	check(story.state.houses.size()==1,"Repeated house ignored")
	await travel("weaver","gate")
	await travel("village","weaver_gate")
	check(not story.event.started(),"Two houses leave village empty")
	await travel("fisher","gate")
	await travel("village","fisher_gate")
	await steps(2)
	check(story.event.started(),"Three distinct completed houses start event")
	check(story.inspection_text(well)==well.arrival,"Well responds to the distant gathering")
	check(story.event.actors.size()==10,"Ten authored villagers")
	check(story.event.boat!=null,"Dhow arrives")
	var village: Dictionary = world._read_zone("village")
	for actor_data: Dictionary in story.content.event.actors:
		for route in [[actor_data.from]+actor_data.via+[actor_data.at],[actor_data.at]+actor_data.after]:
			for sample in range(41):
				var at: Vector2 = story.EVENT.path_at(route,float(sample)/40)
				if at.y<59 or at.y>=627: continue # off-map entrances and exits
				for solid: Array in village.solids:
					check(not Rect2(solid[0],solid[1],solid[2],solid[3]).grow(2).has_point(at),"NPC path avoids solid scenery: %s at %s, solid %s" % [actor_data.id,at,solid])
	var view := Rect2(world._camera.position-Vector2(192,108),Vector2(384,216))
	for actor in story.event.actors.values():
		check(not view.grow(28).has_point(actor.position),"Arrival starts outside view")
	check(not ids().has("shore_gathering"),"No unwitnessed entry")
	story.state.arrival = float(story.content.event.arrival_seconds)
	await steps(2)
	world.move_player_to(Vector2(654,608))
	story.foundation.pause_menu()
	await steps(3)
	check(not ids().has("shore_gathering"),"Paused play does not award shore observations")
	story.foundation.close_panel()
	await steps(3)
	check(ids()==["empty_village","shore_gathering"],"Shore observation registers in range")
	await steps(25)
	check(story.nearest.begins_with("npc:"),"Crowd has nearby interaction")
	key(KEY_E)
	await steps(2)
	check(story.ui.mode=="dialogue" and not world.player.movement_enabled,"Dialogue locks movement")
	var original_position: Vector2 = world.player.position
	Input.action_press("move_right")
	await steps(20)
	check(world.player.position==original_position,"Movement remains locked while talking")
	Input.action_release("move_right")
	# All speakers, the mandatory silence and tap advancement.
	var lines: Array = story.content.dialogues.gathering.lines
	for index in range(lines.size()):
		check(story.ui.line_index==index,"Sequential conversation line")
		if lines[index].has("pause"):
			story.ui.wait = float(lines[index].pause)
			key(KEY_SPACE)
			check(story.ui.line_index==index,"Silence cannot be skipped immediately")
			await steps(102)
		else: await steps(20)
		if index%2==0: tap(Vector2(170,174))
		else: key(KEY_SPACE)
		await steps(2)
	check(story.ui.mode=="" and world.player.movement_enabled,"Dialogue returns control")
	check(story.event.completed() and ids().has("returned_sailor"),"Conversation completion discovery")
	check(story.state.allowed({"requires_discoveries":["returned_sailor"]}),"Learned information unlocks conditional dialogue")
	check(not story.start_dialogue("gathering"),"One-time conversation cannot repeat")
	check(not story.state.discover("returned_sailor"),"Repeated discovery ignored")
	var before: Vector2 = story.event.actors.man_waiting.position
	await steps(75)
	check(story.event.actors.man_waiting.position.distance_to(before)>5,"Crowd disperses gradually")
	var dispersal_save: Dictionary = story.foundation.capture()
	var halfway: Vector2 = story.event.actors.man_waiting.position
	check(story.foundation.apply_snapshot(dispersal_save), "Dispersal snapshot restores")
	check(story.event.actors.man_waiting.position.distance_to(halfway)<2, "Dispersal reload retains walking progress")
	story.state.dispersal = 18
	await steps(2)
	check(story.event.actors.size()==3,"Three relevant villagers remain")
	check(story.event.actors.has("sailor") and story.event.actors.has("fisherman") and story.event.actors.has("waiting_woman"),"Follow-up cast retained")
	# Follow-up order follows the player's choice, never authored entry numbers.
	await followup("waiting_woman")
	await followup("fisherman")
	await followup("sailor")
	check(ids()==["empty_village","shore_gathering","returned_sailor","waiting_return","salem_account"],"Discovery order reflects woman's conversation first")
	await followup("waiting_woman")
	check(ids().back()=="three_stones","Alya’s new conversation records the burial lead")
	await followup("waiting_woman")
	await followup("waiting_woman")
	check(story.state.entries.size()==6,"Repeatable conversation doesn't duplicate notebook")
	# Keyboard and touch notebook, scroll gestures and clean modal control restoration.
	await steps(25)
	key(KEY_J)
	await steps(3)
	check(story.ui.mode=="notebook" and not world.player.movement_enabled,"J opens notebook")
	await steps(15)
	story.ui.book.content_height = 600
	touch(8,Vector2(180,160),true)
	var drag := InputEventScreenDrag.new()
	drag.index = 8
	drag.position = Vector2(180,80)
	drag.relative = Vector2(0,-80)
	root.push_input(drag,true)
	touch(8,Vector2(180,80),false)
	check(story.ui.book.scroll>0,"Notebook supports touch scrolling")
	tap(Vector2(340,28))
	await steps(15)
	check(story.ui.mode=="" and world.player.movement_enabled,"Touch close restores movement")
	tap(Vector2(45,16))
	await steps(15)
	check(story.ui.mode=="notebook","Mobile notebook button opens")
	key(KEY_J)
	await steps(15)
	check(world.player.movement_enabled,"Keyboard closes notebook")
	# Opening a notebook during doorway travel must retain the movement lock.
	world._transitioning = true
	world._travel("fisher","gate")
	await steps(3)
	key(KEY_J)
	await steps(24)
	check(story.ui.mode=="notebook" and not world.player.movement_enabled,"Notebook stays locked across a doorway transition")
	key(KEY_J)
	await steps(15)
	check(world.player.movement_enabled,"Transition modal unlocks cleanly")
	# Independent action finger while the movement pad is held.
	world.open_zone("village")
	world.move_player_to(Vector2(424,379))
	await steps(30)
	var pad: Vector2 = world._touch.get_global_rect().get_center()
	touch(1,pad,true)
	touch(2,Vector2(350,176),true)
	await steps(2)
	check(story.ui.toast.contains("worn rope"),"Existing interaction works with a second touch")
	touch(2,Vector2(350,176),false)
	touch(1,pad,false)
	# Save/reload and invalid checkpoint behavior, including chronological timestamp fields.
	story.state.storage_enabled = true
	story.foundation.saves.enabled = true
	story.save_checkpoint()
	var observed: Array = ids()
	var first_time: float = story.state.entries[0].timestamp
	story.state.entries = []
	check(story.restore(),"Persistent state restores")
	check(ids()==observed and story.state.entries[0].timestamp==first_time,"Order and discovery timestamp persist")
	check(story.event.completed() and story.state.houses.size()==3,"Event and house flags persist")
	var file := FileAccess.open(story.foundation.saves.path("autosave"),FileAccess.WRITE)
	file.store_string('{"version":3,"entries":[]}')
	file.close()
	check(not story.restore(),"Malformed save is ignored safely")
	story.foundation.saves.delete_slot("autosave")
	story.state.storage_enabled = false
	story.foundation.saves.enabled = false
	world.queue_free()
	await steps(4)
	# Fresh run: fallback, no invented observation, and opposite follow-up order.
	world = WORLD.instantiate()
	root.add_child(world)
	current_scene = world
	await steps(3)
	story = world.story
	story.ui.typewriter = false
	check(not story.start_dialogue("fisherman_crew"),"Conditional conversation unavailable early")
	story.state.elapsed = float(story.content.event.fallback_seconds)
	await steps(3)
	check(story.event.started() and story.state.houses.is_empty(),"Time fallback starts gathering indoors")
	check(story.state.entries.is_empty(),"Fallback doesn't invent discoveries")
	check(story.ui.toast != story.content.event.arrival_notice,"An indoor timeout keeps the shoreline cue pending")
	world.open_zone("village")
	await steps(3)
	check(story.ui.toast == story.content.event.arrival_notice,"Opening cue appears after the player returns outside")
	story.state.arrival = 12
	world.move_player_to(Vector2(654,608))
	await steps(3)
	story.start_dialogue("gathering")
	for i in range(7):
		story.ui.wait = 0
		story.ui.advance()
	check(story.event.completed(),"Gathering remains available without house prerequisite")
	await followup("fisherman")
	await followup("waiting_woman")
	check(ids()==["shore_gathering","returned_sailor","salem_account","waiting_return"],"Opposite follow-up order is preserved")
	world.queue_free()
	await steps(4)
	if failures.is_empty(): print("Red Island checks passed: distinct visits, fallback, arrival, dialogue, dispersal, follow-ups, notebook ordering, multi-touch and recovery.")
	else:
		for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)

func travel(id: String, door: String) -> void:
	world._transitioning = true
	await world._travel(id,door)
	await steps(3)

func followup(actor_id: String) -> void:
	story.state.dispersal = 18
	await steps(28)
	var actor: Node2D = story.event.actors[actor_id]
	world.move_player_to(actor.position+Vector2(0,-14))
	await steps(3)
	key(KEY_E)
	await steps(20)
	check(story.ui.mode=="dialogue","Accessible follow-up interaction")
	for line in range(story.ui.definition.get("lines", []).size()):
		await steps(20)
		if story.ui.dialogue_text.visible_characters >= 0:
			tap(Vector2(170,174))
		tap(Vector2(170,174))
		await steps(28)

func ids() -> Array:
	var found: Array = []
	for entry: Dictionary in story.state.entries:
		check(entry.sequence==found.size()+1 and entry.has("timestamp"),"Stable sequence and timestamp")
		found.append(entry.id)
	return found

func key(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	root.push_input(e,true)
	e = InputEventKey.new()
	e.keycode = code
	e.pressed = false
	root.push_input(e,true)

func tap(at: Vector2) -> void:
	touch(9,at,true)
	touch(9,at,false)

func touch(index: int, at: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = at
	e.pressed = pressed
	root.push_input(e,true)

func steps(count: int) -> void:
	for i in range(count): await physics_frame

func check(value: bool, description: String) -> void:
	if not value: failures.append(description)

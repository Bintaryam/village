extends SceneTree
## Developer-only progression checks: output deliberately omits puzzle details.
var world
var adventure
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	world = load("res://scenes/world/world.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	await steps(3)
	adventure = world.adventure
	check(not adventure.other and not adventure.state.entered,"Fresh start")
	# Reach the first reflection and return before making any changes.
	await act("village",Vector2(424,379),"well")
	await steps(120)
	check(adventure.other and adventure.state.entered,"First crossing")
	await act("village",Vector2(424,379),"well")
	await steps(120)
	check(not adventure.other,"Early return")
	# A held interaction key must not retrigger. Mobile action must coexist with movement.
	world.move_player_to(Vector2(682,468))
	await steps(3)
	var touch = world.get_node("HUD/TouchControl")
	var center: Vector2 = touch.get_global_rect().get_center()
	touch_event(1,center,true)
	touch_event(2,Vector2(350,176),true)
	await steps(2)
	check(adventure.state.moored,"Simultaneous interaction finger")
	await steps(40)
	check(adventure.state.moored,"Held touch doesn't repeat")
	touch_event(2,Vector2(350,176),false)
	touch_event(1,center,false)
	await act("village",Vector2(424,379),"well")
	await steps(120)
	# Walk the altered collision surface rather than placing beyond it.
	world.move_player_to(Vector2(723,465))
	Input.action_press("move_right")
	await steps(38)
	Input.action_release("move_right")
	check(world.player.position.x > 765,"Altered surface traversable")
	await steps(3)
	await use("sluice")
	check(adventure.state.water,"Water persists")
	# The unaltered fissure must stop movement and prevent reaching the screen.
	world.open_zone("weaver_family","view")
	world.move_player_to(Vector2(191,134))
	Input.action_press("move_up")
	await steps(30)
	Input.action_release("move_up")
	check(world.player.position.y > 119,"Fissure blocks before change")
	await act("weaver_family",Vector2(247,143),"bowl")
	await steps(120)
	check(not adventure.other,"Local reflection return")
	await act("weaver_family",Vector2(191,137),"rug")
	check(adventure.state.woven,"Shared cloth state")
	await act("weaver_family",Vector2(247,143),"bowl")
	await steps(120)
	world.move_player_to(Vector2(191,134))
	Input.action_press("move_up")
	await steps(32)
	Input.action_release("move_up")
	check(world.player.position.y < 101,"Shared surface crosses safely")
	await steps(3)
	await use("screen")
	check(adventure.state.wind,"Wind state")
	await act("merchant_majlis",Vector2(247,143),"bowl")
	await steps(120)
	check(not adventure.other,"Return before light change")
	await act("merchant_majlis",Vector2(147,80),"shutter")
	# Try all orientations, including wrong ones; no irreversible combinations.
	for i in range(3): await act("merchant_majlis",Vector2(191,115),"tray")
	await act("merchant_majlis",Vector2(247,143),"bowl")
	await steps(120)
	check(adventure._lit(),"Reflected light")
	check(adventure.state.water and adventure.state.wind and adventure.state.moored,"Independent changes survive all crossings")
	# Save/reload states and validate malformed checkpoint recovery.
	adventure._save_enabled = true
	adventure.save_checkpoint()
	var previous: Dictionary = adventure.state.duplicate()
	adventure.state.wind = false
	check(adventure.restore(),"Checkpoint restores")
	check(adventure.state == previous and adventure.other,"Checkpoint includes both realities")
	var file := FileAccess.open(adventure.SAVE_PATH,FileAccess.WRITE)
	file.store_string('{"version":2,"state":{}}')
	file.close()
	check(not adventure.restore(),"Malformed checkpoint rejected")
	adventure._save_enabled = false
	DirAccess.remove_absolute(adventure.SAVE_PATH)
	# Final alignment can be set in advance; completion remains recoverable.
	await act("village",Vector2(460,381),"basin")
	check(adventure.state.spout == 1,"Final physical alignment")
	await act("village",Vector2(460,381),"basin")
	await steps(300)
	check(adventure.state.ended and not adventure.other,"Completed journey")
	check(world.player.movement_enabled,"Free movement after conclusion")
	check(not world.player.test_move(world.player.global_transform,Vector2.ZERO,null,.02,true),"Conclusion landing is clear")
	await act("village",Vector2(424,379),"well")
	await steps(120)
	check(not adventure.other,"Conclusion persists")
	# Every authored zone is safe to assemble in the counterpart, with all door landings clear.
	adventure.state.ended = false
	adventure.other = true
	for path: String in DirAccess.get_files_at("res://data/zones"):
		if not path.ends_with(".json"): continue
		var data: Dictionary = world._read_zone(path.get_basename())
		for entry: Dictionary in data.doors:
			world._install_zone(data,Vector2(entry.arrival[0],entry.arrival[1]))
			await steps(2)
			check(not world.player.test_move(world.player.global_transform,Vector2.ZERO,null,.02,true),"Counterpart doorway clearance")
	world.queue_free()
	await steps(4)
	if failures.is_empty(): print("Adventure checks passed: complete progression, reversibility, simultaneous touch, persistence, recovery, conclusion and counterpart landings.")
	else:
		for failure in failures: push_error(failure)
	quit(0 if failures.is_empty() else 1)

func act(id: String, at: Vector2, key: String) -> void:
	world.open_zone(id,"arrival" if id=="village" else "view")
	world.move_player_to(at)
	await steps(4)
	await use(key)

func use(key: String) -> void:
	check(adventure.nearest == key,"Expected nearby environmental interaction")
	var event := InputEventKey.new()
	event.keycode = KEY_E
	event.pressed = true
	root.push_input(event,true)
	event = InputEventKey.new()
	event.keycode = KEY_E
	event.pressed = true
	event.echo = true
	root.push_input(event,true)
	await steps(28)
	event = InputEventKey.new()
	event.keycode = KEY_E
	event.pressed = false
	root.push_input(event,true)

func touch_event(index: int, at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = at
	event.pressed = pressed
	root.push_input(event,true)

func steps(count: int) -> void:
	for i in range(count): await physics_frame

func check(value: bool, description: String) -> void:
	if not value: failures.append(description)

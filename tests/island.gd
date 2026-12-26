extends SceneTree
## Plays the whole island: every world, everything to find, every rare event, both endings and the saves.
## Run with a disposable XDG_DATA_HOME and RED_ISLAND_SAVE=1. Add `shots=folder` under a display for pictures.
var failures := 0
var world: Node2D
var game: Node
var shots := ""

func check(ok: bool, what: String) -> void:
	if ok: return
	failures += 1
	printerr("FAIL: ",what)

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("shots="): shots = a.trim_prefix("shots=")
	run.call_deferred()

func frames(count: int) -> void:
	for i in count: await process_frame

func until(test: Callable, limit := 2400) -> bool:
	for i in limit:
		if test.call(): return true
		await process_frame
	return false

func playing() -> bool: return await until(func(): return game.mode=="play" and not world._transitioning)

func press(key: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await frames(2)

func touch(at: Vector2) -> void:
	for down in [true,false]:
		var event := InputEventScreenTouch.new()
		event.pressed = down
		event.position = root.get_final_transform()*at
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await frames(3)

func snap(label: String) -> void:
	if shots=="": return
	await frames(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots+"/"+label+".png")

func put(at: Vector2) -> void:
	world.player.place(at)
	world.update_camera()
	await frames(2)

func use(at: Vector2) -> void:
	await put(at)
	await frames(30)
	await press(KEY_E)

## Can the child actually walk from here to there, round everything solid?
func reachable(data: Dictionary, a: Vector2, b: Vector2) -> bool:
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(0,0,int(data.size[0]/4),int(data.size[1]/4))
	grid.cell_size = Vector2(4,4)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for s: Array in data.solids:
		var cells := Rect2i(Vector2i((Vector2(s[0]-3,s[1])/4).ceil()),Vector2i.ZERO).expand(Vector2i((Vector2(s[0]+s[2]+3,s[1]+s[3]+5)/4).floor())).intersection(grid.region)
		grid.fill_solid_region(cells,true)
	var limit := grid.region.size-Vector2i.ONE
	var from := Vector2i(a/4).clamp(Vector2i.ZERO,limit)
	var to := Vector2i(b/4).clamp(Vector2i.ZERO,limit)
	grid.set_point_solid(from,false)
	grid.set_point_solid(to,false)
	return not grid.get_id_path(from,to).is_empty()

func routes() -> void:
	var goals := {
		"sea":[Vector2(716,466),Vector2(712,612),Vector2(462,624),Vector2(335,200),Vector2(508,314),Vector2(643,371),Vector2(509,496),Vector2(204,404),Vector2(604,632),Vector2(339,548)],
		"white":[Vector2(320,196),Vector2(320,396)],"majlis":[Vector2(192,108),Vector2(300,96),Vector2(370,166),Vector2(8,166)],
		"desert":[Vector2(514,308),Vector2(480,362),Vector2(690,430)],"noon":[Vector2(430,132),Vector2(280,274)],
		"washing":[Vector2(1010,150),Vector2(10,160),Vector2(1490,160)],"sky":[Vector2(350,252),Vector2(350,316)],"stairs":[Vector2(192,168)]}
	for id: String in goals:
		var maker: Node2D = game.PLACES[id].new()
		var data: Dictionary = maker.zone_data(id)
		for goal: Vector2 in goals[id]: check(reachable(data,maker.arrive,goal),"%s: no way to %s" % [id,goal])
		maker.free()
	check(reachable(world.read_zone("village"),Vector2(335,213),Vector2(690,615)),"No way from home to the shore")

func run() -> void:
	if OS.get_environment("XDG_DATA_HOME")=="" or not OS.has_environment("RED_ISLAND_SAVE"):
		printerr("Set XDG_DATA_HOME to a disposable folder and RED_ISLAND_SAVE=1")
		quit(1)
		return
	for path in [load("res://scripts/island/save.gd").PATH]:
		for ending in ["",".bak",".tmp"]: DirAccess.remove_absolute(path+ending)
	world = load("res://scenes/world/world.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	await frames(30)
	game = world.game
	check(game.mode=="title","Starts on the title")
	routes()
	seed(3)
	await snap("title")
	await press(KEY_E)
	check(await playing(),"A key begins")
	check(world.zone_id=="dates_sleep" and not game.dreaming,"Wakes at home")
	await snap("home")
	# Walking with keys.
	var from: Vector2 = world.player.position
	Input.action_press("move_right")
	await frames(20)
	Input.action_release("move_right")
	check(world.player.position.x>from.x+5,"The child walks")
	await use(game.MAT)
	check(await playing() and game.dreaming and game.place_id()=="sea","The mat leads down")
	await snap("sea")
	await press(KEY_ESCAPE)
	check(await playing() and not game.dreaming,"One key wakes")
	await use(game.MAT)
	await playing()
	await use(Vector2(716,468))
	check(game.has("lamp"),"The lamp can be taken")
	await put(Vector2(712,612))
	await frames(220)
	check(game.has("wet"),"Standing in the shallows leaves wet feet")
	# Through a door.
	await enter_gate(Vector2(462,609),Vector2(462,624),"white")
	await snap("white")
	game.still = 0
	await put(Vector2(320,200))
	await frames(420)
	await snap("white_parted")
	await press(KEY_E)
	check(game.has("small"),"The crowd makes room for somebody who stands still")
	await leave(Vector2(320,396),"sea")
	await enter_gate(Vector2(643,369),Vector2(643,384),"washing")
	await put(Vector2(1010,152))
	await frames(240)
	await snap("washing")
	await press(KEY_E)
	check(game.has("cloth"),"The white cloth can be taken")
	await leave(Vector2(10,160),"sea")
	await enter_gate(Vector2(335,198),Vector2(335,213),"majlis")
	await put(Vector2(192,108))
	await frames(280)
	check(game.has("static"),"Sitting with the television gives its static")
	for i in 7:
		await put(Vector2(370,166))
		await frames(6)
	check(game.place.loop==7,"The room repeats")
	await put(Vector2(150,150))
	await snap("majlis")
	game.save.data.held = "static"
	await put(Vector2(300,94))
	check(await until(func(): return game.place_id()=="desert" and game.mode=="play"),"Static passes the wall")
	await use(Vector2(514,306))
	check(game.has("cup"),"A cup can be taken")
	await put(Vector2(480,362))
	await frames(330)
	check(game.place.company>.9,"Others arrive for somebody holding a cup")
	await snap("desert")
	await put(Vector2(480,430))
	for y in [450,470,490,510,540,580,600]: await put(Vector2(480,y))
	check(await until(func(): return game.place_id()=="sea" and game.mode=="play"),"The far door is reached by walking away")
	game.go_dream("desert")
	await use(game.PLACES.desert.FLOWERS)
	check(game.has("perfume"),"Flowers can be picked the second time")
	game._duwais_gap = 120.0
	for i in 2000:
		if is_instance_valid(game.duwais): break
		await process_frame
	check(is_instance_valid(game.duwais),"Perfume brings her")
	await snap("duwais")
	# Look at her, look away, look again. Each time she is nearer.
	for i in 8:
		if not game.dreaming or game.mode!="play" or not is_instance_valid(game.duwais): break
		var hers: Vector2 = game.duwais.position
		await put((hers+Vector2(0,40)).clamp(Vector2(20,20),Vector2(940,620)))
		await frames(4)
		if game.mode!="play": break
		hers = game.duwais.position
		await put(Vector2(60 if hers.x>480 else 900,60))
		await frames(4)
	check(await until(func(): return not game.dreaming and game.mode=="play"),"If she reaches you, you wake")
	game.save.data.held = ""
	game.go_dream("noon")
	await frames(10)
	await snap("noon")
	Input.action_press("move_up")
	for i in 500:
		if game.has("donkey"): break
		world.player.position = game.place.beasts[1].position+Vector2(0,16)
		await process_frame
	Input.action_release("move_up")
	check(game.has("donkey"),"Walking with them makes one of them")
	game.go_dream("sky")
	await put(Vector2(350,252))
	await frames(100)
	await snap("sky")
	await frames(300)
	check(game.has("shadow"),"Waiting brings the one above down")
	await press(KEY_J)
	check(game.save.data.held!="shadow","A key changes what is carried")
	game.go_day("village",Vector2(690,615))
	game.save.data.nights = 2
	game.go_day("village",Vector2(694,618))
	await frames(20)
	await press(KEY_E)
	check(game.has("shell"),"The shell waits on the day beach")
	check(game.save.data.items.size()==10,"Ten things, got %d" % game.save.data.items.size())
	# The tower takes only somebody small.
	game.go_dream("sea")
	game.save.data.held = ""
	await use(Vector2(604,632))
	await frames(30)
	check(game.place_id()=="sea","The low door ignores somebody full size")
	game.save.data.held = "small"
	await press(KEY_E)
	check(await until(func(): return game.place_id()=="stairs" and game.mode=="play"),"Small goes in")
	await put(Vector2(192,190))
	await snap("stairs")
	await put(Vector2(192,170))
	await frames(10)
	await press(KEY_E)
	check(await until(func(): return game.save.data.stairs and not game.dreaming and game.mode=="play"),"The surface wakes you")
	check(game.ready_to_end(),"The island is ready to end")
	await rares()
	await endings()
	await menus()
	print("Island test: %s" % ("passed" if failures==0 else "%d failures" % failures))
	quit(1 if failures else 0)

func enter_gate(gate: Vector2, outside: Vector2, id: String) -> void:
	await put(outside)
	await frames(10)
	await put(gate)
	check(await until(func(): return game.place_id()==id and game.mode=="play"),"Gate to "+id)

func leave(at: Vector2, id: String) -> void:
	await put(at)
	check(await until(func(): return game.place_id()==id and game.mode=="play"),"Way back to "+id)

func rares() -> void:
	var run: Callable = game.hud.run_test
	for id: String in load("res://scripts/island/save.gd").RARES:
		game.save.data.rare = []
		run.call("r_"+id)
		await frames(30)
		check(id in game.save.data.rare,"Rare event does not fire: "+id)
		match id:
			"crowd":
				await put(Vector2(320,260))
				await frames(5)
				check(game.place.all_face,"Crowd faces you")
			"tv": check(game.save.data.tv,"TV shows you")
			"double":
				check(game.double,"Still dreaming")
				await use(game.MAT)
				check(await until(func(): return not game.double and game.mode=="play"),"The second waking")
			"prints": check(game.place.prints_home,"Prints to the bed")
			"cushions": check(game.place.taken,"Cushions taken")
			"guest": check(is_instance_valid(game.place.woman),"She is in the house")
			"shore": check(game.hud.shore_figure and game.mode=="title","Figure on the title")
		await snap("rare_"+id)
	check(game.forced=="","Nothing left forced")

func endings() -> void:
	for how: String in ["stay","alone"]:
		game.hud.run_test("shore")
		await frames(10)
		check(game.place.men.size()==2,"Two old men wait")
		await snap("men")
		await put(Vector2(680,612))
		check(await until(func(): return game.place_id()=="deep" and game.mode=="play",3000),"They lead you down")
		await snap("deep")
		if how=="stay":
			await use(game.PLACES.deep.SEAT+Vector2(-10,0))
		else: await put(Vector2(520,613))
		check(await until(func(): return game.mode=="credits",4000),"Credits after "+how)
		check(game.save.data.ending==how,"Ending remembered: "+how)
		game.hud._credit = 20
		await snap("credits")
		game.hud._credit = 45.9
		check(await until(func(): return game.mode=="title"),"Back to the title")
		await snap("title_"+how)
		var again: RefCounted = load("res://scripts/island/save.gd").new()
		check(again.read() and again.data.ending==how and again.data.items.is_empty(),"The title stays changed, the island is new")

func menus() -> void:
	await touch(Vector2(192,120))
	check(await playing(),"A touch begins")
	await touch(Vector2(364,18))
	check(game.mode=="menu","The corner opens the menu")
	await snap("menu")
	var before: float = game.settings.values.effects
	await touch(Vector2(148,106))
	check(game.settings.values.effects<before,"Quieter")
	await touch(Vector2(196,106))
	await touch(Vector2(100,106))
	check(game.mode=="play","Back to the island")
	await press(KEY_F1)
	check(game.mode=="test","F1 opens the test menu")
	await snap("test")
	for entry: Array in game.hud.TESTS:
		if entry[0].begins_with("end_"): continue
		await press(KEY_F1) if game.mode!="test" else null
		game.hud.run_test(entry[0])
		await frames(12)
	# A damaged save never stops the game.
	var file := FileAccess.open(game.save.path(),FileAccess.WRITE)
	file.store_string("{not json")
	file.close()
	var broken: RefCounted = load("res://scripts/island/save.gd").new()
	broken.read()
	check(broken.data.game=="red_island_dreams","A torn save is survived")

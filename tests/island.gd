extends SceneTree
## Plays the whole island: sleep, every world, everything to find, every event, both endings and the saves.
## Run with a disposable XDG_DATA_HOME and RED_ISLAND_SAVE=1. Add `shots=folder` under a display for pictures.
var failures := 0
var world: Node2D
var game: Node
var shots := ""
var only := ""

func check(ok: bool, what: String) -> void:
	if ok: return
	failures += 1
	printerr("FAIL: ",what)

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("shots="): shots = a.trim_prefix("shots=")
		if a.begins_with("only="): only = a.trim_prefix("only=")
	run.call_deferred()

## Frames nobody looks at are not drawn. This needs --fixed-fps, and must go if the game ever uses GPU particles.
func frames(count: int) -> void:
	if shots!="": RenderingServer.render_loop_enabled = false
	for i in count: await process_frame

func until(test: Callable, limit := 2400) -> bool:
	if shots!="": RenderingServer.render_loop_enabled = false
	for i in limit:
		if test.call(): return true
		await process_frame
	return false

func playing() -> bool: return await until(func(): return game.mode=="play" and not world._transitioning)
func arrived(id: String, limit := 2400) -> bool: return await until(func(): return game.place_id()==id and game.mode=="play",limit)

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
	RenderingServer.render_loop_enabled = true
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots+"/"+label+".png")
	RenderingServer.render_loop_enabled = false

func put(at: Vector2) -> void:
	world.player.place(at)
	world.update_camera()
	await frames(2)

func use(at: Vector2) -> void:
	await put(at)
	await frames(30)
	await press(KEY_E)

func hold(id: String) -> void:
	game.save.data.held = id
	game._dress()

func dream(id: String) -> void:
	game.mode = "play"
	game.go_dream(id)
	world._curtain.modulate.a = 0
	await frames(6)

## Can the child actually walk from here to there, round everything solid?
func grid_of(data: Dictionary) -> AStarGrid2D:
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(0,0,int(data.size[0]/4),int(data.size[1]/4))
	grid.cell_size = Vector2(4,4)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for s: Array in data.solids:
		var cells := Rect2i(Vector2i((Vector2(s[0]-3,s[1])/4).ceil()),Vector2i.ZERO).expand(Vector2i((Vector2(s[0]+s[2]+3,s[1]+s[3]+5)/4).floor())).intersection(grid.region)
		grid.fill_solid_region(cells,true)
	return grid

func reachable(grid: AStarGrid2D, a: Vector2, b: Vector2) -> bool:
	var limit := grid.region.size-Vector2i.ONE
	var from := Vector2i(a/4).clamp(Vector2i.ZERO,limit)
	var to := Vector2i(b/4).clamp(Vector2i.ZERO,limit)
	if grid.is_point_solid(from) or grid.is_point_solid(to): return false
	return not grid.get_id_path(from,to).is_empty()

## Every door, every find and every landing, in every world, on foot.
func routes() -> void:
	game.save.data.ending = "alone"
	var out := {}
	for id: String in game.PLACES:
		await dream(id)
		var place: Node2D = game.place
		var grid := grid_of(place.zone_data(id))
		var goals: Array = place.secrets()
		for one: Dictionary in place.ways:
			goals.append(one.at+Vector2(0,2))
			out[one.to] = true
			check(one.to in game.PLACES,"%s has a door to nowhere: %s" % [id,one.to])
		for one: Dictionary in place.things:
			if not one.id in ["rope","sleeper","tower"]: goals.append(one.at)
		for goal: Vector2 in goals:
			var there := false
			for d in [Vector2.ZERO,Vector2(0,12),Vector2(12,0),Vector2(-12,0),Vector2(0,-12),Vector2(0,18)]: there = there or reachable(grid,place.arrive,goal+d)
			check(there,"%s: no way to %s" % [id,goal])
		for from: String in game.PLACES:
			var land: Vector2 = place.landing(from)
			if land!=Vector2.INF: check(reachable(grid,place.arrive,land),"%s: landing from %s is stuck at %s" % [id,from,land])
	game.save.data = game.SAVE.fresh()
	var village := grid_of(world.read_zone("village"))
	check(reachable(village,Vector2(335,213),Vector2(690,618)),"No way from home to the shore")
	check(reachable(village,Vector2(335,213),Vector2(690,466)),"No way from home to the dock")

func run() -> void:
	if OS.get_environment("XDG_DATA_HOME")=="" or not OS.has_environment("RED_ISLAND_SAVE"):
		printerr("Set XDG_DATA_HOME to a disposable folder and RED_ISLAND_SAVE=1")
		quit(1)
		return
	for ending in ["",".bak",".tmp"]: DirAccess.remove_absolute(load("res://scripts/island/save.gd").PATH+ending)
	world = load("res://scenes/world/world.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	await frames(30)
	game = world.game
	seed(3)
	check(game.mode=="title","Starts on the title")
	await snap("title")
	if only in ["","routes"]: await routes()
	if only in ["","first"]: await first_nights()
	if only in ["","worlds"]: await worlds()
	if only in ["","rest"]: await rests()
	if only in ["","rare"]: await rares()
	if only in ["","end"]:
		await endings()
		await menus()
	print("Island test %s: %s" % [only,"passed" if failures==0 else "%d failures" % failures])
	quit(1 if failures else 0)

## Somebody who has been told nothing.
func first_nights() -> void:
	game.save.data = game.SAVE.fresh()
	game.open_title()
	await press(KEY_E)
	check(await playing(),"A key begins")
	check(world.zone_id=="dates_sleep" and not game.dreaming,"Wakes at home")
	await snap("home")
	var from: Vector2 = world.player.position
	Input.action_press("move_right")
	await frames(20)
	Input.action_release("move_right")
	check(world.player.position.x>from.x+5,"The child walks")
	# Doing nothing at all is enough to find the dream.
	await frames(200)
	await snap("eyes")
	check(await arrived("sea"),"Standing still long enough is falling asleep")
	check(game.save.data.nights==1,"One night")
	await snap("sea")
	await press(KEY_ESCAPE)
	check(await playing() and not game.dreaming,"One key wakes")
	# Never stopping also works: the evening comes.
	game.go_day("village",Vector2(560,480))
	game.hour = .97
	await frames(60)
	await snap("dusk")
	Input.action_press("move_up")
	check(await until(func(): return game.dreaming and game.mode=="play",3000),"The evening puts anybody to sleep")
	Input.action_release("move_up")
	check(game.place_id()=="alley","Sleep in the lanes, dream of the lanes; got "+game.place_id())
	game.wake()
	await playing()
	check(world.zone_id=="village","You wake where you lay down")
	# Every place to lie down leads somewhere real.
	var found := {}
	for zone: String in DirAccess.get_files_at("res://data/zones"): found[game.dream_for(zone.get_basename(),Vector2(560,480))] = true
	for at in [Vector2(700,600),Vector2(200,400),Vector2(424,380)]: found[game.dream_for("village",at)] = true
	for id: String in found: check(id in game.PLACES,"Sleep leads nowhere: "+id)
	check(found.size()>=10,"Ten different beds, got %d" % found.size())
	await press(KEY_E)
	check(game.sitting,"With nothing to use, the child sits")
	await snap("sit")

func worlds() -> void:
	game.save.data = game.SAVE.fresh()
	await dream("sea")
	check(is_instance_valid(game.place.elder),"He is standing somewhere on the first night")
	await use(Vector2(700,468))
	check(game.has("lamp"),"The lamp can be taken")
	await put(Vector2(712,622))
	await frames(200)
	check(game.has("wet"),"Standing in the shallows leaves wet feet")
	await put(Vector2(462,609))
	await frames(10)
	await put(Vector2(462,624))
	check(await arrived("white"),"Gate to the white place")
	check(world.player.position.distance_to(Vector2(420,974))<16,"You come out of the door that leads back")
	await put(Vector2(760,470))
	await snap("white")
	await frames(330)
	await put(Vector2(760,446))
	await press(KEY_E)
	check(game.has("small"),"The crowd makes room for somebody who stands still")
	await snap("white_parted")
	await put(Vector2(1130,640))
	await snap("white_giant")
	await dream("washing")
	hold("")
	await put(Vector2(1290,370))
	await frames(220)
	await snap("washing")
	await press(KEY_E)
	check(game.has("cloth"),"The white cloth can be taken")
	await put(Vector2(1900,370))
	await snap("washing_giant")
	await dream("majlis")
	await put(Vector2(192,112))
	await frames(240)
	check(game.has("static"),"Sitting with the television gives its static")
	for i in 12:
		await put(Vector2(370,166))
		await frames(6)
		if i in [4,6,8,10]: await snap("majlis_%d" % game.place.loop)
	check(game.place.loop==12,"The room repeats")
	check(game.place.ways.any(func(one): return one.to=="garden"),"The twelfth room has a way out")
	await dream("desert")
	await snap("desert_far")
	await use(Vector2(856,650))
	check(game.has("cup"),"A cup can be taken")
	hold("cup")
	await put(Vector2(820,700))
	await frames(330)
	check(game.place.company>.9,"Others arrive for somebody holding a cup")
	await snap("desert")
	await put(Vector2(1420,500))
	await snap("desert_hulk")
	hold("")
	await put(Vector2(820,760))
	for y in range(770,960,10): await put(Vector2(820,y))
	check(await arrived("sea"),"The far door is reached by walking away")
	await dream("desert")
	await use(game.PLACES.desert.FLOWERS)
	check(game.has("perfume"),"Flowers can be picked")
	await duwais()
	await dream("noon")
	hold("")
	await snap("noon")
	for i in 700:
		if game.has("donkey"): break
		world.player.position = game.place.beasts[1].position+Vector2(0,16)
		Input.action_press("move_up")
		await process_frame
	Input.action_release("move_up")
	check(game.has("donkey"),"Walking with them gives the bell")
	hold("")
	game.place.legs = 30
	await put(Vector2(700,520))
	await snap("noon_tall")
	for i in 12:
		if not game.dreaming or game.mode!="play": break
		if game.place._loose==Vector2.INF: await put(game.place.beasts[5].position+Vector2(0,60))
		await put(Vector2(200,150))
		if game.place._loose!=Vector2.INF and game.mode=="play": await put(game.place._loose+Vector2(0,10))
	check(await until(func(): return not game.dreaming and game.mode=="play"),"The sixth can reach you")
	check(game.save.data.caught,"Being caught is remembered")
	await dream("sky")
	await put(Vector2(860,330))
	await frames(100)
	await snap("sky")
	await frames(400)
	check(game.has("shadow"),"Waiting brings the one above down")
	await boat()
	await dream("alley")
	hold("")
	await snap("alley")
	for i in 3:
		await put(Vector2(world.player.position.x,game.place.PERIOD.y*2.25))
		await frames(4)
	check(game.place.turns==3,"The lanes meet themselves")
	check(game.place._lit.size()>1,"Some doors are lit")
	await dream("garden")
	await snap("garden")
	await put(Vector2(584,360))
	await snap("garden_him")
	await press(KEY_E)
	check(await until(func(): return game.save.data.sat and game.mode=="play"),"You can sit beside him")
	game.save.data.nights = 2
	game.go_day("village",Vector2(694,618))
	await frames(20)
	await press(KEY_E)
	check(game.has("shell"),"The shell waits on the day beach")
	check(game.did("caught") and game.save.data.lost!="","Something was dropped when it caught you")
	game.go_day(game.HOME,game.MAT)
	await use(Vector2(172,136))
	check(game.save.data.lost=="","It is on the floor beside the bed")
	check(game.save.data.items.size()==11,"Eleven things, got %d" % game.save.data.items.size())
	await dream("sea")
	hold("")
	await use(Vector2(634,622))
	await frames(30)
	check(game.place_id()=="sea","The low door ignores somebody full size")
	hold("small")
	await frames(30)
	await press(KEY_E)
	check(await arrived("stairs"),"Small goes in")
	await snap("stairs")
	await put(Vector2(192,190))
	await snap("stairs_top")
	await put(Vector2(192,170))
	await frames(10)
	await press(KEY_E)
	check(await until(func(): return game.save.data.stairs and not game.dreaming and game.mode=="play"),"The surface wakes you")
	check(not game.ready_to_end() and game.missing()=="home","Nobody is home yet")
	await lost()
	check(game.ready_to_end(),"The island is ready to end")

## Everybody who is lost, and the thing each one wants; then the city and the room.
func lost() -> void:
	for id: String in game.SOULS:
		game.save.data.nights = 2
		await dream(id)
		var one: Sprite2D = game.place.soul_one
		if not is_instance_valid(one):
			check(false,"Nobody is lost in "+id)
			continue
		var grid := grid_of(game.place.zone_data(id))
		check([Vector2(0,20),Vector2(20,0),Vector2(-20,0),Vector2(0,-20)].any(func(d): return reachable(grid,game.place.arrive,one.position+d)),"No way to whoever is lost in "+id)
		hold("")
		await put(one.position+Vector2(0,18))
		await frames(100)
		check(not id in game.save.data.home,"Wants something: "+id)
		await snap("lost_"+id)
		hold(game.SOULS[id][1])
		await put(one.position+Vector2(0,18))
		await frames(130)
		check(id in game.save.data.home,"Comes home: "+id)
	await dream("grove")
	hold("lamp")
	await put(game.place.tall.position+Vector2(0,40))
	await snap("grove_tall")
	await put(game.place.tall.position+Vector2(0,10))
	await frames(20)
	check(not game.has("lamp") and game.save.data.lost=="lamp","He eats it")
	await snap("grove_eats")
	game.go_day(game.HOME,game.MAT)
	await use(Vector2(172,136))
	check(game.has("lamp"),"And it comes back")
	await dream("wedding")
	hold("")
	await snap("wedding")
	await put(Vector2(600,206))
	await press(KEY_E)
	await frames(500)
	await snap("wedding_sat")
	check(await until(func(): return not game.dreaming and game.mode=="play"),"Sitting to the end wakes you")
	check(game.did("wed"),"The wedding is remembered")
	await dream("majlis")
	hold("")
	await use(Vector2(192,112))
	check(await arrived("city"),"The television has always been a way there")
	await snap("city")
	await put(game.place.DOOR+Vector2(-60,40))
	await snap("city_door")
	await use(game.place.DOOR+Vector2(0,14))
	check(await arrived("flat"),"Up to the room")
	await snap("flat")
	await put(Vector2(270,130))
	await snap("flat_mirror")
	await put(Vector2(150,136))
	await frames(420)
	await snap("flat_awake")
	check(await until(func(): return not game.dreaming and game.mode=="play"),"He opens his eyes, and you wake")
	check(game.save.data.flat,"The room is remembered")
	await dream("garden")
	hold("donkey")
	await frames(10)
	check(game._mount.visible and world.player.speed>90,"The bell brings something to ride")
	await snap("ride")
	hold("")
	game.go_day("village",Vector2(400,250))
	await frames(6)
	check(game.place.folks.size()==12,"Twelve people about by day")
	await snap("neighbours")

func duwais() -> void:
	game._hunts = true
	game._due = 0
	hold("perfume")
	await frames(10)
	check(is_instance_valid(game.duwais),"Perfume brings her")
	await snap("duwais")
	for i in 10:
		if not game.dreaming or game.mode!="play" or not is_instance_valid(game.duwais): break
		var hers: Vector2 = game.duwais.position
		await put((hers+Vector2(0,40)).clamp(Vector2(20,20),game.place.size-Vector2(20,20)))
		await frames(4)
		if game.mode!="play": break
		await put(Vector2(60 if hers.x>game.place.size.x/2 else game.place.size.x-60,60))
		await frames(4)
	check(await until(func(): return not game.dreaming and game.mode=="play"),"If she reaches you, you wake")

func boat() -> void:
	await dream("boat")
	hold("")
	await snap("boat")
	game.place._next("asks")
	await put(Vector2(330,184))
	await frames(20)
	await snap("boat_asks")
	await press(KEY_E)
	await frames(300)
	await snap("boat_rises")
	check(await until(func(): return not game.dreaming and game.mode=="play"),"Answering him ends the dream")
	await dream("boat")
	game.place._next("asks")
	await put(Vector2(300,230))
	await press(KEY_E)
	check(await until(func(): return game.place.phase=="passes",1500),"He stops asking somebody who only sits")
	await frames(230)
	await snap("boat_passes")
	check(await until(func(): return game.place.phase=="gives",900),"He leaves something")
	await use(Vector2(330,184))
	check(game.has("pearl"),"The pearl can be taken")
	await dream("alley")
	hold("pearl")
	await snap("pearl")

## Sitting with each thing, in one world each. Nothing may break, and three of them go somewhere.
func rests() -> void:
	game.save.data = game.SAVE.fresh()
	game.save.data.items = game.SAVE.ITEMS.duplicate()
	game.save.data.nights = 2
	for id: String in [""]+game.SAVE.ITEMS:
		await dream("noon" if id!="donkey" else "garden")
		if id=="": game.save.data.items = []
		hold(id)
		await put(Vector2(420,480) if id!="donkey" else Vector2(420,560))
		if is_instance_valid(game.place.elder): game.place.elder.queue_free()
		await frames(5)
		await press(KEY_E)
		await frames(330)
		if id not in ["wet","static"]:
			check(game.place.resting!="","Sitting with '%s' does something" % id)
			await snap("rest_"+id)
		else: check(await until(func(): return game.place_id()!="noon" and game.mode=="play",900),"Sitting with '%s' goes somewhere" % id)
		if id=="":
			check(is_instance_valid(game.place.elder),"With empty hands, he comes")
			game.save.data.items = game.SAVE.ITEMS.duplicate()

func rares() -> void:
	game.save.data = game.SAVE.fresh()
	for id: String in game.SAVE.RARES:
		game.save.data.rare = []
		game.hud.run_test("r_"+id)
		await frames(30)
		check(id in game.save.data.rare,"Rare event does not fire: "+id)
		match id:
			"crowd":
				await put(Vector2(700,560))
				await frames(5)
				check(game.place.all_face,"Crowd faces you")
			"tv": check(game.save.data.tv,"TV shows you")
			"double":
				check(game.double,"Still dreaming")
				await snap("rare_double")
				await use(game.MAT)
				check(await until(func(): return not game.double and game.mode=="play"),"The second waking")
			"prints": check(game.place.prints_home,"Prints to the bed")
			"cushions": check(game.place.taken,"Cushions taken")
			"guest": check(is_instance_valid(game.place.woman),"She is in the house")
			"shore": check(game.hud.shore_figure and game.mode=="title","Figure on the title")
		await snap("rare_"+id)
	for entry: Array in game.hud.TESTS:
		if not entry[0].begins_with("s_") and not entry[0].begins_with("d_"): continue
		game.hud.run_test(entry[0])
		await frames(260 if entry[0]=="s_duwais" else 40)
		check(game.forced=="","Event does not fire: "+entry[0])
		if entry[0]=="s_duwais": check(is_instance_valid(game.duwais),"She comes without flowers")
		await snap(entry[0])
	for id: String in game.DAY.TODAY:
		game.today = [id]
		var zone: String = game.DAY.TODAY[id]
		var spot: Array = world.read_zone(zone).markers.values()[0]
		game.go_day(zone,Vector2(spot[0],spot[1]))
		await frames(4)
		if zone!="village": await snap("today_"+id)
	game.today = []

func endings() -> void:
	for how: String in ["stay","alone"]:
		game.hud.run_test("shore_end")
		await frames(10)
		check(is_instance_valid(game.place.man),"He is waiting")
		await snap("man")
		await put(Vector2(672,612))
		await frames(420)
		await snap("walk_in")
		check(await arrived("deep",4000),"He leads you down")
		await put(Vector2(650,613))
		await snap("deep")
		if how=="stay":
			await use(game.PLACES.deep.SEAT+Vector2(-10,0))
			await frames(200)
			await snap("stay")
		else: await put(Vector2(430,560))
		check(await until(func(): return game.mode=="credits",4000),"Credits after "+how)
		check(game.save.data.ending==how,"Ending remembered: "+how)
		game.hud._credit = 20
		await snap("credits")
		game.hud._credit = 45.9
		if how=="alone":
			await press(KEY_E)
			check(await arrived("marks"),"The question marks can be entered")
			await snap("marks")
			for at in game.place.marks.duplicate(): await put(at)
			await frames(400)
			await snap("marks_open")
			await put(Vector2(380,156))
			check(await arrived("morning"),"And out of them, a morning")
			await snap("morning")
			await use(game.place.HOME+Vector2(0,8))
			check(await until(func(): return game.mode=="title"),"Home")
			check(game.save.data.whole and game.save.data.wins==2,"Finished, and it knows")
		check(await until(func(): return game.mode=="title"),"Back to the title")
		await snap("title_"+how)
		var again: RefCounted = load("res://scripts/island/save.gd").new()
		check(again.read() and again.data.ending==how and again.data.items.size()==11,"The island goes on, and remembers")
		check(not game.ready_to_end(),"It does not end again at once")
		game.mode = "play"
		game.go_day("village",Vector2(450,380))
		await snap("after_"+how)
		game.open_title()
	# The last secret: out of the picture, four times.
	await dream("shore")
	await snap("shore")
	for i in 5:
		await put(Vector2(378,190))
		await frames(6)
		if i==2: await snap("shore_3")
	check(await until(func(): return not game.dreaming and game.mode=="play"),"The picture lets you go")
	check(game.save.data.nameless,"The name is gone")
	game.open_title()
	await snap("title_nameless")

func menus() -> void:
	# Beginning again is asked twice, and the answer starts on no.
	game.open_title()
	await frames(3)
	game.save.data.nights = 4
	game.save.data.home = game.SOULS.keys()
	check(game.hud._row().has("new"),"Can begin again")
	for i in 2: await press(KEY_RIGHT)
	await press(KEY_E)
	check(game.hud._sure and game.mode=="title","It asks")
	await snap("sure")
	await press(KEY_E)
	check(not game.hud._sure and game.save.data.home.size()==12,"No keeps everything")
	await press(KEY_RIGHT)
	await press(KEY_E)
	check(game.mode=="menu","Settings from the start")
	await press(KEY_ESCAPE)
	check(game.mode=="title","And back to it")
	for i in 2: await press(KEY_RIGHT)
	await press(KEY_E)
	await press(KEY_RIGHT)
	await press(KEY_E)
	check(await playing() and game.save.data.home.is_empty() and game.save.data.items.is_empty(),"Yes begins again")
	check(game.save.data.wins==2 and game.save.data.whole,"But the start remembers the end")
	game.open_title()
	await touch(Vector2(192,120))
	check(await playing(),"A touch begins")
	await touch(Vector2(364,18))
	check(game.mode=="menu","The corner opens the menu")
	await snap("menu")
	var before: float = game.settings.values.effects
	await touch(Vector2(122,106))
	check(game.settings.values.effects<before,"Quieter")
	await touch(Vector2(168,106))
	await touch(Vector2(260,106))
	check(game.settings.values.calm,"Flicker can be stopped")
	await touch(Vector2(260,106))
	await touch(Vector2(76,106))
	check(game.mode=="play","Back to the island")
	await press(KEY_F1)
	check(game.mode=="test","F1 opens the test menu")
	await snap("test")
	for i in 3:
		game.hud.run_test("more")
		await frames(3)
	check(game.hud.pick==0 and game.mode=="test","The pages go round")
	await press(KEY_F1)
	for entry: Array in game.hud.TESTS:
		if entry[0].begins_with("end_") or entry[0]=="more": continue
		game.hud.run_test(entry[0])
		await frames(12)
	# A damaged save never stops the game.
	for text in ["{not json",'{"game":"red_island_dreams","bed":["nowhere",1,2],"items":["bogus","lamp"],"nights":"x"}']:
		for path in [game.save.path(),game.save.path()+".bak"]:
			var file := FileAccess.open(path,FileAccess.WRITE)
			file.store_string(text)
			file.close()
		var broken: RefCounted = load("res://scripts/island/save.gd").new()
		broken.read()
		check(broken.data.bed[0]=="dates_sleep" and not "bogus" in broken.data.items,"A torn save is survived")

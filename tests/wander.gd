extends SceneTree
## A stranger with no instructions: it sees only what is on the screen, walks toward what glows or stands out,
## tries things, gets bored and wakes. It measures how long everything takes to find. It proves nothing about fun.
## XDG_DATA_HOME=$(mktemp -d) RED_ISLAND_SAVE=1 godot --headless --path . --fixed-fps 60 --script tests/wander.gd -- seed=1 hours=3
var world: Node2D
var game: Node
var clock := 0
var goal := Vector2.INF
var bored := 0.0
var tried := {}
var known := {}
var stuck := 0
var last := Vector2.ZERO
var limit := 3.0
var holds := false
var grid: AStarGrid2D
var grid_for := ""
var path: PackedVector2Array

func _initialize() -> void:
	var number := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("seed="): number = int(a.trim_prefix("seed="))
		if a.begins_with("hours="): limit = float(a.trim_prefix("hours="))
	seed(number)
	run.call_deferred()

func note(what: String) -> void:
	if known.has(what): return
	known[what] = clock
	print("%3d:%02d  %s" % [clock/3600,clock/60%60,what])

func run() -> void:
	world = load("res://scenes/world/world.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	for i in 30: await process_frame
	game = world.game
	game.begin()
	while clock<limit*216000 and not (known.has("ending stay") and known.has("ending alone")):
		await process_frame
		clock += 1
		watch()
		if game.mode=="credits": game.hud._credit = 60
		elif game.mode=="title": game.begin()
		elif game.mode=="play" and not world._transitioning: think()
		else:
			release()
			goal = Vector2.INF
	print("nights %d, items %d, worlds %d, old man met %d" % [game.save.data.nights,game.save.data.items.size(),game.save.data.seen.size(),game.save.data.met])
	quit()

func watch() -> void:
	for id in game.save.data.items: note("item "+id)
	for id in game.save.data.seen: note("world "+id)
	for id in game.save.data.quiet: note("uncommon "+id)
	for id in game.save.data.rare: note("rare "+id)
	if game.save.data.ending!="": note("ending "+game.save.data.ending)
	if game.save.data.stairs: note("top of the stairs")
	for id in game.save.data.home: note("home "+id)
	if game.save.data.flat: note("HIS ROOM")
	if game.save.data.sat: note("sat beside him")
	if game.save.data.caught: note("caught")
	if game.ready_to_end(): note("ready to end")

func release() -> void:
	for a in ["move_left","move_right","move_up","move_down"]: Input.action_release(a)

func key(code: Key) -> void:
	for down in [true,false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = down
		Input.parse_input_event(event)

func think() -> void:
	var me: Vector2 = world.player.position
	var place: Node2D = game.place
	bored += 1/60.0
	if grid_for!=str(place.get_instance_id()):
		grid_for = str(place.get_instance_id())
		_grid(place)
		goal = Vector2.INF
		bored = 0
	# Try whatever the prompt offers, once or twice.
	if not game.near.is_empty() and game._cool<=0:
		var what: String = world.zone_id+game.near.id+str(game.save.data.held)
		if tried.get(what,0)<2 and randf()<.1:
			tried[what] = tried.get(what,0)+1
			key(KEY_E)
			return
	# The closing ring: some of the time it is understood.
	if game.dreaming and game.still>.3 and game.still<9 and place.patient.any(func(p): return p in place.secrets() and p.distance_to(me)<100) and holds:
		release()
		return
	# Somebody wants something, and a picture says what.
	if is_instance_valid(place.soul_one) and not place._freed and place.soul_one.position.distance_to(me)<34:
		var need: String = game.SOULS[game.place_id()][1]
		release()
		if game.has(need) and game.holding(need): return
		if game.has(need) and randf()<.05:
			key(KEY_J)
			return
	if game.sitting:
		if game.still<randf_range(5,14): return
		goal = Vector2.INF
	if not game.save.data.items.is_empty() and randf()<1/(60.0*(25 if game.dreaming else 200)): key(KEY_J)
	if game.dreaming and bored>randf_range(160,420) and game.place_id()!="deep":
		key(KEY_ESCAPE)
		bored = 0
		return
	if goal==Vector2.INF or me.distance_to(goal)<7 or path.is_empty(): choose(place,me)
	stuck = stuck+1 if me.distance_to(last)<.2 else 0
	last = me
	if stuck>50:
		goal = Vector2.INF
		stuck = 0
		return
	while path.size()>1 and me.distance_to(path[0])<5: path.remove_at(0)
	if path.is_empty(): return
	var to := (path[0]-me).normalized()
	release()
	if absf(to.x)>.3: Input.action_press("move_right" if to.x>0 else "move_left")
	if absf(to.y)>.3: Input.action_press("move_down" if to.y>0 else "move_up")

## Only what can be seen from here, or glows at the edge of it; otherwise just some way off.
func choose(place: Node2D, me: Vector2) -> void:
	holds = randf()<.4
	if holds and place.patient.any(func(p): return p in place.secrets() and p.distance_to(me)<100) and game.still<.3:
		release()
		path = []
		goal = me
		return
	if randf()<.12:
		release()
		path = []
		if game.near.is_empty(): key(KEY_E)
		goal = me
		return
	var options: Array = []
	var room: Rect2 = place.view().grow(-8)
	for one: Dictionary in place.ways:
		if one.kind!="hidden" or game.holding("lamp"):
			if room.has_point(one.at) or randf()<.4: options.append([one.at+Vector2(0,2),3 if not known.has("world "+one.to) else 1])
	for at: Vector2 in place.waiting():
		# A glint at the edge of the picture counts as seen, but is easier to miss.
		if room.has_point(at): options.append([at+Vector2(0,8),6])
		elif at.distance_to(me)<760: options.append([at+Vector2(0,8),2])
	for one: Dictionary in place.things:
		if room.has_point(one.at) and (not one.ready.is_valid() or one.ready.call()) and tried.get(world.zone_id+one.id+str(game.save.data.held),0)<2: options.append([one.at+Vector2(0,10),4])
	if not game.dreaming:
		for door: Dictionary in world.zone.doorways if "doorways" in world.zone else []:
			if room.has_point(door.at): options.append([door.at,1])
		if is_instance_valid(place.get("man")) and room.has_point(place.man.position): options.append([place.man.position,8])
	if "_doors" in place:
		for one: Dictionary in place._doors:
			if place._lit.has(one.key) and room.has_point(one.at): options.append([one.at+Vector2(0,3),3])
	if is_instance_valid(place.soul_one) and not place._freed and room.has_point(place.soul_one.position): options.append([place.soul_one.position+Vector2(0,16),6 if game.has(game.SOULS[game.place_id()][1]) else 1])
	if is_instance_valid(place.elder) and room.has_point(place.elder.position): options.append([place.elder.position+Vector2(0,14),5])
	for i in 3: options.append([me+Vector2.from_angle(randf()*TAU)*randf_range(60,240),1])
	var total := 0
	for o in options: total += o[1]
	var pick := randi()%total
	for o in options:
		pick -= o[1]
		if pick<0:
			goal = o[0]
			break
	_path(me)

func _grid(place: Node2D) -> void:
	var data: Dictionary = place.zone_data(game.place_id()) if game.dreaming else world.read_zone(world.zone_id)
	grid = AStarGrid2D.new()
	grid.region = Rect2i(0,0,int(data.size[0]/4),int(data.size[1]/4))
	grid.cell_size = Vector2(4,4)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for s: Array in data.solids:
		var cells := Rect2i(Vector2i((Vector2(s[0]-3,s[1])/4).ceil()),Vector2i.ZERO).expand(Vector2i((Vector2(s[0]+s[2]+3,s[1]+s[3]+5)/4).floor())).intersection(grid.region)
		grid.fill_solid_region(cells,true)

func _path(me: Vector2) -> void:
	var edge := grid.region.size-Vector2i.ONE
	var from := Vector2i(me/4).clamp(Vector2i.ZERO,edge)
	var to := Vector2i(goal/4).clamp(Vector2i.ZERO,edge)
	grid.set_point_solid(from,false)
	path = []
	for cell in grid.get_id_path(from,to,true): path.append(Vector2(cell)*4+Vector2(2,2))
	if path.size()>1: path.remove_at(0)
	if not path.is_empty(): goal = path[-1]

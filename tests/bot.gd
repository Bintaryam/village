extends SceneTree
## Plays the game from the title to a chosen ending with real key events, the way a person would.
## godot --headless --path . --script res://tests/bot.gd -- route=slack|juma|self|whole [from=phase] [shots=dir] [reload]
const KEYS := {"l":KEY_LEFT,"r":KEY_RIGHT,"u":KEY_UP,"d":KEY_DOWN}
const PICKS := {
	"slack":["He's asleep.","Pick up the mallet","Stop and listen","Call back","Give him the rope","Call up to them","HELP","It's time"],
	"juma":["I've seen him.","Pick up the mallet","Keep walking","The three stories","There was no wind","No bubbles","Tell her what happened","Tell her the truth","Tell him everything","Give him the rope","Say her name","Tie it round Juma","It's time"],
	"self":["It's me.","Pick up the mallet","Hold out the cup","The lamp","The three stories","Eat your supper","Tell her what happened","Tell her the truth","Give him the rope","Say her name","Go home","He's still calling","It's time"],
	"whole":["It's me.","Pick up the mallet","Hold out the cup","Where Alya goes","The three stories","There was no wind","Matar's not","Three tugs","Did Juma talk","Tell her what happened","Tell her the truth","Tell him everything","Come to the dock","The truth.","Give him the rope","It's time"]}
var world: Node
var story: Node
var route := "slack"
var from := ""
var shots := ""
var reload := false
var large := false
var held := {}
var failures: Array[String] = []
var transcript: Array[String] = []
var cache := {}
var seen := {}
var shot_index := 0
var skip := 0
var idle := 0
var reached := false
var extras := {}
var started := 0.0
var last_text := ""
var phase_seen := ""
var hidden := 0

func _initialize() -> void:
	for word in OS.get_cmdline_user_args():
		if word.begins_with("route="): route = word.trim_prefix("route=")
		elif word.begins_with("from="): from = word.trim_prefix("from=")
		elif word.begins_with("shots="): shots = word.trim_prefix("shots=")
		elif word.begins_with("skip="): skip = int(word.trim_prefix("skip="))
		elif word=="reload": reload = true
		elif word=="large": large = true
	play.call_deferred()

func press(code: Key, down: bool) -> void:
	if held.get(code,false)==down: return
	held[code] = down
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code: Key) -> void:
	press(code,true)
	await process_frame
	await process_frame
	press(code,false)
	await process_frame

func steer(d: Vector2, slack := 1.1) -> void:
	press(KEY_LEFT,d.x<-slack)
	press(KEY_RIGHT,d.x>slack)
	press(KEY_UP,d.y<-slack)
	press(KEY_DOWN,d.y>slack)

func fail(text: String) -> void:
	failures.append(text)
	printerr("BOT FAIL: ",text)

func snap(label: String) -> void:
	if shots=="": return
	shot_index += 1
	if shot_index<skip: return
	RenderingServer.render_loop_enabled = true
	await process_frame
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%03d_%s.png" % [shots,route,shot_index,label.validate_filename()])
	RenderingServer.render_loop_enabled = false # Only the frames being kept are drawn. Needs --fixed-fps.

func attach() -> void:
	world = current_scene
	story = world.story

func play() -> void:
	Engine.time_scale = 1.0

	if shots=="": root.size = Vector2i(1152,648)
	if from!="": load("res://scripts/story/story.gd").boot = "test:"+from
	change_scene_to_file("res://scenes/world/world.tscn")
	await process_frame
	await process_frame
	attach()
	story.ui.typewriter = false
	story.settings.values.large = large
	if from=="":
		await snap("title")
		await wait_frames(20)
		await tap(KEY_ENTER)
		await wait_frames(5)
		if current_scene!=world: attach()
	story.ui.typewriter = false
	story.settings.values.large = large
	var limit := 400000
	while limit>0:
		limit -= 1
		if is_instance_valid(story) and story.state.has("ending_"+route): reached = true
		if current_scene!=world:
			await process_frame
			if current_scene==null or not current_scene.is_inside_tree(): continue
			attach()
			story.ui.typewriter = false
			story.settings.values.large = large
			if story.title.visible: break
		await step()
		if limit%400==0 and OS.has_environment("BOT_DEBUG"): print(Time.get_ticks_msec()," ",story.state.phase," ",world.zone_id," ",world.player.position," mode=",story.ui.mode," busy=",story.busy," ",story.ui.words.text.left(50))
		if failures.size()>6: break
	if limit<=0: fail("Ran out of time in "+story.state.phase)
	if not reached: fail("Did not reach ending "+route+", stopped at "+story.state.phase)
	print("BOT %s: %d lines, %d words, %d failures" % [route,transcript.size()," ".join(transcript).split(" ").size(),failures.size()])
	print("BOT time without reading: %d min" % (Engine.get_process_frames()/3600))
	if shots!="":
		var file := FileAccess.open(shots+"/"+route+".txt",FileAccess.WRITE)
		file.store_string("\n".join(transcript))
	quit(1 if failures.size() else 0)

func wait_frames(count: int) -> void:
	for i in count: await process_frame

func step() -> void:
	if story.state.phase!=phase_seen:
		phase_seen = story.state.phase
		print("  phase ",phase_seen," at ",story.phase_name())
	if story.line.active and story.line.crew:
		idle = 0
		if not seen.has("crew%s%d" % [story.state.phase,story.line.hauled/7]):
			seen["crew%s%d" % [story.state.phase,story.line.hauled/7]] = true
			await snap("crew")
		if story.line.on_beat():
			var pulls: int = story.line.hauled
			await tap(KEY_E)
			if story.line.active and story.line.hauled==pulls and story.line.on_beat(): fail("A pull on the beat was not counted")
			await wait_frames(28)
		else: await process_frame
		return
	if story.line.active:
		idle = 0
		if not seen.has("line%s" % story.state.phase) and story.line.stage=="answer":
			seen["line%s" % story.state.phase] = true
			await snap("line")
		if story.line.stage=="hauling" or story.line.expected=="haul": await tap(KEY_E)
		elif story.line.expected=="give": await tap(KEY_LEFT)
		else: await process_frame
		return
	match story.ui.mode:
		"say","narrate":
			idle = 0
			var text: String = story.ui.words.text
			if text!=last_text:
				last_text = text
				transcript.append("%s: %s" % [story.ui.speaker,text])
				check_words()
				await wait_frames(3)
				if shots!="":
					if shot_index+1>=skip: await wait_frames(16)
					await snap(story.state.phase+"_"+story.ui.actor)
			await wait_frames(2)
			await tap(KEY_E)
			return
		"choose":
			idle = 0
			var index := 0
			for want: String in PICKS[route]:
				for i in story.ui.options.size():
					if want in story.ui.options[i]:
						index = i
						break
				if want in story.ui.options[index]: break
			if story.ui.options.size()==3 and "Obaid's" in story.ui.options: index = 0 if "blue bead" in story.ui.words.text else (1 if "red" in story.ui.words.text else 2)
			transcript.append("   > "+" / ".join(story.ui.options)+"  => "+story.ui.options[index])
			await snap("choice")
			while story.ui.mode=="choose" and story.ui._cool>0: await process_frame
			for i in index: await tap(KEY_DOWN)
			await tap(KEY_E)
			return
		"menu","title","book":
			await process_frame
			return
	if story.dive.active:
		await swim()
		return
	if story.dream.active:
		if story.dream.free: await sleepwalk()
		else: await process_frame
		return
	if story.busy or world._transitioning or story.title.visible:
		await process_frame
		idle += 1
		if idle>9000:
			idle = 0
			fail("Nothing happened for a long time in "+story.state.phase)
		return
	idle = 0
	var aim: String = story.objective_text()
	if story.ui.FONT.get_string_size(aim,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x>226: fail("Objective too long: "+aim)
	await roam()

func check_words() -> void:
	var size: Vector2 = story.ui.words.size
	var lines: int = story.ui.words.get_line_count()
	var room := 4 if story.ui.large() else 3
	if lines>room: fail("Line does not fit (%d): %s" % [lines,story.ui.words.text])
	var id: String = story.ui.actor
	if id=="thani" and not story.dive.active and not world.player.visible: fail("Thani speaks but is hidden: "+story.ui.words.text)
	if id!="" and not story.dive.active and id!="thani" and not id.begins_with("sailor_"):
		var body: Node2D = story.npcs.get(id)
		if body==null: fail("%s speaks but is not here: %s" % [id,story.ui.words.text])
		else:
			var at: Vector2 = body.get_global_transform_with_canvas().origin+Vector2(0,-14*world._zoom)
			if story.ui.large(): at = world.settled(body.position)-Vector2(0,28 if story.cam_active else 14)
			var box: Rect2 = story.ui.box()
			if not Rect2(0,0,384,216).has_point(at) and not story.cam_active: hidden += 1
			elif not Rect2(0,0,384,216).has_point(at): fail("%s speaks off screen at %s: %s" % [id,at,story.ui.words.text])
			elif box.has_point(at): fail("%s is behind the words at %s: %s" % [id,at,story.ui.words.text])

## Look round, go through one door and back if there is time, and wake.
func sleepwalk() -> void:
	await snap("dream")
	await wait_frames(30)
	steer(Vector2(0,40))
	await wait_frames(20)
	steer(Vector2.ZERO)
	while story.dream.active:
		await tap(KEY_ESCAPE)
		await wait_frames(20)

func swim() -> void:
	var dive: Node2D = story.dive
	if not dive.control:
		steer(Vector2.ZERO)
		await process_frame
		return
	if not seen.has("dive%s%d" % [dive.kind,int(dive.pos.y/200)]):
		seen["dive%s%d" % [dive.kind,int(dive.pos.y/200)]] = true
		await snap("dive")
	var goal: Vector2 = dive.pos+Vector2(0,60)
	if dive.kind=="bay":
		var best := INF
		for shell: Dictionary in dive.oysters:
			if not shell.got and dive.pos.distance_to(shell.at)<best:
				best = dive.pos.distance_to(shell.at)
				goal = shell.at+Vector2(0,-7)
		if best<17:
			steer(Vector2.ZERO)
			await tap(KEY_E)
			return
		if dive.found>=4 and dive.allow_haul:
			steer(Vector2.ZERO)
			for i in 3: await tap(KEY_E)
			return
	elif dive.allow_haul:
		steer(Vector2.ZERO)
		await tap(KEY_E)
		return
	elif dive.points.size():
		var target: Dictionary = dive.points[0]
		for point: Dictionary in dive.points:
			if target.id=="juma" and point.id!="juma": target = point
		goal = target.at
		if dive.pos.distance_to(goal)<24:
			steer(Vector2.ZERO)
			await tap(KEY_E)
			await wait_frames(6)
			return
	steer(goal-dive.pos,3)
	await physics_frame

func roam() -> void:
	if reload and not seen.has("reload"+story.state.phase) and story.state.phase!="prologue":
		seen["reload"+story.state.phase] = true
		await wait_frames(4)
		var before: Dictionary = story.state.snapshot()
		story.save()
		story.restart("continue")
		await wait_frames(4)
		attach()
		story.ui.typewriter = false
		if story.state.phase!=before.phase or JSON.stringify(story.state.flags)!=JSON.stringify(before.flags): fail("Reload lost progress in "+before.phase)
		return
	if route=="whole": await think()
	await snap("walk_"+story.state.phase+"_"+world.zone_id)
	var goals: Array = story.chapter().goals()
	if route!="slack":
		# See the optional people first.
		for extra in optional():
			if not extras.has(extra.key):
				extras[extra.key] = true
				goals = [extra]
				break
	if goals.is_empty():
		fail("No goal in "+story.state.phase)
		await wait_frames(60)
		return
	var goal: Dictionary = goals[0]
	if not await reach(goal.zone): return
	var phase: String = story.state.phase
	if not await walk(goal.at,18): return
	if story.busy: return
	await wait_frames(8)
	if not story.nearest.is_empty() and not story.busy and not world._settling:
		# The window is larger than the art, as it is on every real screen.
		var where: Vector2 = story.nearest.body.position if story.nearest.has("body") else story.nearest.at
		var feet: Vector2 = world.player.get_global_transform_with_canvas().origin+where-world.player.position
		if story.ui.prompt_at.distance_to(feet)>34: fail("Prompt for %s is misplaced: %s, not near %s" % [story.nearest.id,story.ui.prompt_at,feet])
	if story.nearest.is_empty():
		fail("Nothing to do at %s in %s" % [goal,phase])
		await wait_frames(120)
		return
	if story.nearest.at.distance_to(goal.at)>1:
		await walk(goal.at,8)
		await wait_frames(4)
	await tap(KEY_E)
	await wait_frames(4)

## Work the notebook the way a player would: J, across to the pages, down to one, down to the other.
func think() -> void:
	for link: Dictionary in story.links:
		if story.knows(link.id): continue
		var one: Array = link.get("any",link.get("a",[])).filter(story.knows)
		var two: Array = link.get("any",link.get("b",[])).filter(story.knows)
		var pair := []
		for a: String in one:
			for b: String in two:
				if a!=b and pair.is_empty(): pair = [a,b]
		if pair.is_empty(): continue
		await tap(KEY_J)
		await wait_frames(14)
		await tap(KEY_RIGHT)
		await wait_frames(4)
		for id: String in pair:
			var want: int = story.ui.pages.map(func(page): return page.id).find(id)
			while story.ui.page_at<want: await tap(KEY_DOWN)
			while story.ui.page_at>want: await tap(KEY_UP)
			await wait_frames(12)
			if id==pair[1]: await snap("weigh")
			await tap(KEY_E)
			await wait_frames(12)
		await snap("weighed")
		if not story.knows(link.id): fail("The notebook did not join %s: %s" % [pair,story.ui.page_says])
		var width: float = story.ui.FONT.get_string_size(story.ui.page_says,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
		if width>336: fail("The notebook's answer is too long: "+story.ui.page_says)
		await tap(KEY_J)
		await wait_frames(12)
		if story.ui.mode!="": fail("The notebook did not close")

func optional() -> Array:
	match story.state.phase:
		"d1_after": return [{"key":"shells1","zone":"village","at":Vector2(380,360)},{"key":"feed","zone":"village","at":Vector2(252,400)},{"key":"ledger","zone":"village","at":Vector2(618,472)},{"key":"dock","zone":"village","at":Vector2(716,466)},{"key":"rope","zone":"village","at":Vector2(738,468)},{"key":"stall1","zone":"village","at":Vector2(568,455)},{"key":"stall2","zone":"village","at":Vector2(568,455)},{"key":"umm","zone":"guest","at":Vector2(171,142)}]
		"d2_wake": return [{"key":"book2","zone":"village","at":Vector2(568,455)},{"key":"feed2","zone":"village","at":Vector2(204,404)},{"key":"shells2","zone":"village","at":Vector2(420,392)}]
		"d2_food": return [{"key":"shells3","zone":"village","at":Vector2(380,360)},{"key":"donkeys","zone":"village","at":Vector2(204,404)},{"key":"noon","zone":"fisher","at":Vector2(160,150)}]
		"d1_night": return [{"key":"post1","zone":"village","at":Vector2(738,468)}]
		"d2_net": return [{"key":"net_umm","zone":"village","at":Vector2(636,611)},{"key":"net_salem","zone":"village","at":Vector2(664,593)}]
		"d2_eve": return [{"key":"eve_hamad","zone":"village","at":Vector2(388,358)},{"key":"eve_alya","zone":"village","at":Vector2(446,386)}]
		"d2_night": return [{"key":"alya","zone":"village","at":Vector2(444,386)}]
		"d3_line": return [{"key":"maryam","zone":"weaver","at":Vector2(155,146)},{"key":"umm3","zone":"guest","at":Vector2(171,142)},{"key":"hamad","zone":"village","at":Vector2(403,380)},{"key":"alya3","zone":"fisher","at":Vector2(301,134)}]+([{"key":"h1","zone":"weaver","at":Vector2(155,146)},{"key":"h2","zone":"guest","at":Vector2(171,142)},{"key":"h3","zone":"village","at":Vector2(403,380)},{"key":"h4","zone":"village","at":Vector2(424,392)}] if route=="whole" else [])
		"d3_dusk": return [{"key":"salem","zone":"pearl_family","at":Vector2(180,128)},{"key":"post","zone":"village","at":Vector2(738,468)}]
	return []

func path(zone: Dictionary, a: Vector2, b: Vector2, radius: float, through: String) -> PackedVector2Array:
	var key: String = zone.id+through
	if not cache.has(key):
		var grid := AStarGrid2D.new()
		grid.region = Rect2i(0,0,int(zone.size[0]/4),int(zone.size[1]/4))
		grid.cell_size = Vector2(4,4)
		grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		grid.update()
		var walls: Array = zone.solids.map(func(s): return Rect2(s[0]-5,s[1]-1,s[2]+10,s[3]+8))
		for door: Dictionary in zone.doors:
			if door.id!=through: walls.append(Rect2(door.rect[0]-5,door.rect[1]-1,door.rect[2]+10,door.rect[3]+8))
		var edge := Rect2(5,7,zone.size[0]-10,zone.size[1]-9)
		for wall: Rect2 in walls:
			var cells := Rect2i(Vector2i((wall.position/4).ceil()),Vector2i.ZERO).expand(Vector2i((wall.end/4).ceil())).intersection(grid.region)
			grid.fill_solid_region(cells,true)
		for x in grid.region.size.x:
			for y in grid.region.size.y:
				if not edge.has_point(Vector2(x,y)*4): grid.set_point_solid(Vector2i(x,y),true)
		cache[key] = grid
	var grid: AStarGrid2D = cache[key]
	var start := near_open(grid,Vector2i((a/4).round()))
	var ends: Array = []
	for x in range(int((b.x-radius)/4),int((b.x+radius)/4)+1):
		for y in range(int((b.y-radius)/4),int((b.y+radius)/4)+1):
			var cell := Vector2i(x,y)
			if grid.is_in_boundsv(cell) and not grid.is_point_solid(cell) and Vector2(cell*4).distance_to(b)<=radius: ends.append(cell)
	ends.sort_custom(func(m,n): return Vector2(m*4).distance_to(b)<Vector2(n*4).distance_to(b))
	for cell: Vector2i in ends:
		var found := grid.get_point_path(start,cell)
		if found.size(): return found
	return PackedVector2Array()

func near_open(grid: AStarGrid2D, cell: Vector2i) -> Vector2i:
	for r in range(0,6):
		for dx in range(-r,r+1):
			for dy in range(-r,r+1):
				var next := cell+Vector2i(dx,dy)
				if grid.is_in_boundsv(next) and not grid.is_point_solid(next): return next
	return cell

func walk(target: Vector2, radius: float, through := "") -> bool:
	var zone_id: String = world.zone_id
	var zone: Dictionary = world._read_zone(zone_id)
	var points := path(zone,world.player.position,target,radius,through)
	if points.is_empty():
		fail("No path in %s from %s to %s" % [zone_id,world.player.position,target])
		return false
	var index := 0
	var stuck := 0
	var last: Vector2 = world.player.position
	while index<points.size():
		var d: Vector2 = points[index]-world.player.position
		if d.length()<2.6:
			index += 1
			continue
		steer(d)
		await physics_frame
		if story.busy or world.zone_id!=zone_id or world._transitioning:
			steer(Vector2.ZERO)
			return not story.busy
		stuck = stuck+1 if world.player.position.distance_to(last)<.1 else 0
		last = world.player.position
		if stuck>200:
			steer(Vector2.ZERO)
			fail("Stuck in %s at %s going to %s" % [zone_id,last,target])
			return false
	steer(Vector2.ZERO)
	await physics_frame
	return true

func reach(zone_id: String) -> bool:
	while world.zone_id!=zone_id:
		var previous := {world.zone_id:null}
		var queue := [world.zone_id]
		while queue.size():
			var here: String = queue.pop_front()
			for door: Dictionary in story.graph.get(here,[]):
				if not previous.has(door.target):
					previous[door.target] = [here,door]
					queue.append(door.target)
		if not previous.has(zone_id):
			fail("No way from %s to %s" % [world.zone_id,zone_id])
			await wait_frames(60)
			return false
		var step_zone := zone_id
		while previous[step_zone][0]!=world.zone_id: step_zone = previous[step_zone][0]
		var door: Dictionary = previous[step_zone][1]
		var start: String = world.zone_id
		if not await walk(Vector2(door.arrival[0],door.arrival[1]),5,door.id): return false
		var box := Rect2(door.rect[0],door.rect[1],door.rect[2],door.rect[3])
		var tries := 0
		while world.zone_id==start and tries<400:
			if story.busy: return false
			steer(box.get_center()+Vector2(0,2)-world.player.position)
			await physics_frame
			tries += 1
		steer(Vector2.ZERO)
		if world.zone_id==start:
			fail("Door did not open from %s to %s" % [start,step_zone])
			return false
		while world._transitioning: await process_frame
		await wait_frames(3)
		if story.busy: return false
	return true

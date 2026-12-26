extends Node2D
## Runs the chapters: who is where, what can be done, what is remembered. Free play resumes between scenes.
const STATE := preload("res://scripts/story/state.gd")
const NPC := preload("res://scenes/npc/npc.tscn")
const CLOCK := preload("res://scripts/foundation/clock.gd")
const PHASES := ["prologue","d1_wake","d1_after","d1_fire","d1_night","d2_wake","d2_net","d2_eve","d2_food","d2_supper","d2_search","d2_night","d3_wake","d3_pearl","d3_line","d3_dusk","end"]
const HOURS := {"prologue":17.9,"d1_wake":7.0,"d1_after":14.5,"d1_fire":19.7,"d1_night":21.0,"d2_wake":6.4,"d2_net":15.6,"d2_eve":18.9,"d2_food":11.6,"d2_supper":17.4,"d2_search":20.2,"d2_night":21.5,"d3_wake":5.35,"d3_pearl":10.5,"d3_line":15.4,"d3_dusk":18.5,"end":18.8}
## Which day a chapter falls on. The names are older than the calendar, and saves use the names.
const DAYS := {"prologue":1,"d1":1,"d2_wake":2,"d2_net":2,"d2_eve":2,"d2":3,"d3":4,"end":5}
const HOME := "dates_sleep"
static var boot := "title"
static var _windowed := false
var world: Node2D
var state: RefCounted = STATE.new()
var settings: RefCounted = preload("res://scripts/foundation/preferences.gd").new()
var clock: RefCounted = CLOCK.new()
var ui: Control
var line: Control
var dive: Node2D
var dream: Node
var title: Control
var audio: Node2D
var control: Control
var chapters: Array = []
var people: Dictionary
var notes: Dictionary
var talk: Dictionary
var links: Array
var npcs: Dictionary = {}
var spots: Array = []
var busy := false
var leaving := false
var nearest: Dictionary = {}
var cam_active := false
var cam_point := Vector2.ZERO
var cam_zoom := 1.0
var focused := true
var graph: Dictionary = {}
var said: Dictionary = {}
## What somebody has on for one scene, when it is not what they wear ashore.
var dress: Dictionary = {}
var faces: Dictionary = {}
var _cool := 0.0
var _demo_over := false
var _touch_shown := false
var _pips_age := 0.0
var _quit_row := false
var _pips: Array = []

func setup(owner_world: Node2D) -> void:
	world = owner_world
	_actions()
	people = _json("people")
	notes = _json("journal")
	talk = _json("small_talk")
	links = JSON.parse_string(FileAccess.get_file_as_string("res://data/story/links.json"))
	clock.config = _json("time")
	state.enabled = DisplayServer.get_name()!="headless" or "--save-test" in OS.get_cmdline_user_args()
	settings.load_settings()
	state.testing = boot.begins_with("test:")
	var hud: CanvasLayer = world.get_node("HUD")
	dive = preload("res://scripts/story/dive.gd").new()
	dive.story = self
	hud.add_child(dive)
	hud.move_child(dive,0)
	dream = preload("res://scripts/story/dream.gd").new()
	dream.story = self
	add_child(dream)
	title = preload("res://scripts/story/title.gd").new()
	title.story = self
	hud.add_child(title)
	control = preload("res://scripts/input/interact_control.gd").new()
	control.position = Vector2(326,152)
	control.size = Vector2(48,48)
	hud.add_child(control)
	control.activated.connect(interact)
	ui = preload("res://scripts/story/game_ui.gd").new()
	ui.story = self
	hud.add_child(ui)
	line = preload("res://scripts/story/line.gd").new()
	line.story = self
	hud.add_child(line)
	audio = preload("res://scripts/story/coastal_audio.gd").new()
	audio.story = self
	add_child(audio)
	ui.menu_requested.connect(pause_menu)
	ui.babble.connect(func(id: String): audio.voice(people.get(id,{}).get("voice","man"),id))
	ui.typewriter = settings.values.typewriter
	if settings.values.fullscreen and boot=="title" and not _windowed:
		_windowed = true
		window()
	var light: Node2D = preload("res://scripts/foundation/atmosphere.gd").new()
	light.clock = clock
	light.world = world
	add_child(light)
	for file in ["day_one","day_two","day_three","finale","good_day"]:
		var chapter: Node = load("res://scripts/story/chapters/%s.gd" % file).new()
		chapter.s = self
		add_child(chapter)
		chapters.append(chapter)
	for path in DirAccess.get_files_at("res://data/zones"):
		if not path.ends_with(".json"): continue
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones/"+path))
		graph[data.id] = data.doors

func _json(id: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/story/%s.json" % id))

func _actions() -> void:
	var keys := {"interact":[KEY_E,KEY_SPACE,KEY_ENTER],"menu":[KEY_ESCAPE],"notebook":[KEY_J,KEY_TAB]}
	var pads := {"interact":[JOY_BUTTON_A],"menu":[JOY_BUTTON_START,JOY_BUTTON_B],"notebook":[JOY_BUTTON_Y],"move_left":[JOY_BUTTON_DPAD_LEFT],"move_right":[JOY_BUTTON_DPAD_RIGHT],"move_up":[JOY_BUTTON_DPAD_UP],"move_down":[JOY_BUTTON_DPAD_DOWN]}
	var sticks := {"move_left":[JOY_AXIS_LEFT_X,-1.0],"move_right":[JOY_AXIS_LEFT_X,1.0],"move_up":[JOY_AXIS_LEFT_Y,-1.0],"move_down":[JOY_AXIS_LEFT_Y,1.0]}
	for id: String in keys:
		if not InputMap.has_action(id): InputMap.add_action(id)
		else: InputMap.action_erase_events(id)
		for key in keys[id]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(id,event)
	if InputMap.has_meta("pads"): return
	InputMap.set_meta("pads",true)
	for id: String in pads:
		for button in pads[id]:
			var event := InputEventJoypadButton.new()
			event.button_index = button
			InputMap.action_add_event(id,event)
	for id: String in sticks:
		var event := InputEventJoypadMotion.new()
		event.axis = sticks[id][0]
		event.axis_value = sticks[id][1]
		InputMap.action_add_event(id,event)
		InputMap.action_set_deadzone(id,.35)

# ---- starting, saving, leaving

func begin() -> void:
	var mode := boot
	boot = "title"
	world._touch.visible = false
	if mode=="new":
		_fresh()
		return
	if mode.begins_with("test:end:"):
		jump("d3_dusk")
		if not mode.ends_with("slack"): state.set_flag("alya_line")
		if mode.ends_with("whole"): chapters[3].rehearse_whole()
		run(chapters[3]._descent)
		return
	if mode.begins_with("test:"):
		jump(mode.trim_prefix("test:"))
		return
	if mode=="dream" and state.read(PHASES):
		world.open_zone(HOME)
		world._curtain.modulate.a = 1
		run(func():
			await dream.play()
			restart("title"))
		return
	if mode=="continue" and state.read(PHASES):
		resume()
		return
	world.open_zone("village","harbour")
	show_title()

func _fresh() -> void:
	var kept := {}
	if state.read(PHASES):
		for key: String in state.flags:
			if _keeps(key): kept[key] = state.flags[key]
	state.flags = kept
	state.journal = []
	state.phase = "prologue"
	state.minutes = HOURS.prologue*60
	clock.minutes = state.minutes
	run(chapters[0].prologue)

## Endings, and anywhere you have been asleep, belong to the player and not to one telling.
func _keeps(key: String) -> bool:
	return key.begins_with("ending_") or key.begins_with("dream_") or key.begins_with("shape_") or key in ["finished","dreamt"]

func resume() -> void:
	clock.minutes = state.minutes
	if state.phase=="prologue":
		_fresh()
		return
	# Saves from before 0.2 may lack something that was said to them.
	if is_after("d3_pearl") and state.phase!="end" and not "the_law" in state.journal: state.note("the_law")
	var zone: String = state.zone
	var spot: Vector2 = state.at
	if not graph.has(zone):
		zone = HOME
		spot = Vector2(191,137)
	go(zone,spot)
	world._curtain.modulate.a = 1
	world._fade_to(0,.7)
	_free()

func jump(phase: String) -> void:
	state.flags = {}
	state.journal = []
	for chapter: Node in chapters: chapter.rehearse(PHASES.find(phase))
	state.phase = phase
	state.minutes = _minutes(phase)
	clock.minutes = state.minutes
	state.zone = HOME
	state.at = Vector2(191,137)
	if phase=="prologue":
		_fresh()
		return
	go(HOME if not phase in ["d2_food","d3_pearl","d3_line","d3_dusk"] else "village",Vector2(191,137) if not phase in ["d2_food","d3_pearl","d3_line","d3_dusk"] else Vector2(600,480))
	_free()
	for chapter: Node in chapters:
		if chapter.has_method("on_phase"): chapter.on_phase(phase)

func restart(mode: String) -> void:
	boot = mode
	leaving = true
	get_tree().reload_current_scene()

func save() -> void:
	if state.phase=="prologue" or dream.active or not is_instance_valid(world.player): return
	if graph.has(world.zone_id):
		state.zone = world.zone_id
		state.at = world.player.position
	state.minutes = clock.minutes
	if not state.write(): ui.notify("This device would not keep the save.")

func enter(phase: String) -> void:
	if demo() and is_later(phase,"d2_wake"):
		_demo_over = true
		phase = "d2_wake"
	state.phase = phase
	said.clear()
	state.minutes = _minutes(phase)
	refresh()
	for chapter: Node in chapters:
		if chapter.has_method("on_phase"): chapter.on_phase(phase)

func is_later(a: String, b: String) -> bool: return PHASES.find(a)>=PHASES.find(b)

func _minutes(phase: String) -> float:
	return HOURS[phase]*60+(day_of(phase)-1)*1440

func day_of(phase: String) -> int:
	return DAYS.get(phase,DAYS.get(phase.left(2),1))

func is_after(phase: String) -> bool:
	return PHASES.find(state.phase)>=PHASES.find(phase)

# ---- scenes

func run(scene: Callable) -> void:
	if busy: return
	save()
	busy = true
	nearest = {}
	ui.prompt = ""
	_lock()
	await scene.call()
	if leaving: return
	if _demo_over:
		await chapters[0].demo_end()
		restart("title")
		return
	busy = false
	cam_active = false
	ui.hide_words()
	audio.release()
	refresh()
	_free()
	save()

func _lock() -> void:
	if is_instance_valid(world.player):
		world.player.movement_enabled = false
		world.player.velocity = Vector2.ZERO
	world._touch.visible = false

func _free() -> void:
	if busy or not is_instance_valid(world.player): return
	world.player.movement_enabled = ui.mode=="" and not title.visible
	world.player._held_at_arrival = world.player.movement_input.read_direction()
	world._touch.visible = touch() and ui.mode==""

func touch() -> bool:
	return world._touch.wanted

func speak(who: String, text: String) -> void:
	if who=="":
		ui.top = false
		ui.narrate(text)
	else:
		var id := who.get_slice(":",0)
		var face := who.replace(":","_") if who!="thani" or not dive.active else "thani_sea"
		var info: Dictionary = people.get(id,{})
		var path := "res://assets/portraits/%s.png" % (face if info.get("face","")=="" or face!=id else info.face)
		var body: Node2D = world.player if id=="thani" else npcs.get(id)
		ui.top = false
		if body!=null and not dive.active:
			ui.top = body.get_global_transform_with_canvas().origin.y>158 if not ui.large() else world.settled(body.position).y>136
			if body!=world.player: body.speaking = true
		ui.say(id,info.get("name",id.capitalize()),load(path) if ResourceLoader.exists(path) else null,text)
	await ui.advanced

func small_talk(id: String) -> void:
	var here: Dictionary = talk.get(state.phase,{})
	var options: Array = here.get(id,talk.any.get(id,[["|..."]]))
	var turn: int = said.get(id,0)
	said[id] = turn+1
	for entry: String in options[mini(turn,options.size()-1)]:
		if entry.begins_with("@"):
			note(entry.substr(1))
			continue
		var cut := entry.find("|")
		await speak(entry.substr(0,cut),entry.substr(cut+1))

func focus(target: Variant, zoom := 2.0) -> void:
	var point := Vector2.ZERO
	if target is Vector2: point = target
	elif target is Array:
		for id: String in target: point += (world.player if id=="thani" else npcs[id]).position/target.size()
	else: point = (world.player if target=="thani" else npcs[target]).position
	cam_point = point+Vector2(0,20/zoom if zoom>1 else 26)
	cam_zoom = zoom
	cam_active = true

func place(id: String, spot: Vector2, direction := Vector2.DOWN) -> Node2D:
	if npcs.has(id) and is_instance_valid(npcs[id]):
		npcs[id].position = spot
		npcs[id].look(direction)
		return npcs[id]
	var body: Node2D = NPC.instantiate()
	body.configure(id,dress.get(id,people[id].art))
	body.position = spot
	world.zone.get_node("Foreground").add_child(body)
	body.look(direction)
	npcs[id] = body
	return body

func remove(id: String) -> void:
	if npcs.has(id) and is_instance_valid(npcs[id]): npcs[id].queue_free()
	npcs.erase(id)

func walk_player(points: Array, pace := 60.0) -> void:
	var player: CharacterBody2D = world.player
	for goal: Vector2 in points:
		while is_instance_valid(player) and player.position.distance_to(goal)>.6:
			var delta := minf(get_process_delta_time(),.05)
			player.turn(goal-player.position)
			player.position = player.position.move_toward(goal,pace*delta)
			player.appearance.show_motion(player.facing,true,delta)
			await get_tree().process_frame
	player.appearance.show_motion(player.facing,false,0)

func go(zone: String, spot: Vector2, direction := Vector2.DOWN) -> void:
	cam_active = false
	var data: Dictionary = world._read_zone(zone)
	if zone=="village" or graph.has(zone):
		# A changed wall must never trap an old save.
		var feet := Rect2(spot-Vector2(3,5),Vector2(6,5))
		for solid: Array in data.solids:
			if Rect2(solid[0],solid[1],solid[2],solid[3]).intersects(feet) and not busy:
				var safe: Array = data.markers.get("view",data.markers.get("arrival"))
				spot = Vector2(safe[0],safe[1])
				break
	world._install_zone(data,spot)
	world.player.turn(direction)
	if busy: _lock()

func note(id: String) -> void:
	if state.note(id): ui.notify("Written in the notebook")

func sfx(id: String, volume := -10.0) -> void:
	audio.play(id,volume)

# ---- places

func prepare(data: Dictionary) -> Dictionary:
	if data.id!="village": return data
	var result := data.duplicate(true)
	result.props = result.props.filter(func(p): return not str(p.texture).ends_with("/donkey.png") and not (str(p.texture).contains("/dhow_") and not state.has("dhow_home")))
	return result

func on_zone() -> void:
	npcs.clear()
	if dream.active:
		dream.on_zone()
		return
	refresh()

func on_travel(_from: String, _to: String) -> void:
	pass

func chapter() -> Node:
	var index := PHASES.find(state.phase)
	if state.phase in ["d2_net","d2_eve"]: return chapters[4]
	return chapters[0 if index<5 else (1 if index<12 else (2 if index<15 else 3))]

func _donkeys() -> void:
	var pen := [[188,352],[214,351],[244,351],[186,379],[216,379],[244,378],[230,365]]
	for i in (7 if state.phase=="d2_food" else 6):
		var sprite := Sprite2D.new()
		sprite.texture = load("res://assets/investigation/donkey_%d.png" % (i%3))
		sprite.position = Vector2(pen[i][0],pen[i][1])
		sprite.offset = Vector2(0,-11)
		sprite.add_to_group("dressing")
		world.zone.get_node("Foreground").add_child(sprite)

func refresh() -> void:
	if busy or title.visible or not is_instance_valid(world.zone): return
	for id: String in npcs.keys(): remove(id)
	get_tree().call_group("dressing","queue_free")
	spots.clear()
	if world.zone_id=="village": _donkeys()
	for entry: Dictionary in chapter().cast(world.zone_id):
		var body := place(entry.id,entry.at,entry.dir)
		body.watch = world.player
		if entry.get("lying",false): body.lie()
	spots = chapter().spots(world.zone_id)
	if world.zone_id=="village" and state.has("dream_stairs"): spots.append({"id":"low_door","at":Vector2(604,622),"label":"The watchtower","mark":false,"act":func(): await speak("","There's no low door in this wall. I put my hand where it would have been. The clay was warm.")})
	for entry: Dictionary in chapter().cast(world.zone_id):
		spots.append({"id":"npc:"+entry.id,"at":entry.at,"label":people[entry.id].name,"act":entry.talk,"mark":entry.mark,"body":npcs[entry.id]})
	_pips_age = 0

func _process(delta: float) -> void:
	if not is_instance_valid(world.player): return
	_cool = maxf(0,_cool-delta)
	state.minutes = maxf(state.minutes,0)
	if absf(clock.minutes-state.minutes)>1 and not title.visible: clock.minutes = move_toward(clock.minutes,state.minutes,delta*maxf(90,absf(clock.minutes-state.minutes)*.8))
	for id: String in npcs:
		if is_instance_valid(npcs[id]) and not ui.mode in ["say","choose"]: npcs[id].speaking = false
	control.visible = (not busy or dream.active and dream.free) and ui.mode=="" and not title.visible and touch() and not world._transitioning
	if not dream.active: control.available = not nearest.is_empty()
	if dive.active: world._touch.visible = dive.control and touch() and ui.mode==""
	elif not busy and not title.visible:
		if ui.mode!="":
			world._touch.visible = false
			world.player.movement_enabled = false
		elif not world._transitioning:
			world._touch.visible = touch()
			if not world.player.movement_enabled: _free()
	if busy or ui.mode!="" or title.visible or world._transitioning: return
	_find_nearest()
	chapter().tick(world.zone_id,world.player.position)
	_pips_age -= delta
	if _pips_age<=0:
		_pips_age = .4
		_pips = chapter().goals()

func _find_nearest() -> void:
	nearest = {}
	var best := 27.0
	for entry: Dictionary in spots:
		var where: Vector2 = entry.body.position if entry.has("body") and is_instance_valid(entry.body) else entry.at
		var distance: float = world.player.position.distance_to(where)
		if distance<best:
			best = distance
			nearest = entry
			ui.prompt_at = world.get_viewport().canvas_transform*(where)+Vector2(0,-30 if entry.has("body") else -14)
	ui.prompt = nearest.get("label","")
	if ui.prompt!="" and not touch(): ui.prompt = ui.key("interact")+": "+tr(ui.prompt)

## Nobody holds a conversation standing inside somebody else.
func _step_back(body: Node2D) -> void:
	if world.player.position.distance_to(body.position)>=15: return
	var solids: Array = world._read_zone(world.zone_id).solids.map(func(s): return Rect2(s[0],s[1],s[2],s[3]))
	var best := Vector2.INF
	for side in [Vector2(-17,2),Vector2(17,2),Vector2(-13,13),Vector2(13,13)]:
		var goal: Vector2 = body.position+side
		var feet := Rect2(goal-Vector2(4,6),Vector2(8,7))
		if solids.any(func(wall): return wall.intersects(feet)): continue
		if goal.distance_to(world.player.position)<best.distance_to(world.player.position): best = goal
	if best!=Vector2.INF: await walk_player([best],90)
	world.player.turn(body.position-world.player.position)
	if not body.lying: body.look(world.player.position-body.position)

## Keys and clicks belong here, not to the round button, which desktop browsers hide.
func _input(event: InputEvent) -> void:
	if busy or nearest.is_empty() or ui.mode!="" or title.visible or get_viewport().is_input_handled(): return
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and not touch() and event.position.distance_to(ui.prompt_at+Vector2(0,10))<30
	if event.is_action_pressed("interact") or clicked:
		get_viewport().set_input_as_handled()
		interact()

func interact() -> void:
	if dream.active:
		dream.act()
		return
	if busy or _cool>0 or ui.mode!="" or nearest.is_empty() or world._transitioning or title.visible: return
	_cool = .3
	var entry := nearest
	if entry.has("body"):
		world.player.turn(entry.body.position-world.player.position)
		run(func():
			await _step_back(entry.body)
			focus([entry.body.actor_id,"thani"])
			await entry.act.call())
	else: run(entry.act)

# ---- guidance

func objective_text() -> String:
	return "" if busy else chapter().objective()

func pips() -> Array:
	var out := []
	for goal: Dictionary in _pips:
		var spot: Variant = _toward(goal)
		if spot==null: continue
		var at: Vector2 = world.get_viewport().canvas_transform*(spot as Vector2)+Vector2(0,-32 if goal.zone==world.zone_id else -24)
		var inner := Rect2(14,42,356,150)
		if inner.has_point(at): out.append({"at":at,"edge":false})
		else:
			var middle := Vector2(192,112)
			var direction := (at-middle).normalized()
			var reach: float = minf(absf(172/direction.x) if direction.x!=0 else INF,absf((70 if direction.y<0 else 84)/direction.y) if direction.y!=0 else INF)
			out.append({"at":middle+direction*reach,"edge":true,"direction":direction})
	return out

func _toward(goal: Dictionary) -> Variant:
	if goal.zone==world.zone_id: return goal.at
	var queue := [[world.zone_id,null]]
	var seen := {world.zone_id:true}
	while queue.size():
		var step: Array = queue.pop_front()
		for door: Dictionary in graph.get(step[0],[]):
			if seen.has(door.target): continue
			seen[door.target] = true
			var first: Vector2 = step[1] if step[1]!=null else Vector2(door.arrival[0],door.arrival[1])
			if door.target==goal.zone: return first
			queue.append([door.target,first])
	return null

# ---- notebook and menus

func knows(id: String) -> bool:
	return id in state.journal

## Hold two pages against each other. The player does the thinking, and the notebook only answers.
func weigh(first: String, second: String) -> String:
	if first==second: return "It agrees with itself."
	var near := false
	for link: Dictionary in links:
		var one: Array = link.get("any",link.get("a",[]))
		var two: Array = link.get("any",link.get("b",[]))
		var fits: bool = first in one and second in two or second in one and first in two
		if fits:
			if knows(link.id): return "I've made sense of that already."
			state.note(link.id)
			sfx("pearl",-8)
			save()
			refresh()
			return link.say
		if not knows(link.id) and (first in one or first in two or second in one or second in two):
			if one.any(knows) and two.any(knows): near = true
	return "Not with each other. But one of them itches." if near else "They could both be true."

func book_page(tab: int) -> Array:
	var list := []
	if tab==0:
		list.append({"title":phase_name(),"text":chapter().objective()+"."})
		for text: String in chapter().thoughts(): list.append({"title":"","text":text})
	elif tab==1:
		for i in range(state.journal.size()-1,-1,-1):
			var entry: Dictionary = notes.get(state.journal[i],{})
			if not entry.is_empty(): list.append({"title":entry.title,"text":entry.text,"id":state.journal[i],"worked":links.any(func(one): return one.id==state.journal[i])})
		if list.is_empty(): list.append({"title":"","text":"Nothing yet."})
	elif tab==3: list = dream.pages()
	else:
		for id: String in people:
			var lines: Array = people[id].get("known",[])
			var known := ""
			for item: Dictionary in lines:
				if item.get("when","")=="" or state.has(item.when) or item.when in state.journal: known = item.text if item.get("replace",false) else (known+" "+item.text).strip_edges()
			if known!="": list.append({"title":people[id].name,"text":known,"face":_face(id)})
	return list

## Pictures are kept: a texture released while the page is drawing comes out white.
func _face(id: String) -> Texture2D:
	if not faces.has(id): faces[id] = load("res://assets/portraits/%s.png" % id)
	return faces[id]

func phase_name() -> String:
	var day: String = ["","Day One","Day Two","Day Three","Day Four",""][day_of(state.phase)] if state.phase!="prologue" else ""
	var part: String = {"wake":"morning","after":"afternoon","fire":"evening","night":"night","net":"afternoon","eve":"evening","food":"midday","supper":"evening","search":"night","pearl":"midday","line":"afternoon","dusk":"sunset"}.get(state.phase.substr(3),"")
	return day+", "+part if day!="" else "The Red Island"

func test_build() -> bool:
	if OS.has_feature("production"): return false
	if OS.has_feature("web"): return bool(JavaScriptBridge.eval("new URLSearchParams(location.search).has('test')"))
	return OS.is_debug_build() or OS.has_feature("editor")

func show_title() -> void:
	title.show()
	_lock()
	var rows := []
	if state.read(PHASES) and state.phase!="prologue":
		if state.phase!="end" and not (demo() and is_after("d2_wake")): rows.append({"label":"Continue","detail":phase_name(),"run":func(): restart("continue")})
	rows.append({"label":"New Game","run":func():
		if rows.size()>2 and rows[0].label=="Continue": ui.open_menu("Begin again?",[{"label":"Yes, begin again","run":func(): restart("new")},{"label":"No, go back","run":show_title}],show_title)
		else: restart("new")})
	if state.has("finished"):
		rows.append({"label":"Chapters","run":chapter_menu})
		if state.has("dreamt"): rows.append({"label":"Lie down","run":func(): restart("dream")})
	if demo(): rows = rows.filter(func(row): return not row.label in ["Chapters"])
	rows.append({"label":"Settings","run":settings_menu})
	if OS.has_feature("pc") and not OS.has_feature("web"): _quit_row = true
	rows.append({"label":"Credits","run":credits_menu})
	if test_build(): rows.append({"label":"Test chapters","run":test_menu})
	if _quit_row and not test_build(): rows.append({"label":"Leave the game","run":get_tree().quit})
	ui.open_menu("The Red Island",rows)
	ui.mode = "title"

func chapter_menu() -> void:
	var rows := []
	for pair in [["prologue","The evening before"],["d1_wake","Day One"],["d2_wake","Day Two"],["d2_food","Day Three"],["d3_wake","Day Four"],["d3_line","The last afternoon"],["d3_dusk","The dock, sunset"]]:
		rows.append({"label":pair[1],"run":func(): _replay(pair[0])})
	ui.open_menu("Chapters",rows,show_title)

## Replaying keeps what the player did before that day, so other endings need no second full run.
func _replay(phase: String) -> void:
	var kept: Dictionary = state.flags.duplicate()
	if phase=="prologue":
		restart("new")
		return
	jump(phase)
	for key: String in kept:
		if _keeps(key): state.flags[key] = kept[key]
	if phase in ["d3_line","d3_dusk"]:
		for key in ["alya_line","answered","listened","cups","promise"]+(["hamad_truth","told_maryam","told_umm","told_alya","message_bilal","message_majid","hold_maryam","hold_umm","hold_hamad","hold_saeed"] if phase=="d3_dusk" else []):
			if kept.has(key): state.flags[key] = kept[key]
	state.write()
	restart("continue")

func test_menu() -> void:
	var rows := []
	for phase: String in PHASES: rows.append({"label":phase,"run":func(): restart("test:"+phase)})
	for id in ["slack","juma","self","whole"]: rows.append({"label":"ending: "+id,"run":func(): restart("test:end:"+id)})
	ui.open_menu("Test chapters",rows,show_title)

func settings_menu() -> void:
	var rows := []
	for pair in [["music","Music"],["ambience","Sea and wind"],["voices","Voices"],["effects","Footsteps and effects"]]:
		rows.append({"label":pair[1],"detail":"%d%%" % roundi(settings.values[pair[0]]*100),"run":func():
			var next := snappedf(settings.values[pair[0]]+.25,.25)
			_change(pair[0],0.0 if next>1 else next)})
	rows.append({"label":"Text","detail":"Letter by letter" if settings.values.typewriter else "All at once","run":func(): _change("typewriter",not settings.values.typewriter)})
	rows.append({"label":"Text size","detail":"Large" if settings.values.large else "Normal","run":func(): _change("large",not settings.values.large)})
	rows.append({"label":"Guidance","detail":"Shown" if settings.values.guidance else "Hidden","run":func(): _change("guidance",not settings.values.guidance)})
	if not OS.has_feature("web") and not OS.has_feature("mobile"): rows.append({"label":"Full screen","detail":"On" if DisplayServer.window_get_mode()>=DisplayServer.WINDOW_MODE_FULLSCREEN else "Off","run":func():
		settings.values.fullscreen = DisplayServer.window_get_mode()<DisplayServer.WINDOW_MODE_FULLSCREEN
		window()
		_change("fullscreen",settings.values.fullscreen)})
	if not OS.has_feature("web") and not OS.has_feature("mobile") and not settings.values.fullscreen: rows.append({"label":"Window size","detail":"%d × %d" % [384*int(settings.values.scale),216*int(settings.values.scale)],"run":func():
		var most := maxi(2,mini(DisplayServer.screen_get_usable_rect().size.x/384,DisplayServer.screen_get_usable_rect().size.y/216))
		settings.values.scale = float(2 if int(settings.values.scale)>=most else int(settings.values.scale)+1)
		window()
		_change("scale",settings.values.scale)})
	rows.append({"label":"All sound","detail":"Off" if settings.values.muted else "On","run":func(): _change("muted",not settings.values.muted)})
	ui.open_menu("Settings",rows,show_title if title.visible else pause_menu)

## Always a whole number of screen pixels to every painted one.
func window() -> void:
	if OS.has_feature("web") or OS.has_feature("mobile") or DisplayServer.get_name()=="headless": return
	if settings.values.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	var want := Vector2i(384,216)*int(settings.values.scale)
	var room := DisplayServer.screen_get_usable_rect()
	DisplayServer.window_set_size(want)
	DisplayServer.window_set_position(room.position+(room.size-want)/2)

func demo() -> bool: return OS.has_feature("demo") or "--demo" in OS.get_cmdline_user_args()

func _change(key: String, value: Variant) -> void:
	settings.values[key] = value
	settings.save_settings()
	ui.typewriter = settings.values.typewriter
	var keep: int = ui.selected
	settings_menu()
	ui.selected = keep

func credits_menu() -> void:
	ui.open_menu("The Red Island",[{"label":"Created by Bintaryam"},{"label":"Umm Al Duwais, Bu Darya and the noon donkey"},{"label":"belong to the people of this coast."},{"label":"What they do in this story is invented."},{"label":"Type: Handjet and Jersey 20, OFL"},{"label":"Made with Godot Engine"}],show_title if title.visible else pause_menu)

func pause_menu() -> void:
	if busy: return
	save()
	var rows := [{"label":"Back to the island","run":_unpause},{"label":"Settings","run":settings_menu},{"label":"Save and leave","detail":"to the title","run":func(): restart("title")}]
	ui.open_menu(phase_name(),rows,_unpause)

func _unpause() -> void:
	ui.close()
	_free()

func _notification(what: int) -> void:
	# Back on a phone means what Esc means at a desk.
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		for down in [true,false]:
			var event := InputEventAction.new()
			event.action = "menu"
			event.pressed = down
			Input.parse_input_event(event)
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST] and world!=null and not busy and is_instance_valid(world.player) and not title.visible and not world._transitioning: save()

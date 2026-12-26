extends Node
## The whole game: a day that is empty, a night that is not. Nothing is ever explained in words.
const WORLD := preload("res://scripts/world/world.gd")
const SAVE := preload("res://scripts/island/save.gd")
const PREFS := preload("res://scripts/foundation/preferences.gd")
const HUD := preload("res://scripts/island/hud.gd")
const SOUND := preload("res://scripts/island/sound.gd")
const PLACES := {"sea":preload("res://scripts/island/places/sea.gd"),"white":preload("res://scripts/island/places/white.gd"),"majlis":preload("res://scripts/island/places/majlis.gd"),"desert":preload("res://scripts/island/places/desert.gd"),"noon":preload("res://scripts/island/places/noon.gd"),"washing":preload("res://scripts/island/places/washing.gd"),"sky":preload("res://scripts/island/places/sky.gd"),"stairs":preload("res://scripts/island/places/stairs.gd"),"deep":preload("res://scripts/island/places/deep.gd"),"boat":preload("res://scripts/island/places/boat.gd"),"alley":preload("res://scripts/island/places/alley.gd"),"garden":preload("res://scripts/island/places/garden.gd"),"shore":preload("res://scripts/island/places/shore.gd"),"grove":preload("res://scripts/island/places/grove.gd"),"wedding":preload("res://scripts/island/places/wedding.gd"),"city":preload("res://scripts/island/places/city.gd"),"flat":preload("res://scripts/island/places/flat.gd"),"marks":preload("res://scripts/island/places/marks.gd"),"morning":preload("res://scripts/island/places/morning.gd")}
const SOULS := SAVE.SOULS
## Where nobody follows you.
const CALM := ["deep","stairs","boat","shore","city","flat","marks","morning"]
const DAY := preload("res://scripts/island/places/day.gd")
const HOME := "dates_sleep"
const MAT := Vector2(145,116)

signal moved

var world: Node2D
var save: RefCounted = SAVE.new()
var settings: RefCounted = PREFS.new()
var hud: CanvasLayer
var sound: Node
var mode := "title"   # title, menu, play, busy, test, credits
var dreaming := false
var double := false   # woke, but did not
var place: Node2D
var near: Dictionary = {}
var still := 0.0
var forced := ""
var clock := {"minutes":600.0}
var npcs := {}
var tint := CanvasModulate.new()
## The day runs from 0, morning, to 1, when nobody can stay awake.
var hour := 0.0
var lids := 0.0
var sitting := false
var rested := false
## Where the television has got to tonight.
var tv_world := ""
## What is not as it was, today.
var today: Array = []
## What tonight changed; it shines beside the bed in the morning.
var news: Array = []
## Where the menu goes back to.
var menu_from := "play"
var _last := Vector2.ZERO
var _cool := 0.0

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

func setup(w: Node2D) -> void:
	_actions()
	world = w
	process_priority = 1
	save.enabled = DisplayServer.get_name()!="headless" or OS.has_environment("RED_ISLAND_SAVE")
	# On the Web the test address keeps a save of its own.
	save.testing = test_build() and (OS.has_feature("web") or "--test-save" in OS.get_cmdline_user_args())
	settings.load_settings()
	save.read()
	add_child(tint)
	sound = SOUND.new()
	sound.game = self
	add_child(sound)
	hud = HUD.new()
	hud.game = self
	add_child(hud)
	apply_window()
	open_title()

func test_build() -> bool:
	if OS.has_feature("production") or not ProjectSettings.get_setting("red_island/development_tools",false): return false
	if OS.has_feature("web"): return bool(JavaScriptBridge.eval("location.search.includes('test')"))
	return true

func volume() -> float:
	return 0.0 if settings.values.muted else float(settings.values.effects)

func set_volume(step: float) -> void:
	settings.values.effects = clampf(float(settings.values.effects)+step,0,1)
	settings.values.muted = false
	settings.save_settings()
	sfx("knock",-12)

func apply_window() -> void:
	if OS.has_feature("web") or OS.has_feature("mobile") or DisplayServer.get_name()=="headless": return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings.values.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST,NOTIFICATION_WM_GO_BACK_REQUEST]:
		save.write()
		if what==NOTIFICATION_WM_GO_BACK_REQUEST and mode=="play" and not dreaming: open_menu()

# ---- places

func place_id() -> String:
	return world.zone_id.trim_prefix("dream_") if dreaming else ""

func prepare(data: Dictionary) -> Dictionary:
	return DAY.prepare(data)

## Called by the world once a place exists.
func furnish(data: Dictionary) -> void:
	near = {}
	stand()
	place = null
	var id: String = data.id
	if id.begins_with("dream_"):
		place = PLACES[id.trim_prefix("dream_")].new()
	else: place = DAY.new()
	place.game = self
	place.world = world
	world.zone.add_child(place)
	place.furnish()
	_dress()
	if dreaming:
		_duwais_reset()
		_haunt()
	else:
		var gulls: Node2D = preload("res://scripts/world/gulls.gd").new()
		gulls.world = world
		if world.zone_id=="village" and (save.data.nights<3 or save.data.ending=="alone"): world.zone.add_child(gulls)
	moved.emit()

func go_day(zone: String, at: Vector2) -> void:
	dreaming = false
	world.install(DAY.prepare(WORLD.read_zone(zone)),at)

func go_dream(id: String, at := Vector2.INF, from := "") -> void:
	dreaming = true
	var maker: Node2D = PLACES[id].new()
	var data: Dictionary = maker.zone_data(id)
	var start: Vector2 = maker.arrive if at==Vector2.INF else at
	maker.free()
	world.install(data,start)
	# Come out of the door that leads back, if there is one.
	var back: Vector2 = place.landing(from) if at==Vector2.INF and from!="" else Vector2.INF
	if back!=Vector2.INF:
		world.player.place(back)
		world.update_camera()
	if not id in save.data.seen: save.data.seen.append(id)
	save.data.visits[id] = int(save.data.visits.get(id,0))+1
	if place.has_method("entered"): place.entered()

## From one dream into another.
func pass_to(id: String, at := Vector2.INF) -> void:
	if mode!="play": return
	mode = "busy"
	sfx("bubbles",-14)
	var from := place_id()
	await world.fade_to(1,.5).finished
	go_dream(id,at,from)
	await get_tree().create_timer(.25).timeout
	await world.fade_to(0,.8).finished
	mode = "play"
	_release()

func _release() -> void:
	world.player._held_at_arrival = world.player.movement_input.read_direction()

# ---- starting, sleeping, waking

func open_title() -> void:
	mode = "title"
	dreaming = false
	sound.tune = false
	double = false
	lids = 0
	_to_bed()
	world._curtain.modulate.a = 0
	hud.pick = 0
	if world._touch.wanted: hud.by = "touch"
	if roll("shore"): hud.shore_figure = true

func open_menu() -> void:
	menu_from = "title" if mode=="title" else "play"
	mode = "menu"
	hud.pick = 0

func close_menu() -> void: mode = menu_from

func _new_day() -> void:
	today = []
	if not save.enabled or save.data.nights<1: return
	var pool: Array = DAY.TODAY.keys()
	# What has not been seen yet comes first.
	var fresh: Array = pool.filter(func(id): return not id in save.data.quiet)
	if fresh.size()>=2: pool = fresh
	pool.shuffle()
	today = pool.slice(0,2 if save.data.nights<8 else 3)
	for id: String in today:
		if not id in save.data.quiet: save.data.quiet.append(id)

## You wake where you fell asleep.
func _to_bed() -> void:
	var bed: Array = save.data.bed
	go_day(bed[0],Vector2(bed[1],bed[2]))

func begin() -> void:
	if mode!="title": return
	var dim := create_tween()
	dim.tween_property(hud,"dim",1.0,.8)
	mode = "leaving"
	await dim.finished
	mode = "busy"
	world._curtain.modulate.a = 1
	hud.shore_figure = false
	hour = 0
	_new_day()
	_to_bed()
	lie()
	lids = 1
	hud.dim = 0
	await world.fade_to(0,.1).finished
	await _open_eyes()

func _open_eyes() -> void:
	var open := create_tween()
	open.tween_property(self,"lids",.6,.9)
	open.tween_interval(.35)
	open.tween_property(self,"lids",0.0,1.2)
	await open.finished
	stand()
	mode = "play"
	_release()

## Where you lie down decides where you go.
func dream_for(zone: String, at: Vector2) -> String:
	if save.data.nights==0: return "majlis" if zone=="dates_family" else "sea"
	if {"dates_family":"majlis","merchant_majlis":"wedding","clay_kitchen":"grove","clay_store":"grove"}.has(zone): return {"dates_family":"majlis","merchant_majlis":"wedding","clay_kitchen":"grove","clay_store":"grove"}[zone]
	var house := zone.get_slice("_",0)
	if zone=="village":
		if at.x>640 and at.y>430: return "boat"
		if at.x<275 and at.y>320 and at.y<450: return "noon"
		if at.distance_to(Vector2(424,365))<44: return "garden"
		return "alley"
	return {"dates":"sea","guest":"white","merchant":"desert","pearl":"boat","fisher":"sky","weaver":"washing","clay":"garden"}.get(house,"sea")

func sleep() -> void:
	if mode!="play" or dreaming: return
	mode = "busy"
	near = {}
	lie()
	sfx("bubbles",-14,.7)
	var close := create_tween()
	close.tween_property(self,"lids",1.0,(1.0-lids)*2.2+.2)
	await close.finished
	world._curtain.modulate.a = 1
	var at: Vector2 = world.player.position
	var to := dream_for(world.zone_id,at)
	save.data.bed = [world.zone_id,at.x,at.y]
	save.data.nights += 1
	save.data.tv = roll("tv")
	double = false
	news = []
	var wild := ["white","desert","noon","washing","sky","garden","alley","sea"]
	tv_world = wild[randi()%wild.size()] if save.data.nights>=4 and randf()<.6 else ""
	go_dream(to)
	save.write()
	await get_tree().create_timer(.8).timeout
	lids = 0
	await world.fade_to(0,2.2).finished
	mode = "play"
	_release()

func wake(caught := false) -> void:
	if not dreaming or mode!="play": return
	if place_id() in ["marks","morning"]:
		after_credits()
		return
	mode = "busy"
	if caught:
		deed("caught")
		lose()
	sfx("bubbles",-8)
	await world.fade_to(1,.3 if caught else .9).finished
	double = roll("double")
	save.data.caught = caught
	hour = 0
	_new_day()
	_to_bed()
	save.write()
	lie()
	lids = 1
	await get_tree().create_timer(.9 if caught else .3).timeout
	await world.fade_to(0,.1).finished
	await _open_eyes()
	if OS.has_feature("demo") and save.data.nights>=5:
		mode = "busy"
		await world.fade_to(1,3.0).finished
		mode = "credits"
		hud.roll_credits()

## Waking from a waking.
func second_waking() -> void:
	if mode!="play": return
	mode = "busy"
	await world.fade_to(1,1.0).finished
	double = false
	hour = 0
	_to_bed()
	await world.fade_to(0,1.2).finished
	mode = "play"

## He does not speak. He walks, and waits for you, and walks.
func walk_in(man: Sprite2D) -> void:
	mode = "busy"
	stand()
	world.player.turn(Vector2.RIGHT)
	await get_tree().create_timer(2.5).timeout
	sound.tune = true
	var walk := create_tween().set_parallel()
	walk.tween_property(man,"position",man.position+Vector2(130,0),11.0)
	walk.tween_property(world.player,"position",Vector2(man.position.x+104,man.position.y+4),11.5).set_delay(1.2)
	for i in 56:
		world.player.appearance.show_motion(Vector2.RIGHT,i>4,.11)
		man.frame_coords = Vector2i([1,2,3,2][i%4],2)
		# The water comes up.
		var under := clampf((man.position.x-706)/60.0,0,.72)
		man.region_enabled = false
		man.self_modulate = Color(1,1,1,1.0-under*.9)
		world.player.appearance.modulate.a = 1.0-clampf((world.player.position.x-706)/60.0,0,.72)*.9
		if i%14==9: sfx("splash",-16,.7)
		await get_tree().create_timer(.22).timeout
	walk.kill()
	await world.fade_to(1,4.0).finished
	world.player.appearance.modulate.a = 1
	go_dream("deep")
	await get_tree().create_timer(1.2).timeout
	await world.fade_to(0,5.0).finished
	mode = "play"

## Under the largest palm. Nothing happens, for as long as it takes.
func sit_beside(at: Vector2) -> void:
	mode = "busy"
	world.player.place(at)
	world.player.turn(Vector2.UP)
	sit()
	sound.tune = true
	await get_tree().create_timer(14.0).timeout
	sound.tune = false
	save.data.sat = true
	save.write()
	mode = "play"

# ---- sitting down, lying down

var _rest_sprite: Sprite2D
func _rest_art() -> Texture2D:
	return load("res://assets/dream/child_rest_small.png" if dreaming and holding("small") else "res://assets/dream/child_rest.png")

func _pose(frame: int, wide := false) -> void:
	var player: CharacterBody2D = world.player
	if not is_instance_valid(player): return
	if not is_instance_valid(_rest_sprite):
		_rest_sprite = Sprite2D.new()
		_rest_sprite.texture = _rest_art()
		_rest_sprite.region_enabled = true
		_rest_sprite.centered = false
		player.appearance.add_child(_rest_sprite)
	_rest_sprite.region_rect = Rect2(64,0,32,24) if wide else Rect2(frame*16,0,16,24)
	_rest_sprite.offset = Vector2(-16 if wide else -8,-20 if wide else -24)
	_rest_sprite.visible = true
	player.appearance.sprite.visible = false

func sit() -> void:
	_last = world.player.position
	sitting = true
	rested = false
	_pose({Vector2.DOWN:0,Vector2.LEFT:1,Vector2.RIGHT:2,Vector2.UP:3}.get(world.player.facing,0))

func lie() -> void:
	sitting = true
	_pose(0,true)

func stand() -> void:
	sitting = false
	rested = false
	still = 0
	if is_instance_valid(world.player): _last = world.player.position
	if place!=null and is_instance_valid(place): place.stop_resting()
	if is_instance_valid(_rest_sprite): _rest_sprite.visible = false
	if is_instance_valid(world.player) and world.player.is_node_ready(): world.player.appearance.sprite.visible = true

func roll(id: String) -> bool:
	var hit := forced==id
	if hit: forced = ""
	elif forced=="" and save.enabled: hit = randi()%SAVE.RARES[id]==0
	if hit and not id in save.data.rare:
		save.data.rare.append(id)
	return hit

# ---- things carried

func has(id: String) -> bool: return id in save.data.items
## Something you did that the island will not forget.
func deed(id: String) -> void:
	if not id in save.data.deeds: save.data.deeds.append(id)
func did(id: String) -> bool: return id in save.data.deeds
func deeper() -> bool: return save.data.home.size()>=3
## Whatever was in your hands is gone. It will be on the floor beside your bed.
func lose() -> void:
	var id: String = save.data.held
	if id=="": return
	if save.data.lost!="" and not has(save.data.lost): save.data.items.append(save.data.lost)
	save.data.items.erase(id)
	save.data.lost = id
	save.data.held = ""
	save.write()
	_dress()
## Somebody turns round, and is not lost any more.
func bring_home(id: String) -> void:
	if id in save.data.home: return
	save.data.home.append(id)
	news.append("home")
	save.write()
	sfx("pearl",-8,.8)
	sfx("frag_%d" % (save.data.home.size()%5),-6)
## What the old man is still waiting for.
func missing() -> String:
	if save.data.home.size()<3: return "home"
	if not save.data.sat: return "sat"
	if not save.data.stairs: return "stairs"
	if not save.data.flat: return "flat"
	if save.data.home.size()<5: return "home"
	return "items" if save.data.items.size()<7 else ""
func done(id: String) -> bool:
	match id:
		"white": return has("small")
		"majlis": return has("static")
		"desert": return has("cup") and has("perfume")
		"noon": return has("donkey")
		"washing": return has("cloth")
		"sky": return has("shadow")
		"boat": return has("pearl")
		"garden": return save.data.sat
	return id in save.data.seen
func holding(id: String) -> bool: return save.data.held==id

func take(id: String) -> void:
	if has(id): return
	save.data.items.append(id)
	if save.data.lost==id: save.data.lost = ""
	news.append(id)
	save.data.held = id
	save.write()
	sfx("pearl",-6)
	hud.taken()
	_dress()
	place.found()

func cycle() -> void:
	if mode!="play" or save.data.items.is_empty(): return
	var round: Array = [""]+save.data.items
	save.data.held = round[(round.find(save.data.held)+1)%round.size()]
	sfx("bubbles",-16)
	hud.learn("carry")
	hud.show_item()
	stand()
	_dress()

func _dress() -> void:
	var player: CharacterBody2D = world.player
	if not is_instance_valid(player): return
	var held: String = save.data.held if dreaming else ""
	# Drawn small, not shrunk, so that nothing flickers.
	player.appearance.sprite.texture = load("res://assets/dream/child_small.png" if held=="small" else "res://assets/sprites/child.png")
	if is_instance_valid(_rest_sprite): _rest_sprite.texture = _rest_art()
	player.speed = {"small":52.0,"donkey":94.0}.get(held,62.0)
	player.appearance.modulate = Color(1.25,1.25,1.3) if held=="cloth" else Color.WHITE

## With the bell in your hand you do not walk. It carries you.
var _mount: Sprite2D
func _ride() -> void:
	var player: CharacterBody2D = world.player
	var up: bool = dreaming and holding("donkey") and not sitting
	if up and not is_instance_valid(_mount):
		_mount = Sprite2D.new()
		_mount.centered = false
		_mount.offset = Vector2(-14,-23)
		player.appearance.add_child(_mount)
		player.appearance.move_child(_mount,0)
	if is_instance_valid(_mount):
		_mount.visible = up
		var going: bool = player.velocity.length()>5
		_mount.texture = load("res://assets/investigation/noon_donkey_%d.png" % (int(Time.get_ticks_msec()/130)%3 if going else 0))
		if player.facing.x!=0: _mount.flip_h = player.facing.x>0
	player.appearance.sprite.position.y = -10.0 if up else 0.0

# ---- Umm Al Duwais. She mostly watches. Carry her flowers and she comes, a little nearer each time you look away.

var duwais: Sprite2D
var _duwais_gap := 170.0
var _duwais_seen := false
var _due := INF
var _hunts := false

func _duwais_reset() -> void:
	duwais = null
	_duwais_gap = 170.0
	_duwais_seen = false
	_due = INF
	_hunts = false
	if save.data.nights>=3 and not place_id() in CALM and (forced=="duwais" or randf()<.3):
		_due = 3.0 if forced=="duwais" else randf_range(14,50)
		_hunts = randf()<.12
		if forced=="duwais": forced = ""

func _duwais(delta: float) -> void:
	if place_id() in CALM: return
	var lured := holding("perfume")
	if lured: _due = minf(_due,8.0)
	var me: Vector2 = world.player.position
	if not is_instance_valid(duwais):
		_due -= delta
		if _due<0:
			_due = INF
			var side: Vector2 = -world.player.facing*_duwais_gap
			duwais = place.person("woman_red",(me+side).clamp(Vector2(16,32),place.size-Vector2(16,8)),0)
			duwais.self_modulate = Color(1.15,.82,.9)
			sfx("her",-12)
		return
	var there: bool = place.seen(duwais.position,-6)
	if there:
		if not _duwais_seen: sfx("her",-15,.94)
		_duwais_seen = true
	elif _duwais_seen:
		_duwais_seen = false
		if holding("cloth"): pass
		elif lured or _hunts: _duwais_gap = maxf(10,_duwais_gap-45)
		else:
			# Only watching. She will be somewhere else, no nearer.
			_duwais_gap = randf_range(120,175)
			if randf()<.3:
				duwais.queue_free()
				return
		var angle := randf_range(-.7,.7)
		duwais.position = (me+(duwais.position-me).normalized().rotated(0.0 if lured or _hunts else angle)*_duwais_gap).clamp(Vector2(10,24),place.size-Vector2(10,6))
	duwais.frame_coords.y = place.way_to(duwais.position,me)
	place.hush = maxf(place.hush,.8 if there else .3)
	if duwais.position.distance_to(me)<14:
		sfx("heart",-4)
		wake(true)

## Things that happen on some nights and not others. More of them, the more nights there have been.
func some(id: String, odds: int) -> bool:
	var hit := forced==id
	if hit: forced = ""
	elif forced=="" and save.enabled and save.data.nights>=2: hit = randi()%maxi(3,odds-save.data.nights/3)==0
	if hit and not id in save.data.quiet: save.data.quiet.append(id)
	return hit

func _haunt() -> void:
	if tv_world==place_id():
		place.television((world.player.position+Vector2(110,-50)).clamp(Vector2(40,60),place.size-Vector2(40,20)),"sea")
	var goal: Vector2 = place.lost_thing(world.player.position)
	if goal!=Vector2.INF and place_id() not in CALM+["majlis","garden"] and (randf()<.75 or save.data.nights<4):
		# Beside it, but a step back, so that he is found first.
		place.elder_at((goal+Vector2(-30 if goal.x>40 else 30,10)).clamp(Vector2(12,30),place.size-Vector2(12,8)))

# ---- every frame

func _process(delta: float) -> void:
	if not is_instance_valid(world.player): return
	_cool = maxf(0,_cool-delta)
	var player: CharacterBody2D = world.player
	player.movement_enabled = mode=="play" and not world._transitioning
	world._touch.visible = mode in ["play","busy"] and world._touch.wanted
	tint.color = _colour()
	_ride()
	near = {}
	if mode!="play" or place==null: return
	var moving: bool = player.position.distance_to(_last)>=.4 or player.movement_input.read_direction()!=Vector2.ZERO
	still = 0.0 if moving else still+delta
	_last = player.position
	if moving and sitting: stand()
	elif still>5.5 and not sitting: sit()
	if sitting and still>(2.2 if dreaming else 2.0) and not rested:
		rested = true
		if dreaming: place.rest(save.data.held)
	_tire(delta,moving)
	place.hush = move_toward(place.hush,0,delta*.5)
	var best := INF
	for thing: Dictionary in place.things:
		var distance: float = player.position.distance_to(thing.at)
		if distance<thing.reach and distance<best and (not thing.ready.is_valid() or thing.ready.call()):
			best = distance
			near = thing
	sound.static_level = 0.0
	place.tick(delta)
	if dreaming: _duwais(delta)

## By day, sitting closes the eyes. So does the evening, wherever you are.
func _tire(delta: float, moving: bool) -> void:
	if dreaming or double:
		lids = move_toward(lids,0,delta)
		return
	hour += delta/(75.0 if save.data.nights==0 else (120.0 if save.data.nights<4 else 165.0))
	if ready_to_end(): hour = minf(hour,.72)
	clock.minutes = 360+minf(hour,1)*780
	if hour>1.0:
		world.player.speed = 62.0*clampf(1.15-(hour-1.0)*5,.25,1)
		lids = move_toward(lids,1,delta*(.09 if moving else .22))
	elif sitting and still>2.6: lids = move_toward(lids,1,delta*.24)
	else: lids = move_toward(lids,0,delta*1.6)
	if lids>=.97: sleep()

func _colour() -> Color:
	if mode=="title" or mode=="credits": return Color.WHITE
	if dreaming: return place.tone if is_instance_valid(place) else Color.WHITE
	if double: return Color("a9b0d8")
	if ready_to_end(): return Color("e8a878")
	if save.data.ending=="stay" and not world.zone.kind=="room": return Color("8fc4d4")
	var room: bool = world.zone!=null and world.zone.kind=="room"
	# Each night spent below takes a little colour out of the day.
	var worn := minf(save.data.nights*.03,.18)
	var sky: Color = Color("ffe9ca") if room else Color("fff4dc")
	if hour<.2: sky = Color("c9d2ea").lerp(sky,hour/.2)
	elif hour>.55: sky = sky.lerp(Color("f0a070"),smoothstep(.55,.82,hour)).lerp(Color("5a5488"),smoothstep(.8,1.0,hour))
	return sky.lerp(Color("aab4c4"),worn)

func ready_to_end() -> bool:
	return save.data.stairs and save.data.sat and save.data.flat and save.data.home.size()>=5 and save.data.items.size()>=7 and (save.data.ending=="" or save.data.nights>=save.data.ended+3)

func act() -> void:
	if mode!="play" or _cool>0 or world._transitioning: return
	_cool = .4
	if near.is_empty():
		if sitting: stand()
		else:
			sit()
			still = maxf(still,.6)
			hud.learn("use")
			if dreaming: place.settle()
		return
	hud.learn("use")
	near.act.call()

func sfx(id: String, volume := -10.0, pitch := 1.0) -> void:
	if sound: sound.play(id,volume,pitch)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo: return
	if hud.input(event):
		get_viewport().set_input_as_handled()

# ---- the end

func finish(how: String) -> void:
	if mode!="play": return
	mode = "busy"
	save.data.ending = how
	save.write()
	sound.tune = true
	if how=="stay": sit()
	await get_tree().create_timer(10.0 if how=="stay" else 5.0).timeout
	await world.fade_to(1,6.0).finished
	mode = "credits"
	hud.roll_credits()

## Somebody touched the question marks.
func inside_credits() -> void:
	mode = "busy"
	sound.tune = false
	save.data.held = ""
	go_dream("marks")
	world._curtain.modulate.a = 1
	await world.fade_to(0,2.5).finished
	mode = "play"
	_release()

## The door of your own house, with everybody outside it.
func come_home() -> void:
	if mode!="play": return
	mode = "busy"
	save.data.whole = true
	save.write()
	sound.tune = true
	world.player.turn(Vector2.UP)
	await world.fade_to(1,6.0).finished
	after_credits()

func after_credits() -> void:
	sound.tune = false
	# It goes on. The island remembers what you did.
	if save.data.ending!="":
		save.data.ended = save.data.nights
		save.data.wins += 1
		save.data.sat = false
	save.data.held = ""
	save.data.bed = [HOME,MAT.x,MAT.y]
	save.write()
	open_title()

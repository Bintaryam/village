extends Node
## The whole game: a day that is empty, a night that is not. Nothing is ever explained in words.
const WORLD := preload("res://scripts/world/world.gd")
const SAVE := preload("res://scripts/island/save.gd")
const PREFS := preload("res://scripts/foundation/preferences.gd")
const HUD := preload("res://scripts/island/hud.gd")
const SOUND := preload("res://scripts/island/sound.gd")
const PLACES := {"sea":preload("res://scripts/island/places/sea.gd"),"white":preload("res://scripts/island/places/white.gd"),"majlis":preload("res://scripts/island/places/majlis.gd"),"desert":preload("res://scripts/island/places/desert.gd"),"noon":preload("res://scripts/island/places/noon.gd"),"washing":preload("res://scripts/island/places/washing.gd"),"sky":preload("res://scripts/island/places/sky.gd"),"stairs":preload("res://scripts/island/places/stairs.gd"),"deep":preload("res://scripts/island/places/deep.gd")}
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
	save.testing = test_build() and "--test-save" in OS.get_cmdline_user_args()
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
		if what==NOTIFICATION_WM_GO_BACK_REQUEST and mode=="play": mode = "menu"

# ---- places

func place_id() -> String:
	return world.zone_id.trim_prefix("dream_") if dreaming else ""

func prepare(data: Dictionary) -> Dictionary:
	return DAY.prepare(data)

## Called by the world once a place exists.
func furnish(data: Dictionary) -> void:
	near = {}
	still = 0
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
	if dreaming: _duwais_reset()
	else:
		var gulls: Node2D = preload("res://scripts/world/gulls.gd").new()
		gulls.world = world
		if world.zone_id=="village" and save.data.nights<3: world.zone.add_child(gulls)
	moved.emit()

func go_day(zone: String, at: Vector2) -> void:
	dreaming = false
	world.install(DAY.prepare(WORLD.read_zone(zone)),at)

func go_dream(id: String, at := Vector2.INF) -> void:
	dreaming = true
	var maker: Node2D = PLACES[id].new()
	var data: Dictionary = maker.zone_data(id)
	var start: Vector2 = maker.arrive if at==Vector2.INF else at
	maker.free()
	world.install(data,start)
	if not id in save.data.seen: save.data.seen.append(id)
	save.data.visits[id] = int(save.data.visits.get(id,0))+1
	if place.has_method("entered"): place.entered()

## From one dream into another.
func pass_to(id: String, at := Vector2.INF) -> void:
	if mode!="play": return
	mode = "busy"
	sfx("bubbles",-14)
	await world.fade_to(1,.4).finished
	go_dream(id,at)
	await world.fade_to(0,.6).finished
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
	world.install(DAY.prepare(WORLD.read_zone(HOME)),MAT)
	world._curtain.modulate.a = 0
	if roll("shore"): hud.shore_figure = true

func begin() -> void:
	if mode!="title": return
	mode = "busy"
	await world.fade_to(1,.8).finished
	hud.shore_figure = false
	go_day(HOME,MAT)
	await world.fade_to(0,1.2).finished
	mode = "play"

func sleep() -> void:
	if mode!="play" or dreaming: return
	mode = "busy"
	sfx("bubbles",-10)
	await world.fade_to(1,1.4).finished
	save.data.nights += 1
	save.data.tv = roll("tv")
	double = false
	go_dream("sea")
	save.write()
	await world.fade_to(0,1.8).finished
	mode = "play"
	_release()

func wake() -> void:
	if not dreaming or mode!="play": return
	mode = "busy"
	sfx("bubbles",-8)
	await world.fade_to(1,.9).finished
	double = roll("double")
	go_day(HOME,MAT)
	save.write()
	await world.fade_to(0,1.4).finished
	mode = "play"
	_release()

## Waking from a waking.
func second_waking() -> void:
	if mode!="play": return
	mode = "busy"
	await world.fade_to(1,1.0).finished
	double = false
	go_day(HOME,MAT)
	await world.fade_to(0,1.2).finished
	mode = "play"

## The two old men do not speak. They walk, and wait, and walk.
func walk_in(men: Array) -> void:
	mode = "busy"
	world.player.turn(Vector2.RIGHT)
	await get_tree().create_timer(2.0).timeout
	sound.tune = true
	var walk := create_tween().set_parallel()
	for one: Sprite2D in men:
		one.frame_coords.y = 2
		walk.tween_property(one,"position",one.position+Vector2(110,0),6.0)
	walk.tween_property(world.player,"position",world.player.position+Vector2(100,0),7.0).set_delay(.8)
	for i in 32:
		world.player.appearance.show_motion(Vector2.RIGHT,true,.11)
		for one: Sprite2D in men: one.frame_coords.x = [1,2,3,2][i%4]
		await get_tree().create_timer(.22).timeout
	walk.kill()
	sfx("splash",-8)
	await world.fade_to(1,3.0).finished
	go_dream("deep")
	await world.fade_to(0,4.0).finished
	mode = "play"

func roll(id: String) -> bool:
	var hit := forced==id
	if hit: forced = ""
	elif forced=="" and save.enabled: hit = randi()%SAVE.RARES[id]==0
	if hit and not id in save.data.rare:
		save.data.rare.append(id)
	return hit

# ---- things carried

func has(id: String) -> bool: return id in save.data.items
func holding(id: String) -> bool: return save.data.held==id

func take(id: String) -> void:
	if has(id): return
	save.data.items.append(id)
	save.data.held = id
	save.write()
	sfx("pearl",-6)
	hud.show_item()
	_dress()

func cycle() -> void:
	if mode!="play" or save.data.items.is_empty(): return
	var round: Array = [""]+save.data.items
	save.data.held = round[(round.find(save.data.held)+1)%round.size()]
	sfx("bubbles",-16)
	hud.show_item()
	_dress()

var _donkey: Sprite2D
func _dress() -> void:
	var player: CharacterBody2D = world.player
	if not is_instance_valid(player): return
	var held: String = save.data.held if dreaming else ""
	player.appearance.scale = Vector2(.6,.6) if held=="small" else Vector2.ONE
	player.appearance.visible = held!="donkey"
	player.speed = {"small":52.0,"donkey":90.0}.get(held,62.0)
	player.appearance.modulate = Color(1.25,1.25,1.3) if held=="cloth" else Color.WHITE
	if is_instance_valid(_donkey): _donkey.queue_free()
	if held=="donkey":
		_donkey = Sprite2D.new()
		_donkey.texture = load("res://assets/investigation/donkey_1.png")
		_donkey.offset = Vector2(0,-11)
		player.add_child(_donkey)

# ---- Umm Al Duwais: perfume first, then her, a little nearer each time you look away

var duwais: Sprite2D
var _duwais_gap := 170.0
var _duwais_seen := false

func _duwais_reset() -> void:
	duwais = null
	_duwais_gap = 170.0
	_duwais_seen = false

func _duwais(_delta: float) -> void:
	if not holding("perfume") or place_id() in ["deep","stairs"]:
		if is_instance_valid(duwais): duwais.queue_free()
		_duwais_reset()
		return
	var me: Vector2 = world.player.position
	if not is_instance_valid(duwais):
		if randf()<.006:
			var side: Vector2 = -world.player.facing*_duwais_gap
			duwais = place.person("woman_red",(me+side).clamp(Vector2(16,32),place.size-Vector2(16,8)),0)
			duwais.self_modulate = Color(1.15,.82,.9)
		return
	var there: bool = place.seen(duwais.position,-6)
	if there: _duwais_seen = true
	elif _duwais_seen:
		_duwais_seen = false
		_duwais_gap = maxf(10,_duwais_gap-45)
		duwais.position = me+(duwais.position-me).normalized()*_duwais_gap
	duwais.frame_coords.y = place.way_to(duwais.position,me)
	if duwais.position.distance_to(me)<14:
		sfx("heart",-4)
		forced = "" if forced=="duwais" else forced
		wake()

# ---- every frame

func _process(delta: float) -> void:
	if not is_instance_valid(world.player): return
	_cool = maxf(0,_cool-delta)
	var player: CharacterBody2D = world.player
	player.movement_enabled = mode=="play" and not world._transitioning
	world._touch.visible = mode in ["play","busy"] and world._touch.wanted
	tint.color = _colour()
	near = {}
	if mode!="play" or place==null: return
	still = still+delta if player.position.distance_to(_last)<.05 else 0.0
	_last = player.position
	var best := INF
	for thing: Dictionary in place.things:
		var distance: float = player.position.distance_to(thing.at)
		if distance<thing.reach and distance<best:
			best = distance
			near = thing
	if is_instance_valid(_donkey):
		if absf(player.facing.x)>.1: _donkey.flip_h = player.facing.x>0
		_donkey.position.y = -roundf(absf(sin(Time.get_ticks_msec()*.009))*2) if player.velocity.length()>5 else 0.0
	sound.static_level = 0.0
	place.tick(delta)
	if dreaming: _duwais(delta)

func _colour() -> Color:
	if mode=="title" or mode=="credits": return Color.WHITE
	if dreaming: return place.tone if is_instance_valid(place) else Color.WHITE
	if double: return Color("a9b0d8")
	if ready_to_end(): return Color("e8a878")
	var room: bool = world.zone!=null and world.zone.kind=="room"
	# Each night spent below takes a little colour out of the day.
	var worn := minf(save.data.nights*.03,.18)
	return (Color("ffe9ca") if room else Color("fff4dc")).lerp(Color("aab4c4"),worn)

func ready_to_end() -> bool:
	return save.data.stairs and save.data.items.size()>=4

func act() -> void:
	if mode!="play" or _cool>0 or world._transitioning or near.is_empty(): return
	_cool = .4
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
	await get_tree().create_timer(6.0).timeout
	await world.fade_to(1,5.0).finished
	mode = "credits"
	hud.roll_credits()

func after_credits() -> void:
	sound.tune = false
	# The island is as it was. Only the way in has changed.
	var ending: String = save.data.ending
	save.data = SAVE.fresh()
	save.data.ending = ending
	save.write()
	open_title()

extends Node2D
## Shared world changes. Puzzle specifics live in docs/developer-only-m02.md.
const CONTROL := preload("res://scripts/input/interact_control.gd")
const SAVE_PATH := "user://tide_checkpoint.json"
const SILHOUETTE := preload("res://assets/adventure/silhouette.png")
const FISSURE := preload("res://assets/adventure/fissure.png")
const ART := "res://assets/adventure/"
const STATE_KEYS := ["moored", "water", "woven", "wind", "shutter", "entered", "ended"]
var state := {"moored": false, "water": false, "woven": false, "wind": false, "shutter": false, "entered": false, "ended": false, "tray": 2, "spout": 0}
var other := false
var world: Node2D
var control: Control
var caption: Label
var hint: Label
var menu: Label
var nearest := ""
var points: Dictionary = {}
var _cooldown := 0.0
var _message_time := 0.0
var _time := 0.0
var _step_time := 0.0
var _motif_time := 0.0
var _event_time := 0.0
var _event_seen := false
var _marker: Line2D
var _needle: Line2D
var _sprites: Array[Node2D] = []
var _sounds: Dictionary = {}
var _shore: AudioStreamPlayer2D
var _drone: AudioStreamPlayer
var muted := false
var _audible := true
var _menu_open := false
var _restart_armed := false
var _save_enabled := true

func setup(owner_world: Node2D) -> void:
	world = owner_world
	_audible = DisplayServer.get_name() != "headless"
	_save_enabled = DisplayServer.get_name() != "headless" and not "--test" in OS.get_cmdline_user_args()
	z_index = -1
	_marker = Line2D.new()
	_marker.z_index = 5
	_marker.width = 1
	_marker.default_color = Color("fff3d8")
	_marker.points = PackedVector2Array([Vector2(0,-3),Vector2(3,0),Vector2(0,3),Vector2(-3,0),Vector2(0,-3)])
	world.add_child(_marker)
	_needle = Line2D.new()
	_needle.z_index = 5
	_needle.width = 1
	_needle.default_color = Color("fff3d8")
	_needle.position = Vector2(191,98)
	world.add_child(_needle)
	control = Control.new()
	control.set_script(CONTROL)
	control.position = Vector2(326,152)
	control.size = Vector2(48,48)
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.get_node("HUD").add_child(control)
	control.activated.connect(interact)
	caption = _label(Vector2(80,175), Vector2(238,34), 10)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint = _label(Vector2(70,5), Vector2(245,24), 10)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu = _label(Vector2(315,5), Vector2(65,70), 10)
	menu.text = "Menu"
	for key in ["step", "wood", "chime", "motif"]:
		var sound := AudioStreamPlayer.new()
		sound.stream = load("res://assets/audio/%s.wav" % key)
		sound.volume_db = -12 if key == "motif" else -9
		add_child(sound)
		_sounds[key] = sound
	_shore = AudioStreamPlayer2D.new()
	_shore.stream = load("res://assets/audio/shore.wav")
	_shore.max_distance = 340
	_shore.attenuation = 1.5
	_shore.position = Vector2(725,465)
	_shore.volume_db = -7
	add_child(_shore)
	_drone = AudioStreamPlayer.new()
	_drone.stream = load("res://assets/audio/hollow.wav")
	_drone.volume_db = -18
	add_child(_drone)
	message("Walk · WASD / arrows\nInspect · E / Space / touch diamond", 6)

func _label(at: Vector2, dimensions: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.position = at
	label.size = dimensions
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",Color("fff3d8"))
	label.add_theme_color_override("font_shadow_color",Color("302f28"))
	label.add_theme_constant_override("shadow_offset_x",1)
	label.add_theme_constant_override("shadow_offset_y",1)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.get_node("HUD").add_child(label)
	return label

func prepare(data: Dictionary) -> Dictionary:
	var result := data.duplicate(true)
	if other:
		result.ground = _other_path(result.ground)
		for prop: Dictionary in result.props:
			prop.texture = _other_path(prop.texture)
			if prop.has("frames"):
				for i in range(prop.frames.size()):
					prop.frames[i] = _other_path(prop.frames[i])
		# The sea has a traversable timber causeway; its opening follows the rope.
		if result.id == "village" and state.moored:
			var solids: Array = []
			for solid: Array in result.solids:
				if solid[0] > 650 and solid[1] >= 452 and solid[1] < 480:
					solid = [790,solid[1],106,solid[3]]
				solids.append(solid)
			result.solids = solids
		if result.id == "weaver_family":
			if not state.woven:
				result.solids.append([95,108,194,10])
			else:
				result.solids.append([95,108,69,10])
				result.solids.append([219,108,70,10])
	return result

func _other_path(path: String) -> String:
	return path.replace("res://assets/", "res://assets/other/")

func on_zone() -> void:
	for sprite in _sprites:
		if is_instance_valid(sprite): sprite.queue_free()
	_sprites.clear()
	points.clear()
	nearest = ""
	hint.text = ""
	_event_seen = false
	_event_time = 0
	var id: String = world.zone_id
	if id == "village":
		point("well",Vector2(424,376),"Worn well-stone")
		point("rope",Vector2(682,468),"Mooring rope")
		if other:
			point("basin",Vector2(458,381),"Carved water-stone")
			_sprite("basin",Vector2(455,380))
			point("sluice",Vector2(772,466),"Timber water-gate")
			if state.moored: _sprite("runner", Vector2(755,477))
	elif id == "weaver_family":
		point("rug",Vector2(191,137),"Woven runner")
		point("screen",Vector2(190,85),"Reed wind-screen")
		_sprite("runner",Vector2(191,150 if not state.woven else 126))
		_sprite("screen",Vector2(191,84),.25 if state.wind else 1.0)
	elif id == "merchant_majlis":
		point("shutter",Vector2(147,77),"Wooden shutters")
		point("tray",Vector2(191,109),"Polished copper tray")
		_sprite("shutter",Vector2(145,65),.25 if state.shutter else 1.0)
		_sprite("tray",Vector2(191,106))
		_sprite("basin",Vector2(279,108))
	elif id == "guest_majlis":
		point("cup",Vector2(191,113),"An empty cup")
		if other: _sprite("res://assets/other/environment/launch_0.png",Vector2(190,91))
	elif id == "pearl_store": point("chest",Vector2(155,107),"Salt-stained chest")
	elif id == "dates_sleep": point("sandals",Vector2(192,126),"Small sandals")
	if id in ["weaver_family", "merchant_majlis"] and state.entered and not state.ended:
		point("bowl",Vector2(247,143),"Still water")
		_sprite("basin",Vector2(247,146))
	if id == "village" and state.ended:
		_sprite("fragment",Vector2(475,385))
	queue_redraw()

func point(key: String, at: Vector2, title: String) -> void:
	points[key] = {"at": at, "title": title}

func _sprite(key: String, at: Vector2, alpha := 1.0) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load(key if key.begins_with("res://") else ART+key+".png")
	sprite.position = at
	sprite.offset.y = -sprite.texture.get_height()*.5
	sprite.modulate.a = alpha
	world.zone.get_node("Foreground").add_child(sprite)
	_sprites.append(sprite)

func _process(delta: float) -> void:
	if not is_instance_valid(world) or not is_instance_valid(world.player): return
	_time += delta
	_cooldown = maxf(0,_cooldown-delta)
	_message_time = maxf(0,_message_time-delta)
	if _message_time == 0: caption.text = ""
	var before := nearest
	nearest = ""
	var distance := 27.0
	if not world._transitioning and not _menu_open:
		for key: String in points:
			var length: float = world.player.position.distance_to(points[key].at)
			if length < distance:
				distance = length
				nearest = key
	if before != nearest:
		hint.text = points[nearest].title if nearest != "" else ""
		control.available = nearest != ""
		control.queue_redraw()
	_marker.visible = nearest != ""
	if _marker.visible: _marker.position = points[nearest].at-Vector2(0,30)
	_needle.visible = world.zone_id == "merchant_majlis"
	if _needle.visible:
		_needle.points = PackedVector2Array([Vector2.ZERO,[Vector2(0,-6),Vector2(7,0),Vector2(0,6),Vector2(-7,0)][state.tray]])
	_step_time -= delta
	if world.player.get_real_velocity().length() > 10 and _step_time <= 0 and not world._transitioning:
		_sounds.step.pitch_scale = .8 if other else (1.15 if world.zone.kind == "room" else 1.0)
		play("step",-21 if other else -13)
		_step_time = .32
	if not muted and _audible:
		if other and not _drone.playing: _drone.play()
		elif not other: _drone.stop()
		if not other and world.zone_id == "village" and not _shore.playing: _shore.play()
		elif other or world.zone_id != "village": _shore.stop()
	_motif_time -= delta
	if _motif_time <= 0 and not _menu_open:
		_sounds.motif.pitch_scale = .67 if other else 1.0
		play("motif",-24 if other else -20)
		_motif_time = 48
	# Quiet, proximity-triggered incidents repeat on re-entry rather than being missable.
	if other and not _event_seen and world.player.position.distance_to(_event_anchor()) < 85:
		_event_seen = true
		_event_time = 5
		play("chime",-20)
	_event_time = maxf(0,_event_time-delta)
	queue_redraw()

func _event_anchor() -> Vector2:
	match world.zone_id:
		"village": return Vector2(625,520)
		"guest_majlis": return Vector2(191,90)
		"dates_sleep": return Vector2(150,115)
	return Vector2(-1000,-1000)

func _input(event: InputEvent) -> void:
	var click := Vector2(-1,-1)
	if event is InputEventScreenTouch and event.pressed and not event.canceled: click = event.position
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT: click = event.position
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE: _toggle_menu()
		if event.keycode == KEY_M: _mute()
	if Rect2(313,0,71,29).has_point(click):
		_toggle_menu()
		get_viewport().set_input_as_handled()
	elif _menu_open and Rect2(270,29,114,28).has_point(click): _mute()
	elif _menu_open and Rect2(270,57,114,31).has_point(click):
		if _restart_armed:
			DirAccess.remove_absolute(SAVE_PATH)
			get_tree().reload_current_scene()
		else:
			_restart_armed = true
			menu.text = "Close x\nSound on/off\nRestart? Tap again"

func _toggle_menu() -> void:
	if world._transitioning: return
	_menu_open = not _menu_open
	_restart_armed = false
	world.player.movement_enabled = not _menu_open
	menu.position.x = 270 if _menu_open else 315
	menu.size.x = 114 if _menu_open else 65
	menu.text = "Close x\nSound on/off\nRestart journey" if _menu_open else "Menu"

func _mute() -> void:
	muted = not muted
	if muted:
		_shore.stop()
		_drone.stop()
		for sound: AudioStreamPlayer in _sounds.values(): sound.stop()
	message("Sound off" if muted else "Sound on",2)
	save_checkpoint()

func play(key: String, volume := -9.0) -> void:
	if muted or not _audible: return
	_sounds[key].volume_db = volume
	_sounds[key].play()

func message(text: String, duration := 3.5) -> void:
	caption.text = text
	_message_time = duration

func interact() -> void:
	if nearest == "" or _cooldown > 0 or world._transitioning or _menu_open: return
	_cooldown = .4
	play("wood")
	match nearest:
		"well":
			if state.ended:
				message("The village breathes. The cloth is still damp.")
			else:
				_shift.call_deferred()
		"basin":
			if state.water and state.wind and _lit() and state.spout == 1:
				_finish()
			else:
				state.spout = (int(state.spout)+1)%4
				message("The lip turns. Water remembers its course.")
		"bowl": _shift.call_deferred()
		"rope":
			if other: message("The knot's shadow moves. The rope does not.")
			else:
				state.moored = not state.moored
				message("The boat draws close." if state.moored else "The boat drifts out.")
		"sluice":
			state.water = not state.water
			message("Water threads its way between the stones." if state.water else "The channel falls quiet.")
			play("chime")
		"rug":
			if other: message("The weave hangs over a depth with no floor.")
			else:
				state.woven = not state.woven
				message("The long weave crosses the dark stripe." if state.woven else "The runner folds back on itself.")
		"screen":
			if other:
				state.wind = not state.wind
				message("A breeze follows the thread." if state.wind else "The hanging cloth settles.")
			else: message("The reed shade is still. Its hem carries a well-shaped stitch.")
		"shutter":
			if other: message("Light catches at the hinges, from the other side.")
			else:
				state.shutter = not state.shutter
				message("A square of warmth crosses the room." if state.shutter else "The shutters meet.")
		"tray":
			state.tray = (int(state.tray)+1)%4
			message("The copper catches a different wall.")
			if _lit(): play("chime")
		"cup": message("A second ring of coffee. Only one cup.")
		"chest": message("A far-off knocking. Salt on the inside.")
		"sandals": message("Two small sandals. The marks lead toward them.")
	if not world._transitioning:
		on_zone()
		save_checkpoint()

func _lit() -> bool:
	return state.shutter and state.tray == 1

func _shift() -> void:
	if world._transitioning or state.ended: return
	world._transitioning = true
	world.player.movement_enabled = false
	var held: Vector2 = world.player.movement_input.read_direction()
	var at: Vector2 = world.player.position
	var id: String = world.zone_id
	play("chime",-15)
	await world._fade_to(1,.65).finished
	other = not other
	state.entered = true
	# Every reflection landing is a safe authored point, never inside a new obstacle.
	if id == "weaver_family": at = Vector2(247,143)
	world._install_zone(world._read_zone(id),at)
	world.player.place(at,Vector2.ZERO,held)
	world.player._held_at_arrival = held
	await world._fade_to(0,.8).finished
	world.player.movement_enabled = true
	world._transitioning = false
	message("",.1)
	save_checkpoint()

func _finish() -> void:
	world._transitioning = true
	world.player.movement_enabled = false
	await world._fade_to(1,1.4).finished
	other = false
	state.ended = true
	world._install_zone(world._read_zone("village"),Vector2(455,379))
	_drone.stop()
	await get_tree().create_timer(1.0).timeout
	await world._fade_to(0,2).finished
	world.player.movement_enabled = true
	world._transitioning = false
	play("motif",-12)
	message("Where the tide rests.\nHome, with the morning.",8)
	save_checkpoint()

func save_checkpoint() -> void:
	if not _save_enabled: return
	var file := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"version":2,"state":state,"other":other,"zone":world.zone_id,"at":[world.player.position.x,world.player.position.y],"muted":muted}))

func restore() -> bool:
	if not _save_enabled or not FileAccess.file_exists(SAVE_PATH): return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not data is Dictionary or data.get("version") != 2: return false
	var saved = data.get("state",{})
	if not saved is Dictionary: return false
	for key: String in STATE_KEYS:
		if not saved.get(key) is bool: return false
	for key: String in ["tray","spout"]:
		if not saved.get(key) is float and not saved.get(key) is int: return false
		if saved[key] < 0 or saved[key] > 3 or saved[key] != int(saved[key]): return false
	var id: String = str(data.get("zone",""))
	if not id.is_valid_identifier() or not FileAccess.file_exists("res://data/zones/%s.json" % id): return false
	var at = data.get("at")
	if not at is Array or at.size() != 2: return false
	if not (at[0] is float or at[0] is int) or not (at[1] is float or at[1] is int): return false
	state = saved
	state.tray = int(state.tray)
	state.spout = int(state.spout)
	other = data.get("other") == true and not state.ended
	muted = data.get("muted") == true
	var raw: Dictionary = world._read_zone(id)
	var location := Vector2(at[0],at[1])
	var valid := Rect2(8,8,raw.size[0]-16,raw.size[1]-16).has_point(location)
	for solid: Array in prepare(raw).solids:
		if Rect2(solid[0]-4,solid[1]-4,solid[2]+8,solid[3]+8).has_point(location): valid = false
	for door: Dictionary in raw.doors:
		if Rect2(door.rect[0]-5,door.rect[1]-5,door.rect[2]+10,door.rect[3]+10).has_point(location): valid = false
	if not valid:
		id = "village"
		location = Vector2(455,379)
	world._install_zone(world._read_zone(id),location)
	message("The tide remembers.",3)
	return true

func _draw() -> void:
	if not is_instance_valid(world) or not is_instance_valid(world.zone): return
	var pale := Color("b8bab5")
	var red := Color("a36673")
	if world.zone_id == "village":
		# Physical inlets converge on the same familiar stone; state is visible without sound.
		if other:
			_channel([Vector2(771,466),Vector2(716,466),Vector2(617,445),Vector2(581,378),Vector2(440,378),Vector2(455,369)],state.water)
			_channel([Vector2(342,355),Vector2(366,377),Vector2(416,378),Vector2(445,378),Vector2(455,369)],state.wind)
			_channel([Vector2(509,328),Vector2(477,343),Vector2(431,373),Vector2(455,369)],_lit())
			if state.moored:
				for x in range(736,788,5):
					draw_rect(Rect2(x,453,4,25),Color("88778c"))
			for x in [739,787]: draw_rect(Rect2(x,450,2,31),pale)
			var directions := [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]
			draw_line(Vector2(455,369),Vector2(455,369)+directions[state.spout]*15,red,3)
			# East lip of a diamond-shaped receiving stone.
			draw_polyline(PackedVector2Array([Vector2(477,363),Vector2(484,369),Vector2(477,375),Vector2(470,369),Vector2(477,363)]),pale,1)
		else:
			for i in range(3): draw_line(Vector2(451+i*3,375),Vector2(451+i*3,380),Color("a36653"),1)
		# The physical rope and its slack are visible before any interaction.
		draw_polyline(PackedVector2Array([Vector2(682,458),Vector2(690,473 if state.moored else 462),Vector2(714,475)]),Color("dcc197"),1)
	elif world.zone_id == "weaver_family":
		if other:
			draw_texture(FISSURE,Vector2(95,104))
			if state.woven:
				for y in range(106,122,2): draw_line(Vector2(164,y),Vector2(218,y),red,1)
			for i in range(3):
				var y := 82+posmod(int(_time*9)+i*8,23)
				if state.wind: draw_line(Vector2(184,y),Vector2(198,y-2),pale,1)
		else:
			draw_line(Vector2(164,110),Vector2(218,110),Color("6e514b"),2)
			draw_line(Vector2(164,118),Vector2(218,118),Color("6e514b"),2)
	elif world.zone_id == "merchant_majlis":
		if state.shutter:
			var light := Color("d6bca0" if not other else "dbced1")
			draw_colored_polygon(PackedVector2Array([Vector2(137,66),Vector2(151,66),Vector2(197,101),Vector2(183,106)]),Color(light,.23))
			if other:
				var tips := [Vector2(191,56),Vector2(279,98),Vector2(191,151),Vector2(101,98)]
				draw_line(Vector2(191,98),tips[state.tray],light,1)
				if _lit(): draw_rect(Rect2(273,93,12,5),light)
		var tip: Vector2 = [Vector2(0,-6),Vector2(7,0),Vector2(0,6),Vector2(-7,0)][state.tray]
		draw_line(Vector2(191,98),Vector2(191,98)+tip,Color("fff3d8"),2)
		# The receiving bowl is marked with the same stitched diamond as the well.
		draw_polyline(PackedVector2Array([Vector2(279,75),Vector2(284,80),Vector2(279,85),Vector2(274,80),Vector2(279,75)]),pale,1)
	if _event_time > 0:
		var anchor := _event_anchor()
		if world.zone_id == "village":
			draw_texture(SILHOUETTE,anchor-Vector2(8,28),Color(1,1,1,minf(1,_event_time*.5)))
		elif world.zone_id == "dates_sleep":
			for i in range(6): draw_rect(Rect2(146+i*6,118+i%2*3,2,3),pale)
		elif world.zone_id == "guest_majlis":
			draw_arc(Vector2(194,108),8+int(_time)%3,0,TAU,16,pale,1)

func _channel(vertices: Array, flowing: bool) -> void:
	var packed := PackedVector2Array(vertices)
	draw_polyline(packed,Color("414653"),5)
	draw_polyline(packed,Color("9fb4ba" if flowing else "66697b"),1)
	if flowing:
		for i in range(packed.size()-1):
			var at := packed[i].lerp(packed[i+1],fmod(_time*.22,1)).round()
			draw_rect(Rect2(at,Vector2(3,2)),Color("d3c5c2"))

func _exit_tree() -> void:
	for sound: AudioStreamPlayer in _sounds.values():
		sound.stop()
		sound.stream = null
	if is_instance_valid(_shore):
		_shore.stop()
		_shore.stream = null
	if is_instance_valid(_drone):
		_drone.stop()
		_drone.stream = null

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(world) and is_instance_valid(world.player) and not world._transitioning:
		save_checkpoint()

extends SceneTree

const WORLD_SCENE := preload("res://scenes/world/world.tscn")
const ACTIONS := [&"move_left", &"move_right", &"move_up", &"move_down"]
const DIRECTIONS := [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
const ANIMATION_ROWS := [1, 2, 3, 0]

var world
var player: CharacterBody2D
var failures: Array[String] = []
var visited_zones: Dictionary = {}
var tested_door_pairs: Dictionary = {}
var used_doors := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	world = WORLD_SCENE.instantiate()
	root.add_child(world)
	current_scene = world
	world.game.mode = "play"
	_check(world.zone_id == "dates_sleep", "Player starts at home")
	_open("village")
	await physics_frame
	player = world.player
	if player == null:
		push_error("Village failed to start with its player")
		quit(1)
		return

	var village := _zone_data("village")
	var open_space := _find_open_space(village)
	if _check(open_space != Vector2.ZERO, "Village needs a clear area for movement checks"):
		await _check_movement(open_space)
		await _check_touch(open_space)
	await _check_collision(village)
	_check(player.get_parent().y_sort_enabled, "Player shares a Y-sort parent with foreground props")
	await _check_direct_zone_open()

	await _explore("village")
	var authored_zones := 0
	var authored_doors := 0
	for path: String in DirAccess.get_files_at("res://data/zones"):
		if path.get_extension() == "json":
			authored_zones += 1
			authored_doors += _zone_data(path.get_basename()).doors.size()
	_check(visited_zones.size() == authored_zones, "Physics walkthrough visited every authored zone")
	_check(used_doors == authored_doors, "Physics walkthrough crossed every authored door endpoint")
	if failures.is_empty():
		print("Godot smoke test passed: movement, camera, animation, touch, collision and %d doorway crossings across %d zones." % [used_doors, visited_zones.size()])
	else:
		for failure in failures:
			push_error(failure)
	quit(0 if failures.is_empty() else 1)


func _open(id: String, marker := "arrival") -> bool:
	var data: Dictionary = world.read_zone(id)
	if not data.get("markers",{}).has(marker): return false
	var at: Array = data.markers[marker]
	world.install(data,Vector2(at[0],at[1]))
	return true


func _put(at: Vector2) -> void:
	player.place(at)
	world.update_camera()


func _check_movement(start: Vector2) -> void:
	var sprite: Sprite2D = player.get_node("Appearance/Sprite2D")
	var camera: Camera2D = world.get_node("Camera2D")
	for index in range(ACTIONS.size()):
		_put(start)
		_set_key([KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN][index], true)
		await _physics_steps(8)
		var first_frame := sprite.frame_coords
		await _physics_steps(9)
		var second_frame := sprite.frame_coords
		var movement := player.position - start
		_check(movement.dot(DIRECTIONS[index]) > 16.0, "Arrow moved player in direction %s" % DIRECTIONS[index])
		_check(absf(movement.dot(DIRECTIONS[index].orthogonal())) < 0.1, "Cardinal movement remains on its axis")
		_check(first_frame.y == ANIMATION_ROWS[index] and second_frame.y == ANIMATION_ROWS[index], "Correct animation row for %s" % DIRECTIONS[index])
		_check(first_frame.x > 0 and second_frame.x > 0 and first_frame.x != second_frame.x, "Walking cycles frames for %s" % DIRECTIONS[index])
		_set_key([KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN][index], false)
		await _physics_steps(2)
		_check(sprite.frame_coords.x == 0, "Releasing arrow returns player to idle frame")

	_put(start)
	_set_key(KEY_D, true, true)
	await _physics_steps(17)
	_set_key(KEY_D, false, true)
	var straight := player.position.distance_to(start)
	_check(straight > 16.0, "WASD physical binding moves player")
	_put(start)
	_press_direction(Vector2(1, 1))
	await _physics_steps(17)
	_press_direction(Vector2.ZERO)
	_check(absf(player.position.distance_to(start) - straight) < 1.5, "Diagonal and cardinal movement share a speed")
	await process_frame
	await process_frame
	_check(camera.position == player.position.round(), "Camera follows feet in the scrollable village")
	_check(camera.position == camera.position.round(), "Camera stays on whole pixels")


func _check_touch(start: Vector2) -> void:
	_put(start)
	var touch = world.get_node("HUD/TouchControl")
	var pad_center: Vector2 = touch.get_global_rect().get_center()
	_check(not touch.visible, "Desktop touch controls start hidden in the headless desktop test")

	# The first touch anywhere brings the pad up.
	_send_touch(9, Vector2(200, 100), true)
	_send_touch(9, Vector2(200, 100), false)
	await process_frame
	await process_frame
	_send_touch(0, pad_center + Vector2(0, 16), true)
	_send_touch(1, pad_center + Vector2(-16, 0), true)
	await _physics_steps(12)
	_check(touch.visible and touch.direction == Vector2.DOWN, "Primary finger retains control during simultaneous touches")
	_check(player.position.y > start.y + 8.0, "Held touch moves the player continuously")
	_send_touch(0, pad_center + Vector2(0, 16), false)
	_check(touch.direction == Vector2.LEFT, "Second finger takes over on release")

	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = pad_center + Vector2(16, -16)
	root.push_input(drag, true)
	_check(touch.direction.is_equal_approx(Vector2(1, -1).normalized()), "Touch drags update and normalize the direction")
	_send_touch(1, drag.position, false, true)
	_check(touch.direction == Vector2.ZERO, "A canceled touch releases movement")
	await _physics_steps(2)
	_check(player.velocity == Vector2.ZERO, "Released touch leaves no residual velocity")

	_send_touch(2, pad_center + Vector2(16, 0), true)
	touch.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(touch.direction == Vector2.ZERO, "Focus loss clears held touches")


func _check_collision(village: Dictionary) -> void:
	for values: Array in village.solids:
		var obstacle := _rect(values)
		if obstacle.size.y < 12.0:
			continue
		var start := Vector2(obstacle.position.x - 18, obstacle.get_center().y).round()
		if not _clear_rect(village, Rect2(start - Vector2(6, 6), Vector2(12, 12))):
			continue
		_put(start)
		_press_direction(Vector2.RIGHT)
		await _physics_steps(32)
		_press_direction(Vector2.ZERO)
		_check(player.position.x > start.x + 5.0, "Player reached the wall")
		_check(player.position.x <= obstacle.position.x - 2.9, "Player cannot pass through the wall")
		_check(player.get_slide_collision_count() > 0, "Godot reported the wall collision")
		return
	_check(false, "Could not find a wall face for the collision test")


func _check_direct_zone_open() -> void:
	# In this sequence the old courtyard position lies on the new room's exit sensor.
	_check(_open("merchant", "view"), "Directly open the merchant courtyard")
	await _physics_steps(3)
	_check(_open("merchant_majlis", "view"), "Directly open the merchant majlis")
	await _physics_steps(28)
	_check(world.zone_id == "merchant_majlis", "A relocated player ignores the door at its previous position")
	_check(_open("village"), "Return to the village for the physics walkthrough")
	await _physics_steps(3)


func _explore(zone_id: String) -> void:
	if visited_zones.has(zone_id):
		return
	visited_zones[zone_id] = true
	var data := _zone_data(zone_id)
	for entry: Dictionary in data.doors:
		var source_key := "%s/%s" % [zone_id, entry.id]
		if tested_door_pairs.has(source_key):
			continue
		if not await _walk_door(entry.id, entry.target, entry.target_door):
			return
		tested_door_pairs[source_key] = true
		tested_door_pairs["%s/%s" % [entry.target, entry.target_door]] = true
		await _explore(entry.target)
		if not await _walk_door(entry.target_door, zone_id, entry.id):
			return


func _walk_door(door_id: String, destination: String, paired_id: String) -> bool:
	var source: String = world.zone_id
	var door: Area2D = world.zone.doors.get(door_id)
	if not _check(door != null, "Missing runtime door %s.%s" % [source, door_id]):
		return false
	_put(door.arrival)
	await _physics_steps(2)
	_check(not player.test_move(player.global_transform, Vector2.ZERO, null, 0.02, true), "Clear approach at %s.%s" % [source, door_id])

	var heading := (door.position - player.position).normalized()
	_press_direction(heading)
	for frame in range(70):
		await physics_frame
		if world.zone_id != source:
			break
	_press_direction(Vector2.ZERO)
	if not _check(world.zone_id == destination, "Walking into %s.%s reaches %s (got %s)" % [source, door_id, destination, world.zone_id]):
		return false
	var landing: Area2D = world.zone.doors.get(paired_id)
	if not _check(landing != null, "%s.%s has its return door" % [destination, paired_id]):
		return false
	_check(player == world.player, "Transitions preserve the player instance")
	_check(player.position.distance_to(landing.arrival) < 1.5, "Player landed at %s.%s arrival" % [destination, paired_id])
	await _physics_steps(25)
	_check(world.zone_id == destination, "Arrival does not immediately retrigger %s.%s" % [destination, paired_id])
	_check(not player.test_move(player.global_transform, Vector2.ZERO, null, 0.02, true), "Safe landing at %s.%s" % [destination, paired_id])
	used_doors += 1
	return true


func _find_open_space(zone: Dictionary) -> Vector2:
	var size := _point(zone.size)
	var viewport_size := root.get_visible_rect().size
	var minimum := (viewport_size * 0.5 + Vector2(32, 32)).ceil()
	var maximum := (size - minimum).floor()
	for y in range(int(minimum.y), int(maximum.y) + 1, 8):
		for x in range(int(minimum.x), int(maximum.x) + 1, 8):
			var center := Vector2(x, y)
			if _clear_rect(zone, Rect2(center - Vector2(29, 29), Vector2(58, 58))):
				return center
	return Vector2.ZERO


func _clear_rect(zone: Dictionary, bounds: Rect2) -> bool:
	if not Rect2(Vector2.ZERO, _point(zone.size)).encloses(bounds):
		return false
	for solid: Array in zone.solids:
		if _rect(solid).intersects(bounds):
			return false
	for door: Dictionary in zone.doors:
		if _rect(door.rect).intersects(bounds):
			return false
	return true


func _press_direction(direction: Vector2) -> void:
	for index in range(ACTIONS.size()):
		if direction.dot(DIRECTIONS[index]) > 0.3:
			Input.action_press(ACTIONS[index])
		else:
			Input.action_release(ACTIONS[index])


func _set_key(code: Key, pressed: bool, physical := false) -> void:
	var event := InputEventKey.new()
	if physical:
		event.physical_keycode = code
	else:
		event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _send_touch(index: int, position: Vector2, pressed: bool, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = position
	event.pressed = pressed
	event.canceled = canceled
	root.push_input(event, true)


func _physics_steps(count: int) -> void:
	for index in range(count):
		await physics_frame


func _zone_data(id: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/zones/%s.json" % id))


func _point(values: Array) -> Vector2:
	return Vector2(values[0], values[1])


func _rect(values: Array) -> Rect2:
	return Rect2(values[0], values[1], values[2], values[3])


func _check(value: bool, description: String) -> bool:
	if not value:
		failures.append(description)
	return value

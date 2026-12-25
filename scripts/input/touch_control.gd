extends Control

signal direction_changed(direction: Vector2)

const CENTER := Vector2(32, 32)
const DEAD_ZONE := 7.0
const BORDER := Color("#ebce9a70")
const PAD := Color("#302f28b8")
const ARROW := Color("#e4cdae")
const ACTIVE := Color("#fff1c9")
const DIRECTIONS := [
	Vector2.RIGHT, Vector2(1, 1), Vector2.DOWN, Vector2(-1, 1),
	Vector2.LEFT, Vector2(-1, -1), Vector2.UP, Vector2(1, -1),
]
const OUTLINE := [
	Vector2(20, 5), Vector2(44, 5), Vector2(44, 20), Vector2(59, 20),
	Vector2(59, 44), Vector2(44, 44), Vector2(44, 59), Vector2(20, 59),
	Vector2(20, 44), Vector2(5, 44), Vector2(5, 20), Vector2(20, 20),
]

var direction := Vector2.ZERO
var wanted := false
var _fingers: Dictionary = {}


func _ready() -> void:
	visible = DisplayServer.is_touchscreen_available()
	if OS.has_feature("web") and not visible:
		visible = bool(JavaScriptBridge.eval("navigator.maxTouchPoints > 0 || matchMedia('(pointer: coarse)').matches"))
	wanted = visible


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		if not _fingers.is_empty():
			_fingers.clear()
			_update_direction()
		if event is InputEventScreenTouch: wanted = true
		return
	if event is InputEventScreenTouch:
		var local := _local_point(event.position)
		if event.pressed and not event.canceled and _in_pad(local):
			wanted = true
			_fingers[event.index] = local
			_update_direction()
			get_viewport().set_input_as_handled()
		elif (not event.pressed or event.canceled) and _fingers.erase(event.index):
			_update_direction()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and (_fingers.has(event.index) or _in_pad(_local_point(event.position))):
		# A thumb that stayed down through a scene picks the pad up again.
		_fingers[event.index] = _local_point(event.position)
		_update_direction()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_fingers.clear()
		_update_direction()


func _draw() -> void:
	var outline := PackedVector2Array(OUTLINE)
	draw_colored_polygon(outline, PAD)
	outline.append(outline[0])
	draw_polyline(outline, BORDER, 1.0)
	for axis in [Vector2.LEFT, Vector2.UP, Vector2.RIGHT, Vector2.DOWN]:
		var pivot: Vector2 = CENTER + axis * 16.0
		var tangent: Vector2 = axis.orthogonal()
		var arrow := PackedVector2Array([pivot + axis * 4.0, pivot - axis * 3.0 + tangent * 4.0, pivot - axis * 3.0 - tangent * 4.0])
		if direction.dot(axis) > 0.1:
			draw_rect(Rect2(pivot - Vector2(7, 7), Vector2(14, 14)), Color("#ba9a6558"))
			draw_colored_polygon(arrow, ACTIVE)
		else:
			draw_colored_polygon(arrow, ARROW)
	draw_rect(Rect2(CENTER - Vector2(2, 2), Vector2(4, 4)), BORDER)


func _local_point(screen_point: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * screen_point


func _in_pad(local: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).has_point(local)


func _update_direction() -> void:
	var next := Vector2.ZERO
	if not _fingers.is_empty():
		var delta: Vector2 = _fingers[_fingers.keys()[0]] - CENTER
		if delta.length_squared() >= DEAD_ZONE * DEAD_ZONE:
			var octant := posmod(roundi(delta.angle() / (PI * 0.25)), DIRECTIONS.size())
			next = DIRECTIONS[octant].normalized()
	if next != direction:
		direction = next
		queue_redraw()
		direction_changed.emit(direction)

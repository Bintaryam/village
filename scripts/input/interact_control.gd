extends Control

signal activated
var available := false
var _finger := -1

func _ready() -> void:
	visibility_changed.connect(clear_hidden_touch)

func clear_hidden_touch() -> void:
	# A modal can take ownership of touch-up after this button opens it.
	if not is_visible_in_tree(): _finger = -1

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		_finger = -1
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_E, KEY_SPACE]:
		activated.emit()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if get_global_rect().has_point(event.position):
			activated.emit()
	elif event is InputEventScreenTouch:
		if event.pressed and not event.canceled and _finger == -1 and get_global_rect().has_point(event.position):
			_finger = event.index
			activated.emit()
			get_viewport().set_input_as_handled()
		elif event.index == _finger and (not event.pressed or event.canceled):
			_finger = -1

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_finger = -1

func _draw() -> void:
	var ink := Color("ebce9a") if available else Color("a39078")
	draw_circle(Vector2(24,24), 22, Color("302f28b8"))
	draw_arc(Vector2(24,24),22,0,TAU,32,ink,1)
	draw_polyline(PackedVector2Array([Vector2(24,12),Vector2(34,24),Vector2(24,36),Vector2(14,24),Vector2(24,12)]),ink,1)
	if available:
		draw_rect(Rect2(22,22,4,4),ink)

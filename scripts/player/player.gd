extends CharacterBody2D

@export var speed := 74.0

var facing := Vector2.DOWN
var movement_enabled := true
var _held_at_arrival := Vector2.ZERO

@onready var movement_input := $MovementInput
@onready var appearance := $Appearance


func _physics_process(delta: float) -> void:
	# Scenes move the player themselves.
	if not movement_enabled:
		velocity = Vector2.ZERO
		return
	var direction: Vector2 = movement_input.read_direction() if movement_enabled else Vector2.ZERO
	if _held_at_arrival != Vector2.ZERO and movement_enabled:
		if direction.dot(_held_at_arrival) > 0.9:
			direction = Vector2.ZERO
		else:
			_held_at_arrival = Vector2.ZERO
	if direction != Vector2.ZERO:
		_face_direction(direction)
	velocity = direction * speed
	move_and_slide()
	appearance.show_motion(facing, get_real_velocity().length_squared() > 1.0, delta)


func place(location: Vector2, heading: Vector2 = Vector2.ZERO, held_input: Vector2 = Vector2.ZERO) -> void:
	position = location
	velocity = Vector2.ZERO
	# A held direction must not send the player straight back through a landing door.
	_held_at_arrival = held_input if held_input.dot(heading) < -0.25 else Vector2.ZERO
	if heading != Vector2.ZERO:
		_face_direction(heading)
	appearance.show_motion(facing, false, 0.0)


func _face_direction(direction: Vector2) -> void:
	if is_equal_approx(absf(direction.x), absf(direction.y)) and facing.dot(direction) > 0.0:
		return
	if absf(direction.x) >= absf(direction.y):
		facing = Vector2(signf(direction.x), 0.0)
	else:
		facing = Vector2(0.0, signf(direction.y))


func turn(direction: Vector2) -> void:
	if direction.length() < 0.1: return
	facing = Vector2(signf(direction.x), 0.0) if absf(direction.x) > absf(direction.y) else Vector2(0.0, signf(direction.y))
	appearance.show_motion(facing, false, 0.0)

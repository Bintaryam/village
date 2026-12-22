extends Node

var touch_direction := Vector2.ZERO


func read_direction() -> Vector2:
	var keys := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return (keys + touch_direction).limit_length()

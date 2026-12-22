extends Node2D

const WALK_FRAMES := [1, 2, 3, 2]
const FRAMES_PER_SECOND := 10.0

var _stride := 0.0
@onready var sprite: Sprite2D = $Sprite2D


func show_motion(facing: Vector2, walking: bool, delta: float) -> void:
	var row := 0
	match facing:
		Vector2.LEFT:
			row = 1
		Vector2.RIGHT:
			row = 2
		Vector2.UP:
			row = 3
	_stride = fmod(_stride + delta * FRAMES_PER_SECOND, WALK_FRAMES.size()) if walking else 0.0
	var column: int = WALK_FRAMES[int(_stride)] if walking else 0
	sprite.frame_coords = Vector2i(column, row)

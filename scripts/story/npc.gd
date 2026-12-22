extends Node2D
## A small visual actor: authored paths, shared four-direction sheets, no blocking body.
var actor_id := ""
var label := ""
var definition: Dictionary
var _sprite: Sprite2D
var _last := Vector2.ZERO
var _clock := 0.0
var speaking := false

func configure(data: Dictionary) -> void:
	definition = data
	actor_id = data.id
	label = data.label
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/npc/%s.png" % data.art)
	_sprite.hframes = 4
	_sprite.vframes = 4
	_sprite.position = Vector2(0,-12)
	add_child(_sprite)
	queue_redraw()

func pose(at: Vector2, look_at: Vector2, delta: float) -> void:
	var motion := at-_last
	var moving := motion.length() > .02 and motion.length() < 10
	position = at.round()
	_clock += delta
	var facing := motion if moving else look_at-at
	var row := 0
	if absf(facing.x)>absf(facing.y): row = 2 if facing.x>0 else 1
	elif facing.y<0: row = 3
	_sprite.frame_coords = Vector2i([1,2,3,2][int(_clock*7)%4] if moving else 0,row)
	_last = at
	queue_redraw()

func _draw() -> void:
	draw_ellipse_shadow()
	if speaking:
		draw_rect(Rect2(-3,-31,6,4),Color("fff3d8"))
		draw_rect(Rect2(-1,-27,2,2),Color("fff3d8"))

func draw_ellipse_shadow() -> void:
	draw_rect(Rect2(-5,-2,11,3),Color("96795780"))

extends Node2D
## A villager. Walks authored paths, turns to whoever is near, and never blocks the player.
signal arrived
var actor_id := ""
var speaking := false
var lying := false
var heading := Vector2.DOWN
var watch: Node2D
var _sprite: Sprite2D
var _route: Array = []
var _pace := 46.0
var _clock := 0.0

func configure(id: String, art: String) -> void:
	actor_id = id
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/npc/%s.png" % art)
	_sprite.hframes = 4
	_sprite.vframes = 4
	_sprite.position = Vector2(0,-12)
	add_child(_sprite)
	_clock = float(hash(id)%100)*.1
	_show(false)

func go(points: Array, pace := 46.0) -> void:
	_route = points.duplicate()
	_pace = pace

func walking() -> bool:
	return not _route.is_empty()

func lie() -> void:
	lying = true
	_sprite.rotation = -PI/2
	_sprite.position = Vector2(0,-4)
	queue_redraw()

func _process(delta: float) -> void:
	_clock += delta
	if lying: return
	if _route.is_empty():
		if is_instance_valid(watch) and watch.position.distance_to(position)<46: _turn(watch.position-position)
		_show(false)
		return
	var target: Vector2 = _route[0]
	_turn(target-position)
	position = position.move_toward(target,_pace*delta)
	if position.distance_to(target)<.5:
		_route.pop_front()
		if _route.is_empty(): arrived.emit()
	_show(true)

func look(direction: Vector2) -> void:
	_turn(direction)
	_show(false)

func _turn(direction: Vector2) -> void:
	if lying: return
	if direction.length()<.1: return
	heading = Vector2(signf(direction.x),0) if absf(direction.x)>absf(direction.y) else Vector2(0,signf(direction.y))

func _show(moving: bool) -> void:
	var row: int = {Vector2.DOWN:0,Vector2.LEFT:1,Vector2.RIGHT:2,Vector2.UP:3}.get(heading,0)
	_sprite.frame_coords = Vector2i([1,2,3,2][int(_clock*8)%4] if moving else 0,row)
	queue_redraw()

func _draw() -> void:
	if lying: return
	draw_rect(Rect2(-5,-2,11,3),Color("5e453a66"))

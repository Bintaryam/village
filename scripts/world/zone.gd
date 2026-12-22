extends Node2D

signal door_entered(door)

const DOOR := preload("res://scenes/architecture/door.tscn")

var id: String
var kind: String
var markers: Dictionary
var doors: Dictionary = {}
var camera_bounds: Rect2


func build(data: Dictionary) -> void:
	id = data.id
	kind = data.kind
	markers = data.get("markers", {})
	var size := point(data.size)
	camera_bounds = rectangle(data.camera_bounds) if data.has("camera_bounds") else Rect2(Vector2.ZERO, size)

	var ground := get_node("Ground") as Sprite2D
	ground.texture = load(data.ground)
	var structure := get_node("Structure") as StaticBody2D
	for entry: Array in data.get("solids", []):
		_add_solid(structure, rectangle(entry))
	_add_boundary(structure, size)

	var door_container := get_node("Doors")
	for entry: Dictionary in data.get("doors", []):
		var door := DOOR.instantiate()
		door.name = entry.id
		door.configure(entry.id, rectangle(entry.rect), point(entry.arrival), entry.target, entry.target_door)
		door.entered.connect(_relay_door)
		doors[entry.id] = door
		door_container.add_child(door)

	var foreground := get_node("Foreground")
	for entry: Dictionary in data.get("props", []):
		foreground.add_child(_build_prop(entry))


func attach_player(player: CharacterBody2D) -> void:
	$Foreground.add_child(player)


func watch_doors() -> void:
	# Let physics register the relocated player before listening for overlaps.
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	for door: Area2D in doors.values():
		door.monitoring = true


static func point(values: Array) -> Vector2:
	return Vector2(values[0], values[1])


static func rectangle(values: Array) -> Rect2:
	return Rect2(values[0], values[1], values[2], values[3])


func _relay_door(door: Area2D) -> void:
	door_entered.emit(door)


func _add_boundary(structure: StaticBody2D, size: Vector2) -> void:
	const MARGIN := 16.0
	_add_solid(structure, Rect2(-MARGIN, -MARGIN, size.x + 2.0 * MARGIN, MARGIN))
	_add_solid(structure, Rect2(-MARGIN, size.y, size.x + 2.0 * MARGIN, MARGIN))
	_add_solid(structure, Rect2(-MARGIN, 0.0, MARGIN, size.y))
	_add_solid(structure, Rect2(size.x, 0.0, MARGIN, size.y))


func _add_solid(structure: StaticBody2D, bounds: Rect2) -> void:
	var shape := RectangleShape2D.new()
	shape.size = bounds.size
	var collider := CollisionShape2D.new()
	collider.position = bounds.get_center()
	collider.shape = shape
	structure.add_child(collider)


func _build_prop(entry: Dictionary) -> Node2D:
	var at := point(entry.at)
	var texture: Texture2D = load(entry.texture)
	var offset := Vector2(-floorf(texture.get_width() * 0.5), -texture.get_height())
	if entry.has("offset"):
		offset = point(entry.offset)
	var paths: Array = entry.get("frames", [])
	if paths.is_empty():
		var sprite := Sprite2D.new()
		sprite.position = at
		sprite.offset = offset
		sprite.centered = false
		sprite.texture = texture
		return sprite

	var frames := SpriteFrames.new()
	frames.set_animation_speed(&"default", entry.get("fps", 2.0))
	for path: String in paths:
		frames.add_frame(&"default", load(path))
	var animated := AnimatedSprite2D.new()
	animated.position = at
	animated.offset = offset
	animated.centered = false
	animated.sprite_frames = frames
	animated.play()
	animated.frame = posmod(hash(at), paths.size())
	return animated

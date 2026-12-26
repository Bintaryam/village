extends Node2D
## One place at a time: builds it, puts the child in it, follows with the camera. The game decides the rest.
const ZONE_SCENE := preload("res://scenes/architecture/zone.tscn")
const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const ZONE_SCRIPT := preload("res://scripts/world/zone.gd")

var zone_id: String
var zone: Node2D
var player: CharacterBody2D
var game: Node
var _transitioning := false

@onready var _camera: Camera2D = $Camera2D
@onready var _curtain: ColorRect = $HUD/Curtain
@onready var _touch := $HUD/TouchControl


func _ready() -> void:
	game = load("res://scripts/island/game.gd").new()
	add_child(game)
	game.setup(self)


func _process(_delta: float) -> void:
	if is_instance_valid(player):
		update_camera()


static func read_zone(id: String) -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones/%s.json" % id))
	if data is Dictionary: return data
	push_error("Cannot read zone " + id)
	return {}


func install(data: Dictionary, arrival: Vector2, heading := Vector2.ZERO, held := Vector2.ZERO) -> void:
	if is_instance_valid(zone):
		player.get_parent().remove_child(player)
		remove_child(zone)
		zone.queue_free()
	else:
		player = PLAYER_SCENE.instantiate()
	zone_id = data.id
	zone = ZONE_SCENE.instantiate()
	zone.build(data)
	zone.door_entered.connect(_on_door_entered)
	add_child(zone)
	# Put the body at its landing before it joins the new place's physics space.
	player.position = arrival
	zone.attach_player(player)
	player.place(arrival, heading, held)
	zone.watch_doors()
	player.movement_input.touch_direction = _touch.direction
	game.furnish(data)
	update_camera()
	_camera.force_update_scroll()


func _on_door_entered(door: Area2D) -> void:
	if _transitioning or not player.movement_enabled:
		return
	_transitioning = true
	_travel.call_deferred(door.target_zone, door.target_door)


func _travel(target_zone: String, target_door: String) -> void:
	var data := read_zone(target_zone)
	var landing: Dictionary = {}
	for entry: Dictionary in data.get("doors", []):
		if entry.id == target_door:
			landing = entry
			break
	if landing.is_empty():
		push_error("Missing landing %s in %s" % [target_door, target_zone])
		_transitioning = false
		return
	var held: Vector2 = player.movement_input.read_direction()
	var arrival := ZONE_SCRIPT.point(landing.arrival)
	var heading := (arrival - ZONE_SCRIPT.rectangle(landing.rect).get_center()).normalized()
	game.sfx("wood", -14)
	player.movement_enabled = false
	await fade_to(1.0, 0.11).finished
	install(game.prepare(data), arrival, heading, held)
	await fade_to(0.0, 0.15).finished
	_transitioning = false


func fade_to(alpha: float, duration: float) -> Tween:
	var fade := create_tween()
	fade.tween_property(_curtain, "modulate:a", alpha, duration)
	return fade


func update_camera() -> void:
	var bounds: Rect2 = zone.camera_bounds
	var center := bounds.get_center()
	var slack := (bounds.size - get_viewport_rect().size).max(Vector2.ZERO) * 0.5
	_camera.position = player.position.clamp(center - slack, center + slack).round() + (game.place.look.round() if is_instance_valid(game.place) else Vector2.ZERO)


func view() -> Rect2:
	return Rect2(_camera.position - Vector2(192, 108), Vector2(384, 216))


func _on_touch_direction_changed(direction: Vector2) -> void:
	if is_instance_valid(player):
		player.movement_input.touch_direction = direction

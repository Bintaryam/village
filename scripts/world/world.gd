extends Node2D

const ZONE_SCENE := preload("res://scenes/architecture/zone.tscn")
const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const ZONE_SCRIPT := preload("res://scripts/world/zone.gd")

var zone_id: String
var zone: Node2D
var player: CharacterBody2D
var _transitioning := false
var story: Node2D
var _centre := Vector2.ZERO
var _zoom := 1.0
var _settling := false

@onready var _camera: Camera2D = $Camera2D
@onready var _curtain: ColorRect = $HUD/Curtain
@onready var _touch := $HUD/TouchControl


func _ready() -> void:
	story = load("res://scripts/story/story.gd").new()
	add_child(story)
	story.setup(self)
	story.begin()


func _process(delta: float) -> void:
	if is_instance_valid(player):
		_update_camera(minf(delta, 0.05))


func open_zone(id: String, marker_id: String = "arrival") -> bool:
	var data := _read_zone(id)
	if data.is_empty():
		return false
	var markers: Dictionary = data.get("markers", {})
	if not markers.has(marker_id):
		push_error("Missing marker %s in zone %s" % [marker_id, id])
		return false
	_install_zone(data, ZONE_SCRIPT.point(markers[marker_id]))
	return true


func move_player_to(location: Vector2) -> void:
	player.place(location)
	snap_camera()


static func zone_path(id: String) -> String:
	if id in ["endless_sea","dhow","dwelling"]: return "res://data/story/%s.json" % id
	return "res://data/zones/%s.json" % id

func _read_zone(id: String) -> Dictionary:
	if id.begins_with("dream_"): return story.dream.zone_data(id)
	var path := zone_path(id)
	if not FileAccess.file_exists(path):
		push_error("Missing zone data: %s" % path)
		return {}
	var json := JSON.new()
	var error := json.parse(FileAccess.get_file_as_string(path))
	if error != OK or not json.data is Dictionary:
		push_error("Cannot read zone %s: %s" % [id, json.get_error_message()])
		return {}
	return json.data


func _install_zone(data: Dictionary, arrival: Vector2, heading: Vector2 = Vector2.ZERO, held: Vector2 = Vector2.ZERO) -> void:
	if is_instance_valid(zone):
		player.get_parent().remove_child(player)
		remove_child(zone)
		zone.queue_free()
	else:
		player = PLAYER_SCENE.instantiate()

	zone_id = data.id
	zone = ZONE_SCENE.instantiate()
	zone.build(story.prepare(data))
	if zone_id == "village":
		var life := preload("res://scripts/world/village_life.gd").new()
		life.world = self
		zone.add_child(life)
	zone.door_entered.connect(_on_door_entered)
	add_child(zone)
	# Put the body at its landing before it joins the new zone's physics space.
	player.position = arrival
	zone.attach_player(player)
	player.place(arrival, heading, held)
	zone.watch_doors()
	player.movement_input.touch_direction = _touch.direction
	snap_camera()
	story.on_zone()


func _on_door_entered(door: Area2D) -> void:
	if _transitioning or not player.movement_enabled:
		return
	_transitioning = true
	_travel.call_deferred(door.target_zone, door.target_door)


func _travel(target_zone: String, target_door: String) -> void:
	var source_zone := zone_id
	var data := _read_zone(target_zone)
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
	story.sfx("wood", -14)
	player.movement_enabled = false
	await _fade_to(1.0, 0.11).finished
	story.on_travel(source_zone, target_zone)
	_install_zone(data, arrival, heading, held)
	await _fade_to(0.0, 0.15).finished
	_transitioning = false
	story._free()
	story.dream.arrived()
	story.save()


func _fade_to(alpha: float, duration: float) -> Tween:
	var fade := create_tween()
	fade.tween_property(_curtain, "modulate:a", alpha, duration)
	return fade


## Free play follows the player exactly. Scenes ease towards a face, at twice the size.
func _update_camera(delta := 1.0) -> void:
	var goal: Vector2 = story.cam_point if story.cam_active else player.position
	var zoom_goal: float = story.cam_zoom if story.cam_active else 1.0
	_zoom = lerpf(_zoom, zoom_goal, 1.0 - exp(-7.0 * delta))
	if absf(_zoom - zoom_goal) < 0.01: _zoom = zoom_goal
	if story.cam_active or _settling:
		_centre = _centre.lerp(goal, 1.0 - exp(-6.0 * delta))
		_settling = story.cam_active or _centre.distance_to(goal) > 0.8 or _zoom != 1.0
	else:
		_centre = goal
	var bounds: Rect2 = zone.camera_bounds
	var center := bounds.get_center()
	var range_from_center := (bounds.size - get_viewport_rect().size / _zoom).max(Vector2.ZERO) * 0.5
	_camera.zoom = Vector2(_zoom, _zoom)
	_camera.position = (_centre.clamp(center - range_from_center, center + range_from_center) * _zoom).round() / _zoom


## Where somebody will be on the screen once a scene's camera has arrived.
func settled(at: Vector2) -> Vector2:
	if not story.cam_active: return get_viewport().canvas_transform*at
	var bounds: Rect2 = zone.camera_bounds
	var slack: Vector2 = (bounds.size-get_viewport_rect().size/story.cam_zoom).max(Vector2.ZERO)*.5
	return (at-story.cam_point.clamp(bounds.get_center()-slack,bounds.get_center()+slack))*story.cam_zoom+Vector2(192,108)


func snap_camera() -> void:
	_centre = story.cam_point if story.cam_active else player.position
	_zoom = story.cam_zoom if story.cam_active else 1.0
	_settling = story.cam_active
	_update_camera()
	_camera.force_update_scroll()


func _on_touch_direction_changed(direction: Vector2) -> void:
	if is_instance_valid(player):
		player.movement_input.touch_direction = direction

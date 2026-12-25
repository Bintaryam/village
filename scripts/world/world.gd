extends Node2D

const ZONE_SCENE := preload("res://scenes/architecture/zone.tscn")
const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const ZONE_SCRIPT := preload("res://scripts/world/zone.gd")

var zone_id: String
var zone: Node2D
var player: CharacterBody2D
var _transitioning := false
var story: Node2D

@onready var _camera: Camera2D = $Camera2D
@onready var _curtain: ColorRect = $HUD/Curtain
@onready var _touch := $HUD/TouchControl


func _ready() -> void:
	story = load("res://scripts/story/opening.gd").new()
	add_child(story)
	story.setup(self)
	var restored: bool = story.restore()
	if not restored:
		open_zone(story.foundation.config.home_room,"view")
	if DisplayServer.get_name() != "headless" and show_start_menu():
		story.foundation.open_start_menu(restored)

func show_start_menu() -> bool:
	return true


func _process(_delta: float) -> void:
	if is_instance_valid(player):
		_update_camera()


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
	_update_camera()
	_camera.force_update_scroll()


static func zone_path(id: String) -> String:
	if id == "endless_sea": return "res://data/story/sea_zone.json"
	if id in ["dhow","dwelling","final_sea"]: return "res://data/story/%s.json" % id
	return "res://data/zones/%s.json" % id

func _read_zone(id: String) -> Dictionary:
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
	_update_camera()
	_camera.force_update_scroll()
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
	story.play("wood", -14)
	player.movement_enabled = false
	await _fade_to(1.0, 0.11).finished
	story.on_travel(source_zone,target_zone)
	_install_zone(data, arrival, heading, held)
	await _fade_to(0.0, 0.15).finished
	player.movement_enabled = story.ui.mode == ""
	_transitioning = false
	story.save_checkpoint()


func _fade_to(alpha: float, duration: float) -> Tween:
	var fade := create_tween()
	fade.tween_property(_curtain, "modulate:a", alpha, duration)
	return fade


func _update_camera() -> void:
	var bounds: Rect2 = zone.camera_bounds
	var center := bounds.get_center()
	var range_from_center := (bounds.size - get_viewport_rect().size).max(Vector2.ZERO) * 0.5
	_camera.position = player.position.clamp(center - range_from_center, center + range_from_center).round()


func _on_touch_direction_changed(direction: Vector2) -> void:
	if is_instance_valid(player):
		player.movement_input.touch_direction = direction

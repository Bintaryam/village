extends Area2D

signal entered(door)

var id: String
var arrival: Vector2
var target_zone: String
var target_door: String


func configure(door_id: String, trigger: Rect2, landing: Vector2, destination: String, paired_id: String) -> void:
	id = door_id
	position = trigger.get_center()
	arrival = landing
	target_zone = destination
	target_door = paired_id
	var footprint := RectangleShape2D.new()
	footprint.size = trigger.size
	get_node("Trigger").shape = footprint


func _on_body_entered(_body: Node2D) -> void:
	entered.emit(self)

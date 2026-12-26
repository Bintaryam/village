extends Node2D
var clock: RefCounted
var world: Node2D
var modulation: CanvasModulate
const OTHERWORLD := {"endless_sea":"ffffff","dhow":"8f9bc6","dwelling":"e4dce6"}
var last_zone := ""
var last_beams := false

func _ready() -> void:
	modulation = CanvasModulate.new()
	add_child(modulation)
	z_index = -1

func _process(_delta: float) -> void:
	if clock==null or not is_instance_valid(world.zone): return
	var beams: bool = clock.is_night() and world.zone.kind=="room" and not OTHERWORLD.has(world.zone_id)
	if world.zone_id != last_zone or beams != last_beams:
		last_zone = world.zone_id
		last_beams = beams
		queue_redraw()
	if world.story.dream.active:
		modulation.color = world.story.dream.tint()
		return
	if OTHERWORLD.has(world.zone_id):
		modulation.color = Color(OTHERWORLD[world.zone_id])
		return
	var keys: Array = clock.config.get("lighting",clock.config.periods)
	var hour := fmod(clock.minutes,1440)/60.0
	var before: Dictionary = keys[-1]
	var after: Dictionary = keys[0]
	var start := float(before.hour)-24
	var end := float(after.hour)
	for i in range(keys.size()):
		if hour>=float(keys[i].hour):
			before = keys[i]
			after = keys[(i+1)%keys.size()]
			start = float(before.hour)
			end = float(after.hour)+(24 if i==keys.size()-1 else 0)
	var tint := Color(before.tint).lerp(Color(after.tint),smoothstep(start,end,hour))
	# Domestic rooms retain warm readable walls rather than sharing the outdoor tint.
	if world.zone.kind=="room": tint = Color("ffe9ca").lerp(tint,.38)
	modulation.color = tint

func _draw() -> void:
	if clock==null or not is_instance_valid(world.zone) or world.zone.kind!="room": return
	if last_beams:
		for x in [137,240]:
			draw_colored_polygon(PackedVector2Array([Vector2(x,67),Vector2(x+7,67),Vector2(x+24,102),Vector2(x+8,102)]),Color("e7b57230"))

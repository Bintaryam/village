extends Node2D
## Local, transient details. Leaving the street clears them without changing the save.
const PIER := Rect2(630,450,113,30)
var world: Node2D
var prints: Array[Vector2] = []
var stride := 0.0
var side := 1
var age := 0.0
var phase := 0.0
var light := 0.0
var redraw_in := 0.0

func _ready() -> void:
	z_index = -1
	var gulls: Node2D = preload("res://scripts/world/gulls.gd").new()
	gulls.world = world
	world.zone.add_child.call_deferred(gulls)

func _process(delta: float) -> void:
	if world._transitioning or world.story.ui.mode in ["menu","book"]: return
	phase += delta
	var feet: Vector2 = world.player.position
	var velocity: Vector2 = world.player.get_real_velocity()
	if velocity.length() > 10 and not PIER.has_point(feet):
		stride += velocity.length() * delta
		if stride >= 9.25:
			stride = 0
			side *= -1
			prints.append((feet + velocity.normalized().orthogonal() * side * 2).round())
			if prints.size()>10: prints.pop_front()
			age = 0
	age += delta
	if age > .32 and not prints.is_empty():
		prints.pop_front()
		age = 0
	var hour := fmod(world.story.clock.minutes,1440)/60.0
	light = maxf(smoothstep(17.5,19.5,hour),1.0-smoothstep(5,6.5,hour))
	redraw_in -= delta
	if redraw_in <= 0:
		redraw_in = .065
		queue_redraw()

func _draw() -> void:
	for i in prints.size():
		var at := prints[i]
		draw_rect(Rect2(at,Vector2(3,2)),Color(.43,.27,.16,.035*(i+1)))
		draw_rect(Rect2(at+Vector2.DOWN*2,Vector2(2,1)),Color(1,.88,.64,.025*(i+1)))
	if light > 0:
		for door in world.zone.doors.values():
			var pos: Vector2 = door.arrival - Vector2(0,20)
			for j in 8:
				draw_rect(Rect2(pos.x-8-j,pos.y+2*j,16+2*j,2),Color(1,.77,.39,light*.047*(8-j)))
	# Broken reflections across open water beyond the pier.
	for i in 65:
		var x := 749 + i*37%137
		var y := 272 + i*71%365
		var glow := maxf(0,sin(phase*1.5+i*8.2))
		draw_rect(Rect2(x+round(sin(phase+i)*4),y,2+i%8,1),Color(1,.96,.77,.52*glow))

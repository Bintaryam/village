extends Node2D
## Local, transient details. Leaving the street clears them without changing the save.
const PERCHES := [Vector2(375,238),Vector2(388,234),Vector2(457,387),
	Vector2(592,497),Vector2(604,503),Vector2(696,458),Vector2(305,539)]
const PIER := Rect2(630,450,113,30)
var world: Node2D
var birds: Array[Node2D] = []
var flight := PackedFloat32Array()
var prints: Array[Vector2] = []
var stride := 0.0
var side := 1
var age := 0.0
var phase := 0.0
var light := 0.0
var redraw_in := 0.0

func _ready() -> void:
	z_index = -1
	flight.resize(PERCHES.size())
	for i in PERCHES.size():
		var bird := Node2D.new()
		bird.draw.connect(gull.bind(i,bird))
		world.zone.get_node("Foreground").add_child(bird)
		birds.append(bird)
		bird.position = PERCHES[i]

func _process(delta: float) -> void:
	if world._transitioning or world.story.ui.mode != "" or world.story.finale.cinematic: return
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
	var hour := fmod(world.story.foundation.clock.minutes,1440)/60.0
	light = maxf(smoothstep(17.5,19.5,hour),1.0-smoothstep(5,6.5,hour))
	for i in PERCHES.size():
		var distance := feet.distance_to(PERCHES[i])
		if flight[i] == 0 and distance < 30+i%3*4: flight[i] = .01
		if flight[i] > 0:
			flight[i] += delta
			if flight[i] >= 6:
				flight[i] = 0 if distance>52 else 3
		birds[i].z_index = 3 if flight[i]>0 else 0
		birds[i].visible = light<1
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
	for i in PERCHES.size():
		birds[i].queue_redraw()
	# Broken reflections across open water beyond the pier.
	for i in 65:
		var x := 749 + i*37%137
		var y := 272 + i*71%365
		var glow := maxf(0,sin(phase*1.5+i*8.2))
		draw_rect(Rect2(x+round(sin(phase+i)*4),y,2+i%8,1),Color(1,.96,.77,.52*glow))

func gull(i: int, bird: Node2D) -> void:
	var t := minf(flight[i],6-flight[i])
	var at: Vector2 = Vector2(60*t,-45*t+sin(t*5)*3).round()
	var fade := (1-light)*(1-smoothstep(1.7,3,t))
	var white := Color("fff3d8",fade)
	var grey := Color("606362",fade)
	bird.draw_rect(Rect2(at+Vector2(-3,1+round(t*14)),Vector2(8,2)),Color(.2,.14,.1,.24*fade))
	bird.draw_rect(Rect2(at+Vector2(-4,-3),Vector2(7,3)),white)
	var head := at+Vector2(2,-5 if t>0 or sin(phase*3+i)<.86 else -2)
	bird.draw_rect(Rect2(head,Vector2(3,3)),white)
	bird.draw_rect(Rect2(head+Vector2.RIGHT,Vector2.ONE),grey)
	bird.draw_rect(Rect2(head+Vector2(3,1),Vector2(2,1)),Color("bf7039",fade))
	if t == 0:
		bird.draw_rect(Rect2(at+Vector2(-5,-3),Vector2(5,2)),grey)
	else:
		var wing := Vector2(-3,round(sin(t*17)*5))
		bird.draw_line(at+Vector2.UP*2,at+wing+Vector2.UP*2,white,2)
		bird.draw_line(at+wing+Vector2.UP*2,at+wing+Vector2(-3,-1),grey,1)

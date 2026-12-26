extends "res://scripts/island/place.gd"
## 2. A white place, and everyone, standing. One of them knows you are there.
const CENTRE := Vector2(320,188)
const ARTS := ["man_white","man_elder","woman_red","man_sand","woman_blue","man_olive","woman_olive","woman_green"]
var crowd: Array = []
var knows: Sprite2D
var all_face := false
var parted := 0.0
var _saw := false

func _init() -> void:
	size = Vector2(640,400)
	arrive = Vector2(320,378)

func furnish() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for row in 9:
		for column in 17:
			var at := Vector2(26+column*36+row%2*18+rng.randi_range(-4,4),52+row*36+rng.randi_range(-3,3))
			if at.distance_to(CENTRE)<14 or (at.y>340 and absf(at.x-320)<30): continue
			var one := person(ARTS[rng.randi_range(0,ARTS.size()-1)],at,3)
			one.self_modulate = Color(1.12,1.12,1.16)
			one.set_meta("home",at)
			crowd.append(one)
	knows = crowd[52]
	all_face = game.roll("crowd")
	thing("chair",CENTRE,func():
		if parted>.9 and not game.has("small"): game.take("small"),22)

func secrets() -> Array:
	return [] if game.has("small") else [CENTRE]

func tick(delta: float) -> void:
	var at := me()
	if at.y>392: game.pass_to("sea",Vector2(462,628))
	var hidden: bool = game.holding("cloth")
	# Stand still among them and they make room.
	var stood: bool = game.still>3.0 and at.distance_to(CENTRE)<100
	parted = move_toward(parted,1.0 if stood or (parted>0 and at.distance_to(CENTRE)<50) else 0.0,delta*.5)
	for one: Sprite2D in crowd:
		if not is_instance_valid(one): continue
		var home: Vector2 = one.get_meta("home")
		var out := home-CENTRE
		var goal := home
		if out.length()<66: goal = home+out.normalized()*(66-out.length())*parted
		one.position = goal
		if all_face and not hidden: one.frame_coords.y = way_to(one.position,at)
		elif not seen(one.position,0): one.frame_coords.y = 3 if absi(hash(one.position.round()))%5 else 1
	if is_instance_valid(knows):
		if not hidden and at.distance_to(knows.position)<110: knows.frame_coords.y = way_to(knows.position,at)
		var there := seen(knows.position,-4)
		if there and knows.frame_coords.y!=3 and at.distance_to(knows.position)<110: _saw = true
		elif _saw and not there:
			# Gone, and the crowd has closed the gap.
			crowd.erase(knows)
			knows.queue_free()
			_saw = false
			knows = crowd[absi(hash(at.round()))%crowd.size()]

func paint() -> void:
	box(-40,-40,720,480,"eceae4")
	var v := view()
	for i in range(int(v.position.y/36),int(v.end.y/36)+1): box(v.position.x,i*36+20,384,1,"e0ddd5")
	for one: Sprite2D in crowd:
		if is_instance_valid(one) and seen(one.position,8): box(one.position.x-5,one.position.y-2,11,3,Color(0,0,0,.08))
	if parted>.3:
		# A child's chair.
		var a := (parted-.3)/.7
		box(CENTRE.x-6,CENTRE.y-6,12,3,Color(.45,.3,.2,a))
		box(CENTRE.x-6,CENTRE.y-18,2,12,Color(.45,.3,.2,a))
		box(CENTRE.x-6,CENTRE.y-18,12,2,Color(.45,.3,.2,a))
		box(CENTRE.x+4,CENTRE.y-18,2,18,Color(.45,.3,.2,a))
		box(CENTRE.x-6,CENTRE.y-3,2,6,Color(.45,.3,.2,a))
	box(296,394,48,6,"b9c4c8")

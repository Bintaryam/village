extends "res://scripts/island/place.gd"
## A white place, and everyone, standing. One of them knows you are there. One of them is very big.
const CENTRE := Vector2(760,430)
const GIANT := Vector2(1130,560)
const ARTS := ["man_white","man_elder","man_sand","man_white","woman_blue","man_olive","man_white","woman_red"]
var crowd: Array = []
var knows: Sprite2D
var all_face := false
var parted := 0.0
var _saw := false
var _turned := false
var _saw_giant := false

func _init() -> void:
	size = Vector2(1500,980)
	arrive = Vector2(420,900)
	tile = "dream/white"

func furnish() -> void:
	patient = [CENTRE]
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var empty: bool = game.some("nobody",12)
	for row in 24:
		for column in 37:
			var at := Vector2(24+column*40+row%2*20+rng.randi_range(-5,5),50+row*39+rng.randi_range(-4,4))
			var full := rise(at,190)
			if empty or at.distance_to(CENTRE)<14 or at.distance_to(arrive)<70: continue
			# Close together round the middle, thin at the edges, and lanes through them.
			if full<(.3 if at.distance_to(CENTRE)<230 else .52): continue
			var one := person(ARTS[rng.randi_range(0,ARTS.size()-1)],at,3)
			one.self_modulate = Color(1.1,1.1,1.14)
			one.set_meta("home",at)
			crowd.append(one)
	# A line of them, waiting to go in.
	if not empty:
		for i in 13:
			var one := person("man_white" if i%3 else "man_elder",Vector2(230+i%2,236+i*17),3)
			one.set_meta("home",one.position)
			one.set_meta("line",true)
	way("alley",Vector2(230,206))
	soul(Vector2(1370,560))
	way("sky",Vector2(1290,170))
	way("sea",Vector2(420,950))
	way("noon",Vector2(1400,800),"small")
	way("stairs",Vector2(80,560),"hidden")
	if not crowd.is_empty(): knows = crowd[mini(52,crowd.size()-1)]
	all_face = game.roll("crowd")
	thing("chair",CENTRE,func(): game.take("small"),30,func(): return parted>.9 and not game.has("small"))

func secrets() -> Array:
	return [] if game.has("small") else [CENTRE]

func tick(delta: float) -> void:
	var at := me()
	var hidden: bool = game.holding("cloth")
	var stood: bool = game.still>2.0 and at.distance_to(CENTRE)<110
	parted = move_toward(parted,1.0 if stood or crowd.is_empty() or (parted>0 and at.distance_to(CENTRE)<60) else 0.0,delta*.55)
	var press := minf(nights()*1.4,15)
	for one: Sprite2D in crowd:
		if not is_instance_valid(one): continue
		var home: Vector2 = one.get_meta("home")
		var gap := home.distance_to(at)
		if gap>330 and not all_face: continue
		var out := home-CENTRE
		if out.length()<66: one.position = home+out.normalized()*(66-out.length())*parted
		elif game.holding("perfume") and gap<60: one.position = home+(home-at).normalized()*(60-gap)*.6
		var row := 3
		if all_face and not hidden: row = way_to(one.position,at)
		elif game.holding("lamp") and gap<74: row = way_to(one.position,at)
		elif seen(one.position,0): continue
		else:
			# Every night, when you are not looking, they are standing a little closer.
			if out.length()>=66 and not hidden: one.position = (home+(at-home).normalized()*press).round()
			row = 1 if absi(hash(home))%9==0 else 3
		one.frame_coords.y = row
	if all_face and not hidden: hush = 1
	if is_instance_valid(knows):
		var near_it: bool = at.distance_to(knows.position)<110
		if not hidden and near_it: knows.frame_coords.y = way_to(knows.position,at)
		var there := seen(knows.position,-4)
		if there and near_it and knows.frame_coords.y!=3:
			_saw = true
			hush = maxf(hush,.7)
		elif _saw and not there:
			# Gone, and somebody nearer knows now.
			crowd.erase(knows)
			knows.queue_free()
			_saw = false
			var best := INF
			for one: Sprite2D in crowd:
				var gap := at.distance_to(one.position)
				if gap>230 and gap<best:
					best = gap
					knows = one
	# He is only pale. You have been looking at him for some time.
	var big := Rect2(GIANT-Vector2(96,288),Vector2(192,288)).intersects(view().grow(-30))
	if big: _saw_giant = true
	elif _saw_giant: _turned = true
	if big and _turned: hush = maxf(hush,.9)

func paint() -> void:
	if seen(GIANT-Vector2(0,144),180): 
		draw_set_transform(GIANT,0,Vector2(1,.12))
		draw_circle(Vector2.ZERO,110,Color(.5,.52,.58,.09))
		draw_set_transform(Vector2.ZERO)
		folk(self,"man_white",GIANT,0 if _turned else 3,.2,false,12)
		if _turned: box(GIANT.x-48,GIANT.y-242,96,60,Color(.925,.92,.905,.97))
	for one: Sprite2D in crowd:
		if is_instance_valid(one) and seen(one.position,8): box(one.position.x-5,one.position.y-2,11,3,Color(0,0,0,.08))
	if parted>.3: draw_texture(tex("dream/chair"),CENTRE-Vector2(7,20),Color(1,1,1,(parted-.3)/.7))

func over(on: Node2D) -> void:
	# Fog of light: things far from you are only just there.
	var v := view()
	for i in 5:
		box(v.position.x,v.position.y+i*7,384,7,Color(.95,.95,.93,.5-i*.1),on)
		box(v.position.x,v.end.y-7-i*7,384,7,Color(.95,.95,.93,.5-i*.1),on)

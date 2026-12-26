extends "res://scripts/island/place.gd"
## Washing, further than anybody could have hung it. Some of it is standing up.
const CLOTH := Vector2(1290,350)
const GIANT := Vector2(1900,300)
var hung: Array = []
var feet: Array = []
var red: Sprite2D
var ready_to_take := 0.0
var walk_all := false

func _init() -> void:
	size = Vector2(2300,560)
	arrive = Vector2(90,300)
	tone = Color("d8dfe8")
	tile = "dream/white"

func furnish() -> void:
	patient = [CLOTH]
	walk_all = game.some("feet",9)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for row in 7:
		for i in 58:
			var at := Vector2(40+i*39+row%2*17+rng.randi_range(-4,4),92+row*68)
			if rise(at,150)<.34 or at.distance_to(CLOTH)<34 or at.distance_to(arrive)<50 or at.distance_to(GIANT)<150: continue
			var one := sprite("dream/kandura_"+["a","b","c"][rng.randi_range(0,2)],at)
			one.self_modulate = Color(1,1,1).darkened(rng.randf_range(0,.12))
			hung.append(one)
			if walk_all or rng.randf()<.09: feet.append({"one":one,"saw":false})
	if game.some("red",7): red = sprite("dream/kandura_red",Vector2(700,296))
	sprite("dream/kandura_giant",GIANT+Vector2(0,0))
	way("sea",Vector2(60,150))
	soul(Vector2(1560,520))
	way("sky",GIANT+Vector2(0,6))
	way("majlis",Vector2(2200,470))
	way("white",Vector2(1000,520),"hidden")
	thing("cloth",CLOTH,func(): game.take("cloth"),28,func(): return ready_to_take>.9 and not game.has("cloth"))

func secrets() -> Array:
	return [] if game.has("cloth") else [CLOTH]

func tick(delta: float) -> void:
	var at := me()
	for i in hung.size():
		var one: Sprite2D = hung[i]
		if not seen(one.position,30): continue
		one.skew = sin(t*1.1+one.position.x*.02)*.035
		# You can be seen through whatever hangs in front of you.
		var front: bool = one.position.y>at.y and one.position.y<at.y+44 and absf(one.position.x-at.x)<22
		one.modulate.a = move_toward(one.modulate.a,.42 if front else 1.0,delta*4)
	for foot: Dictionary in feet:
		var one: Sprite2D = foot.one
		if seen(one.position,0): foot.saw = true
		elif foot.saw and not game.holding("cloth"):
			# Nearer, the next time.
			foot.saw = false
			if one.position.distance_to(at)>60: one.position += (at-one.position).normalized()*46
			game.sfx("creak",-18,1.4)
	if is_instance_valid(red) and not seen(red.position,0): red.position.x = clampf(at.x+(230 if world.player.facing.x>=0 else -230),40,size.x-40)
	var waiting: bool = at.distance_to(CLOTH)<50 and game.still>1.5
	ready_to_take = move_toward(ready_to_take,1.0 if waiting or ready_to_take>=1 else 0.0,delta*.7)

func paint() -> void:
	var v := view()
	for row in 7:
		var y := 92+row*68-42
		if y>v.position.y-4 and y<v.end.y:
			for i in 24:
				var x := v.position.x+i*16
				box(x,y+roundf(sin(x*.02)*1.4),16,1,"6a5a48")
	for one: Sprite2D in hung:
		if seen(one.position,20): box(one.position.x-9,one.position.y+3,20,3,Color(.3,.36,.45,.13))
	for foot: Dictionary in feet:
		var p: Vector2 = foot.one.position
		if not seen(p,20): continue
		for dx in [-6,2]:
			box(p.x+dx,p.y-2,4,5,"a86f52")
			box(p.x+dx,p.y+3,4,1,"7a4a38")

func over(on: Node2D) -> void:
	if not game.has("cloth"): on.draw_texture(tex("dream/kandura_a"),(CLOTH-Vector2(27,48)).round())
	var v := view()
	for i in 14: box(v.position.x+fposmod(i*97+t*60-v.position.x,430)-30,v.position.y+fposmod(i*41-v.position.y,216),16+i%3*8,1,Color(1,1,1,.22),on)

func glow(on: Node2D) -> void:
	if not game.has("cloth"):
		for i in 4: on.draw_circle(CLOTH-Vector2(0,24),12+i*11,Color(1,.96,.85,.05+.07*ready_to_take))

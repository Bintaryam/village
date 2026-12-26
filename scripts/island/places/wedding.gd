extends "res://scripts/island/place.gd"
## Everything has been set out. Nobody has come, until you look away.
const THRONE := Vector2(600,196)
const SOUL := Vector2(1010,560)
var chairs: Array = []
var guests: Array = []
var come := 0
var lit := 1.0
var sat := 0.0
var _seen := {}

func _init() -> void:
	size = Vector2(1200,760)
	arrive = Vector2(600,690)
	tone = Color("a8a6d8")
	tile = "dream/lane"
	solids = [[520,120,160,54]]
	for row in 7:
		for side in 2:
			for column in 6:
				var at := Vector2(300+column*38 if side==0 else 710+column*38,300+row*46)
				chairs.append(at)
				solids.append([at.x-6,at.y-6,13,6])

func furnish() -> void:
	for i in chairs.size():
		sprite("dream/chair",chairs[i])
		var one := seated(["man_white","man_sand","man_olive","man_elder","boy_cream"][i%5] if chairs[i].x<600 else ["woman_blue","woman_green","woman_olive","woman_black"][i%4],chairs[i]+Vector2(0,1),3)
		one.visible = false
		guests.append(one)
	thing("throne",THRONE+Vector2(0,6),func():
		world.player.place(THRONE+Vector2(-16,2))
		world.player.turn(Vector2.DOWN)
		game.sit(),34,func(): return not game.sitting)
	way("alley",Vector2(120,640))
	way("grove",Vector2(1090,640))
	way("majlis",Vector2(120,200))
	way("washing",Vector2(1090,170),"small")
	soul(SOUL)

func tick(delta: float) -> void:
	var at := me()
	for i in guests.size():
		var one: Sprite2D = guests[i]
		if seen(one.position,4): _seen[i] = true
		elif _seen.get(i,false):
			# You looked away.
			_seen[i] = false
			if absi(hash(i*7+come))%3==0:
				one.visible = true
				come += 1
	var on_throne: bool = game.sitting and at.distance_to(THRONE)<26
	look.y = move_toward(look.y,74.0 if on_throne else 0.0,delta*40)
	sat = sat+delta if on_throne else maxf(0,sat-delta)
	if on_throne:
		hush = 1
		# The lights go out from the back.
		lit = clampf(1.0-(sat-3)/7.0,0,1)
		for i in guests.size():
			if sat>1.5+chairs[i].y*.006: guests[i].visible = true
			guests[i].frame_coords.x = 0 if sat<8 else 3
		if sat>12:
			game.deed("wed")
			game.wake()
	else:
		lit = 1.0
		for one: Sprite2D in guests: one.frame_coords.x = 3

func paint() -> void:
	# A long carpet, and a stage with two seats.
	for i in 24:
		box(578,214+i*20,44,20,"7a2430")
		box(580,214+i*20,2,20,"d9a94e")
		box(618,214+i*20,2,20,"d9a94e")
		for k in 3: box(588+k*11,220+i*20,5,5,"b9563f" if (i+k)%2 else "e8cf9c")
	box(510,150,180,60,"5c2a36")
	box(510,204,180,6,"3a1822")
	for i in 18: box(512+i*10,146,5,5,"d9a94e")
	for x in [574,606]:
		box(x,160,24,30,"8c6a2e")
		box(x+2,162,20,22,"b8323c")
		box(x,186,24,8,"d9a94e")
		box(x+2,184,20,5,"e0604e")
	for i in 9: draw_texture(tex("dream/cup"),Vector2(440+i*4,250+i*48))

func over(on: Node2D) -> void:
	var lights := [[me()-Vector2(0,8),50.0]]
	for i in 5:
		if lit*5>i: lights.append([Vector2(600,620-i*104),200.0])
	dark(on,lights,.62,Color(.03,.02,.12))

func glow(on: Node2D) -> void:
	# Strings of bulbs from side to side, with one always missing.
	var power: bool = game.holding("static")
	for row in 9:
		var y := 250+row*54
		if y<view().position.y-30 or y>view().end.y+30: continue
		var alive := lit*9>8-row
		for i in 38:
			var x := 250+i*19.0
			var p := Vector2(x,y-40+sin(i/37.0*PI)*22)
			box(p.x,p.y-1,19,1,Color(.1,.08,.14),on)
			if (i*7+row*5)%23==0 and not power: continue
			var hue: Color = [Color("ffd98c"),Color("ff9a6b"),Color("9fe0c4"),Color("f6b3d0")][(i+row)%4]
			box(p.x,p.y,2,3,Color(hue,(.75+.25*sin(t*2+i*1.7+row)) if alive else .12),on)
			if alive and i%3==0: halo(on,p,11,Color(hue,.22))

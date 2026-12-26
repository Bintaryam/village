extends "res://scripts/island/place.gd"
## Somewhere else entirely. Later. Nobody told the lights.
const DOOR := Vector2(1189,250)
var off := {}
var hum := 0.0

func _init() -> void:
	size = Vector2(1400,420)
	arrive = Vector2(120,300)
	tone = Color("a9b2cc")
	solids = [[0,0,1400,236]]

func furnish() -> void:
	thing("lift",DOOR,func(): game.pass_to("flat"),18)
	way("sea",Vector2(60,370))
	# He goes in front of you, all the way to his own door.
	elder_at(Vector2(250,286),"lead")
	_elder_goal = DOOR+Vector2(0,26)

func secrets() -> Array: return [DOOR]
func landing(from: String) -> Vector2: return DOOR+Vector2(0,22) if from=="flat" else super(from)

func tick(_delta: float) -> void:
	hush = .55
	if is_instance_valid(elder) and elder.position.distance_to(DOOR)<34: _elder = "leave"
	# One window after another goes dark as you pass under it.
	for i in 25:
		if i!=20 and me().x>i*58+30 and not off.has(i):
			off[i] = t
			if i%4==0: game.sfx("knock",-24,.6)

func paint() -> void:
	var v := view()
	draw_rect(v.grow(4),Color("1a2036"))
	# Far towers, then near ones.
	for i in 18:
		var x := i*88-fposmod(v.position.x*-.5,1)+v.position.x*.5
		box(x,30+i*37%70,60,220,"232c47")
		for k in 12: box(x+8+k%4*13,44+i*37%70+k/4*22,5,7,Color("3c4a6e"))
	for i in 25:
		var x := i*58.0
		if x>v.end.x+10 or x<v.position.x-70: continue
		var top := -20.0 if i%3 else 22.0
		box(x,top,56,256-top,["2f3850","37405a","2b3249"][i%3])
		box(x,top,3,256-top,"4a5575")
		box(x+52,top,4,256-top,"1e2438")
		for row in 9:
			for k in 3:
				var y := top+16+row*24
				if y>206: continue
				var mine: bool = i==20 and row==4 and k==1
				var on: bool = mine or (not off.has(i) and (i*7+row*3+k*5)%4==0)
				box(x+9+k*15,y,9,13,Color("ffd07a") if mine else (Color("cfd9d4") if on else Color("1c2236")))
				if mine:
					# Somebody has fallen asleep with it on.
					box(x+11+k*15,y+4,5,4,Color(.75,.85,1,.6+.4*sin(t*17)))
				elif on: box(x+9+k*15,y+6,9,1,Color("8a96a6"))
		if i==20:
			box(x+16,212,26,44,"11151f")
			box(x+18,214,22,42,"c9d4d8")
			box(x+28,214,2,42,"6d7a86")
		else: box(x+14,226,28,30,"171c2b")
	# Pavement, kerb, road.
	box(0,254,size.x,56,"5b6070")
	for i in range(int(v.position.x/32),int(v.end.x/32)+1): box(i*32,254,1,54,"4b5060")
	box(0,308,size.x,4,"8b90a0")
	box(0,312,size.x,120,"2a2e3a")
	for i in range(int(v.position.x/64),int(v.end.x/64)+1): box(i*64+10,362,34,3,"c9c4a8")
	# One palm, planted in a square of soil, with a number on it.
	for i in 4:
		var x := 210+i*300
		box(x-9,292,18,12,"6a5240")
		box(x+3,276,5,4,"d8d8d0")
		draw_texture(tex("environment/palm_%d_0" % (i%3)),Vector2(x-24,238))

func over(on: Node2D) -> void:
	var v := view()
	var lights := [[me()-Vector2(0,8),46.0],[DOOR,60.0]]
	for i in 6: lights.append([Vector2(140+i*220,290),64.0])
	dark(on,lights,.44,Color(.02,.03,.12))
	# Headlights with nothing behind them.
	var car := fmod(t*150,2700)-300
	for y in [342,349]: on.draw_colored_polygon(PackedVector2Array([Vector2(car,y),Vector2(car+190,y-14),Vector2(car+190,y+20)]),Color(1,1,.85,.09))
	if absf(car-v.get_center().x)<8: game.sfx("far_3",-14)
	for i in 6:
		var x := 140+i*220
		box(x,214,2,80,"8a90a4",on)
		box(x,214,16,2,"8a90a4",on)

func glow(on: Node2D) -> void:
	for i in 6:
		box(152+i*220,216,8,3,Color(1,.95,.8),on)
		halo(on,Vector2(156+i*220,226),34,Color(1,.92,.7,.3))

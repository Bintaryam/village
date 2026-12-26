extends "res://scripts/island/place.gd"
## Palms, and water in a channel, and nobody wanting anything. He is sitting under the largest one.
const TREE := Vector2(560,330)
const BESIDE := Vector2(584,352)
var him: Sprite2D
var _seen_him := false
var _spots: Array = []

func _init() -> void:
	size = Vector2(1100,760)
	arrive = Vector2(200,640)
	tone = Color("fff0d2")
	tile = "dream/grass"
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 64:
		var at := Vector2(rng.randi_range(30,1070),rng.randi_range(70,740))
		if at.distance_to(TREE)<95 or at.distance_to(arrive)<60 or absf(at.y-_stream(at.x))<34 or absf(at.x-800)<26: continue
		var clear := true
		for one: Vector2 in _spots:
			if one.distance_to(at)<46: clear = false
		for spot in [Vector2(250,230),Vector2(980,190),Vector2(120,700),Vector2(1000,680),Vector2(420,120),Vector2(700,110),Vector2(900,600)]:
			if spot.distance_to(at)<50: clear = false
		if clear:
			_spots.append(at)
			solids.append([at.x-3,at.y-3,7,6])
	solids.append([TREE.x-4,TREE.y-3,9,6])

func _stream(x: float) -> float: return roundf(470+sin(x*.008)*46)

func furnish() -> void:
	for i in _spots.size(): sprite("environment/palm_%d_%d" % [i%3,i%4],_spots[i])
	var big := sprite("environment/palm_1_0",TREE)
	big.scale = Vector2(2,2)
	sprite("environment/well",Vector2(250,230))
	thing("well",Vector2(250,232),func(): game.pass_to("alley"),30)
	way("sea",Vector2(120,700))
	soul(Vector2(900,600))
	way("grove",Vector2(700,110))
	way("noon",Vector2(980,190))
	way("desert",Vector2(1000,690))
	way("stairs",Vector2(420,120),"small")
	if not game.ready_to_end() and not game.save.data.sat:
		him = seated("man_elder",TREE+Vector2(6,22),3)
		thing("him",BESIDE,func():
			drop("him")
			game.sit_beside(BESIDE),30)
	elif game.save.data.ending!="": pass
	for i in 5: sprite("dream/flowers",Vector2(180+i*190,300+i*83%260))

func secrets() -> Array:
	return [] if game.save.data.sat else [BESIDE]

func lost_thing(from: Vector2) -> Vector2: return nearest_secret(from)

func tick(_delta: float) -> void:
	# He is there until you look away.
	if is_instance_valid(him) and game.save.data.sat and not seen(him.position,0): him.queue_free()

func paint() -> void:
	var v := view()
	for x in range(int(v.position.x)-2,int(v.end.x)+2,2):
		var y := _stream(x)
		box(x,y-9,2,3,"c9b28c")
		box(x,y-6,2,12,"3f8f96")
		box(x,y+6,2,4,"8f7355")
		if fposmod(x-t*22,37)<9: box(x,y-3+int(x)%3*3,2,1,Color(.85,1,.95,.6))
	for y in range(maxi(0,int(v.position.y)),int(minf(v.end.y,_stream(800)-9)),2):
		box(790,y,3,2,"c9b28c")
		box(793,y,14,2,"3f8f96")
		box(807,y,3,2,"8f7355")
		if fposmod(y-t*22,41)<8: box(797+y%3*3,y,2,2,Color(.85,1,.95,.5))
	draw_set_transform(TREE,0,Vector2(1,.42))
	draw_circle(Vector2(10,6),70,Color(.1,.2,.14,.22))
	draw_set_transform(Vector2.ZERO)
	for one: Vector2 in _spots:
		if seen(one,30):
			draw_set_transform(one,0,Vector2(1,.4))
			draw_circle(Vector2(8,4),20,Color(.1,.2,.14,.2))
			draw_set_transform(Vector2.ZERO)
	if game.save.data.sat: draw_texture(tex("dream/cup"),TREE+Vector2(2,14))

func over(on: Node2D) -> void:
	var v := view()
	for i in 6:
		var x := v.position.x+fposmod(i*83-v.position.x*.4,460)-30
		on.draw_colored_polygon(PackedVector2Array([Vector2(x,v.position.y),Vector2(x+30,v.position.y),Vector2(x-50,v.end.y),Vector2(x-110,v.end.y)]),Color(1,.95,.75,.045+.02*sin(t*.4+i)))

func glow(on: Node2D) -> void:
	var v := view()
	for i in 34:
		var p := v.position+Vector2(fposmod(i*61+sin(t*.5+i)*20-v.position.x,384),fposmod(i*43+cos(t*.4+i*2)*14-v.position.y,216))
		var a := maxf(0,sin(t*1.3+i*1.7))
		box(p.x,p.y,1,1,Color(1,1,.6,a),on)
		on.draw_circle(p,3,Color(1,1,.6,.12*a))

extends "res://scripts/island/place.gd"
## Up, a long way, to the top of the water.
const TOP := Vector2(192,168)

func _init() -> void:
	size = Vector2(384,1700)
	arrive = Vector2(192,1640)
	solids = [[0,0,384,150],[0,1670,384,30],[0,0,112,1700],[272,0,112,1700]]
	tone = Color("b4c0e6")

func furnish() -> void:
	thing("edge",TOP,_surface,34)
	# Everyone who gave up on the way, looking up.
	for i in 9: seated(["man_white","woman_blue","man_sand","boy_cream","man_elder"][i%5],Vector2(126 if i%2 else 258,1500-i*136),3)
	if game.save.data.items.size()>5: elder_at(Vector2(192,1430),"lead")
	_elder_goal = Vector2(192,150)

func secrets() -> Array: return [TOP]

func _surface() -> void:
	if game.mode!="play": return
	game.save.data.stairs = true
	game.save.write()
	game.mode = "busy"
	game.sfx("heart",-4)
	hush = 1
	await get_tree().create_timer(4.0).timeout
	game.mode = "play"
	game.wake()

func tick(_delta: float) -> void:
	hush = clampf(1-(me().y-160)/500.0,0,1)
	if me().y<TOP.y+8 and game.still>1.0: _surface()

func paint() -> void:
	var v := view()
	for row in 29:
		var y := floorf(v.position.y/8)*8+row*8
		box(0,y,384,8,Color("7fa6d6").lerp(Color("081420"),clampf(y/1500,0,1)) if y>=152 else Color("0c1230"))
	# The walls of the tower, with other lit rooms in them.
	for i in range(int(v.position.y/20)-1,int(v.position.y/20)+13):
		var y := i*20
		if y<154: continue
		var deep := clampf(y/2100.0,0,.72)
		for side in [0,284]:
			box(side,y,100,20,Color("8d7a72").darkened(deep))
			box(side,y+18,100,2,Color("5a4c4a").darkened(deep))
			box(side+(i%2)*34+16,y,1,18,Color("5a4c4a").darkened(deep))
			if absi(hash(Vector2i(i,side)))%6==0: box(side+40,y+3,9,13,Color("1a1a26"))
		box(100,y,4,20,Color("c9a57a").darkened(deep))
		box(280,y,4,20,Color("5f4636").darkened(deep))
	for i in range(int(v.position.y/12),int(v.position.y/12)+19):
		var y := i*12
		if y<154: continue
		var deep := clampf(y/2200.0,0,.7)
		box(104,y,176,10,Color("c9a57a").darkened(deep))
		box(104,y,176,1,Color("ecd0a0").darkened(deep))
		box(104,y+9,176,3,Color("7a5a44").darkened(deep))
		if i%5==2: box(130+i*37%110,y+4,9,1,Color("a98660").darkened(deep))
	if v.position.y<160:
		# The room you are lying in, seen through the water from underneath.
		var room := tex("architecture/dates_sleep_cutaway")
		draw_texture_rect_region(room,Rect2(112,56,160,92),Rect2(0,0,160,92),Color(.9,.94,1))
		draw_texture_rect_region(tex("dream/child_rest"),Rect2(150,86,64,48),Rect2(64,0,32,24))
		for i in 14: box(104+i*13+sin(t+i)*4,134+i%3*5,20,1,Color(.8,1,1,.5))

func over(on: Node2D) -> void:
	var v := view()
	for i in 24:
		var p := Vector2(110+fposmod(i*47+sin(t+i)*8,164),v.end.y-fposmod(i*31+t*(16+i%5*6),216))
		on.draw_arc(p,1+i%3,0,TAU,8,Color(.85,1,1,.5),1)
	dark(on,[[me()-Vector2(0,8),150.0 if game.holding("lamp") else 84.0],[Vector2(192,104),104.0]],.7)

extends "res://scripts/island/place.gd"
## The same room, again and again, with one more thing wrong each time. It goes on longer than you would think.
const TV := Vector2(192,100)
var loop := 0
var company: Array = []

func _init() -> void:
	arrive = Vector2(48,172)
	solids = [[0,0,384,92],[0,200,384,16]]
	tone = Color("e8d6c4")

func furnish() -> void:
	patient = [Vector2(192,112)]
	television(TV,"him" if game.deeper() else "")
	soul(Vector2(70,186))
	things.clear()
	thing("tv",Vector2(192,112),func():
		# It has been showing you this since the beginning.
		if game.deeper(): game.pass_to("city")
		else: game.sfx("knock",-14),20)
	_arrange()

func secrets() -> Array:
	return [] if game.has("static") else [Vector2(192,112)]

func landing(from: String) -> Vector2:
	return Vector2(40,172) if from=="sea" else Vector2(330,172)

func tick(_delta: float) -> void:
	var at := me()
	if at.x>366:
		world.player.position.x -= 344
		_turn(1)
	elif at.x<14:
		if loop<=0: game.pass_to("sea",Vector2(335,217))
		else:
			world.player.position.x += 344
			_turn(-1)
	game.sound.static_level = clampf(loop*.09+1.0-at.distance_to(TV)/160.0,0,1) if loop!=9 else 0.0
	if loop==9: hush = 1
	if not game.has("static") and at.distance_to(Vector2(192,112))<36 and game.still>2.4: game.take("static")
	for one: Sprite2D in company:
		if loop==8 and not seen(one.position,-30): one.frame_coords.x = way_to(one.position,at)

func _turn(by: int) -> void:
	prints.clear()
	loop += by
	game.sfx("creak",-16,.8-.02*loop)
	_arrange()

func _arrange() -> void:
	for one: Sprite2D in company: one.queue_free()
	company = []
	for one: Dictionary in ways:
		one.sprite.queue_free()
		lanterns.erase(one.light)
		one.light.queue_free()
	ways = []
	if loop in [6,7,8]:
		for i in 9:
			var x := 22+i*42
			if absf(x-192)<30: continue
			company.append(seated(["man_white","woman_blue","man_elder","man_sand"][i%4],Vector2(x,104),0 if loop==6 else 3))
	if loop==11:
		for i in 13:
			company.append(seated("boy_cream",Vector2(66+i%7*42,150 if i<7 else 178),3))
	_doorway("desert",Vector2(300,98),"static",loop>=2)
	_doorway("washing",Vector2(84,98),"door",loop>=4 and loop<12)
	_doorway("noon",Vector2(344,98),"small",loop>=3)
	_doorway("wedding",Vector2(250,98),"door",loop>=5)
	_doorway("boat",Vector2(192,98),"door",loop==10)
	_doorway("garden",Vector2(84,98),"door",loop>=12)

func _doorway(to: String, at: Vector2, kind: String, there: bool) -> void:
	if not there: return
	for one: Dictionary in ways:
		if one.at==at: return
	ways.append({"to":to,"at":at,"kind":kind,"land":Vector2.INF,"armed":false,"sprite":sprite("dream/door_small" if kind=="small" else "dream/door",at),"light":lantern(at,func(on): _way_fill(on,to,at,kind))})

func paint() -> void:
	draw_texture(tex("dream/majlis"),Vector2.ZERO)
	if loop>=9: box(0,0,384,216,Color(.05,.03,.05,minf(.7,(loop-8)*.18)))
	# Cushions round the walls. One goes, then another.
	for i in 13:
		if loop>0 and i<mini(loop+1,12) and i%3==loop%3: continue
		var x := 6+i*29
		if absf(x+14-192)<36: continue
		draw_texture(tex("dream/cushion"),Vector2(x,87))
	for i in 13: draw_texture(tex("dream/cushion"),Vector2(6+i*29,193),Color(.55,.5,.5) if loop<7 or i!=5 else Color(.1,.08,.1))
	# Coffee, set out for people who have not come. It moves.
	var p := Vector2(112+(loop*53)%150,134)
	draw_texture(tex("furniture/dallah"),p)
	for i in mini(3+loop,12): draw_texture(tex("dream/cup"),p+Vector2(16+i%6*10,7+i/6*9))
	if loop>=6 and loop!=11:
		# Somebody small is already sitting in front of it.
		folk(self,"boy_cream",Vector2(192,124),3,1.0,true)
	if loop==5:
		# The same room is on the ceiling.
		draw_set_transform(Vector2(0,60),0,Vector2(1,-1))
		draw_texture_rect_region(tex("dream/majlis"),Rect2(48,0,288,60),Rect2(48,110,288,72),Color(1,1,1,.55))
		draw_set_transform(Vector2.ZERO)
	box(0,140,7,44,"2a1c22")
	box(377,140,7,44,"2a1c22")

func over(on: Node2D) -> void:
	# Dust in the light from the panels.
	for k in 5:
		var x := 26+k*82
		on.draw_colored_polygon(PackedVector2Array([Vector2(x,46),Vector2(x+23,46),Vector2(x+70,196),Vector2(x+22,196)]),Color(1,.92,.72,.05 if loop<9 else .0))
	for i in 26: box(fposmod(i*61+t*(2+i%3),384),60+fposmod(i*37-t*(1+i%2),130),1,1,Color(1,.95,.8,.3),on)
	if loop>=9: dark(on,[[TV+Vector2(0,20),86.0],[me()-Vector2(0,8),90.0 if game.holding("lamp") else 30.0]],.5)

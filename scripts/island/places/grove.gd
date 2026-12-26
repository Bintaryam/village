extends "res://scripts/island/place.gd"
## Palms with no tops. One of them is walking. It is very tall, and not at all clever.
const HOLLOW := Vector2(1180,300)
var trunks: Array = []
var tall: Sprite2D
var goal := Vector2.INF
var chew := 0.0
var stare := 0.0
var _step := 0.0
var _from := Vector2.INF

func _init() -> void:
	size = Vector2(1400,980)
	arrive = Vector2(200,820)
	tone = Color("8ea4c4")
	tile = "dream/grass"
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 230:
		var at := Vector2(rng.randi_range(24,1376),rng.randi_range(60,960))
		if at.distance_to(arrive)<56 or at.distance_to(HOLLOW)<64: continue
		if [Vector2(90,880),Vector2(1330,860),Vector2(700,140),Vector2(1330,120)].any(func(one): return one.distance_to(at)<54): continue
		if trunks.any(func(one): return one.distance_to(at)<44): continue
		trunks.append(at)
		solids.append([at.x-4,at.y-4,9,6])

func furnish() -> void:
	way("garden",Vector2(90,880))
	way("wedding",Vector2(1330,860))
	way("sea",Vector2(700,140))
	way("city" if game.deeper() else "noon",Vector2(1330,120),"hidden")
	tall = sprite("dream/goat",Vector2(720,560),4,1)
	soul(HOLLOW)

func tick(delta: float) -> void:
	var at := me()
	var gap := at.distance_to(tall.position)
	chew = maxf(0,chew-delta)
	# Close to him you look up, and up.
	look.y = move_toward(look.y,-98.0*smoothstep(190,70,gap),delta*70)
	if gap<150: hush = maxf(hush,.7)
	var to := Vector2.INF
	if chew>0: tall.frame = 2 if fmod(t,.7)<.35 else 3
	else:
		# He goes after flowers first, then after anything held, and otherwise does what you do, a moment late.
		if game.holding("perfume") and petals.size()>3: to = petals[0]
		elif game.save.data.held!="" and gap<330 and not game.holding("cloth"): to = at+Vector2(0,-6)
		elif gap<330:
			if _from!=Vector2.INF: tall.position = _clear(tall.position+(at-_from))
			tall.frame = int(at.x+at.y)/14%2 if world.player.velocity.length()>5 else 3
		else: to = Vector2(720+sin(t*.05)*420,520+cos(t*.07)*280)
		if to!=Vector2.INF:
			tall.position = _clear(tall.position+(to-tall.position).limit_length(1)*delta*34)
			_step += delta*2.2
			tall.frame = int(_step)%2
			if int(_step)!=int(_step-delta*2.2) and gap<300: game.sfx("creak",-14-gap/30,.55)
		if gap<20 and game.save.data.held!="":
			# He eats it. He eats everything.
			chew = 5.0
			game.sfx("creak",-6,1.5)
			game.lose()
	_from = at
	tall.flip_h = at.x<tall.position.x

func _clear(at: Vector2) -> Vector2: return at.clamp(Vector2(20,60),size-Vector2(20,12))

func paint() -> void:
	for one: Vector2 in trunks:
		if not seen(one,30): continue
		draw_set_transform(one,0,Vector2(1,.4))
		draw_circle(Vector2(8,4),16,Color(.04,.08,.12,.3))
		draw_set_transform(Vector2.ZERO)
	for i in 9: box(HOLLOW.x-28+i*7,HOLLOW.y+8+i%3*3,5,2,"c9b28c")

func over(on: Node2D) -> void:
	var v := view()
	# Trunks that go up out of the picture; you are never hidden by one.
	var bark := [Color("241b19"),Color("4a382c"),Color("7a5c42")]
	for one: Vector2 in trunks:
		if one.x<v.position.x-10 or one.x>v.end.x+10 or one.y<v.position.y or one.y>v.end.y+190: continue
		var a: float = .34 if absf(one.x-me().x)<14 and one.y>me().y else 1.0
		if absf(one.x-tall.position.x)<30 and one.y>tall.position.y: a = minf(a,.16)
		var high := minf(one.y-v.position.y,260.0)
		for j in range(0,int(high),6):
			var x := one.x+roundf(sin(j*.016+one.x)*j*.03)
			box(x-4,one.y-j-6,9,6,Color(bark[1],a),on)
			box(x-4,one.y-j-6,2,6,Color(bark[2],a),on)
			box(x+2,one.y-j-6,3,6,Color(bark[0],a),on)
			box(x-5,one.y-j-1,10,1,Color(bark[0],a),on)
	dark(on,[[me()-Vector2(0,8),104.0 if game.holding("lamp") else 62.0],[tall.position-Vector2(0,150),46.0],[tall.position-Vector2(0,70),40.0]],.46,Color(.02,.04,.12))
	for i in 14:
		var y := v.position.y+fposmod(i*47-v.position.y*.3,216)
		box(v.position.x+fposmod(i*91+t*7,460)-60,y,70,2,Color(.7,.8,1,.045),on)

func glow(on: Node2D) -> void:
	if not is_instance_valid(tall): return
	# Two eyes, a long way up.
	var high := tall.position-Vector2(0,160 if tall.frame==3 else 167)
	var side := -1 if tall.flip_h else 1
	for x in [-7,5]: box(high.x+x*side-1,high.y,5,2,Color(1,.8,.35,.95),on)
	halo(on,high,26,Color(1,.75,.3,.22))

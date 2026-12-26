extends "res://scripts/island/place.gd"
## No shadows anywhere. Six go round. Five of them are donkeys.
const CENTRE := Vector2(700,430)
var beasts: Array = []
var angle := 0.0
var walked := 0.0
var legs := 0
var resting_beasts := false
var _saw := true
var _loose := Vector2.INF

func _init() -> void:
	size = Vector2(1400,900)
	arrive = Vector2(700,620)
	tile = "dream/salt"

func furnish() -> void:
	resting_beasts = game.some("lying",9)
	legs = clampi((nights()-3)*3,0,16)
	for i in 6: beasts.append(sprite("investigation/noon_donkey_%d" % (i%3),CENTRE))
	way("sea",Vector2(700,860))
	soul(Vector2(1010,268))
	way("washing",Vector2(110,240))
	way("garden",Vector2(1290,330))
	way("desert",Vector2(1240,820),"hidden")
	way("majlis",Vector2(240,790),"small")
	for spot in [[300,300],[1080,200],[980,700],[380,620],[160,520],[1180,560],[560,150],[840,800]]: sprite("dream/bush",Vector2(spot[0],spot[1]))
	for spot in [[420,190],[1020,250],[250,640]]:
		var palm := sprite("environment/palm_%d_0" % (spot[0]%3),Vector2(spot[0],spot[1]))
		palm.modulate = Color(1.05,.98,.8)

func secrets() -> Array:
	return [] if game.has("donkey") or beasts.is_empty() else [beasts[0].position]

func tick(delta: float) -> void:
	var at := me()
	if not resting_beasts: angle += delta*.22
	var close := false
	for i in 6:
		var a := angle+i*TAU/6
		var beast: Sprite2D = beasts[i]
		if i==5 and _loose!=Vector2.INF: beast.position = _loose
		else:
			beast.position = CENTRE+Vector2(cos(a)*170,sin(a)*104)+Vector2(0,-roundf(absf(sin(t*7+i))) if not resting_beasts else 0.0)
			beast.flip_h = sin(a)<0
		if resting_beasts: beast.flip_v = false
		if i<5 and at.distance_to(beast.position)<38: close = true
	var other: Sprite2D = beasts[5]
	# The sixth never looks where it is going. It looks at you.
	other.flip_h = at.x>other.position.x
	other.offset.y = -other.texture.get_height()-legs
	var there := seen(other.position,6)
	if there:
		_saw = true
		if legs>14: hush = maxf(hush,.8)
	elif _saw:
		_saw = false
		legs = mini(legs+5,44)
		# Tall enough now not to need the others.
		if legs>=25 and not game.holding("donkey") and not game.holding("cloth"):
			var from: Vector2 = other.position
			_loose = at+(from-at).normalized()*maxf(24,from.distance_to(at)*.62)
	if at.distance_to(other.position)<18 and _loose!=Vector2.INF:
		game.sfx("heart",-2,.8)
		game.wake(true)
	elif at.distance_to(other.position)<90 and fmod(t,1.4)<delta: game.sfx("heart",-12)
	if close and world.player.velocity.length()>5: walked += delta
	if walked>3.0 and not game.has("donkey"):
		game.sfx("far_2",-12,1.6)
		game.take("donkey")

func paint() -> void:
	draw_circle(CENTRE,64,Color("fffbee"))
	draw_arc(CENTRE,64+sin(t)*2,0,TAU,48,Color("ead39c"),1)
	for i in 110:
		var a := i*TAU/110
		var p := CENTRE+Vector2(cos(a)*170,sin(a)*104)
		if seen(p): box(p.x,p.y,3,2,"cfb682")
	if legs>0:
		var other: Vector2 = beasts[5].position
		# The legs go on too long, and bend the wrong way.
		var top: float = other.y-legs-6
		var turn := 1 if beasts[5].flip_h else -1
		for k in 4:
			var x: float = other.x+[-6,-3,6,9][k]*-turn
			var bend := roundf(legs*.16)*(1 if k<2 else -1)+roundf(sin(t*2+k*1.6))
			var knee: float = top+(other.y-top)*.52
			draw_line(Vector2(x,top),Vector2(x+bend,knee),Color("5b4a3f"),2)
			draw_line(Vector2(x+bend,knee),Vector2(x,other.y-2),Color("4a3b33"),2 if k%2 else 1)
			box(x+bend-1,knee-1,3,3,"75604f")
			box(x-1,other.y-2,3,2,"2a201b")

func over(on: Node2D) -> void:
	var v := view()
	# Heat, and at the top of everything a village that is not there.
	for i in 16:
		var x := v.position.x+i*26-fposmod(v.position.x*.06,26)
		var h := 6+(i*7)%11
		box(x,v.position.y+14-h+sin(t*1.5+i)*1.2,22,h,Color(.72,.66,.58,.42),on)
	for i in 5: box(v.position.x,v.position.y+14+i*3+sin(t*2+i),384,2,Color(1,.98,.88,.4-i*.07),on)
	for i in 12:
		var y := v.position.y+40+i*15+sin(t*1.7+i*2)*2
		box(v.position.x+fposmod(i*83,300),y,60,1,Color(1,1,1,.2),on)

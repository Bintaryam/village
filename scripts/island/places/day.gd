extends "res://scripts/island/place.gd"
## The island by day. Nobody is here. But it is never quite as you left it.
const TV := Vector2(192,92)
const SILL := {"lamp":"e2bd68","wet":"5f8a92","small":"c9a57a","cloth":"f4efe3","static":"9aa0a6","donkey":"d9a94e","shadow":"2c2630","perfume":"d9788c","cup":"f3ead6","shell":"e8b9a0","pearl":"ffffff"}
## What can be different today, and where. Two of these a day, from the second day on.
const TODAY := {"chairs":"village","tvbeach":"village","second":"village","dhowlight":"village","gathered":"village","hanging":"dates","coffee":"dates_family","longlegs":"village","flowers":"dates","head":"village","tracks":"village","openchest":"dates_sleep","sleeper":"guest_sleep","guests":"merchant_majlis","jars":"dates","firepit":"village","tall":"village"}
var man: Sprite2D
var woman: Sprite2D
var beast: Sprite2D
var double_you := Vector2.INF
var _running := false
var prints_home := false
var ending := false
var _noticed := false
var _head_down := 0.0

func _mat() -> void:
	if game.double: game.second_waking()
	else: game.sleep()

static func prepare(data: Dictionary) -> Dictionary:
	return data

func today(id: String) -> bool:
	return id in game.today and TODAY[id]==world.zone_id

func furnish() -> void:
	var data: Dictionary = game.save.data
	match world.zone_id:
		"dates_sleep":
			thing("mat",game.MAT,_mat,22)
			if game.roll("prints"): prints_home = true
			if game.roll("guest"):
				woman = person("woman_red",Vector2(236,104),0)
				woman.self_modulate = Color(1.15,.82,.9)
			if data.lost!="":
				# Dropped in the night, or chewed.
				thing("lost",Vector2(172,132),func():
					game.take(data.lost)
					drop("lost"),18)
			if game.did("wed"): sprite("dream/chair",Vector2(270,124))
			if game.did("ate"): sprite("furniture/rope",Vector2(120,140))
			if "home" in game.news: sprite("dream/cup",Vector2(166,108))
			if today("openchest"): sprite("home/mandoos_open",Vector2(218,96))
			if data.caught: sprite("dream/flowers",Vector2(168,112))
			if data.ending=="alone": seated("man_elder",Vector2(236,128),3) if data.nights==data.ended else sprite("dream/cup",Vector2(236,126))
		"dates_family":
			television(TV)
			things.clear()
			thing("tv",TV+Vector2(0,10),func():
				world.player.place(TV+Vector2(0,24))
				world.player.turn(Vector2.UP)
				game.sit()
				game.still = 2.0,26)
			if today("coffee"): sprite("dream/cup",Vector2(200,132))
		"dates":
			if today("hanging") or "washing" in data.seen: _line()
			if today("flowers"): sprite("dream/flowers",Vector2(118,104))
		"guest_sleep":
			if today("sleeper"): thing("sleeper",Vector2(150,110),func(): game.sfx("creak",-12),18)
		"merchant_majlis":
			if today("guests"):
				for i in 5: sprite("dream/cup",Vector2(130+i*24,130))
		"village": _village(data)

func _line() -> void:
	for i in clampi(int(game.save.data.visits.get("washing",1))+1,2,4):
		sprite("dream/washing_"+["a","b","c"][i%3],Vector2(142+i*26,151))

func _village(data: Dictionary) -> void:
	sprite("investigation/mooring_post",Vector2(739,459))
	if data.nights>=2 and not game.has("shell"):
		thing("shell",Vector2(694,618),func():
			game.take("shell")
			drop("shell"),22)
	if game.ready_to_end(): man = person("man_elder",Vector2(682,610),3)
	elif data.nights>=1 and (data.nights<4 or randf()<.35):
		# Far off, and gone before you are near enough to be sure.
		man = person("man_elder",[Vector2(700,622),Vector2(560,250),Vector2(300,600),Vector2(690,240)][data.nights%4],3)
	_neighbours(data)
	if today("tall"): tall = sprite("dream/goat",Vector2(560,330),4,1,Vector2i(3,0))
	if today("chairs"):
		for i in 7: sprite("dream/chair",Vector2(560+i*17,585))
	if today("tvbeach"): television(Vector2(690,590))
	if today("tracks"):
		for i in 5: sprite("dream/bush",Vector2(480+i*20,240))
	if today("firepit"): sprite("dream/stones",Vector2(540,600))
	if today("longlegs"): beast = sprite("investigation/noon_donkey_1",Vector2(420,250))
	if today("second"): double_you = Vector2(418,300)
	if data.ending=="stay":
		# They are all up here, now that you are not.
		var arts := ["man_white","woman_blue","man_sand","boy_cream","woman_olive","man_elder","girl_orange","man_olive"]
		for i in 20:
			var at := Vector2(300+i*61%380,220+i*97%400)
			if world.read_zone("village").solids.any(func(s): return Rect2(s[0],s[1],s[2],s[3]).grow(6).has_point(at)): continue
			person(arts[i%8],at,3)

var tall: Sprite2D
var folks: Array = []
const SPOTS := [Vector2(372,232),Vector2(560,470),Vector2(470,250),Vector2(600,560),Vector2(290,470),Vector2(480,400),Vector2(640,430),Vector2(400,480),Vector2(330,330),Vector2(540,250),Vector2(620,330),Vector2(440,560)]

## Whoever you brought back is about, doing nothing in particular. If you pulled the rope, they know.
func _neighbours(data: Dictionary) -> void:
	var walls: Array = world.read_zone("village").solids
	for i in data.home.size():
		var at: Vector2 = SPOTS[game.SOULS.keys().find(data.home[i])]
		for step in 40:
			var there := at+Vector2.from_angle(step*2.4)*step*3
			if walls.any(func(s): return Rect2(s[0],s[1],s[2],s[3]).grow(9).has_point(there)): continue
			at = there.round()
			break
		var one := person(game.SOULS[data.home[i]][0],at,(i+data.nights)%4)
		folks.append(one)
		thing("folk%d" % i,at,func(): game.sfx("frag_%d" % (i%5),-9),24)

func tick(delta: float) -> void:
	var at := me()
	for one: Sprite2D in folks:
		if at.distance_to(one.position)<46: one.frame_coords.y = way_to(one.position,at) if not game.did("pulled") else way_to(at,one.position)
	if is_instance_valid(tall):
		if seen(tall.position-Vector2(0,60),30): hush = maxf(hush,.8)
		look.y = move_toward(look.y,-112.0*smoothstep(240,130,at.distance_to(tall.position)),delta*60)
		tall.flip_h = at.x<tall.position.x
		if at.distance_to(tall.position)<84: tall.queue_free()
	elif look.y<0: look.y = move_toward(look.y,0,delta*60)
	if world.zone_id=="dates_family":
		game.sound.static_level = clampf(1.0-at.distance_to(TV)/140.0,.1,1)
	if is_instance_valid(woman):
		hush = 1
		# If you never turn round, she never leaves.
		var facing: float = world.player.facing.dot(woman.position-at)
		if facing>4: _noticed = true
		elif facing<-4 and _noticed:
			woman.queue_free()
			game.sfx("her",-14)
	if is_instance_valid(beast):
		# It is hot, and you were told to stay in.
		beast.flip_h = at.x>beast.position.x
		if at.distance_to(beast.position)<150: hush = maxf(hush,.8)
		if at.distance_to(beast.position)<62 or not seen(beast.position,60) and t>8:
			beast.queue_free()
			game.sfx("heart",-10,.8)
	if double_you!=Vector2.INF: _yourself(delta,at)
	if today("head"): _head_down = move_toward(_head_down,1.0 if at.x>650 and at.y>560 else 0.0,delta*.6)
	if not is_instance_valid(man) or ending: return
	var gap: float = at.distance_to(man.position)
	if game.ready_to_end():
		hush = maxf(hush,clampf(1-gap/220,0,1))
		if gap<40:
			ending = true
			game.walk_in(man)
	elif gap<110:
		man.modulate.a -= delta*.5
		if man.modulate.a<=0: man.queue_free()

func _yourself(delta: float, at: Vector2) -> void:
	if not _running and seen(double_you,-10) and at.distance_to(double_you)<120:
		_running = true
		game.sfx("sand",-14,1.3)
	if _running:
		double_you.y -= 90*delta
		if not seen(double_you,20): double_you = Vector2.INF

func _news(on: Node2D) -> void:
	# What you brought up tonight still shines a little.
	for i in game.save.data.items.size():
		if game.save.data.items[i] in game.news: halo(on,Vector2(112+i*13,66),16+sin(t*2)*3,Color(1,.9,.6,.8))
	if "home" in game.news: halo(on,Vector2(166,104),14+sin(t*2)*2,Color(1,.9,.6,.6))
	if game.save.data.lost!="":
		game.hud.box_on(on,game.save.data.lost,Vector2(172,130))
		halo(on,Vector2(172,130),15,Color(1,.95,.8,.3+.2*sin(t*3)))
	# Somebody is asleep in the other bed, until you go and look.
	_shape = move_toward(_shape,0.0 if me().distance_to(Vector2(235,104))<44 else 1.0,.02 if me().distance_to(Vector2(235,104))<44 else .0)
	if (game.save.data.nights==0 or game.save.data.nights%5==3) and _shape>0:
		var h := roundf((7+sin(t*1.4)*1.6)*_shape)
		box(217,109-h,36,h,Color("a88a50"),on)
		box(219,108-h,32,2,Color("c7a766"),on)
		box(217,109,36,1,Color("7d6338"),on)
var _shape := 1.0

## The old man, and over him a picture of the kind of thing that has not happened yet.
func _wish(on: Node2D, at: Vector2, a: float) -> void:
	var ink := Color(1,.95,.85,a)
	on.draw_circle(at,10,Color(0,0,0,.4*a))
	match game.missing():
		"home":
			box(at.x-2,at.y-6,5,4,ink,on)
			box(at.x-4,at.y-1,9,7,ink,on)
		"sat":
			box(at.x-1,at.y-2,2,8,ink,on)
			for i in 5: box(at.x-6+i*3,at.y-5+absi(i-2),2,3,Color(.6,.85,.5,a),on)
		"stairs":
			for i in 4: box(at.x-6+i*3,at.y+4-i*3,3,2+i*3,ink,on)
		"flat":
			on.draw_rect(Rect2(at.x-6,at.y-5,12,10),ink,false,1)
			for i in 8: box(at.x-4+i*5%8,at.y-3+i*3%6,1,1,ink,on)
		"items":
			for i in 3: box(at.x-6+i*5,at.y-2,3,5,ink if i<2 else Color(1,1,1,.25*a),on)

func paint() -> void:
	var data: Dictionary = game.save.data
	var seen_places: Array = data.seen
	match world.zone_id:
		"dates_sleep":
			# One small thing on the sill for each thing carried up.
			for i in data.items.size():
				var c := Vector2(112+i*13,68)
				box(c.x-4,c.y+4,9,2,"6a4a34")
				box(c.x-2,c.y-2,5,6,SILL[data.items[i]])
				box(c.x-1,c.y-3,3,1,SILL[data.items[i]])
			if prints_home:
				for i in 7: box(184-i*6+(i%2)*4,160-i*7,3,5,Color(.16,.24,.3,.55))
			if "white" in seen_places: draw_texture(tex("dream/chair"),Vector2(262,140))
			if "boat" in seen_places: draw_texture(tex("furniture/rope"),Vector2(224,146))
			# At dusk the mat is the only warm thing in the room.
			if game.hour>.6 and not game.double:
				for i in 3: draw_circle(game.MAT-Vector2(0,8),16+i*9,Color(1,.85,.55,.06*smoothstep(.6,.9,game.hour)))
		"dates":
			if today("jars"):
				for i in 9: draw_texture(tex("furniture/jar_sand"),Vector2(150+i%5*13,150+i/5*13))
			if "desert" in seen_places:
				for i in 90: box(196+i*37%58,160+i*13%26,2,1,"e8cf9c")
			if today("hanging") or "washing" in seen_places: box(118,127,124,1,"6a4a34")
		"guest_sleep":
			if today("sleeper"): draw_texture_rect_region(tex("dream/child_rest"),Rect2(134,92,32,24),Rect2(64,0,32,24))
		"village":
			if today("tracks"):
				for i in 26: box(690-i*9,612-i*13+sin(i)*4,3,3,Color(.35,.25,.2,.5))
			if today("gathered"):
				for i in 24:
					var a := i*TAU/24
					box(500+cos(a)*26,250+sin(a)*15,3,2,"e8b9a0")
			if "noon" in seen_places:
				for i in 12: box(300-i*13,448+i*6+(i%2)*3,3,2,"6a4a34")
			if today("firepit"):
				for i in 5: box(536+i*2,592-absf(sin(t*6+i))*7,2,7,"e8803c" if i%2 else "f4c45a")
			if double_you!=Vector2.INF and seen(double_you): draw_texture_rect_region(tex("sprites/child"),Rect2(double_you.x-8,double_you.y-24,16,24),Rect2(([1,2,3,2][int(t*12)%4] if _running else 0)*16,72,16,24))
			if today("head") and _head_down<1:
				var p := Vector2(790,560+_head_down*14)
				draw_circle(p,9*(1-_head_down),Color("12303a"))
				box(p.x-9,p.y+4,18,8,"3c7f84")
			if game.has("shell") or data.nights<2: return
			box(691,616,7,4,"e8b9a0")
			box(693,615,3,1,"fff3d8")

func glow(on: Node2D) -> void:
	if world.zone_id=="dates_sleep": _news(on)
	if world.zone_id!="village": return
	if is_instance_valid(man) and not game.ready_to_end(): _wish(on,man.position-Vector2(0,34),man.modulate.a)
	if today("dhowlight"):
		for i in 4: on.draw_circle(Vector2(742,486),5+i*9+sin(t*4+i),Color(1,.75,.4,.1))
	# When it gets dark there is one lit door, and it is yours.
	var late := smoothstep(.62,.95,game.hour)
	if late>0:
		for i in 14: box(328,190+i,14,1,Color(1,.84,.52,.8*late),on)
		for i in 5: on.draw_circle(Vector2(335,206),10+i*9,Color(1,.8,.45,.06*late))
		var edge := Vector2(335,206).clamp(view().position+Vector2(3,3),view().end-Vector2(3,3))
		if edge!=Vector2(335,206):
			for i in 4: on.draw_circle(edge,6+i*9,Color(1,.8,.45,.09*late))
	if game.ready_to_end():
		for i in 24: box(336+i*15,214+i*17,2,3,Color(.3,.2,.2,.5),on)

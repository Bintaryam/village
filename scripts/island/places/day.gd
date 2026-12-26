extends "res://scripts/island/place.gd"
## The island by day. Nobody is here. But it is never quite as you left it.
const TV := Vector2(192,92)
const SILL := {"lamp":"e2bd68","wet":"5f8a92","small":"c9a57a","cloth":"f4efe3","static":"9aa0a6","donkey":"8a7a6a","shadow":"2c2630","perfume":"d9788c","cup":"f3ead6","shell":"e8b9a0","pearl":"ffffff"}
## What can be different today, and where. Two of these a day, from the second day on.
const TODAY := {"chairs":"village","tvbeach":"village","second":"village","dhowlight":"village","gathered":"village","hanging":"dates","coffee":"dates_family","longlegs":"village","flowers":"dates","head":"village","tracks":"village","openchest":"dates_sleep","sleeper":"guest_sleep","guests":"merchant_majlis","jars":"dates","firepit":"village"}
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
		sprite("dream/kandura_"+["a","b","c"][i%3],Vector2(136+i*30,166))

func _village(data: Dictionary) -> void:
	sprite("investigation/mooring_post",Vector2(739,459))
	thing("rail",Vector2(734,466),func(): 
		world.player.turn(Vector2.RIGHT)
		game.sit(),20)
	if data.nights>=2 and not game.has("shell"):
		thing("shell",Vector2(694,618),func():
			game.take("shell")
			drop("shell"),22)
	if game.ready_to_end(): man = person("man_elder",Vector2(682,610),3)
	elif data.nights>=1 and (data.nights<4 or randf()<.35):
		# Far off, and gone before you are near enough to be sure.
		man = person("man_elder",[Vector2(700,622),Vector2(560,250),Vector2(300,600),Vector2(690,240)][data.nights%4],3)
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

func tick(delta: float) -> void:
	var at := me()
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
			if today("hanging") or "washing" in seen_places: box(118,126,140,1,"6a4a34")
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
	if world.zone_id!="village": return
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

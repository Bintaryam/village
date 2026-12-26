extends "res://scripts/island/place.gd"
## The island by day. Nobody is here. What was carried up from below is the only thing that changes.
const TV := Vector2(192,82)
var men: Array = []
var woman: Sprite2D
var prints_home := false
var ending := false

static func prepare(data: Dictionary) -> Dictionary:
	return data

func furnish() -> void:
	var data: Dictionary = game.save.data
	match world.zone_id:
		"dates_sleep":
			thing("mat",game.MAT,_mat,22)
			if game.roll("prints"): prints_home = true
			if game.roll("guest"):
				woman = person("woman_red",Vector2(236,104),0)
				woman.self_modulate = Color(1.15,.82,.9)
		"village":
			sprite("investigation/mooring_post",Vector2(739,459))
			if data.nights>=2 and not game.has("shell"):
				thing("shell",Vector2(694,618),func(): game.take("shell"),22)
			if game.ready_to_end():
				men = [person("man_elder",Vector2(704,602),1),person("hamad",Vector2(712,624),1)]
			elif data.nights>=2 and randf()<.35:
				# Far off, and gone before you are near enough to be sure.
				men = [person("man_elder",Vector2(712,590),1),person("hamad",Vector2(718,602),1)]

func _mat() -> void:
	if game.double: game.second_waking()
	else: game.sleep()

func tick(_delta: float) -> void:
	var at := me()
	if world.zone_id=="dates_family":
		game.sound.static_level = clampf(1.0-at.distance_to(TV)/140.0,.1,1)
	if is_instance_valid(woman) and world.player.facing.dot(woman.position-at)<-4:
		woman.queue_free()
		game.sfx("bubbles",-16)
	if men.is_empty() or ending: return
	var gap: float = at.distance_to(men[0].position)
	if game.ready_to_end():
		if gap<44:
			ending = true
			game.walk_in(men)
	elif gap<130:
		for one: Sprite2D in men: one.queue_free()
		men = []

func paint() -> void:
	var data: Dictionary = game.save.data
	var seen_places: Array = data.seen
	match world.zone_id:
		"dates_sleep":
			# One small thing on the sill for each thing carried up.
			for i in data.items.size():
				var c := Vector2(122+i*15,66)
				box(c.x-5,c.y+5,11,2,"6a4a34")
				game.hud.canvas.queue_redraw()
				_small(data.items[i],c)
			if prints_home:
				for i in 7: box(184-i*6+(i%2)*4,160-i*7,3,5,Color(.16,.24,.3,.55))
			if "white" in seen_places:
				box(262,70,10,2,"6a4a34")
				box(261,72,12,22,"f4efe3")
		"dates_family": _tv()
		"dates":
			if "washing" in seen_places:
				box(120,132,96,1,"6a4a34")
				for i in mini(int(data.visits.get("washing",1)),5):
					box(126+i*18+roundf(sin(t*1.4+i)),133,11,17,"f4efe3")
			if "desert" in seen_places:
				for i in 60: box(196+i*37%48,166+i*13%18,2,1,"e8cf9c")
		"village":
			if "noon" in seen_places:
				for i in 12: box(300-i*13,448+i*6+(i%2)*3,3,2,"6a4a34")
			if game.has("shell") or data.nights<2: return
			box(691,616,7,4,"e8b9a0")
			box(693,615,3,1,"fff3d8")
		"guest_majlis","merchant_majlis","pearl_majlis":
			if "majlis" in seen_places: box(246,120,22,12,"8d3b35")

func _small(id: String, c: Vector2) -> void:
	var colour: String = {"lamp":"e2bd68","wet":"5f8a92","small":"c9a57a","cloth":"f4efe3","static":"9aa0a6","donkey":"8a7a6a","shadow":"2c2630","perfume":"d9788c","cup":"f3ead6","shell":"e8b9a0"}[id]
	box(c.x-3,c.y-2,7,7,colour)
	box(c.x-2,c.y-3,5,1,colour)

## An old set, and the only thing on the island that was not made by hand.
func _tv() -> void:
	var p := TV-Vector2(22,34)
	box(p.x-2,p.y+34,50,4,Color(0,0,0,.25))
	box(p.x,p.y,46,32,"5b3d2b")
	box(p.x+2,p.y+2,42,28,"3a261c")
	box(p.x+38,p.y+6,4,4,"c9a57a")
	box(p.x+38,p.y+14,4,4,"c9a57a")
	box(p.x+10,p.y-7,1,7,"b8bcc0")
	box(p.x+30,p.y-9,1,9,"b8bcc0")
	screen(self,Rect2(p.x+4,p.y+4,32,24),game.save.data.tv or game.forced=="tv")

static func screen(on: Node2D, r: Rect2, you: bool) -> void:
	if you:
		# The room you are standing in, from behind you.
		on.draw_rect(r,Color("4a4f58"))
		on.draw_rect(Rect2(r.position.x,r.position.y+14,32,10),Color("6a6f78"))
		on.draw_rect(Rect2(r.position.x+11,r.position.y+3,10,7),Color("b8bcc4"))
		on.draw_rect(Rect2(r.position.x+14,r.position.y+12,5,9),Color("f0f2f4"))
		on.draw_rect(Rect2(r.position.x+14,r.position.y+9,5,4),Color("e4e6ea"))
		return
	on.draw_rect(r,Color("707478"))
	var rng := RandomNumberGenerator.new()
	rng.seed = Time.get_ticks_msec()/60
	for i in 150:
		var shade := rng.randf()
		on.draw_rect(Rect2(r.position.x+rng.randi_range(0,int(r.size.x)-2),r.position.y+rng.randi_range(0,int(r.size.y)-1),2,1),Color(shade,shade,shade))

func glow(on: Node2D) -> void:
	if world.zone_id=="dates_family":
		for i in 4: on.draw_circle(TV-Vector2(0,18),16+i*13+sin(t*13+i)*1.5,Color(.7,.8,1,.035))

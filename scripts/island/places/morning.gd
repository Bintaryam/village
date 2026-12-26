extends "res://scripts/island/place.gd"
## The village, one morning, with everybody in it. Go in.
const HOME := Vector2(335,213)
var folks: Array = []

func _init() -> void:
	size = Vector2(896,656)
	arrive = Vector2(650,618)
	tone = Color("fff1d6")

func zone_data(id: String) -> Dictionary:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones/village.json"))
	data.id = "dream_"+id
	data.kind = "dream"
	data.doors = []
	return data

func furnish() -> void:
	var walls: Array = world.read_zone("village").solids
	var arts := ["man_white","woman_blue","boy_cream","man_sand","woman_green","girl_orange","man_olive","woman_olive","girl_purple","man_elder","woman_black","boy_green"]
	for i in 90:
		var at := Vector2(60+i*173%620,150+i*109%480)
		if walls.any(func(s): return Rect2(s[0],s[1],s[2],s[3]).grow(9).has_point(at)): continue
		if folks.any(func(one): return one[0].position.distance_to(at)<34) or at.distance_to(HOME)<30: continue
		folks.append([person(arts[i%arts.size()],at,i%4),at,i])
	var gulls: Node2D = preload("res://scripts/world/gulls.gd").new()
	gulls.world = world
	world.zone.add_child(gulls)
	thing("home",HOME,func(): game.come_home(),18)

func secrets() -> Array: return [HOME]

func tick(_delta: float) -> void:
	for one: Array in folks:
		var who: Sprite2D = one[0]
		if me().distance_to(who.position)<44:
			who.frame_coords = Vector2i(0,way_to(who.position,me()))
			continue
		# Everybody has somewhere to be, and is nearly there.
		var far := sin(t*.5+one[2])*9
		var right := cos(t*.5+one[2])>0
		who.position.x = one[1].x+roundf(far)
		who.frame_coords = Vector2i([1,2,3,2][int(t*5+one[2])%4],2 if right else 1)

func glow(on: Node2D) -> void:
	halo(on,HOME-Vector2(0,16),40+sin(t*2)*2,Color(1,.85,.5,.45))

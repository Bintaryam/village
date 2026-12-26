extends "res://scripts/island/place.gd"
## 8. Up, a long way, to the top of the water.
const TOP := Vector2(192,168)

func _init() -> void:
	size = Vector2(384,1400)
	arrive = Vector2(192,1340)
	solids = [[0,0,384,150],[0,1370,384,30],[0,0,96,1400],[288,0,96,1400]]
	tone = Color("a9b6e0")

func furnish() -> void:
	thing("edge",TOP,_surface,34)

func secrets() -> Array: return [TOP]

func _surface() -> void:
	game.save.data.stairs = true
	game.save.write()
	game.mode = "busy"
	game.sfx("heart",-4)
	await get_tree().create_timer(3.0).timeout
	game.mode = "play"
	game.wake()

func tick(_delta: float) -> void:
	if me().y<TOP.y+8 and game.still>1.0: _surface()

func paint() -> void:
	var v := view()
	for row in 29:
		var y := floorf(v.position.y/8)*8+row*8
		box(0,y,384,8,Color("7f9fd0").lerp(Color("0b1626"),clampf(y/1400,0,1)) if y>=152 else Color("0c1230"))
	for i in range(int(v.position.y/14),int(v.position.y/14)+17):
		var y := i*14
		if y<154: continue
		box(96,y,192,12,Color("c9a57a").darkened(clampf(y/1900.0,0,.7)))
		box(96,y+10,192,3,Color("7a5a44").darkened(clampf(y/1900.0,0,.7)))
	if v.position.y<150:
		# The room you are lying in, seen through the water from underneath.
		box(120,70,144,80,Color("6a5a62"))
		box(128,78,128,64,Color("8c6a55"))
		box(166,94,52,30,Color("c9a57a"))
		box(176,102,30,11,Color("f4efe3"))
		box(170,103,8,8,Color("a86f52"))
		for i in 12: box(100+i*16+sin(t+i)*4,134+i%3*5,22,1,Color(.8,1,1,.4))

func over(on: Node2D) -> void:
	dark(on,[[me()-Vector2(0,8),130.0 if game.holding("lamp") else 76.0],[Vector2(192,112),86.0]],.7)

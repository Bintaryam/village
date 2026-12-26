extends "res://scripts/island/places/sea.gd"
## The village below, where nobody has gone anywhere.
const SEAT := Vector2(690,613)
var folk: Array = []
var chosen := false

func _init() -> void:
	super()
	arrive = Vector2(626,613)
	tone = Color("e8d4c0")

func furnish() -> void:
	doors = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones/village.json")).doors
	var arts := ["man_white","woman_red","man_elder","woman_blue","boy_cream","man_sand","woman_olive","girl_orange","man_olive","woman_green","girl_purple","man_white"]
	for i in 46:
		var a := i*TAU/23
		var ring := 1.0 if i<23 else 1.6
		var at := Vector2(674,596)+Vector2(cos(a)*62*ring,sin(a)*44*ring)
		if at.distance_to(SEAT)<22 or (at.x<650 and absf(at.y-613)<16) or at.x>748: continue
		folk.append(person(arts[i%arts.size()],at,way_to(at,SEAT)))
	person("man_elder",SEAT+Vector2(0,-17),0)
	person("hamad",SEAT+Vector2(0,19),3)
	thing("seat",SEAT,func():
		if chosen: return
		chosen = true
		world.player.turn(Vector2.LEFT)
		game.finish("stay"),18)

func secrets() -> Array: return []

func tick(_delta: float) -> void:
	for one: Sprite2D in folk:
		if me().distance_to(one.position)<60: one.frame_coords.y = way_to(one.position,me())
	# Or you can walk back the way you came, and go up.
	if me().x<530 and not chosen:
		chosen = true
		game.finish("alone")

func paint() -> void:
	box(SEAT.x-13,SEAT.y-4,26,12,"8d3b35")
	box(SEAT.x-11,SEAT.y-2,22,2,"c59d58")
	for i in 30: box(700+i*41%190,(i*67+int(t*3))%640,6+i%9,1,Color(1,1,.9,.14))

func glow(on: Node2D) -> void:
	super(on)
	for i in 5: on.draw_circle(SEAT,20+i*22+sin(t*2+i)*2,Color(1,.75,.4,.05))

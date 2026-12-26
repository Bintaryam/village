extends "res://scripts/island/places/sea.gd"
## The village below, where nobody has gone anywhere.
const SEAT := Vector2(690,613)
var all: Array = []
var him: Sprite2D
var chosen := false

func _init() -> void:
	super()
	arrive = Vector2(560,613)
	tone = Color("f0dcc4")

func furnish() -> void:
	doors = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones/village.json")).doors
	gates = GATES.duplicate()
	_coral()
	var arts := ["man_white","woman_red","man_elder","woman_blue","boy_cream","man_sand","woman_olive","girl_orange","man_olive","woman_green","girl_purple","man_white"]
	var sits := ["man_white","woman_blue","boy_cream","man_sand","woman_red"]
	for i in 54:
		var a := i*TAU/18
		var ring: float = [1.0,1.45,1.95][i/18]
		var at := (Vector2(682,600)+Vector2(cos(a+i/18*.17)*56*ring,sin(a+i/18*.17)*38*ring)).round()
		if at.distance_to(SEAT)<30 or (at.x<684 and absf(at.y-613)<15) or at.x>764 or at.y>650: continue
		all.append([seated(sits[i%5],at,way_to(at,SEAT)),true] if i<18 else [person(arts[i%arts.size()],at,way_to(at,SEAT)),false])
	# Others, about the village, doing what they always did.
	for one in [["woman_blue",470,380],["man_sand",560,430],["boy_cream",500,350],["girl_orange",516,356],["man_white",350,390],["woman_green",620,480],["man_olive",420,520],["man_elder",600,560]]: all.append([person(one[0],Vector2(one[1],one[2]),0),false])
	for i in 3: sprite("investigation/noon_donkey_%d" % i,Vector2(600+i*26,650-i*3))
	him = seated("man_elder",SEAT+Vector2(0,-19),0)
	thing("seat",SEAT,func():
		if chosen: return
		chosen = true
		world.player.place(SEAT+Vector2(0,2))
		world.player.turn(Vector2.DOWN)
		drop("seat")
		game.finish("stay")
		_change(),18)

## The one in your place, and the one who was waiting, were never two people.
func _change() -> void:
	await get_tree().create_timer(6.0).timeout
	if not is_instance_valid(game._rest_sprite): return
	game.sfx("frag_4",-6)
	game._rest_sprite.texture = tex("dream/seated_man_elder")
	him.texture = tex("dream/child_rest")
	him.hframes = 6
	him.frame = 0

func secrets() -> Array: return []
func landing(_from: String) -> Vector2: return Vector2.INF

func tick(_delta: float) -> void:
	for pair: Array in all:
		var one: Sprite2D = pair[0]
		if me().distance_to(one.position)<70 or chosen:
			var row := way_to(one.position,me())
			if pair[1]: one.frame_coords.x = row
			else: one.frame_coords.y = row
	# Or you can turn round and go up.
	if me().x<440 and not chosen:
		chosen = true
		game.finish("alone")

func paint() -> void:
	draw_texture(tex("dream/cushion"),SEAT-Vector2(14,10))
	for i in 30: box(700+i*41%190,(i*67+int(t*3))%640,6+i%9,1,Color(1,1,.9,.14))
	# The way up, behind you, no colour at all.
	for i in 12: box(424-i,380+i*24,10,20,Color(1,1,1,.04))

func glow(on: Node2D) -> void:
	super(on)
	for i in 5: on.draw_circle(SEAT,20+i*24+sin(t*2+i)*2,Color(1,.75,.4,.05))
	for i in 9:
		var p := Vector2(630+i*17,560+i*37%80)
		box(p.x,p.y,3,4,Color(1,.85,.5,.8),on)
		on.draw_circle(p,8+sin(t*3+i),Color(1,.8,.45,.1))

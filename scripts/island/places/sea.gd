extends "res://scripts/island/place.gd"
## 1. Our village, a long way under. Every lamp is lit and nobody is home.
const GATES := {"dates_gate":"majlis","guest_gate":"white","merchant_gate":"desert","pearl_gate":"washing","fisher_gate":"sky"}
var doors: Array = []
var _armed := false

func _init() -> void:
	size = Vector2(896,656)
	arrive = Vector2(440,392)
	tone = Color("5f8fcc")

func zone_data(id: String) -> Dictionary:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones/village.json"))
	data.id = "dream_"+id
	data.kind = "dream"
	data.doors = []
	data.props = data.props.filter(func(p):
		var file: String = str(p.texture).get_file()
		return not file.begins_with("surf") and not file.begins_with("dhow") and not file.begins_with("launch") and not file in ["donkey.png","falcon.png"])
	return data

func furnish() -> void:
	doors = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones/village.json")).doors
	_armed = false
	for i in 6:
		var pen: Vector2 = [Vector2(188,352),Vector2(214,351),Vector2(244,351),Vector2(186,379),Vector2(216,379),Vector2(244,378)][i]
		sprite("investigation/donkey_%d" % (i%3),pen-Vector2(0,5+i%3*3))
	thing("noon",Vector2(204,404),func(): game.pass_to("noon"),28)
	thing("tower",Vector2(604,632),_tower,24)
	thing("static_wall",Vector2(339,548),_wall,22)
	if not game.has("lamp"):
		thing("lamp",Vector2(716,466),func():
			game.take("lamp")
			drop("lamp"),26)

func _tower() -> void:
	if game.holding("small"): game.pass_to("stairs")
	else: game.sfx("knock",-8)

func _wall() -> void:
	if game.holding("static"): game.pass_to("majlis")
	else: game.sfx("creak",-14)

func secrets() -> Array:
	var out := []
	if not game.has("lamp"): out.append(Vector2(716,466))
	if not game.has("wet"): out.append(Vector2(712,612))
	if not game.has("small"): out.append(Vector2(462,628))
	elif not game.save.data.stairs: out.append(Vector2(604,632))
	return out

func tick(_delta: float) -> void:
	var at := me()
	var inside := ""
	for door: Dictionary in doors:
		var r := Rect2(door.rect[0],door.rect[1],door.rect[2],door.rect[3]).grow(5)
		if GATES.has(door.id) and r.has_point(at): inside = GATES[door.id]
	# A door only takes you once you have been clear of every door.
	if inside=="": _armed = true
	elif _armed:
		_armed = false
		game.pass_to(inside)
	if not game.has("wet") and Rect2(680,590,70,56).has_point(at) and game.still>2.5:
		game.take("wet")

func paint() -> void:
	for i in 30:
		var x := 700+i*41%190
		var y := (i*67+int(t*3))%640
		box(x,y,6+i%9,1,Color(.8,1,1,.14))
	# The rope at the end of the dock goes up instead of down.
	for i in 40: box(738+sin(t*.7+i*.18)*(i*.2),462-i*7,1,7,"e3c591")
	box(600,604,7,9,"17222c")
	box(599,603,9,1,"d9b98a")

func over(on: Node2D) -> void:
	var v := view()
	for i in 7:
		var x := v.position.x+fposmod(i*71+t*5-v.position.x*.3,460)-40
		on.draw_colored_polygon(PackedVector2Array([Vector2(x,v.position.y),Vector2(x+16,v.position.y),Vector2(x-34,v.end.y),Vector2(x-62,v.end.y)]),Color(.8,1,1,.05))
	for i in 4:
		var lane := Vector2(fposmod(i*233+t*(14+i*3),1000)-50,[330,212,455,560][i])
		for j in 7:
			var p := lane+Vector2(-j*9+j%2*4,j%3*5+sin(t*2+j)*2)
			box(p.x,p.y,4,2,"cfe6dc",on)
	# Now and then a boat goes over. It takes a long time.
	var pass_by := fmod(t+30,50.0)
	if pass_by<20:
		var p := Vector2(-260+pass_by*62,me().y-40+sin(pass_by*.3)*30)
		on.draw_set_transform(p,.12,Vector2(1,.42))
		for dx in [-90,0,90]: on.draw_circle(Vector2(dx,0),120 if dx==0 else 70,Color(0,.04,.08,.34))
		on.draw_set_transform(Vector2.ZERO)
	for i in 30:
		var p := v.position+Vector2(fposmod(i*47+sin(t*.4+i)*9-v.position.x*.2,384),fposmod(i*31-t*(4+i%4),216))
		box(roundf(p.x),roundf(p.y),1,1,Color(.85,1,1,.35),on)

func glow(on: Node2D) -> void:
	for door: Dictionary in doors:
		var p := Vector2(door.arrival[0],door.arrival[1]-20)
		for j in 9: box(p.x-8-j*1.4,p.y+2*j,16+j*2.8,2,Color(1,.82,.46,.36-j*.036),on)
		for j in 14: box(p.x-7,p.y-12+j,14,1,Color(1,.86,.54,.75),on)
	if not game.has("lamp"):
		for i in 4: on.draw_circle(Vector2(716,458),4+i*8+sin(t*5+i),Color(1,.8,.42,.13))
		box(713,458,6,4,"e2bd68",on)
		box(716,453,1,5,"fff6d0",on)

extends "res://scripts/island/place.gd"
## Our village, a long way under. A lamp burns lower once there is nothing left behind its door.
const GATES := {"dates_gate":"majlis","guest_gate":"white","merchant_gate":"desert","pearl_gate":"boat","fisher_gate":"sky","weaver_gate":"washing","clay_gate":"garden"}
var doors: Array = []
var gates: Dictionary = {}
var _armed := false
var _out := 0.0

func _init() -> void:
	size = Vector2(896,656)
	arrive = Vector2(456,380)
	tone = Color("6896cc")

func zone_data(id: String) -> Dictionary:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones/village.json"))
	data.id = "dream_"+id
	data.kind = "dream"
	data.doors = []
	data.props = data.props.filter(func(p):
		var file: String = str(p.texture).get_file()
		return not file.begins_with("surf") and not file.begins_with("dhow") and not file.begins_with("launch") and not file in ["donkey.png","falcon.png"])
	return data

func _coral() -> void:
	for spot in [[128,120,0],[150,300,1],[126,470,2],[160,600,0],[300,300,2],[405,230,1],[560,250,0],[690,300,2],[700,170,1],[520,590,2],[360,480,0],[640,590,1],[240,480,2],[130,560,1],[430,120,0],[600,110,2]]:
		sprite("deep/coral_%d" % spot[2],Vector2(spot[0],spot[1]))

func furnish() -> void:
	patient = [Vector2(712,626)]
	doors = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones/village.json")).doors
	gates = GATES.duplicate()
	_armed = false
	_coral()
	# After enough nights one lamp is lying.
	if nights()>=6 and randf()<.5:
		var ids := gates.keys()
		var a: String = ids[randi()%ids.size()]
		var b: String = ids[randi()%ids.size()]
		var keep: String = gates[a]
		gates[a] = gates[b]
		gates[b] = keep
	if game.some("lamps",9): _out = 14.0
	for door: Dictionary in doors:
		var p := Vector2(door.arrival[0],door.arrival[1]-18)
		lantern(p,func(on):
			var to: String = gates.get(door.id,"")
			doorway_light(on,p,Color(str(HUES[to])),14,14,(.5 if game.done(to) else 1.0)*(.05 if _out>0 else 1.0))
			if _out<=0: mark(on,to,p-Vector2(0,20)))
	for i in 6:
		var pen: Vector2 = [Vector2(188,352),Vector2(214,351),Vector2(244,351),Vector2(186,379),Vector2(216,379),Vector2(244,378)][i]
		sprite("investigation/noon_donkey_%d" % (i%3),pen-Vector2(0,5+i%3*3))
	thing("noon",Vector2(204,404),func(): game.pass_to("noon"),28)
	thing("tower",Vector2(606,622),_tower,36)
	thing("rope",Vector2(738,464),func(): game.pass_to("boat"),20)
	way("alley",Vector2(420,186))
	soul(Vector2(160,560))
	if not game.has("lamp"):
		thing("lamp",Vector2(700,466),func():
			game.take("lamp")
			drop("lamp"),20)

func landing(from: String) -> Vector2:
	for door: Dictionary in doors:
		if gates.get(door.id,"")==from: return Vector2(door.arrival[0],door.arrival[1]+4)
	if from=="noon": return Vector2(204,414)
	if from=="stairs": return Vector2(640,622)
	return super(from)

func _tower() -> void:
	if game.holding("small"): game.pass_to("stairs")
	else:
		game.sfx("knock",-8)
		game.hud.wants("small")

func secrets() -> Array:
	var out := []
	if not game.has("lamp"): out.append(Vector2(700,466))
	if not game.has("wet"): out.append(Vector2(712,626))
	if game.has("small") and not game.save.data.stairs: out.append(Vector2(636,622))
	return out

func tick(delta: float) -> void:
	_out = maxf(0,_out-delta)
	if _out>0: hush = 1
	var at := me()
	var inside := ""
	for door: Dictionary in doors:
		var r := Rect2(door.rect[0],door.rect[1],door.rect[2],door.rect[3]).grow(5)
		if gates.has(door.id) and r.has_point(at): inside = gates[door.id]
	# A door only takes you once you have been clear of every door.
	if inside=="": _armed = true
	elif _armed:
		_armed = false
		game.pass_to(inside)
	if not game.has("wet") and Rect2(660,596,96,56).has_point(at) and game.still>2.0:
		game.take("wet")

## Beside where you first arrive: something that opens for whoever stands still, and shuts for whoever does not.
const BLOOM := Vector2(480,362)
var _open := 0.0
func _bloom() -> void:
	_open = move_toward(_open,1.0 if game.still>.5 and me().distance_to(BLOOM)<70 else 0.0,get_process_delta_time()*(.6 if game.still>.5 else 1.6))
	if _open>=1 and _open!=_was: game.sfx("frag_1",-14,1.2)
	_was = _open
	var r := 3.0+_open*13
	for i in 11:
		var a := PI+i*PI/10
		var tip := BLOOM+Vector2(cos(a)*r+sin(t*1.5+i)*1.5,sin(a)*r-2)
		draw_line(BLOOM,tip,Color("c65a72").lerp(Color("ffb3a0"),_open),2)
		box(tip.x-1,tip.y-1,3,2,Color("ffe2c4") if _open>.6 else Color("d9788c"))
	if _open>.1: halo(self,BLOOM-Vector2(0,8),34*_open,Color(1,.8,.6,.5*_open))
	box(BLOOM.x-4,BLOOM.y-1,9,4,"6a3a4c")
var _was := 0.0

func paint() -> void:
	_bloom()
	for i in 30:
		var x := 700+i*41%190
		var y := (i*67+int(t*3))%640
		box(x,y,6+i%9,1,Color(.8,1,1,.14))
	for i in 8:
		draw_arc(Vector2(712,626),6+fmod(t*6+i*9,60),0,TAU,30,Color(.8,1,1,.1*(1-fmod(t*6+i*9,60)/60.0)),1)
	# The rope at the end of the dock goes up instead of down.
	for i in 60: box(738+sin(t*.7+i*.18)*(i*.2),462-i*7,1,7,"e3c591")
	box(600,604,7,9,"17222c")
	box(599,603,9,1,"d9b98a")

func over(on: Node2D) -> void:
	var v := view()
	for i in 7:
		var x := v.position.x+fposmod(i*71+t*5-v.position.x*.3,460)-40
		on.draw_colored_polygon(PackedVector2Array([Vector2(x,v.position.y),Vector2(x+16,v.position.y),Vector2(x-34,v.end.y),Vector2(x-62,v.end.y)]),Color(.8,1,1,.05))
	if _out<=0:
		for i in 6:
			var lane := Vector2(fposmod(i*233+t*(14+i*3),1000)-50,[330,212,455,560,130,390][i])
			for j in 7:
				var p := lane+Vector2(-j*13+j%2*5,j%3*8+sin(t*2+j)*2)
				# They go round a child who is carrying water.
				if p.distance_to(me())<40: p += (p-me()).normalized()*(40-p.distance_to(me()))
				on.draw_texture_rect(tex("deep/fish_%d" % (i%3)),Rect2(p.round(),Vector2(-12,7)),false,Color(1,1,1,.85))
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
	if _out>0: dark(on,[[me()-Vector2(0,8),34.0 if not game.holding("lamp") else 90.0]],.8*minf(1,_out/2))

func glow(on: Node2D) -> void:
	if not game.has("lamp"):
		halo(on,Vector2(700,458),34+sin(t*5),Color(1,.8,.42,.6))
		box(697,458,6,4,"e2bd68",on)
		box(700,453,1,5,"fff6d0",on)

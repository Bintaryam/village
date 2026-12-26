extends "res://scripts/island/place.gd"
## 4. A fire somebody has only just left. One more cup every time.
const FIRE := Vector2(480,300)
const SEAT := Vector2(480,360)
const FLOWERS := Vector2(690,430)
var gap := 130.0
var company := 0.0
var taken := false
var bloom := false
var _y := 0.0

func _init() -> void:
	size = Vector2(960,640)
	arrive = Vector2(480,500)
	tone = Color("c3b6d8")

func furnish() -> void:
	gap = 130.0
	_y = arrive.y
	taken = game.roll("cushions")
	bloom = int(game.save.data.visits.get("desert",0))>=1 and not game.has("perfume")
	if not game.has("cup"):
		thing("cup",FIRE+Vector2(34,8),func():
			game.take("cup")
			drop("cup"),22)
	if bloom:
		thing("flowers",FLOWERS,func():
			game.take("perfume")
			bloom = false
			drop("flowers"),26)

func secrets() -> Array:
	var out := []
	if not game.has("cup"): out.append(FIRE+Vector2(34,8))
	if bloom: out.append(FLOWERS)
	return out

func tick(delta: float) -> void:
	var at := me()
	# The door does not come nearer to anybody who walks towards it.
	if at.y>_y and at.y>FIRE.y+100: gap -= at.y-_y
	elif at.y<_y: gap = minf(130,gap+(_y-at.y))
	_y = at.y
	if gap<=4: game.pass_to("sea",Vector2(508,326))
	var sitting: bool = game.holding("cup") and at.distance_to(SEAT)<12 and game.still>1.5
	company = move_toward(company,1.0 if sitting else 0.0,delta*(.3 if sitting else 1.5))
	if company>.5 and t>0 and fmod(t,3.0)<delta: game.sfx("pour",-18)

func paint() -> void:
	var v := view()
	box(v.position.x,v.position.y,384,216,"6b5138")
	for i in 260: box(i*193%960,i*97%640,6+i%5,1,"7d6042")
	for i in 8:
		var angle := PI/2+i*TAU/8
		var c := FIRE+Vector2(cos(angle)*72,sin(angle)*56)
		box(c.x-13,c.y-4,26,12,"8d3b35")
		box(c.x-11,c.y-2,22,2,"c59d58")
		if i<mini(int(game.save.data.visits.get("desert",1)),8):
			box(c.x+10,c.y+9,5,4,"f3ead6")
			box(c.x+11,c.y+9,3,1,"5a3424")
			for j in 3: box(c.x+12+sin(t*2+j+i)*1.5,c.y+4-j*3,1,2,Color(1,1,1,.4-j*.12))
		var fill := 1.0 if taken and i!=0 else (company if i!=0 else 0.0)
		if fill>0:
			box(c.x-4,c.y-13,9,13,Color(.1,.07,.09,fill*.9))
			box(c.x-3,c.y-18,7,6,Color(.1,.07,.09,fill*.9))
	box(FIRE.x-10,FIRE.y+2,20,4,"4a3022")
	for i in 7:
		var h := 6+absf(sin(t*7+i*1.9))*11
		box(FIRE.x-9+i*3,FIRE.y+2-h,3,h,"e8803c" if i%2 else "f4c45a")
	if bloom:
		for i in 14:
			var p := FLOWERS+Vector2(i*17%31-15,i*11%19-9)
			box(p.x,p.y,1,5,"3d6a44")
			box(p.x-1,p.y-2,3,3,"e98aa0" if i%3 else "f6e0e4")

func over(on: Node2D) -> void:
	var lights := [[FIRE,96.0],[me()-Vector2(0,8),84.0 if game.holding("lamp") else 34.0]]
	dark(on,lights,.82)
	var v := view()
	for i in 40:
		var p := v.position+Vector2(i*97%384,i*41%90)
		box(p.x,p.y,1,1,Color(1,1,.9,.3+.3*sin(t+i)),on)

func glow(on: Node2D) -> void:
	for i in 4: on.draw_circle(FIRE,14+i*14+sin(t*6+i)*2,Color(1,.6,.25,.07))
	var door := Vector2(me().x,me().y-gap-70)
	box(door.x-9,door.y-30,18,30,Color(1,.84,.55,.85),on)
	box(door.x-11,door.y-33,22,3,"a9876a",on)

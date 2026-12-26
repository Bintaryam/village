extends "res://scripts/island/place.gd"
## 6. Washing, further than anybody could have hung it. Some of it is standing up.
const CLOTH := Vector2(1010,150)
const FEET := [210,388,520,774,902,1188,1330]
var feet: Array = []
var _saw: Array = []
var ready_to_take := 0.0

func _init() -> void:
	size = Vector2(1500,216)
	arrive = Vector2(40,160)
	solids = [[0,0,1500,112],[0,190,1500,26]]
	tone = Color("d8dde2")

func furnish() -> void:
	for x in FEET:
		feet.append(Vector2(x,116))
		_saw.append(false)
	thing("cloth",CLOTH,func():
		if ready_to_take>.9 and not game.has("cloth"): game.take("cloth"),28)

func secrets() -> Array:
	return [] if game.has("cloth") else [CLOTH]

func tick(delta: float) -> void:
	var at := me()
	if at.x<18 or at.x>1482: game.pass_to("sea",Vector2(643,384))
	for i in feet.size():
		var there := seen(feet[i],0)
		if there: _saw[i] = true
		elif _saw[i]:
			# Nearer, the next time.
			_saw[i] = false
			feet[i].x = move_toward(feet[i].x,at.x,44)
			game.sfx("creak",-18,1.4)
	var waiting: bool = at.distance_to(CLOTH)<50 and game.still>2.0
	ready_to_take = move_toward(ready_to_take,1.0 if waiting else (1.0 if ready_to_take>=1 else 0.0),delta*.7)

func paint() -> void:
	var v := view()
	box(v.position.x,0,384,216,"8fa6b4")
	box(v.position.x,112,384,104,"bcc3bd")
	for line in 3:
		var y := 30+line*24
		var pace := .55+line*.22
		var every := 42+line*12
		box(v.position.x,y,384,1,"6a5a48")
		var shift := v.position.x*(1-pace)
		for i in range(-1,12):
			var x := floorf((v.position.x-shift)/every+i)*every+shift
			var sway := sin(t*1.2+x*.05+line)*2.5
			var shade := .68+line*.15
			var colour := Color(shade,shade*.99,shade*.95)
			kandura(self,Vector2(x,y),30+line*9,7+line*2,sway,colour)
	for spot: Vector2 in feet:
		if not seen(spot,20): continue
		kandura(self,Vector2(spot.x,spot.y-30),28,7,0,Color("f6f2e8"))
		box(spot.x-5,spot.y-2,4,4,"a86f52")
		box(spot.x+3,spot.y-2,4,4,"a86f52")
	if not game.has("cloth"):
		kandura(self,CLOTH-Vector2(0,36),32,8,sin(t),Color("fffcf4"))

## A garment on a line: shoulders, sleeves hanging a little apart, a skirt that widens, the dark of the neck.
static func kandura(on: Node2D, at: Vector2, long: int, half: int, sway: float, colour: Color) -> void:
	var shade := colour.darkened(.14)
	for row in long:
		var x := roundf(at.x+sway*row/float(long))
		var wide := half+row*4/long
		on.draw_rect(Rect2(x-wide,at.y+row,wide*2,1),colour)
		on.draw_rect(Rect2(x+wide-2,at.y+row,2,1),shade)
		if row>0 and row<long/2:
			var arm := wide+1+row/5
			on.draw_rect(Rect2(x-arm-3,at.y+row,3,1),shade)
			on.draw_rect(Rect2(x+arm,at.y+row,3,1),shade)
		if row==1: on.draw_rect(Rect2(x-half,at.y+row,half*2,2),colour)
	on.draw_rect(Rect2(at.x-2,at.y,4,2),shade.darkened(.35))
	on.draw_rect(Rect2(at.x,at.y+2,1,long/4),shade)
	for peg in [-half,half-1]: on.draw_rect(Rect2(at.x+peg,at.y-2,2,3),Color("6a5a48"))

func glow(on: Node2D) -> void:
	if ready_to_take>0 and not game.has("cloth"):
		for i in 4: on.draw_circle(CLOTH-Vector2(0,18),8+i*9,Color(1,.96,.85,.09*ready_to_take))

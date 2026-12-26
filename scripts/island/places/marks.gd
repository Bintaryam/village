extends "res://scripts/island/place.gd"
## Inside the credits. They were people all along.
const COUNT := 11
var marks: Array = []
var going: Array = []
var open := 0.0

func _init() -> void:
	size = Vector2(760,560)
	arrive = Vector2(380,500)

func furnish() -> void:
	for i in COUNT:
		var a := PI+i*PI/(COUNT-1)
		marks.append(Vector2(380+cos(a)*(250-i%2*70),400+sin(a)*(250-i%3*50)).round())

func secrets() -> Array: return []

func tick(delta: float) -> void:
	hush = .4
	for i in range(marks.size()-1,-1,-1):
		if me().distance_to(marks[i])>22: continue
		game.sfx("frag_%d" % (going.size()%5),-9)
		going.append([marks[i],t,going.size()])
		marks.remove_at(i)
	if marks.is_empty(): open = move_toward(open,1,delta*.3)
	if open>=1 and me().distance_to(Vector2(380,150))<16: game.pass_to("morning")

func paint() -> void:
	draw_rect(view().grow(4),Color.BLACK)
	for i in 60: box(i*131%760,i*83%560,1,1,Color(1,.95,.85,.12+.1*sin(t+i)))
	var font: Font = game.hud.font
	for i in marks.size():
		var at: Vector2 = marks[i]
		if not seen(at,30): continue
		draw_set_transform(at-Vector2(9,2+roundf(sin(t*1.4+i)*1.5)),0,Vector2(2,2))
		draw_string(font,Vector2.ZERO,"?",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color(1,.95,.85,.9))
		draw_set_transform(Vector2.ZERO)
		box(at.x-6,at.y-1,13,2,Color(1,.95,.85,.14))
	var arts: Array = game.SOULS.values()
	for one: Array in going:
		var age: float = t-one[1]
		var at: Vector2 = one[0].lerp(Vector2(380+(one[2]-5)*18,176+absi(one[2]-5)*5),smoothstep(1.5,8,age))
		folk(self,arts[one[2]%arts.size()][0],at,3 if age>1.5 else 0,minf(1,age),false)
	if open>0:
		for i in 26: box(380-13,150-i,26,1,Color(1,.95,.8,open))
		draw_colored_polygon(PackedVector2Array([Vector2(367,150),Vector2(393,150),Vector2(470,330),Vector2(290,330)]),Color(1,.92,.72,.16*open))

func glow(on: Node2D) -> void:
	halo(on,me()-Vector2(0,8),46,Color(1,.95,.85,.13))
	if open>0: halo(on,Vector2(380,140),90,Color(1,.92,.7,.5*open))

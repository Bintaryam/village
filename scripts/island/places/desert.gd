extends "res://scripts/island/place.gd"
## A fire somebody has only just left, and a great deal of sand round it.
const SEATS := 8
const HULK := Vector2(1420,470)
const FLOWERS := Vector2(360,950)
var fire := Vector2(820,640)
var gap := 150.0
var company := 0.0
var taken := false
var bloom := false
var falcon := false
var _y := 0.0

func _init() -> void:
	size = Vector2(1760,1240)
	arrive = Vector2(820,900)
	tone = Color("b9b0dc")
	tile = "dream/dune"
	solids = [[1330,380,190,86]]

func seat() -> Vector2: return fire+Vector2(0,60)

func furnish() -> void:
	if game.some("fire",8): fire = Vector2(1080,860)
	gap = 150.0
	_y = arrive.y
	taken = game.roll("cushions")
	# Whoever does not know the falcon, grills it.
	falcon = game.some("falcon",7)
	if falcon:
		sprite("dream/spit",fire+Vector2(0,3))
		seated("man_olive",fire+Vector2(-40,6),2)
		thing("falcon",fire+Vector2(0,12),func():
			# You eat with them.
			drop("falcon")
			game.deed("ate")
			game.sfx("heart",-4)
			game.wake(),20)
	bloom = not game.has("perfume")
	if not game.has("cup"):
		thing("cup",fire+Vector2(36,10),func():
			game.take("cup")
			drop("cup"),22)
	if bloom:
		thing("flowers",FLOWERS,func():
			game.take("perfume")
			bloom = false
			drop("flowers"),26)
	# A boat, a very long way from the water.
	var hulk := sprite("environment/dhow_0",HULK)
	hulk.scale = Vector2(3,3)
	hulk.modulate = Color(.72,.66,.68)
	way("boat",Vector2(1420,474))
	way("majlis",Vector2(1600,1050),"static")
	soul(Vector2(1560,300))
	way("white",Vector2(170,190))
	way("garden",Vector2(560,250),"hidden")
	for spot in [[300,420],[610,1080],[1180,220],[980,1120],[1500,800],[160,760],[700,150],[1250,1000],[420,640]]: sprite("dream/bush",Vector2(spot[0],spot[1]))
	for spot in [[1040,330],[260,1090],[1640,250]]: sprite("dream/stones",Vector2(spot[0],spot[1]))
	# Roofs, nearly gone under.
	for house in [["weaver_exterior",460,820],["guest_exterior",1180,520],["clay_exterior",240,560]]:
		var one := sprite("architecture/"+house[0],Vector2(house[1],house[2]))
		one.region_enabled = true
		one.region_rect = Rect2(0,0,one.texture.get_width(),38)
		one.offset.y = -38

func secrets() -> Array:
	var out := []
	if not game.has("cup"): out.append(fire+Vector2(36,10))
	if bloom: out.append(FLOWERS)
	return out

func tick(delta: float) -> void:
	var at := me()
	# The door does not come nearer to anybody who walks towards it.
	if at.y>_y and at.y>fire.y+100: gap -= at.y-_y
	elif at.y<_y: gap = minf(150,gap+(_y-at.y))
	_y = at.y
	if gap<=4: game.pass_to("sea",Vector2(508,330))
	var sitting: bool = game.holding("cup") and at.distance_to(seat())<26 and game.still>1.0
	company = move_toward(company,1.0 if sitting else 0.0,delta*(.3 if sitting else 1.5))
	if company>.5 and fmod(t,3.0)<delta: game.sfx("pour",-18)

func paint() -> void:
	for i in SEATS:
		var angle := PI/2+i*TAU/SEATS
		var c := (fire+Vector2(cos(angle)*74,sin(angle)*58)).round()
		if not seen(c,40): continue
		draw_texture(tex("dream/cushion"),c-Vector2(14,8))
		if i<mini(int(game.save.data.visits.get("desert",1)),SEATS):
			draw_texture(tex("dream/cup"),c+Vector2(12,4))
			for j in 3: box(c.x+16+sin(t*2+j+i)*1.5,c.y+2-j*3,1,2,Color(1,1,1,.4-j*.12))
		var fill := 1.0 if taken and i!=0 else (company if i!=0 else 0.0)
		if fill>0: folk(self,FOLK[i%FOLK.size()],c+Vector2(0,4),way_to(c,fire),fill,true)
	if seen(fire,30):
		draw_texture(tex("dream/stones"),fire-Vector2(17,16))
		for i in 9:
			var h := 7+absf(sin(t*7+i*1.9))*(13-absf(i-4)*1.6)
			box(fire.x-11+i*2.5,fire.y-6-h,3,h,"e8803c" if i%2 else "f4c45a")
		for i in 10:
			var up := fmod(t*18+i*13,90)
			box(fire.x+sin(t*2+i)*(4+up*.2),fire.y-14-up,1,1,Color(1,.7,.35,1-up/90))
	if bloom: draw_texture(tex("dream/flowers"),FLOWERS-Vector2(13,16))
	# Footprints between you and nothing.
	for i in 40: box(820+sin(i*.3)*14+(i%2)*4,900+i*9,2,3,Color(.35,.25,.2,.35))

func over(on: Node2D) -> void:
	dark(on,[[fire,118.0],[me()-Vector2(0,8),92.0 if game.holding("lamp") else 46.0]],.62,Color(.03,.02,.12))
	var v := view()
	# Sand moving along the ground.
	for i in 22:
		var y := v.position.y+fposmod(i*37-v.position.y,216)
		var x := v.position.x+fposmod(i*89+t*(50+i%5*14)-v.position.x,460)-40
		box(x,y+sin(t+i)*2,14+i%4*7,1,Color(1,.92,.8,.13),on)

func glow(on: Node2D) -> void:
	for i in 4: on.draw_circle(fire,14+i*16+sin(t*6+i)*2,Color(1,.6,.25,.07))
	var edge := fire.clamp(view().position+Vector2(3,3),view().end-Vector2(3,3))
	if edge!=fire:
		for i in 4: on.draw_circle(edge,8+i*10+sin(t*5),Color(1,.55,.2,.07))
	if bloom:
		for i in 7: box(FLOWERS.x+sin(t*.6+i*2)*22,FLOWERS.y-8-fmod(t*6+i*9,40),1,1,Color(1,.7,.78,.7),on)
	if me().y>fire.y+60:
		var door := Vector2(me().x,me().y+gap)
		box(door.x-8,door.y-32,16,30,Color(str(HUES.sea)),on)
		on.draw_texture(tex("dream/door"),door-Vector2(17,42))

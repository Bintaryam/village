extends "res://scripts/island/place.gd"
## The village hangs overhead, all of it. Somebody is walking up there.
const CENTRE := Vector2(860,330)
const TOP := 212.0
var meeting := 0.0
var rain := false
var _village: Array = []
var _art := {}

func _init() -> void:
	size = Vector2(1500,560)
	arrive = Vector2(330,430)
	solids = [[0,0,1500,TOP]]
	tone = Color("b9c2e8")

func furnish() -> void:
	patient = [CENTRE]
	rain = game.some("rain",8)
	_village = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones/village.json")).props
	_village.sort_custom(func(a,b): return a.at[1]<b.at[1])
	for p: Dictionary in _village: _art[p.texture] = load(p.texture)
	way("sea",Vector2(330,530))
	soul(Vector2(1330,460))
	way("white",Vector2(1400,300))
	way("washing",Vector2(90,300))
	way("shore" if game.save.data.ending!="" else "boat",Vector2(1180,520),"hidden")
	way("alley",Vector2(620,500),"small")

func secrets() -> Array:
	return [] if game.has("shadow") else [CENTRE]

func mirror() -> Vector2:
	var at := me()
	var above := Vector2(at.x+sin(at.x*.01)*30,clampf(TOP*2-at.y-30,96,196))
	return above.lerp(at+Vector2(0,-4),meeting)

func tick(delta: float) -> void:
	var waiting: bool = not game.has("shadow") and game.still>2.0 and me().distance_to(CENTRE)<80
	meeting = move_toward(meeting,1.0 if waiting else 0.0,delta*(.3 if waiting else 1.0))
	if meeting>.3: hush = 1
	if meeting>=1:
		meeting = 0
		game.take("shadow")

func paint() -> void:
	var v := view()
	box(v.position.x,v.position.y,384,216,"181c3c")
	# Whole villages, end to end, by their feet.
	for copy in 3:
		var shift := copy*640.0-152.0
		if shift>v.end.x or shift+896<v.position.x: continue
		draw_set_transform(Vector2(shift,196+290),0,Vector2(1,-1))
		draw_texture_rect_region(tex("environment/village_ground"),Rect2(112,290,640,250),Rect2(112,290,640,250),Color(.6,.66,.92))
		for prop: Dictionary in _village:
			var at := Vector2(prop.at[0],prop.at[1])
			if at.y<296 or at.x+shift<v.position.x-90 or at.x+shift>v.end.x+90: continue
			var art: Texture2D = _art[prop.texture]
			var offset := Vector2(prop.offset[0],prop.offset[1]) if prop.has("offset") else Vector2(-floorf(art.get_width()*.5),-art.get_height())
			draw_texture(art,at+offset,Color(.6,.66,.92))
		draw_set_transform(Vector2.ZERO)
	# What you are walking on is the sky, or water with the sky in it.
	box(v.position.x,TOP,384,size.y-TOP,"20264e")
	for i in 5: box(v.position.x,TOP+i*3,384,3,Color(.1,.12,.27,.8-i*.15))
	for i in 130:
		var p := Vector2(fposmod(i*131.7,384)+v.position.x-fposmod(v.position.x*.9,384),TOP+10+fposmod(i*59.3,size.y-TOP-10))
		if p.x<v.position.x: p.x += 384
		box(p.x,p.y,1+int(i%17==0),1,Color(1,1,.95,.35+.35*sin(t+i)))
	var here := me()
	for i in 3: draw_arc(here,4+fmod(t*9+i*9,27),0,TAU,20,Color(.8,.9,1,.25*(1-fmod(t*9+i*9,27)/27)),1)
	# And your reflection is not under you.
	draw_circle(CENTRE,30+sin(t)*2,Color(.6,.65,1,.08 if not game.has("shadow") else 0.0))

func over(on: Node2D) -> void:
	var p := mirror().round()
	var row: int = {Vector2.DOWN:0,Vector2.LEFT:1,Vector2.RIGHT:2,Vector2.UP:3}.get(world.player.facing,0)
	var column: int = 0 if world.player.velocity.length()<5 else [1,2,3,2][int(t*10)%4]
	if game.sitting and meeting<.1: on.draw_set_transform(p,0,Vector2(1,-1))
	else: on.draw_set_transform(p,0,Vector2(1,-1 if meeting<.5 else 1))
	on.draw_texture_rect_region(tex("sprites/child"),Rect2(-8,-24,16,24),Rect2(column*16,row*24,16,24),Color(.75,.8,1,.9))
	on.draw_set_transform(Vector2.ZERO)
	var v := view()
	if rain:
		for i in 70: box(v.position.x+fposmod(i*37.3,384),v.end.y-fposmod(i*53+t*190,216),1,6,Color(.8,.9,1,.4),on)
	for i in 3:
		var x := fposmod(i*560+t*(9+i*3),size.x+200)-100
		on.draw_texture_rect(tex("deep/fish_%d" % i),Rect2(x,300+i*70+sin(t+i)*8,-24,14),false,Color(.7,.75,1,.5))

func glow(on: Node2D) -> void:
	var v := view()
	for copy in 3:
		for i in 8:
			var p := Vector2(copy*640-20+i*77,92+i*47%96)
			if v.has_point(p): box(p.x,p.y,5,7,Color(1,.84,.5,.75+.2*sin(t+i)),on)

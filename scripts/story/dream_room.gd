extends Node2D
## Paints one dream place. The lower copy is the floor and walls, the upper copy is water, light and darkness.
var dream: Node
var id := ""
var above := false
var open := 0.0
var tip := 0.0
var quiet := false
var cups := 0
var face := 0.0
var rings: Array = []
var t := 0.0
var _face := 0.0
var _stars: Array = []
var _glow: Node2D

func _ready() -> void:
	z_index = 30 if above else -1
	if above:
		# Lamplight keeps its own colour at the bottom of the sea.
		_glow = Node2D.new()
		var plain := CanvasItemMaterial.new()
		plain.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		_glow.material = plain
		_glow.draw.connect(_draw_glow)
		add_child(_glow)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 90: _stars.append(Vector2(rng.randf_range(0,384),rng.randf_range(0,216)))

func _process(delta: float) -> void:
	t += delta
	_face = move_toward(_face,dream.room.face if above and is_instance_valid(dream.room) else 0.0,delta*.8)
	for ring: Dictionary in rings: ring.age += delta
	rings = rings.filter(func(ring): return ring.age<1.6)
	queue_redraw()
	if above: _glow.queue_redraw()

func box(x: float, y: float, w: float, h: float, colour: Variant, on: Node2D = null) -> void:
	(self if on==null else on).draw_rect(Rect2(x,y,w,h),colour if colour is Color else Color(str(colour)))

var _kept := {}
## Drawing does not hold on to a texture, so something has to.
func tex(path: String) -> Texture2D:
	if not _kept.has(path): _kept[path] = load(path)
	return _kept[path]

func at() -> Vector2: return dream.story.world.player.position

func view() -> Rect2:
	var back := get_viewport().canvas_transform.affine_inverse()
	return Rect2(back*Vector2.ZERO,Vector2(384,216))

func pic(path: String, where: Vector2, tone := Color.WHITE, flip := false) -> void:
	var texture: Texture2D = tex("res://assets/%s.png" % path)
	var extent := texture.get_size()
	draw_texture_rect(texture,Rect2(where,Vector2(extent.x,-extent.y) if flip else extent),false,tone)

func _draw() -> void:
	if above: _over()
	else:
		match id:
			"dream_lamp": _lamp()
			"dream_drums": _drums()
			"dream_shirts": _shirts()
			"dream_thread": _thread()
			"dream_field": _field()
			"dream_curtain": _curtain()
			"dream_scales": _scales()
			"dream_home": _home()
			"dream_noon": _noon()
			"dream_well": _well()
			"dream_stairs": _stairs()
			"dream_house": _house()
			"dream_village": _village()

func _village() -> void:
	# The sea is where it always was, only now it is the same colour as everything else.
	for i in 30:
		var x := 700+i*41%190
		var y := (i*67+int(t*3))%640
		box(x,y,6+i%9,1,Color(.8,1,1,.14))
	# A house on the beach that is not there in the daytime.
	var o := Vector2(640,560)
	box(o.x+2,o.y+42,50,4,Color(0,0,0,.25))
	for row in 40:
		var sway := roundf(sin(t*.9+row*.2)*1)
		box(o.x+sway,o.y+row,48,1,"b98d88" if row>4 else "e0b9a6")
		if row%7==3: box(o.x+6+row%11+sway,o.y+row,5,2,"9d6f74")
	box(o.x+18,o.y+18,13,22,"2a1b2c")
	# The rope at the end of the dock goes up instead of down.
	for i in 40: box(738+sin(t*.7+i*.18)*(i*.2),462-i*7,1,7,Color("e3c591"))
	# A very low door in the watchtower.
	box(600,604,7,9,"17222c")
	box(599,603,9,1,"d9b98a")

func _lamp() -> void:
	# The ceiling is underfoot, and the furniture has stayed where it was.
	box(0,0,384,216,"1c2530")
	box(56,60,272,120,"6b5240")
	for i in 9: box(56,72+i*12,272,3,"4b382d")
	for i in 5: box(74+i*58,60,8,120,"8a6a50")
	box(56,20,272,40,"c9a57a")
	box(56,52,272,8,"9c7956")
	pic("home/home_mat",Vector2(120,20),Color.WHITE,true)
	pic("home/mandoos_closed",Vector2(200,20),Color.WHITE,true)
	pic("furniture/dallah",Vector2(168,20),Color.WHITE,true)
	pic("furniture/jar_clay",Vector2(276,20),Color.WHITE,true)
	pic("furniture/dates_plate",Vector2(152,22),Color.WHITE,true)
	box(56,18,272,3,"5a4433")
	if not dream.story.state.has("shape_lamp"): _flame(Vector2(246,140))
	_door(Vector2(62,118))

func _flame(p: Vector2) -> void:
	box(p.x-4,p.y-2,9,4,"b98a3c")
	box(p.x-2,p.y-5,5,3,"e2bd68")
	box(p.x,p.y-9-roundf(absf(sin(t*7))*1),1,4,"fff3c8")

func _door(p: Vector2) -> void:
	box(p.x,p.y-10,10,28,"0d1a22")
	box(p.x+2,p.y-8,6,26,Color("8fd0cf",.35+.15*sin(t*2)))

func _drums() -> void:
	box(0,0,384,216,"191a2e")
	for i in 24: box(i*16,54,15,134,Color("23254a") if i%2 else Color("1f2140"))
	box(0,50,384,4,"4a4c86")
	for i in 26:
		var p := Vector2(24+i*53%350,64+i*37%112)
		if p.distance_to(Vector2(150,92))>30 and p.distance_to(Vector2(244,150))>30 and p.distance_to(Vector2(306,86))>30: _drum(p,6,0)
	for i in 3:
		var hot := 0.0
		for ring: Dictionary in rings: if ring.at==dream.BIG[i]: hot = maxf(hot,1-ring.age*1.4)
		_drum(dream.BIG[i],[20,16,12][i],hot)
	for ring: Dictionary in rings: draw_arc(ring.at,12+ring.age*70,0,TAU,40,Color(1,.86,.6,.6-ring.age*.38),1)
	_door(Vector2(20,116))

func _drum(p: Vector2, r: float, hot: float) -> void:
	box(p.x-r,p.y-r*.3,r*2,r*.9,"7d4636")
	box(p.x-r*.7,p.y+r*.5,r*1.4,r*.35,"5c3029")
	draw_set_transform(p-Vector2(0,r*.3),0,Vector2(1,.5))
	draw_circle(Vector2.ZERO,r,Color("d9bf94").lerp(Color("fff6cf"),hot))
	draw_arc(Vector2.ZERO,r,0,TAU,24,Color("8a5a40"),1)
	draw_set_transform(Vector2.ZERO)

func _shirts() -> void:
	var v := view()
	box(v.position.x,0,384,216,"40586a")
	box(v.position.x,112,384,104,"7d98a0")
	for i in 40: box(v.position.x+fposmod(i*37-v.position.x,384),114+i*29%98,8,1,Color(1,1,1,.12))
	for line in 3:
		var y := 34+line*22
		var pace := .5+line*.25
		var gap := 40+line*12
		box(v.position.x,y,384,1,"d8cba8")
		var shift := v.position.x*(1-pace)
		for i in range(-1,12):
			var x := floorf((v.position.x-shift)/gap+i)*gap+shift
			var sway := sin(t*1.3+x*.05+line)*2
			var shade := .62+line*.18
			for row in 26+line*8:
				box(x+sway*row/30.0,y+row,16+line*4,1,Color(.96*shade,.95*shade,.9*shade))
			box(x-5+sway*.2,y+2,26+line*4,7,Color(.9*shade,.89*shade,.85*shade))
	var bowls := 1+mini(dream.laps,2)
	for k in 6:
		var x := 420+k*520-520
		if absf(x-at().x)>260: continue
		box(x-26,160,52,5,"8a5f45")
		box(x-22,165,4,10,"5f3f30")
		box(x+18,165,4,10,"5f3f30")
		for i in bowls:
			box(x-19+i*14,156,10,4,"e6dcc6")
			box(x-17+i*14,155,6,1,"fff7e2")
			if i==2: for j in 4: box(x-15+i*14+sin(t*2+j)*2,150-j*4,1,3,Color(1,1,1,.4-j*.09))
	_door(Vector2(24,140))

const PATH := [Vector2(48,64),Vector2(150,52),Vector2(214,120),Vector2(130,190),Vector2(210,270),Vector2(330,230),Vector2(362,120),Vector2(480,90),Vector2(560,170),Vector2(470,260),Vector2(540,350),Vector2(640,360),Vector2(706,322)]
func _thread() -> void:
	box(0,0,760,420,"060a10")
	# The needle, standing in the seam.
	for row in 150: box(704+row*.05,176+row,4 if row<120 else 2,1,"c9d2d6" if row%9 else "ffffff")
	box(705,184,2,16,"060a10")
	for i in 14: box(660+i*7,330+sin(i)*3,5,2,"3b1518")
	_door(Vector2(22,46))

func _field() -> void:
	var v := view()
	for row in range(0,320,8): box(v.position.x,row,384,8,Color("12343e").lerp(Color("061820"),row/320.0))
	for i in 11:
		for j in 4:
			var x := 150+i*66+(30 if j%2 else 0)
			var y := 96+j*52
			box(x+4,0,1,y-10,Color(.89,.77,.57,.35))
	_door(Vector2(12,166))

func _curtain() -> void:
	box(0,0,384,216,"241f30")
	box(66,60,252,128,"8a7a86")
	for i in 7: box(66,94+i*14,252,1,"7a6a78")
	box(66,24,252,66,"5c5068")
	pic("home/home_mat",Vector2(92,120))
	# The doorway, and what is behind the cloth.
	box(166,30,56,62,"0f2c36")
	if open>0:
		for i in 14: box(166,34+i*4+fmod(t*3,4),56,1,Color(.6,.95,.95,.25))
		for i in 3:
			var p := Vector2(174+i*16,60+sin(t*1.2+i*2)*3)
			pic("investigation/swimmer_%d" % int(fmod(t*2+i,3)),p)
	var gone := int(48*open)
	for i in 56-gone:
		var sway := sin(t*2+i*.3)*2*open
		var shade := .55+.12*sin(i*.9)
		box(166+i,30,1,60+sway,Color(shade+.2,shade*.82,shade*.7))
	box(162,26,64,4,"c9a57a")
	for i in 3: box(100+i*7,152,4,3,"e6dcc6")

func _scales() -> void:
	box(0,0,384,216,"4a2d2c")
	box(0,100,384,116,"b77a55")
	for i in 40: box(i*61%384,106+i*43%104,10,1,"a3684a")
	for i in 5:
		box(20+i*78,58,56,42,"7a4a38")
		box(16+i*78,50,64,10,["b5574a","d9a15a","6f8d84","b5574a","d9a15a"][i])
		for j in 4: box(18+i*78+j*16,50,8,10,"ead9b8")
	# Pans the size of courtyards.
	var lift := tip*14
	box(188,20,6,120,"c59d58")
	draw_line(Vector2(120,44-lift),Vector2(262,44+lift),Color("e2bd68"),3)
	draw_line(Vector2(130,44-lift),Vector2(150,150+lift*-1),Color("8a6a3c"),1)
	draw_line(Vector2(130,44-lift),Vector2(208,150+lift*-1),Color("8a6a3c"),1)
	box(144,150-lift*.0,66,6,"b98a3c")
	box(148,156,58,3,"7e5a2d")
	draw_line(Vector2(260,44+lift),Vector2(238,132+lift),Color("8a6a3c"),1)
	draw_line(Vector2(260,44+lift),Vector2(300,132+lift),Color("8a6a3c"),1)
	box(232,132+lift,74,5,"b98a3c")
	var fish: Texture2D = tex("res://assets/deep/fish_1.png")
	draw_texture_rect(fish,Rect2(238,104+lift,60,30),false,Color(1.1,1,.9))
	# My cousin's falcon.
	var bird: Texture2D = tex("res://assets/furniture/falcon.png")
	draw_texture_rect(bird,Rect2(330 if at().x<330 else 378,62,48 if at().x<330 else -48,48),false)
	pic("furniture/brazier",Vector2(342,106))
	_door(Vector2(12,140))

func _home() -> void:
	box(0,0,384,216,"1b1a2a")
	box(0,96,384,104,"6a5a62")
	for i in 8: box(0,100+i*14,384,1,"5c4d57")
	box(0,0,384,96,"4b4358")
	# A door handle well out of reach, and the night on the other side of it.
	box(40,0,86,100,"2c2230")
	box(46,0,74,98,"3f3040")
	box(106,14,7,10,"b98a3c")
	box(44,96,78,3,Color(.6,.9,1,.25+.2*sin(t*1.5)) if not quiet else Color(0,0,0,0))
	box(300,40,84,70,"5b3c34")
	for i in 3: box(306,48+i*20,72,3,"c59d58")
	box(332,64,16,20,"c59d58")
	_flame(Vector2(286,150))
	_door(Vector2(187,186))

func _noon() -> void:
	var v := view()
	box(v.position.x,v.position.y,384,216,"fbf3df")
	for i in 60: box(i*97%560,i*53%280,12,1,"f1e3c4")
	draw_circle(Vector2(280,140),70,Color("fffdf2"))
	draw_arc(Vector2(280,140),70+sin(t)*2,0,TAU,48,Color("f0dcb0"),1)
	box(272,262,16,10,"2a5c66")

func _well() -> void:
	var v := view()
	box(v.position.x,v.position.y,384,216,"070d14")
	for row in range(int(v.position.y/10)*10,int(v.end.y)+10,10):
		var fade := clampf(1.2-row/620.0,.25,1)
		for i in 7: box(138+i*18-(9 if row/10%2 else 0),row,17,9,Color(.42,.47,.5)*Color(fade,fade,fade))
	for row in range(maxi(40,int(v.position.y)),mini(716,int(v.end.y)),2): box(150,row,84,2,Color(.10,.17,.22))
	# Somebody is leaning over, a long way up. It is you.
	draw_circle(Vector2(192,40),30,Color("bfe3e0"))
	draw_circle(Vector2(192,44),9,Color("3c5a62"))
	for i in 98: box(226+sin(i*.4+t*.6),60+i*6.5,1,7,Color("c9ab78"))
	for i in 5: draw_arc(Vector2(206,700),6+i*2,0,TAU,16,Color("c9ab78"),1)

func _stairs() -> void:
	var v := view()
	var y0 := v.position.y
	for row in 27:
		var y := y0+row*8
		box(0,y,384,8,Color("7f9fd0").lerp(Color("0b1626"),clampf(y/1400,0,1)) if y>150 else Color("0c1230"))
	for i in range(int(y0/14),int(y0/14)+17):
		var y := i*14
		if y<170: continue
		box(96,y,192,12,Color("c9a57a").darkened(clampf(y/1900.0,0,.7)))
		box(96,y+10,192,3,Color("7a5a44").darkened(clampf(y/1900.0,0,.7)))
	if y0<150:
		for star: Vector2 in _stars: if star.y<92: box(star.x,star.y,1,1,Color(1,1,.9,.4+.4*sin(t+star.x)))
		# Everybody, from very far up.
		var small: Texture2D = tex("res://assets/environment/village_ground.png")
		draw_texture_rect(small,Rect2(96,20,192,140),false,Color(.36,.42,.66))
		for p in [[166,58],[205,86],[173,97],[210,124],[172,130],[196,146],[238,96]]:
			box(p[0],p[1],7,5,Color("55496b"))
			box(p[0]+2,p[1]+2,1,1,Color("ffd98a"))
		box(170,54,2,1,"f4efe3")
		var up := .5+.5*sin(t*.8)
		box(255,118,1,2,"f4efe3")
		box(255,117,1,1,Color(1,.9,.7,up))

func _house() -> void:
	pic("investigation/dwelling",Vector2.ZERO)
	for i in cups:
		box(214+i*9,138,5,4,"f3ead6")
		box(215+i*9,137,3,1,"5a3424")
		for j in 3: box(216+i*9+sin(t*2+j)*1.5,132-j*3,1,2,Color(1,1,1,.4-j*.12))

# ---- above everything

func _over() -> void:
	var v := view()
	if id=="dream_village":
		# Light comes down in slow bars, and small fish keep to the lanes.
		for i in 7:
			var x := v.position.x+fposmod(i*71+t*5-v.position.x*.3,460)-40
			draw_colored_polygon(PackedVector2Array([Vector2(x,v.position.y),Vector2(x+16,v.position.y),Vector2(x-34,v.end.y),Vector2(x-62,v.end.y)]),Color(.8,1,1,.05))
		for i in 4:
			var lane := Vector2(fposmod(i*233+t*(14+i*3),1000)-50,[330,212,455,560][i])
			for j in 7:
				var p := lane+Vector2(-j*9+j%2*4,j%3*5+sin(t*2+j)*2)
				box(p.x,p.y,4,2,"cfe6dc")
				box(p.x-2,p.y,2,1,"8fb9b4")
		# Every so often a boat goes over. It takes a long time.
		var pass_by := fmod(t+18,46.0)
		if pass_by<20:
			var p := Vector2(-260+pass_by*62,120+sin(pass_by*.3)*30)
			draw_set_transform(p,.12,Vector2(1,.42))
			draw_circle(Vector2(0,0),120,Color(0,.04,.08,.34))
			draw_circle(Vector2(90,0),70,Color(0,.04,.08,.34))
			draw_circle(Vector2(-90,0),70,Color(0,.04,.08,.34))
			draw_set_transform(Vector2.ZERO)
			for i in 6: draw_line(p+Vector2(-90+i*36,20),p+Vector2(-120+i*36,120),Color(0,.04,.08,.3),1)
	if id in ["dream_village","dream_field","dream_shirts","dream_house"]:
		for i in 26:
			var p := v.position+Vector2(fposmod(i*47+sin(t*.4+i)*9-v.position.x*.2,384),fposmod(i*31-t*(4+i%4),216))
			box(roundf(p.x),roundf(p.y),1,1,Color(.85,1,1,.35))
	# Dark places are dark except round whoever is walking in them.
	var reach := 0.0
	if id=="dream_thread": reach = 100.0 if dream.shape=="lamp" else 52.0
	elif id=="dream_well": reach = 112.0 if dream.shape=="lamp" else maxf(34,88-(at().y-60)*.16)
	if reach>0:
		var c := at()-Vector2(0,8)
		for row in range(int(v.position.y)-2,int(v.end.y)+2,3):
			var dy := row+1.5-c.y
			for ring in 2:
				var radius := reach*(1.0-ring*.26)+sin(t*3)*1.5
				var half := sqrt(maxf(0,radius*radius-dy*dy)) if absf(dy)<radius else 0.0
				half = roundf(half/3)*3
				var ink := Color(0,.01,.03,.8 if ring==0 else .45)
				box(v.position.x,row,maxf(0,c.x-half-v.position.x),3,ink)
				box(c.x+half,row,maxf(0,v.end.x-c.x-half),3,ink)
	if _face>0:
		box(v.position.x,v.position.y,384,216,Color(0,.05,.08,_face*.85))
		var mine: Texture2D = tex("res://assets/portraits/thani_sea.png")
		draw_texture_rect_region(mine,Rect2(v.position+Vector2(120,30),Vector2(144,156)),Rect2(0,0,48,52),Color(.7,1.1,1.1,_face))

func _draw_glow() -> void:
	if id=="dream_village":
		for door: Node in dream.story.world.zone.doors.values():
			var p: Vector2 = door.arrival-Vector2(0,20)
			for j in 9: box(p.x-8-j*1.4,p.y+2*j,16+j*2.8,2,Color(1,.82,.46,.36-j*.036),_glow)
			for j in 14: box(p.x-7,p.y-12+j,14,1,Color(1,.86,.54,.75),_glow)
		for p in [Vector2(664,598)]:
			for j in 8: box(p.x-6-j,p.y+2*j,12+j*2,2,Color(1,.7,.75,.32-j*.036),_glow)
	if id=="dream_thread":
		for i in PATH.size()-1:
			var a: Vector2 = PATH[i]
			var b: Vector2 = PATH[i+1]
			var steps := int(a.distance_to(b)/6)
			for j in steps:
				var p := a.lerp(b,float(j)/steps)+Vector2(0,sin(j*.9+t*2)*1.5)
				box(roundf(p.x),roundf(p.y),4 if j%2==0 else 3,1,Color("d8433c") if j%2==0 else Color("8d2a2b"),_glow)
	if dream.shape=="lamp":
		var p := at()+Vector2(9,-10)
		for i in 4: _glow.draw_circle(p,6+i*9+sin(t*5+i),Color(1,.8,.42,.13))
		box(p.x-2,p.y,5,3,Color("e2bd68"),_glow)
		box(p.x,p.y-3,1,3,Color("fff6d0"),_glow)
	if dream.shape=="drum":
		var p := at()
		box(p.x-6,p.y-11,12,7,Color("9c5a45"),_glow)
		box(p.x-7,p.y-12,14,2,Color("f0dcb0"),_glow)
	if id=="dream_lamp" and not dream.story.state.has("shape_lamp"):
		for i in 4: _glow.draw_circle(Vector2(246,132),8+i*12+sin(t*5+i),Color(1,.8,.42,.12))
	# What can be touched breathes a little.
	if not dream.near.is_empty() and dream.free and not dream._busy:
		var p: Vector2 = at()-Vector2(0,31+roundf(sin(t*4)))
		for i in 3: box(p.x-4+i*3,p.y,2,2,Color("fff3d8"),_glow)

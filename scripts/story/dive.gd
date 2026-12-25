extends Node2D
## Side view of the water. The bay, the place under it, and the surface seen by somebody who cannot leave.
signal used(id: String)
signal hauled
signal tugged_out
const FONT := preload("res://assets/fonts/red_island_17.fnt")
const DEEP := "res://assets/deep/"
const BREATH := 28.0
const MEN := 58
var story: Node
var active := false
var kind := "bay"
var control := false
var size := Vector2(640,460)
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var face := 1.0
var upright := false
var breath := 1.0
var breathing := true
var view := Vector2.ZERO
var look: Variant = null
var follow := 5.0
var anchor := Vector2(170,-16)
var rope: PackedVector2Array
var past: PackedVector2Array
var loose := false
var rope_rest := 0.0
var show_rope := true
var oysters: Array = []
var found := 0
var points: Array = []
var pull_count := 0
var pull_time := 0.0
var allow_haul := true
var rising := false
var holder := "sailor"
var holder_at := Vector2(164,-16)
var holder_hide := false
var light := Vector2.ZERO
var light_on := false
var ally := Vector2(-999,0)
var ally_on := false
var ally_face := 1.0
var wife := Vector2(-999,0)
var wife_on := false
var bubbles: Array = []
var motes: Array = []
var fish: Array = []
var men: Array = []
var tint := 0.0
var closing := 0.0
var near_up := false
var _close := 0.0
var falling := 0.0
var held: Array = []
var clock := 0.0
var shake := 0.0
var juma := Vector2(566,1010)
var juma_on := false
var ship := Vector2(-999,0)
var ship_on := false
var ship_kind := 0
var night := 0.0
var tex: Dictionary = {}
var _bubble := 0.0
var _hum := 0.0
var _grab := 0.0
var _vignette: GradientTexture2D

func _ready() -> void:
	hide()
	for id in ["thani_swim","khalfan_swim","thani_up","man_0","man_1","man_2","juma_up","wife","oyster","oyster_big","coral_0","coral_1","coral_2","fish_0","fish_1","fish_2","hull","pearl","float"]:
		tex[id] = load(DEEP+id+".png")
	tex.sailor = load("res://assets/npc/sailor.png")
	for i in 3: tex["diver_%d" % (i+1)] = load("res://assets/npc/diver_%d.png" % (i+1))
	tex.boat = load("res://assets/environment/dhow_0.png")
	var ramp := Gradient.new()
	ramp.set_color(0,Color(0,0,0,0))
	ramp.set_color(1,Color(.01,.05,.08,1))
	ramp.add_point(.45,Color(.01,.05,.08,.15))
	_vignette = GradientTexture2D.new()
	_vignette.gradient = ramp
	_vignette.width = 96
	_vignette.height = 54
	_vignette.fill = GradientTexture2D.FILL_RADIAL
	_vignette.fill_from = Vector2(.5,.5)
	_vignette.fill_to = Vector2(1.0,.5)

func start(which: String, options := {}) -> void:
	kind = which
	active = true
	control = false
	rising = false
	loose = false
	show_rope = true
	upright = false
	allow_haul = true
	breathing = true
	breath = 1
	closing = 0
	near_up = false
	_close = 0
	scale = Vector2.ONE
	position = Vector2.ZERO
	tint = 0
	night = options.get("night",0.0)
	holder = "sailor"
	holder_hide = false
	holder_at = Vector2(164,-16)
	light_on = false
	ally_on = false
	wife_on = false
	juma_on = false
	ship_on = false
	falling = 0
	held = []
	look = null
	points = []
	pull_count = 0
	vel = Vector2.ZERO
	face = 1
	pos = options.get("at",Vector2(182,6))
	size = {"bay":Vector2(640,470),"deep":Vector2(720,1180),"surface":Vector2(640,300)}[kind]
	_populate(options)
	_string()
	view = _aim()
	show()

func stop() -> void:
	active = false
	control = false
	hide()

func ground(x: float) -> float:
	if kind!="bay": return size.y+200
	return 150+smoothstep(60,420,x)*210+sin(x*.031)*16+sin(x*.083+1)*7+smoothstep(470,560,x)*46

func _populate(options: Dictionary) -> void:
	oysters.clear()
	motes.clear()
	fish.clear()
	men.clear()
	bubbles.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for i in 46: motes.append(Vector2(rng.randf()*400,rng.randf()*240))
	if kind=="bay":
		var taken: Array = options.get("taken",[])
		for i in 15:
			var x: float = 214+i*27+rng.randf_range(-8,8)
			oysters.append({"id":i,"at":Vector2(x,ground(x)-2),"big":i>=8,"got":i in taken})
		for i in 16: fish.append({"at":Vector2(rng.randf()*600+20,rng.randf_range(60,320)),"dir":1.0 if i%2 else -1.0,"kind":i/6%3,"flee":0.0})
	if kind=="deep" or kind=="surface":
		for i in MEN:
			men.append({"at":Vector2(rng.randf_range(10,710),rng.randf_range(700,1120)) if kind=="deep" else Vector2(20+i%19*33+rng.randf()*14,9+i/19*13),"far":i%3==0,"kind":i%3,"phase":rng.randf()*6})

func _string() -> void:
	rope.clear()
	past.clear()
	for i in 22:
		var at := anchor.lerp(pos,i/21.0)
		rope.append(at)
		past.append(at)

func _aim() -> Vector2:
	var centre: Vector2 = look if look!=null else pos+Vector2(face*18,16)
	return Vector2(clampf(centre.x-192,0,size.x-384),clampf(centre.y-108,-118,size.y-216))

func direction() -> Vector2:
	return story.world.player.movement_input.read_direction()

func _process(delta: float) -> void:
	if not active: return
	delta = minf(delta,.05)
	clock += delta
	shake = maxf(0,shake-delta*2)
	if falling>0: falling += delta*150
	_grab = maxf(0,_grab-delta)
	pull_time = maxf(0,pull_time-delta)
	if pull_time==0: pull_count = 0
	if control and not rising: _swim(delta)
	elif rising: _rise(delta)
	else:
		vel = vel.move_toward(Vector2.ZERO,delta*90)
		pos += vel*delta
	_rope(delta)
	_life(delta)
	view = view.lerp(_aim(),1-exp(-follow*delta))
	if kind=="deep" and tint>0 and not loose: anchor = Vector2(lerpf(anchor.x,pos.x-34,delta),view.y-30)
	# Conversations come in close, above the words.
	_close = move_toward(_close,1.0 if near_up else 0.0,delta*1.6)
	var size_now := 1+smoothstep(0,1,_close)
	scale = Vector2(size_now,size_now)
	var subject := (pos+Vector2(face*12,0) if look==null else look as Vector2)-view
	position = (Vector2(192,82)-subject*size_now).clamp(Vector2(384,216)*(1-size_now),Vector2.ZERO) if size_now>1 else Vector2.ZERO
	queue_redraw()

func _swim(delta: float) -> void:
	var want := direction()
	vel = vel.move_toward(want*82+Vector2(0,-5 if kind=="bay" else 0),delta*230)
	pos += vel*delta
	if absf(want.x)>.2: face = signf(want.x)
	pos.x = clampf(pos.x,16,size.x-16)
	pos.y = clampf(pos.y,4 if kind!="deep" or pos.y<640 else 690,minf(ground(pos.x)-7,size.y-40))
	if kind=="bay":
		breath -= delta/BREATH
		if breath<=0:
			breath = 0
			_begin_rise()
	_bubble -= delta
	if _bubble<=0 and breathing:
		_bubble = randf_range(.7,1.5)
		for i in 3: bubbles.append({"at":pos+Vector2(face*11,-3-i*4),"r":randi_range(1,2),"p":randf()*6})

func _begin_rise() -> void:
	rising = true
	control = false
	story.sfx("tug",-8)

func _rise(delta: float) -> void:
	pos = pos.move_toward(Vector2(182,4),delta*175)
	vel = Vector2.ZERO
	breath = maxf(0,breath-delta*.02)
	if pos.distance_to(Vector2(182,4))<1:
		rising = false
		hauled.emit()

func _rope(delta: float) -> void:
	var count := rope.size()
	var waist := pos+Vector2(-face*3,0)
	if not loose: rope_rest = maxf(anchor.distance_to(waist)*(1.0 if rising else 1.035),8)/(count-1)
	for i in range(1,count-1) if not loose else range(0,count-1):
		var now := rope[i]
		var drift := Vector2(sin(clock*.9+i*.6)*5,(26.0 if loose else 5.0))
		rope[i] += (now-past[i])*(.94 if loose else .9)+drift*delta*delta*(9 if loose else 1)
		past[i] = now
	for pass_index in 14:
		if not loose: rope[0] = anchor
		rope[count-1] = waist
		for i in count-1:
			var gap := rope[i+1]-rope[i]
			var length := gap.length()
			if length<.001: continue
			var fix := gap*(1-rope_rest/length)*.5
			if loose and length<rope_rest: continue
			rope[i] += fix
			rope[i+1] -= fix
	if not loose: rope[0] = anchor
	rope[count-1] = waist

func _life(delta: float) -> void:
	for bubble: Dictionary in bubbles: bubble.at += Vector2(sin(clock*4+bubble.p)*7,-34)*delta
	bubbles = bubbles.filter(func(b): return b.at.y>0 and b.at.y>view.y-10)
	for one: Dictionary in fish:
		if pos.distance_to(one.at)<34:
			one.flee = 1.0
			one.dir = signf(one.at.x-pos.x+.01)
		one.flee = maxf(0,one.flee-delta*.7)
		one.at.x += one.dir*(12+one.flee*90)*delta
		if one.at.x<10 or one.at.x>size.x-10: one.dir *= -1
		one.at.x = clampf(one.at.x,9,size.x-9)
	if juma_on:
		_hum -= delta
		if _hum<=0:
			_hum = 8.5
			story.sfx("tune_a" if int(clock/8.5)%2 else "tune_b",remap(clampf(pos.distance_to(juma),40,520),40,520,-7,-25))

func near() -> String:
	for point: Dictionary in points:
		if pos.distance_to(point.at)<30: return point.id
	for shell: Dictionary in oysters:
		if not shell.got and pos.distance_to(shell.at)<21: return "oyster"
	return ""

func act() -> void:
	if not active or not control or _grab>0: return
	var key := near()
	if key=="oyster":
		for shell: Dictionary in oysters:
			if not shell.got and pos.distance_to(shell.at)<21:
				shell.got = true
				found += 1
				_grab = .3
				story.sfx("prise",-9)
				used.emit("oyster:%d" % shell.id)
				return
	if key!="":
		used.emit(key)
		return
	if not allow_haul: return
	pull_count += 1
	pull_time = 2.2
	shake = .5
	story.sfx("tug",-9)
	if pull_count>=3:
		pull_count = 0
		pull_time = 0
		tugged_out.emit()
		if kind=="bay": _begin_rise()

func _input(event: InputEvent) -> void:
	if not active or not control or story.ui.mode!="": return
	var hit := event.is_action_pressed("interact")
	if event is InputEventScreenTouch and event.pressed and not event.canceled and event.position.x>210: hit = true
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: hit = true
	if hit:
		act()
		get_viewport().set_input_as_handled()

func _water(depth: float) -> Color:
	var bay := [Color("4fa5a8"),Color("2f7f8b"),Color("205a6c"),Color("173f53")]
	var dark := [Color("3a5a70"),Color("22405a"),Color("142c42"),Color("0b1c2c")]
	var below := [Color("0f2f3a"),Color("123c45"),Color("0f323d"),Color("081f29")]
	var t := clampf(depth/420.0,0,1)*3
	if kind=="deep" and tint>0: t = clampf((depth-680)/440.0,0,1)*3
	var i := mini(int(t),2)
	var a: Color = bay[i].lerp(bay[i+1],t-i)
	var b: Color = dark[i].lerp(dark[i+1],t-i)
	var c: Color = below[i].lerp(below[i+1],t-i)
	return a.lerp(b,night).lerp(c,tint)

func _draw() -> void:
	if not active: return
	var jolt := Vector2(roundf(sin(clock*60)*shake*2),0)
	var o := -view.round()+jolt
	for row in range(0,216,6):
		var depth := view.y+row
		if depth>=-6: draw_rect(Rect2(0,row,384,6),_water(floorf(depth/12)*12))
	if view.y<4: _sky(o)
	_rays(o)
	for i in motes.size():
		var mote: Vector2 = motes[i]
		var at := Vector2(fposmod(mote.x-view.x*.6+sin(clock*.3+i)*6,400)-8,fposmod(mote.y-view.y*.8+clock*(2+i%3),230)-6)
		if at.y-o.y>2: draw_rect(Rect2(at.round(),Vector2(1+i%2,1)),Color(.8,.95,.9,.10+.12*(i%3)))
	for man: Dictionary in men:
		if man.far: _man(man,o,.55)
	if kind=="bay": _seabed(o)
	for one: Dictionary in fish:
		var picture: Texture2D = tex["fish_%d" % one.kind]
		var spot: Vector2 = (one.at+o+Vector2(0,sin(clock*2+one.at.x*.05)*3)).round()
		draw_texture_rect(picture,Rect2(spot-Vector2(6,3),Vector2(12*one.dir,7)),false,Color(1,1,1,.8))
	for man: Dictionary in men:
		if not man.far: _man(man,o,1.0)
	_dock(o)
	if wife_on: draw_texture_rect_region(tex.wife,Rect2((wife+o-Vector2(15,22)).round(),Vector2(30,44)),Rect2(int(clock*3)%4*30,0,30,44))
	if juma_on:
		draw_texture_rect_region(tex.juma_up,Rect2((juma+o-Vector2(9,14)+Vector2(0,sin(clock)*2)).round(),Vector2(18,30)),Rect2(int(clock*3)%4*18,0,18,30))
		if control:
			for i in 2:
				var r := fposmod(clock*24+i*34,68)
				draw_arc(juma+o,16+r,0,TAU,28,Color(.92,.87,.68,.28*(1-r/68)),1)
	if ally_on: _body("khalfan_swim",ally+o,ally_face,1.0)
	if falling>0: _lines(o)
	if show_rope: _draw_rope(o)
	if kind=="surface": _bob(o)
	elif upright: draw_texture_rect_region(tex.thani_up,Rect2((pos+o-Vector2(9,12)).round(),Vector2(18,30)),Rect2(int(clock*3)%4*18,0,18,30))
	else: _body("thani_swim",pos+o,face,minf(1,.45+vel.length()/80))
	for bubble: Dictionary in bubbles:
		draw_rect(Rect2((bubble.at+o).round(),Vector2(bubble.r,bubble.r)),Color("cfeee6aa"))
	if light_on:
		var glow := light+o
		for i in 4: draw_circle(glow,3+i*(7+sin(clock*3)*1.5),Color(1,.93,.72,.11))
		draw_texture(tex.pearl,(glow-Vector2(7,7)).round())
	var squeeze := closing
	if kind=="bay": squeeze = maxf(squeeze,(1-smoothstep(0,.32,breath))*.85)
	elif kind=="deep" and breathing: squeeze = maxf(squeeze,1-breath)
	if kind!="surface": draw_texture_rect(_vignette,Rect2(-60+squeeze*50,-34+squeeze*28,504-squeeze*100,284-squeeze*56),false,Color(1,1,1,.55+.45*squeeze))
	if squeeze>0:
		var w := squeeze*50-60
		if w>0:
			draw_rect(Rect2(0,0,w,216),Color("030d14"))
	if squeeze>.5: draw_rect(Rect2(0,0,384,216),Color(.01,.05,.08,(squeeze-.5)*2*(1.0 if closing>.5 else .5)))
	if control: _hud(o)

func _body(id: String, at: Vector2, side: float, energy: float) -> void:
	var frame := int(clock*(3+energy*7))%6
	draw_texture_rect_region(tex[id],Rect2((at-Vector2(14*side,8)).round(),Vector2(28*side,16)),Rect2(frame*28,0,28,16))

func _man(man: Dictionary, o: Vector2, scale_by: float) -> void:
	var fade := tint if kind=="deep" else 1.0
	if fade<=0: return
	var at: Vector2 = man.at+o
	if man.far: at += Vector2(view.x*.25-40,0)
	at.y += sin(clock*.8+man.phase)*3
	if at.x<-20 or at.x>404 or at.y<-40 or at.y>256: return
	var frame := int(clock*2.4+man.phase)%4
	var box := Rect2((at-Vector2(9,12)*scale_by).round(),(Vector2(18,30)*scale_by).round())
	if kind=="surface":
		draw_texture_rect_region(tex["man_%d" % man.kind],Rect2(at.round()-Vector2(9,6),Vector2(18,12)),Rect2(frame*18,0,18,12),Color(1,1,1,.9))
		draw_rect(Rect2(at.round()+Vector2(-9,5),Vector2(18,1)),Color("7fb9b488"))
		return
	# Every one of them still wears the end of a rope.
	var knot := at+Vector2(0,7*scale_by)
	var last := knot
	for i in 7:
		var next := knot+Vector2(sin(clock*.7+man.phase+i*.7)*i*1.7,(i+1)*8*scale_by)
		draw_line(last,next,Color(.72,.62,.42,(.45-i*.05)*fade*scale_by),1)
		last = next
	draw_texture_rect_region(tex["man_%d" % man.kind],box,Rect2(frame*18,0,18,30),Color(1,1,1,fade*(.95 if not man.far else .4)))

func _sky(o: Vector2) -> void:
	var top := [Color("e8b98a"),Color("26334f")] if kind=="bay" else [Color("4a3f5e"),Color("131d33")]
	var low := [Color("f3dca9"),Color("4d5a78")] if kind=="bay" else [Color("d98a62"),Color("2f3f5c")]
	var n := 0.0 if kind!="surface" else 1.0
	var line := o.y
	for y in range(0,ceili(line),4):
		var t := clampf(y/maxf(line,1),0,1)
		draw_rect(Rect2(0,y,384,minf(4,line-y)),(top[int(n)] as Color).lerp(low[int(n)],t*t))
	if kind=="surface":
		for i in 40: draw_rect(Rect2(hash(i*7919)%384,hash(i*104729+5)%int(maxf(line-10,1)),1,1),Color(1,1,.9,.35+.35*sin(clock+i)))
		draw_circle(Vector2(306,line-74),11,Color("f4e6bd"))
		draw_circle(Vector2(301,line-77),10,Color("1c2842"))
	for i in 26:
		var x := fposmod(i*43+clock*(4+i%4)-view.x,400)-10
		draw_rect(Rect2(x,line+roundf(sin(clock*1.5+i)*1.5),14+i%9,1),Color(1,.95,.8,.55 if kind!="surface" else .28))
	draw_rect(Rect2(0,line+2,384,2),Color(1,1,1,.12))

func _rays(o: Vector2) -> void:
	if kind=="surface": return
	var strength := (1-smoothstep(120,360,view.y))*(1-night*.75)*(1-tint)
	if strength<=0: return
	for i in 7:
		var x := i*88-view.x*.7+sin(clock*.25+i*1.7)*16
		var width := 14+i%3*9
		draw_colored_polygon(PackedVector2Array([Vector2(x,maxf(0,o.y)),Vector2(x+width,maxf(0,o.y)),Vector2(x+width-70,240),Vector2(x-96,240)]),Color(1,1,.85,.055*strength))

func _seabed(o: Vector2) -> void:
	for x in range(0,384,4):
		var y := ground(x+view.x)+o.y
		if y>230: continue
		draw_rect(Rect2(x,roundf(y),4,240-y),Color("b99a6b").lerp(Color("355a62"),.55))
		draw_rect(Rect2(x,roundf(y),4,2),Color("d6be8b").lerp(Color("4f8286"),.4))
		if (x/4+int(view.x/4))%7==0: draw_rect(Rect2(x,roundf(y)+7+(x*7)%20,3,1),Color("28505a"))
	for i in 15:
		var x := 232.0+i*28
		var at := Vector2(x,ground(x)+3)+o
		if at.x<-30 or at.x>420: continue
		if i%3!=2: draw_texture(tex["coral_%d" % (i%3 if i%5 else 2)],(at-Vector2(18,33)).round(),Color(.85,.95,.95))
		else:
			for j in 4:
				var last := at+Vector2(j*5-8,0)
				for k in 6:
					var next := last+Vector2(sin(clock*1.1+k*.6+j)*1.6,-6)
					draw_line(last,next,Color("3f7a58") if j%2 else Color("58956a"),2)
					last = next
	for shell: Dictionary in oysters:
		if shell.got: continue
		var picture: Texture2D = tex.oyster_big if shell.big else tex.oyster
		var at: Vector2 = shell.at+o
		draw_texture(picture,(at-Vector2(picture.get_width()/2.0,picture.get_height()-3)).round())
		var wink := fposmod(clock*.7+shell.id*.37,1)
		if wink<.12: draw_rect(Rect2((at+Vector2(-1,-6)).round(),Vector2(2,2)),Color("fff3d8"))

func _dock(o: Vector2) -> void:
	if view.y>140 or kind=="surface": return
	var y := o.y
	for x in [26,78,128,172]: draw_rect(Rect2(x+o.x,y-12,5,120),Color("5d4030").lerp(_water(40),.35))
	draw_rect(Rect2(o.x,y-15,182,5),Color("a9794c"))
	draw_rect(Rect2(o.x,y-15,182,1),Color("d9ae74"))
	draw_rect(Rect2(o.x,y-10,182,2),Color("5d4030"))
	for x in range(0,182,9): draw_rect(Rect2(x+o.x,y-14,1,4),Color("7c5638"))
	if kind=="bay":
		for x in range(int(o.x),int(o.x)+182,6): draw_rect(Rect2(x,y+3,4,1),Color("cfeee655"))
	if not holder_hide and tex.has(holder):
		draw_texture_rect_region(tex[holder],Rect2((holder_at+o-Vector2(8,23)).round(),Vector2(16,24)),Rect2(0,48,16,24))

## Ropes let down by people who have decided to answer. A held one pulls straight.
func _lines(o: Vector2) -> void:
	for i in 34:
		var x := 14+i*21.0+(i*i*13)%11
		var end := minf(680+falling-(i*37)%120,760+(i*97)%330)
		var last := Vector2(x,view.y-10)+o
		var y := view.y-10
		while y<minf(end,view.y+230):
			y += 14
			var next := Vector2(x+sin(clock*.8+i+y*.02)*5,minf(y,end))+o
			draw_line(last,next,Color(.86,.74,.52,.30+.35*(i%2)),1)
			last = next
	for at: Vector2 in held:
		draw_line(Vector2(at.x,view.y-10)+o,at+Vector2(0,6)+o,Color("6e5132"),2)
		draw_line(Vector2(at.x,view.y-10)+o,at+Vector2(0,6)+o,Color("dcb983"),1)

func _draw_rope(o: Vector2) -> void:
	for i in rope.size()-1:
		var a := rope[i]+o
		var b := rope[i+1]+o
		if maxf(a.y,b.y)<-20 or minf(a.y,b.y)>236: continue
		draw_line(a,b,Color("6e5132"),2)
		draw_line(a,b,Color("dcb983"),1)
	if loose: draw_circle(rope[0]+o,1.5,Color("f1dcae"))

func _bob(o: Vector2) -> void:
	if ship_on:
		var at := (ship+o).round()+Vector2(0,roundf(sin(clock*.8)*1.5))
		for i in 3: draw_texture_rect_region(tex["diver_%d" % (i+1)],Rect2(at+Vector2(-62+i*26,-45),Vector2(16,24)),Rect2(0,24,16,24),Color("9aa4c2"))
		draw_texture_rect(tex.boat,Rect2(at-Vector2(106,140),Vector2(212,158)),false,Color("8a95b4"))
		for i in 4: draw_circle(at+Vector2(-66,-36),2+i*7,Color(1,.78,.4,.13))
		draw_rect(Rect2(at+Vector2(-68,-39),Vector2(4,5)),Color("ffd98c"))
	var me := (pos+o).round()+Vector2(0,roundf(sin(clock*1.3)*2))
	draw_texture_rect_region(tex.thani_up,Rect2(me-Vector2(9,7),Vector2(18,14)),Rect2(int(clock*3)%4*18,0,18,14))
	draw_rect(Rect2(me+Vector2(-11,6),Vector2(22,1)),Color("a9d3c8"))

func _hud(o: Vector2) -> void:
	if kind=="bay":
		draw_rect(Rect2(112,7,160,8),Color("10222ab0"))
		var length := 156*breath
		for x in range(0,int(length),6):
			draw_rect(Rect2(114+x,9,minf(6,length-x),4),Color("c39a63") if breath>.3 else Color("c4694e"))
			draw_rect(Rect2(114+x+3,9,1,4),Color("8d673f"))
		draw_string(FONT,Vector2(112,30),tr("The song"),HORIZONTAL_ALIGNMENT_CENTER,160,17,Color("fff3d8"))
		draw_texture(tex.oyster,Vector2(300,8))
		draw_string(FONT,Vector2(316,17),str(found),HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("fff3d8"))
	var key := near()
	var text := ""
	if key=="oyster": text = "Prise it loose"
	elif key!="":
		for point: Dictionary in points:
			if point.id==key: text = point.label
	elif allow_haul and (kind!="bay" or found>0 or breath<.6): text = "Tug the line"
	if text!="":
		var at := (pos+o+Vector2(0,-20)).round()
		var width := FONT.get_string_size(tr(text),HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+12
		at.x = clampf(at.x,width/2+4,380-width/2)
		draw_rect(Rect2(at-Vector2(width/2,14),Vector2(width,18)),Color("10222ad0"))
		draw_string(FONT,at-Vector2(width/2-6,0),tr(text),HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("ebce9a"))
		if text=="Tug the line":
			for i in 3: draw_rect(Rect2(at+Vector2(-9+i*7,6),Vector2(4,3)),Color("ebce9a") if i<pull_count else Color("5c6d6d"))

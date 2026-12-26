extends Node2D
## One place. A subclass says how big it is, paints it, and says what can happen there.
## What is shared by all of them lives here: doors, distant lights, the old man, and what each carried thing does.
const HUES := {"sea":"6fc6d4","white":"fffdf4","majlis":"e0604e","desert":"f2a04c","noon":"fff09c","washing":"a9cbe6","sky":"8a86ee","stairs":"9dbcff","boat":"46a39a","alley":"dba45c","garden":"86d072","shore":"f0a86e","deep":"ffd98c","grove":"5f9a86","wedding":"f58fb0","city":"c4d4e6","flat":"b8c8dc","marks":"fff3d8","morning":"ffe2a0"}
## A mark over each door, so that no two are told apart by colour alone.
const MARKS := {"sea":"..... .#.#. #.#.# ..... #####","white":".###. #...# #...# #...# .###.","majlis":"##### #...# #...# #...# #####","desert":"..#.. ..#.. .#.#. .#.#. #####","noon":"#.#.# .###. ##### .###. #.#.#","washing":"##### .#.#. .#.#. .#.#. .....","sky":"##### .#.#. .#.#. ..#.. ..#..","stairs":"....# ...## ..### .#### #####","boat":"..#.. ..##. ..#.. ##### .###.","alley":"..#.. ..#.. ##### ..#.. ..#..","garden":"..#.. .###. ##### ..#.. ..#..","shore":"..... .###. ##### ..... #####","grove":"#.#.# #.#.# #.#.# #.#.# #.#.#","wedding":"#...# ..#.. #...# ..#.. #...#","city":"..##. #.##. ##### ##### #####","flat":"##### #.#.# ##### #.#.# #####"}
const FOLK := ["man_white","woman_blue","man_elder","woman_red","man_sand","woman_olive","boy_cream","woman_green"]
var game: Node
var world: Node2D
var things: Array = []
var ways: Array = []
var t := 0.0
var size := Vector2(384,216)
var solids: Array = []
var arrive := Vector2(192,180)
var tone := Color.WHITE
var tile := ""
## 0 is the ordinary bed of sound, 1 is silence.
var hush := 0.0
## How far the picture leans away from the child.
var look := Vector2.ZERO
var _over: Node2D
var _glow: Node2D
var _kept := {}

func zone_data(id: String) -> Dictionary:
	return {"id":"dream_"+id,"kind":"dream","size":[size.x,size.y],"ground":"res://assets/deep/blank.png","solids":solids,"markers":{},"doors":[],"props":[]}

func _ready() -> void:
	z_index = -1
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_over = Node2D.new()
	_over.z_index = 30
	_over.draw.connect(func(): over(_over))
	add_child(_over)
	_glow = Node2D.new()
	_glow.z_index = 31
	var plain := CanvasItemMaterial.new()
	plain.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_glow.material = plain
	_glow.draw.connect(func():
		_ways_glow(_glow)
		glow(_glow)
		_shared_glow(_glow))
	add_child(_glow)

# ---- what a place overrides
func furnish() -> void: pass
func tick(_delta: float) -> void: pass
func paint() -> void: pass
func over(_on: Node2D) -> void: pass
func glow(_on: Node2D) -> void: pass
## Where something still waits to be found. The shell, the shadow and the old man all go by this.
func secrets() -> Array: return []
## Those, and whoever could be brought home with what you have by now.
func waiting() -> Array:
	return secrets()+([soul_one.position] if is_instance_valid(soul_one) and not _freed and game.has(game.SOULS[game.place_id()][1]) else [])

# ---- one person, lost here, who wants one thing

var soul_one: Sprite2D
var _freed := false
func soul(at: Vector2) -> void:
	var id: String = game.place_id()
	if id in game.save.data.home: return
	soul_one = person(game.SOULS[id][0],at,3)
	soul_one.self_modulate = Color(.55,.6,.78)

func _soul_tick(delta: float) -> void:
	if not is_instance_valid(soul_one): return
	var at := me()
	var gap := at.distance_to(soul_one.position)
	if _freed:
		soul_one.position.y -= delta*20
		soul_one.frame_coords = Vector2i([1,2,3,2][int(t*6)%4],3)
		soul_one.modulate.a -= delta*.2
		if soul_one.modulate.a<=0: soul_one.queue_free()
		return
	if gap>34 or game.mode!="play":
		soul_one.frame_coords.y = 3
		return
	var need: String = game.SOULS[game.place_id()][1]
	if not game.holding(need):
		game.hud.wants(need)
		return
	hush = maxf(hush,.6)
	soul_one.frame_coords.y = way_to(soul_one.position,at)
	soul_one.self_modulate = Color(.55,.6,.78).lerp(Color.WHITE,clampf(game.still/1.4,0,1))
	if game.still>1.4:
		_freed = true
		game.bring_home(game.place_id())

func mark(on: Node2D, to: String, at: Vector2) -> void:
	if not MARKS.has(to): return
	var rows: PackedStringArray = MARKS[to].split(" ")
	for y in 5:
		for x in 5:
			if rows[y][x]=="#":
				box(at.x-4+x*2,at.y-9+y*2,2,2,Color(.08,.05,.08,.75),on)
	for y in 5:
		for x in 5:
			if rows[y][x]=="#": box(at.x-5+x*2,at.y-10+y*2,2,2,Color(str(HUES[to])).lerp(Color.WHITE,.45),on)

## Something was just picked up here.
func found() -> void:
	if is_instance_valid(elder) and _elder!="leave": _elder = "leave"

# ---- light

static var _soft: Dictionary = {}
## Round light that fades to nothing, in small steps, with no edge.
static func soft() -> GradientTexture2D:
	if not _soft.has("round"):
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0,.25,.55,1])
		g.colors = PackedColorArray([Color(1,1,1,1),Color(1,1,1,.55),Color(1,1,1,.18),Color(1,1,1,0)])
		var made := GradientTexture2D.new()
		made.gradient = g
		made.fill = GradientTexture2D.FILL_RADIAL
		made.fill_from = Vector2(.5,.5)
		made.fill_to = Vector2(1,.5)
		made.width = 48
		made.height = 48
		_soft.round = made
	return _soft.round

func halo(on: Node2D, at: Vector2, r: float, colour: Color, flat := 1.0) -> void:
	on.draw_texture_rect(soft(),Rect2(at.x-r,at.y-r*flat,r*2,r*2*flat),false,colour)

## Draws in the ordinary order of things standing on the ground: over the wall behind, under a child in front.
func lantern(at: Vector2, painter: Callable) -> Node2D:
	var one := Node2D.new()
	one.position = at+Vector2(0,.5)
	var plain := CanvasItemMaterial.new()
	plain.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	one.material = plain
	one.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
	one.draw.connect(func():
		if not seen(at,90): return
		one.draw_set_transform(-one.position)
		painter.call(one))
	world.zone.get_node("Foreground").add_child(one)
	lanterns.append(one)
	return one
var lanterns: Array = []

## An open doorway with somewhere else behind it.
func doorway_light(on: Node2D, at: Vector2, hue: Color, wide: float, high: float, a := 1.0) -> void:
	for j in int(high):
		var up := j/high
		box(at.x-wide/2,at.y-1-j,wide,1,Color(hue.lerp(Color.WHITE,.34*(1-absf(up-.45)*1.6)),a*lerpf(1.0,.72,up)),on)
	var spread := wide*.75
	on.draw_polygon(PackedVector2Array([at+Vector2(-wide/2,0),at+Vector2(wide/2,0),at+Vector2(wide/2+spread,wide*1.7),at+Vector2(-wide/2-spread,wide*1.7)]),PackedColorArray([Color(hue,.42*a),Color(hue,.42*a),Color(hue,0),Color(hue,0)]))
	halo(on,at+Vector2(0,2),wide*1.7,Color(hue,.3*a),.5)

# ---- doors: always the same doorway, lit in the colour of wherever it leads

## kind: door, small (only for somebody small), hidden (only by lamplight), static (only with static)
func way(to: String, at: Vector2, kind := "door", land := Vector2.INF) -> void:
	ways.append({"to":to,"at":at,"kind":kind,"land":land,"armed":false})
	if kind=="hidden": return
	sprite("dream/door_small" if kind=="small" else "dream/door",at)
	lantern(at,func(on): _way_fill(on,to,at,kind))

func _way_fill(on: Node2D, to: String, at: Vector2, kind: String) -> void:
	var hue := Color(str(HUES.get(to,"ffffff")))
	if kind=="static": noise(on,Rect2(at.x-8,at.y-32,16,31))
	elif kind=="small": doorway_light(on,at,hue,8,13)
	else:
		doorway_light(on,at,hue,16,31)
		mark(on,to,at-Vector2(0,42))

func open_way(one: Dictionary) -> bool:
	match one.kind:
		"small": return game.holding("small")
		"hidden": return game.holding("lamp")
		"static": return game.holding("static")
	return true

func landing(from: String) -> Vector2:
	for one: Dictionary in ways:
		if one.to==from: return (one.at+Vector2(0,24)).clamp(Vector2(10,16),size-Vector2(10,8))
	return Vector2.INF

func _ways_tick() -> void:
	var at := me()
	for one: Dictionary in ways:
		var d: Vector2 = at-one.at
		if absf(d.x)>20 or absf(d.y)>20: one.armed = true
		elif one.armed and absf(d.x)<8 and d.y>-5 and d.y<6 and open_way(one):
			one.armed = false
			game.pass_to(one.to,one.land)
			return
		elif one.kind in ["small","static"] and absf(d.x)<16 and absf(d.y)<16 and not open_way(one): game.hud.wants(one.kind)

func _ways_glow(on: Node2D) -> void:
	var v := view()
	for one: Dictionary in ways:
		var at: Vector2 = one.at
		var hue := Color(str(HUES.get(one.to,"ffffff")))
		var shows: float = 1.0
		if one.kind=="hidden": shows = 1.0 if game.holding("lamp") and at.distance_to(me())<120 else 0.0
		if shows<=0: continue
		if not v.grow(60).has_point(at):
			# Something is lit, a long way off, over there.
			var d := v.get_center().distance_to(at)
			if d<1000 and one.kind!="small":
				var edge := at.clamp(v.position+Vector2(3,3),v.end-Vector2(3,3))
				halo(on,edge,40,Color(hue,.55*(1.0-d/1000.0)*(.75+.25*sin(t*1.3+at.x))))
			continue
		if one.kind=="hidden": on.draw_rect(Rect2(at.x-9,at.y-34,18,34),Color(hue,.7),false,1)
		halo(on,at-Vector2(0,8 if one.kind=="small" else 16),18 if one.kind=="small" else 38,Color(hue,.16))

# ---- the old man. Always further off, always with his back to you, always beside what you have not found.

var elder: Sprite2D
var _elder := ""       # stand, leave, lead
var _elder_goal := Vector2.INF
var _elder_met := false

func elder_at(at: Vector2, how := "stand") -> void:
	if is_instance_valid(elder): elder.queue_free()
	elder = person("man_elder",at,3)
	_elder = how
	_elder_met = false

func _elder_tick(delta: float) -> void:
	if not is_instance_valid(elder): return
	var at := me()
	var gap := at.distance_to(elder.position)
	if not _elder_met and seen(elder.position,-10):
		_elder_met = true
		game.save.data.met += 1
		game.sfx("frag_%d" % (game.save.data.met%5),-13)
	var step := Vector2.ZERO
	match _elder:
		"stand":
			if gap<58 and _elder_met: _elder = "leave"
		"lead":
			if elder.position.distance_to(_elder_goal)<26: _elder = "stand"
			elif gap<120: step = (_elder_goal-elder.position).normalized()*46
		"leave":
			step = Vector2(0,-34)
			elder.modulate.a -= delta*.3
			if elder.modulate.a<=0: elder.queue_free()
	elder.position += step*delta
	# His face is never seen: going down or sideways he is only ever a back.
	elder.frame_coords = Vector2i([1,2,3,2][int(t*6)%4] if step!=Vector2.ZERO else 0,3)

func lost_thing(from: Vector2) -> Vector2:
	var goal := nearest_secret(from)
	if goal!=Vector2.INF: return goal
	var best := Vector2.INF
	for one: Dictionary in ways:
		if one.kind=="door" and not one.to in game.save.data.seen and (best==Vector2.INF or from.distance_to(one.at)<from.distance_to(best)): best = one.at
	return best

# ---- sitting with something in your hands

var resting := ""
var _rest := 0.0
var reveal := 0.0

## Called once each time the child has sat still long enough.
func rest(id: String) -> void:
	resting = id if id!="" else "none"
	_rest = 0.0
	match resting:
		"none":
			var goal := lost_thing(me())
			if goal==Vector2.INF: return
			if is_instance_valid(elder):
				_elder = "lead"
				_elder_goal = goal
				return
			elder_at(me()+(goal-me()).limit_length(70)+Vector2(0,-6),"lead")
			elder.modulate.a = 0
			create_tween().tween_property(elder,"modulate:a",1.0,2.0)
			_elder_goal = goal
		"lamp": reveal = 9.0
		"shell": game.sfx("frag_%d" % (randi()%5),-8,.5)
		"perfume": game.sfx("her",-16)
		"cup": game.sfx("pour",-12)
		"static": game.sfx("creak",-10,.6)

## The moment the child sits: the ground answers, always.
func settle() -> void:
	_settled = 0.0
	game.sfx("frag_%d" % (int(t)%5),-22,.5)
var _settled := INF

func stop_resting() -> void: resting = ""

func _rest_tick(delta: float) -> void:
	_settled += delta
	reveal = maxf(0,reveal-delta)
	if resting=="": return
	_rest += delta
	if not game.dreaming or game.place_id()=="deep" or game.mode!="play": return
	if resting=="wet" and _rest>4.5 and game.place_id()!="sea": game.pass_to("sea",Vector2(690,606))
	elif resting=="static" and _rest>4:
		var open: Array = ["white","majlis","desert","noon","washing","sky","boat","alley","garden","grove","wedding"].filter(func(one): return one!=game.place_id())
		var fresh: Array = open.filter(func(one): return not one in game.save.data.seen)
		if fresh.is_empty(): fresh = open
		game.pass_to(fresh[randi()%fresh.size()])

func _rest_paint() -> void:
	if _settled<2.4:
		for i in 2:
			var r := _settled*26-i*9
			if r>0: draw_arc(me(),r,0,TAU,36,Color(1,1,.92,.5*(1-_settled/2.4)),1)
	if resting=="": return
	var at := me()
	var a := clampf(_rest/2.5,0,1)
	match resting:
		"wet":
			for i in 5: draw_circle(at,(_rest*16+i*6),Color(.1,.32,.42,.16*a))
			for i in 3: draw_arc(at,fmod(_rest*14+i*18,54),0,TAU,32,Color(.7,1,1,.3*a),1)
		"cup":
			# Somebody comes and sits with you. At the fire, others already have.
			if game.place_id()=="desert" and game.place.company>0: return
			var there := at+Vector2(0,26)
			folk(self,"man_elder" if game.place_id()=="garden" else FOLK[absi(hash(at.round()))%FOLK.size()],there,3,a*.75,true)
			draw_texture(tex("dream/cup"),at+Vector2(9,9),Color(1,1,1,a))
		"cloth":
			for i in 9:
				var angle := i*TAU/9+.2
				folk(self,"man_white",at+Vector2(cos(angle)*42,sin(angle)*28),way_to(Vector2(cos(angle),sin(angle)),Vector2.ZERO),a*.8,false)
		"small":
			for i in 14:
				var angle := i*2.4
				var gap := lerpf(90,20+i%4*7,a)
				var p := at+Vector2(cos(angle)*gap,sin(angle)*gap*.6)
				box(p.x,p.y-5,2,4,Color(.96,.94,.88,a))
				box(p.x,p.y-7,2,2,Color(.6,.4,.3,a))
		"donkey":
			# The bell: a line of light toward the nearest door not yet opened.
			var goal := lost_thing(at)
			if goal!=Vector2.INF:
				var d := goal-at
				for i in 14:
					var far := fposmod(_rest*26+i*13,182)
					if far<d.length(): box(at.x+d.normalized().x*far,at.y+d.normalized().y*far,2,2,Color(1,.86,.5,a*(1-far/182)))
			for i in 3: draw_arc(at,fmod(_rest*30+i*22,66),0,TAU,36,Color(1,.86,.5,.35*a*(1-fmod(_rest*30+i*22,66)/66)),1)
		"perfume":
			for i in 26:
				if i>_rest*5: break
				var p := at+Vector2(cos(i*2.4)*(8+i*2),sin(i*2.4)*(6+i*1.4))
				box(p.x,p.y-3,1,4,"4d7a4d")
				box(p.x-1,p.y-5,3,3,["e98aa0","f3b6c1","fbe6e4","d9647f"][i%4])
		"static": noise(self,Rect2(at.x-_rest*30,at.y-_rest*17,_rest*60,_rest*30),.3+a*.4)

# ---- what a carried thing does as you walk

var prints: Array = []
var petals: Array = []
var _stride := Vector2.INF
var _call := 0.0
var _shade := Vector2.INF

func _carried(delta: float) -> void:
	if not game.dreaming: return
	var at := me()
	if game.holding("wet"):
		if _stride==Vector2.INF or at.distance_to(_stride)>9:
			_stride = at
			prints.append(at.round())
			if prints.size()>90: prints.pop_front()
	elif not prints.is_empty(): prints.clear()
	# Petals fall behind whoever carries the flowers. She follows them.
	if game.holding("perfume"):
		if petals.is_empty() or at.distance_to(petals[-1])>13: petals.append(at+Vector2(randi_range(-4,4),randi_range(-3,3)))
		if petals.size()>60: petals.pop_front()
	elif not petals.is_empty(): petals.clear()
	var goal := lost_thing(at)
	if game.holding("shell") and goal!=Vector2.INF:
		_call -= delta
		if _call<0:
			var gap := at.distance_to(goal)
			_call = clampf(gap/160.0,.5,3.0)
			game.sfx("knock",-12-minf(16,gap/30.0),1.5+(at.y-goal.y)/1400.0)
	if game.holding("shadow") and goal!=Vector2.INF and game.still>.8:
		_shade = (at if _shade==Vector2.INF else _shade).move_toward(goal,delta*46)
	else: _shade = Vector2.INF

func nearest_secret(from: Vector2) -> Vector2:
	var best := Vector2.INF
	for spot: Vector2 in waiting():
		if best==Vector2.INF or from.distance_to(spot)<from.distance_to(best): best = spot
	return best

## With the pearl in your hand, everyone who used to be here is here.
func _absent(on: Node2D) -> void:
	if not game.holding("pearl") or game.place_id()=="deep": return
	var v := view().grow(20)
	for y in range(int(v.position.y/70),int(v.end.y/70)+1):
		for x in range(int(v.position.x/84),int(v.end.x/84)+1):
			var h := absi(hash(Vector2i(x,y)*7+Vector2i(3,world.zone_id.length())))
			if h%5>1: continue
			var p := Vector2(x*84+h/7%60,y*70+h/11%50+20)
			if p.x>size.x-8 or p.y>size.y-8 and game.dreaming: continue
			folk(on,FOLK[h/13%FOLK.size()],p,way_to(p,me()) if p.distance_to(me())<54 else h/17%4,.34+.08*sin(t+h%9),h%3==0)

func _shared_glow(on: Node2D) -> void:
	_glints(on)
	_absent(on)
	if reveal>0:
		for i in 5: on.draw_circle(me()-Vector2(0,8),20+i*26*minf(1,9-reveal),Color(1,.85,.5,.05*minf(1,reveal)))
	if not is_instance_valid(game.duwais): return
	var p: Vector2 = game.duwais.position
	for i in 3: on.draw_circle(p-Vector2(0,11),9+i*7+sin(t*2+i),Color(1,.55,.7,.07))
	box(p.x-2,p.y-19,1,1,Color(1,.82,.4),on)
	box(p.x+1,p.y-19,1,1,Color(1,.82,.4),on)
	for i in 6: box(p.x-9+(i*7)%19,p.y-1+i%3,2,2,Color(.95,.55,.66,.9),on)

# ---- the television, which should not be here

## What has not been found glints, even from out of sight. What only comes to somebody who
## stands still draws a ring that closes round you for as long as you do.
var patient: Array = []
func _glints(on: Node2D) -> void:
	if not game.dreaming or game.mode!="play": return
	var v := view()
	var at := me()
	for goal: Vector2 in waiting():
		var beat := pow(maxf(0,sin(t*2.1+goal.x)),6)
		var gap := v.get_center().distance_to(goal)
		var spot := (goal-Vector2(0,10)).clamp(v.position+Vector2(7,7),v.end-Vector2(7,7)).round()
		if gap<760 and beat>.05:
			var long := roundf(2+beat*4)
			var ink := Color(1,1,.92,beat*.9)
			var dark_edge := Color(.2,.12,.1,beat*.5)
			box(spot.x-long,spot.y+1,long*2+1,1,dark_edge,on)
			box(spot.x-long,spot.y,long*2+1,1,ink,on)
			box(spot.x,spot.y-long,1,long*2+1,ink,on)
		if goal in patient and at.distance_to(goal)<104:
			var shut := smoothstep(0,2.4,game.still)
			var a := .16+.5*shut if shut<1 else maxf(0,.66-(game.still-2.4)*.5)
			var reach := lerpf(66+sin(t*2)*3,13,shut)
			for i in 40:
				var way_round := i*TAU/40+t*.2
				var p := at-Vector2(0,4)+Vector2(cos(way_round)*reach,sin(way_round)*reach*.6)
				box(p.x,p.y+1,2,1,Color(.2,.12,.1,a*.6),on)
				box(p.x,p.y,2,1,Color(1,1,.92,a),on)

var _tvs: Array = []

func television(at: Vector2, picture := "") -> void:
	sprite("dream/tv",at)
	lantern(at,func(on): _tv_glow(on,_tvs.filter(func(one): return one[0]==at)[0]))
	_tvs.append([at,picture])
	thing("tv",at+Vector2(0,8),func():
		if game.dreaming and game.place_id()!="majlis": game.pass_to("majlis")
		else: game.sfx("knock",-14),24)

func _tv_glow(on: Node2D, one: Array) -> void:
	var at: Vector2 = one[0]
	if not seen(at,60): return
	var r := Rect2(at.x-20,at.y-34,34,24)
	var picture: String = "you" if game.save.data.tv or game.forced=="tv" else one[1]
	if picture=="you":
		on.draw_rect(r,Color("4a4f58"))
		box(r.position.x,r.position.y+14,34,10,"6a6f78",on)
		folk(on,"",Vector2(r.position.x+17,r.position.y+23),3,.9,false)
	elif picture=="him":
		# Somebody very old, asleep, a long way from here.
		on.draw_rect(r,Color("2a3140"))
		box(r.position.x+3,r.position.y+12,28,8,"6f7f92",on)
		on.draw_texture_rect_region(tex("dream/elder_lying"),Rect2(r.position.x+1,r.position.y,32,24),Rect2(0,0,32,24))
	elif picture=="sea":
		on.draw_rect(r,Color("2b4650"))
		for i in 9: box(r.position.x+fposmod(i*13+t*4,28),r.position.y+3+i*2.4,5,1,Color(.7,.9,.95,.5),on)
	else: noise(on,r)
	halo(on,at-Vector2(0,16),58+(0.0 if game.settings.values.calm else sin(t*13)*1.5),Color(.7,.8,1,.16))

func noise(on: Node2D, r: Rect2, a := 1.0) -> void:
	on.draw_rect(r,Color(.44,.45,.47,a))
	var rng := RandomNumberGenerator.new()
	rng.seed = Time.get_ticks_msec()/(400 if game.settings.values.calm else 60)
	for i in mini(420,int(r.size.x*r.size.y/5.5)):
		var shade := rng.randf_range(.25,.75) if game.settings.values.calm else rng.randf()
		on.draw_rect(Rect2(r.position.x+rng.randi_range(0,maxi(0,int(r.size.x)-2)),r.position.y+rng.randi_range(0,maxi(0,int(r.size.y)-1)),2,1),Color(shade,shade,shade,a))

# ---- every frame

func _process(delta: float) -> void:
	t += delta
	if is_instance_valid(world.player):
		_carried(delta)
		_rest_tick(delta)
		_elder_tick(delta)
		_soul_tick(delta)
		if game.dreaming and game.mode=="play": _ways_tick()
	queue_redraw()
	_over.queue_redraw()
	_glow.queue_redraw()
	for one: Node2D in lanterns:
		if is_instance_valid(one): one.queue_redraw()

func _draw() -> void:
	if tile!="":
		var v := view().grow(4)
		var from := (v.position/256).floor()*256
		draw_texture_rect(tex(tile),Rect2(from,v.end-from),true)
	paint()
	for one: Vector2 in prints:
		box(one.x-3,one.y-1,2,3,Color(.1,.3,.4,.6))
		box(one.x+1,one.y+1,2,3,Color(.1,.3,.4,.6))
	# Something is stepping where you stepped.
	for i in maxi(0,prints.size()-26):
		var one: Vector2 = prints[i]
		box(one.x-5,one.y-2,4,7,Color(.02,.12,.18,.55))
		box(one.x+2,one.y,4,7,Color(.02,.12,.18,.55))
	for i in petals.size(): box(petals[i].x,petals[i].y,2,2,["e98aa0","f3b6c1","fbe6e4","d9647f"][i%4])
	if _shade!=Vector2.INF:
		box(_shade.x-4,_shade.y-2,8,3,Color(0,0,0,.45))
		box(_shade.x-2,_shade.y-14,5,12,Color(0,0,0,.45))
	_rest_paint()

# ---- tools

func box(x: float, y: float, w: float, h: float, colour: Variant, on: Node2D = null) -> void:
	(self if on==null else on).draw_rect(Rect2(x,y,w,h),colour if colour is Color else Color(str(colour)))

func tex(path: String) -> Texture2D:
	if not _kept.has(path): _kept[path] = load("res://assets/%s.png" % path)
	return _kept[path]

func me() -> Vector2: return world.player.position
func view() -> Rect2: return world.view()
func seen(at: Vector2, margin := 14.0) -> bool: return view().grow(margin).has_point(at)
func nights() -> int: return game.save.data.nights

## `ready`: no prompt is shown until it would do something.
func thing(id: String, at: Vector2, act: Callable, reach := 24.0, ready := Callable()) -> void:
	things.append({"id":id,"at":at,"act":act,"reach":reach,"ready":ready})

func drop(id: String) -> void:
	things = things.filter(func(one): return one.id!=id)

func sprite(path: String, at: Vector2, columns := 1, rows := 1, cell := Vector2i.ZERO) -> Sprite2D:
	var one := Sprite2D.new()
	one.texture = tex(path)
	one.hframes = columns
	one.vframes = rows
	one.frame_coords = cell
	one.position = at
	one.centered = false
	one.offset = Vector2(-floorf(one.texture.get_width()/float(columns)/2.0),-one.texture.get_height()/float(rows))
	world.zone.get_node("Foreground").add_child(one)
	return one

func block(x: float, y: float, w: float, h: float) -> void: solids.append([x,y,w,h])

## Darkness, except round the given points.
func dark(on: Node2D, lights: Array, deep := .86, colour := Color(0,.01,.03)) -> void:
	var v := view()
	var shade := Color(colour,deep)
	var half_shade := Color(colour,deep*.5)
	for row in range(int(v.position.y)-2,int(v.end.y)+2,3):
		var spans: Array = []
		var soft: Array = []
		for light: Array in lights:
			var dy: float = row+1.5-light[0].y
			var r: float = light[1]+sin(t*3)*1.5
			if absf(dy)<r:
				var half := roundf(sqrt(r*r-dy*dy)/3)*3
				spans.append(Vector2(light[0].x-half,light[0].x+half))
			r *= .8
			var inner := roundf(sqrt(r*r-dy*dy)/3)*3 if absf(dy)<r else 0.0
			soft.append(Vector2(light[0].x-inner,light[0].x+inner))
		_gaps(on,row,spans,v,shade-Color(0,0,0,half_shade.a))
		_gaps(on,row,soft.filter(func(one): return one.x<one.y),v,half_shade)

func _gaps(on: Node2D, row: int, spans: Array, v: Rect2, shade: Color) -> void:
	spans.sort_custom(func(a,b): return a.x<b.x)
	var x := v.position.x
	for span: Vector2 in spans:
		if span.x>x: box(x,row,minf(span.x,v.end.x)-x,3,shade,on)
		x = maxf(x,span.y)
	if v.end.x>x: box(x,row,v.end.x-x,3,shade,on)

## A person standing still: sheet rows are south, west, east, north.
func person(art: String, at: Vector2, way_faced := 0) -> Sprite2D:
	return sprite("npc/"+art,at,4,4,Vector2i(0,way_faced))

func seated(art: String, at: Vector2, way_faced := 0) -> Sprite2D:
	return sprite("dream/seated_"+art,at,4,1,Vector2i(way_faced,0))

## A person drawn, not placed. An empty name is the child.
func folk(on: Node2D, art: String, at: Vector2, row: int, a: float, sit: bool, big := 1.0) -> void:
	var from := Rect2(0,row*24,16,24)
	var path := "sprites/child" if art=="" else "npc/"+art
	if sit and ResourceLoader.exists("res://assets/dream/seated_%s.png" % art):
		from = Rect2(row*16,0,16,24)
		path = "dream/seated_"+art
	on.draw_texture_rect_region(tex(path),Rect2(at.x-8*big,at.y-24*big,16*big,24*big),from,Color(1,1,1,a))

static func way_to(from: Vector2, to: Vector2) -> int:
	var d := to-from
	if absf(d.x)>absf(d.y): return 1 if d.x<0 else 2
	return 0 if d.y>0 else 3

## Smooth random height over the ground, 0 to 1, the same every time.
static func rise(at: Vector2, scale_by: float) -> float:
	var p := at/scale_by
	var i := p.floor()
	var f := p-i
	f = f*f*(Vector2(3,3)-2*f)
	var corner := func(c: Vector2) -> float: return float(absi(hash(Vector2i(c))*48271)%1000)/1000.0
	return lerpf(lerpf(corner.call(i),corner.call(i+Vector2(1,0)),f.x),lerpf(corner.call(i+Vector2(0,1)),corner.call(i+Vector2.ONE),f.x),f.y)

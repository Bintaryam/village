extends CanvasLayer
## Everything drawn over the game. Symbols only; the one word anywhere is the name of the island.
const HELD := Rect2(8,6,24,24)
const WAKE := Rect2(352,6,24,24)
const ACT := Rect2(326,156,48,48)
const MENU_ROW := [Rect2(60,90,32,32),Rect2(106,90,32,32),Rect2(152,90,32,32),Rect2(198,90,32,32),Rect2(244,90,32,32),Rect2(290,90,32,32)]
const TESTS := [["day","The house, new day"],["dusk","Make it evening"],["night","Skip 3 nights"],["items","Give every item"],["shore_end","Ready to end"],["reset","Erase the save"],["sea","Sea village"],["white","White place"],["majlis","Endless majlis"],["desert","Desert fire"],["more","Next page >"],
	["noon","Noon"],["washing","Washing"],["sky","Upside-down sky"],["stairs","Stairs"],["boat","Dhow (Bu Darya)"],["alley","Lanes"],["garden","Garden"],["deep","The village below"],["shore","The secret shore"],["end_stay","Ending: stay"],["end_alone","Ending: go back"],
	["r_crowd","Rare: crowd faces you"],["r_tv","Rare: you on the TV"],["r_double","Rare: still dreaming"],["r_prints","Rare: wet prints"],["r_cushions","Rare: cushions taken"],["r_guest","Rare: she is home"],["r_shore","Rare: figure on title"],["s_duwais","Umm Al Duwais visits"],["s_lamps","Sea: lamps go out"],["s_nobody","White: nobody"],
	["s_fire","Desert: fire moved"],["s_lying","Noon: all still"],["s_feet","Washing: all feet"],["s_red","Washing: the red one"],["s_rain","Sky: rain goes up"],["d_chairs","Day: chairs"],["d_tvbeach","Day: TV on beach"],["d_second","Day: another you"],["d_longlegs","Day: long legs"],["d_head","Day: head in water"],["more","Next page >"],
	["grove","Palms (tall one)"],["wedding","Empty wedding"],["city","The other city"],["flat","His room"],["marks","Inside the credits"],["morning","The last morning"],["home","Bring one person home"],["homes","Bring everyone home"],["lose","Lose what you hold"],["credits","Credits"],["ride","Ride the donkey"],
	["s_falcon","Desert: the falcon"],["d_tall","Day: the tall one"],["t_stay","Title: stayed"],["t_alone","Title: went back"],["t_whole","Title: complete"],["more","First page >"]]
var game: Node
var canvas := Control.new()
var font: Font
var pick := 0
var shore_figure := false
var t := 0.0
var _item := 0.0
var _credit := 0.0
var dim := 0.0
## Which way of playing was used last: keys, pad or touch.
var by := "keys"
var _fly := 0.0
var _wants := ""
var _want := 0.0
var _walked := 0.0

func _ready() -> void:
	layer = 5
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(_draw_all)
	add_child(canvas)
	font = load("res://assets/fonts/red_island_17.fnt")

func _process(delta: float) -> void:
	t += delta
	_item = maxf(0,_item-delta)
	_fly = maxf(0,_fly-delta)
	_want = maxf(0,_want-delta)
	if game.mode=="play" and game.world.player.velocity.length()>5:
		_walked += delta
		if _walked>1.2: learn("walk")
	if game.mode=="credits":
		_credit += delta
		if _credit>46: game.after_credits()
	canvas.queue_redraw()

func show_item() -> void: _item = 2.0
## Something was just picked up: it goes from the child to where it is kept.
func taken() -> void:
	_item = 4.0
	_fly = 1.6

## This door needs something. Show what.
func wants(id: String) -> void:
	_wants = id
	if _want<=0: game.sfx("knock",-14)
	_want = 1.2

func learn(id: String) -> void:
	var knows: Dictionary = game.save.data.knows
	knows[id] = int(knows.get(id,0))+1
func new_to(id: String, times := 1) -> bool: return int(game.save.data.knows.get(id,0))<times

func roll_credits() -> void: _credit = 0.0

# ---- input

func input(event: InputEvent) -> bool:
	var tap := Vector2.INF
	if event is InputEventScreenTouch: by = "touch"
	elif event is InputEventJoypadButton: by = "pad"
	elif event is InputEventKey: by = "keys"
	if event is InputEventScreenTouch and event.pressed and not event.canceled: tap = event.position
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: tap = event.position
	var key: bool = event.is_pressed() and (event is InputEventKey or event is InputEventJoypadButton)
	var test_key: bool = event is InputEventKey and event.pressed and event.keycode==KEY_F1
	if game.test_build() and game.mode in ["title","play","menu","test"] and (test_key or (game.mode in ["title","menu"] and tap!=Vector2.INF and Rect2(356,190,28,26).has_point(tap))):
		game.mode = ("play" if game.world._curtain.modulate.a<.5 else "title") if game.mode=="test" else "test"
		pick = 0
		return true
	match game.mode:
		"title":
			return _start(event,tap,key)
		"credits":
			if event.is_action_pressed("menu"):
				game.after_credits()
				return true
			if _credit>4 and (tap!=Vector2.INF or key):
				if game.save.data.ending!="": game.inside_credits()
				else: game.after_credits()
				return true
		"menu": return _menu(event,tap)
		"test": return _test(event,tap)
		"play":
			if event.is_action_pressed("interact") or (tap!=Vector2.INF and ACT.has_point(tap)):
				game.act()
				return true
			if event.is_action_pressed("notebook") or (tap!=Vector2.INF and HELD.grow(5).has_point(tap)):
				game.cycle()
				return true
			if event.is_action_pressed("menu") or (tap!=Vector2.INF and WAKE.grow(5).has_point(tap)):
				if game.dreaming:
					learn("wake")
					if game.place_id()!="deep": game.wake()
				else:
					game.open_menu()
				return true
	return false

func _menu(event: InputEvent, tap: Vector2) -> bool:
	if event.is_action_pressed("menu"):
		game.close_menu()
		return true
	if event.is_action_pressed("move_left"): pick = posmod(pick-1,6)
	elif event.is_action_pressed("move_right"): pick = posmod(pick+1,6)
	elif event.is_action_pressed("interact"): _choose(pick)
	elif tap!=Vector2.INF:
		for i in 6:
			if MENU_ROW[i].grow(6).has_point(tap): _choose(i)
	else: return false
	return true

# ---- the start: go on, settings, begin again (asked twice), leave

var _sure := false
func _row() -> Array:
	var out := ["go","set"]
	if game.save.data.nights>0: out.append("new")
	if not OS.has_feature("web") and not OS.has_feature("mobile"): out.append("quit")
	return out
func _spot(i: int, count: int) -> Rect2: return Rect2(192-count*17+i*34+4,186,26,24)

func _start(event: InputEvent, tap: Vector2, key: bool) -> bool:
	var row := ["no","yes"] if _sure else _row()
	if event.is_action_pressed("menu"):
		_sure = false
		pick = 0
	elif event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
		pick = posmod(pick+(1 if event.is_action_pressed("move_right") else -1),row.size())
		game.sfx("knock",-20,1.4)
	elif tap!=Vector2.INF:
		for i in row.size():
			var r: Rect2 = Rect2(136+i*68,120,44,40) if _sure else _spot(i,row.size())
			if r.grow(3).has_point(tap):
				_press(row[i])
				return true
		if _sure: _sure = false
		else: _press("go")
	elif event.is_action_pressed("interact"): _press(row[mini(pick,row.size()-1)])
	else: return key
	return true

func _press(what: String) -> void:
	match what:
		"go": game.begin()
		"set": game.open_menu()
		"new":
			_sure = true
			pick = 0
			return
		"yes":
			game.save.erase()
			_sure = false
			game.open_title()
			game.begin()
		"no": _sure = false
		"quit": get_tree().quit()
	pick = 0

func _start_draw() -> void:
	var row := _row()
	pick = mini(pick,1 if _sure else row.size()-1)
	for i in row.size():
		var r := _spot(i,row.size())
		var on: bool = i==pick and not _sure
		box(r.position.x,r.position.y,r.size.x,r.size.y,Color(.05,.03,.06,.72 if on else .42))
		if on: canvas.draw_rect(r.grow(-.5),INK,false,1)
		_sign(row[i],r.get_center(),Color(INK,1.0 if on else .7))
	if not _sure: return
	# Everything on the sill, and then nothing on it.
	box(0,0,384,216,Color(.02,.01,.03,.78))
	var kept: Array = game.save.data.items
	for i in 11: 
		box(103+i*17,78,12,2,Color("6a4a34"))
		if i<kept.size(): icon(kept[i],Vector2(109+i*17,68-fmod(t*9+i*3,26)),Color(INK,1-fmod(t*9+i*3,26)/26))
	_sign("new",Vector2(192,98),Color("e8705c"))
	for i in 2:
		var r := Rect2(136+i*68,120,44,40)
		box(r.position.x,r.position.y,44,40,Color(1,1,1,.2 if i==pick else .06))
		if i==pick: canvas.draw_rect(r.grow(-.5),INK,false,1)
		_sign(["no","yes"][i],r.get_center(),INK if i==0 else Color("e8705c"))

func _sign(what: String, c: Vector2, ink: Color) -> void:
	match what:
		"go": canvas.draw_colored_polygon(PackedVector2Array([c+Vector2(-4,-7),c+Vector2(7,0),c+Vector2(-4,7)]),ink)
		"set":
			for i in 3:
				box(c.x-8,c.y-6+i*5,16,2,Color(ink,ink.a*.6))
				box(c.x-5+(i*7)%11,c.y-7+i*5,4,4,ink)
		"new":
			canvas.draw_arc(c,7,.6,TAU-.4,24,ink,2)
			canvas.draw_colored_polygon(PackedVector2Array([c+Vector2(3,-8),c+Vector2(10,-5),c+Vector2(4,-1)]),ink)
		"quit":
			canvas.draw_rect(Rect2(c.x-7,c.y-8,9,16),ink,false,1)
			box(c.x-1,c.y-1,9,2,ink)
			for k in 3: box(c.x+5-k,c.y-1-k,2,2+k*2,ink)
		"no":
			canvas.draw_line(c-Vector2(7,7),c+Vector2(7,7),ink,3)
			canvas.draw_line(c+Vector2(-7,7),c+Vector2(7,-7),ink,3)
		"yes":
			canvas.draw_line(c+Vector2(-8,0),c+Vector2(-2,7),ink,3)
			canvas.draw_line(c+Vector2(-2,7),c+Vector2(9,-7),ink,3)

## The same small picture, drawn in the world.
func box_on(on: Node2D, id: String, at: Vector2) -> void:
	var c := Color(game.DAY.SILL[id])
	on.draw_rect(Rect2(at.x-3,at.y-5,7,7),Color("3a2a26"))
	on.draw_rect(Rect2(at.x-2,at.y-4,5,5),c)

## Back, quieter, louder, full screen, still picture, back to the start.
func _choose(index: int) -> void:
	pick = index
	match index:
		0: game.close_menu()
		1: game.set_volume(-.25)
		2: game.set_volume(.25)
		3:
			game.settings.values.fullscreen = not game.settings.values.fullscreen
			game.settings.save_settings()
			game.apply_window()
		4:
			game.settings.values.calm = not game.settings.values.calm
			game.settings.save_settings()
		5:
			game.save.write()
			game.open_title()

func _test(event: InputEvent, tap: Vector2) -> bool:
	if event.is_action_pressed("menu"):
		game.mode = "play"
		return true
	var half := 11
	if event.is_action_pressed("move_down"): pick = posmod(pick+1,TESTS.size())
	elif event.is_action_pressed("move_up"): pick = posmod(pick-1,TESTS.size())
	elif event.is_action_pressed("move_left") or event.is_action_pressed("move_right"): pick = posmod(pick+half,TESTS.size())
	elif event.is_action_pressed("interact"): run_test(TESTS[pick][0])
	elif tap!=Vector2.INF:
		var index := pick/22*22+int((tap.y-12)/17)+(half if tap.x>192 else 0)
		if tap.y>=12 and index<TESTS.size() and int((tap.y-12)/17)<half:
			pick = index
			run_test(TESTS[index][0])
	else: return false
	return true

func run_test(id: String) -> void:
	var g := game
	if id=="more":
		pick = (pick/22+1)%int(ceil(TESTS.size()/22.0))*22
		return
	g.sound.tune = false
	g.world._curtain.modulate.a = 0
	g.lids = 0
	g.double = false
	g.mode = "play"
	if id=="day":
		g.hour = .1
		g._new_day()
		g.go_day(g.HOME,g.MAT)
	elif id=="dusk":
		if g.dreaming: g.go_day(g.HOME,g.MAT)
		g.hour = .9
	elif id=="night":
		g.save.data.nights += 3
		show_item()
	elif id=="shore_end":
		g.save.data.stairs = true
		g.save.data.sat = true
		g.save.data.flat = true
		g.save.data.home = g.SOULS.keys()
		g.save.data.lost = ""
		g.save.data.ended = -9
		g.save.data.items = g.SAVE.ITEMS.duplicate()
		g.hour = .5
		g.go_day("village",Vector2(600,634))
	elif id=="home" or id=="homes":
		for one: String in g.SOULS:
			if one in g.save.data.home: continue
			g.bring_home(one)
			if id=="home": break
		g.go_day("village",Vector2(480,440))
		g.hour = .3
	elif id=="lose":
		if g.save.data.items.is_empty(): g.save.data.items = ["lamp"]
		g.save.data.held = g.save.data.items[-1]
		g.lose()
		g.go_day(g.HOME,g.MAT)
	elif id=="credits":
		g.mode = "credits"
		roll_credits()
	elif id=="ride":
		if not g.has("donkey"): g.save.data.items.append("donkey")
		g.save.data.held = "donkey"
		g.go_dream("garden")
	elif id.begins_with("t_"):
		g.save.data.whole = id=="t_whole"
		g.save.data.ending = "stay" if id=="t_stay" else "alone"
		g.save.data.wins = maxi(1,g.save.data.wins)
		g.open_title()
	elif g.PLACES.has(id): g.go_dream(id)
	elif id=="items":
		g.save.data.items = g.SAVE.ITEMS.duplicate()
		show_item()
	elif id=="reset":
		g.save.data = g.SAVE.fresh()
		g.save.write()
		g.open_title()
	elif id.begins_with("end_"):
		g.go_dream("deep")
		g.finish(id.trim_prefix("end_"))
	elif id.begins_with("d_"):
		g.today = [id.trim_prefix("d_")]
		g.hour = .3
		g.save.data.nights = maxi(1,g.save.data.nights)
		g.go_day("village",{"chairs":Vector2(540,600),"tvbeach":Vector2(650,628),"second":Vector2(417,390),"longlegs":Vector2(417,384),"head":Vector2(630,570),"tall":Vector2(560,440)}[g.today[0]])
	elif id.begins_with("s_"):
		g.forced = id.trim_prefix("s_")
		g.save.data.nights = maxi(3,g.save.data.nights)
		g.go_dream({"duwais":"white","lamps":"sea","nobody":"white","fire":"desert","lying":"noon","feet":"washing","red":"washing","rain":"sky","falcon":"desert"}[g.forced])
	elif id.begins_with("r_"):
		g.forced = id.trim_prefix("r_")
		match g.forced:
			"crowd": g.go_dream("white")
			"cushions": g.go_dream("desert")
			"tv":
				g.save.data.tv = g.roll("tv")
				g.go_dream("majlis")
			"double":
				g.double = g.roll("double")
				g.go_day(g.HOME,g.MAT)
			"prints","guest": g.go_day(g.HOME,g.MAT)
			"shore": g.open_title()

# ---- drawing

func box(x: float, y: float, w: float, h: float, colour: Color) -> void:
	canvas.draw_rect(Rect2(x,y,w,h),colour)

func _draw_all() -> void:
	match game.mode:
		"title","leaving":
			_title()
			box(0,0,384,216,Color(.02,.01,.03,dim))
		"credits": _credits()
		"menu": _menu_draw()
		"test": _test_draw()
		_:
			_lids()
			_play()

const INK := Color("fff3d8")

## Heavy eyes: two curved edges, meeting.
func _lids() -> void:
	var shut: float = clampf(game.lids,0,1)
	if shut<=0: return
	for x in range(0,384,4):
		var bend := pow((x+2-192)/192.0,2)
		var drop := roundf(shut*112+bend*46*minf(1,shut*3)*(1-shut*.4)-10*(1-shut))
		if drop<=0: continue
		box(x,0,4,drop,Color(.02,.01,.03))
		box(x,216-drop,4,drop,Color(.02,.01,.03))
		box(x,drop,4,4,Color(.02,.01,.03,.5))
		box(x,212-drop,4,4,Color(.02,.01,.03,.5))

func _play() -> void:
	var data: Dictionary = game.save.data
	# Stand still, and there is nothing between you and it.
	var a: float = 1.0-smoothstep(1.4,2.6,game.still) if game.mode=="play" else 0.0
	var ink := Color(INK,a)
	if not data.items.is_empty() and a>0:
		box(HELD.position.x,HELD.position.y,24,24,Color(0,0,0,.35*a))
		icon(data.held,HELD.position+Vector2(12,12),ink)
		if _item>0:
			for i in data.items.size():
				var at := Vector2(20+i*20,62)
				box(at.x-9,at.y-9,18,18,Color(0,0,0,(.5 if data.items[i]==data.held else .25)*a))
				icon(data.items[i],at,ink if data.items[i]==data.held else Color(1,1,1,.45*a))
	if game.mode=="play":
		# A single eye to wake with; by day, three strokes for the menu.
		box(WAKE.position.x,WAKE.position.y,24,24,Color(0,0,0,.3*a))
		var c := WAKE.get_center()
		if game.dreaming:
			canvas.draw_arc(c+Vector2(0,4),9,PI*1.22,PI*1.78,12,ink,1)
			canvas.draw_arc(c-Vector2(0,4),9,PI*.22,PI*.78,12,ink,1)
			box(c.x-1,c.y-1,3,3,ink)
		else:
			for i in 3: box(c.x-7,c.y-5+i*5,14,1,ink)
		if game.world._touch.visible:
			game.world._touch.modulate.a = .25+.75*a
			# The button is a hand when there is something, and somebody sitting when there is not.
			var hand: bool = not game.near.is_empty()
			var b := maxf(a,.9 if hand else .15)
			canvas.draw_circle(ACT.get_center(),21,Color(0,0,0,.3*b))
			canvas.draw_arc(ACT.get_center(),21,0,TAU,32,Color(1,.95,.85,b*(.95 if hand else .4)),1)
			var m := ACT.get_center()
			if hand:
				for i in 3: box(m.x-5+i*4,m.y-1,3,3,Color(INK,b))
			else:
				box(m.x-2,m.y-8,4,4,Color(INK,b*.6))
				box(m.x-4,m.y-3,8,5,Color(INK,b*.6))
				box(m.x-7,m.y+2,14,3,Color(INK,b*.6))
	if game.mode!="play": return
	var head: Vector2 = game.world.player.get_global_transform_with_canvas().origin-Vector2(0,34)
	if _fly>0:
		var go := smoothstep(0,1,clampf((1.1-_fly)/1.1,0,1))
		var at := head.lerp(HELD.get_center(),go)
		canvas.draw_circle(at,13,Color(0,0,0,.45))
		icon(data.held,at,INK)
	elif _want>0:
		canvas.draw_circle(head-Vector2(0,18),12,Color(0,0,0,.5*minf(1,_want*2)))
		icon(_wants,head-Vector2(0,18),Color(INK,minf(1,_want*2)*(.65+.35*sin(t*6))))
	elif not game.near.is_empty():
		var at := head+Vector2(0,roundf(sin(t*4)))
		if by=="touch":
			for i in 3: box(at.x-4+i*3,at.y+4,2,2,INK)
		else: cap("A" if by=="pad" else "E",at)
	_teach(data,a)

func _teach(data: Dictionary, a: float) -> void:
	if not data.items.is_empty() and by!="touch" and a>0: cap("Y" if by=="pad" else "J",HELD.get_center()+Vector2(0,20),a)
	if by!="touch" and a>0 and game.dreaming: cap("B" if by=="pad" else "Esc",WAKE.get_center()+Vector2(0,20),a)
	if by=="touch":
		# A slow ring round what has not been pressed yet.
		if not data.items.is_empty() and new_to("carry",2): _pulse(HELD.get_center(),14)
		if new_to("use",2): _pulse(ACT.get_center(),23)
		if new_to("walk"): _pulse(Vector2(35,181),30)
		return
	if new_to("walk"):
		_keys_walk(Vector2(150,186))
		_figure(Vector2(196,196),false)
	elif new_to("use",2) and game.near.is_empty() and game.still<3:
		cap("A" if by=="pad" else "E",Vector2(178,192))
		_figure(Vector2(200,196),true)

func _pulse(c: Vector2, r: float) -> void:
	var k := fmod(t,1.6)/1.6
	canvas.draw_arc(c,r+k*9,0,TAU,36,Color(INK,.8*(1-k)),1)

func _keys_walk(c: Vector2) -> void:
	if by=="pad":
		canvas.draw_circle(c+Vector2(0,4),11,Color(0,0,0,.5))
		canvas.draw_circle(c+Vector2(sin(t*2)*4,4+cos(t*2)*4),6,INK)
		return
	cap("W",c-Vector2(0,8))
	for i in 3: cap("ASD"[i],c+Vector2(-18+i*18,9))

## A little person walking on the spot, or sitting down.
func _figure(at: Vector2, sitting: bool) -> void:
	box(at.x-10,at.y-20,20,24,Color(0,0,0,.4))
	if sitting and fmod(t,2.0)>.8: canvas.draw_texture_rect_region(pic("dream/child_rest"),Rect2(at.x-8,at.y-22,16,24),Rect2(0,0,16,24))
	else: canvas.draw_texture_rect_region(pic("sprites/child"),Rect2(at.x-8,at.y-22,16,24),Rect2(0 if sitting else [1,2,3,2][int(t*7)%4]*16,0 if sitting else 48,16,24))

## One key, as it looks on a keyboard.
func cap(letter: String, c: Vector2, a := 1.0) -> void:
	var wide := maxf(14,font.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+7)
	var x := roundf(c.x-wide/2)
	var y := roundf(c.y-8)
	box(x,y,wide,16,Color(.12,.08,.1,.85*a))
	box(x+1,y,wide-2,14,Color(INK,a))
	box(x+1,y+13,wide-2,2,Color(.72,.62,.5,a))
	canvas.draw_string(font,Vector2(x+4,y+13),letter,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color(.2,.12,.12,a))

func icon(id: String, c: Vector2, ink: Color) -> void:
	var x := c.x
	var y := c.y
	match id:
		"": canvas.draw_arc(c,4,0,TAU,12,ink,1)
		"lamp":
			box(x-5,y+2,10,3,ink)
			box(x-1,y-6,2,6,Color(1,.75,.3,ink.a))
		"wet":
			box(x-5,y-2,4,7,ink)
			box(x+1,y-7,4,7,ink)
		"small":
			box(x-2,y,4,6,ink)
			box(x-1,y-3,2,2,ink)
		"cloth":
			box(x-3,y-7,6,3,ink)
			box(x-5,y-4,10,11,ink)
		"static":
			for i in 24: box(x-7+(i*5)%14,y-6+(i*7)%12,2,1,ink)
		"donkey":
			# A bell.
			box(x-1,y-7,3,2,ink)
			box(x-3,y-5,7,5,Color(1,.86,.5,ink.a))
			box(x-5,y,11,3,Color(1,.86,.5,ink.a))
			box(x-1,y+4,3,3,ink)
		"shadow":
			canvas.draw_circle(c+Vector2(0,4),6,Color(0,0,0,ink.a))
			box(x-2,y-7,4,9,ink)
		"perfume":
			for i in 5: box(x+roundf(cos(i*TAU/5)*5)-1,y+roundf(sin(i*TAU/5)*5)-1,3,3,Color(1,.6,.7,ink.a))
			box(x-1,y-1,3,3,ink)
		"cup":
			box(x-4,y-2,8,7,ink)
			box(x-3,y-1,6,2,Color(.35,.2,.14,ink.a))
		"pearl":
			canvas.draw_circle(c,5,ink)
			box(x-3,y-3,2,2,Color(1,1,1,ink.a))
			canvas.draw_arc(c,7,0,TAU,20,Color(.7,1,1,ink.a*.5),1)
		"shell":
			for i in 5: canvas.draw_line(c+Vector2(0,5),c+Vector2(-7+i*3.5,-5+absf(i-2)*1.5),ink,1)

func _title() -> void:
	var ending: String = game.save.data.ending
	var v := Rect2(0,0,384,216)
	if game.save.data.whole: _title_whole()
	elif ending=="alone": _title_city()
	elif ending=="stay":
		# Under the water, every lamp lit, and everybody in.
		for row in 27: box(0,row*8,384,8,Color("1d5468").lerp(Color("071a28"),row/27.0))
		for i in 5:
			var x := 40.0+i*80+sin(t*.3+i)*10
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(x,0),Vector2(x+22,0),Vector2(x-30,216),Vector2(x-90,216)]),Color(.7,1,1,.05))
		var homes := ["weaver","merchant","fisher","dates","guest","clay"]
		for i in 6:
			var art := pic("architecture/%s_exterior" % homes[i])
			var at := Vector2([-20,250,78,300,-60,150][i],[84,76,96,128,140,132][i])
			canvas.draw_texture(art,at,Color(.34,.62,.74).darkened(0.0 if i>2 else .25))
			var door := at+Vector2(art.get_width()/2.0,art.get_height()-6)
			for k in 4: canvas.draw_circle(door,5+k*7+sin(t+i),Color(1,.82,.45,.12))
			box(door.x-4,door.y-9,8,10,Color(1,.86,.5,.9))
		var arts: Array = game.SOULS.values()
		for i in 12: canvas.draw_texture_rect_region(pic("npc/"+arts[i][0]),Rect2(12+i*31,158+i%3*7+sin(t*.8+i)*1.5,16,24),Rect2(0,0,16,24),Color(.55,.8,.92))
		for i in 7:
			var p := Vector2(fposmod(i*71+t*(9+i),430)-24,64+i*23%90+sin(t+i)*3)
			canvas.draw_texture_rect(pic("deep/fish_%d" % (i%3)),Rect2(p.round(),Vector2(-14,8)),false,Color(.8,1,1,.8))
		for i in 30: box(fposmod(i*53+t*3,384),fposmod(i*31-t*6,216),1,1,Color(.8,1,1,.4))
	else:
		shore(canvas,t,0)
		if shore_figure:
			box(116,142,3,9,Color("23202a"))
			box(117,139,1,3,Color("23202a"))
	name_on(canvas,9 if game.save.data.nameless else 0)
	if game.mode=="title": _start_draw()
	if game.test_build(): box(368,204,4,4,Color(1,1,1,.3))

var _pics := {}
func pic(path: String) -> Texture2D:
	if not _pics.has(path): _pics[path] = load("res://assets/%s.png" % path)
	return _pics[path]

## He went back. A city, much later, and one window with the television on.
func _title_city() -> void:
	for row in 24: box(0,row*9,384,9,Color("0d1226").lerp(Color("3a4468"),row/24.0))
	for layer in 2:
		for i in 16:
			var x := i*27.0-layer*11
			var top := 78+(i*41+layer*23)%58+layer*22
			box(x,top,24,216-top,Color("2a3352") if layer==0 else Color("171d33"))
			for k in 24:
				if (i*5+k*7+layer)%6==0: box(x+4+k%3*7,top+6+k/3*11,4,6,Color(1,.85,.55,.75) if layer else Color(.6,.68,.85,.4))
	# His.
	box(246,132,16,14,Color("ffd98c"))
	box(248,134,12,10,Color(.55,.65,.8))
	for i in 10: box(248+(i*5+int(t*9))%11,134+(i*3)%9,2,1,Color(.9,.95,1,.7))
	canvas.draw_circle(Vector2(254,139),20,Color(1,.9,.6,.07+.02*sin(t*3)))
	box(236,146,3,8,Color("f4efe3"))
	box(0,208,384,8,Color("0b0f1c"))
	var car := fmod(t*46,520)-60
	box(car,205,9,3,Color(1,.95,.8,.9))
	box(car+9,205,30,2,Color(1,.95,.8,.18))

## Morning, and everybody on the shore, looking at whoever is there.
func _title_whole() -> void:
	for row in 24: box(0,row*5,384,5,Color("2f6f96").lerp(Color("ffdca8"),pow(row/23.0,1.2)))
	canvas.draw_circle(Vector2(192,98),24,Color("fff6d8"))
	for i in 5: canvas.draw_circle(Vector2(192,98),32+i*13+sin(t+i)*2,Color(1,.95,.75,.1))
	box(0,104,384,40,Color("5fb0b4"))
	for i in 40: box(fposmod(i*47+sin(t*.6+i)*5,384),107+i*13%34,6+i%7,1,Color(1,1,.95,.35))
	for house in [[0,80,34,26],[36,70,28,36],[300,72,30,34],[334,84,50,22],[268,86,28,20]]:
		box(house[0],house[1],house[2],house[3],Color("d9b487"))
		box(house[0],house[1],house[2],3,Color("f3d6a6"))
		box(house[0]+house[2]/2-3,house[1]+house[3]-12,7,12,Color("6a4634"))
	box(0,140,384,76,Color("e6c493"))
	for i in 90: box(i*73%384,146+i*29%68,3,1,Color("cfa877"))
	var arts: Array = game.SOULS.values()
	for i in 26:
		var x := 22.0+i%13*28+(14 if i>=13 else 0)
		var y := 166.0+i/13*13+sin(t*1.2+i)*.6
		if absf(x-192)<15: continue
		canvas.draw_texture_rect_region(pic("npc/%s" % arts[i%12][0]),Rect2(x-8,y-24,16,24),Rect2(0,0,16,24))
	canvas.draw_texture_rect_region(pic("npc/man_elder"),Rect2(174,154,16,24),Rect2(0,0,16,24))
	canvas.draw_texture_rect_region(pic("sprites/child"),Rect2(192,154,16,24),Rect2(0,0,16,24))
	for i in 5: canvas.draw_arc(Vector2(fposmod(60+i*70+t*7,420)-20,40+i*9%30),4,PI*1.15,PI*1.85,6,Color("4a4a58"),1)

## The shore at the end of the day, and the village black against it.
func shore(on: CanvasItem, t: float, late: int) -> void:
	var box := func(x: float, y: float, w: float, h: float, colour: Color) -> void: on.draw_rect(Rect2(x,y,w,h),colour)
	var sun := 104.0+late*7
	for row in 24: box.call(0,row*5,384,5,Color("3a3050").lerp(Color("f0a86e"),row/23.0).darkened(late*.17))
	for i in 24: box.call(i*97%384,i*13%46,1,1,Color(1,.95,.85,.25+.25*sin(t*.8+i)))
	on.draw_circle(Vector2(278,sun),17,Color("ffd9a0"))
	box.call(0,110,384,42,Color("2f5a66"))
	for i in 9: box.call(278-14+sin(t*1.3+i)*4,112+i*4,28-i*2,1,Color(1,.82,.55,.55-i*.05))
	for i in 34: box.call(fposmod(i*47+sin(t*.5+i)*5,384),114+i*13%36,5+i%7,1,Color(1,.9,.75,.14+.1*sin(t+i)))
	# Houses, a watchtower, palms.
	var dark := Color("2a1c24")
	for house in [[0,96,30,16],[28,88,22,24],[54,98,34,14],[118,94,26,18]]: box.call(house[0],house[1],house[2],house[3],dark)
	box.call(92,66,20,46,dark)
	for i in 4: box.call(92+i*6,62,3,4,dark)
	box.call(100,80,4,6,Color(1,.8,.45,.55+.25*sin(t*.7)))
	for palm in [[16,58,1],[140,70,-1],[154,84,1]]:
		var top := Vector2(palm[0],palm[1])
		on.draw_line(Vector2(palm[0]-palm[2]*4,112),top,dark,2)
		for leaf in 7:
			var angle := PI+leaf*PI/6
			var tip := top+Vector2(cos(angle)*17,sin(angle)*8+5+sin(t*.9+leaf))
			on.draw_line(top,top.lerp(tip,.5)-Vector2(0,4),dark,2)
			on.draw_line(top.lerp(tip,.5)-Vector2(0,4),tip,dark,1)
	box.call(0,112,160,4,dark)
	# A boat that has not moved.
	on.draw_colored_polygon(PackedVector2Array([Vector2(322,128),Vector2(368,128),Vector2(358,136),Vector2(330,136)]),dark)
	box.call(344,100,1,28,dark)
	box.call(0,150,384,66,Color("b98a66"))
	for i in 90: box.call(i*73%384,154+i*29%60,3,1,Color("a47656"))
	for i in 3: box.call(0,150+i*3+roundf(sin(t*.9+i)*2),384,1,Color(1,.93,.84,.5-i*.14))
	# One line of small footprints going in.
	for i in 8: box.call(208+i*3+(i%2)*4,208-i*7,2,3,Color(.35,.22,.18,.5))

## The only words there are.
func name_on(on: CanvasItem, gone: int, drop := 0.0) -> void:
	var title := "THE RED ISLAND"
	var width := font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
	on.draw_set_transform(Vector2(192-width,30+drop),0,Vector2(2,2))
	var x := 0.0
	for i in title.length():
		var letter := title[i]
		var kept := (i*5+2)%14>=gone*3
		if kept and letter!=" ":
			on.draw_string(font,Vector2(x+1,18),letter,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color(0,0,0,.35))
			on.draw_string(font,Vector2(x,17),letter,HORIZONTAL_ALIGNMENT_LEFT,-1,17,INK)
		x += font.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
	on.draw_set_transform(Vector2.ZERO)

func _menu_draw() -> void:
	box(0,0,384,216,Color(0,0,0,.6))
	for i in 6:
		var r: Rect2 = MENU_ROW[i]
		box(r.position.x,r.position.y,32,32,Color(1,1,1,.2 if i==pick else .06))
		var c := r.get_center()
		match i:
			0: canvas.draw_colored_polygon(PackedVector2Array([c+Vector2(-5,-8),c+Vector2(8,0),c+Vector2(-5,8)]),INK)
			1,2:
				box(c.x-10,c.y-3,4,6,INK)
				canvas.draw_colored_polygon(PackedVector2Array([c+Vector2(-6,-3),c+Vector2(0,-8),c+Vector2(0,8),c+Vector2(-6,3)]),INK)
				box(c.x+4,c.y-1,7,2,INK)
				if i==2: box(c.x+6,c.y-3,2,7,INK)
			3:
				for corner in [Vector2(-9,-7),Vector2(3,-7),Vector2(-9,5),Vector2(3,5)]: box(c.x+corner.x,c.y+corner.y,6,2,INK)
				for corner in [Vector2(-9,-7),Vector2(7,-7),Vector2(-9,1),Vector2(7,1)]: box(c.x+corner.x,c.y+corner.y,2,6,INK)
			4:
				# A picture that keeps still.
				canvas.draw_rect(Rect2(c.x-9,c.y-7,18,14),INK,false,1)
				if game.settings.values.calm:
					for k in 3: box(c.x-6,c.y-4+k*3,12,1,INK)
				else:
					for k in 14: box(c.x-7+(k*5)%14,c.y-5+(k*7+int(t*20))%10,2,1,INK)
			5:
				_sign("quit",c,INK)
	var level := int(round(game.volume()*4))
	for i in 4: box(168+i*12,136,8,4,INK if i<level else Color(1,1,1,.2))
	# How to play, for whoever looks.
	if by=="touch": return
	_keys_walk(Vector2(70,168))
	_figure(Vector2(108,176),false)
	cap("A" if by=="pad" else "E",Vector2(160,172))
	_figure(Vector2(182,176),true)
	cap("Y" if by=="pad" else "J",Vector2(230,172))
	box(242,162,20,20,Color(0,0,0,.4))
	icon("lamp",Vector2(252,172),INK)
	cap("B" if by=="pad" else "Esc",Vector2(300,172))
	canvas.draw_arc(Vector2(326,176),9,PI*1.22,PI*1.78,12,INK,1)
	canvas.draw_arc(Vector2(326,168),9,PI*.22,PI*.78,12,INK,1)
	box(325,171,3,3,INK)

func _test_draw() -> void:
	box(0,0,384,216,Color(0,0,0,.88))
	var page := pick/22*22
	for i in range(page,mini(page+22,TESTS.size())):
		var at := Vector2(10+(192 if i-page>=11 else 0),12+((i-page)%11)*17)
		if i==pick: box(at.x-4,at.y,184,16,Color(1,1,1,.18))
		canvas.draw_string(font,at+Vector2(0,13),TESTS[i][1],HORIZONTAL_ALIGNMENT_LEFT,-1,17,INK)

## Nothing but question marks, going up.
func _credits() -> void:
	box(0,0,384,216,Color.BLACK)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var y := 300.0-_credit*16
	# The name first, on its own; then everyone who made it.
	if _credit<16:
		if _credit>.8: name_on(canvas,0,56-maxf(0,_credit-5)*16)
	for block in 22:
		for line in rng.randi_range(1,4):
			var text := ""
			for word in rng.randi_range(1,3): text += "?".repeat(rng.randi_range(2,9))+" "
			var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
			if y>-20 and y<236: canvas.draw_string(font,Vector2(roundf(192-width/2),y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color(1,.95,.85,.85 if line==0 else .55))
			y += 16
		y += 30
	# Last, one, alone, that stays.
	if _credit>40: canvas.draw_string(font,Vector2(188,112),"?",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color(1,.95,.85,clampf((_credit-40)/2,0,1)))

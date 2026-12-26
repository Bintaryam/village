extends "res://scripts/island/place.gd"
## The lanes between the houses at night. They go on. Somebody your size is always just turning the corner.
const PERIOD := Vector2(516,510)
const HOUSES := [["merchant",70,128,7],["pearl",59,129,-7],["weaver",59,128,-6],["fisher",64,123,21],["clay",62,132,17],["dates",61,108,11],["guest",65,88,-9]]
const LAYOUT := [[0,3,6],[5,-1,1],[2,4,0]]
const LEADS := ["washing","white","desert","sky","noon","boat","majlis","garden"]
var turns := 0
var chased := 0
var other := Vector2.INF
var fled := 0.0
var _doors: Array = []
var _lit := {}
var _armed := true

func _init() -> void:
	size = PERIOD*3
	arrive = PERIOD+Vector2(258,336)
	tone = Color("8f94c8")
	tile = "dream/lane"
	for cy in 3:
		for cx in 3:
			for row in 3:
				for column in 3:
					var which: int = LAYOUT[row][column]
					var foot := _foot(cx*3+column,cy*3+row)
					if which<0:
						solids.append([foot.x-14,foot.y-34,28,12])
						continue
					var h: Array = HOUSES[which]
					solids.append([foot.x-h[1]+2,foot.y-h[2]+24,h[1]*2-4,h[2]-24])

func _foot(column: int, row: int) -> Vector2:
	return Vector2(86+column*172,148+row*170)

func furnish() -> void:
	for row in 9:
		for column in 9:
			var which: int = LAYOUT[row%3][column%3]
			var foot := _foot(column,row)
			if which<0:
				sprite("environment/well",foot-Vector2(0,18))
				continue
			sprite("architecture/%s_exterior" % HOUSES[which][0],foot)
			_doors.append({"at":foot+Vector2(HOUSES[which][3],0),"key":which*3+row%3*31+column%3})
			if (row*3+column)%4==1: sprite("furniture/"+["jar_clay","basket","sack","jar_sand"][(row+column)%4],foot+Vector2(44,5))
	thing("well",_foot(4,4)-Vector2(0,18),func(): game.pass_to("garden",Vector2(250,250)),30)
	_light()

## Which doors are lit is different each time round.
func _light() -> void:
	_lit.clear()
	var open: Array = LEADS.duplicate()
	for one: Dictionary in _doors:
		if _lit.has(one.key): continue
		var h := absi(hash(one.key*97+turns*13+nights()*5))
		if h%4==0: _lit[one.key] = open[h/7%open.size()]
	if _lit.is_empty(): _lit[_doors[0].key] = open[turns%open.size()]
	_lit[_doors[3].key] = "sea"

func landing(_from: String) -> Vector2: return Vector2.INF
func lost_thing(_from: Vector2) -> Vector2: return Vector2.INF

func tick(delta: float) -> void:
	var at := me()
	# The lanes meet themselves. You cannot tell where.
	var move := Vector2.ZERO
	if at.x<PERIOD.x*.8: move.x = PERIOD.x
	elif at.x>PERIOD.x*2.2: move.x = -PERIOD.x
	if at.y<PERIOD.y*.8: move.y = PERIOD.y
	elif at.y>PERIOD.y*2.2: move.y = -PERIOD.y
	if move!=Vector2.ZERO:
		world.player.position += move
		world.update_camera()
		_stride = Vector2.INF
		for i in prints.size(): prints[i] += move
		if other!=Vector2.INF: other += move
		if is_instance_valid(game.duwais): game.duwais.position += move
		turns += 1
		_light()
	at = me()
	var inside := ""
	for one: Dictionary in _doors:
		if _lit.has(one.key) and absf(at.x-one.at.x)<9 and at.y>one.at.y-2 and at.y<one.at.y+9: inside = _lit[one.key]
	if inside=="": _armed = true
	elif _armed:
		_armed = false
		game.pass_to(inside)
	_follow(delta,at)

func _follow(delta: float, at: Vector2) -> void:
	if fled>0:
		# Round the corner and away.
		fled -= delta
		other += Vector2(0,-96*delta)
		if fled<=0 or not seen(other,20): 
			other = Vector2.INF
			fled = -5.0
		return
	fled += delta
	if other==Vector2.INF:
		if fled>=0:
			var lane := Vector2(roundf(at.x/172)*172,at.y-118)
			if not seen(lane,-6) or lane.distance_to(at)>90:
				other = lane
				fled = -INF
				chased += 1
		return
	if seen(other,-8) and at.distance_to(other)<(74 if chased<5 else 20):
		game.sfx("sand",-14,1.3)
		fled = 2.4
		if chased>=5:
			# You catch up, once.
			fled = -INF
			chased = 0
			game.pass_to("garden")
	elif not seen(other,160): other = Vector2.INF if fled>-100 else Vector2(roundf(at.x/172)*172,at.y-118)

func paint() -> void:
	if other==Vector2.INF or not seen(other,20): return
	box(other.x-5,other.y-2,10,3,Color(0,0,0,.25))
	folk(self,"",other,3 if chased<5 or me().distance_to(other)>60 else 0,1,false) if fled<=0 else draw_texture_rect_region(tex("sprites/child"),Rect2(other.x-8,other.y-24,16,24),Rect2([1,2,3,2][int(t*12)%4]*16,72,16,24))

func over(on: Node2D) -> void:
	var lights := [[me()-Vector2(0,8),100.0 if game.holding("lamp") else 52.0]]
	for one: Dictionary in _doors:
		if _lit.has(one.key) and seen(one.at,40): lights.append([one.at,36.0])
	dark(on,lights,minf(.8,.5+turns*.03),Color(.02,.02,.1))

func glow(on: Node2D) -> void:
	for one: Dictionary in _doors:
		if not _lit.has(one.key) or not seen(one.at,40): continue
		var hue := Color(str(HUES[_lit[one.key]]))
		var p: Vector2 = one.at
		for j in 14: box(p.x-7,p.y-14+j,14,1,Color(hue,.85),on)
		for j in 9: box(p.x-8-j*1.4,p.y+j*2,16+j*2.8,2,Color(hue,.36-j*.036),on)

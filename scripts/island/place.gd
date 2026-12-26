extends Node2D
## One dream. A subclass says how big it is, paints it, and says what can happen there.
var game: Node
var world: Node2D
var things: Array = []
var t := 0.0
var size := Vector2(384,216)
var solids: Array = []
var arrive := Vector2(192,180)
var tone := Color.WHITE
var _over: Node2D
var _glow: Node2D
var _kept := {}

func zone_data(id: String) -> Dictionary:
	return {"id":"dream_"+id,"kind":"dream","size":[size.x,size.y],"ground":"res://assets/deep/blank.png","solids":solids,"markers":{},"doors":[],"props":[]}

func _ready() -> void:
	z_index = -1
	_over = Node2D.new()
	_over.z_index = 30
	_over.draw.connect(func(): over(_over))
	add_child(_over)
	_glow = Node2D.new()
	_glow.z_index = 31
	var plain := CanvasItemMaterial.new()
	plain.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_glow.material = plain
	_glow.draw.connect(func(): glow(_glow))
	add_child(_glow)

var prints: Array = []
var _stride := Vector2.INF
var _call := 0.0
var _shade := Vector2.INF

## What the carried thing does in every dream.
func _carried(delta: float) -> void:
	if not game.dreaming or not is_instance_valid(world.player): return
	var at: Vector2 = world.player.position
	if game.holding("wet"):
		if _stride==Vector2.INF or at.distance_to(_stride)>9:
			_stride = at
			prints.append(at.round())
			if prints.size()>90: prints.pop_front()
	elif not prints.is_empty(): prints.clear()
	var goal := nearest_secret(at)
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
	for spot: Vector2 in secrets():
		if best==Vector2.INF or from.distance_to(spot)<from.distance_to(best): best = spot
	return best

## Drawn over any darkness, so she is never lost in it.
var _halo: Node2D
func _her() -> void:
	if _halo==null:
		_halo = Node2D.new()
		_halo.z_index = 32
		var plain := CanvasItemMaterial.new()
		plain.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		_halo.material = plain
		_halo.draw.connect(func():
			if not is_instance_valid(game.duwais): return
			var p: Vector2 = game.duwais.position
			for i in 3: _halo.draw_circle(p-Vector2(0,11),9+i*7+sin(t*2+i),Color(1,.55,.7,.07))
			_halo.draw_rect(Rect2(p.x-2,p.y-19,1,1),Color(1,.82,.4))
			_halo.draw_rect(Rect2(p.x+1,p.y-19,1,1),Color(1,.82,.4))
			for i in 6: _halo.draw_rect(Rect2(p.x-9+(i*7)%19,p.y-1+i%3,2,2),Color(.95,.55,.66,.9)))
		add_child(_halo)
	_halo.queue_redraw()

func _process(delta: float) -> void:
	_her()
	t += delta
	_carried(delta)
	queue_redraw()
	_over.queue_redraw()
	_glow.queue_redraw()

# ---- what a place overrides
func furnish() -> void: pass
func tick(_delta: float) -> void: pass
func paint() -> void: pass
func over(_on: Node2D) -> void: pass
func glow(_on: Node2D) -> void: pass
## Where something still waits to be found, for the shell.
func secrets() -> Array: return []

# ---- tools
func _draw() -> void:
	paint()
	for one: Vector2 in prints:
		box(one.x-3,one.y-1,2,3,Color(.1,.3,.4,.6))
		box(one.x+1,one.y+1,2,3,Color(.1,.3,.4,.6))
	# Something is stepping where you stepped.
	for i in maxi(0,prints.size()-26):
		var one: Vector2 = prints[i]
		box(one.x-5,one.y-2,4,7,Color(.02,.12,.18,.55))
		box(one.x+2,one.y,4,7,Color(.02,.12,.18,.55))
	if _shade!=Vector2.INF:
		box(_shade.x-4,_shade.y-2,8,3,Color(0,0,0,.45))
		box(_shade.x-2,_shade.y-14,5,12,Color(0,0,0,.45))

func box(x: float, y: float, w: float, h: float, colour: Variant, on: Node2D = null) -> void:
	(self if on==null else on).draw_rect(Rect2(x,y,w,h),colour if colour is Color else Color(str(colour)))

func tex(path: String) -> Texture2D:
	if not _kept.has(path): _kept[path] = load("res://assets/%s.png" % path)
	return _kept[path]

func me() -> Vector2: return world.player.position
func view() -> Rect2: return world.view()
func seen(at: Vector2, margin := 14.0) -> bool: return view().grow(margin).has_point(at)

func thing(id: String, at: Vector2, act: Callable, reach := 24.0) -> void:
	things.append({"id":id,"at":at,"act":act,"reach":reach})

func drop(id: String) -> void:
	things = things.filter(func(one): return one.id!=id)

func sprite(path: String, at: Vector2, columns := 1, rows := 1, cell := Vector2i.ZERO) -> Sprite2D:
	var one := Sprite2D.new()
	one.texture = tex(path)
	one.hframes = columns
	one.vframes = rows
	one.frame_coords = cell
	one.position = at
	one.offset = Vector2(0,-one.texture.get_height()/float(rows)/2.0)
	world.zone.get_node("Foreground").add_child(one)
	return one

## Darkness, except round the given points.
func dark(on: Node2D, lights: Array, deep := .86) -> void:
	var v := view()
	for row in range(int(v.position.y)-2,int(v.end.y)+2,3):
		var spans: Array = []
		for light: Array in lights:
			var dy: float = row+1.5-light[0].y
			var r: float = light[1]+sin(t*3)*1.5
			if absf(dy)<r:
				var half := roundf(sqrt(r*r-dy*dy)/3)*3
				spans.append(Vector2(light[0].x-half,light[0].x+half))
		spans.sort_custom(func(a,b): return a.x<b.x)
		var x := v.position.x
		for span: Vector2 in spans:
			if span.x>x: box(x,row,span.x-x,3,Color(0,.01,.03,deep),on)
			x = maxf(x,span.y)
		if v.end.x>x: box(x,row,v.end.x-x,3,Color(0,.01,.03,deep),on)

## A person standing still: sheet rows are south, west, east, north.
func person(art: String, at: Vector2, way := 0) -> Sprite2D:
	return sprite("npc/"+art,at,4,4,Vector2i(0,way))

static func way_to(from: Vector2, to: Vector2) -> int:
	var d := to-from
	if absf(d.x)>absf(d.y): return 1 if d.x<0 else 2
	return 0 if d.y>0 else 3

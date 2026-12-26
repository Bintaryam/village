extends "res://scripts/island/place.gd"
## The same room. The same two beds, the same cup, the same light on the floor. Sixty years on.
const BED := Vector2(150,118)
const TV := Vector2(192,86)
const MIRROR := Rect2(262,62,20,40)
var him: Sprite2D
var turned := 0.0
var done := false

func _init() -> void:
	arrive = Vector2(191,148)
	tone = Color("a7b0c8")
	solids = [[0,0,384,60],[0,0,96,216],[288,0,96,216],[0,164,180,60],[204,164,180,60],[122,96,60,12],[174,72,36,10],[212,96,40,22]]

func furnish() -> void:
	him = sprite("dream/elder_lying",BED,2,1)
	television(TV,"you")
	things.clear()
	way("city",Vector2(192,200))
	ways[0].armed = false

func secrets() -> Array: return [Vector2(150,128)]

func tick(delta: float) -> void:
	hush = .7
	var at := me()
	var close: bool = at.distance_to(BED)<36
	turned = clampf(turned+(delta*.4 if close and game.still>1.2 else -delta*.5),0,1.2)
	him.frame = 1 if turned>.8 or done else 0
	if turned>=1.2 and not done:
		done = true
		_know()

## He opens his eyes. That is all.
func _know() -> void:
	game.mode = "busy"
	game.sound.tune = true
	game.save.data.flat = true
	game.save.write()
	world.player.turn(Vector2.UP)
	await get_tree().create_timer(9.0).timeout
	game.sound.tune = false
	game.mode = "play"
	game.wake()

func paint() -> void:
	draw_rect(view().grow(4),Color("151a28"))
	box(90,46,204,122,"c9c3b4")
	box(90,46,204,34,"dfd9c8")
	box(90,78,204,2,"a39d90")
	for i in 7: box(96+i*28,80,1,88,"b9b3a4")
	# The window, and the city in it.
	box(110,50,26,22,"2a3350")
	for i in 7: box(112+i*7%22,54+i*5%14,2,3,"f0d48a")
	box(122,50,2,22,"dfe3e6")
	draw_colored_polygon(PackedVector2Array([Vector2(110,80),Vector2(136,80),Vector2(160,112),Vector2(128,112)]),Color(.8,.88,1,.22))
	# His bed where yours is. Beside it, one that is always made.
	box(120,96,64,30,"6f7f92")
	box(120,96,64,4,"e4e8ea")
	box(120,124,64,3,"46526a")
	box(212,96,40,28,"6f7f92")
	box(212,96,40,5,"e4e8ea")
	box(212,122,40,3,"46526a")
	# The cup.
	draw_texture(tex("dream/cup"),Vector2(188,112))
	for j in 4: box(192+sin(t*2+j)*1.5,110-j*3,1,2,Color(1,1,1,.4-j*.09))
	# Everything you carried, on a shelf, old.
	box(142,66,114,3,"7a6048")
	for i in game.SAVE.ITEMS.size():
		var id: String = game.SAVE.ITEMS[i]
		if not game.has(id) and game.save.data.lost!=id: continue
		var hue := Color(game.DAY.SILL[id]).lerp(Color("8a8478"),.55)
		box(144+i*10,60,5,6,hue)
		box(145+i*10,59,3,1,hue)
	# Photographs of people who came home, and frames without anybody.
	for i in 12:
		var c := Vector2(100+i%2*9,88+i/2*12)
		box(c.x-3,c.y-4,7,9,"5b4636")
		box(c.x-2,c.y-3,5,7,"ded4bd")
		if i<game.save.data.home.size():
			var art: String = game.SOULS[game.save.data.home[i]][0]
			box(c.x-1,c.y-2,3,3,"b87c5c")
			box(c.x-2,c.y+1,5,3,"2b2830" if "woman" in art else "f4efe3")
	# A mirror on the wardrobe.
	box(MIRROR.position.x-3,MIRROR.position.y-3,26,52,"6a4d3a")
	draw_rect(MIRROR,Color("8fa4b4"))
	var at := me()
	if absf(at.x-MIRROR.get_center().x)<22 and at.y<150:
		# It is not a child in it.
		var x := clampf(at.x,MIRROR.position.x+7,MIRROR.end.x-7)
		var row: int = {Vector2.DOWN:3,Vector2.UP:0,Vector2.LEFT:1,Vector2.RIGHT:2}.get(world.player.facing,0)
		draw_texture_rect_region(tex("npc/man_elder"),Rect2(x-7,MIRROR.position.y+13,14,24),Rect2(1+(int(t*8)%4 if world.player.velocity.length()>5 else 0)*16,row*24,14,24),Color(.86,.92,1))
	for i in 3: box(MIRROR.position.x+3+i*5,MIRROR.position.y+4+i*3,1,20,Color(1,1,1,.18))

func over(on: Node2D) -> void:
	dark(on,[[TV+Vector2(0,20),92.0],[me()-Vector2(0,8),34.0]],.5,Color(.02,.03,.1))

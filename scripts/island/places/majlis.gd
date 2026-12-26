extends "res://scripts/island/place.gd"
## 3. The same room, again and again, with one more thing wrong each time.
const DAY := preload("res://scripts/island/places/day.gd")
const TV := Vector2(192,88)
const WALL := Vector2(300,92)
var loop := 0

func _init() -> void:
	arrive = Vector2(48,166)
	solids = [[0,0,384,84],[0,196,384,20]]
	tone = Color("e8d6c4")

func furnish() -> void:
	loop = 0
	thing("tv",Vector2(192,104),func(): game.sfx("knock",-14),24)

func secrets() -> Array:
	return [] if game.has("static") else [Vector2(192,108)]

func tick(_delta: float) -> void:
	var at := me()
	if at.x>366:
		world.player.position.x -= 344
		prints.clear()
		loop += 1
		game.sfx("creak",-16,.8)
	elif at.x<14: game.pass_to("sea",Vector2(335,213))
	game.sound.static_level = clampf(loop*.12+1.0-at.distance_to(TV)/160.0,0,1)
	if not game.has("static") and at.distance_to(Vector2(192,108))<34 and game.still>3.5: game.take("static")
	if loop>=2 and game.holding("static") and at.distance_to(WALL)<14: game.pass_to("desert")

func paint() -> void:
	box(0,0,384,216,"8c6a55")
	box(0,0,384,84,"d9c2a0")
	box(0,78,384,6,"a9876a")
	for i in 5: box(30+i*82,18,22,26,"6a4a3a" if not (loop>=4 and i==loop%5) else "0d0a10")
	box(70,108,244,70,"8d3b35")
	for i in 7: box(70,112+i*10,244,2,"c59d58")
	# Cushions round the walls. One goes, then another.
	for i in 12:
		if loop>0 and i<mini(loop-1,11) and i%3==(loop%3): continue
		var x := 12+i*31
		if absf(x+13-192)<34: continue
		box(x,86,26,11,"a9473c")
		box(x+2,88,22,2,"e6dcc6")
	for i in 12:
		box(12+i*31,190,26,8,"7d342e" if loop<7 or i!=5 else "1a1418")
	# Coffee, set out for people who have not come. It moves.
	var p := Vector2(112+(loop*53)%150,140)
	box(p.x,p.y,7,9,"d9a441")
	box(p.x+2,p.y-3,3,3,"d9a441")
	for i in mini(3+loop,9): box(p.x+12+i*7,p.y+5,5,3,"f3ead6")
	if loop>=3:
		# A second set, turned to the wall.
		box(330,66,34,26,"5b3d2b")
		box(334,70,26,18,"4a3022")
	if loop>=2:
		box(WALL.x-13,40,26,44,"2a1c22")
		DAY.screen(self,Rect2(WALL.x-10,43,20,41),false)
	var w := Vector2(192-22,TV.y-36)
	if loop==5: w.y -= 40+sin(t)*3
	box(w.x,w.y,46,32,"5b3d2b")
	box(w.x+2,w.y+2,42,28,"3a261c")
	box(w.x+10,w.y-7,1,7,"b8bcc0")
	box(w.x+30,w.y-9,1,9,"b8bcc0")
	DAY.screen(self,Rect2(w.x+4,w.y+4,32,24),game.save.data.tv)
	if loop>=6:
		# Somebody small is already sitting in front of it.
		box(189,110,7,9,"f4efe3")
		box(190,105,5,5,"e4ded0")
	box(0,130,8,46,"2a1c22")

func glow(on: Node2D) -> void:
	for i in 5: on.draw_circle(TV-Vector2(0,20),14+i*16+sin(t*11+i)*2,Color(.7,.8,1,.04))

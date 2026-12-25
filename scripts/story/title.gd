extends Control
## The title is a promise: a dock at dusk, a lamp, and a rope that goes down further than the light.
const FONT := preload("res://assets/fonts/red_island_17.fnt")
const MAN := preload("res://assets/npc/sailor.png")
var story: Node
var clock := 0.0
var shade := 1.0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = Vector2(384,216)
	hide()

func _process(delta: float) -> void:
	if not visible: return
	clock += delta
	shade = move_toward(shade,0,delta*.5)
	queue_redraw()

func _draw() -> void:
	var sky := [Color("2a2c4a"),Color("6b4a62"),Color("c9785a"),Color("eeb67c")]
	for y in range(0,86,3):
		var t := y/86.0*3
		var i := mini(int(t),2)
		draw_rect(Rect2(0,y,384,3),(sky[i] as Color).lerp(sky[i+1],t-i))
	for i in 24: draw_rect(Rect2(hash(i*7919)%384,hash(i*104729+5)%40,1,1),Color(1,1,.9,.25+.3*sin(clock+i*2)))
	draw_circle(Vector2(92,78),13,Color("f7d79a"))
	for y in range(84,216,3):
		var t := (y-84)/132.0
		draw_rect(Rect2(0,y,384,3),Color("3f6a74").lerp(Color("0a1c28"),pow(t,.7)))
	for i in 15: draw_rect(Rect2(92-17+i%5*3+roundf(sin(clock*1.6+i)*5)-i%3*4,86+i*5,30-i,1),Color(1,.85,.6,.5-i*.03))
	for i in 34: draw_rect(Rect2(fposmod(i*47+clock*(3+i%3),400)-10,86+(i*i*7)%60,10+i%10,1),Color(.95,.9,.8,.06+.08*sin(clock*1.3+i)))
	# Far below the lamp, faces turned up.
	for i in 23:
		var x := 18+i*16.3+sin(i*5.1)*9
		var y := 168+(i*37)%38+sin(clock*.7+i)*2
		var glow := .20+.16*sin(clock*.5+i*1.9)
		draw_rect(Rect2(x,y,3,3),Color(.62,.80,.76,glow))
		draw_rect(Rect2(x-1,y+3,5,6),Color(.30,.48,.52,glow*.6))
	draw_rect(Rect2(262,76,122,5),Color("2b2230"))
	draw_rect(Rect2(262,76,122,1),Color("8d5c55"))
	for x in [270,306,342,376]: draw_rect(Rect2(x,80,4,60),Color("221d2c"))
	draw_texture_rect_region(MAN,Rect2(262,53,16,24),Rect2(0,24,16,24),Color(.36,.30,.40))
	var tip := Vector2(260,70)
	for i in 34:
		var y := tip.y+i*4
		var x := tip.x-7+sin(clock*.6+i*.17)*i*.13
		draw_rect(Rect2(x,y,1,4),Color(.88,.75,.52,1-i/36.0))
	draw_line(tip+Vector2(5,-2),tip+Vector2(-7,0),Color("e0bf85"),1)
	for i in 3: draw_circle(Vector2(292,68),3+i*6+sin(clock*3)*.7,Color(1,.78,.42,.13))
	draw_rect(Rect2(290,66,4,6),Color("ffd98c"))
	_centre("T H E",25,17,Color("f6ddb0"))
	_centre("RED ISLAND",66,51,Color("2a1c24"),1.5)
	_centre("RED ISLAND",64,51,Color("fff0cf"))
	if shade>0: draw_rect(Rect2(0,0,384,216),Color(.04,.09,.12,shade))

func _centre(text: String, y: float, font_size: int, colour: Color, dx := 0.0) -> void:
	draw_string(FONT,Vector2(dx-60,y),text,HORIZONTAL_ALIGNMENT_CENTER,384,font_size,colour)

extends Control
## The village at dusk with one lamp lit. In the water, every window is.
## Now and then the rope on the post moves three times. Nothing here explains itself.
const FONT := preload("res://assets/fonts/red_island_17.fnt")
const HORIZON := 104
## x, width, height above the shore, and which windows it has.
const HOUSES := [[214,24,13],[236,20,18],[258,26,12],[282,18,16],[303,28,12],[329,20,17],[351,30,12]]
const TOWER := Rect2(270,64,13,40)
const PALMS := [[208,24],[253,30],[298,27],[346,31],[378,24]]
var story: Node
var clock := 0.0
var shade := 1.0
var home := false

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = Vector2(384,216)
	hide()

func _process(delta: float) -> void:
	if not visible: return
	clock += delta
	home = story.state.has("ending_whole")
	shade = move_toward(shade,0,delta*.35)
	queue_redraw()

## Three tugs, every so often, in time with the three notes that open the music.
func _tug() -> float:
	var t := fposmod(clock-3.0,18.0)
	for i in 3:
		var since := t-i*.95
		if since>0 and since<.5: return sin(since*32)*(1-since*2)
	return 0.0

func _draw() -> void:
	var sky := [Color("151a33"),Color("2e2547"),Color("6a3348"),Color("c25a45"),Color("f0a466")]
	for y in range(0,HORIZON,2):
		var t := pow(y/float(HORIZON),1.35)*4
		var i := mini(int(t),3)
		draw_rect(Rect2(0,y,384,2),(sky[i] as Color).lerp(sky[i+1],t-i))
	for i in 46:
		var y := hash(i*104729+5)%56
		draw_rect(Rect2(hash(i*7919)%384,y,1,1),Color(1,.96,.88,(.25+.35*sin(clock*.8+i*2))*(1-y/60.0)))
	for i in 5: draw_rect(Rect2(fposmod(i*97+clock*(.8+i*.2),470)-60,78+i*4,52-i*5,1),Color(.98,.62,.46,.30))
	for y in range(HORIZON,216,2):
		var t := (y-HORIZON)/112.0
		draw_rect(Rect2(0,y,384,2),Color("8c4a48").lerp(Color("241f38"),minf(1,t*2.4)).lerp(Color("0b1524"),maxf(0,t*1.5-.5)))
	_village(1)
	_village(-1)
	for i in 40:
		var y := HORIZON+2+(i*i*11)%108
		draw_rect(Rect2(fposmod(i*53+clock*(2+i%3),410)-12,y,8+i%13,1),Color(1,.76,.60,(.05+.07*sin(clock*1.1+i))*(1-(y-HORIZON)/130.0)))
	draw_rect(Rect2(196,HORIZON-1,188,2),Color("3a1d25"))
	_post()
	_centre("THE",30,17,Color("f0c39a"))
	_centre("RED ISLAND",70,51,Color("1a1026"),1.5)
	_centre("RED ISLAND",68,51,Color("ffe9cb"))
	if shade>0: draw_rect(Rect2(0,0,384,216),Color(.03,.05,.10,shade))

## Drawn once standing and once upside down. The two are not quite the same village.
func _village(up: int) -> void:
	var body := Color("3b1c26") if up>0 else Color("6b3038",.66)
	var edge := Color("7d3a35") if up>0 else Color("9a4b45",.5)
	var hill := [30,60,92,120,150,176,188]
	for i in hill.size(): _bar(390-hill[i],hill[i],i*2-1 if i else 0,2,Color("4a2230") if up>0 else Color("57283a",.6),up)
	for palm: Array in PALMS:
		_bar(palm[0],1,0,palm[1],body,up)
		for i in 5:
			_bar(palm[0]-i-1,2,palm[1]-i*i/3,1,body,up)
			_bar(palm[0]+i,2,palm[1]-i*i/3,1,body,up)
	_bar(int(TOWER.position.x),int(TOWER.size.x),0,int(TOWER.size.y),body,up)
	for i in 3: _bar(int(TOWER.position.x)+i*5,3,int(TOWER.size.y),3,body,up)
	_bar(int(TOWER.position.x),1,0,int(TOWER.size.y),edge,up)
	if up<0 or home: _bar(int(TOWER.position.x)+5,3,28,4,_glow(9),up)
	for i in HOUSES.size():
		var house: Array = HOUSES[i]
		_bar(house[0],house[1],0,house[2],body,up)
		_bar(house[0],house[1],house[2]-1,1,edge,up)
		_bar(house[0]+2,2,house[2],2,body,up)
		_bar(house[0]+house[1]-4,2,house[2],2,body,up)
		for j in 2:
			var x: int = house[0]+5+j*(house[1]-13)
			if up<0 or home or i==1 and j==0: _bar(x,3,5,4,_glow(i*2+j),up)

func _glow(i: int) -> Color:
	return Color(1,.80,.46,.72+.22*sin(clock*1.7+i*2.3))

## One block, measured from the shore line. Reflections bend, row by row.
func _bar(x: int, wide: int, from: int, high: int, colour: Color, up: int) -> void:
	if up>0:
		draw_rect(Rect2(x,HORIZON-from-high,wide,high),colour)
		return
	for row in high:
		var depth := from+row
		draw_rect(Rect2(x+roundf(sin(clock*1.2+depth*.42)*(.6+depth*.05)),HORIZON+1+depth,wide,1),colour)

func _post() -> void:
	var jolt := _tug()
	draw_rect(Rect2(212,196,172,20),Color("1a1120"))
	for x in range(212,384,14): draw_rect(Rect2(x,196,1,20),Color("0f0a16"))
	draw_rect(Rect2(212,196,172,1),Color("6a3a3e"))
	draw_rect(Rect2(218,166,8,34),Color("1a1120"))
	draw_rect(Rect2(218,166,8,1),Color("8a4a46"))
	draw_rect(Rect2(218,167,1,29),Color("5a3038"))
	for i in 3: draw_rect(Rect2(217,174+i*2,10,1),Color("c79a68"))
	var last := Vector2(217,176)
	for i in range(1,15):
		var next := Vector2(217-7*sin(minf(i/5.0,1)*PI/2)+sin(clock*.9+i*.5)*.5*(1-absf(jolt)),176+i*3+jolt*1.6)
		draw_line(last,next,Color("d9b07a"),1)
		last = next
	if absf(jolt)>.02:
		for i in 2: draw_arc(Vector2(210,214),5+i*7+absf(jolt)*4,PI,TAU,12,Color(1,.8,.6,.25),1)

func _centre(text: String, y: float, font_size: int, colour: Color, dx := 0.0) -> void:
	draw_string(FONT,Vector2(dx-66,y),text,HORIZONTAL_ALIGNMENT_CENTER,384,font_size,colour)

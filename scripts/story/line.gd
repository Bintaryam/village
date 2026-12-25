extends Control
## The rope. One tug asks for more line, two mean leave me be, three mean bring me up.
## It is the only sentence a man underwater can say, so the game keeps returning to it.
signal finished(mistakes: int)
const FONT := preload("res://assets/fonts/red_island_17.fnt")
const LEFT := Rect2(14,150,104,54)
const RIGHT := Rect2(266,150,104,54)
var story: Node
var active := false
var queue: Array = []
var lesson := false
var dead := false
var fish := false
var haul_needed := 8
var tugs := 0
var expected := ""
var stage := ""
var time := 0.0
var shown := 0
var slide := 0.0
var jerk := 0.0
var hauled := 0
var mistakes := 0
var message := ""
var pressed := ""
var press_time := 0.0
var dead_pulls := 0
## Many hands: everyone pulls together, on the drum. A pull between beats moves nothing.
const BEAT := .92
var crew := false
var verses: Array = []
var beat := 0.0
var early := 0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = Vector2(384,216)
	hide()

func play(options: Dictionary) -> int:
	queue = options.get("tugs",[3]).duplicate()
	lesson = options.get("lesson",false)
	dead = options.get("dead",false)
	fish = options.get("fish",false)
	haul_needed = options.get("haul",8)
	hauled = 0
	mistakes = 0
	dead_pulls = 0
	crew = options.get("crew",false)
	verses = options.get("words",[])
	beat = -.5
	early = 0
	message = options.get("intro","")
	active = true
	story.ui.hide_words()
	show()
	_quiet(1.4)
	if crew:
		stage = "hauling"
		expected = "haul"
		message = verses[0] if verses.size() else ""
	var result: int = await finished
	active = false
	hide()
	return result

func _quiet(seconds: float) -> void:
	stage = "quiet"
	time = seconds
	expected = ""

func _next() -> void:
	if queue.is_empty():
		finished.emit(mistakes)
		return
	tugs = queue.pop_front()
	shown = 0
	stage = "tugging"
	time = .15
	message = ""

func _process(delta: float) -> void:
	if not active: return
	jerk = move_toward(jerk,0,delta*4)
	press_time = maxf(0,press_time-delta)
	if crew:
		beat += delta
		if beat>=BEAT:
			beat -= BEAT
			jerk = maxf(jerk,.25)
			story.sfx("haul_drum",-6)
		queue_redraw()
		return
	time -= delta
	if time<=0:
		match stage:
			"quiet": _next()
			"tugging":
				if shown<tugs:
					shown += 1
					jerk = 1
					time = .46
					story.sfx("tug",-7)
					if OS.has_feature("mobile") or OS.has_feature("web"): Input.vibrate_handheld(45)
				else:
					stage = "answer"
					expected = ["","give","wait","haul"][tugs]
					time = 60.0 if lesson and tugs!=2 or tugs==3 else 2.6
					if lesson: message = ["","One. Give him rope.","Two. Leave him be.","Three. Bring him up!"][tugs]
			"answer":
				if expected=="wait": _right("Good. He's busy." if not fish else "Not yet.")
				else: _wrong("He asked for rope.")
	queue_redraw()

func _right(text: String) -> void:
	message = text
	_quiet(1.1)

func _wrong(text: String) -> void:
	mistakes += 1
	message = text
	_quiet(1.5)

func answer(kind: String) -> void:
	if not active: return
	pressed = kind
	press_time = .16
	if crew:
		if kind!="haul": return
		# After a few misses the others carry you: nobody should be stuck behind a drum they can't hear.
		if not on_beat() and early<3:
			early += 1
			jerk = .3
			message = "Together. On the drum."
			return
		if on_beat(): early = 0
		hauled += 1
		slide += 22
		jerk = 1
		story.sfx("creak",-14)
		if hauled>=haul_needed:
			finished.emit(mistakes)
			return
		message = verses[mini(hauled*verses.size()/haul_needed,verses.size()-1)] if verses.size() else ""
		return
	if stage=="hauling" or (stage=="answer" and expected=="haul" and kind=="haul"):
		if kind!="haul": return
		stage = "hauling"
		time = 60
		if dead:
			dead_pulls += 1
			jerk = .3
			story.sfx("creak",-9)
			message = ["It doesn't move.","My hands close on nothing.","Three tugs.","Three tugs.","Three tugs."][mini(dead_pulls-1,4)]
			if dead_pulls>=haul_needed: finished.emit(0)
			return
		hauled += 1
		slide += 15
		message = ""
		story.sfx("creak",-12)
		if hauled%2==1: story.sfx("tug",-15)
		if hauled>=haul_needed: finished.emit(mistakes)
		return
	if stage!="answer": return
	if kind==expected:
		if kind=="give": slide -= 22
		_right("The rope runs out through my fingers." if not fish else "Let it have a little.")
	elif expected=="wait": _wrong("Too soon. He wasn't ready." if kind=="haul" else "Now there's too much slack.")
	elif expected=="haul": _wrong_haul()
	else: _wrong("He wanted rope, not the surface.")

func on_beat() -> bool:
	return beat<.24 or beat>BEAT-.2

func _wrong_haul() -> void:
	mistakes += 1
	message = "Three. That means up!"

func _input(event: InputEvent) -> void:
	if not active: return
	var kind := ""
	if event.is_action_pressed("interact") or event.is_action_pressed("move_right"): kind = "haul"
	elif event.is_action_pressed("move_left") or event.is_action_pressed("move_down"): kind = "give"
	elif event is InputEventScreenTouch and event.pressed and not event.canceled or event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if event.position.y>110: kind = "give" if event.position.x<150 and stage!="hauling" else "haul"
	if kind!="":
		answer(kind)
		get_viewport().set_input_as_handled()

func _draw() -> void:
	if not active: return
	var y := 126.0
	draw_rect(Rect2(0,y-18,384,108),Color("10222ad8"))
	draw_rect(Rect2(0,y-18,384,1),Color("d9b98a"))
	var kick := sin(jerk*22)*jerk*5
	for x in range(-24,400,12):
		var px := x+fposmod(slide+sin(jerk*9)*jerk*9,12)
		var py := y+kick*sin(px*.02)+3*sin(px*.016)
		draw_line(Vector2(px,py-3),Vector2(px+13,py-3),Color("7a5a3c"),1)
		draw_rect(Rect2(px,py-2,13,5),Color("c39a63"))
		draw_line(Vector2(px+2,py+2),Vector2(px+9,py-2),Color("8d673f"),2)
		draw_line(Vector2(px,py-2),Vector2(px+13,py-2),Color("e3c591"),1)
	if message!="": _centre(message,146+10,Color("fff3d8"),Vector2(6,254) if crew else Vector2(96,192))
	if lesson and stage in ["tugging","answer"]:
		for i in tugs: draw_circle(Vector2(192-(tugs-1)*7+i*14,182),3,Color("ebce9a") if i<shown else Color("5c6d6d"))
	var shift := 59 if crew else 0
	if stage=="hauling":
		draw_rect(Rect2(142-shift,196,100,3),Color("5c6d6d"))
		if not dead: draw_rect(Rect2(142-shift,196,100.0*hauled/haul_needed,3),Color("ebce9a"))
	if crew:
		var near := clampf(beat/BEAT,0,1)
		draw_arc(Vector2(133,177),7,0,TAU,20,Color("ebce9a"),1)
		draw_arc(Vector2(133,177),7+(1-near)*18,0,TAU,28,Color(.92,.81,.6,.25+.6*near),1)
		if on_beat(): draw_circle(Vector2(133,177),5,Color("ebce9a"))
	if stage!="hauling": _button(LEFT,"Give rope","give",lesson and expected=="give")
	_button(RIGHT,"Haul","haul",(lesson and expected=="haul") or stage=="hauling")

func _button(box: Rect2, text: String, kind: String, glow: bool) -> void:
	var down := press_time>0 and pressed==kind
	draw_rect(box,Color("d9b98a") if down else (Color("6b5140") if glow else Color("33454a")))
	draw_rect(box,Color("ebce9a"),false,1)
	draw_string(FONT,box.position+Vector2(0,33),tr(text),HORIZONTAL_ALIGNMENT_CENTER,box.size.x,17,Color("10222a") if down else Color("fff3d8"))

func _centre(text: String, y: float, colour: Color, span := Vector2(96,192)) -> void:
	draw_string(FONT,Vector2(span.x,y),tr(text).replace("'","’"),HORIZONTAL_ALIGNMENT_CENTER,span.y,17,colour)

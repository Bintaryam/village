extends Control
signal conversation_finished(id: String)
signal line_changed(actor_id: String)
signal lock_changed(locked: bool)
signal restart_requested
signal sound_requested
const NOTEBOOK := preload("res://scripts/story/notebook.gd")
var mode := ""
var conversation_id := ""
var definition: Dictionary = {}
var line_index := 0
var wait := 0.0
var book: Control
var entries: Array = []
var toast := ""
var toast_time := 0.0
var muted := false
var restart_armed := false
var _font: Font = ThemeDB.fallback_font
var _touch_scroll := -1
var _cooldown := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	book = Control.new()
	book.set_script(NOTEBOOK)
	book.position = Vector2(28,53)
	book.size = Vector2(328,136)
	book.clip_contents = true
	book.visible = false
	add_child(book)

func notify(text: String) -> void:
	toast = text
	toast_time = 5
	queue_redraw()

func start(id: String, content: Dictionary) -> void:
	conversation_id = id
	definition = content
	line_index = 0
	mode = "dialogue"
	lock_changed.emit(true)
	_show_line()

func _show_line() -> void:
	var line: Dictionary = definition.lines[line_index]
	wait = maxf(.25,float(line.get("pause",0)))
	line_changed.emit(line.get("actor",""))
	queue_redraw()

func advance() -> void:
	if mode != "dialogue" or wait>0: return
	line_index += 1
	if line_index < definition.lines.size(): _show_line()
	else:
		var finished := conversation_id
		conversation_id = ""
		mode = ""
		line_changed.emit("")
		lock_changed.emit(false)
		_cooldown = .3
		conversation_finished.emit(finished)
	queue_redraw()

func toggle_notebook() -> void:
	if mode not in ["","notebook"] or _cooldown>0: return
	mode = "" if mode=="notebook" else "notebook"
	book.visible = mode=="notebook"
	if book.visible: book.refresh(entries)
	lock_changed.emit(mode!="")
	_cooldown = .18
	queue_redraw()

func close() -> void:
	mode = ""
	book.visible = false
	restart_armed = false
	_touch_scroll = -1
	lock_changed.emit(false)
	_cooldown = .2
	queue_redraw()

func _process(delta: float) -> void:
	wait = maxf(0,wait-delta)
	_cooldown = maxf(0,_cooldown-delta)
	toast_time = maxf(0,toast_time-delta)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_J:
			toggle_notebook()
			get_viewport().set_input_as_handled()
		elif event.keycode==KEY_ESCAPE and mode in ["menu","notebook"]:
			close()
			get_viewport().set_input_as_handled()
		elif event.keycode==KEY_M:
			sound_requested.emit()
			get_viewport().set_input_as_handled()
		elif mode=="dialogue" and event.keycode in [KEY_E,KEY_SPACE]:
			advance()
			get_viewport().set_input_as_handled()
		elif mode=="notebook" and event.keycode in [KEY_UP,KEY_DOWN,KEY_PAGEUP,KEY_PAGEDOWN]:
			book.scroll_by(-45 if event.keycode in [KEY_UP,KEY_PAGEUP] else 45)
			get_viewport().set_input_as_handled()
	if mode=="notebook":
		if event is InputEventScreenDrag and event.index==_touch_scroll:
			book.scroll_by(-event.relative.y)
			get_viewport().set_input_as_handled()
		if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			book.scroll_by(-32 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 32)
			get_viewport().set_input_as_handled()
	if event is InputEventScreenTouch and not event.pressed and event.index==_touch_scroll: _touch_scroll = -1
	var at := Vector2(-1,-1)
	if event is InputEventScreenTouch and event.pressed and not event.canceled:
		at = event.position
		if mode=="notebook" and Rect2(16,45,352,148).has_point(at): _touch_scroll = event.index
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: at = event.position
	if at.x<0: return
	if mode=="dialogue":
		if Rect2(12,121,360,87).has_point(at): advance()
		get_viewport().set_input_as_handled()
	elif mode=="notebook":
		if Rect2(305,12,65,34).has_point(at) and _cooldown<=0: close()
		get_viewport().set_input_as_handled()
	elif mode=="menu":
		if _cooldown<=0:
			if Rect2(227,31,148,30).has_point(at): close()
			elif Rect2(227,61,148,30).has_point(at): sound_requested.emit()
			elif Rect2(227,91,148,30).has_point(at):
				if restart_armed: restart_requested.emit()
				else: restart_armed = true
			elif not Rect2(222,28,155,122).has_point(at): close()
			_cooldown = .25
		get_viewport().set_input_as_handled()
	elif _cooldown<=0:
		if Rect2(6,3,91,28).has_point(at):
			toggle_notebook()
			get_viewport().set_input_as_handled()
		elif Rect2(319,3,60,28).has_point(at):
			mode = "menu"
			lock_changed.emit(true)
			_cooldown = .2
			get_viewport().set_input_as_handled()

func _paper(rect: Rect2) -> void:
	draw_rect(Rect2(rect.position+Vector2(2,3),rect.size),Color("302f28bb"))
	draw_rect(rect,Color("e3c591"))
	draw_rect(rect,Color("805b47"),false,2)
	draw_rect(rect.grow(-4),Color("b89870"),false,1)

func _text(at: Vector2, text: String, font_size := 12, width := 340.0, colour := Color("4d3e36")) -> void:
	draw_string(_font,at,text,HORIZONTAL_ALIGNMENT_LEFT,width,font_size,colour)

func _draw() -> void:
	if mode=="dialogue":
		_paper(Rect2(12,121,360,86))
		var line: Dictionary = definition.lines[line_index]
		_text(Vector2(24,139),line.speaker,12)
		draw_line(Vector2(24,144),Vector2(360,144),Color("b89870"),1)
		draw_multiline_string(_font,Vector2(24,160),line.text,HORIZONTAL_ALIGNMENT_LEFT,334,12,-1,Color("4d3e36"))
		_text(Vector2(228,198),"Listen..." if wait>0 else "Tap / E / Space  >",10,132)
	elif mode=="notebook":
		_paper(Rect2(14,12,356,193))
		_text(Vector2(28,36),"Notebook",15)
		_text(Vector2(309,34),"Close x",11,60)
		draw_line(Vector2(28,44),Vector2(355,44),Color("a37d60"),1)
		_text(Vector2(28,199),"Oldest first  |  Swipe to read",10,280)
	else:
		draw_rect(Rect2(6,3,91,26),Color("302f28b8"))
		_text(Vector2(12,20),"Notebook [J]",11,83,Color("fff3d8"))
		draw_rect(Rect2(319,3,60,26),Color("302f28b8"))
		_text(Vector2(330,20),"Menu",11,45,Color("fff3d8"))
		if mode=="menu":
			_paper(Rect2(224,30,153,116))
			_text(Vector2(235,50),"Resume",12,130)
			_text(Vector2(235,80),"Sound: off" if muted else "Sound: on",12,130)
			_text(Vector2(235,110),"Confirm restart?" if restart_armed else "Restart opening",12,135)
			_text(Vector2(235,136),"Red Island | Opening 03",9,136)
		elif toast_time>0:
			draw_rect(Rect2(79,33,237,28),Color("302f28d9"))
			draw_multiline_string(_font,Vector2(85,45),toast,HORIZONTAL_ALIGNMENT_CENTER,225,10,-1,Color("fff3d8"))

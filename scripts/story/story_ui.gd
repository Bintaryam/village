extends Control
signal conversation_finished(id: String)
signal line_changed(actor_id: String)
signal lock_changed(locked: bool)
signal sound_requested
signal menu_requested
signal babble_requested(actor_id: String)
signal babble_stopped
var typewriter := true
var quiet_scene := false
var cinematic := false
var toast_below_scene := false
var dialogue_text: Label
var _reveal_wait := 0.0
var _syllable := 0
var voice_profiles: Dictionary = {}
var clock: RefCounted
var version := ""
var build_id := ""
var testing := false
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
var _font: Font = ThemeDB.fallback_font
var _touch_scroll := -1
var _cooldown := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	book = Control.new()
	book.set_script(NOTEBOOK)
	book.position = Vector2(28,53)
	book.size = Vector2(328,122)
	book.clip_contents = true
	book.visible = false
	add_child(book)
	dialogue_text = Label.new()
	dialogue_text.position = Vector2(24,126)
	dialogue_text.size = Vector2(334,62)
	dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	dialogue_text.add_theme_font_size_override("font_size",15)
	dialogue_text.add_theme_color_override("font_color",Color("4d3e36"))
	dialogue_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialogue_text.hide()
	add_child(dialogue_text)

func notify(text: String) -> void:
	toast = text
	toast_time = 2.4 if text.begins_with("Notebook:") else 4.4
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
	babble_stopped.emit()
	dialogue_text.text = line.text
	var reading_size := 15
	while reading_size > 11 and _font.get_multiline_string_size(line.text,HORIZONTAL_ALIGNMENT_LEFT,334,reading_size).y > 63:
		reading_size -= 1
	dialogue_text.add_theme_font_size_override("font_size",reading_size)
	dialogue_text.visible_characters = 0 if typewriter and not line.has("pause") else -1
	dialogue_text.show()
	_reveal_wait = 0.0
	_syllable = 0
	line_changed.emit(line.get("actor",""))
	queue_redraw()

func advance() -> void:
	if mode != "dialogue": return
	if dialogue_text.visible_characters >= 0:
		dialogue_text.visible_characters = -1
		babble_stopped.emit()
		return
	if wait > 0.0: return
	line_index += 1
	if line_index < definition.lines.size(): _show_line()
	else:
		var finished := conversation_id
		babble_stopped.emit()
		dialogue_text.hide()
		conversation_id = ""
		mode = ""
		line_changed.emit("")
		lock_changed.emit(false)
		_cooldown = .3
		conversation_finished.emit(finished)
	queue_redraw()

func toggle_notebook() -> void:
	if quiet_scene: return
	if mode not in ["","notebook"] or _cooldown>0: return
	mode = "" if mode=="notebook" else "notebook"
	book.visible = mode=="notebook"
	if book.visible: book.refresh(entries)
	lock_changed.emit(mode!="")
	_cooldown = .18
	queue_redraw()

func close() -> void:
	babble_stopped.emit()
	dialogue_text.hide()
	mode = ""
	book.visible = false
	_touch_scroll = -1
	lock_changed.emit(false)
	_cooldown = .2
	queue_redraw()

func _process(delta: float) -> void:
	wait = maxf(0,wait-delta)
	if mode == "dialogue" and dialogue_text.visible_characters >= 0:
		reveal(delta)
	_cooldown = maxf(0,_cooldown-delta)
	toast_time = maxf(0,toast_time-delta)
	queue_redraw()

func reveal(delta: float) -> void:
	_reveal_wait -= delta
	var sentence := dialogue_text.text
	var actor: String = definition.lines[line_index].get("actor","")
	var profile: String = voice_profiles.get(actor,"man")
	var interval := 7 if profile in ["elder","rough"] else (4 if profile == "child" else 5)
	while _reveal_wait <= 0 and dialogue_text.visible_characters < sentence.length():
		var letter := sentence[dialogue_text.visible_characters]
		dialogue_text.visible_characters += 1
		_reveal_wait += .026
		if letter in [",",";",":",".","?","!","—"]:
			_reveal_wait += .11 if letter == "," else .19
			_syllable = 0
		elif letter.to_lower() != letter.to_upper() or letter.is_valid_int():
			if _syllable % interval == 0: babble_requested.emit(actor)
			_syllable += 1
	if dialogue_text.visible_characters >= sentence.length():
		dialogue_text.visible_characters = -1
		babble_stopped.emit()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_J:
			toggle_notebook()
			get_viewport().set_input_as_handled()
		elif event.keycode==KEY_ESCAPE and mode=="notebook":
			close()
			get_viewport().set_input_as_handled()
		elif event.keycode==KEY_ESCAPE and mode=="":
			menu_requested.emit()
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
		if mode=="notebook" and Rect2(16,45,352,130).has_point(at): _touch_scroll = event.index
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: at = event.position
	if at.x<0: return
	if mode in ["panel","storage","digging","ending"]: return
	if mode=="dialogue":
		if Rect2(12,96,360,112).has_point(at): advance()
		get_viewport().set_input_as_handled()
	elif mode=="notebook":
		if Rect2(15,176,98,28).has_point(at):
			book.scroll_by(-book.content_height)
		elif Rect2(271,176,98,28).has_point(at):
			book.scroll_by(book.content_height)
		elif Rect2(22,14,280,30).has_point(at):
			book.select_filter(int((at.x-22)/70))
			queue_redraw()
		elif Rect2(305,12,65,34).has_point(at) and _cooldown<=0: close()
		get_viewport().set_input_as_handled()
	elif _cooldown<=0:
		if Rect2(6,3,91,28).has_point(at):
			toggle_notebook()
			get_viewport().set_input_as_handled()
		elif Rect2(319,3,60,28).has_point(at):
			menu_requested.emit()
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
	if mode in ["panel","storage"]: return
	if cinematic:
		return
	if quiet_scene:
		_text(Vector2(330,20),"Menu",11,45,Color("fff3d8"))
		return
	if mode=="dialogue":
		_paper(Rect2(12,96,360,111))
		var line: Dictionary = definition.lines[line_index]
		_text(Vector2(24,115),line.speaker,14)
		draw_line(Vector2(24,121),Vector2(360,121),Color("b89870"),1)
		_text(Vector2(228,198),"Tap to show line" if dialogue_text.visible_characters>=0 else ("Listen..." if wait>0 else "Tap / E / Space  >"),12,132)
	elif mode=="notebook":
		_paper(Rect2(14,12,356,193))
		for i in range(4):
			_text(Vector2(24+70*i,34),["All","Observations","Leads","Encounters"][i],10,69)
		draw_rect(Rect2(24+70*book.selected,39,60,2),Color("934c34"))
		_text(Vector2(309,34),"Close x",11,60)
		draw_line(Vector2(28,44),Vector2(355,44),Color("a37d60"),1)
		draw_line(Vector2(28,177),Vector2(355,177),Color("a37d60"),1)
		_text(Vector2(28,194),"< Earliest",11,83,Color("823d29"))
		_text(Vector2(149,194),"Swipe to read",10,100,Color("775238"))
		_text(Vector2(299,194),"Latest >",11,61,Color("823d29"))
	else:
		if clock!=null:
			var stamp: Dictionary = clock.stamp()
			draw_rect(Rect2(240,3,74,28),Color("302f28b8"))
			if clock.is_night():
				draw_circle(Vector2(303,11),4,Color("f9dfaf"))
				draw_circle(Vector2(305,10),3,Color("4f4a42"))
			else:
				draw_circle(Vector2(303,11),3,Color("ffd488"))
				for direction in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
					draw_rect(Rect2(Vector2(303,11)+direction*5,Vector2.ONE),Color("ffd488"))
			_text(Vector2(245,14),"Day "+str(stamp.day),10,69,Color("fff3d8"))
			_text(Vector2(245,26),clock.format_time(stamp),10,69,Color("fff3d8"))
		_text(Vector2(147,213),("TEST | " if testing else "")+"v"+version+(" "+build_id if build_id!="" else ""),9,160,Color("fff3d8"))
		draw_rect(Rect2(6,3,91,26),Color("302f28b8"))
		draw_rect(Rect2(14,9,11,14),Color("e5bd81"))
		draw_rect(Rect2(16,9,1,14),Color("884831"))
		draw_rect(Rect2(18,18,7,3),Color("fff0cf"))
		draw_rect(Rect2(21,18,2,6),Color("a14b36"))
		_text(Vector2(31,20),"Notebook",11,65,Color("fff3d8"))
		draw_rect(Rect2(319,3,60,26),Color("302f28b8"))
		_text(Vector2(330,20),"Menu",11,45,Color("fff3d8"))
		if toast_time>0:
			var toast_font := 12 if toast_below_scene else 10
			var height := _font.get_multiline_string_size(toast,HORIZONTAL_ALIGNMENT_CENTER,225,toast_font).y
			var top := minf(171,202-height) if toast_below_scene else 33.0
			draw_rect(Rect2(79,top,237,height+8),Color("302f28d9"))
			draw_multiline_string(_font,Vector2(85,top+toast_font+2),toast,HORIZONTAL_ALIGNMENT_CENTER,225,toast_font,-1,Color("fff3d8"))

extends Control
## Dialogue, choices, narration, notebook and menus. One control owns every modal so input is never shared.
signal advanced
signal picked(index: int)
signal menu_requested
signal babble(actor: String)
const FONT := preload("res://assets/fonts/red_island_17.fnt")
const BIG := preload("res://assets/fonts/red_island_large.fnt")
const BODY := 17
const SMALL := 17
const INK := Color("3d2f28")
const PAPER := Color("e7cd9d")
const EDGE := Color("6d4a39")
const NIGHT := Color("10222a")
const CREAM := Color("fff3d8")
const GOLD := Color("ebce9a")
const NOTE_BUTTON := Rect2(4,3,88,24)
const MENU_BUTTON := Rect2(326,3,54,24)
var story: Node
var mode := ""
var pad := false
var pad_kind := ""
var speaker := ""
var actor := ""
var portrait: Texture2D
var words: Label
var top := false
var typewriter := true
var options: Array = []
var selected := 0
var book_tab := 0
var book_scroll := 0.0
var book_height := 0.0
var page_at := 0
var page_held := ""
var page_says := ""
var pages: Array = []
var menu_title := ""
var rows: Array = []
var menu_scroll := 0
var cancel: Callable
var toast := ""
var toast_time := 0.0
var card := ""
var card_detail := ""
var card_time := 0.0
var bars := 0.0
var prompt := ""
var prompt_at := Vector2.ZERO
var _wait := 0.0
var _count := 0
var _cool := 0.0
var _drag := -1
var _moved := false
var _down := Vector2.ZERO

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = Vector2(384,216)
	words = Label.new()
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	words.add_theme_font_override("font",FONT)
	words.add_theme_font_size_override("font_size",BODY)
	words.add_theme_constant_override("line_spacing",-1)
	words.mouse_filter = MOUSE_FILTER_IGNORE
	words.hide()
	add_child(words)

func large() -> bool: return story.settings.values.large

## The words box. Large print takes more of the picture, and only when it is asked for.
func box() -> Rect2:
	var high := 100.0 if large() else 72.0
	return Rect2(6,212-high if not top else 4.0,372,high)

func _face() -> void:
	words.add_theme_font_override("font",BIG if large() else FONT)
	words.add_theme_font_size_override("font_size",20 if large() else BODY)

## What to press, named the way the thing in your hands names it.
func key(action: String) -> String:
	if not pad: return {"interact":"E","notebook":"J","menu":"Esc"}[action]
	var sony := pad_kind.contains("PS") or pad_kind.contains("Sony") or pad_kind.contains("DualS")
	return {"interact":"X" if sony else "A","notebook":"Triangle" if sony else "Y","menu":"Options" if sony else "Start"}[action]

static func set_type(text: String) -> String:
	return (" "+text).replace(" '"," ‘").replace("('","(‘").trim_prefix(" ").replace("'","’").replace("...","…")

func say(id: String, title: String, face: Texture2D, text: String) -> void:
	mode = "say"
	actor = id
	speaker = title
	portrait = face
	var box := self.box()
	var left := 64.0 if face!=null else 14.0
	words.position = box.position+Vector2(left,19 if title!="" else 11)
	words.size = Vector2(box.size.x-left-12,box.size.y-20)
	words.add_theme_color_override("font_color",INK)
	words.text = set_type(tr(text))
	_open()

## Narration sits on the dark, unframed, so it never looks like somebody talking.
func narrate(text: String) -> void:
	mode = "narrate"
	actor = ""
	speaker = ""
	portrait = null
	var box := self.box()
	words.position = box.position+Vector2(20,11)
	words.size = Vector2(332,box.size.y-20)
	words.add_theme_color_override("font_color",CREAM)
	words.text = set_type(tr(text))
	_open()

func _open() -> void:
	_face()
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if mode=="narrate" else HORIZONTAL_ALIGNMENT_LEFT
	words.visible_characters = 0 if typewriter else -1
	words.show()
	_wait = .04
	_count = 0
	_cool = .12
	queue_redraw()

func choose(list: Array) -> void:
	options = list
	selected = 0
	mode = "choose"
	words.visible_characters = -1
	_cool = .3
	queue_redraw()

func hide_words() -> void:
	mode = ""
	words.hide()
	options = []
	queue_redraw()

func notify(text: String) -> void:
	toast = set_type(tr(text))
	toast_time = 3.0

func chapter(title: String, detail := "", seconds := 3.4) -> void:
	card = tr(title)
	card_detail = tr(detail)
	card_time = seconds

func open_menu(title: String, list: Array, on_cancel := Callable()) -> void:
	words.hide()
	menu_title = title
	rows = list
	cancel = on_cancel
	selected = 0
	menu_scroll = 0
	mode = "menu"
	_cool = .2
	queue_redraw()

func open_book() -> void:
	mode = "book"
	book_tab = 0
	book_scroll = 0
	page_at = 0
	page_held = ""
	page_says = ""
	_cool = .15
	story.sfx("rug",-12)

func close() -> void:
	mode = ""
	words.hide()
	_cool = .15
	queue_redraw()

func _process(delta: float) -> void:
	_cool = maxf(0,_cool-delta)
	toast_time = maxf(0,toast_time-delta)
	card_time = maxf(0,card_time-delta)
	bars = move_toward(bars,1.0 if story.busy and not story.dive.active and not story.dream.active else 0.0,delta*4)
	if words.visible and words.visible_characters>=0: _reveal(delta)
	queue_redraw()

func _used() -> void:
	if is_inside_tree(): get_viewport().set_input_as_handled()

func _reveal(delta: float) -> void:
	_wait -= delta
	while _wait<=0 and words.visible_characters<words.text.length():
		var letter := words.text[words.visible_characters]
		words.visible_characters += 1
		_wait += .021
		if letter in [",",";",":"]: _wait += .09
		elif letter in [".","?","!","…"]: _wait += .2
		elif letter!=" ":
			if _count%4==0 and actor!="": babble.emit(actor)
			_count += 1
	if words.visible_characters>=words.text.length(): words.visible_characters = -1

func revealed() -> bool:
	return words.visible_characters<0

func _confirm() -> void:
	if _cool>0: return
	match mode:
		"say","narrate":
			if not revealed():
				words.visible_characters = -1
				_cool = .08
			else:
				_cool = .1
				advanced.emit()
		"choose": _pick(selected)
		"menu","title": _run(selected)
		"book":
			if book_tab==1 and pages.size()>1: _hold(page_at)
			else: close()

func _pick(index: int) -> void:
	if index<0 or index>=options.size(): return
	mode = ""
	options = []
	_cool = .2
	story.sfx("wood",-20)
	picked.emit(index)

func _run(index: int) -> void:
	if index<0 or index>=rows.size() or not rows[index].has("run"): return
	_cool = .18
	story.sfx("wood",-20)
	rows[index].run.call()

func _move(step: int) -> void:
	if mode=="choose": selected = posmod(selected+step,options.size())
	elif mode in ["menu","title"]:
		for i in rows.size():
			selected = posmod(selected+step,rows.size())
			if rows[selected].has("run"): break
		menu_scroll = clampi(menu_scroll,maxi(0,selected-4),selected)
	elif mode=="book":
		if book_tab==1 and pages.size()>1:
			page_at = clampi(page_at+step,0,pages.size()-1)
			var box: Rect2 = pages[page_at].box
			if box.position.y<48: _scroll(box.position.y-50)
			elif box.end.y>178: _scroll(minf(box.end.y-176,box.position.y-50))
		else: _scroll(step*30)

## One page, then another. The notebook says whether they belong together.
func _hold(index: int) -> void:
	if _cool>0 or index<0 or index>=pages.size(): return
	_cool = .15
	page_at = index
	var id: String = pages[index].id
	story.sfx("rug",-16)
	if page_held=="":
		page_held = id
		page_says = ""
	elif page_held==id: page_held = ""
	else:
		page_says = story.weigh(page_held,id)
		page_held = ""

func _scroll(amount: float) -> void:
	book_scroll = clampf(book_scroll+amount,0,maxf(0,book_height-(138 if book_tab!=1 else 114)))

func choice_box(index: int) -> Rect2:
	var height := options.size()*21.0
	var base: float = (box().position.y-6-height) if not top else box().end.y+4
	return Rect2(96,base+index*21,282,19)

func menu_box(index: int) -> Rect2:
	return Rect2(52,50+(index-menu_scroll)*26,280,24)

func title_box(index: int) -> Rect2:
	var step := mini(21,120/maxi(1,rows.size()))
	return Rect2(66,94+index*step,132,mini(19,step))

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or event is InputEventJoypadMotion and absf(event.axis_value)>.5:
		pad = true
		pad_kind = Input.get_joy_name(event.device)
	elif event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch: pad = false
	if story.line.active: return
	if story.dream.active and mode=="":
		if story.dream.input(event): _used()
		return
	if event is InputEventKey and event.echo and not mode=="book": return
	if mode=="":
		if story.busy or story.dive.active: return
		if event.is_action_pressed("menu"):
			menu_requested.emit()
			_used()
		elif event.is_action_pressed("notebook"):
			open_book()
			_used()
	else:
		var used := true
		if event.is_action_pressed("move_up"): _move(-1)
		elif event.is_action_pressed("move_down"): _move(1)
		elif mode=="book" and event.is_action_pressed("move_left"): _tab(-1)
		elif mode=="book" and event.is_action_pressed("move_right"): _tab(1)
		elif event.is_action_pressed("interact"): _confirm()
		elif event.is_action_pressed("menu") or event.is_action_pressed("notebook"):
			if mode=="book" and _cool<=0: close()
			elif mode=="menu" and cancel.is_valid() and _cool<=0: cancel.call()
		else: used = false
		if used: _used()
	_pointer(event)

func _tab(step: int) -> void:
	book_tab = posmod(book_tab+step,tabs().size())
	_turn()

func tabs() -> Array:
	return ["Now","Pages","People"]+(["Dreams"] if story.state.has("dreamt") else [])

func _tab_box(i: int) -> Rect2:
	var wide := 280.0/tabs().size()
	return Rect2(20+wide*i,12,wide,30)

func _turn() -> void:
	book_scroll = 0
	page_at = 0
	page_held = ""
	page_says = ""

func _pointer(event: InputEvent) -> void:
	if event is InputEventMouseMotion and mode in ["choose","menu","title"]:
		for i in (options.size() if mode=="choose" else rows.size()):
			var spot := choice_box(i) if mode=="choose" else (menu_box(i) if mode=="menu" else title_box(i))
			if spot.has_point(event.position) and (mode=="choose" or rows[i].has("run") and (mode=="title" or i>=menu_scroll and i<menu_scroll+6)): selected = i
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		if mode=="book": _scroll(-24 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 24)
		elif mode=="menu": _move(-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
	if event is InputEventScreenDrag and event.index==_drag:
		if event.position.distance_to(_down)>6: _moved = true
		if mode=="book": _scroll(-event.relative.y)
		_used()
		return
	var press: bool = event is InputEventScreenTouch and event.pressed and not event.canceled
	if press and mode=="book":
		_drag = event.index
		_down = event.position
		_moved = false
		if Rect2(14,12,356,30).has_point(event.position): _tap(event.position)
		_used()
		return
	if event is InputEventScreenTouch and not event.pressed and event.index==_drag:
		_drag = -1
		if mode=="book" and book_tab==1 and not _moved and _down.y>=42: _tap(_down)
		_used()
		return
	if press or event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if _tap(event.position): _used()

func _tap(point: Vector2) -> bool:
	match mode:
		"say","narrate":
			_confirm()
			return true
		"choose":
			if not revealed(): words.visible_characters = -1
			if _cool<=0:
				for i in options.size():
					if choice_box(i).grow(1).has_point(point): _pick(i)
			return true
		"title":
			if _cool<=0:
				for i in rows.size():
					if title_box(i).has_point(point): _run(i)
			return true
		"menu":
			if _cool<=0:
				for i in range(menu_scroll,mini(rows.size(),menu_scroll+6)):
					if menu_box(i).has_point(point):
						selected = i
						_run(i)
						return true
				if cancel.is_valid() and Rect2(300,8,70,32).has_point(point): cancel.call()
				elif rows.size()>6 and Rect2(334,50,36,70).has_point(point): _move(-1)
				elif rows.size()>6 and Rect2(334,130,36,70).has_point(point): _move(1)
			return true
		"book":
			if Rect2(310,10,60,32).has_point(point): close()
			elif Rect2(20,12,280,30).has_point(point):
				for i in tabs().size(): if _tab_box(i).has_point(point): book_tab = i
				_turn()
			elif book_tab==1 and pages.size()>1:
				for i in pages.size():
					if pages[i].box.has_point(point): _hold(i)
			return true
	if story.busy or story.dive.active or _cool>0: return false
	if NOTE_BUTTON.grow(2).has_point(point):
		open_book()
		return true
	if MENU_BUTTON.grow(2).has_point(point):
		menu_requested.emit()
		return true
	return false

func _text(at: Vector2, text: String, colour: Color, width := -1.0, font_size := SMALL, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(FONT,at.round(),set_type(tr(text)),align,width,font_size,colour)

func _paper(box: Rect2) -> void:
	draw_rect(Rect2(box.position+Vector2(2,2),box.size),Color("1b1a1ca0"))
	draw_rect(box,PAPER)
	draw_rect(box,EDGE,false,2)
	draw_rect(box.grow(-3),Color("c5a271"),false,1)

func _draw() -> void:
	if bars>0 and mode not in ["menu","book"]:
		draw_rect(Rect2(0,0,384,10*bars),NIGHT)
		draw_rect(Rect2(0,216-10*bars,384,10),NIGHT)
	match mode:
		"menu": _draw_menu()
		"title": _draw_title_rows()
		"book": _draw_book()
		"say","narrate","choose": _draw_words()
		"": _draw_hud()
	if card_time>0:
		var alpha := minf(1,minf(card_time*1.4,(3.4-card_time)*2.2 if card_time>2.9 else 1.0))
		draw_rect(Rect2(0,76,384,58),Color(NIGHT,.72*alpha))
		_text(Vector2(0,109),card,Color(GOLD,alpha),384,34,HORIZONTAL_ALIGNMENT_CENTER)
		_text(Vector2(0,127),card_detail,Color(CREAM,alpha),384,SMALL,HORIZONTAL_ALIGNMENT_CENTER)
	if toast_time>0 and mode in ["","say","narrate"]:
		var alpha := minf(1,toast_time*2)
		var width := FONT.get_string_size(toast,HORIZONTAL_ALIGNMENT_LEFT,-1,SMALL).x+16
		var y := (46.0 if story.dive.active else 32.0) if mode=="" else (13.0 if not top else 80.0)
		draw_rect(Rect2(192-width/2,y,width,19),Color(NIGHT,.8*alpha))
		_text(Vector2(0,y+14),toast,Color(CREAM,alpha),384,SMALL,HORIZONTAL_ALIGNMENT_CENTER)

func _draw_words() -> void:
	if not words.visible: return
	var box := self.box()
	if speaker=="" and portrait==null:
		draw_rect(box,Color(NIGHT,.86))
		draw_rect(Rect2(box.position.x,box.position.y,box.size.x,1),Color("8d7350"))
		draw_rect(Rect2(box.position.x,box.end.y-1,box.size.x,1),Color("8d7350"))
	else:
		_paper(box)
		if portrait!=null: draw_texture(portrait,box.position+Vector2(8,10))
		_text(box.position+Vector2(64 if portrait!=null else 14,17),speaker,Color("8a3f2c"))
	if mode!="choose" and revealed():
		var bounce := roundf(sin(Time.get_ticks_msec()*.006)*1.5)
		var tip := box.end+Vector2(-14,-11+bounce)
		draw_colored_polygon(PackedVector2Array([tip+Vector2(-4,0),tip+Vector2(4,0),tip+Vector2(0,5)]),Color("8a3f2c") if speaker!="" else GOLD)
	if mode=="choose":
		for i in options.size():
			var row := choice_box(i)
			draw_rect(row,GOLD if i==selected else Color(NIGHT,.92))
			draw_rect(row,Color("8d7350"),false,1)
			_text(row.position+Vector2(10,15),options[i],NIGHT if i==selected else CREAM,264,BODY)

func _draw_hud() -> void:
	if story.dream.active and story.dream.free:
		draw_rect(MENU_BUTTON,Color(NIGHT,.5))
		_text(Vector2(326,20),"Wake",CREAM,54,SMALL,HORIZONTAL_ALIGNMENT_CENTER)
		if story.dream.owned().size()>1:
			draw_rect(NOTE_BUTTON,Color(NIGHT,.5))
			_text(Vector2(4,20),story.dream.SHAPE_NAMES[story.dream.shape],CREAM,88,SMALL,HORIZONTAL_ALIGNMENT_CENTER)
		return
	if story.busy or story.dive.active or story.line.active or story.title.visible: return
	draw_rect(NOTE_BUTTON,Color(NIGHT,.62))
	draw_rect(Rect2(10,8,11,14),Color("e5bd81"))
	draw_rect(Rect2(12,8,1,14),Color("884831"))
	draw_rect(Rect2(14,12,5,1),EDGE)
	draw_rect(Rect2(14,15,4,1),EDGE)
	_text(Vector2(27,20),"Notebook",CREAM)
	draw_rect(MENU_BUTTON,Color(NIGHT,.62))
	_text(Vector2(326,20),"Menu",CREAM,54,SMALL,HORIZONTAL_ALIGNMENT_CENTER)
	if story.settings.values.guidance:
		var aim: String = story.objective_text()
		if aim!="" and card_time<=0:
			var wide := minf(228,FONT.get_string_size(tr(aim),HORIZONTAL_ALIGNMENT_LEFT,-1,SMALL).x+12)
			draw_rect(Rect2(209-wide/2,3,wide,19),Color(NIGHT,.55))
			_text(Vector2(95,17),aim,CREAM,228,SMALL,HORIZONTAL_ALIGNMENT_CENTER)
		for pip: Dictionary in story.pips(): _pip(pip)
	if prompt!="" and card_time<=0:
		var width := FONT.get_string_size(set_type(tr(prompt)),HORIZONTAL_ALIGNMENT_LEFT,-1,SMALL).x+12
		var at := prompt_at.clamp(Vector2(width/2+4,42),Vector2(380-width/2,200))
		draw_rect(Rect2((at-Vector2(width/2,16)).round(),Vector2(width,18)),Color(NIGHT,.82))
		draw_rect(Rect2((at+Vector2(-2,2)).round(),Vector2(4,1)),Color(NIGHT,.82))
		_text(at-Vector2(width/2-6,2),prompt,GOLD)

func _pip(pip: Dictionary) -> void:
	var at: Vector2 = pip.at
	var bounce := roundf(sin(Time.get_ticks_msec()*.005)*2)
	if pip.edge:
		var direction: Vector2 = pip.direction
		var side := direction.orthogonal()
		draw_colored_polygon(PackedVector2Array([at+direction*6,at-direction*3+side*5,at-direction*3-side*5]),NIGHT)
		draw_colored_polygon(PackedVector2Array([at+direction*4,at-direction*2+side*3,at-direction*2-side*3]),GOLD)
	else:
		at.y += bounce
		draw_colored_polygon(PackedVector2Array([at+Vector2(-5,-6),at+Vector2(5,-6),at+Vector2(0,1)]),NIGHT)
		draw_colored_polygon(PackedVector2Array([at+Vector2(-3,-5),at+Vector2(3,-5),at+Vector2(0,-1)]),GOLD)

func _draw_title_rows() -> void:
	for i in rows.size():
		var box := title_box(i)
		if i==selected:
			draw_rect(box,Color(NIGHT,.7))
			draw_rect(Rect2(box.position,Vector2(2,box.size.y)),GOLD)
		_text(box.position+Vector2(0,box.size.y-4),rows[i].label,GOLD if i==selected else CREAM,132,BODY,HORIZONTAL_ALIGNMENT_CENTER)
		if rows[i].get("detail","")!="" and i==selected: _text(Vector2(0,212),rows[i].detail,Color(CREAM,.8),378,SMALL,HORIZONTAL_ALIGNMENT_RIGHT)

func _draw_menu() -> void:
	draw_rect(Rect2(0,0,384,216),Color(NIGHT,.6))
	_paper(Rect2(14,8,356,202))
	_text(Vector2(52,34),menu_title,Color("8a3f2c"),250,17)
	if cancel.is_valid(): _text(Vector2(300,34),"Back",Color("8a3f2c"),58,SMALL,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in range(menu_scroll,mini(rows.size(),menu_scroll+6)):
		var row: Dictionary = rows[i]
		var box := menu_box(i)
		var live := row.has("run")
		if i==selected and live: draw_rect(box,Color("d0a56b"))
		draw_rect(Rect2(box.position+Vector2(0,24),Vector2(280,1)),Color("c5a271"))
		var quiet: String = row.get("detail","")
		_text(box.position+Vector2(8,17),row.label,INK if live else Color("856b52"),264,BODY if live else SMALL)
		if quiet!="": _text(box.position+Vector2(8,17),quiet,Color("856b52"),264,SMALL,HORIZONTAL_ALIGNMENT_RIGHT)
	if menu_scroll>0: draw_colored_polygon(PackedVector2Array([Vector2(346,66),Vector2(354,66),Vector2(350,60)]),EDGE)
	if rows.size()>menu_scroll+6: draw_colored_polygon(PackedVector2Array([Vector2(346,186),Vector2(354,186),Vector2(350,192)]),EDGE)

func _draw_book() -> void:
	draw_rect(Rect2(0,0,384,216),Color(NIGHT,.6))
	_paper(Rect2(14,8,356,202))
	for i in tabs().size():
		var tab := _tab_box(i)
		_text(Vector2(tab.position.x,31),tabs()[i],Color("8a3f2c") if i==book_tab else Color("856b52"),tab.size.x,BODY,HORIZONTAL_ALIGNMENT_CENTER)
		if i==book_tab: draw_rect(Rect2(tab.get_center().x-26,36,52,1),Color("8a3f2c"))
	_text(Vector2(316,31),"Close",Color("8a3f2c"),46,SMALL,HORIZONTAL_ALIGNMENT_RIGHT)
	var clip := Rect2(24,42,336,162)
	if book_tab==1:
		clip.size.y = 138
		draw_rect(Rect2(24,183,336,1),Color("c5a271"))
		var help := "Choose a page, then another, to hold them together" if page_held=="" else "Now choose the page that belongs with it"
		if pages.size()<2: help = ""
		_text(Vector2(24,198),page_says if page_says!="" else help,Color("8a3f2c") if page_says!="" else Color("856b52"),336,SMALL,HORIZONTAL_ALIGNMENT_CENTER)
	pages = []
	var y := clip.position.y+8-book_scroll
	var list: Array = story.book_page(book_tab)
	for entry: Dictionary in list:
		var left := clip.position.x+4
		var face: Texture2D = entry.get("face")
		var text := set_type(tr(entry.text))
		var inset := 56.0 if face!=null else 0.0
		var height := (BIG if large() else FONT).get_multiline_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,318-inset,20 if large() else BODY).y
		var head := 18.0 if entry.title!="" else 0.0
		var block := maxf(height+4+head,60.0 if face!=null else 0.0)
		if entry.has("id"):
			var box := Rect2(26,y-2,330,block+4)
			var seen := box.intersection(Rect2(clip.position-Vector2(0,1),clip.size))
			if seen.size.y>0:
				if entry.id==page_held: draw_rect(seen,Color("d0a56b"))
				elif pages.size()==page_at: draw_rect(seen,Color("dcbd89"))
			pages.append({"id":entry.id,"box":box})
		if y+block>clip.position.y-40 and y<clip.end.y:
			if face!=null and y>clip.position.y-4 and y+52<clip.end.y: draw_texture(face,Vector2(left,y))
			if y+8>clip.position.y and y+10<clip.end.y: _text(Vector2(left+inset,y+11),entry.title,Color("8a3f2c") if not entry.get("worked",false) else Color("2f6664"),310-inset)
			_lines(text,Vector2(left+inset,y+11+head),318-inset,clip)
		y += block+8
	book_height = y+book_scroll-clip.position.y
	if book_height>clip.size.y:
		var span := clip.size.y
		draw_rect(Rect2(362,clip.position.y+book_scroll/book_height*span,2,span*span/book_height),EDGE)

func _lines(text: String, at: Vector2, width: float, clip: Rect2) -> void:
	var paragraph := TextParagraph.new()
	paragraph.width = width
	var font: Font = BIG if large() else FONT
	var size_now := 20 if large() else BODY
	paragraph.add_string(text,font,size_now)
	var step := font.get_height(size_now)-1
	for i in paragraph.get_line_count():
		var y := at.y+i*step
		if y>clip.position.y+8 and y<clip.end.y: paragraph.draw_line(get_canvas_item(),Vector2(at.x,roundf(y-font.get_ascent(size_now))),i,INK)

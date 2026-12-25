extends Control
signal chosen(id: String)
signal dismissed
var title := ""
var title_screen := false
var rows: Array = []
var scroll := 0.0
var content_height := 0.0
var _finger := -1
var _down := Vector2.ZERO
var _dragged := false
var _cooldown := .2
var body: Control
var icons: Dictionary = {}
var _font: Font = ThemeDB.fallback_font

class Body extends Control:
	var panel: Control
	func _draw() -> void:
		var y: float = 17.0-panel.scroll
		for row: Dictionary in panel.rows:
			var colour := Color("4d3e36") if not row.get("disabled",false) or row.id=="" else Color("947b60")
			var x := 5.0
			if panel.icons.has(row.get("icon","")):
				draw_texture_rect(panel.icons[row.icon],Rect2(5,y-12,16,16),false)
				x = 26
			draw_string(panel._font,Vector2(x,y),row.label,HORIZONTAL_ALIGNMENT_LEFT,310,12,colour)
			if row.get("detail","")!="": draw_string(panel._font,Vector2(5,y+13),row.detail,HORIZONTAL_ALIGNMENT_LEFT,310,10,colour)
			draw_line(Vector2(5,y+22),Vector2(309,y+22),Color("bea078"),1)
			y += 39
		panel.content_height = panel.rows.size()*39.0
		if panel.content_height>size.y:
			draw_rect(Rect2(319,panel.scroll/panel.content_height*size.y,3,size.y*size.y/panel.content_height),Color("a37d60"))

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	body = Body.new()
	body.panel = self
	body.position = Vector2(28,48)
	body.size = Vector2(328,143)
	body.clip_contents = true
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(body)
	visible = false

func show_list(heading: String, items: Array) -> void:
	title_screen = false
	title = heading
	rows = items
	icons.clear()
	for row: Dictionary in rows:
		if row.get("icon","")!="" and ResourceLoader.exists(row.icon): icons[row.icon] = load(row.icon)
	scroll = 0
	_cooldown = .2
	visible = true
	queue_redraw()
	body.queue_redraw()

func show_title() -> void:
	title_screen = true
	queue_redraw()

func _process(delta: float) -> void:
	_cooldown = maxf(0,_cooldown-delta)

func _scroll(amount: float) -> void:
	scroll = clampf(scroll+amount,0,maxf(0,rows.size()*39.0-143))
	body.queue_redraw()

func _activate(at: Vector2) -> void:
	if _cooldown>0: return
	_cooldown = .22
	if Rect2(300,8,70,39).has_point(at) and not title_screen: dismissed.emit()
	elif Rect2(22,48,338,143).has_point(at):
		var i := int((at.y-48+scroll)/39)
		if i>=0 and i<rows.size() and not rows[i].get("disabled",false): chosen.emit(rows[i].id)

func _input(event: InputEvent) -> void:
	if not visible: return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE and not title_screen: dismissed.emit()
		if title_screen and event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] and _cooldown<=0:
			_cooldown = .22
			chosen.emit(rows[0].id)
		if event.keycode in [KEY_UP,KEY_PAGEUP]: _scroll(-65)
		if event.keycode in [KEY_DOWN,KEY_PAGEDOWN]: _scroll(65)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch:
		if event.pressed and not event.canceled and _finger==-1:
			_finger = event.index
			_down = event.position
			_dragged = false
		elif event.index==_finger and (not event.pressed or event.canceled):
			_finger = -1
			if not _dragged and not event.canceled: _activate(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index==_finger:
		if event.position.distance_to(_down)>5: _dragged = true
		if _dragged: _scroll(-event.relative.y)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT: _activate(event.position)
		if event.button_index==MOUSE_BUTTON_WHEEL_UP: _scroll(-39)
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN: _scroll(39)
		get_viewport().set_input_as_handled()

func _draw() -> void:
	if title_screen:
		draw_rect(Rect2(0,0,384,216),Color("183838c9"))
	draw_rect(Rect2(14,12,356,193),Color("e3c591"))
	draw_rect(Rect2(14,12,356,193),Color("805b47"),false,2)
	draw_rect(Rect2(19,17,346,183),Color("b89870"),false,1)
	if title_screen:
		draw_string(_font,Vector2(28,38),title,HORIZONTAL_ALIGNMENT_CENTER,328,23,Color("4d3e36"))
		draw_string(_font,Vector2(28,200),"v"+str(ProjectSettings.get_setting("application/config/version")),HORIZONTAL_ALIGNMENT_RIGHT,325,10,Color("82634a"))
		return
	draw_string(_font,Vector2(28,36),title,HORIZONTAL_ALIGNMENT_LEFT,269,13,Color("4d3e36"))
	draw_string(_font,Vector2(309,34),"Close x",HORIZONTAL_ALIGNMENT_LEFT,60,11,Color("4d3e36"))

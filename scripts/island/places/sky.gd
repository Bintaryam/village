extends "res://scripts/island/place.gd"
## 7. The village hangs overhead. Somebody is walking up there.
const CENTRE := Vector2(350,252)
var meeting := 0.0
## The part of the village that hangs overhead.
const HANGING := Rect2(96,300,640,190)
var _village: Array = []
var _art := {}

func furnish() -> void:
	_village = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones/village.json")).props.filter(func(p): return HANGING.has_point(Vector2(p.at[0],p.at[1])))
	_village.sort_custom(func(a,b): return a.at[1]<b.at[1])
	for p: Dictionary in _village: _art[p.texture] = load(p.texture)

func _init() -> void:
	size = Vector2(700,320)
	arrive = Vector2(350,290)
	solids = [[0,0,700,212]]
	tone = Color("b9c2e8")

func secrets() -> Array:
	return [] if game.has("shadow") else [CENTRE]

func mirror() -> Vector2:
	var at := me()
	var above := Vector2(size.x-at.x,clampf(394-at.y,128,188))
	return above.lerp(at+Vector2(0,-4),meeting)

func tick(delta: float) -> void:
	var at := me()
	if at.y>312: game.pass_to("sea",Vector2(509,509))
	var waiting: bool = not game.has("shadow") and game.still>2.5 and at.distance_to(CENTRE)<70
	meeting = move_toward(meeting,1.0 if waiting else 0.0,delta*(.3 if waiting else 1.0))
	if meeting>=1:
		meeting = 0
		game.take("shadow")

func paint() -> void:
	var v := view()
	box(v.position.x,v.position.y,384,216,"1c2040")
	for i in 110: box(i*131%700,i*59%420,1,1,Color(1,1,.95,.35+.3*sin(t+i)))
	var town := tex("environment/village_ground")
	# The roofs you know, from underneath, close enough to touch.
	var tone := Color(.6,.66,.92)
	draw_set_transform(Vector2(30-HANGING.position.x,196+HANGING.position.y),0,Vector2(1,-1))
	draw_texture_rect_region(town,HANGING,HANGING,tone)
	for prop: Dictionary in _village:
		var art: Texture2D = _art[prop.texture]
		var at := Vector2(prop.at[0],prop.at[1])
		var offset := Vector2(prop.offset[0],prop.offset[1]) if prop.has("offset") else Vector2(-floorf(art.get_width()*.5),-art.get_height())
		draw_texture(art,at+offset,tone)
	draw_set_transform(Vector2.ZERO)
	for i in 9:
		var p := Vector2(72+i*68,112+i*47%56)
		box(p.x,p.y,6,8,Color(1,.84,.5,.9))
	box(0,212,700,108,"2b3158")
	for i in 40: box((i*83+t*7)-floorf((i*83+t*7)/700)*700,218+i*29%96,14,1,Color(.8,.9,1,.12))
	box(322,316,56,4,"5f8a92")

func over(on: Node2D) -> void:
	var body := tex("sprites/child")
	var p := mirror()
	var flipped := 1.0-meeting
	var row: int = {Vector2.DOWN:0,Vector2.LEFT:1,Vector2.RIGHT:2,Vector2.UP:3}.get(world.player.facing,0)
	var column: int = 0 if world.player.velocity.length()<5 else [1,2,3,2][int(t*10)%4]
	var tall := 24.0 if flipped<.5 else -24.0
	on.draw_texture_rect_region(body,Rect2(p.x-8,p.y-(24 if tall>0 else 0),16,tall),Rect2(column*16,row*24,16,24),Color(.75,.8,1,.8))

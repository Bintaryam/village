extends "res://scripts/island/place.gd"
## 5. No shadows anywhere. Six go round. Five of them are donkeys.
const CENTRE := Vector2(280,132)
var beasts: Array = []
var angle := 0.0
var walked := 0.0
var legs := 0
var _saw := true

func _init() -> void:
	size = Vector2(560,280)
	arrive = Vector2(280,246)

func furnish() -> void:
	for i in 6: beasts.append(sprite("investigation/noon_donkey_%d" % (i%3),CENTRE))

func secrets() -> Array:
	return [] if game.has("donkey") or beasts.is_empty() else [beasts[0].position]

func tick(delta: float) -> void:
	var at := me()
	if at.y>270: game.pass_to("sea",Vector2(204,418))
	var one_of_them: bool = game.holding("donkey")
	angle += delta*.28
	var close := false
	for i in 6:
		var a := angle+i*TAU/6
		var beast: Sprite2D = beasts[i]
		beast.position = CENTRE+Vector2(cos(a)*150,sin(a)*84)
		beast.flip_h = sin(a)<0
		if at.distance_to(beast.position)<34: close = true
	var other: Sprite2D = beasts[5]
	# The sixth never looks where it is going. It looks at you.
	other.flip_h = at.x>other.position.x
	other.offset.y = -other.texture.get_height()/2.0-legs
	var there := seen(other.position,6)
	if there: _saw = true
	elif _saw:
		_saw = false
		legs = mini(legs+4,28)
	if one_of_them and legs>0 and at.distance_to(other.position)<30 and fmod(t,1.4)<delta: game.sfx("heart",-8)
	if close and world.player.velocity.length()>5: walked += delta
	if walked>4.0 and not game.has("donkey"): game.take("donkey")

func paint() -> void:
	var v := view()
	box(v.position.x,v.position.y,384,216,"f7ecd0")
	for i in 120: box(i*97%560,i*53%280,9,1,"ecdcb6")
	draw_circle(CENTRE,56,Color("fdf8e8"))
	draw_arc(CENTRE,56+sin(t)*2,0,TAU,48,Color("ead39c"),1)
	for i in 90:
		var a := i*TAU/90
		var p := CENTRE+Vector2(cos(a)*150,sin(a)*84)
		box(p.x,p.y,3,2,"d9c193")
	if legs>0:
		var other: Vector2 = beasts[5].position
		for dx in [-7,-3,4,8]: box(other.x+dx,other.y-legs-4,2,legs+5,"5a4636")
	box(262,274,36,6,"5f8a92")

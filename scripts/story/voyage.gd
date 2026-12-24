extends Node2D

const POINTS := {
	"fisher_store": {"mirror":Vector2(188,72)},
	"dhow": {
		"return":Vector2(68,96), "deck_detail":Vector2(161,94),
		"crew_goods":Vector2(112,137), "deck_tools":Vector2(234,82),
		"short":Vector2(178,145), "long":Vector2(219,145),
		"hatch":Vector2(297,103)
	},
	"dwelling": {
		"stairs":Vector2(192,152), "two_places":Vector2(135,95),
		"rashed_mark":Vector2(202,88), "reef_coral":Vector2(257,99)
	}
}
const TITLES := {
	"mirror":"Look through glass", "return":"Return through glass",
	"deck_detail":"Split mast", "crew_goods":"Open chest", "deck_tools":"Diving gear",
	"short":"Short pull", "long":"Long pull", "hatch":"Blue hatch",
	"stairs":"Back to deck", "two_places":"Two mats", "rashed_mark":"Folded cloth",
	"reef_coral":"Coral bowl"
}
const COMMENTS := {
	"deck_detail":"Red cloth holds a split mast. Three lashings have been cut clean through.",
	"crew_goods":"A carved comb and a patched cap. The men left both behind.",
	"deck_tools":"A diving stone and a basket, still rigged for the next descent.",
	"two_places":"Two cups between two mats. One cup lies on its side.",
	"rashed_mark":"A striped wizar like Rashed’s. A white wrap still rests on it.",
	"reef_coral":"Pink branches stir in the bowl. There’s no breeze."
}
const PATTERN := ["short","long","short"]
var story: Node2D
var target := Vector2.ZERO
var focus := ""
var pulls := 0
var phase := 0.0
var tug := 0.0
var line_x := 0

func setup(owner_story: Node2D) -> void:
	story = owner_story
	z_index = 1

func on_zone() -> void:
	pulls = 0
	tug = 0
	focus = ""
	if story.world.zone_id == "fisher_store":
		var glass := Sprite2D.new()
		glass.texture = load("res://assets/investigation/deck_mirror.png")
		glass.centered = false
		glass.position = Vector2(176,44)
		story.world.zone.add_child(glass)
	queue_redraw()

func nearest() -> String:
	focus = ""
	var points: Dictionary = POINTS.get(story.world.zone_id,{})
	var closest := 26.0
	for key: String in points:
		var distance: float = story.world.player.position.distance_to(points[key])
		if distance < closest:
			closest = distance
			target = points[key]
			focus = key
	return TITLES.get(focus,"")

func interact() -> void:
	if nearest().is_empty(): return
	match focus:
		"mirror":
			if story.event.completed(): travel("dhow","arrival","deck_visit")
			else: story.ui.notify("A mast in the glass? My hand meets only cool silver.")
		"return": travel("fisher_store","view")
		"hatch":
			if story.state.conversations.get("rescue",false): travel("dwelling","arrival","dwelling_visit")
			else: story.ui.notify("The blue hatch holds fast. Someone must know how to open it.")
		"stairs": travel("dhow","hatch")
		"short","long": signal_line(focus)
		_:
			story.state.discover(focus)
			story.ui.notify(COMMENTS[focus])
			story.save_checkpoint()

func signal_line(length: String) -> void:
	if story.state.has_discovery("signal_reply"):
		story.ui.notify("The line hangs slack now. The cup is still here.")
		return
	line_x = 178 if length == "short" else 219
	tug = .32 if length == "short" else .72
	story.audio.sounds.wood_step.pitch_scale = 1.12 if length == "short" else .68
	story.play("wood_step",-16)
	if length != PATTERN[pulls]:
		pulls = 0
		story.ui.notify("Slack. The cuts between the lines read short, long, short.")
		return
	pulls += 1
	if pulls == PATTERN.size():
		pulls = 0
		story.state.discover("signal_reply")
		story.ui.notify("A pull from below! A copper cup comes up tangled in the line.")
		story.save_checkpoint()
	else:
		story.ui.notify("One pull. The marks read short, long, short." if pulls == 1 else "Two pulls. The last mark is short.")

func travel(id: String, marker: String, memory := "") -> void:
	var world: Node2D = story.world
	if world._transitioning: return
	world._transitioning = true
	world.player.movement_enabled = false
	if id == "dhow": story.audio.fade_village()
	await world._fade_to(1.0,.32).finished
	if id == "fisher_store":
		world._install_zone(world._read_zone(id),Vector2(188,94))
	else:
		world.open_zone(id,marker)
	world.player.movement_enabled = false
	if memory != "": story.state.discover(memory)
	await world._fade_to(0.0,.35).finished
	world._transitioning = false
	world.player.movement_enabled = story.ui.mode == ""
	story.save_checkpoint()

func _process(delta: float) -> void:
	if story.world.zone_id in ["dhow","dwelling","fisher_store"]:
		phase += delta
		tug = maxf(0,tug-delta)
		queue_redraw()

func _draw() -> void:
	if story.world.zone_id == "dwelling":
		# The bars on the three high windows break the light into slow ripples.
		for x in [103,181,259]:
			for pane in 4:
				var start := Vector2(x+pane*6,61)
				var offset := Vector2(14+round(sin(phase*.64+pane)*3),62)
				draw_colored_polygon(PackedVector2Array([start,start+Vector2(5,0),
					start+offset+Vector2(8,0),start+offset]),Color("a8e9e915"))
				for row in 3:
					var y := 15+row*15+roundf(sin(phase+pane*.5+row)*3)
					draw_rect(Rect2(start+Vector2(roundf(offset.x*y/62),y),Vector2(6,1)),Color("cbf3ea35"))
		var reach := clampf(1.0-story.world.player.position.distance_to(POINTS.dwelling.reef_coral)/75.0,0,1)
		for i in 3:
			var tip := Vector2(252+i*4,87+roundf(sin(phase*2+i)*2))
			draw_line(Vector2(257,94),tip,Color("d86b57",reach))
			draw_rect(Rect2(tip,Vector2(2,2)),Color("ffcd96",reach))
		return
	if story.world.zone_id == "fisher_store":
		var reflection := int(phase*8)%56
		if reflection < 17:
			draw_rect(Rect2(180,49+reflection,15,1),Color("b3eff34a"))
			draw_rect(Rect2(180,51+reflection,9,1),Color("b3eff327"))
		return
	if story.world.zone_id != "dhow": return
	if tug > 0:
		var progress := 1.0-tug/(.32 if line_x==178 else .72)
		var lift := roundf(sin(progress*PI)*9)
		draw_rect(Rect2(line_x,146-lift,2,38+lift),Color("ebc591"))
		for side in [-1,1]:
			draw_rect(Rect2(line_x+side*roundf(progress*11)-3,185,7,1),Color(.8,1,1,1-progress))
	for i in 32:
		var pos := Vector2(floor(fposmod(41*i+phase*4,384)),6+i*19%29+(171 if i%2 else 0))
		draw_rect(Rect2(pos,Vector2(8,1)),Color("93c4c44d"))
	if story.state.has_discovery("signal_reply"):
		draw_rect(Rect2(194,144,8,7),Color("733725"))
		draw_rect(Rect2(194,144,8,2),Color("f3b778"))
		draw_rect(Rect2(195,146,5,4),Color("cb794c"))
	else:
		for i in pulls:
			draw_rect(Rect2([188,195,209][i],133,[5,11,5][i],2),Color("9eddd7"))

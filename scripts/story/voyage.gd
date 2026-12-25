extends Node2D

const POINTS := {
	"fisher_store":{"mirror":Vector2(188,72)},
	"dhow":{"return":Vector2(68,96),"deck_detail":Vector2(161,94),
		"crew_goods":Vector2(112,137),"deck_tools":Vector2(234,82),
		"turned":Vector2(195,145),"passage":Vector2(297,103)},
	"dwelling":{"stairs":Vector2(192,152),"two_places":Vector2(135,95),
		"rashed_mark":Vector2(202,88),"reef_coral":Vector2(257,99),"pearl_rule":Vector2(187,65)}
}
const TITLES := {
	"mirror":"Look into the mirror","return":"Return through glass",
	"deck_detail":"Listen on deck","crew_goods":"Unroll the mat","deck_tools":"Test the diving line",
	"turned":"Listen at the rail","passage":"Coral at the bow",
	"stairs":"Back to deck","two_places":"Two mats","rashed_mark":"Folded cloth",
	"reef_coral":"Coral bowl","pearl_rule":"Listen at the window"
}
const DECK := ["deck_detail","deck_tools","crew_goods"]
const HOME := ["two_places","rashed_mark","reef_coral"]
const VOICES := {
	"deck_detail":"Rope against wood. A voice like Khalfan’s. “Juma? Bilal?” Only the rope answers.",
	"crew_goods":"Sailcloth sewn over a tear. Juma’s cork float rolls out. “Keep it dry for the boy.”",
	"deck_tools":"A left-handed knot. From beneath the boards, “Pull me up! Please!”",
	"turned":"“Throw us the line!” A man turns his back. The cries go on.",
	"two_places":"“Will you still be here when I wake?”   “Every morning.”",
	"rashed_mark":"Khalfan’s striped waist wrap. A laugh. “My husband still folds it like a sail.”",
	"reef_coral":"A hand lifts him into the light. “Keep this branch. It will live for you.”",
	"pearl_rule":"“In the Endless Sea the drowned breathe beside the banished. The deep clam’s pearl opens the way. One soul goes free. Then the light dies.”"
}
var story: Node2D
var target := Vector2.ZERO
var focus := ""
var phase := 0.0
var memory_time := 0.0
var memory := ""
var glass: Sprite2D
var apparition: Sprite2D

func setup(owner_story: Node2D) -> void:
	story = owner_story
	z_index = 1

func on_zone() -> void:
	memory_time = 0
	focus = ""
	glass = null
	apparition = null
	if story.world.zone_id=="fisher_store":
		glass = Sprite2D.new()
		glass.texture = preload("res://assets/investigation/plain_mirror.png")
		glass.centered = false
		glass.position = Vector2(176,44)
		story.world.zone.add_child(glass)
	elif story.world.zone_id=="endless_sea":
		apparition = Sprite2D.new()
		apparition.texture = preload("res://assets/investigation/presence.png")
		apparition.position = Vector2(425,116)
		story.world.zone.add_child(apparition)
	queue_redraw()

func available(key: String) -> bool:
	if key=="turned": return story.state.knows(DECK)
	if key=="pearl_rule": return story.state.knows(HOME)
	return true

func nearest() -> String:
	focus = ""
	var points: Dictionary = POINTS.get(story.world.zone_id,{})
	var closest := 26.0
	for key: String in points:
		if not available(key): continue
		var distance: float = story.world.player.position.distance_to(points[key])
		if distance<closest:
			closest = distance
			target = points[key]
			focus = key
	return TITLES.get(focus,"")

func interact() -> void:
	if nearest().is_empty(): return
	match focus:
		"mirror":
			if story.state.mirror_ready(): travel("dhow","arrival","deck_visit")
			else: story.ui.notify("Dust on the glass. I wipe a little circle around my face.")
		"return": travel("fisher_store","view")
		"passage":
			if not story.state.has_discovery("turned"): story.ui.notify("A coral branch grows through the boards. I can still hear the men on deck.")
			elif not story.state.has_discovery("living_coral"): story.ui.notify("That colour… like the fleck in damp sand north of the village dock.")
			else: travel("dwelling","arrival","dwelling_visit")
		"stairs": travel("dhow","passage")
		_:
			memory = focus
			memory_time = 4.2
			story.state.discover(memory)
			story.play("cry" if memory=="turned" else "wood_step",-22)
			var hint := ""
			if memory in DECK:
				if available("turned"):
					hint = " The cries are coming from the near rail."
				else:
					var remaining := []
					for key: String in DECK:
						if not story.state.has_discovery(key):
							remaining.append({"deck_detail":"the bare boards","deck_tools":"the diving line to the right","crew_goods":"the mat to the left"}[key])
					hint = " Still to look at: "+ " and ".join(remaining)+"."
			if memory=="turned": hint = " Tell Salem on the beach. Look at the coral at the bow."
			if memory in HOME and available("pearl_rule"): hint = " A voice is coming from the window."
			if memory=="pearl_rule": hint = " Speak to Khalfan at home and Salem on the beach."
			var impression: String = VOICES[memory]
			if memory=="crew_goods":
				story.play("motif",-27)
				impression = ("Juma’s hauling tune. The last note hangs in the air. " if story.state.events.get("work_song_heard",false) else "A few notes rise from the empty deck. ")+impression
			story.ui.notify(impression+hint)
			story.ui.toast_time = clampf((impression.length()+hint.length()) / 17.0, 7.0, 16.0)
			story.save_checkpoint()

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
	if is_instance_valid(apparition):
		apparition.modulate.a = minf(apparition.modulate.a, .5*(1-smoothstep(302,356,story.world.player.position.x)))
	if is_instance_valid(glass):
		glass.texture = preload("res://assets/investigation/deck_mirror.png") if story.state.mirror_ready() and fmod(phase,4)<2 else preload("res://assets/investigation/plain_mirror.png")
	if story.world.zone_id in ["dhow","dwelling","fisher_store"]:
		phase += delta
		memory_time = maxf(0,memory_time-delta)
		queue_redraw()

func _draw() -> void:
	if memory_time>0:
		var t := 1-memory_time/4.2
		var ink := Color(.07,.16,.21,.72*sin(t*PI))
		draw_rect(Rect2(0,0,384,216),Color(.02,.11,.14,ink.a*.4))
		var origin: Vector2 = POINTS[story.world.zone_id][memory]
		var at := origin+Vector2(-22,-14)
		var body := preload("res://assets/npc/diver_1.png")
		var back := memory=="turned" and t>.4
		draw_texture_rect_region(body,Rect2(at,Vector2(16,24)),Rect2(0,72 if back else 24,16,24),ink)
		if memory in HOME or memory=="pearl_rule":
			draw_texture(preload("res://assets/investigation/presence.png"),at+Vector2(35,-4+sin(phase)*2),ink)
		elif memory=="turned":
			for x in [143,181,218]:
				draw_texture(preload("res://assets/investigation/swimmer_1.png"),Vector2(x,166+round(sin(phase+x))),Color(1,1,1,ink.a))
	for key in ["turned","pearl_rule"]:
		if POINTS.get(story.world.zone_id,{}).has(key) and available(key) and not story.state.has_discovery(key):
			var p: Vector2 = POINTS[story.world.zone_id][key]
			draw_arc(p,4+fmod(phase*6,9),0,PI,12,Color("ffe2aeaa"))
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
		if not story.state.mirror_ready(): return
		var reflection := int(phase*8)%56
		if reflection < 17:
			draw_rect(Rect2(180,49+reflection,15,1),Color("b3eff34a"))
			draw_rect(Rect2(180,51+reflection,9,1),Color("b3eff327"))
		return
	if story.world.zone_id != "dhow": return
	for i in 32:
		var pos := Vector2(floor(fposmod(41*i+phase*4,384)),6+i*19%29+(171 if i%2 else 0))
		draw_rect(Rect2(pos,Vector2(8,1)),Color("93c4c44d"))

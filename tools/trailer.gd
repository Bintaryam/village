extends SceneTree
## Films the trailer inside the game, sound and all. Shows nothing past the first night.
## See store/make_trailer.sh.
var w: Node
var s: Node

func _initialize() -> void: film.call_deferred()

func wait(seconds: float) -> void:
	for i in int(seconds*60): await process_frame

func start(boot: String) -> void:
	load("res://scripts/story/story.gd").boot = boot
	if current_scene==null: change_scene_to_file("res://scenes/world/world.tscn")
	else: reload_current_scene()
	await process_frame
	await process_frame
	while current_scene==null: await process_frame
	w = current_scene
	s = w.story
	s.state.enabled = false
	s.settings.values.guidance = false

## Holds the picture with nothing over it, and one line of words.
func shot(text: String, seconds: float, walk := Vector2.ZERO) -> void:
	s.busy = true
	s.ui.bars = 0
	s.ui.mode = ""
	s.ui.prompt = ""
	w._curtain.modulate.a = 1
	w.create_tween().tween_property(w._curtain,"modulate:a",0.0,.5)
	if text!="": s.ui.narrate(text)
	var t := 0.0
	while t<seconds:
		t += 1/60.0
		if walk!=Vector2.ZERO:
			w.player.position += walk/60.0
			w.player.turn(walk)
			w.player.appearance.show_motion(w.player.facing,true,1/60.0)
		if seconds-t<.5: w._curtain.modulate.a = 1-(seconds-t)*2
		await process_frame
	s.ui.hide_words()

func film() -> void:
	await start("title")
	s.ui.mode = "none"
	await wait(6)
	await start("test:d2_food")
	s.audio.force("land")
	s.go("village",Vector2(400,404))
	await shot("Fourteen men and one boat went out for pearls.",5,Vector2(40,0))
	s.go("village",Vector2(560,470))
	await shot("Five weeks late, one of them came home.",5,Vector2(32,0))
	s.go("village",Vector2(560,470))
	s.place("khalfan",Vector2(600,474),Vector2.DOWN)
	s.place("matar" if s.people.has("matar") else "obaid",Vector2(622,476),Vector2.LEFT)
	s.place("saeed",Vector2(586,482),Vector2.RIGHT)
	s.focus("khalfan")
	w.snap_camera()
	await shot("He mended our baskets. He knew everybody's name.",4.5)
	s.audio.force("nightfall")
	s.state.minutes = 22.5*60
	s.clock.minutes = s.state.minutes
	s.go("village",Vector2(640,466))
	w.create_tween().tween_callback(func(): s.sfx("calling",-4)).set_delay(1.2)
	await shot("At night, somebody calls from the water.",6,Vector2(17,0))
	s.busy = true
	s.go("village",Vector2(732,466),Vector2.RIGHT)
	w._curtain.modulate.a = 0
	s.line.play({"tugs":[3],"haul":5})
	for i in 660:
		if s.line.expected=="give" and i%30==0: s.line.answer("give")
		if s.line.expected=="haul" and i%26==0: s.line.answer("haul")
		await process_frame
		if not s.line.active: break
	s.line.active = false
	s.line.hide()
	await start("test:d2_wake")
	s.busy = true
	s.dream.active = true
	s.dream.clock = 0
	s.audio.force("dream")
	for one in [["dream_village",Vector2(460,396),Vector2(30,6),4.0,"When I sleep, I can walk there."],["dream_shirts",Vector2(430,150),Vector2(50,0),3.0,""],["dream_drums",Vector2(200,140),Vector2(-14,0),2.6,""],["dream_scales",Vector2(178,156),Vector2.ZERO,2.8,""],["dream_noon",Vector2(240,210),Vector2(20,-4),2.8,""],["dream_stairs",Vector2(192,620),Vector2(0,-34),3.4,"Everybody's lamp is lit."]]:
		s.dream._install(one[0],one[1])
		w.player.movement_enabled = false
		await shot(one[4],one[3],one[2])
	s.dream.active = false
	await start("title")
	s.ui.mode = "none"
	await wait(7)
	quit()

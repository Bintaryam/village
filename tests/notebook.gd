extends SceneTree
## Works the notebook and the shared rope by touch, as a phone does. Keys are covered by the bot.
## godot --headless --path . --fixed-fps 60 --script res://tests/notebook.gd
var bad := 0

func _initialize() -> void: play.call_deferred()

func check(ok: bool, text: String) -> void:
	if not ok:
		bad += 1
		printerr("FAIL: ",text)

func wait_frames(count: int) -> void:
	for i in count: await process_frame

func tap(at: Vector2) -> void:
	for down in [true,false]:
		var event := InputEventScreenTouch.new()
		event.index = 0
		event.pressed = down
		event.position = root.get_final_transform()*at
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await wait_frames(3)
	await wait_frames(14)

func play() -> void:
	load("res://scripts/story/story.gd").boot = "test:d2_food"
	change_scene_to_file("res://scenes/world/world.tscn")
	await wait_frames(30)
	var story: Node = current_scene.story
	for id in ["story_night","story_dawn"]: story.state.note(id)
	await tap(Vector2(40,14))
	check(story.ui.mode=="book","The notebook button opens the notebook")
	await tap(Vector2(158,28))
	check(story.ui.book_tab==1,"The second tab opens")
	var before: int = story.state.journal.size()
	await tap(story.ui.pages[0].box.get_center())
	check(story.ui.page_held=="story_dawn","Touching a page holds it, not "+story.ui.page_held)
	await tap(story.ui.pages[1].box.get_center())
	check(story.knows("three_stories") and story.state.journal.size()==before+1,"Two pages that fit make a third")
	await tap(story.ui.pages[1].box.get_center())
	await tap(story.ui.pages[2].box.get_center())
	check(story.state.journal.size()==before+1 and story.ui.page_says!="","The same pair does not count twice")
	check(story.weigh("last_evening","one_man")=="They could both be true.","Pages that do not fit say so")
	await tap(Vector2(338,26))
	check(story.ui.mode=="","Close closes it")
	story.busy = true
	story.line.play({"crew":true,"haul":3,"words":["a","b","c"]})
	await wait_frames(4)
	var limit := 900
	while story.line.active and limit>0:
		limit -= 1
		if story.line.on_beat():
			await tap(Vector2(318,176))
			await wait_frames(12)
		else: await process_frame
	check(not story.line.active,"Touch can haul with the others")
	print("Notebook and shared rope by touch: ","passed" if bad==0 else "%d failures" % bad)
	quit(1 if bad else 0)

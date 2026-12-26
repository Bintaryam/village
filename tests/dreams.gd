extends SceneTree
## Walks every dream with keys and a controller, and watches the gulls.
## godot --headless --path . --fixed-fps 60 --script res://tests/dreams.gd
var bad := 0
var w: Node
var s: Node
var d: Node

func _initialize() -> void: play.call_deferred()

func check(ok: bool, text: String) -> void:
	if not ok:
		bad += 1
		printerr("FAIL: ",text)

func frames(count: int) -> void:
	for i in count: await process_frame

func press(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code: Key) -> void:
	press(code,true)
	await frames(2)
	press(code,false)
	await frames(26)

func pad(button: JoyButton) -> void:
	for down in [true,false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await frames(2)
	await frames(26)

## Walks by holding keys, so walls, doors and speed are the real ones.
func to(goal: Vector2, close := 4.0) -> void:
	var zone: String = w.zone_id
	var limit := 1500
	while w.zone_id==zone and d.active and limit>0 and w.player.position.distance_to(goal)>close:
		limit -= 1
		var gap: Vector2 = goal-w.player.position
		press(KEY_LEFT,gap.x<-1.5)
		press(KEY_RIGHT,gap.x>1.5)
		press(KEY_UP,gap.y<-1.5)
		press(KEY_DOWN,gap.y>1.5)
		await physics_frame
	for code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]: press(code,false)
	await frames(3)
	if limit<=0: check(false,"Could not walk to %s in %s, stopped at %s" % [goal,zone,w.player.position])

func into(zone: String, spot: Vector2) -> void:
	d._install(zone,spot)
	d.arrived()
	await frames(20)

func through(gate: String, room: String) -> void:
	await into("dream_village",w.zone.doors[gate].arrival if w.zone_id=="dream_village" else Vector2(440,392))
	w.player.position = w.zone.doors[gate].arrival
	press(KEY_UP,true)
	await frames(60)
	press(KEY_UP,false)
	await frames(40)
	check(w.zone_id==room,"The door %s opens on %s, not %s" % [gate,room,w.zone_id])

func play() -> void:
	load("res://scripts/story/story.gd").boot = "test:d2_wake"
	change_scene_to_file("res://scenes/world/world.tscn")
	await frames(40)
	w = current_scene
	s = w.story
	d = s.dream
	s.ui.typewriter = false
	# In by the bed, the way a player goes.
	s.state.note("dream_dock")
	w.player.position = Vector2(150,120)
	await frames(10)
	await tap(KEY_E)
	await tap(KEY_E)
	await tap(KEY_E)
	await frames(260)
	check(d.active and d.free,"Lying down starts a dream")
	if d.active: await rooms()
	await by_touch()
	await gulls()
	print("Dreams, controller and gulls: ","passed" if bad==0 else "%d failures" % bad)
	quit(1 if bad else 0)

func rooms() -> void:
	for gate: String in d.GATES: await through(gate,d.GATES[gate])
	# Out again by the same door.
	await through("fisher_gate","dream_lamp")
	await to(Vector2(70,130))
	await frames(40)
	check(w.zone_id=="dream_village","The way in is the way out")
	await through("fisher_gate","dream_lamp")
	await to(Vector2(240,150))
	await tap(KEY_E)
	await frames(60)
	check(d.shape=="lamp" and d.found("lamp"),"The lamp can be taken")
	await tap(KEY_J)
	check(d.shape=="","The notebook key changes shape")
	await through("clay_gate","dream_drums")
	for one: Vector2 in d.BIG:
		await to(one+Vector2(0,34),5)
		await to(one,8)
		await frames(10)
	await frames(60)
	check(s.state.has("shape_drum"),"Three drums in order")
	d._become("")
	await through("dates_gate","dream_home")
	await to(Vector2(222,172))
	await tap(KEY_E)
	await frames(160)
	check(d.shape=="small","Being held makes you small")
	await into("dream_village",Vector2(604,640))
	await tap(KEY_E)
	await frames(80)
	check(w.zone_id=="dream_stairs","The low door lets somebody small in, not "+w.zone_id)
	d._become("")
	await into("dream_village",Vector2(604,640))
	await tap(KEY_E)
	await frames(60)
	check(w.zone_id=="dream_village","The low door keeps everybody else out")
	await into("dream_village",Vector2(204,412))
	await tap(KEY_E)
	await frames(80)
	check(w.zone_id=="dream_noon","The donkeys lead to noon")
	await to(Vector2(262,196))
	await tap(KEY_E)
	await frames(60)
	check(d.shape=="donkey","The donkey")
	await to(Vector2(280,156))
	await tap(KEY_E)
	check(s.ui.mode=="say","Alya talks to a donkey")
	for i in 6: if s.ui.mode!="": await tap(KEY_E)
	await into("dream_well",Vector2(192,672))
	d._become("lamp")
	await frames(10)
	await tap(KEY_E)
	for i in 6: if s.ui.mode!="": await tap(KEY_E)
	check(d.found("well") and s.ui.mode=="","The boy in the well, mode %s %s near %s" % [s.ui.mode,s.ui.words.text,d.near.get("id")])
	await into("dream_house",Vector2(168,146))
	for i in 3:
		await tap(KEY_E)
		await frames(170)
	check(d.found("house"),"Three cups")
	await into("dream_shirts",Vector2(1150,146))
	for i in 3:
		w.player.position.x = 1176
		press(KEY_RIGHT,true)
		await frames(20)
		press(KEY_RIGHT,false)
		await frames(3)
	check(d.found("shirts"),"The washing goes round")
	await into("dream_thread",Vector2(660,350))
	await to(Vector2(700,334))
	await frames(80)
	check(w.zone_id=="dream_field","The thread ends in the field, not "+w.zone_id)
	await into("dream_field",Vector2(680,180))
	await to(Vector2(720,184))
	check(d.found("field"),"The field")
	await into("dream_scales",Vector2(178,150))
	await frames(130)
	check(d.found("scales"),"The scales")
	await into("dream_curtain",Vector2(190,150))
	await frames(300)
	check(d.found("curtain"),"The curtain opens for somebody still")
	await into("dream_stairs",Vector2(192,270))
	await to(Vector2(192,240))
	check(d.found("stairs"),"The top of the stairs")
	await into("dream_village",Vector2(440,392))
	if not is_instance_valid(d.walker): d.walker = d._body("sultan",Vector2(560,452),Vector2.RIGHT)
	for i in 1200:
		if d.found("sandal"): break
		w.player.position = d.walker.position+Vector2(-30,0) if is_instance_valid(d.walker) else w.player.position
		await process_frame
	check(d.found("sandal"),"The man with one sandal goes into the sea: %s %s stage %d %s player %s busy %s" % [w.zone_id,d.walker.position if is_instance_valid(d.walker) else null,d.walker_stage,d.walker.walking() if is_instance_valid(d.walker) else null,w.player.position,d._busy])
	for page: Array in d.PAGES: check(d.found(page[0]),"Missing dream page "+page[0])
	check(d.owned().size()==5,"Every shape")
	await into("dream_village",Vector2(600,460))
	check(d.watchers.size()==8,"Everybody comes to see you off")
	# Waking with a controller, back where you lay down, with an ordinary player again.
	d._become("donkey")
	s.ui.pad = false
	await pad(JOY_BUTTON_START)
	await frames(240)
	check(not d.active and w.zone_id=="dates_sleep" and not s.busy,"Waking puts you back on your mat, not in "+w.zone_id)
	check(s.ui.pad and s.ui.key("interact")=="A","The prompts follow the controller")
	check(w.player.appearance.visible and w.player.appearance.scale==Vector2.ONE and w.player.speed==74.0,"You wake up as yourself")
	check(s.state.phase=="d2_wake","Dreaming does not move the story")
	await pad(JOY_BUTTON_Y)
	check(s.ui.mode=="book" and s.ui.tabs().size()==4,"The notebook keeps the dreams")
	s.ui.book_tab = 3
	check(s.book_page(3).size()==d.PAGES.size()+1,"A page for each")
	await pad(JOY_BUTTON_B)
	check(s.ui.mode=="","B closes the notebook")

## The same again with a thumb.
func by_touch() -> void:
	s.run(s.chapters[0].nap)
	await frames(260)
	check(d.active and d.free,"A second dream starts")
	var shape: String = d.shape
	await touch(s.ui.NOTE_BUTTON.get_center())
	check(d.shape!=shape,"Touching the name changes shape")
	await touch(s.ui.MENU_BUTTON.get_center())
	await frames(260)
	check(not d.active and not s.busy,"Touching Wake wakes you")

func touch(at: Vector2) -> void:
	for down in [true,false]:
		var event := InputEventScreenTouch.new()
		event.index = 0
		event.pressed = down
		event.position = root.get_final_transform()*at
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await frames(3)
	await frames(26)

## A gull may leave in front of you. It may never come down in front of you.
func gulls() -> void:
	s.jump("d2_food")
	await frames(30)
	var life: Node = null
	for node in w.zone.get_children(): if node.get_script() and str(node.get_script().resource_path).ends_with("gulls.gd"): life = node
	for node in w.zone.find_children("*","",true,false): if node.get_script() and str(node.get_script().resource_path).ends_with("gulls.gd"): life = node
	check(life!=null,"There are gulls")
	if life==null: return
	w._transitioning = true # Perches are near doors, and this is not about doors.
	var before := {}
	var shown := 0
	for turn in 5400:
		if turn%300==0:
			var spot: Vector2 = life.PERCHES[(turn/300)%life.PERCHES.size()]
			w.player.position = spot+Vector2(0,6)
			w.snap_camera()
			before = {}
			await process_frame
			for gull: Dictionary in life.gulls: before[gull.phase] = gull.state
			continue
		await process_frame
		for gull: Dictionary in life.gulls:
			if gull.state!=life.STAND: continue
			if not before.has(gull.phase) and life.view().has_point(gull.at): check(false,"A gull appeared in view at %s" % gull.at)
			if before.get(gull.phase,life.STAND)!=life.STAND: check(false,"A gull came down again at %s" % gull.at)
			if gull.at.distance_to(w.player.position)<14: shown += 1
		before = {}
		for gull: Dictionary in life.gulls: before[gull.phase] = gull.state
	check(shown<120,"Gulls sit still while somebody stands on them (%d frames)" % shown)

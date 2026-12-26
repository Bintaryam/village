extends Node
## Verbs for writing scenes. Chapters read like stage directions and own no engine details.
var s: Node

func flag(key: String) -> bool: return s.state.has(key)
func mark(key: String, value: Variant = true) -> void: s.state.set_flag(key,value)
func note(id: String) -> void: s.note(id)
func sfx(id: String, volume := -10.0) -> void: s.sfx(id,volume)
func music(id: String) -> void: s.audio.force(id)
func at(x: float, y: float) -> Vector2: return Vector2(x,y)
func here() -> Vector2: return s.world.player.position

## Lines are "speaker|words". An empty speaker is Thani remembering. "speaker:mood|words" changes the portrait.
func read(lines: Array) -> void:
	for entry: String in lines:
		var cut := entry.find("|")
		await say(entry.substr(0,cut),entry.substr(cut+1))

func say(who: String, text: String) -> void:
	await s.speak(who,text)

func tell(text: String) -> void:
	await s.speak("",text)

func ask(options: Array) -> int:
	s.ui.choose(options)
	var index: int = await s.ui.picked
	return index

func quiet() -> void:
	s.ui.hide_words()

func wait(seconds: float) -> void:
	s.ui.hide_words()
	await get_tree().create_timer(seconds).timeout

func fade(alpha: float, seconds := .6) -> void:
	s.ui.hide_words()
	await s.world._fade_to(alpha,seconds).finished

func cam(target: Variant, zoom := 2.0) -> void:
	s.focus(target,zoom)

func cam_off() -> void:
	s.cam_active = false

func actor(id: String) -> Node2D:
	return s.world.player if id=="thani" else s.npcs.get(id)

func place(id: String, spot: Vector2, direction := Vector2.DOWN) -> Node2D:
	return s.place(id,spot,direction)

func remove(id: String) -> void:
	s.remove(id)

func walk(id: String, points: Array, pace := 46.0) -> void:
	if id=="thani": await s.walk_player(points,pace)
	else:
		var who: Node2D = s.npcs[id]
		who.go(points,pace)
		await who.arrived

func start_walk(id: String, points: Array, pace := 46.0) -> void:
	s.npcs[id].go(points,pace)

func face(id: String, target: Variant) -> void:
	var goal: Vector2 = target if target is Vector2 else actor(target).position
	var who := actor(id)
	if id=="thani": s.world.player.turn(goal-who.position)
	else: who.look(goal-who.position)

func travel(zone: String, spot: Vector2, direction := Vector2.DOWN) -> void:
	s.go(zone,spot,direction)

func enter(phase: String) -> void:
	s.enter(phase)

func prop(texture: String, spot: Vector2, lift := 0) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/%s.png" % texture)
	sprite.position = spot
	sprite.offset = Vector2(0,-sprite.texture.get_height()/2.0-lift)
	s.world.zone.get_node("Foreground").add_child(sprite)
	return sprite

func person(id: String, x: float, y: float, talk: Callable, important := false, direction := Vector2.DOWN, lying := false) -> Dictionary:
	return {"id":id,"at":Vector2(x,y),"talk":talk,"mark":important,"dir":direction,"lying":lying}

func spot(id: String, x: float, y: float, label: String, act: Callable, important := false) -> Dictionary:
	return {"id":id,"at":Vector2(x,y),"label":label,"act":act,"mark":important}

func thing(id: String, x: float, y: float, label: String, text: String) -> Dictionary:
	return spot(id,x,y,label,func(): await tell(text))

## The mat is always there. Once you have dreamed properly, you can go back whenever nothing is waiting for you.
func bed(text: String) -> Dictionary:
	return spot("bed",145,106,"My mat",func():
		await tell(text)
		if not flag("dreamt") and not s.knows("dream_dock"): return
		if await ask(["Lie down for a while","Not now"])==0: await nap())

func nap() -> void:
	var back := here()
	await fade(1,1.2)
	s.audio.silence()
	await s.dream.play()
	s.go(s.HOME,back)
	s.audio.release()
	await wait(.4)
	await fade(0,1.0)

func chat(id: String) -> Callable:
	return s.small_talk.bind(id)

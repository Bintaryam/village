extends SceneTree
## Films the running game, with its own sound and no words but the title.
## XDG_DATA_HOME=$(mktemp -d) RED_ISLAND_SAVE=1 godot --path . --rendering-driver opengl3 --resolution 384x216 --fixed-fps 30 --write-movie trailer.avi --script res://tools/trailer.gd
var world: Node2D
var game: Node

func _initialize() -> void: run.call_deferred()

func seconds(s: float) -> void:
	for i in int(s*30): await process_frame

func walk(direction: String, s: float) -> void:
	Input.action_press(direction)
	await seconds(s)
	Input.action_release(direction)

func cut(black := .25) -> void:
	world._curtain.modulate.a = 1
	await seconds(black)

func dream(id: String, at: Vector2, held := "") -> void:
	await cut()
	game.mode = "play"
	game.save.data.held = held
	game.go_dream(id)
	game.world.player.place(at)
	world.update_camera()
	game._due = INF
	await process_frame
	world._curtain.modulate.a = 0

func run() -> void:
	seed(5)
	world = load("res://scenes/world/world.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	world._curtain.modulate.a = 1
	game = world.game
	game.hud.visible = false
	game.save.enabled = false
	game.save.data.items = game.SAVE.ITEMS.duplicate()
	game.save.data.nights = 5
	await seconds(.8)
	game.hour = .2
	game.go_day("village",Vector2(417,470))
	game.mode = "play"
	world._curtain.modulate.a = 0
	await walk("move_up",3.2)
	await cut()
	game.go_day("village",Vector2(655,628))
	game.hour = .93
	game.hud.visible = true
	world._curtain.modulate.a = 0
	await walk("move_left",1.0)
	game.lie()
	game.still = 3
	game.create_tween().tween_property(game,"lids",1.0,2.2)
	await seconds(2.4)
	game.hud.visible = false
	game.lids = 0
	await dream("sea",Vector2(440,440))
	await walk("move_up",3.4)
	await dream("white",Vector2(760,620))
	await walk("move_up",2.6)
	await seconds(.6)
	await dream("washing",Vector2(1180,390))
	await walk("move_right",3.0)
	await dream("majlis",Vector2(120,172))
	for i in 7:
		game.place.loop += 1
		game.place._turn(0) if game.place.has_method("_turn") else null
	await walk("move_right",2.8)
	await dream("desert",Vector2(820,700),"cup")
	world.player.turn(Vector2.UP)
	game.sit()
	game.still = 3
	await seconds(4.2)
	await dream("noon",Vector2(700,560))
	game.place.legs = 30
	await walk("move_up",3.0)
	await dream("alley",Vector2(774,860))
	await walk("move_up",3.0)
	await dream("sky",Vector2(860,380))
	await walk("move_up",2.6)
	await dream("garden",Vector2(588,440))
	await walk("move_up",1.35)
	game.sit()
	await seconds(1.8)
	await dream("boat",Vector2(330,184))
	game.place._next("asks")
	world.player.turn(Vector2.UP)
	await seconds(2.4)
	game.place._answer()
	await seconds(5.0)
	await cut(1.6)
	game.hud.visible = true
	game.open_title()
	await seconds(4.5)
	quit()

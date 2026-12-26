extends SceneTree
## Films the running game, with its own sound and no words but the title. Each shot is one thing you do and what the world does back.
## XDG_DATA_HOME=$(mktemp -d) RED_ISLAND_SAVE=1 godot --path . --rendering-driver opengl3 --resolution 384x216 --fixed-fps 30 --write-movie trailer.avi --script res://tools/trailer.gd
## Add `-- stills=folder` for the store pictures instead of a film.
var world: Node2D
var game: Node
var stills := ""
var number := 0

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("stills="): stills = a.trim_prefix("stills=")
	run.call_deferred()

func seconds(s: float) -> void:
	for i in int(s*30): await process_frame

func still(label: String) -> void:
	if stills=="": return
	await RenderingServer.frame_post_draw
	number += 1
	var picture := root.get_texture().get_image()
	picture.resize(1920,1080,Image.INTERPOLATE_NEAREST)
	picture.save_png("%s/%02d_%s.png" % [stills,number,label])

func walk(direction: String, s: float) -> void:
	Input.action_press(direction)
	await seconds(s)
	Input.action_release(direction)

func cut(black := .2) -> void:
	world._curtain.modulate.a = 1
	await seconds(black)

func dream(id: String, at: Vector2, held := "", black := .2) -> void:
	await cut(black)
	game.mode = "play"
	game.save.data.held = held
	game.go_dream(id)
	world.player.place(at)
	world.update_camera()
	game._due = INF
	if is_instance_valid(game.duwais): game.duwais.queue_free()
	await process_frame
	world._curtain.modulate.a = 0

func run() -> void:
	seed(5)
	ProjectSettings.set_setting("red_island/development_tools",false)
	world = load("res://scenes/world/world.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	world._curtain.modulate.a = 1
	game = world.game
	game.save.enabled = false
	game.save.data = game.SAVE.fresh()
	game.hud.visible = false
	game.save.data.nights = 5
	await seconds(.5)
	# An empty village.
	game.hour = .25
	game.go_day("village",Vector2(417,470))
	game.mode = "play"
	world._curtain.modulate.a = 0
	await walk("move_up",2.6)
	await still("village")
	# Go to sleep in it.
	await cut()
	game.go_day("village",Vector2(655,628))
	game.hour = .9
	game.hud.visible = true
	game.hud.canvas.modulate.a = 1
	game.save.data.knows = {"walk":9,"use":9,"carry":9,"wake":9}
	world._curtain.modulate.a = 0
	game.lie()
	game.still = 3
	game.create_tween().tween_property(game,"lids",1.0,2.0)
	await seconds(2.1)
	game.hud.visible = false
	game.lids = 0
	# The same place, somewhere else.
	await dream("sea",Vector2(440,372))
	game.sound.play("frag_0",-8)
	await seconds(1.4)
	await walk("move_right",1.6)
	await still("sea")
	# Stand still, and they make room.
	game.save.data.items = ["static"]
	await dream("white",Vector2(760,500))
	await walk("move_up",.9)
	await seconds(3.6)
	await still("white")
	game.save.data.items = game.SAVE.ITEMS.duplicate()
	# Sit where you should not, and they come.
	await dream("wedding",Vector2(600,206))
	world.player.place(Vector2(584,198))
	world.player.turn(Vector2.DOWN)
	game.sit()
	game.still = 3
	game.place.sat = 2.2
	game.place.look.y = 60
	await seconds(4.4)
	await still("wedding")
	# A cup in your hands, and company.
	await dream("desert",Vector2(820,700),"cup")
	world.player.turn(Vector2.UP)
	game.sit()
	game.still = 3
	await seconds(3.6)
	await still("fire")
	await dream("washing",Vector2(1180,390))
	await walk("move_right",2.2)
	await still("washing")
	await dream("garden",Vector2(420,560),"donkey")
	await walk("move_right",2.2)
	await still("ride")
	await dream("noon",Vector2(700,560))
	game.place.legs = 30
	await walk("move_up",2.2)
	await still("noon")
	await dream("sky",Vector2(860,390))
	await walk("move_up",2.0)
	await still("sky")
	await dream("majlis",Vector2(120,172))
	game.place.loop = 8
	game.place._turn(0)
	await walk("move_right",2.0)
	await still("majlis")
	# Somebody asks for help.
	await dream("boat",Vector2(330,184))
	game.place._next("asks")
	world.player.turn(Vector2.UP)
	await seconds(1.8)
	game.place._answer()
	await seconds(4.6)
	await still("dhow")
	# And one of these is not a palm.
	await dream("grove",Vector2(700,620),"",.8)
	game.place.trunks = game.place.trunks.filter(func(one): return absf(one.x-700)>36 or absf(one.y-640)>130)
	game.place.tall.position = Vector2(706,588)
	game.place.goal = Vector2.INF
	await seconds(1.0)
	await walk("move_up",.9)
	game.sound.play("creak",-4,.5)
	await seconds(1.6)
	await still("palms")
	await cut(1.4)
	if stills!="":
		game.save.data = game.SAVE.fresh()
	game.hud.visible = true
	game.hud.shore_figure = true
	game.open_title()
	await seconds(.4)
	await still("title")
	await seconds(4.0)
	quit()

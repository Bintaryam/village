extends "res://tests/island.gd"
## Script time for one frame in every world. Drawing on a real phone is not measured here.
func run() -> void:
	world = load("res://scenes/world/world.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	await frames(30)
	game = world.game
	game.save.data.nights = 9
	for id: String in game.PLACES:
		await dream(id)
		await frames(30)
		var start := Time.get_ticks_usec()
		await frames(240)
		print("%-8s %.2f ms, %d nodes" % [id,(Time.get_ticks_usec()-start)/240000.0,get_node_count()])
	quit()

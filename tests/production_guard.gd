extends SceneTree
## The production feature must hide the test menu even when the address asks for them.
func _initialize() -> void:
	var game: Node = load("res://scripts/island/game.gd").new()
	var exposed: bool = game.test_build()
	game.free()
	if exposed or not OS.has_feature("production"):
		push_error("Production exposes test menu")
		quit(1)
	else:
		print("Production build hides the test menu.")
		quit(0)

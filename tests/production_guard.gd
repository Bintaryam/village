extends SceneTree
## The production feature must hide the test chapters even when the address asks for them.
func _initialize() -> void:
	var story: Node = load("res://scripts/story/story.gd").new()
	var exposed: bool = story.test_build()
	story.free()
	if exposed or not OS.has_feature("production"):
		push_error("Production exposes test chapters")
		quit(1)
	else:
		print("Production build hides the test chapters.")
		quit(0)

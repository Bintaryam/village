extends SceneTree
func _initialize() -> void:
	var dev = load("res://scripts/foundation/developer.gd").new()
	if dev.enabled() or not OS.has_feature("production"):
		push_error("Production exposes developer tools")
		quit(1)
	else:
		print("Production feature flag disables developer controls.")
		quit(0)

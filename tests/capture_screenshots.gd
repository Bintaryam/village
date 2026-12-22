extends SceneTree

const WORLD_SCENE := preload("res://scenes/world/world.tscn")
const SCREENSHOTS := [
	["01-coastal-village", "village", "arrival"],
	["02-shore-and-harbour", "village", "harbour"],
	["03-residential-sikka", "village", "sikka"],
	["04-merchant-courtyard", "merchant", "view"],
	["05-furnished-majlis", "merchant_majlis", "view"],
	["06-fisher-sleeping-room", "fisher_sleep", "view"],
]


func _initialize() -> void:
	_capture.call_deferred()


func _capture() -> void:
	var output := ProjectSettings.globalize_path("res://docs/screenshots")
	DirAccess.make_dir_recursive_absolute(output)
	var failed := false
	for shot: Array in SCREENSHOTS:
		var world = WORLD_SCENE.instantiate()
		root.add_child(world)
		current_scene = world
		if not world.open_zone(shot[1], shot[2]):
			world.free()
			failed = true
			continue
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		var pixels := root.get_texture().get_image()
		# Keep the captured palette and source-pixel edges when upscaling.
		if pixels.get_width() == 384:
			pixels.resize(1152, 648, Image.INTERPOLATE_NEAREST)
		var file := "%s/%s.png" % [output, shot[0]]
		if pixels.save_png(file) != OK:
			push_error("Could not save the rendered frame to %s" % file)
			failed = true
		else:
			print("Captured ", file)
		world.free()
	quit(1 if failed else 0)

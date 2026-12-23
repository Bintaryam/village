extends SceneTree
## Run with --main-pack build/web/index.pck to inspect only the shipped runtime.
func _initialize() -> void:
	var forbidden := ["res://scripts/story/visual_fixture.gd", "res://scripts/adventure/adventure.gd", "res://tests/story.gd"]
	for path: String in forbidden:
		if ResourceLoader.exists(path) or FileAccess.file_exists(path):
			push_error("Non-production script found in playable export")
			quit(1)
			return
	if not FileAccess.file_exists("res://data/story/opening.json") or not FileAccess.file_exists("res://data/story/sea_zone.json") or ProjectSettings.get_setting("application/config/name")!="Red Island":
		push_error("Missing Red Island production content")
		quit(1)
		return
	print("Production export contains Red Island content and excludes obsolete gameplay and QA scripts.")
	quit(0)

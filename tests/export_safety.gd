extends SceneTree
## Run with --main-pack build/web/index.pck to inspect only the shipped runtime.
func _initialize() -> void:
	for path: String in ["res://tests/bot.gd","res://docs/STORY.md","res://tools/export_web.sh","res://assets/other/environment/launch_0.png"]:
		if ResourceLoader.exists(path) or FileAccess.file_exists(path):
			push_error("Author or test file found in playable export: "+path)
			quit(1)
			return
	for path: String in ["res://data/story/people.json","res://data/story/journal.json","res://data/story/small_talk.json","res://data/zones/village.json"]:
		if not FileAccess.file_exists(path):
			push_error("Missing from the export: "+path)
			quit(1)
			return
	if ProjectSettings.get_setting("application/config/name")!="The Red Island":
		push_error("Wrong title in the export")
		quit(1)
		return
	print("Export contains the game and no author notes or tests.")
	quit(0)

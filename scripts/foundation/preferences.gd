extends RefCounted
const PATH := "user://red_island_settings.cfg"
const DEFAULTS := {"music":.75, "ambience":.75, "effects":.5, "dialogue":.5, "typewriter":true, "muted":false}
var values: Dictionary = DEFAULTS.duplicate()
var loaded := false

func load_settings() -> void:
	var file := ConfigFile.new()
	if file.load(PATH) != OK: return
	loaded = true
	for key: String in DEFAULTS:
		var value = file.get_value("audio", key, DEFAULTS[key])
		if DEFAULTS[key] is bool:
			if value is bool: values[key] = value
		elif value is float or value is int:
			if is_finite(float(value)): values[key] = clampf(float(value),0,1)

func save_settings() -> Error:
	var file := ConfigFile.new()
	for key: String in values: file.set_value("audio",key,values[key])
	var result := file.save(PATH)
	loaded = loaded or result == OK
	return result

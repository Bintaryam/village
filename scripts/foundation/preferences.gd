extends RefCounted
const PATH := "user://red_island_settings.cfg"
const DEFAULTS := {"music":.75,"ambience":.75,"effects":.75,"voices":.75,"typewriter":true,"guidance":true,"muted":false,"large":false,"calm":false,"fullscreen":false,"scale":3.0}
var values: Dictionary = DEFAULTS.duplicate()

func load_settings() -> void:
	var file := ConfigFile.new()
	if file.load(PATH)!=OK: return
	for key: String in DEFAULTS:
		var value: Variant = file.get_value("play",key,DEFAULTS[key])
		if DEFAULTS[key] is bool:
			if value is bool: values[key] = value
		elif (value is float or value is int) and is_finite(float(value)): values[key] = clampf(float(value),2 if key=="scale" else 0,10 if key=="scale" else 1)

func save_settings() -> Error:
	var file := ConfigFile.new()
	for key: String in values: file.set_value("play",key,values[key])
	return file.save(PATH)

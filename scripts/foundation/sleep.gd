extends RefCounted
var config: Dictionary
var rng := RandomNumberGenerator.new()

func _init() -> void:
	rng.randomize()

func allowed(clock: RefCounted, last_night: int) -> bool:
	return clock.is_night() and clock.night_id()!=last_night

func duration() -> int:
	var total := 0.0
	for option: Dictionary in config.sleep: total += float(option.weight)
	var pick := rng.randf()*total
	for option: Dictionary in config.sleep:
		pick -= float(option.weight)
		if pick<=0: return int(option.hours)
	return int(config.sleep[-1].hours)

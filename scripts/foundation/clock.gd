extends RefCounted
var config: Dictionary
var minutes := 420.0
var frozen := false

func tick(delta: float, active: bool) -> void:
	if active and not frozen: minutes += delta*60.0/float(config.real_seconds_per_hour)

func stamp() -> Dictionary:
	var total := int(floor(minutes))
	return {"day":total/1440,"hour":(total/60)%24,"minute":total%60,"period":period()}

func period() -> String:
	var hour := fmod(minutes,1440)/60.0
	var result: String = config.periods[-1].id
	for entry: Dictionary in config.periods:
		if hour>=float(entry.hour): result = entry.id
	return result

func is_night() -> bool:
	var hour := fmod(minutes,1440)/60.0
	return hour>=float(config.night_start) or hour<float(config.night_end)

func night_id() -> int:
	var day := int(minutes/1440)
	return day-1 if fmod(minutes,1440)/60.0<float(config.night_end) else day

func set_hour(hour: float) -> void:
	minutes = floor(minutes/1440)*1440+hour*60

static func format_time(value: Dictionary) -> String:
	var hour := int(value.hour)
	return "%02d:%02d %s" % [12 if hour%12==0 else hour%12,int(value.minute),"AM" if hour<12 else "PM"]

static func format_stamp(value: Dictionary) -> String:
	return "Day %d | %s" % [int(value.day),format_time(value)]

extends Node2D
## Separate gain controls, movement-synced Foley, and wordless speech cues.
var muted := false
var audible := true
var settings: Dictionary = {}
var shore: AudioStreamPlayer2D
var crowd: AudioStreamPlayer2D
var sea_air: AudioStreamPlayer
var sounds: Dictionary = {}
var speech: AudioStreamPlayer
var speech_samples: Array[AudioStream] = []
var _stride := 0.0
var _music_wait := 24.0
const WATER_MIX := {"endless_sea":[.46,-27.0],"final_sea":[.40,-29.0],"dhow":[.71,-25.0],"dwelling":[.36,-36.0]}
var _fade := 1.0
var _voice_index := 0
var _step_sample := ""
var _suspended := false

func _ready() -> void:
	audible = DisplayServer.get_name() != "headless"
	for id in ["wood","theme","sand","stone","wood_step","rug","dig"]:
		var sound := AudioStreamPlayer.new()
		sound.stream = load("res://assets/audio/%s.wav" % id)
		add_child(sound)
		sounds[id] = sound
	speech = AudioStreamPlayer.new()
	add_child(speech)
	for i in range(3):
		speech_samples.append(load("res://assets/audio/voice_%d.wav" % i))
	shore = _positional("shore",Vector2(725,465),340,-7)
	crowd = _positional("crowd",Vector2(627,560),950,-12)
	sea_air = AudioStreamPlayer.new()
	sea_air.stream = shore.stream
	sea_air.pitch_scale = .46
	add_child(sea_air)

func _positional(id: String, at: Vector2, distance: float, level: float) -> AudioStreamPlayer2D:
	var sound := AudioStreamPlayer2D.new()
	sound.stream = load("res://assets/audio/%s.wav" % id)
	sound.position = at
	sound.max_distance = distance
	sound.attenuation = 1.4
	sound.volume_db = level
	add_child(sound)
	return sound

func gain(key: String) -> float:
	return 0.0 if muted else float(settings.get(key,1.0))

func _db(base: float, amount: float) -> float:
	return base + linear_to_db(maxf(.0001,amount))

func play(id: String, volume := -14.0) -> void:
	if not audible or not sounds.has(id): return
	var category := "music" if id == "theme" else "effects"
	if gain(category) <= 0: return
	sounds[id].volume_db = _db(volume,gain(category))
	sounds[id].play()

func preview(id: String) -> void:
	play(id, -15.0)
	if id == "theme": _music_wait = 55.0

func voice(profile: String) -> void:
	if not audible or gain("effects") <= 0: return
	if speech.playing: return
	var pitch := float({"rough":.78,"man":.94,"elder":.68,"woman":1.13,"child":1.42}.get(profile,1.0))
	_voice_index = (_voice_index + randi_range(1, speech_samples.size() - 1)) % speech_samples.size()
	speech.stream = speech_samples[_voice_index]
	speech.pitch_scale = pitch * randf_range(.87,1.12)
	speech.volume_db = _db(-15.0 if profile == "rough" else -17.0,gain("effects"))
	speech.play()

func stop_voice() -> void:
	if is_instance_valid(speech): speech.stop()

func fade_village() -> void:
	_suspended = true
	if not audible: return
	create_tween().tween_property(self,"_fade",0.0,.65)

func tick(delta: float, world: Node2D, gathering: bool, talking: bool) -> void:
	if not audible: return
	var at: Vector2 = world.player.position
	var sea := WATER_MIX.has(world.zone_id)
	if not sea and not world._transitioning:
		_suspended = false
		_fade = move_toward(_fade,1.0,delta * 1.1)
	var moving: bool = world.player.movement_enabled and not world._transitioning and world.player.get_real_velocity().length() > 10.0
	if moving:
		_stride += world.player.get_real_velocity().length() * delta
		if _stride >= 18.5:
			_stride = fmod(_stride,18.5)
			_step_sample = "sand"
			if sea or (world.zone_id == "village" and Rect2(631,452,110,27).has_point(at)): _step_sample = "wood_step"
			elif world.zone.kind == "room":
				_step_sample = "rug" if Rect2(118,78,152,63).has_point(at) else "stone"
			elif world.zone.kind == "courtyard" or (world.zone_id == "village" and Rect2(432,352,63,48).has_point(at)): _step_sample = "stone"
			sounds[_step_sample].pitch_scale = randf_range(.88,1.12)
			play(_step_sample,randf_range(-27.0,-23.0))
	elif _step_sample != "":
		sounds[_step_sample].stop()
		_step_sample = ""
		_stride = 0.0
	if sea:
		var mix: Array = WATER_MIX[world.zone_id]
		sea_air.pitch_scale = mix[0]
		sea_air.volume_db = _db(mix[1] - (5.0 if talking else 0.0), gain("ambience"))
		if gain("ambience") > 0 and not sea_air.playing: sea_air.play()
		if gain("ambience") <= 0: sea_air.stop()
		sounds.theme.stop()
		shore.stop()
		crowd.stop()
		return
	sea_air.stop()
	if not _suspended and not gathering and not talking and world.story.ui.mode == "":
		_music_wait -= delta
		if _music_wait <= 0 and gain("music") > 0:
			play("theme",-17)
			_music_wait = randf_range(90,135)
	sounds.theme.volume_db = _db(-17.0 if not talking else -25.0, gain("music") * _fade)
	var ambience := gain("ambience") * _fade
	var period: String = world.story.foundation.clock.period()
	var shore_level := -11.0 if period in ["Midday","Night"] else -7.0
	shore.volume_db = _db(shore_level,ambience)
	# Once the beach empties, the murmur follows the families by the well.
	var crowd_level := -12.0 if gathering else (-35.0 if period == "Midday" else -26.0)
	crowd.position = Vector2(673,607) if gathering else Vector2(343,389)
	crowd.max_distance = 950 if gathering else 260
	crowd.volume_db = _db(crowd_level - (10 if talking else 0),ambience)
	if world.zone_id == "village" and ambience > .01:
		if not shore.playing: shore.play()
		if gathering or (world.story.investigations.settled() and period != "Night"):
			if not crowd.playing: crowd.play()
		else: crowd.stop()
	else:
		shore.stop()
		crowd.stop()
	if gain("effects") <= 0: stop_voice()

func _exit_tree() -> void:
	stop_voice()
	speech.stream = null
	for sound: AudioStreamPlayer in sounds.values():
		sound.stop()
		sound.stream = null
	for sound: AudioStreamPlayer2D in [shore,crowd]:
		if is_instance_valid(sound):
			sound.stop()
			sound.stream = null

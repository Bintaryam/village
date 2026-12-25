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
const MUSIC := ["theme","night","undertow"]
const WATER_MIX := {"endless_sea":[1.0,-12.0],"final_sea":[.93,-13.0],"dhow":[1.12,-15.0],"dwelling":[.79,-18.0]}
const SILENT_TOPICS := ["reckoning","night_voice","rescue","salem_doubt"]
var _music_wait := 3.0
var _arrangement := ""
var _air_wait := 0.0
var _fade := 1.0
var _voice_index := 0
var _step_index := 0
var _foot := AudioStreamPlayer.new()
var _steps: Dictionary = {}
var _unlocked := not OS.has_feature("web")

func _ready() -> void:
	audible = DisplayServer.get_name() != "headless"
	for id in ["wood","sand","stone","wood_step","rug","dig","collapse","cry","motif","pour"] + MUSIC:
		var sound := AudioStreamPlayer.new()
		sound.stream = load("res://assets/audio/%s.wav" % id)
		add_child(sound)
		sounds[id] = sound
	add_child(_foot)
	for surface in ["sand","stone","wood_step","rug"]:
		_steps[surface] = [sounds[surface].stream]
		for i in [1,2]:
			_steps[surface].append(load("res://assets/audio/%s_%d.wav" % [surface,i]))
	speech = AudioStreamPlayer.new()
	add_child(speech)
	for i in range(6):
		speech_samples.append(load("res://assets/audio/voice_%d.wav" % i))
	shore = _positional("shore",Vector2(725,465),340,-7)
	crowd = _positional("crowd",Vector2(627,560),950,-12)
	sea_air = AudioStreamPlayer.new()
	sea_air.stream = load("res://assets/audio/deep_water.wav")
	sea_air.finished.connect(func(): _air_wait = randf_range(.7,3.4))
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
	var category := "music" if id in MUSIC else "effects"
	if gain(category) <= 0: return
	sounds[id].volume_db = _db(volume,gain(category))
	sounds[id].play()

func preview(id: String) -> void:
	if id == "theme" and _arrangement != "": id = _arrangement
	play(id, -15.0)
	if id in MUSIC: _music_wait = 55.0

func voice(profile: String) -> void:
	if not audible or gain("effects") <= 0: return
	if speech.playing: return
	var pitch := float({"rough":.78,"man":.94,"elder":.70,"woman":1.14,"child":1.36}.get(profile,1.0))
	var actor: String = get_parent().event.speaker
	pitch *= 1.0 + (hash(actor) % 9 - 4) * .013
	var first := 0 if profile in ["elder","rough"] else (2 if profile in ["woman","child"] else 1)
	_voice_index = first + posmod(_voice_index - first + randi_range(1,3),4)
	speech.stream = speech_samples[_voice_index]
	speech.pitch_scale = pitch * randf_range(.94,1.06)
	speech.volume_db = _db(-15.0 if profile == "rough" else -17.0,gain("effects"))
	speech.play()

func stop_voice() -> void:
	if is_instance_valid(speech): speech.stop()

func fade_village() -> void:
	if not audible: return
	create_tween().tween_property(self,"_fade",0.0,.65)

func _walk(delta: float, world: Node2D, sea: bool) -> void:
	var speed: float = world.player.get_real_velocity().length()
	if speed <= 10 or not world.player.movement_enabled or world._transitioning or world.story.ui.mode != "" or gain("effects") <= 0:
		if _foot.playing: _foot.stop()
		_stride = 0
		return
	_stride += speed * delta
	if _stride < 19: return
	_stride = fmod(_stride,19)
	var at: Vector2 = world.player.position
	var surface := "sand"
	if sea or (world.zone_id == "village" and Rect2(631,452,110,27).has_point(at)):
		surface = "wood_step"
	elif world.zone.kind == "room":
		surface = "rug" if Rect2(118,78,152,63).has_point(at) else "stone"
	elif world.zone.kind == "courtyard" or (world.zone_id == "village" and Rect2(432,352,63,48).has_point(at)):
		surface = "stone"
	_step_index = (_step_index + randi_range(1,2)) % 3
	_foot.stream = _steps[surface][_step_index]
	_foot.pitch_scale = randf_range(.93,1.07)
	_foot.volume_db = _db(randf_range(-22.0,-19.0),gain("effects"))
	_foot.play()

func _score(delta: float, world: Node2D, sea: bool, gathering: bool, talking: bool) -> void:
	var target := "undertow" if sea else ("night" if world.story.foundation.clock.is_night() else "theme")
	var memory: Variant = world.story.voyage.get("memory_time")
	var silence: bool = world.story.finale.cinematic or (memory != null and memory > 0) or world.story.ui.conversation_id in SILENT_TOPICS
	if target != _arrangement:
		if _arrangement != "": sounds[_arrangement].stop()
		_arrangement = target
		_music_wait = 2.0 if sea else 3.0
	var player: AudioStreamPlayer = sounds[target]
	if silence or gain("music") <= 0:
		if player.playing: player.stop()
		_music_wait = 5.0
		return
	if not player.playing and not gathering and not world._transitioning and world.story.ui.mode == "":
		_music_wait -= delta
		if _music_wait <= 0:
			play(target,-16.0)
			_music_wait = randf_range(31,57)
	var level := -24.0 if talking or gathering else (-19.0 if sea else -15.0)
	player.volume_db = _db(level, gain("music") * (1.0 if sea else _fade))

func tick(delta: float, world: Node2D, gathering: bool, talking: bool) -> void:
	if not audible: return
	if not _unlocked:
		_unlocked = bool(JavaScriptBridge.eval("navigator.userActivation?.hasBeenActive ?? true"))
		if not _unlocked: return
	var sea := WATER_MIX.has(world.zone_id)
	if not sea and not world._transitioning:
		_fade = move_toward(_fade,1.0,delta * 1.1)
	_walk(delta,world,sea)
	_score(delta,world,sea,gathering,talking)
	if gain("effects") <= 0:
		stop_voice()
		for id in sounds:
			if id not in MUSIC and sounds[id].playing: sounds[id].stop()
	if sea or world.story.finale.cinematic:
		var mix: Array = WATER_MIX.get(world.zone_id,WATER_MIX.final_sea)
		if world.story.finale.stage>=11:
			sea_air.stop()
			return
		sea_air.pitch_scale = .68 if world.story.finale.stage==10 else mix[0]
		sea_air.volume_db = _db(mix[1] - (5.0 if talking else 0.0), gain("ambience"))
		_air_wait = maxf(0,_air_wait-delta)
		if gain("ambience") > 0 and not sea_air.playing and _air_wait <= 0: sea_air.play()
		if gain("ambience") <= 0: sea_air.stop()
		shore.stop()
		crowd.stop()
		return
	sea_air.stop()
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

func _exit_tree() -> void:
	_foot.stop()
	sea_air.stop()
	stop_voice()
	speech.stream = null
	for sound: AudioStreamPlayer in sounds.values():
		sound.stop()
		sound.stream = null
	for sound: AudioStreamPlayer2D in [shore,crowd]:
		if is_instance_valid(sound):
			sound.stop()
			sound.stream = null

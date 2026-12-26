extends Node2D
## Music by place and hour, footsteps by surface, and short wordless syllables under dialogue.
const EFFECTS := ["wood","wood_step","rug","dig","cry","pour","tug","creak","splash","bubbles","prise","pearl","heart","crack","slack","knock","calling","whistle","tune_a","tune_b","tune_end","three","haul_drum"]
const MUSIC := {"land":-13.0,"nightfall":-9.0,"deep":-8.0,"dread":-9.0,"title":-9.0,"homeward":-7.0,"breath":-7.0,"under":-9.0,"dream":-9.0}
const SEA_ZONES := ["endless_sea","dhow","dwelling"]
var story: Node
var audible := true
var shore: AudioStreamPlayer
var crowd: AudioStreamPlayer
var crowd_on := false
var forced := ""
var hush := false
var playing := ""
var _sounds: Dictionary = {}
var _steps: Dictionary = {}
var _music: Dictionary = {}
var _levels: Dictionary = {}
var _gap := 2.0
var _voice := AudioStreamPlayer.new()
var _voices: Array[AudioStream] = []
var _foot := AudioStreamPlayer.new()
var _stride := 0.0
var _step := 0
var _own_pitch := false
var _shore_level := 0.0

func _ready() -> void:
	audible = DisplayServer.get_name()!="headless"
	for id: String in EFFECTS:
		var player := AudioStreamPlayer.new()
		player.stream = load("res://assets/audio/%s.wav" % id)
		add_child(player)
		_sounds[id] = player
	for id: String in MUSIC:
		var player := AudioStreamPlayer.new()
		player.stream = load("res://assets/audio/%s.ogg" % id)
		player.volume_db = -60
		add_child(player)
		_music[id] = player
		_levels[id] = 0.0
	for surface: String in ["sand","stone","wood_step","rug"]:
		_steps[surface] = [load("res://assets/audio/%s.wav" % surface),load("res://assets/audio/%s_1.wav" % surface),load("res://assets/audio/%s_2.wav" % surface)]
	for i in 6: _voices.append(load("res://assets/audio/voice_%d.wav" % i))
	add_child(_voice)
	add_child(_foot)
	shore = _loop("shore")
	crowd = _loop("crowd")

func _loop(id: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = load("res://assets/audio/%s.wav" % id)
	player.volume_db = -60
	player.finished.connect(player.play)
	add_child(player)
	return player

func gain(key: String) -> float:
	return 0.0 if story.settings.values.muted else float(story.settings.values.get(key,1.0))

static func level(base: float, amount: float) -> float:
	return base+linear_to_db(maxf(.0001,amount))

func play(id: String, volume := -10.0) -> void:
	if _sounds.has(id) and not _own_pitch: _sounds[id].pitch_scale = 1.0
	_own_pitch = false
	if not audible or not _sounds.has(id) or gain("effects")<=0: return
	_sounds[id].volume_db = level(volume,gain("effects"))
	_sounds[id].play()


func pitched(id: String, pitch: float, volume := -10.0) -> void:
	if not audible or not _sounds.has(id): return
	_sounds[id].pitch_scale = pitch
	_own_pitch = true
	play(id,volume)

func voice(profile: String, key: String) -> void:
	if not audible or gain("voices")<=0: return
	var pitch: float = {"rough":.80,"man":.95,"elder":.70,"woman":1.16,"child":1.38,"sea":.62}.get(profile,1.0)
	pitch *= 1+(hash(key)%9-4)*.012
	_voice.stream = _voices[randi()%_voices.size()]
	_voice.pitch_scale = pitch*randf_range(.95,1.06)
	_voice.volume_db = level(-17,gain("voices"))
	_voice.play()

func force(id: String) -> void:
	forced = id
	hush = false

func restart(id: String) -> void:
	force(id)
	_music[id].stop()
	_levels[id] = 1.0
	_gap = 0.0
	playing = id

func silence() -> void:
	forced = ""
	hush = true

func release() -> void:
	forced = ""
	hush = false

func _wanted() -> String:
	if hush: return ""
	if forced!="": return forced
	if story.title.visible: return "title"
	if story.dive.active: return "under"
	if story.dream.active: return story.dream.music()
	if story.world.zone_id in SEA_ZONES: return "deep"
	return "nightfall" if story.clock.is_night() else "land"

func _process(delta: float) -> void:
	if not audible or story==null or not is_instance_valid(story.world.player): return
	var wanted := _wanted()
	if wanted!=playing:
		playing = wanted
		_gap = 0.0 if forced!="" else .8
	_gap -= delta
	for id: String in _music:
		var player: AudioStreamPlayer = _music[id]
		_levels[id] = move_toward(_levels[id],1.0 if id==playing else 0.0,delta*(1.2 if id==playing else .7))
		if id==playing and not player.playing and _gap<=0:
			player.play()
			_gap = 6.0 if id in ["land","nightfall"] else .2
		elif _levels[id]<=0 and player.playing: player.stop()
		var duck := -5.0 if story.ui.mode in ["say","choose"] and id in ["land","nightfall"] else 0.0
		player.volume_db = level(MUSIC[id]+duck,gain("music")*_levels[id])
	var outside: bool = story.world.zone_id=="village" and not story.dive.active and not story.title.visible
	var near_sea := clampf(remap(story.world.player.position.x,300,690,.12,1),.12,1)
	var target := near_sea if outside else (.10 if story.world.zone.kind in ["room","courtyard"] and not story.world.zone_id in SEA_ZONES else .3)
	if story.dive.active: target = .0
	if story.title.visible: target = 0.0
	if story.dream.active: target = .06
	_shore_level = move_toward(_shore_level,target,delta*.7)
	_ambient(shore,-6,_shore_level)
	_ambient(crowd,-13,1.0 if crowd_on and outside else 0.0)
	_walk(delta)

func _ambient(player: AudioStreamPlayer, base: float, amount: float) -> void:
	var loud := amount*gain("ambience")
	if loud<=.001:
		if player.playing: player.stop()
		return
	if not player.playing: player.play()
	player.volume_db = level(base,loud)

func _walk(delta: float) -> void:
	var world: Node2D = story.world
	var speed: float = world.player.get_real_velocity().length()
	if speed<10 or story.dive.active or gain("effects")<=0:
		_stride = 12
		return
	_stride += speed*delta
	if _stride<20: return
	_stride = 0
	var at: Vector2 = world.player.position
	var surface := "sand"
	if world.zone_id in ["endless_sea","dhow"] or (world.zone_id=="village" and Rect2(631,452,112,27).has_point(at)): surface = "wood_step"
	elif world.zone.kind=="room": surface = "rug" if Rect2(118,78,152,63).has_point(at) else "stone"
	elif world.zone.kind=="courtyard": surface = "stone"
	_step = (_step+randi_range(1,2))%3
	_foot.stream = _steps[surface][_step]
	_foot.pitch_scale = randf_range(.93,1.07)
	_foot.volume_db = level(-19,gain("effects"))
	_foot.play()

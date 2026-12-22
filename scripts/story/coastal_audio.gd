extends Node2D
## Reused coastal sounds with one original positional crowd layer.
var muted := false
var audible := true
var shore: AudioStreamPlayer2D
var crowd: AudioStreamPlayer2D
var sounds: Dictionary = {}
var _step := 0.0
var _motif := 20.0

func _ready() -> void:
	audible = DisplayServer.get_name()!="headless"
	for id in ["step","wood","motif"]:
		var audio := AudioStreamPlayer.new()
		audio.stream = load("res://assets/audio/%s.wav" % id)
		add_child(audio)
		sounds[id] = audio
	shore = _positional("shore",Vector2(725,465),340,-7)
	crowd = _positional("crowd",Vector2(627,560),950,-12)

func _positional(id: String, at: Vector2, distance: float, volume: float) -> AudioStreamPlayer2D:
	var audio := AudioStreamPlayer2D.new()
	audio.stream = load("res://assets/audio/%s.wav" % id)
	audio.position = at
	audio.max_distance = distance
	audio.attenuation = 1.4
	audio.volume_db = volume
	add_child(audio)
	return audio

func play(id: String, volume := -14.0) -> void:
	if muted or not audible: return
	sounds[id].volume_db = volume
	sounds[id].play()

func tick(delta: float, world: Node2D, gathering: bool, talking: bool) -> void:
	_step -= delta
	_motif -= delta
	if world.player.get_real_velocity().length()>10 and _step<=0:
		play("step",-14)
		_step = .32
	if _motif<=0 and not gathering and not talking:
		play("motif",-23)
		_motif = 55
	if audible and not muted:
		if world.zone_id=="village":
			if not shore.playing: shore.play()
		else: shore.stop()
		crowd.volume_db = -28 if talking else -12
		if gathering and world.zone_id=="village":
			if not crowd.playing: crowd.play()
		else: crowd.stop()
	else:
		shore.stop()
		crowd.stop()
		for sound: AudioStreamPlayer in sounds.values(): sound.stop()

func _exit_tree() -> void:
	for sound: AudioStreamPlayer in sounds.values():
		sound.stop()
		sound.stream = null
	for sound: AudioStreamPlayer2D in [shore,crowd]:
		if is_instance_valid(sound):
			sound.stop()
			sound.stream = null

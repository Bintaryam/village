extends Node
## Wind, the sea, one low bed for each place, footsteps, and now and then something far off with no source.
## When something is looking at you, all of it stops. No drums and no voices.
const EFFECTS := ["wood","creak","splash","bubbles","pearl","heart","knock","pour","her","call","sand","far_0","far_1","far_2","far_3","frag_0","frag_1","frag_2","frag_3","frag_4"]
const PLACES := {"sea":"sea","white":"white","majlis":"majlis","desert":"desert","noon":"noon","washing":"washing","sky":"sky","stairs":"stairs","deep":"garden","boat":"boat","alley":"alley","garden":"garden","shore":"shore_bed","grove":"grove","wedding":"wedding","city":"city","flat":"flat","marks":"stairs","morning":"shore_bed"}
var game: Node
var audible := true
var _fx: Dictionary = {}
var _loops: Dictionary = {}
var _level: Dictionary = {}
var _steps: Dictionary = {}
var _foot := AudioStreamPlayer.new()
var _stride := 0.0
var static_level := 0.0
var tune := false
var _far := 12.0
var _quiet := 0.0

func _ready() -> void:
	audible = DisplayServer.get_name()!="headless"
	for id: String in EFFECTS: _fx[id] = _player("res://assets/audio/%s.wav" % id)
	for id: String in ["wind","shore","static"]: _loops[id] = _player("res://assets/audio/%s.wav" % id)
	for id: String in PLACES.values():
		if not _loops.has(id): _loops[id] = _player("res://assets/audio/bed_%s.ogg" % id.trim_suffix("_bed"))
	_loops.tune = _player("res://assets/audio/home_tune.ogg")
	for id: String in _loops:
		_loops[id].finished.connect(_loops[id].play)
		_level[id] = 0.0
	for surface: String in ["sand","stone","rug","water"]:
		_steps[surface] = [load("res://assets/audio/%s.wav" % surface),load("res://assets/audio/%s_1.wav" % surface),load("res://assets/audio/%s_2.wav" % surface)]
	add_child(_foot)

func _player(path: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = load(path)
	add_child(player)
	return player

func play(id: String, volume := -10.0, pitch := 1.0) -> void:
	if not audible or game.volume()<=0 or not _fx.has(id): return
	_fx[id].pitch_scale = pitch
	_fx[id].volume_db = volume+linear_to_db(game.volume())
	_fx[id].play()

func _wanted() -> Dictionary:
	if tune: return {"tune":-6.0,"shore":-16.0}
	if game.mode in ["title","menu"]: return {"shore":-8.0,"wind":-16.0}
	if game.mode=="credits": return {"wind":-10.0}
	if game.dreaming: 
		var out := {PLACES.get(game.place_id(),"sea"):-9.0}
		if game.place_id()=="majlis": out.static = -24.0+static_level*18.0
		return out
	var room: bool = game.world.zone!=null and game.world.zone.kind=="room"
	var out := {"wind":-18.0 if room else -11.0,"shore":-22.0 if room else -10.0}
	if not room and game.save.data.home.size()>=6: out.garden = -20.0
	if static_level>0: out.static = -30.0+static_level*18.0
	return out

func _process(delta: float) -> void:
	if not audible or game==null or not is_instance_valid(game.world.player): return
	var wanted := _wanted()
	var place: Node2D = game.place
	var hush: float = place.hush if is_instance_valid(place) and game.mode in ["play","busy"] else 0.0
	_quiet = move_toward(_quiet,hush,delta*(1.6 if hush>_quiet else .35))
	_far -= delta
	if _far<0:
		_far = randf_range(9,26)
		if game.mode=="play" and _quiet<.2: play("far_%d" % (randi()%4),randf_range(-26,-17),randf_range(.8,1.1))
	for id: String in _loops:
		var player: AudioStreamPlayer = _loops[id]
		_level[id] = move_toward(_level[id],1.0 if wanted.has(id) else 0.0,delta*.8)
		if _level[id]<=0 or game.volume()<=0:
			if player.playing: player.stop()
			continue
		if not player.playing: player.play()
		player.volume_db = wanted.get(id,-20.0)+linear_to_db(maxf(.001,_level[id]*game.volume()*(1.0 if id=="tune" else 1.0-_quiet*.97)))
	var speed: float = game.world.player.get_real_velocity().length()
	if speed<10 or game.volume()<=0:
		_stride = 14.0
		return
	_stride += speed*delta
	if _stride<20: return
	_stride = 0
	var surface := "stone" if game.world.zone.kind in ["room","courtyard"] or game.place_id() in ["white","stairs"] else "sand"
	if game.place_id()=="majlis": surface = "rug"
	if game.place_id() in ["sky","sea"] or game.holding("wet") and game.dreaming: surface = "water"
	_foot.stream = _steps[surface][randi()%3]
	_foot.pitch_scale = randf_range(.9,1.05)
	_foot.volume_db = -19+linear_to_db(game.volume())
	_foot.play()

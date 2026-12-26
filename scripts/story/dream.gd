extends Node
## The village under the water. Nothing in here is explained, nothing can go wrong, and you can wake whenever you like.
## Rooms are data and a painter. What you find in them changes what you are for a while, and three of them are true.
signal woke
const ROOM := preload("res://scripts/story/dream_room.gd")
const GATES := {"merchant_gate":"dream_scales","pearl_gate":"dream_curtain","weaver_gate":"dream_shirts","fisher_gate":"dream_lamp","clay_gate":"dream_drums","dates_gate":"dream_home","guest_gate":"dream_thread"}
## Size, walkable strip or rectangles that are solid, where you arrive, the way out, and the light.
const ROOMS := {
	"dream_lamp":{"size":[384,216],"solids":[[0,0,384,84],[0,176,384,40],[0,84,60,92],[324,84,60,92]],"out":[78,130],"tint":"9db6c4","from":"fisher_gate"},
	"dream_drums":{"size":[384,216],"solids":[[0,0,384,54],[0,188,384,28]],"out":[36,120],"tint":"8b8fc0","from":"clay_gate"},
	"dream_shirts":{"size":[1500,216],"solids":[[0,0,1500,112],[0,178,1500,38]],"out":[40,146],"tint":"b9c7cf","from":"weaver_gate"},
	"dream_thread":{"size":[760,420],"solids":[],"out":[40,60],"tint":"ffffff","from":"guest_gate"},
	"dream_field":{"size":[900,320],"solids":[[0,0,900,70],[0,286,900,34]],"out":[30,180],"tint":"7fb0b8","from":"guest_gate"},
	"dream_curtain":{"size":[384,216],"solids":[[0,0,384,90],[0,184,384,32],[0,90,70,94],[314,90,70,94]],"out":[192,176],"tint":"c9c1d6","from":"pearl_gate"},
	"dream_scales":{"size":[384,216],"solids":[[0,0,384,100],[0,190,384,26]],"out":[30,150],"tint":"d9a98a","from":"merchant_gate"},
	"dream_home":{"size":[384,216],"solids":[[0,0,384,100],[0,196,384,20]],"out":[192,190],"tint":"8f8bb0","from":"dates_gate"},
	"dream_noon":{"size":[560,280],"solids":[],"out":[280,262],"tint":"ffffff","from":""},
	"dream_well":{"size":[384,760],"solids":[[0,0,150,760],[234,0,150,760],[0,0,384,40],[0,716,384,44]],"out":[192,56],"tint":"6f8fa8","from":""},
	"dream_stairs":{"size":[384,1400],"solids":[[0,0,384,150],[0,1370,384,30],[0,0,96,1400],[288,0,96,1400]],"out":[192,1352],"tint":"8fa0d0","from":""},
	"dream_house":{"size":[384,216],"solids":[[0,0,384,66],[0,165,384,51],[0,66,84,99],[298,66,86,99],[127,84,18,5],[192,83,21,7],[245,93,25,8]],"out":[104,150],"tint":"e4dce6","from":""}}
## One line for each, written after waking.
const PAGES := [["village","The village, a long way down. Everybody's lamp was lit."],["lamp","A room the wrong way up, with a lamp burning on the ceiling."],["drums","Drums that remembered being played."],["shirts","I went in at one end of the washing and it never stopped."],["thread","Somebody had sewn the dark shut."],["field","They all had their backs to me."],["curtain","It only moved when I didn't."],["scales","I was weighed against a fish. The fish was heavier."],["home","Our house, when I came up to the door handle."],["noon","No shadows at all. Seven of them."],["well","A boy at the bottom, counting."],["stairs","The top of the water. All of us, asleep, and very small."],["house","Three cups, poured with the wrong hand."],["sandal","A man who walked away from me. One foot was bare."]]
const SHAPES := ["","lamp","small","drum","donkey"]
const SHAPE_NAMES := {"":"Myself","lamp":"Lamp","small":"Small","drum":"Drum","donkey":"Donkey"}
var story: Node
var active := false
var free := false
var shape := ""
var room: Node2D
var things: Array = []
var near: Dictionary = {}
var clock := 0.0
var still := 0.0
var laps := 0
var cups := 0
var gate_from := "dates_gate"
var walker: Node2D
var walker_stage := 0
var children: Array = []
var watchers: Array = []
var _donkey: Sprite2D
var _cool := 0.0
var _moved := Vector2.ZERO
var _busy := false

func owned() -> Array:
	return SHAPES.filter(func(id): return id=="" or story.state.has("shape_"+id))

func found(id: String) -> bool: return story.state.has("dream_"+id)

func pages() -> Array:
	var out := []
	for page: Array in PAGES:
		if found(page[0]): out.append({"title":"","text":page[1]})
	var left := PAGES.size()-out.size()
	if left>0: out.append({"title":"","text":("There's more down there. " if out.size()<PAGES.size()-2 else "There's one door left, or two. ")+"I only have to lie down."})
	else: out.append({"title":"","text":"I think I've been in every room now. It still doesn't feel finished. I don't think it's supposed to."})
	return out

func _find(id: String) -> void:
	if found(id): return
	story.state.set_flag("dream_"+id)
	story.state.write()

# ---- going down and coming back

func play() -> void:
	active = true
	free = false
	shape = ""
	cups = 0
	laps = 0
	walker_stage = 0
	children = []
	gate_from = "dates_gate"
	story.ui.hide_words()
	story.audio.release()
	_install("dream_village",Vector2(440,392))
	_find("village")
	await story.world._fade_to(0,1.6).finished
	free = true
	arrived()
	if not story.state.has("dreamt"):
		story.state.set_flag("dreamt")
		story.ui.notify("Walk where you like. Wake when you like.")
	await woke
	free = false
	story.sfx("bubbles",-8)
	await story.world._fade_to(1,1.1).finished
	_become("",true)
	active = false
	near = {}
	things = []
	story.world.player.speed = 74.0
	story.audio.silence()

func wake() -> void:
	if active and free and not _busy: woke.emit()

func _install(id: String, at: Vector2) -> void:
	story.world._install_zone(zone_data(id),at)

func zone_data(id: String) -> Dictionary:
	if id=="dream_village":
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/zones/village.json"))
		data.id = id
		data.kind = "dream"
		for door: Dictionary in data.doors:
			door.target = GATES[door.id]
			door.target_door = "out"
		data.props = data.props.filter(func(p):
			var name: String = str(p.texture).get_file()
			return not name.begins_with("surf") and not name.begins_with("dhow") and not name.begins_with("launch") and not name in ["donkey.png","falcon.png"])
		return data
	var plan: Dictionary = ROOMS[id]
	var out: Array = plan.out
	var doors := []
	if plan.from!="":
		doors.append({"id":"out","rect":[out[0]-10,out[1]-6 if id!="dream_curtain" and id!="dream_home" else out[1]+2,8,14],"arrival":[out[0]+12,out[1]] if id!="dream_curtain" and id!="dream_home" else [out[0],out[1]-12],"target":"dream_village" if id!="dream_field" else "dream_thread","target_door":plan.from if id!="dream_field" else "out"})
	return {"id":id,"kind":"dream","size":plan.size,"ground":"res://assets/deep/blank.png","solids":plan.solids,"markers":{"arrival":out},"doors":doors,"props":[]}

## Called by the world once the new place exists.
func on_zone() -> void:
	things = []
	near = {}
	children = []
	watchers = []
	walker = null
	still = 0
	clock = 0
	_busy = false
	room = ROOM.new()
	room.dream = self
	room.id = story.world.zone_id
	story.world.zone.add_child(room)
	var over: Node2D = ROOM.new()
	over.dream = self
	over.id = room.id
	over.above = true
	story.world.zone.add_child(over)
	_furnish(room.id)
	_become(shape,true)

func arrived() -> void:
	if not active: return
	story.world.player.movement_enabled = free
	story.world.player._held_at_arrival = story.world.player.movement_input.read_direction()

func tint() -> Color:
	var id: String = story.world.zone_id
	return Color("5f8fcc") if id=="dream_village" else Color(ROOMS.get(id,{}).get("tint","ffffff"))

func music() -> String:
	return {"dream_field":"deep","dream_thread":"","dream_curtain":"","dream_home":"","dream_well":"","dream_stairs":"breath","dream_house":"deep"}.get(story.world.zone_id,"dream")

func _thing(id: String, at: Vector2, act: Callable, reach := 24.0) -> void:
	things.append({"id":id,"at":at,"act":act,"reach":reach})

func _sprite(path: String, at: Vector2, frames := 1, frame := 0) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/%s.png" % path)
	sprite.hframes = frames
	sprite.frame = frame
	sprite.position = at
	sprite.offset = Vector2(0,-sprite.texture.get_height()/2.0)
	story.world.zone.get_node("Foreground").add_child(sprite)
	return sprite

func _body(art: String, at: Vector2, way: Vector2) -> Node2D:
	var body: Node2D = story.NPC.instantiate()
	body.configure(art,art)
	body.position = at
	story.world.zone.get_node("Foreground").add_child(body)
	body.look(way)
	return body

func _furnish(id: String) -> void:
	match id:
		"dream_village":
			for i in 7:
				var pen: Vector2 = [Vector2(188,352),Vector2(214,351),Vector2(244,351),Vector2(186,379),Vector2(216,379),Vector2(244,378),Vector2(230,365)][i]
				_sprite("investigation/donkey_%d" % (i%3),pen-Vector2(0,5+i%3*3))
			_thing("noon",Vector2(204,404),func(): await _pass("dream_noon",Vector2(280,240)),30)
			_thing("well",Vector2(424,376),func(): await _pass("dream_well",Vector2(192,70)),28)
			_thing("tower",Vector2(604,620),_low_door,28)
			_thing("house",Vector2(664,604),func(): await _pass("dream_house",Vector2(118,146)),26)
			_thing("rope",Vector2(736,466),_three_tugs,28)
			if randf()<.7 or not found("sandal"):
				walker = _body("sultan",[Vector2(560,452),Vector2(584,474),Vector2(612,470)][randi()%3],Vector2.RIGHT)
				walker_stage = 0
			if PAGES.all(func(page): return found(page[0])):
				# When there is nothing left to find, everybody comes to see you off.
				var crowd := ["hamad","umm_majid","maryam","saeed","salem","yousef","alya","juma"]
				for i in crowd.size(): watchers.append(_body(story.people[crowd[i]].art,Vector2(608+i%4*22+i/4*9,430-i/4*15),Vector2.DOWN))
			for i in 3:
				var child := _body(["girl_purple","mohammed","girl_orange"][i],Vector2(462+i*13,350-i%2*8),Vector2.UP)
				children.append(child)
		"dream_lamp": if not story.state.has("shape_lamp"): _thing("lamp",Vector2(246,146),func(): await _take("lamp","lamp"),26)
		"dream_drums": pass
		"dream_shirts": pass
		"dream_field":
			for i in 44:
				var body := _body(["diver_1","diver_2","diver_3","man_olive"][i%4],Vector2(150+i%11*66+i/11%2*30,96+i/11*52),Vector2.RIGHT)
				body.modulate = Color(.62,.86,.86)
				children.append(body)
		"dream_home":
			var mother := _sprite("npc/woman_red",Vector2(250,150),4,0)
			mother.vframes = 4
			mother.frame_coords = Vector2i(0,3)
			mother.scale = Vector2(4,4)
			mother.offset = Vector2(0,-12)
			_thing("mother",Vector2(236,154),_mother,40)
		"dream_noon":
			for i in 7:
				var angle := i*TAU/7
				var donkey := _sprite("investigation/donkey_%d" % (i%3),Vector2(280,140)+Vector2(cos(angle)*96,sin(angle)*48))
				donkey.flip_h = cos(angle)<0
				children.append(donkey)
			_thing("donkey",Vector2(280-96*.22,140+48*.97),func(): await _take("donkey","noon"),30)
			_thing("back",Vector2(280,264),func(): await _pass("dream_village",Vector2(204,412)),18)
			if shape=="donkey": _alya()
		"dream_well":
			_thing("back",Vector2(192,58),func(): await _pass("dream_village",Vector2(424,392)),16)
			_thing("boy",Vector2(192,690),_boy,30)
			if shape=="lamp": _lit_boy()
		"dream_stairs":
			_thing("back",Vector2(192,1354),func(): await _pass("dream_village",Vector2(590,630)),16)
			_thing("edge",Vector2(192,158),_fall,30)
		"dream_house":
			var wife := _sprite("deep/wife",Vector2(196,132),4)
			children.append(wife)
			_thing("wife",Vector2(190,136),_pour,34)
			_thing("back",Vector2(98,150),func(): await _pass("dream_village",Vector2(664,618)),12)

# ---- every frame

func _process(delta: float) -> void:
	if not active or not is_instance_valid(story.world.player): return
	clock += delta
	_cool = maxf(0,_cool-delta)
	var player: CharacterBody2D = story.world.player
	player.speed = {"small":54.0,"donkey":88.0}.get(shape,60.0)
	player.movement_enabled = free and not _busy and not story.world._transitioning and story.ui.mode==""
	story.world._touch.visible = story.touch() and free
	still = still+delta if player.position.distance_to(_moved)<.05 else 0.0
	_moved = player.position
	near = {}
	var best := INF
	for thing: Dictionary in things:
		var distance: float = player.position.distance_to(thing.at)
		if distance<thing.reach and distance<best:
			best = distance
			near = thing
	story.control.available = not near.is_empty()
	if is_instance_valid(_donkey) and shape=="donkey":
		_donkey.visible = true
		if absf(player.facing.x)>.1: _donkey.flip_h = player.facing.x>0
		_donkey.position.y = -roundf(absf(sin(clock*9))*2) if player.velocity.length()>5 else 0.0
	if free and not _busy: _live(delta,player)

func _live(delta: float, player: CharacterBody2D) -> void:
	match story.world.zone_id:
		"dream_village": _village(delta,player)
		"dream_drums": _drums(player)
		"dream_shirts":
			# The line of washing goes round. Each time there is one more bowl.
			if player.position.x>1180:
				player.position.x -= 520
				story.world.snap_camera()
				laps += 1
				if laps>=3: _find("shirts")
			if laps>=3 and laps<90 and player.position.x>1010:
				laps = 99
				story.sfx("creak",-14)
		"dream_curtain":
			if still>4.0 and room.open<=0:
				room.open = .01
				story.sfx("creak",-8)
				story.audio.force("deep")
				_find("curtain")
			if room.open>0: room.open = move_toward(room.open,1.0 if still>.2 else 0.0,delta*(.35 if still>.2 else 3.0))
			if room.open<=0: story.audio.release()
		"dream_thread":
			if player.position.distance_to(Vector2(706,330))<26:
				_find("thread")
				_pass("dream_field",Vector2(52,180))
		"dream_field":
			if player.position.x>700: _find("field")
			if player.position.x>860:
				player.position.x -= 660
				story.world.snap_camera()
		"dream_home":
			if clock>2 and fmod(clock,7.0)<delta and not room.quiet: story.sfx("calling",-9)
		"dream_scales":
			var on: bool = Rect2(148,130,60,44).has_point(player.position)
			var goal := 0.0
			if on: goal = -1.0 if shape!="donkey" else 1.0
			room.tip = move_toward(room.tip,goal,delta*1.4)
			if absf(room.tip)>.95 and not found("scales"):
				_find("scales")
				story.sfx("wood_step",-6)
		"dream_noon":
			for donkey: Sprite2D in children:
				if is_instance_valid(donkey): donkey.flip_h = player.position.x>donkey.position.x
		"dream_stairs":
			if player.position.y<260: _find("stairs")
		"dream_house":
			for wife: Sprite2D in children: wife.frame = int(clock*3)%4

func _village(delta: float, player: CharacterBody2D) -> void:
	for body: Node2D in watchers: body.look(player.position-body.position)
	# They only move when you are looking the other way.
	var here := 0
	for i in children.size():
		var child: Node2D = children[i]
		if not is_instance_valid(child): continue
		var gap: Vector2 = player.position-child.position
		if gap.length()<200 and gap.length()>22 and gap.normalized().dot(player.facing)>.35:
			child.position += gap.normalized()*delta*52
			child.look(gap)
		elif gap.length()<=24: here += 1
	if here==3:
		for child: Node2D in children: child.queue_free()
		children = []
		story.sfx("bubbles",-4)
	if is_instance_valid(walker) and not walker.walking():
		if walker.position.distance_to(player.position)<74:
			var path: Array = [[Vector2(560,474),Vector2(626,466)],[Vector2(690,466)],[Vector2(737,466)]]
			if walker_stage<3:
				var first: Array = path[walker_stage].duplicate()
				walker.go(first,58)
				walker_stage += 1
			else:
				_find("sandal")
				story.sfx("splash",-10)
				walker.queue_free()
		if is_instance_valid(walker) and not walker.walking(): walker.look(Vector2.RIGHT)

const BIG := [Vector2(150,92),Vector2(244,150),Vector2(306,86)]
var _last_drum := -1
var _played: Array = []
var _shown := 0.0

func _drums(player: CharacterBody2D) -> void:
	# The room plays three. Play them back, in the order they were given.
	if found("drums") and story.state.has("shape_drum"): return
	var at := -1
	for i in 3:
		if player.position.distance_to(BIG[i])<20: at = i
	if at!=_last_drum:
		_last_drum = at
		if at>=0:
			_beat(at)
			_played.append(at)
			if _played.size()>3: _played.pop_front()
			_shown = clock
			if _played==[0,1,2]: _take("drum","drums")
	if clock-_shown>5.0 and at<0:
		_shown = clock
		_played = []
		_echo()

func _echo() -> void:
	for i in 3:
		if not active or story.world.zone_id!="dream_drums" or _last_drum>=0: return
		_beat(i)
		await get_tree().create_timer(.55).timeout

func _beat(i: int) -> void:
	room.rings.append({"at":BIG[i],"age":0.0})
	story.audio.pitched("haul_drum",[.75,.95,1.2][i],-7)

# ---- what can be done

func input(event: InputEvent) -> bool:
	if not active or story.ui.mode!="": return false
	if event is InputEventKey and event.echo: return true
	if event.is_action_pressed("interact"):
		act()
		return true
	if event.is_action_pressed("menu"):
		wake()
		return true
	if event.is_action_pressed("notebook"):
		change()
		return true
	if (event is InputEventScreenTouch and event.pressed and not event.canceled) or (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT):
		if story.ui.MENU_BUTTON.grow(3).has_point(event.position):
			wake()
			return true
		if story.ui.NOTE_BUTTON.grow(3).has_point(event.position) and owned().size()>1:
			change()
			return true
	return false

func act() -> void:
	if not free or _busy or _cool>0 or story.world._transitioning: return
	_cool = .35
	if not near.is_empty():
		_busy = true
		story.world.player.velocity = Vector2.ZERO
		await near.act.call()
		if active: story.ui.hide_words()
		_busy = false
		return
	match shape:
		"drum":
			story.audio.pitched("haul_drum",.85,-6)
			_answer_drum()
		"donkey": story.audio.pitched("creak",1.7,-6)
		"lamp": story.sfx("pearl",-18)

func change() -> void:
	if not free or _busy or _cool>0: return
	_cool = .3
	var mine := owned()
	_become(mine[(mine.find(shape)+1)%mine.size()])

func _become(next: String, quietly := false) -> void:
	var player: CharacterBody2D = story.world.player
	shape = next
	if not quietly: story.sfx("bubbles",-12)
	player.appearance.scale = Vector2(.62,.62) if shape=="small" else Vector2.ONE
	player.appearance.visible = shape!="donkey"
	if is_instance_valid(_donkey): _donkey.queue_free()
	if shape=="donkey":
		_donkey = Sprite2D.new()
		_donkey.texture = load("res://assets/investigation/donkey_1.png")
		_donkey.offset = Vector2(0,-11)
		player.add_child(_donkey)
	if not active: return
	if story.world.zone_id=="dream_noon" and shape=="donkey": _alya()
	if story.world.zone_id=="dream_well" and shape=="lamp": _lit_boy()

func _pass(zone: String, at: Vector2) -> void:
	_busy = true
	story.world.player.movement_enabled = false
	story.sfx("bubbles",-12)
	await story.world._fade_to(1,.35).finished
	_install(zone,at)
	await story.world._fade_to(0,.5).finished
	_busy = false
	arrived()

func _take(what: String, page: String) -> void:
	_busy = true
	things = things.filter(func(thing): return not thing.id in [what])
	story.state.set_flag("shape_"+what)
	_find(page)
	story.sfx("pearl",-5)
	await get_tree().create_timer(.5).timeout
	_become(what)
	story.ui.notify({"lamp":"I had a lamp.","small":"I was small.","drum":"I was a drum.","donkey":"I was a donkey."}[what])
	_busy = false

func _three_tugs() -> void:
	for i in 3:
		story.sfx("tug",-6)
		await get_tree().create_timer(.45).timeout
	_busy = false
	wake()

func _low_door() -> void:
	if shape!="small":
		story.sfx("knock",-9)
		await get_tree().create_timer(.5).timeout
		return
	await _pass("dream_stairs",Vector2(192,1336))

func _mother() -> void:
	# The voice at the door goes a long way off, and then there is only the sea in your own ears.
	room.quiet = true
	story.audio.silence()
	story.sfx("heart",-6)
	await get_tree().create_timer(1.6).timeout
	if not story.state.has("shape_small"): await _take("small","home")
	_find("home")

func _alya() -> void:
	for thing: Dictionary in things:
		if thing.id=="alya": return
	var alya := _body("alya",Vector2(280,132),Vector2.DOWN)
	alya.modulate = Color(1,1,1,.0)
	alya.create_tween().tween_property(alya,"modulate:a",1.0,2.0)
	_thing("alya",Vector2(280,140),func():
		alya.look(story.world.player.position-alya.position)
		story.sfx("whistle",-14)
		await story.speak("alya:night","There you are. Sit down. It's only noon."),28)

func _lit_boy() -> void:
	if children.size(): return
	children.append(_body("boy_cream",Vector2(192,686),Vector2.DOWN))
	children[0].modulate = Color(.7,.95,.95)

func _boy() -> void:
	if shape!="lamp":
		story.sfx("tug",-8)
		await get_tree().create_timer(.4).timeout
		story.sfx("tug",-10)
		await get_tree().create_timer(.6).timeout
		return
	await story.speak("rashid","Thirty-eight, thirty-nine, forty. Is Hamad still hiding?")
	if not found("well"): await story.speak("rashid","He always hides in the same place. I let him win. Don't tell him. It's Rashid's turn next, and that's me.")
	else: await story.speak("rashid","Then I'll count again.")
	_find("well")
	story.ui.hide_words()

func _pour() -> void:
	if cups>=3:
		story.sfx("pour",-14)
		await get_tree().create_timer(.6).timeout
		return
	cups += 1
	room.cups = cups
	story.sfx("pour",-7)
	await get_tree().create_timer(1.1).timeout
	if cups==3:
		_find("house")
		story.sfx("three",-6)
		await get_tree().create_timer(1.4).timeout

func _fall() -> void:
	_find("stairs")
	free = false
	story.audio.silence()
	await get_tree().create_timer(.7).timeout
	free = true
	_busy = false
	wake()

## The one thing down here that hears a drum is the people who used to haul to it.
func _answer_drum() -> void:
	if story.world.zone_id=="dream_field":
		_busy = true
		await get_tree().create_timer(.8).timeout
		if not active: return
		for body: Node2D in children: body.look(story.world.player.position-body.position)
		story.audio.silence()
		await get_tree().create_timer(2.6).timeout
		if not active: return
		for body: Node2D in children: if is_instance_valid(body): body.look(Vector2.RIGHT)
		story.audio.release()
		_find("field")
		_busy = false
	elif story.world.zone_id=="dream_village" and is_instance_valid(walker) and walker.position.distance_to(story.world.player.position)<130:
		_busy = true
		await get_tree().create_timer(.9).timeout
		walker.look(story.world.player.position-walker.position)
		await get_tree().create_timer(1.2).timeout
		room.face = 1.0
		_find("sandal")
		await get_tree().create_timer(2.2).timeout
		room.face = 0.0
		if is_instance_valid(walker): walker.queue_free()
		story.sfx("bubbles",-6)
		_busy = false

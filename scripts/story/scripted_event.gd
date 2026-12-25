extends RefCounted
## One configured arrival/dispersal event. No schedules, AI or player-controller dependencies.
const NPC := preload("res://scenes/npc/npc.tscn")
var config: Dictionary
var state: RefCounted
var world: Node2D
var actors: Dictionary = {}
var boat: AnimatedSprite2D
var notice_pending := false
var speaker := ""

func started() -> bool:
	return state.events.get(config.id+".started",false)

func completed() -> bool:
	return state.events.get(config.id+".completed",false)

func transition(from: String, to: String) -> void:
	var target: Dictionary = world._read_zone(to)
	if state.clock!=null and (from==state.clock.config.home or to==state.clock.config.home): return
	if from=="village" and target.kind=="courtyard": state.entered[to] = true
	if to=="village" and state.entered.has(from) and not state.houses.has(from):
		state.houses[from] = true
		if state.houses.size()==1 and not started(): state.discover(config.first_house_discovery)

func tick(delta: float, active: bool) -> bool:
	if active:
		state.elapsed += delta
		if not started() and (state.houses.size()>=int(config.houses) or state.elapsed>=float(config.fallback_seconds)):
			state.events[config.id+".started"] = true
			notice_pending = true
			if world.zone_id=="village": install()
		if started() and not completed(): state.arrival = minf(float(config.arrival_seconds),state.arrival+delta)
		if completed(): state.dispersal = minf(float(config.dispersal_seconds),state.dispersal+delta)
	if world.zone_id=="village" and started():
		pose(delta)
		var center := point(config.observation_at)
		if active and state.arrival>=float(config.arrival_seconds) and world.player.position.distance_to(center)<float(config.observation_radius):
			state.discover(config.observation_discovery)
		if active and notice_pending:
			notice_pending = false
			return not state.has_discovery(config.observation_discovery)
	return false

func install() -> void:
	for actor: Node2D in actors.values():
		if is_instance_valid(actor):
			actor.hide()
			actor.queue_free()
	actors.clear()
	if is_instance_valid(boat):
		boat.hide()
		boat.queue_free()
	boat = null
	if world.zone_id!="village" or not started(): return
	if not completed() and not state.has_discovery(config.observation_discovery):
		notice_pending = true
	boat = AnimatedSprite2D.new()
	var frames := SpriteFrames.new()
	for i in range(4): frames.add_frame("default",load("res://assets/environment/dhow_%d.png" % i))
	frames.set_animation_speed("default",1.6)
	boat.sprite_frames = frames
	boat.offset.y = -frames.get_frame_texture("default",0).get_height()*.5
	world.zone.get_node("Foreground").add_child(boat)
	boat.play()
	for data: Dictionary in config.actors:
		if completed() and state.dispersal>=float(config.dispersal_seconds) and not data.get("stay",false): continue
		if data.id == "sailor" and float(state.environment.get("sailor_walk",0)) >= 1: continue
		var actor := NPC.instantiate()
		actor.configure(data)
		actors[data.id] = actor
		world.zone.get_node("Foreground").add_child(actor)
	pose(0)

func pose(delta: float) -> void:
	var progress := clampf(state.arrival/float(config.arrival_seconds),0,1)
	if is_instance_valid(boat): boat.position = point(config.boat.from).lerp(point(config.boat.at),smoothstep(0,1,progress)).round()
	var remaining: Array[String] = []
	for id: String in actors:
		var actor: Node2D = actors[id]
		if not is_instance_valid(actor): continue
		var data: Dictionary = actor.definition
		if id == "sailor" and float(state.environment.get("sailor_walk",0)) > 0: continue
		var points: Array = [data.from]
		points.append_array(data.get("via",[]))
		points.append(data.at)
		var at := path_at(points,progress)
		if completed():
			points = [data.at]
			points.append_array(data.after)
			var amount := clampf((state.dispersal-float(posmod(hash(id),5)))/maxf(1,float(config.dispersal_seconds)-4),0,1)
			at = path_at(points,amount)
			if state.dispersal>=float(config.dispersal_seconds) and not data.get("stay",false):
				actor.queue_free()
				remaining.append(id)
				continue
		actor.speaking = speaker==id
		var look: Vector2 = world.player.position if actor.speaking or completed() else point(config.actors[0].at)
		actor.pose(at,look,delta)
	for id in remaining: actors.erase(id)

static func point(values: Array) -> Vector2:
	return Vector2(values[0],values[1])

static func path_at(points: Array, progress: float) -> Vector2:
	var total := 0.0
	for i in range(points.size()-1): total += point(points[i]).distance_to(point(points[i+1]))
	var distance := progress*total
	for i in range(points.size()-1):
		var a := point(points[i])
		var b := point(points[i+1])
		var length := a.distance_to(b)
		if distance<=length: return a.lerp(b,distance/maxf(length,.001))
		distance -= length
	return point(points[-1])

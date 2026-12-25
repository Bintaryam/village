extends Node2D
## Gulls come and go. One that is frightened leaves for good, facing where it is going, over the roofs.
## Others arrive now and then from beyond the edge of the view, and never land where somebody is standing.
const PERCHES := [Vector2(375,238),Vector2(388,234),Vector2(457,387),Vector2(592,497),Vector2(604,503),Vector2(696,458),Vector2(305,539),
	Vector2(640,560),Vector2(668,628),Vector2(712,640),Vector2(520,470),Vector2(655,540),Vector2(540,560),Vector2(480,330)]
enum { STAND, LEAVE, ARRIVE, PASS }
var world: Node2D
var gulls: Array[Dictionary] = []
var light := 0.0
var clock := 0.0
var _next := 6.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	z_index = 12
	_rng.randomize()
	var spots := PERCHES.duplicate()
	for i in range(spots.size()-1,0,-1):
		var j := _rng.randi_range(0,i)
		var keep: Vector2 = spots[i]
		spots[i] = spots[j]
		spots[j] = keep
	for i in _rng.randi_range(2,6):
		if spots[i].distance_to(world.player.position)>60: _add(STAND,spots[i])

func _add(state: int, at: Vector2) -> Dictionary:
	var gull := {"state":state,"at":at,"high":0.0,"vel":Vector2.ZERO,"face":1.0 if _rng.randf()<.5 else -1.0,"goal":at,"phase":_rng.randf()*9,"nerve":_rng.randf_range(26,44),"turn":_rng.randf_range(2,9)}
	gulls.append(gull)
	return gull

func view() -> Rect2:
	var back := get_viewport().canvas_transform.affine_inverse()
	return Rect2(back*Vector2.ZERO,back.basis_xform(Vector2(384,216)))

func _startle(gull: Dictionary, from: Vector2) -> void:
	gull.state = LEAVE
	var away := signf(gull.at.x-from.x)
	if away==0: away = gull.face
	gull.face = away
	gull.vel = Vector2(away*22,0)

func _process(delta: float) -> void:
	delta = minf(delta,.05)
	clock += delta
	var hour := fmod(world.story.clock.minutes,1440)/60.0
	light = maxf(smoothstep(17.8,19.3,hour),1.0-smoothstep(5,6.2,hour))
	var walkers: Array = [world.player.position]
	for body in world.story.npcs.values():
		if is_instance_valid(body) and body.walking(): walkers.append(body.position)
	for gull: Dictionary in gulls:
		match gull.state:
			STAND:
				gull.turn -= delta
				if gull.turn<0:
					gull.turn = _rng.randf_range(3,11)
					gull.face *= -1
				for feet: Vector2 in walkers:
					if feet.distance_to(gull.at)<gull.nerve: _startle(gull,feet)
				if light>.55: _startle(gull,gull.at-Vector2(gull.face,0))
			LEAVE:
				gull.vel.x = move_toward(gull.vel.x,gull.face*92,delta*90)
				gull.vel.y = move_toward(gull.vel.y,-14,delta*12)
				gull.high += delta*(26+absf(gull.vel.x)*.22)
				gull.at += gull.vel*delta
			PASS:
				gull.at += gull.vel*delta
			ARRIVE:
				# A straight glide that slows into the last few steps, always moving forwards.
				var left: float = absf(gull.goal.x-gull.at.x)
				var pace := clampf(left*1.5,16,78)
				var step := minf(pace*delta,left)
				gull.at.y = move_toward(gull.at.y,gull.goal.y,absf(gull.goal.y-gull.at.y)*step/maxf(left,.01))
				gull.at.x += gull.face*step
				gull.high = minf(gull.high,left*.42)
				for feet: Vector2 in walkers:
					if feet.distance_to(gull.goal)<gull.nerve+14: gull.state = LEAVE
				if left<.4 and gull.state==ARRIVE:
					gull.high = 0
					gull.state = STAND
	var seen := view().grow(40)
	gulls = gulls.filter(func(gull): return gull.state in [STAND,ARRIVE] or seen.has_point(gull.at-Vector2(0,gull.high)))
	_next -= delta
	if _next<0:
		_next = _rng.randf_range(7,19)
		if light<.3: _arrive() if _rng.randf()<.6 else _pass()
	queue_redraw()

func _arrive() -> void:
	if gulls.size()>=6: return
	var goal: Vector2 = PERCHES[_rng.randi_range(0,PERCHES.size()-1)]
	if goal.distance_to(world.player.position)<80: return
	for gull: Dictionary in gulls:
		if gull.goal.distance_to(goal)<10: return
	var box := view()
	var side := 1.0 if _rng.randf()<.5 else -1.0
	var gull := _add(ARRIVE,Vector2((minf(box.position.x,goal.x)-60) if side>0 else (maxf(box.end.x,goal.x)+60),goal.y+_rng.randf_range(-24,24)))
	gull.face = side
	gull.goal = goal
	gull.high = 70.0

func _pass() -> void:
	var box := view()
	var side := 1.0 if _rng.randf()<.5 else -1.0
	for i in _rng.randi_range(1,3):
		var gull := _add(PASS,Vector2((box.position.x-20-i*17) if side>0 else (box.end.x+20+i*17),box.position.y+_rng.randf_range(100,200)+i*9))
		gull.face = side
		gull.high = 64.0+i*5
		gull.vel = Vector2(side*_rng.randf_range(46,58),_rng.randf_range(-3,3))

func _draw() -> void:
	for gull: Dictionary in gulls: _gull(gull)

func _gull(gull: Dictionary) -> void:
	var ink := 1.0-light*.6
	var white := Color("fff3d8")*Color(ink,ink,minf(1,ink*1.1))
	var grey := Color("7d8486")*Color(ink,ink,ink)
	var beak := Color("d08a3c")
	var f: float = gull.face
	var ground: Vector2 = gull.at.round()
	var at: Vector2 = ground-Vector2(0,roundf(gull.high))
	var shade := clampf(1-gull.high/90.0,.15,1)
	_block(ground,f,-3,1,int(7*shade),1,Color(.2,.14,.1,.24*shade))
	if gull.state==STAND:
		var peck: bool = sin(clock*1.7+gull.phase)>.93
		_block(at,f,-1,0,1,2,beak)
		_block(at,f,1,0,1,2,beak)
		_block(at,f,-4,-3,7,3,white)
		_block(at,f,-5,-3,5,2,grey)
		_block(at,f,-6,-2,2,1,Color("3a3f42"))
		var y := -1 if peck else -6
		_block(at,f,2,y,3,3,white)
		_block(at,f,3,y,1,1,Color("2c2f31"))
		_block(at,f,5,y+1,2,1,beak)
		return
	# Level body, head first. The wings beat when it climbs and lie flat when it glides.
	var beat := sin(clock*(15 if gull.state==LEAVE else 5)+gull.phase)
	if gull.state==ARRIVE and gull.high>8: beat = .35+.12*sin(clock*2+gull.phase)
	_block(at,f,-4,-4,8,2,white)
	_block(at,f,-6,-4,2,1,grey)
	_block(at,f,3,-5,3,2,white)
	_block(at,f,6,-4,2,1,beak)
	_block(at,f,4,-5,1,1,Color("2c2f31"))
	var lift := roundf(beat*5)
	for i in 4:
		var y := roundf(-4-lift*(i+1)/4.0)
		_block(at,f,-1-i,int(y),3,1,white if i<3 else Color("3a3f42"))
		_block(at,f,0-i,int(y)+1,2,1,grey)

func _block(at: Vector2, side: float, x: int, y: int, w: int, h: int, colour: Color) -> void:
	draw_rect(Rect2(at.x+(x if side>0 else -x-w),at.y+y,w,h),colour)

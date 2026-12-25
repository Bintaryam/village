extends Node2D
## Save the current beat and its consequence together. Reload replays only its visuals.
const SURFACE := preload("res://scripts/story/sea_surface.gd")
const WATER := preload("res://assets/investigation/open_water.png")
const PERSON := preload("res://assets/investigation/presence.png")
const CHANGE := preload("res://assets/investigation/transformation.png")
const BOAT := preload("res://assets/environment/dhow_0.png")
const CREW := [preload("res://assets/npc/diver_1.png"),preload("res://assets/npc/diver_2.png"),preload("res://assets/npc/diver_3.png")]
const POINTS := {"final_juma":[157,154],"final_bilal":[216,169],"final_majid":[273,154],"rescue_point":[334,160],"final_exit":[83,160]}
const TIMES := [0,4.5,3.4,4.6,3.4,3.0,6.0,8.0,8.0,8.0,5.0,3.2]
const FLAGS := ["","followed","theft","pearl_spent","transformation_completed","collapse","trapped","incident_one","incident_two","incident_three","last_image","title","game_completed"]
var story: Node2D
var cinematic := false
var stage := 0
var elapsed := 0.0
var drift := Vector2.ZERO
var had_pad := false

func active() -> bool:
	return story.world.zone_id=="final_sea"

func flag(id: String) -> bool:
	return story.state.events.get(id,false)

func has_pearl() -> bool:
	return story.state.environment.get("pearl_cache",false) and not flag("theft") and not flag("pearl_spent")

func ready_to_cross() -> bool:
	return has_pearl() and story.state.has_discovery("merchant_clue")

func on_zone() -> void:
	var world: Node2D = story.world
	stage = 0
	cinematic = false
	story.ui.cinematic = false
	world.player.show()
	world._camera.offset = Vector2.ZERO
	z_index = 6
	queue_redraw()
	if active():
		var water := SURFACE.new()
		water.z_index = -1
		world.zone.add_child(water)
		for id: String in POINTS:
			var label := "Call over the rail"
			if id=="rescue_point": label = "Reach for Juma"
			if id=="final_exit": label = "Return to the village"
			story.investigations.set_point(id,POINTS[id],label,false)
		var saved := clampi(int(story.state.environment.get("last_beat",0)),0,12)
		if saved>0: begin(saved)
	elif world.zone_id=="village" and ready_to_cross():
		story.investigations.set_point("final_enter",[722,463],"Call Juma with the pearl",false)

func tick() -> void:
	if active() and not stage and not story.world._transitioning and story.ui.mode=="" and story.world.player.position.x<90: leave()

func interact(id: String) -> bool:
	if id=="final_enter" and ready_to_cross():
		story.foundation.confirm("final_crossing","Enter the water to find Juma?")
		return true
	if not active() or stage: return false
	if id=="final_exit": leave()
	elif id=="rescue_point":
		if not story.state.has_discovery("final_juma"): story.ui.notify("That whistle again. Near the first pair of posts, back along the rail.")
		else: begin(1)
	elif id in POINTS:
		story.state.discover(id)
		story.ui.notify(story.state.definitions[id].summary)
	else: return false
	return true

func enter() -> void:
	var world: Node2D = story.world
	if world._transitioning or not ready_to_cross() or world.zone_id!="village" or world.player.position.distance_to(Vector2(722,463))>28: return
	world._transitioning = true
	world.player.movement_enabled = false
	story.audio.fade_village()
	await world._fade_to(1,.45).finished
	world.open_zone("final_sea")
	world.player.movement_enabled = false
	story.state.events.final_sea_entered = true
	story.state.discover("final_sea_visit")
	await world._fade_to(0,.5).finished
	world._transitioning = false
	world.player.movement_enabled = true
	story.save_checkpoint()

func leave() -> void:
	var world: Node2D = story.world
	if not active() or stage or world._transitioning: return
	world._transitioning = true
	world.player.movement_enabled = false
	await world._fade_to(1,.35).finished
	world._install_zone(world._read_zone("village"),Vector2(704,465))
	world.player.movement_enabled = false
	await world._fade_to(0,.35).finished
	world._transitioning = false
	world.player.movement_enabled = true
	story.save_checkpoint()

func begin(number: int) -> void:
	if stage or not active(): return
	had_pad = story.world._touch.visible
	story.world._transitioning = true
	story.world.player.movement_enabled = false
	story.world.player.position = Vector2(331,161)
	story.ui.toast_time = 0
	story.ui.mode = "ending"
	story.ui.cinematic = true
	cinematic = true
	advance(number)

func advance(number: int) -> void:
	var world: Node2D = story.world
	stage = number
	elapsed = 0
	drift = Vector2.ZERO
	world._camera.offset = Vector2.ZERO
	world._touch.visible = had_pad and stage==6
	world.player.visible = stage<6
	if stage>=6: world.zone.get_node("Ground").texture = WATER
	story.state.environment.last_beat = stage
	story.state.events[FLAGS[stage]] = true
	if stage==3: story.state.discover("lost_light")
	if stage==5: story.play("collapse",-10)
	if stage in [1,7,8,9]: story.play("cry",-16)
	story.foundation.save_at("final_sea",Vector2(331,161))
	queue_redraw()
	if stage==12:
		story.ui.mode = ""
		world._transitioning = false
		story.ui.cinematic = false
		cinematic = false
		world._touch.visible = had_pad
		# A restored cinematic already locked movement before the credits panel.
		story._touch_was_visible = had_pad
		story.foundation.show_credits()

func _process(delta: float) -> void:
	if not cinematic or not story.foundation.focused: return
	elapsed += minf(.1,delta)
	if stage==6:
		var direction: Vector2 = story.world.player.movement_input.read_direction()
		drift = (drift+direction*delta*45).move_toward(Vector2.ZERO,delta*16).limit_length(20)
		story.world._camera.offset = (drift*.45).round()
	if elapsed>=TIMES[stage]: advance(stage+1)
	queue_redraw()

func caption(words: String) -> void:
	draw_rect(Rect2(139,65,362,25),Color("10242cde"))
	draw_string(ThemeDB.fallback_font,Vector2(143,82),words,HORIZONTAL_ALIGNMENT_CENTER,354,11,Color("fff1d9"))

func swimmer(at: Vector2, hero := false) -> void:
	var bob := roundf(sin(elapsed*2+at.x)*1.4)
	at.y += bob
	if hero:
		draw_texture_rect_region(story.world.player.appearance.sprite.texture,Rect2(at-Vector2(8,12),Vector2(16,13)),Rect2(0,0,16,13))
	else:
		draw_texture(SURFACE.SWIMMERS[int(elapsed*2+at.x)%3],at-Vector2(8,8))
	draw_rect(Rect2(at.x-10,at.y,20,1),Color("95c4bb"))

func incident(index: int, t: float) -> void:
	var shade: Color = [Color("ebb480"),Color("8493be"),Color("bddee0")][index]
	draw_texture_rect_region(WATER,Rect2(118,30,404,260),Rect2(0,0,404,260),shade)
	var boat := Vector2(314+index*5,131+round(sin(t*24)*(2+7*t)))
	if index==0: boat.y += 111*smoothstep(.39,.81,t)
	draw_texture_rect(BOAT,Rect2(boat-Vector2(106,79),Vector2(212,158)),false,shade)
	for i in 3:
		var x := boat.x-40+i*38
		draw_texture_rect_region(CREW[(index+i)%3],Rect2(x,boat.y+19,16,24),Rect2(0,24*((i+index)%3),16,24),shade)
	if index>0 and t>.35:
		draw_texture_rect_region(CHANGE,Rect2(398-70*t,176,32,32),Rect2(160,0,32,32),shade)
	for i in 53:
		var y := 194+i%13*5-roundi(t*67) if index==0 else 193+i%13*5
		draw_rect(Rect2(128+(i*51+int(t*166))%384,y+round(6*sin(i+t*22)),8+i%21,1+i%2),Color("8db7b7b8"))
	if index==1:
		for i in 88:
			var drop := Vector2(132+i*57%380,50+fmod(i*41+t*512,220))
			draw_line(drop,drop+Vector2(-3,7),Color("c8e6ea80"))
	if index==0 and t>.47: draw_texture_rect_region(WATER,Rect2(128,202-70*t,384,140),Rect2(0,165,384,140),shade)
	caption(["Later, at dusk   ·   “Someone’s calling! Over there!”","Another voyage   ·   “Stay back. It could be Bu Darya.”","“I know that voice. Bu Darya!”"][index])
	draw_rect(Rect2(112,20,430,290),Color(0,0,0,maxf(1-t*9,smoothstep(.71,.82,t))))

func _draw() -> void:
	if not stage: return
	if stage>=11:
		draw_rect(Rect2(112,20,430,290),Color("0c2029"))
		draw_string(ThemeDB.fallback_font,Vector2(128,161),"R E D   I S L A N D",HORIZONTAL_ALIGNMENT_CENTER,384,19,Color("f1d4a0",minf(1,elapsed)))
		return
	var t: float = elapsed/TIMES[stage]
	if stage in [7,8,9] and t<.82:
		incident(stage-7,t)
		return
	if stage<=5:
		var at := Vector2(365,129)
		if stage==1:
			at += Vector2(9,36)*(1-smoothstep(.0,.46,t))
			caption("Khalfan   ·   “I heard you went to the merchant’s.”" if t<.48 else "“I know how to reach him. Give me the pearl.”")
		if stage==2:
			at.x -= 34*sin(PI*t)
			caption("“No, Khalfan. I can do it.”" if t<.47 else "“Let go of my hand!”")
		if stage==3: caption("“My love. Come up.”" if t<.6 else "Juma   ·   “He’s leaving us again.”")
		if stage==4: caption("Juma   ·   “He sank our dhow. He heard us calling.”")
		if stage==5: at+=Vector2(86*t,-22*t+sin(PI*t)*18)
		var frame := clampi(int(t*6),0,5) if stage==4 else (5 if stage==5 else 0)
		draw_texture_rect_region(CHANGE,Rect2(at.round(),Vector2(32,32)),Rect2(frame*32,0,32,32),Color(1,1,1,1-t if stage==5 else 1.0))
		if stage<=3:
			var pearl := Vector2(338,151)
			if stage==2: pearl.x+=37*smoothstep(.48,.95,t)
			if stage==3: pearl = Vector2(375,151).lerp(Vector2(420,121),smoothstep(.0,.5,t))
			if stage<3 or t<.53: draw_circle(pearl,3,Color("ffe9bb"))
			var freed := smoothstep(.42,1,t) if stage==3 else 0.0
			draw_texture(PERSON,Vector2(406+65*freed,104-22*freed),Color(1,1,1,.84*(1-freed)))
	if stage>=5:
		var edge := roundf(388-270*t) if stage==5 else 108.0
		if stage==5: draw_texture_rect_region(WATER,Rect2(edge,142,512-edge,48),Rect2(edge,142,512-edge,48))
		if stage==5:
			for i in 10:
				draw_rect(Rect2(edge+i*5,145+i*7%33,4,8),Color("b38758"))
			if edge<331:
				story.world.player.hide()
				swimmer(Vector2(331,167),true)
		else:
			swimmer(Vector2(331,164)+drift.round(),true)
			for i in maxi(0,mini(3,stage-6))*3:
				var arrival := 12*(1-smoothstep(.82,.95,t)) if stage<=9 and i/3==stage-7 else 0.0
				swimmer(Vector2(183+i*32,130+i*23%81+arrival))
			if stage==10: draw_rect(Rect2(112,20,430,290),Color(.04,.12,.16,smoothstep(.4,1,t)))

extends "res://scripts/story/kit.gd"
## The dock, the dark, and three ways a rope can end.
const SURFACE := 40.0
var met: Dictionary = {}

func rehearse(_index: int) -> void:
	pass

func rehearse_whole() -> void:
	for key in ["hold_maryam","hold_umm","hold_hamad","hold_saeed","hamad_truth","message_bilal","message_majid"]: mark(key)
	mark("told_maryam",1)
	mark("told_umm",1)

func cast(zone: String) -> Array:
	var out := []
	if s.state.phase!="d3_dusk": return out
	if zone=="village": out.append(person("khalfan",704,466,the_offer,true,Vector2.LEFT))
	if zone=="pearl_family": out.append(person("salem",180,128,fever,false,Vector2.DOWN,true))
	return out

func spots(zone: String) -> Array:
	var out := []
	if s.state.phase!="d3_dusk": return out
	if zone=="dates_sleep": out.append(bed("If I lay down now I'd never get up again."))
	if zone=="village":
		out.append_array(s.chapters[0].landmarks())
	return out

func objective() -> String: return "Khalfan is waiting at the end of the dock" if s.state.phase=="d3_dusk" else ""
func thoughts() -> Array: return ["Salem swore he'd be here. He'd be at home, if he isn't. The house just north of the dock."] if s.state.phase=="d3_dusk" else []
func goals() -> Array: return [{"zone":"village","at":at(704,466)}] if s.state.phase=="d3_dusk" else []
func tick(_zone: String, _where: Vector2) -> void: pass

# ---------------------------------------------------------------- before

func fever() -> void:
	mark("saw_salem")
	await tell("Salem was on his mat with his eyes open. I put my hand on his forehead. It was like touching a kettle.")
	await read(["salem|Thani? Is it time? I'm getting up. I'm up."])
	await tell("He wasn't up. There was a coffee cup by the mat, still warm. Somebody had folded his scarf.")
	await read(["salem|Khalfan came. He put his hand on my head. He said..."])
	await wait(1.0)
	await tell("I knew what he'd said.")

func the_offer() -> void:
	cam(["khalfan","thani"])
	face("khalfan","thani")
	s.audio.silence()
	await read(["thani|Where's Salem?","khalfan|The fever's back.","khalfan:soft|I'll take his place."])
	await wait(1.4)
	if flag("saw_salem"): await tell("It was the kindest thing I'd ever heard him say. I'd heard him say it before. We both had.")
	while true:
		var options := ["Give him the rope","What does it cost?","Did you do this to Salem?","Not yet"]
		if s.knows("since_six") and not flag("asked_who"): options.append("It isn't Juma who calls me.")
		var pick := await ask(options)
		if pick==4:
			mark("asked_who")
			await wait(1.0)
			await read(["khalfan|No.","thani|You let me think it was.","khalfan:soft|You'd have gone down for Juma. You'd have gone down for him. I didn't know which was kinder, so I said nothing. I'm very good at that."])
			continue
		if pick==0: break
		if pick==3:
			await say("khalfan","There's light for a little while.")
			return
		if pick==1:
			if flag("hamad_truth"): await read(["thani|Hamad says the sea doesn't give. He says it trades.","khalfan|Hamad's right.","thani|So what does it take, for Juma?","khalfan|Whoever's on the other end.","thani|You mean you.","khalfan:soft|I'm on the other end of nothing, Thani. I've told you that."])
			else: await read(["khalfan|It costs somebody. It always does.","thani|Who?","khalfan:soft|Not Juma. I promise you that. Not Saeed."])
		if pick==2: await read(["khalfan|He's got a fever. He gets them. He'll be better by morning.","khalfan:soft|I put a cup by his mat. I wouldn't hurt Salem. I'd do anything for Salem."])
	if int(s.state.flags.get("told_maryam",0))==1: await say("khalfan","You told Maryam. She came to the gate, and she looked at me, and she gave me back my cup. I'd rather she'd thrown it.")
	elif flag("message_majid"): await say("khalfan","You told the old woman. She sent me rice. RICE, Thani.")
	else: await say("khalfan","You didn't tell the families. You saw their faces, and you couldn't. So you do know. A little.")
	await read(["khalfan|Rope round your waist. Juma taught you that. I can see him in it.","khalfan|When you've got him, pull three times.","thani|And you'll bring us up.","khalfan:soft|I've got you."])
	await tell("He said it exactly the way he'd said it the first time. I think he'd meant it the first time.")
	await fade(1,1.2)
	await _descent()

# ---------------------------------------------------------------- down

func _descent() -> void:
	met = {}
	remove("khalfan")
	s.dive.start("deep",{"night":.85})
	s.dive.light_on = true
	s.dive.light = s.dive.pos+Vector2(12,2)
	s.dive.allow_haul = false
	s.audio.release()
	s.audio.restart("under")
	sfx("splash",-5)
	await fade(0,1.2)
	s.dive.control = true
	s.ui.notify("Down.")
	while s.dive.pos.y<560:
		_carry_light()
		s.dive.breath = 1-clampf(s.dive.pos.y/560,0,1)*.93
		await get_tree().process_frame
	s.dive.control = false
	sfx("heart",-2)
	await _tween("breath",0.0,1.2)
	sfx("bubbles",-5)
	s.dive.breathing = false
	await _tween("closing",1.0,1.4)
	await wait(1.2)
	await tell("The song ran out. I waited to drown.")
	await wait(1.0)
	await tell("It didn't come. It was like waiting for a step that isn't there.")
	quiet()
	s.dive.tint = 1
	s.dive.upright = true
	s.dive.breath = 1
	s.dive.pos = at(170,712)
	s.dive.light = s.dive.pos+Vector2(12,2)
	s.dive._string()
	s.dive.anchor = at(170,-16)
	s.dive.view = s.dive._aim()
	s.dive.juma_on = true
	music("deep")
	await _tween("closing",0.0,2.4)
	await tell("There were so many of them. They stood in the water the way palms stand in a field. Every one had the end of a rope.")
	await tell("From somewhere below them, I could hear somebody singing to himself.")
	quiet()
	_people()
	s.dive.allow_haul = false
	while true:
		s.dive.control = true
		var id := await _next()
		s.dive.control = false
		if id=="juma": break
		met[id] = true
		s.dive.look = PLACES[id][0]+at(8,0)
		s.dive.near_up = true
		_slide_to(PLACES[id][0]+at(22,6),.7)
		s.dive.face = -1
		await wait(.8)
		await _meet(id)
		quiet()
		s.dive.look = null
		s.dive.near_up = false
		await wait(.5)
		_people()
	await _juma()

func _carry_light() -> void:
	s.dive.light = s.dive.light.lerp(s.dive.pos+Vector2(s.dive.face*12,3),.2)

func _next() -> String:
	var got := [""]
	var catch := func(id: String): got[0] = id
	s.dive.used.connect(catch)
	while got[0]=="":
		_carry_light()
		await get_tree().process_frame
	s.dive.used.disconnect(catch)
	return got[0]

const PLACES := {"stranger":[Vector2(268,780),"An old man"],"captain":[Vector2(150,890),"The captain"],"bilal":[Vector2(390,880),"Obaid"],"majid":[Vector2(276,1000),"Majid"],"juma":[Vector2(566,1010),"Juma"],"sultan":[Vector2(664,900),"A man with one sandal"]}

func _people() -> void:
	s.dive.points = []
	for id: String in PLACES:
		if id!="sultan" and not met.has(id): s.dive.points.append({"id":id,"at":PLACES[id][0],"label":PLACES[id][1]})
	_bodies()

func _bodies() -> void:
	# Give each of them a body near where they speak.
	var kinds := {"stranger":2,"captain":1,"bilal":0,"majid":0,"sultan":0}
	s.dive.men = s.dive.men.filter(func(man): return not man.has("name"))
	for id: String in kinds: s.dive.men.append({"at":PLACES[id][0],"far":false,"kind":kinds[id],"phase":1.0,"name":id})

func _meet(id: String) -> void:
	match id:
		"stranger":
			await read(["stranger|You, with the lamp. Is Julfar still standing?"])
			await tell("Julfar has been sand since before my grandfather's grandfather.")
			if await ask(["It's still standing.","It fell a long time ago."])==0: await read(["stranger|Good. Good. Tell them I'm only late."])
			else: await read(["stranger|Ah.","stranger|Then nobody's kept my supper."])
		"captain":
			await read(["captain|Eleven, twelve, thirteen. One short. I'll count again.","thani|Captain. Who's missing?","captain|The one who was happy.","captain|He came up his rope and he was smiling. I should have known. Nobody comes up smiling. One, two..."])
		"bilal":
			await read(["bilal|Is that Thani? Look at the size of you. Is she all right? Is Fatima all right?"])
			if flag("message_bilal"): await read(["thani|Maryam says Fatima's lost a tooth.","bilal|Which one? The wobbly one? I was going to be there for the wobbly one."])
			await read(["bilal|What did he tell her?","thani|That you were asleep.","bilal|I wasn't."])
			await wait(1.2)
			await read(["bilal|But tell her I was. Tell her he was right about that one."])
		"majid":
			await read(["majid|Has my mother stopped shouting?","thani|No.","majid|Good."])
			if flag("message_majid"): await read(["thani|She says the red's so the sea will know you belong to somebody.","majid|It knows. That's the trouble. It knows, and it's got a hold of the thread."])
			else: await read(["majid|I call her every night. She can't hear. I'm glad, really. The others' mothers can."])

func _tween(property: String, value: Variant, seconds: float) -> void:
	var move := create_tween()
	move.tween_property(s.dive,property,value,seconds).set_trans(Tween.TRANS_SINE)
	await move.finished

func _juma() -> void:
	s.audio.silence()
	s.dive.points = []
	s.dive.vel = Vector2.ZERO
	s.dive.look = at(552,1006)
	s.dive.near_up = true
	_slide_to(at(538,1012),1.6)
	await wait(1.8)
	s.dive.face = 1
	await read(["juma_sea|You took your time.","thani|You're singing it wrong.","juma_sea|I'm singing it exactly right. I'm still in the water, aren't I?"])
	await wait(.6)
	await read(["juma_sea|How's my boy?","thani|He's angry. He's taller. He answered you.","juma_sea|I know. I nearly drowned."])
	await wait(1.0)
	await _who_called()
	await wait(.6)
	await read(["thani|I've got the pearl. It brings one up. Come on. Come on, take hold of me.","juma_sea|Thani."])
	await wait(1.2)
	await say("juma_sea","Who's holding your line?")
	await wait(1.6)
	await say("thani","Khalfan.")
	await wait(2.2)
	await read(["juma_sea|Pull it. Now. Three times.","thani|He said he'd..."])
	await say("juma_sea","Three times, Thani. You don't stop to think.")
	quiet()
	s.dive.points = []
	s.dive.allow_haul = true
	s.dive.control = true
	s.ui.notify("Three tugs.")
	await s.dive.tugged_out
	s.dive.control = false
	await wait(2.2)
	sfx("slack",-1)
	s.dive.shake = 1
	s.dive.near_up = false
	s.dive.loose = true
	s.dive.rope_rest = 13
	await wait(3.2)
	await tell("It came down past us in loops, quite slowly. All of it. It took a long time to finish arriving.")
	await tell("The end wasn't cut. It had been untied, by somebody careful, and folded over so it wouldn't fray.")
	quiet()
	s.dive.near_up = true
	s.dive.wife = at(690,1130)
	s.dive.wife_on = true
	music("dread")
	await _tween("wife",at(572,1040),2.6)
	await tell("She came up between the men, and they moved aside for her. She was the only one down there who looked tired.")
	await tell("She held out her hand, the wrong one, the way somebody had taught her to hold out a cup.")
	quiet()
	sfx("pearl",-3)
	var pass_on := create_tween().set_parallel()
	pass_on.tween_property(s.dive,"light",at(572,1036),1.0)
	await pass_on.finished
	await wait(.6)
	await say("juma_sea","It does bring one up. He never lied about that.")
	quiet()
	var rise := create_tween().set_parallel()
	rise.tween_property(s.dive,"wife",at(566,820),3.6).set_trans(Tween.TRANS_SINE)
	rise.tween_property(s.dive,"light",at(572,816),3.6).set_trans(Tween.TRANS_SINE)
	await rise.finished
	await fade(1,1.0)
	await _on_the_dock()

## Nobody ever said it was Juma who was calling. Everybody only thought so, and one man let them.
func _who_called() -> void:
	if s.knows("since_six"):
		await read(["thani|You never called me, did you?","juma_sea|Never. I call Saeed. I shouldn't, but I do.","thani|Then he's here.","juma_sea|...You worked that out by yourself? He's behind you. Go gently. He won't be told."])
	else:
		await read(["thani|I'd have come sooner. I didn't know it was my name you were calling.","juma_sea|I never called your name."])
		await wait(1.4)
		await read(["juma_sea|I call Saeed. I shouldn't, but I do. I'd never call you, Thani. You'd come."])
		await wait(1.6)
		await read(["thani|Then who's been...","juma_sea|He was here before any of us. He's behind you. Go gently. He won't be told."])
	quiet()
	s.dive.look = null
	s.dive.near_up = false
	s.dive.points = [{"id":"sultan","at":PLACES.sultan[0],"label":PLACES.sultan[1]}]
	s.dive.look = PLACES.sultan[0]
	await wait(1.6)
	s.dive.look = null
	s.dive.control = true
	await _next()
	s.dive.control = false
	s.dive.points = []
	s.dive.look = PLACES.sultan[0]+at(8,0)
	s.dive.near_up = true
	_slide_to(PLACES.sultan[0]+at(22,6),.9)
	s.dive.face = -1
	await wait(1.4)
	await tell("He was younger than I'd have thought. He was wearing one sandal.")
	await read(["sultan|Excuse me. You've come from up there. Have you seen a boy?","sultan|He's six. About so high. He'll be awake, he never sleeps when I'm out."])
	await wait(1.4)
	await read(["sultan|I call him, so he'll know which way I am. Thani, I say. Thani. Thani."])
	await wait(1.2)
	if flag("answered"):
		await read(["sultan|Somebody answered, a few nights ago. 'I'm here!' I stopped, to be polite. But it was a man."])
		await wait(1.4)
	var pick := await ask(["I've seen him.","He's asleep.","It's me."])
	mark("sultan",pick+1)
	match pick:
		0:
			await read(["sultan|You have? Is he all right?","thani|He eats too much fish. He's learning to dive.","sultan|He's too small to dive! Who's letting him dive?","thani|A man called Juma."])
			await wait(.6)
			await read(["sultan|The one who sings?","thani|Yes.","sultan|Oh, well. That's all right, then."])
		1:
			await read(["sultan|Good. That's good. I'll be quieter."])
			await wait(1.0)
			await tell("He was. He went on saying it, under his breath, the way you'd say it over a cradle.")
		2:
			await wait(.8)
			await tell("He looked at me for a long time, the way you'd look at your own street with a house missing.")
			await say("sultan","No. Mine's only small.")
			await wait(1.4)
			await tell("Then he put out his thumb, and wiped something off my cheek that wasn't there. My father used to do that. I'd forgotten that anybody ever had.")
			await say("sultan","You got tall.")
			await wait(.8)
			await say("sultan","I only went out for the net.")
	await wait(.8)
	await say("sultan","If you're going back up, tell him I'm on my way in.")
	note("sultan")
	quiet()
	await wait(1.2)
	s.dive.near_up = false
	s.dive.look = at(552,1006)
	await wait(.6)
	s.dive.near_up = true
	_slide_to(at(538,1012),1.8)
	await wait(2.0)
	s.dive.face = 1
	await say("juma_sea","He's been looking for you for thirteen years. I didn't know how to tell you. I taught you to fish instead.")

func _slide_to(goal: Vector2, seconds: float) -> void:
	var move := create_tween()
	move.tween_property(s.dive,"pos",goal,seconds).set_trans(Tween.TRANS_SINE)

# ---------------------------------------------------------------- above

func _on_the_dock() -> void:
	s.dive.stop()
	s.dive.active = false
	s.go("village",at(560,480),Vector2.RIGHT)
	s.world.player.hide()
	s.state.minutes = 20.2*60+2880
	s.clock.minutes = s.state.minutes
	place("khalfan",at(724,466),Vector2.RIGHT)
	var wife := Sprite2D.new()
	wife.texture = load("res://assets/deep/wife.png")
	wife.hframes = 4
	wife.position = at(756,478)
	wife.modulate.a = 0
	s.world.zone.get_node("Foreground").add_child(wife)
	cam(at(732,466))
	s.world.snap_camera()
	s.audio.silence()
	await fade(0,1.2)
	await wait(1.2)
	sfx("splash",-9)
	var come := wife.create_tween()
	come.tween_property(wife,"modulate:a",1.0,1.4)
	await wait(2.0)
	await say("khalfan:soft","I'm here. I told you I'd be here.")
	await wait(1.0)
	face("khalfan",at(700,466))
	if flag("dream_house"):
		await tell("She poured something into her left hand, and held it out to the water where I was. Three times. As if I'd sat at her table once, and been polite.")
	await tell("He looked down at the place where the rope had gone in.")
	await read(["khalfan:soft|I'm sorry, Thani.","khalfan:soft|I know what it is to call up, and have no one answer."])
	quiet()
	await wait(.8)
	if s.chapters[2].whole():
		face("khalfan",at(640,466))
		await tell("Behind him, on the beach, somebody had lit a lamp. Then somebody else had.")
		await fade(1,1.0)
		await _back_below()
		return
	face("khalfan",at(760,466))
	var change := Sprite2D.new()
	change.texture = load("res://assets/investigation/transformation.png")
	change.hframes = 6
	change.offset = Vector2(0,-14)
	change.position = at(724,466)
	s.world.zone.get_node("Foreground").add_child(change)
	remove("khalfan")
	for i in 6:
		change.frame = i
		sfx("bubbles",-14)
		await wait(.42)
	await tell("He'd kept the shape of a man for her sake, or for ours. He put it down on the end of the dock like a wet coat.")
	quiet()
	var leave := change.create_tween().set_parallel()
	leave.tween_property(change,"position",at(752,476),1.2)
	leave.tween_property(change,"modulate:a",0.0,1.6)
	leave.tween_property(wife,"modulate:a",0.0,1.9)
	sfx("splash",-4)
	await wait(2.4)
	await fade(1,1.0)
	await _back_below()

func _back_below() -> void:
	s.dive.start("deep",{"at":at(538,1012),"night":.85})
	s.dive.breathing = false
	s.dive.upright = true
	s.dive.tint = 1
	s.dive.juma_on = true
	s.dive.show_rope = true
	s.dive.loose = true
	s.dive.rope_rest = 10
	s.dive.look = at(552,1006)
	s.dive.near_up = true
	for i in s.dive.rope.size():
		s.dive.rope[i] = at(538-(21-i)*5,1012+(21-i)*6+sin(i)*8)
		s.dive.past[i] = s.dive.rope[i]
	s.dive.view = s.dive._aim()
	s.audio.silence()
	s.dive._hum = 999
	await fade(0,1.2)
	await wait(.6)
	await read(["juma_sea|Sit down a minute. There's nothing to sit on. You get used to that.","thani|I promised Saeed.","juma_sea|I promised him too. It's what we do, instead of being there."])
	await wait(1.0)
	if s.chapters[2].whole():
		await _whole()
		return
	var options := ["Call up to them"]
	if flag("alya_line"): options.insert(0,"Say her name. Quietly.")
	var pick := await ask(options)
	if options[pick]=="Call up to them": await _slack_line()
	else: await _alya()

# ---------------------------------------------------------------- the first ending

func _slack_line() -> void:
	await tell("So I called. I put my head back and shouted for Salem, for Hamad, for anybody.")
	await tell("The water let me have the last part of it.")
	await say("juma_sea","At night you can find the top. I'll show you.")
	await fade(1,1.6)
	s.dive.start("surface",{"at":at(236,8),"night":1.0})
	s.dive.breathing = false
	s.dive.show_rope = false
	s.dive.upright = true
	s.dive.ship_on = true
	s.dive.ship = at(560,12)
	s.dive.look = at(300,-20)
	s.dive.view = s.dive._aim()
	s.audio.release()
	music("nightfall")
	await wait(.6)
	await fade(0,2.0)
	await wait(1.0)
	await tell("I don't know how many nights it took. My father and I call together. He's calling a boy of six. I've stopped correcting him.")
	await tell("There's a boat, sometimes. They have a lamp.")
	quiet()
	var drift := create_tween()
	drift.tween_property(s.dive,"ship",at(400,12),7.0)
	await wait(2.0)
	await ask(["HELP ME!"])
	sfx("cry",-6)
	await wait(1.2)
	await ask(["MY NAME IS THANI!"])
	sfx("calling",-2)
	await wait(1.6)
	await tell("The rowing stopped. Somebody stood up. He lifted the lamp, and I saw his face. He looked about as old as me.")
	await say("sailor_boat","Did you hear that? There's a man out there. He's calling.")
	await wait(1.0)
	var pick := await ask(["PLEASE!","I HAVE A BROTHER! HE'S NINE!"])
	await wait(.8)
	await say("sailor_old","Don't answer.")
	await say("sailor_boat","He says he has...")
	await say("sailor_old","I know what he says. They all have somebody." if pick==1 else "I know what he says. It's Bu Darya. My father taught me, and I'm teaching you.")
	await wait(.6)
	await say("sailor_old","Turn your face to the land. Row.")
	quiet()
	drift.kill()
	var away := create_tween()
	away.tween_property(s.dive,"ship",at(690,12),6.0).set_trans(Tween.TRANS_SINE)
	await wait(4.4)
	s.audio.silence()
	await fade(1,2.2)
	s.dive.stop()
	await _saeed_coda()
	await _finish("slack","The Slack Line")

func _saeed_coda() -> void:
	s.go("village",at(728,466),Vector2.RIGHT)
	s.world.player.hide()
	s.state.minutes = 5.6*60+4320
	s.clock.minutes = s.state.minutes
	place("saeed",at(722,466),Vector2.RIGHT)
	if flag("hamad_truth"): place("hamad",at(704,464),Vector2.RIGHT)
	cam(at(724,464))
	s.world.snap_camera()
	var rope := s.chapters[0]._rope(at(727,456),at(754,482)) as Line2D
	await wait(.8)
	await fade(0,2.0)
	await wait(1.0)
	await tell("Every morning, before the others are up, Saeed goes to the end of the dock and lets down a rope.")
	if flag("hamad_truth"):
		await say("hamad","Anything?")
		await say("saeed","No.")
		await say("hamad","Then we'll sit.")
	quiet()
	await wait(1.4)
	await s.line.play({"tugs":[1],"haul":1,"intro":""})
	await wait(.4)
	if flag("hamad_truth"):
		await say("saeed","Uncle Hamad.")
		await say("hamad","I felt it. Answer them, boy. ANSWER THEM!")
	else: await say("saeed","...Thani?")
	quiet()
	await wait(.8)
	await s.line.play({"tugs":[3],"haul":6})
	s.world._curtain.modulate.a = 1
	s.audio.silence()
	rope.queue_free()
	await wait(2.2)

# ---------------------------------------------------------------- the rope that holds

func _alya() -> void:
	s.audio.silence()
	await tell("I didn't shout. I said it the way you'd say it to somebody in the same room.")
	await say("thani","Alya.")
	quiet()
	await wait(2.4)
	await tell("The rope had been lying across my foot. It stopped lying there.")
	quiet()
	sfx("creak",-1)
	s.dive.loose = false
	s.dive.near_up = false
	s.dive.anchor = at(538,700)
	s.dive._string()
	s.dive.shake = 1
	sfx("tug",-1)
	await wait(1.6)
	await tell("It went up into the dark as straight as a mast. I put my hand on it. Whoever had the other end wasn't tired, and wasn't afraid, and wasn't going to let go.")
	await say("juma_sea","That's not Salem.")
	await say("thani","No. That's what all the stories are about.")
	await wait(.8)
	await tell("It was one rope. I could feel through it exactly how much it would carry.")
	await read(["juma_sea|That'll hold one."])
	await wait(1.6)
	await read(["juma_sea|Don't look at me like that. I'm fifty-three. You've got her on the line, and it's your waist. Go home."])
	quiet()
	var pick := await ask(["Tie it round Juma","Go home"])
	if pick==0: await _fathers_hand()
	else: await _came_home()

func _fathers_hand() -> void:
	await read(["juma_sea|What are you doing? Thani. No. Take that off me. Stop it.","thani|You said look after him. I'm looking after him.","juma_sea|I'll untie it.","thani|You can't. You're the one who taught me how."])
	await wait(1.4)
	await say("juma_sea","...Who's going to look after you?")
	if met.has("majid"): await say("thani","Majid. God help me.")
	await wait(.6)
	await say("thani","And my father's here. He only got as far as six. I'll tell him the rest.")
	quiet()
	await wait(.6)
	s.dive.show_rope = false
	for i in 3:
		sfx("tug",-3)
		s.dive.shake = .7
		await wait(.45)
	await _tween("juma",at(560,820),2.8)
	await tell("He was still telling me off when I couldn't hear him any more.")
	await fade(1,1.6)
	s.dive.stop()
	s.go("village",at(560,480),Vector2.RIGHT)
	s.world.player.hide()
	s.state.minutes = 6.2*60+4320
	s.clock.minutes = s.state.minutes
	s.dress = {"juma":"juma"}
	place("juma",at(722,466),Vector2.RIGHT)
	s.dress = {}
	place("alya",at(684,462),Vector2.RIGHT)
	cam(at(714,464))
	s.world.snap_camera()
	await wait(.6)
	await fade(0,2.0)
	await tell("She hauled until the sun came up. She didn't change hands once.")
	place("saeed",at(664,466),Vector2.RIGHT)
	cam(at(704,464),1.5)
	await wait(.6)
	await walk("saeed",[at(707,469)],96)
	cam(at(706,464))
	await say("saeed","You're late.")
	await wait(1.4)
	await say("juma:work","I dropped something.")
	quiet()
	await wait(1.6)
	face("saeed",at(760,470))
	await say("saeed","Where's Thani?")
	await wait(2.4)
	face("juma",at(760,466))
	await tell("Juma turned round to face the water. He didn't put his hands over his ears.")
	quiet()
	await _whole_song("Every night now, the two of them sit on the end of the dock, and he sings it from the beginning.")
	await tell("He doesn't stop before the last line. He says it isn't bad luck. He says it's so I'll know the way.")
	await say("saeed","GOOD NIGHT, THANI!")
	quiet()
	await wait(2.0)
	sfx("tug",-3)
	await wait(.6)
	await tell("One tug. More rope. I'm still working.")
	await fade(1,2.4)
	await _finish("juma","His Father's Hand")

# ---------------------------------------------------------------- everybody

## Nobody gets their dead back. They get them home.
func _whole() -> void:
	await wait(1.6)
	await read(["juma_sea|What are you listening for?","thani|Wait.","juma_sea|Thani, there's nobody. I've been calling for..."])
	quiet()
	await wait(1.6)
	s.dive.shake = .6
	await say("umm_majid","MAJID!")
	await wait(1.2)
	await say("umm_majid","MAJID! IT'S YOUR MOTHER! WHERE HAVE YOU BEEN?")
	quiet()
	await wait(1.4)
	await tell("All through that field of men, heads came up.")
	await say("maryam","Obaid! Obaid, she's kept the tooth!")
	await say("saeed","BABA! PULL IF YOU CAN HEAR ME!")
	quiet()
	s.dive.near_up = false
	s.dive.look = at(420,900)
	s.dive.falling = 1.0
	await wait(3.4)
	await tell("Then the ropes came down. Not one. All of them. Boat rope and well rope and washing line, the whole village, unrolling through the dark.")
	quiet()
	s.dive.look = null
	s.dive.points = []
	_bodies()
	s.dive.allow_haul = false
	var left := ["bilal","majid","captain","stranger","sultan"]
	for id: String in left: s.dive.points.append({"id":id,"at":PLACES[id][0],"label":"Give him the rope"})
	while left.size():
		s.dive.control = true
		var id := await _next()
		s.dive.control = false
		left.erase(id)
		s.dive.held.append(PLACES[id][0])
		s.dive.points = s.dive.points.filter(func(point): return point.id!=id)
		sfx("tug",-3)
		s.dive.look = PLACES[id][0]
		s.dive.near_up = true
		_slide_to(PLACES[id][0]+at(22,6),.5)
		s.dive.face = -1
		await wait(.8)
		match id:
			"bilal": await say("bilal","That's our good rope. She said it was too good to use.")
			"majid": await read(["majid|She's going to be furious.","majid|...Which way is up?"])
			"captain": await say("captain","All hands. Easy, now. All hands. Thirteen.")
			"stranger": await read(["stranger|This isn't mine, boy. There's nobody left to hold mine.","thani|They don't know that. They're just pulling."])
			"sultan":
				await tell("There was one rope over. I knew the fray in it. It was mine, the one Juma taught me on. I'd left it on its hook, and somebody had thought of it.")
				await read(["sultan|Whose is this?","thani|Yours. Pull three times, and they'll bring you in.","sultan|My boy's up there.","thani|I know. He'll be there when you land."])
		quiet()
		s.dive.near_up = false
		s.dive.look = null
	s.dive.points = [{"id":"juma","at":PLACES.juma[0],"label":"Juma"}]
	s.dive.control = true
	await _next()
	s.dive.control = false
	s.dive.look = at(552,1006)
	s.dive.near_up = true
	_slide_to(at(538,1012),.6)
	s.dive.face = 1
	await wait(.8)
	await read(["juma_sea|Who taught them to do that?","thani|You did. You all did. Somebody just told them to stop."])
	await wait(.7)
	await read(["juma_sea|We won't be stopping up there. You know that. You can't un-ring it.","thani|I know.","juma_sea|...Is my boy on one of these?","thani|That one. It pulls to the left."])
	await read(["juma_sea|And what are you going up on?","thani|Yours. You never let anyone hold your line."])
	await wait(.6)
	await say("juma_sea","You're not anyone.")
	quiet()
	s.dive.points = []
	await wait(.8)
	s.dive.allow_haul = true
	s.dive.control = true
	s.ui.notify("Three tugs.")
	await s.dive.tugged_out
	s.dive.control = false
	await wait(.7)
	for i in 3:
		sfx("tug",-1)
		s.dive.shake = .8
		await wait(.5)
	await fade(1,1.2)
	s.dive.stop()
	await _everybody_hauls()

func _everybody_hauls() -> void:
	s.go("village",at(560,480),Vector2.RIGHT)
	s.world.player.hide()
	s.state.minutes = 21.4*60+4320
	s.clock.minutes = s.state.minutes
	var row := [["saeed",728,470],["khalfan",716,462],["umm_majid",708,472],["maryam",698,462],["hamad",688,472],["yousef",676,462],["obaid",664,472],["alya",654,462],["fatima",644,472],["noura",634,464]]
	for one: Array in row: place(one[0],at(one[1],one[2]),Vector2.RIGHT)
	cam(at(704,488),1.5)
	s.world.snap_camera()
	s.audio.silence()
	await fade(0,1.4)
	await wait(.8)
	cam(["umm_majid","khalfan"])
	await tell("I heard about this part afterwards. Khalfan was still standing there, with nothing in his hands.")
	await tell("The whole village walked up the dock towards him. Umm Majid got there first. She looked at him for a long time.")
	await say("umm_majid","You're tall. Pull.")
	quiet()
	await wait(1.2)
	await tell("She put a rope in his hands. And he pulled. He pulled harder than anybody.")
	cam(at(704,488),1.5)
	quiet()
	sfx("three",-4)
	await wait(1.6)
	await s.line.play({"crew":true,"haul":16,"words":["Hand over hand, the night is long.","Hold to the end, the rope is strong.","Who's in the water? Sing him along.","Bring him back up where he belongs."]})
	await wait(.6)
	await tell("That was the last line. That was all it had ever been. Nobody had finished it since the summer.")
	await fade(1,1.6)
	s.world.player.show()
	s.go("village",at(690,608),Vector2.RIGHT)
	s.state.minutes = 5.3*60+5760
	s.clock.minutes = s.state.minutes
	s.dress = {"juma":"juma","sultan":"diver_1"}
	for one: Array in [["sultan",688,560],["umm_majid",662,600],["majid",676,602],["maryam",646,618],["bilal",658,620],["fatima",652,628],["captain",696,592],["saeed",712,614],["juma",724,612],["hamad",640,588],["rashid",654,588],["salem",628,604],["alya",604,578]]: place(one[0],at(one[1],one[2]),Vector2.RIGHT)
	for pair: Array in [["umm_majid","majid"],["maryam","bilal"],["fatima","bilal"],["saeed","juma"],["hamad","rashid"]]:
		face(pair[0],pair[1])
		face(pair[1],pair[0])
	cam(at(676,628),1.5)
	s.world.snap_camera()
	await fade(0,2.2)
	music("homeward")
	await tell("They came up out of the shallows the way men come home from work. Cold, and tired, and looking for one face.")
	cam(["umm_majid","majid"])
	await read(["umm_majid|YOU'RE THIN.","majid:land|Yes, Mother.","umm_majid|(quietly) I heard you. Every night. I told them I couldn't. I heard you."])
	cam(["maryam","bilal"])
	await read(["bilal:land|He told you I was asleep.","maryam|I know you weren't."])
	await wait(.7)
	await tell("She'd brought the third bowl.")
	if flag("saw_shells"):
		await read(["fatima|Thirty-nine nights.","bilal:land|You counted?","fatima|You're in so much trouble."])
		await wait(.7)
		await say("bilal:land","I know. I know I am.")
	cam(["hamad","rashid"])
	await tell("Hamad had taken his rope off the post. It had come up light. The boy on the end of it was eleven, and he always would be.")
	await read(["rashid|You got old.","hamad|I was waiting for you."])
	cam(["juma","saeed"])
	await read(["saeed|Can you stay?","juma:work|Till the sun's up."])
	await wait(1.4)
	await read(["saeed|That's not very long.","juma:work|No. So don't let's waste it. How does the end go?"])
	quiet()
	await wait(1.6)
	await tell("So they sang it. He got the words wrong. Juma said it was the best he'd ever heard it done.")
	quiet()
	await wait(2.4)
	cam(["juma","thani"])
	face("juma","thani")
	await read(["juma:work|I told you to look after him.","thani|I tried.","juma:work|You stopped to think. Didn't you?","thani|A bit."])
	await wait(.8)
	await say("juma:work","Good.")
	quiet()
	await wait(1.0)
	await walk("thani",[at(704,584),at(674,562)],40)
	face("thani","sultan")
	face("sultan","thani")
	cam(["sultan","thani"])
	await tell("My father had come up last. He was sitting where the water stops, looking along the beach for somebody small.")
	await tell("I'd brought the other sandal. I put it down next to him, and he looked at it, and then he looked at me.")
	await wait(1.2)
	await read(["sultan:land|You got tall.","thani|You were late.","sultan:land|I only went out for the net."])
	quiet()
	await wait(1.8)
	await tell("He put it on. We sat there with our feet in the edge of it until the sun was all the way up.")
	await fade(1,2.6)
	s.dress = {}
	for id in ["majid","bilal","captain","juma","rashid","sultan"]: remove(id)
	s.state.minutes = 6.6*60+5760
	s.clock.minutes = s.state.minutes
	cam(at(660,622),1.5)
	var steps := preload("res://scripts/story/footprints.gd").new()
	s.world.zone.add_child(steps)
	await fade(0,2.2)
	await tell("When the sun was up there was only the beach. There were wet footprints all the way up it, to every door that had lost somebody.")
	await tell("None of them went back down.")
	quiet()
	await wait(2.4)
	await tell("Khalfan had gone in the night. He'd coiled his rope and left it on the last post, neatly, for whoever needed it next.")
	if flag("told_alya"): await tell("Alya has the lamp now. It was in the roof. She lights it at noon, and people wave to her, and she can't get used to it.")
	else: await tell("Alya sits in her doorway at noon now, where anybody can see her.")
	if flag("saw_heaps"): await tell("The seventh heap of dates was gone. Alya says she's never liked dates. Nobody has told Matar.")
	if flag("saw_book"): await tell("Yousef tore three pages out of his book and lit his fire with them. He says it was damp.")
	await tell("It's quiet at night. If anyone ever calls, we know what to do. Hamad tells it to the children differently.")
	cam(["hamad","fatima"])
	await say("hamad","...and you hear a man calling from the water. So what do you do?")
	await say("fatima","You ask him his name.")
	quiet()
	await wait(2.2)
	await fade(1,2.4)
	steps.queue_free()
	await _finish("whole","Twenty Hands")

func _whole_song(text: String) -> void:
	await fade(1,1.2)
	s.state.minutes = 18.8*60+4320
	s.clock.minutes = s.state.minutes
	remove("juma")
	place("juma",at(728,462),Vector2.RIGHT)
	place("saeed",at(712,470),Vector2.RIGHT)
	remove("alya")
	await fade(0,1.4)
	music("homeward")
	await tell(text)
	quiet()
	await wait(4.0)

func _came_home() -> void:
	await read(["thani|I said I'd bring you.","juma_sea|You said you'd try. I heard you. Sound carries." if flag("promise") and s.state.count("promise")==1 else "juma_sea|People say all sorts of things. Tell him I let you off."])
	await wait(.8)
	await read(["juma_sea|Tell him it's by the... no. Don't tell him where anything is. Tell him I heard him.","juma_sea|And Thani. Teach him the end of the song. I'm not having him stop halfway through like an idiot."])
	quiet()
	await wait(.8)
	for i in 3:
		sfx("tug",-3)
		s.dive.shake = .7
		await wait(.45)
	s.dive.look = null
	s.dive.follow = 3.0
	var up := create_tween().set_parallel()
	up.tween_property(s.dive,"pos",at(420,560),5.0).set_trans(Tween.TRANS_SINE)
	up.tween_property(s.dive,"anchor",at(420,200),5.0).set_trans(Tween.TRANS_SINE)
	await wait(3.4)
	await fade(1,1.4)
	s.dive.stop()
	s.dive.follow = 5.0
	s.go("village",at(728,612),Vector2.LEFT)
	s.world.player.show()
	s.state.minutes = 6.6*60+4320
	s.clock.minutes = s.state.minutes
	for one: Array in s.chapters[0].CROWD:
		if one[0] not in ["maryam","saeed","salem"]: place(one[0],at(one[1],one[2]),Vector2.RIGHT)
	place("maryam",at(666,603),Vector2.RIGHT)
	place("saeed",at(684,614),Vector2.RIGHT)
	place("salem",at(676,594),Vector2.RIGHT)
	place("alya",at(604,578),Vector2.RIGHT)
	cam(at(704,598),1.0)
	s.world.snap_camera()
	s.audio.release()
	await wait(.6)
	await fade(0,2.0)
	await tell("Alya set me down on the beach and went home by the back way. By the time I could stand, everybody had come to see.")
	await walk("thani",[at(706,608)],24)
	cam(["thani","saeed"])
	await wait(1.4)
	await say("saeed","One.")
	await wait(1.8)
	await say("maryam","Thani. Where is he?")
	quiet()
	await wait(.6)
	var pick := await ask(["The sea took him.","He's still calling."])
	if pick==0:
		await tell("It was so easy to say. It came out in Khalfan's voice.")
		await say("saeed","That's what HE said.")
		await wait(1.6)
		await tell("He never asked me again. I hear them every night. I turn my face to the land, and I keep walking, and I know every one of their names. One of them knows mine.")
		mark("home_lied")
	else:
		await wait(.8)
		cam("hamad")
		await say("hamad","Boy...")
		await wait(.8)
		cam(["thani","saeed"])
		await read(["thani|They're all still calling. It was never Bu Darya. It's Juma, and Obaid, and Majid. It's your brother, Hamad. It's my father.","thani|They know we can hear them."])
		await wait(2.0)
		await say("umm_majid","WELL? What are you all standing there for?")
		quiet()
		await _whole_song_home()
	await fade(1,2.4)
	await _finish("self","The One Who Came Home")

func _whole_song_home() -> void:
	await fade(1,1.2)
	s.state.minutes = 19.4*60+4320
	s.clock.minutes = s.state.minutes
	s.world.player.position = at(728,466)
	s.world.player.turn(Vector2.RIGHT)
	var row := [["saeed",720,472],["maryam",708,462],["umm_majid",698,470],["salem",688,462],["hamad",678,470],["yousef",668,462],["obaid",656,470],["fatima",646,462]]
	for one: Array in row: place(one[0],at(one[1],one[2]),Vector2.RIGHT)
	remove("alya")
	cam(at(704,462),1.4)
	s.world.snap_camera()
	await fade(0,1.4)
	music("homeward")
	await tell("That night the whole village went out on the dock, and nobody turned round.")
	quiet()
	await wait(3.0)
	await say("umm_majid","MAJID! IT'S YOUR MOTHER! EAT SOMETHING!")
	quiet()
	await wait(2.4)
	await tell("I taught Saeed the last line. He sang it so badly that I'm sure it carried.")
	quiet()
	await wait(3.0)

# ---------------------------------------------------------------- after

func _finish(id: String, title: String) -> void:
	var kept: Dictionary = s.state.flags
	kept["ending_"+id] = true
	kept["finished"] = true
	s.state.phase = "end"
	s.state.minutes = s.HOURS.end*60
	s.state.zone = s.HOME
	s.state.at = at(191,137)
	s.state.write()
	remove("saeed")
	s.world._curtain.modulate.a = 1
	music("homeward")
	s.ui.chapter(title,"",6)
	await wait(6.2)
	for page in [["THE RED ISLAND","A story by Bintaryam"],["For the men who dived","and whoever was holding the rope"],["Bu Darya, Umm Al Duwais and the noon donkey","are old stories of this coast. What they do here is invented."]]:
		s.ui.chapter(page[0],page[1],5.6)
		await wait(5.8)
	var seen := ["slack","juma","self","whole"].filter(func(key): return kept.has("ending_"+key)).size()
	s.ui.chapter("This rope has more than one end" if seen<4 else "You've held every end of it","You've seen %d of 4. Chapters are open on the title screen." % seen if seen<4 else "Thank you for playing",6)
	await wait(6.2)
	s.restart("title")

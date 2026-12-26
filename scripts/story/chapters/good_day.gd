extends "res://scripts/story/kit.gd"
## The best afternoon the village has had since the summer. Everything it teaches is needed later.
const SHORE := [["hamad",652,590],["salem",664,593],["obaid",642,597],["yousef",678,596],["maryam",655,606],["umm_majid",636,611],["fatima",667,609],["noura",646,620],["mohammed",657,620],["saeed",696,603]]

func rehearse(index: int) -> void:
	if index>s.PHASES.find("d2_net"):
		mark("netted")
		for id in ["first_catch","many_hands"]: s.state.note(id)
	if index>s.PHASES.find("d2_eve"): s.state.note("his_place")

func cast(zone: String) -> Array:
	var out := []
	if zone!="village": return out
	if s.state.phase=="d2_net":
		for one: Array in SHORE: out.append(person(one[0],one[1],one[2],chat(one[0]),false,Vector2.RIGHT))
		out.append(person("khalfan",704,611,the_net,true,Vector2.LEFT))
		out.append(person("alya",606,580,chat("alya"),false,Vector2.RIGHT))
	else:
		for one: Array in [["hamad",388,358],["obaid",364,374],["yousef",362,392],["salem",412,370],["maryam",420,388],["umm_majid",436,378],["fatima",380,402],["mohammed",394,406],["saeed",408,402]]: out.append(person(one[0],one[1],one[2],chat(one[0]),false,at(388-one[1],374-one[2])))
		out.append(person("alya",446,386,chat("alya"),false,Vector2.LEFT))
		out.append(person("khalfan",722,468,the_dock,not flag("dock_talk"),Vector2.RIGHT))
	return out

func spots(zone: String) -> Array:
	var out := []
	if zone=="dates_sleep":
		if s.state.phase=="d2_eve": out.append(spot("bed",145,106,"Sleep",sleep_well,flag("dock_talk")))
		else: out.append(thing("bed",145,106,"My mat","Not while there's shouting on the beach. Good shouting."))
	if zone=="village":
		out.append_array(s.chapters[0].landmarks())
		if s.state.phase=="d2_eve":
			s.chapters[0].flames()
			prop("furniture/dates_plate",at(404,390)).add_to_group("dressing")
	return out

func objective() -> String:
	if s.state.phase=="d2_net": return "Everybody's down on the beach"
	return "Khalfan's gone down to the dock" if not flag("dock_talk") else "Stay by the fire, or go home and sleep"

func thoughts() -> Array:
	if s.state.phase=="d2_net": return ["Khalfan has been knocking on doors. He wants every pair of hands in the village for the Yaroof, the big net."]
	if not flag("dock_talk"): return ["There's food by the well, and people, and noise. Khalfan slipped off while they were eating."]
	return ["Nobody's in a hurry to go home."]

func goals() -> Array:
	if s.state.phase=="d2_net": return [{"zone":"village","at":at(704,611)}]
	return [{"zone":"village","at":at(722,468)}] if not flag("dock_talk") else [{"zone":s.HOME,"at":at(145,106)}]

func tick(_zone: String, _where: Vector2) -> void: pass

# ---------------------------------------------------------------- the net

func the_net() -> void:
	cam(["khalfan","thani"])
	await read(["khalfan|There he is! Fourth from the front. Behind Saeed, he pulls to the left.","saeed|I DO NOT."])
	if await ask(["How did you get them all out?","It'll take two men an hour to land that."])==0: await read(["khalfan|I told each of them somebody else needed them.","khalfan|It's always true, that. It's a very good thing to say at a door."])
	else: await read(["khalfan|It'd take two men till Thursday.","khalfan|That's not what it's for."])
	await fade(1,.5)
	var net := preload("res://scripts/story/net.gd").new()
	net.story = s
	s.world.zone.add_child(net)
	_line_up()
	s.audio.silence()
	cam(at(706,650),2.0)
	s.world.snap_camera()
	await fade(0,.6)
	await say("hamad","Hand over hand. Not before the drum, Yousef.")
	await say("yousef","That was ONE TIME.")
	quiet()
	await s.line.play({"crew":true,"haul":14,"words":["Hand over hand, the night is long.","Hold to the end, the rope is strong.","Who's in the water? Sing him along."]})
	await wait(.5)
	await tell("And there the song stopped. Everyone I knew had a rope in their hands, and nobody would sing the last line.")
	await wait(1.6)
	await say("umm_majid","WELL? Is it a net or a WASHING LINE? PULL!")
	quiet()
	await s.line.play({"crew":true,"haul":6,"words":["PULL!"]})
	sfx("splash",-3)
	net.landed = true
	await wait(.9)
	cam(["saeed","khalfan"])
	await tell("The net came up out of the shallows all at once, silver and shouting, and knocked Khalfan flat on his back.")
	await read(["saeed|There's a fish in your scarf!","khalfan|I know. We're talking."])
	await tell("It was Saeed who started it. Then Fatima. Then a noise I didn't know, like a gate that hadn't been opened for years. It was Umm Majid, laughing.")
	await wait(.6)
	cam(["maryam","umm_majid"])
	await read(["maryam|I'd forgotten my own hands could do that. Look at them.","umm_majid|What?","maryam|Nothing, Mother. (quietly) I'm happy. Don't tell anyone.","umm_majid|I heard that."])
	cam(["khalfan","thani"])
	await tell("He gave the fish away. All of them, the big ones first. When he'd finished there was one left, about as long as my thumb. He looked at it with real pride.")
	await read(["khalfan|You see? How hard was that?","thani|I couldn't have moved it a finger's width.","khalfan|No. Nor me. Twenty hands, and it weighs nothing."])
	mark("netted")
	note("many_hands")
	note("first_catch")
	await fade(1,.8)
	net.queue_free()
	enter("d2_eve")
	s.go("village",at(420,410),Vector2.UP)
	s.clock.minutes = s.state.minutes
	s.audio.release()
	await fade(0,.8)
	s.ui.chapter("Evening","Nobody had meant to stay, and everybody did")

func _line_up() -> void:
	var x := 712
	for id in ["saeed","khalfan","salem","thani","yousef","obaid","maryam","hamad","fatima","umm_majid","mohammed","noura"]:
		var spot := at(x,586+(3 if (x/8)%2 else -2))
		if id=="thani": s.world.player.position = spot
		else: place(id,spot,Vector2.RIGHT)
		face(id,at(790,588))
		x -= 9

# ---------------------------------------------------------------- the dock, after

var _asked: Array = []

func the_dock() -> void:
	if flag("dock_talk"):
		await say("khalfan","Go on. Go and be with them. I'll be along when my feet are dry.")
		return
	cam(["khalfan","thani"])
	await tell("He was sitting on the end of the dock with his feet in the water. Small fish had come up round them, a whole ring, all facing in.")
	await read(["khalfan|Sit down. Mind, it's wet.","thani|You did that today. All of that.","khalfan|I knocked on some doors."])
	_asked = []
	while _asked.size()<3:
		var questions := {"Why did you?":0,"Did Juma talk about me?":1,"What do you look at, out there?":2}
		var left := questions.keys().filter(func(q): return not questions[q] in _asked)
		var pick := await ask(left)
		var which: int = questions[left[pick]]
		_asked.append(which)
		match which:
			0:
				await read(["khalfan|I took a lot away from this place, coming back on my own.","khalfan|One man comes up the beach, and all anybody can see is thirteen who didn't. I thought I'd be something else for an afternoon."])
			1:
				await read(["khalfan|All the way out. 'My Thani did this, my Thani can't cook.'","khalfan|He said you'd be better than him by the time you're twenty. He said nobody's to tell you.","thani|You're telling me."])
				await wait(.7)
				await say("khalfan:soft","Somebody should. You think there'll be time to say a thing like that, and then there's only the thing.")
				note("his_place")
			2:
				await read(["khalfan|I used to do this every evening. Sit and look at it, and think, home."])
				await wait(.8)
				await read(["thani|You mean, here.","khalfan|Yes. Here."])
				await tell("When he lifted his feet out, the fish stayed where they were, looking at the place.")
	await read(["khalfan|Juma brought up a big one last season. Did he ever show you?","thani|He never said.","khalfan|No. He wouldn't. It shone, Thani. In the dark, with no lamp near it.","khalfan|If you ever think where he might have put it, tell me first. A thing like that gets people hurt."])
	if await ask(["Thank you. For today.","You should come back to the fire."])==0:
		await wait(.6)
		await say("khalfan:soft","Don't thank me, Thani. Please. Anything but that.")
	else: await read(["khalfan|In a minute. I'm listening to them.","khalfan:soft|You can hear every one of them from here, you know. The water carries it."])
	mark("dock_talk")

func sleep_well() -> void:
	if not flag("dock_talk"):
		await tell("I wasn't tired yet. Khalfan had gone down to the dock by himself, and I wanted to say thank you.")
		return
	await fade(1,1.2)
	s.audio.silence()
	await wait(.8)
	await tell("Nobody called that night. Or somebody did, and for once I was asleep.")
	quiet()
	enter("d2_food")
	s.go("village",at(600,480),Vector2.DOWN)
	s.clock.minutes = s.state.minutes
	s.world.snap_camera()
	s.audio.release()
	await wait(.5)
	await fade(0,.9)
	s.ui.chapter("Day Three","There was food to take round, and what the men had left")

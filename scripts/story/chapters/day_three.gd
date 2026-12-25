extends "res://scripts/story/kit.gd"
## The truth, most of it, from a man who means nearly every word.

func rehearse(index: int) -> void:
	if index>10:
		mark("truth")
		for id in ["his_name","khalfan_truth"]: s.state.note(id)
	if index>11:
		mark("pearl")
		s.state.note("the_float")
	if index>12: mark("salem_ready")

func cast(zone: String) -> Array:
	var out := []
	var phase: String = s.state.phase
	match phase:
		"d3_wake":
			if zone=="village":
				out.append(person("saeed",718,466,daybreak,true,Vector2.RIGHT))
				out.append(person("obaid",204,404,chat("obaid"),false,Vector2.UP))
		"d3_pearl":
			if zone=="village":
				out.append(person("saeed",712,466,the_float,flag("hint_maryam") or flag("hint_yousef"),Vector2.RIGHT))
				out.append(person("yousef",568,455,yousef_hint,not flag("hint_yousef")))
				out.append(person("salem",660,590,chat("salem"),false,Vector2.RIGHT))
				out.append(person("hamad",403,380,chat("hamad")))
				out.append(person("obaid",204,404,chat("obaid"),false,Vector2.UP))
			if zone=="weaver": out.append(person("maryam",155,146,maryam_hint,not flag("hint_maryam")))
			if zone=="fisher":
				out.append(person("khalfan",160,150,chat("khalfan")))
				out.append(person("alya",301,134,chat("alya"),false,Vector2.LEFT))
			if zone=="guest": out.append(person("umm_majid",171,142,chat("umm_majid")))
		"d3_line":
			if zone=="village":
				out.append(person("salem",660,590,ask_salem if not flag("salem_ready") else to_the_dock,true,Vector2.RIGHT))
				out.append(person("saeed",424,392,chat("saeed"),false,Vector2.UP))
				out.append(person("hamad",403,380,hamad_truth if not flag("hamad_truth") else chat("hamad")))
				out.append(person("yousef",568,455,chat("yousef")))
				out.append(person("obaid",204,404,chat("obaid"),false,Vector2.UP))
			if zone=="weaver": out.append(person("maryam",155,146,tell_maryam if not flag("told_maryam") else chat("maryam")))
			if zone=="guest": out.append(person("umm_majid",171,142,tell_umm if not flag("told_umm") else chat("umm_majid")))
			if zone=="fisher":
				out.append(person("alya",301,134,tell_alya if not flag("told_alya") else chat("alya"),false,Vector2.LEFT))
	return out

func spots(zone: String) -> Array:
	var out := []
	if zone=="dates_sleep":
		out.append(thing("bed",145,106,"My mat","Not yet."))
		out.append(thing("mandoos",244,90,"The Mandoos","I took nothing from it. I wanted something here to come back to."))
	if zone=="dates_family" and s.state.phase=="d3_wake": out.append(thing("saeed_mat",139,120,"Saeed's mat","Empty, and cold. He'd left his sandals."))
	if zone=="village": out.append_array(s.chapters[0].landmarks())
	return out

func objective() -> String:
	match s.state.phase:
		"d3_wake": return "Find Saeed"
		"d3_pearl":
			if flag("hint_maryam") or flag("hint_yousef"): return "Ask Saeed for the float that sinks"
			return "Find what Juma hid"
		"d3_line": return "Ask Salem to hold your line" if not flag("salem_ready") else "When you're ready, tell Salem it's time"
	return ""

func thoughts() -> Array:
	match s.state.phase:
		"d3_wake": return ["His sandals are by the mat. He'll have gone to the end of the dock."]
		"d3_pearl":
			if flag("hint_maryam") or flag("hint_yousef"): return ["'A float that sinks. Only my son could own one.'","'Keep it dry anyway.'"]
			return ["Khalfan has already looked in the basket, and in Juma's house.","Yousef traded with Juma. Maryam's husband drank coffee with him every evening."]
		"d3_line":
			var out := ["Khalfan offered to hold my line himself. I said I wanted Salem."]
			if not flag("salem_ready"): return out
			for pair in [["told_maryam","I could tell Maryam what I know."],["told_umm","I could tell Umm Majid what I know."],["told_alya","Alya should hear it from somebody."],["hamad_truth","Hamad stopped too early the other night. I'd like to hear the end."]]:
				if not flag(pair[0]): out.append(pair[1])
			return out
	return []

func goals() -> Array:
	match s.state.phase:
		"d3_wake": return [{"zone":"village","at":at(718,466)}]
		"d3_pearl":
			if flag("hint_maryam") or flag("hint_yousef"): return [{"zone":"village","at":at(712,466)}]
			return [{"zone":"weaver","at":at(155,146)},{"zone":"village","at":at(568,455)}]
		"d3_line": return [{"zone":"village","at":at(660,590)}]
	return []

func tick(_zone: String, _where: Vector2) -> void:
	pass

# ---------------------------------------------------------------- the voice at daybreak

func daybreak() -> void:
	s.audio.silence()
	cam(["saeed","thani"])
	await say("saeed","Shh. He's tired. He's been doing it all night.")
	await wait(.5)
	sfx("calling",-2)
	await wait(4.4)
	await read(["saeed|I answered him. I know. I turned round, and I answered.","saeed|I said, 'Baba, it's Saeed.' And he stopped. And then he sang."])
	quiet()
	sfx("tune_b",-6)
	await wait(5.5)
	await tell("The hauling song, thin as thread, from the middle of the open sea. It stopped before the last line.")
	await say("saeed","Bu Darya wouldn't know where to stop.")
	await wait(1.0)
	place("khalfan",at(690,466),Vector2.RIGHT)
	await tell("It wasn't '...ani' at all. It never had been. The front had only been washed off.")
	await say("thani","It's my name. He's calling my name.")
	note("his_name")
	await walk("khalfan",[at(700,466)],34)
	cam(["khalfan","thani"])
	face("thani","khalfan")
	face("saeed","khalfan")
	await read(["khalfan|Go home, Saeed. Get warm. I'll talk to Thani."])
	if await ask(["Do as he says, Saeed.","Whatever it is, he can hear it."])==1: await read(["khalfan:soft|No. He'll have it for the rest of his life. Let him have breakfast first."])
	start_walk("saeed",[at(700,472),at(676,470),at(640,466),at(610,480)],70)
	await wait(1.6)
	await read(["khalfan|It isn't Bu Darya.","khalfan|There's no such thing. Or there is, and he's never once called for help.","khalfan:soft|It's them. It's always been them."])
	await wait(1.4)
	remove("saeed")
	await tell("The sun came up a little more. It didn't make any difference to the sea.")
	await read(["thani|Alive?","khalfan|Not the word I'd use. Not the wrong word either.","khalfan|There's a place under this water that isn't the bottom of it. The ones the sea takes go through.","khalfan|They swim. At night they find the top of it, and they call.","khalfan|And everyone up here has been taught not to answer."])
	if await ask(["How do you know this?","What did you do?"])==0: await say("khalfan","Because I lived there. And I was happy.")
	else: await say("khalfan","I'll tell you. I'd like to tell somebody.")
	await _confession()

func _confession() -> void:
	await fade(1,.9)
	travel("dwelling",at(250,142),Vector2.LEFT)
	place("khalfan",at(170,132),Vector2.RIGHT)
	remove("thani")
	s.world.player.hide()
	var wife := Sprite2D.new()
	wife.texture = load("res://assets/deep/wife.png")
	wife.hframes = 4
	wife.position = at(206,120)
	s.world.zone.get_node("Foreground").add_child(wife)
	var sway := wife.create_tween().set_loops()
	for i in 4: sway.tween_callback(func(): wife.frame = i).set_delay(.3)
	cam(at(192,122),1.6)
	s.world.snap_camera()
	music("deep")
	await fade(0,1.2)
	await tell("'I fell off that boat in the first week,' he said. 'Nobody saw. And somebody caught me.'")
	await tell("'She had no word for drowning. She thought I was tired.'")
	await tell("'We had a house. Two mats and a coffee pot she'd found in a wreck. I taught her to pour. She always did it with the wrong hand.'")
	await tell("'You can love someone in a place like that. But there was a rope on me the whole time, and it went up.'")
	quiet()
	sfx("tug",-6)
	await wait(1.2)
	await tell("'As long as somebody up there was holding my line, I belonged up there. That's the law. It isn't written anywhere. The sea just keeps to it.'")
	await tell("'Fourteen men were holding it, Thani. They never stopped. They hauled in shifts. They sang.'")
	s.audio.silence()
	await fade(1,.6)
	remove("khalfan")
	travel("dhow",at(82,108),Vector2.RIGHT)
	s.world.player.hide()
	prop("furniture/chest",at(68,99))
	prop("furniture/sack",at(296,107))
	place("khalfan",at(168,104),Vector2.DOWN)
	var lying := [["bilal",130,122],["majid",200,122],["juma",232,120]]
	for one: Array in lying: place(one[0],at(one[1],one[2]),Vector2.UP).lie()
	cam(at(178,112),1.6)
	s.world.snap_camera()
	music("dread")
	await fade(0,.8)
	await tell("'So one night I came up the rope, to ask them to let go. They were so glad. Juma kissed my head.'")
	await tell("'I couldn't make them understand. They said, get some sleep.'")
	await tell("'There was no wind. It was very quiet. I went down into the hold with a mallet.'")
	quiet()
	sfx("crack",-2)
	await wait(1.6)
	await tell("'I told myself they'd come where I was. That it wasn't dying. I had a house there. I thought they'd have houses.'")
	await tell("'They don't have houses. They have the rope.'")
	await fade(1,1.0)
	for one: Array in lying: remove(one[0])
	remove("khalfan")
	s.world.player.show()
	travel("village",at(716,466),Vector2.LEFT)
	place("khalfan",at(700,466),Vector2.RIGHT)
	cam(["khalfan","thani"])
	s.world.snap_camera()
	s.audio.silence()
	await fade(0,1.0)
	await wait(.8)
	await say("khalfan:soft","That's the worst thing I'll ever tell you.")
	await wait(1.2)
	var pick := await ask(["You killed them.","Why tell me now?","..."])
	await read([["khalfan|Yes.","khalfan:soft|I keep waiting for somebody to say it. It isn't any lighter."],["khalfan|Because he's calling you. And because I'm tired of folding shirts."],["khalfan|No. I don't have anything to say to it either."]][pick])
	await read(["thani|That was you. In Juma's house.","khalfan|I put everything back.","khalfan|He had a pearl. I told you, it shone. They come from down there, those. They're not jewels. They're doors.","khalfan|With that in your hand you can go all the way down, and it'll bring one up. That's what it's for."])
	if await ask(["Then we'll bring Juma home.","Why not go yourself?"])==1: await read(["khalfan|I opened my own line. There's nothing holding me to anything. I'd never get past the first dark.","khalfan|It has to be somebody who's loved up here. I looked around the whole beach, Thani. It's you."])
	await read(["khalfan|Find the pearl. I'll hold your rope."])
	await wait(.8)
	await read(["thani|No. Salem will.","khalfan|...","khalfan:soft|Yes. All right. That's fair. Salem."])
	mark("truth")
	note("khalfan_truth")
	await fade(1,.7)
	enter("d3_pearl")
	s.go("village",at(690,466),Vector2.LEFT)
	s.clock.minutes = s.state.minutes
	s.audio.release()
	await fade(0,.7)
	s.ui.chapter("Midday","Juma had hidden something from everybody but one")

# ---------------------------------------------------------------- the pearl

func maryam_hint() -> void:
	if flag("hint_maryam"):
		await chat("maryam").call()
		return
	await read(["thani|Did Juma ever talk about a pearl?","maryam|Juma talked about everything except that. But he and Bilal were giggling like boys all last winter.","maryam|He told Bilal, 'I've got a house in my pocket. A roof and four walls for the boy.' Then he said it wasn't in his pocket any more.","maryam|He'd given it to the one person who'd never lose it, and who'd never think to look."])
	mark("hint_maryam")

func yousef_hint() -> void:
	if flag("hint_yousef"):
		await chat("yousef").call()
		return
	await read(["yousef|You want to know about Juma? He came to me for cork. Good cork. I gave him a price like a brother.","yousef|Then he comes back and wants WAX, and a fine needle, and won't say why. For a child's float!","yousef|And the thing sinks! My cork! I've never been so insulted. What sort of cork sinks, Thani?"])
	await wait(.7)
	await tell("The sort with something in it.")
	mark("hint_yousef")

func the_float() -> void:
	if not flag("hint_maryam") and not flag("hint_yousef"):
		await chat("saeed").call()
		return
	cam(["saeed","thani"])
	await read(["thani|Saeed. I need to borrow your float.","saeed|It doesn't float.","thani|I know. I think I know why."])
	await wait(.8)
	await tell("He held it against his chest for a while. It was the last thing his father had put in his hands.")
	await say("saeed","Will it bring him back?")
	var pick := await ask(["I'll bring him back.","I'm going to try.","I don't know, Saeed."])
	mark("promise",pick)
	await say("saeed",["You have to. You said it.","Trying's what people say when it's already gone wrong.","At least you didn't fold anything."][pick])
	quiet()
	await wait(.6)
	sfx("prise",-6)
	await wait(.7)
	sfx("pearl",-3)
	var glow := prop("deep/pearl",here()+Vector2(-9,-6))
	glow.modulate = Color(1.3,1.25,1.1)
	await wait(1.0)
	await tell("Wax, and a stitch, and then light. It lit the undersides of our hands in the middle of the day.")
	await read(["saeed|He told me to keep it dry.","saeed|I dropped it in the sea about a hundred times."])
	mark("pearl")
	note("the_float")
	await fade(1,.6)
	glow.queue_free()
	enter("d3_line")
	s.go("village",at(650,480),Vector2.DOWN)
	await fade(0,.7)
	s.ui.chapter("Afternoon","I wanted Salem on the rope")

# ---------------------------------------------------------------- the last afternoon

func ask_salem() -> void:
	await read(["thani|I need someone to hold my line tonight.","salem|What are you after, at night?"])
	if await ask(["Tell him everything","Tell him it's for Juma"])==0:
		mark("told_salem")
		await tell("I told him. The mallet, the hold, all of it. He sat down on the sand halfway through, and stayed there.")
		await read(["salem|He came to my bed. He put his hand on my head.","salem|If I'd gone, he'd have stayed home. There'd be no... Fourteen men, Thani, for one fever."])
		if await ask(["It was his hand, not your fever.","Then hold on for me."])==0: await say("salem","Say that to me again next year. I'll need it then too.")
		else: await say("salem","Yes. Yes. That I can do.")
	else: await read(["salem|Then don't tell me the rest. I can see there's a rest.","salem|Later. When you're back on deck."])
	await read(["salem|One tug, two tugs, three tugs. I know it better than my prayers.","salem|You pull three times and I'll have you up before the third. I swear it."])
	mark("salem_ready")
	note("salem_ready")
	await say("salem","Sunset, then. If there's anyone you want to see first, see them.")

func tell_maryam() -> void:
	await read(["maryam|You've come to tell me something. You've got your hands behind you."])
	var pick := await ask(["Tell her what happened to Bilal","Tell her Khalfan's story was true","Leave it for now"])
	if pick==2: return
	if pick==1:
		mark("told_maryam",2)
		await read(["thani|Bilal was asleep. It was just as he said.","maryam|Mm."])
		await wait(.8)
		await say("maryam","You're a worse liar than he is. But thank you. I'll keep them both.")
		return
	mark("told_maryam",1)
	await tell("I told her all of it. She went on folding the same cloth.")
	await read(["maryam|And you're going down there. For Juma.","thani|Yes.","maryam|And Bilal?"])
	await wait(1.6)
	await tell("The pearl would bring up one. I'd known that since the morning. I hadn't thought of it as a thing I'd have to say to anybody.")
	await say("maryam","No. Don't answer. I shouldn't have asked you.")
	await wait(.8)
	await say("maryam","If you see him, tell him I found the knot.")
	mark("message_bilal")

func tell_umm() -> void:
	var pick := await ask(["Tell her the truth, quietly","Ask after her instead"])
	if pick==1:
		await read(["umm_majid|My knees hurt, my son's dead and the rice was dry. Sit down.","umm_majid|I'm glad you came."])
		mark("told_umm",2)
		return
	mark("told_umm",1)
	await tell("I said it at the level of my own breath. She heard every word.")
	await wait(1.0)
	await read(["umm_majid|I knew it wasn't dawn. Majid never got up for dawn in his life.","umm_majid|I let that sailor say it. He needed to so badly."])
	await wait(.6)
	await say("umm_majid","I sew it in red so the sea will know he belongs to somebody. You go and see if it's read it.")
	mark("message_majid")

func tell_alya() -> void:
	mark("told_alya")
	await read(["thani|He told me what he did. All of it.","alya|I know what he did. I felt the boat go.","alya|I've been waiting to see whether he'd say it to anyone. I'm glad it was you. I'm sorry it was you."])
	if not flag("alya_line"):
		await read(["alya|He'll be on that dock tonight, whatever he's promised.","alya|If your line ever goes slack, say my name. Quietly. I don't come for shouting.","thani|What could you do?","alya|What people say I do. I'd hold on to a man, and not let go."])
		mark("alya_line")
		note("alya_line")
	else: await read(["alya|He'll be on that dock tonight, whatever he's promised.","alya|You remember what I said about shouting."])

func hamad_truth() -> void:
	await read(["thani|You stopped too soon the other night. There's more of it.","hamad|There's always more of it."])
	await wait(1.0)
	await read(["hamad|My brother called for three nights. I was nine. I knew his voice like I know my own feet.","hamad|My father sat on my chest. He put his hands over my ears, and he was crying, and he said, 'It's Bu Darya. It's Bu Darya.'","hamad|On the fourth night it was quiet, and everybody thanked God."])
	await wait(1.2)
	await read(["hamad|I've told that story to every child in this village for forty years. I tell it very well.","thani|Why, if you knew?","hamad|Because my father did answer. Once, when he was young. He got his friend back.","hamad|And his own brother walked into the sea the same night, and nobody pushed him. The sea doesn't give, Thani. It trades."])
	mark("hamad_truth")
	note("it_trades")
	if await ask(["Then I'll be careful what I trade.","You should tell them the real one."])==1:
		await say("hamad","Yes.")
		await wait(.6)
		await say("hamad","If anybody calls from out there again, I believe I'll answer. I'm old. What would it want with me?")

func to_the_dock() -> void:
	await say("salem","Sun's going. Is it time?")
	if await ask(["It's time.","Not yet."])==1: return
	await say("salem","I'll get my rope. Not the boat's. Mine.")
	await fade(1,1.0)
	enter("d3_dusk")
	s.go("village",at(640,480),Vector2.RIGHT)
	s.clock.minutes = s.state.minutes
	await fade(0,1.0)
	s.ui.chapter("Sunset","Salem wasn't on the dock")

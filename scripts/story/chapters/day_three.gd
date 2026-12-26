extends "res://scripts/story/kit.gd"
## The truth, most of it, from a man who means nearly every word.

func rehearse(index: int) -> void:
	if index>s.PHASES.find("d3_wake"):
		mark("truth")
		for id in ["his_name","khalfan_truth","the_law"]: s.state.note(id)
	if index>s.PHASES.find("d3_pearl"):
		mark("pearl")
		for id in ["hint_wax","hint_pocket","float_guess","the_float"]: s.state.note(id)
	if index>s.PHASES.find("d3_line"): mark("salem_ready")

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
				out.append(person("saeed",712,466,the_float,ready(),Vector2.RIGHT))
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
				out.append(person("saeed",424,392,hold_saeed if wants("hold_saeed") else chat("saeed"),false,Vector2.UP))
				out.append(person("hamad",403,380,hamad_truth if not flag("hamad_truth") else hold_hamad if wants("hold_hamad") else chat("hamad")))
				out.append(person("yousef",568,455,chat("yousef")))
				out.append(person("obaid",204,404,chat("obaid"),false,Vector2.UP))
			if zone=="weaver": out.append(person("maryam",155,146,tell_maryam if not flag("told_maryam") else hold_maryam if wants("hold_maryam") else chat("maryam")))
			if zone=="guest": out.append(person("umm_majid",171,142,tell_umm if not flag("told_umm") else hold_umm if wants("hold_umm") else chat("umm_majid")))
			if zone=="fisher":
				out.append(person("alya",301,134,tell_alya if not flag("told_alya") else chat("alya"),false,Vector2.LEFT))
	return out

func spots(zone: String) -> Array:
	var out := []
	if zone=="dates_sleep":
		out.append(bed("Not yet."))
		out.append(thing("mandoos",244,90,"My mother's chest","I took nothing from it. I wanted something here to come back to.") if s.knows("other_sandal") else spot("mandoos",244,90,"My mother's chest",s.chapters[0].mothers_chest))
	if zone=="dates_family" and s.state.phase=="d3_wake": out.append(thing("saeed_mat",139,120,"Saeed's mat","Empty, and cold. He'd left his sandals."))
	if zone=="village": out.append_array(s.chapters[0].landmarks())
	return out

func objective() -> String:
	match s.state.phase:
		"d3_wake": return "Find Saeed"
		"d3_pearl":
			if ready(): return "Ask Saeed for the float that sinks"
			return "Find where Juma hid the pearl"
		"d3_line": return "Ask Salem to hold your line" if not flag("salem_ready") else "When you're ready, tell Salem it's time"
	return ""

func thoughts() -> Array:
	match s.state.phase:
		"d3_wake": return ["His sandals are by the mat. He'll have gone to the end of the dock."]
		"d3_pearl":
			if ready(): return ["'A float that sinks. Only my son could own one.'","'Keep it dry anyway.'","Saeed's on the dock."]
			return ["Khalfan has already looked in the basket, and in Juma's house.","Yousef traded with Juma. Obaid drank coffee with him every evening, and Obaid tells Maryam everything."]+(["Juma said something odd, that last evening on the dock. It's in here somewhere."] if s.knows("hint_wax") or s.knows("hint_pocket") else [])
		"d3_line":
			var out := ["Khalfan offered to hold my line himself. I said I wanted Salem."]
			if not flag("salem_ready"): return out
			if s.knows("hold_them") and not whole():
				out.append("If every rope had somebody on the end of it. I'd need people who can bear to answer.")
				for pair in [["hold_maryam","Maryam"],["hold_umm","Umm Majid"],["hold_hamad","Hamad"],["hold_saeed","Saeed"]]:
					if not flag(pair[0]): out.append(pair[1]+(" hasn't been told the truth yet." if not wants(pair[0]) else " doesn't know what I'm going to ask."))
				return out
			if whole(): return ["They said they'd come. All I have to do is go down, and not stop to think."]
			for pair in [["told_maryam","I could tell Maryam what I know."],["told_umm","I could tell Umm Majid what I know."],["told_alya","Alya should hear it from somebody."],["hamad_truth","Hamad stopped too early the other night. I'd like to hear the end."]]:
				if not flag(pair[0]): out.append(pair[1])
			return out
	return []

func goals() -> Array:
	match s.state.phase:
		"d3_wake": return [{"zone":"village","at":at(718,466)}]
		"d3_pearl":
			if ready(): return [{"zone":"village","at":at(712,466)}]
			
			var out := []
			if not flag("hint_maryam"): out.append({"zone":"weaver","at":at(155,146)})
			if not flag("hint_yousef"): out.append({"zone":"village","at":at(568,455)})
			return out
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
	await say("saeed","No, that's the other... Shh. Khalfan's coming.")
	note("his_name")
	await walk("khalfan",[at(700,466)],34)
	cam(["khalfan","thani"])
	face("thani","khalfan")
	face("saeed","khalfan")
	await read(["khalfan|Go home, Saeed. Get warm. I'll talk to Thani."])
	if await ask(["Do as he says, Saeed.","Whatever it is, he can hear it."])==1: await read(["khalfan:soft|No. He'll have it for the rest of his life. Let him have breakfast first."])
	start_walk("saeed",[at(700,472),at(676,470),at(640,466),at(610,480)],70)
	await wait(1.6)
	await read(["thani|That isn't Bu Darya.","khalfan|No.","khalfan:soft|I don't think it ever was."])
	await wait(1.4)
	remove("saeed")
	s.state.minutes += 65
	await tell("The sun came up a little more. It didn't make any difference to the sea.")
	await read(["thani|Alive?","khalfan|Not the word I'd use. Not the wrong word either.","khalfan|There's a place under this water that isn't the bottom of it. The ones the sea takes go through.","khalfan|At night they find the top of it, and they call their families.","khalfan|And their families turn round, and walk home."])
	if await ask(["How do you know this?","What did you do?"])==0: await say("khalfan","Because I lived there. And I was happy.")
	else: await say("khalfan","I'll tell you. I'd like to tell somebody.")
	await _confession()

## The player is Khalfan for a few minutes. Nobody describes what he did: it has to be done.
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
	await tell("'I went over the side in the first week,' he said. 'Nobody saw. And somebody caught me.'")
	await tell("'She had no word for drowning. She thought I was tired.'")
	await tell("'We had a house. She'd found a coffee pot in a wreck, and I taught her to pour. She always did it with the wrong hand.'")
	await tell("'You had five weeks up here. It was years, down there. I forgot my own street, Thani. I forgot what a lamp's for.'")
	quiet()
	sfx("tug",-6)
	await wait(1.2)
	await tell("'But there was a rope on me the whole time, and it went up.'")
	await tell("'As long as somebody up there was holding my line, I belonged up there. It isn't written anywhere. The sea just keeps to it.'")
	note("the_law")
	await tell("'And they held it. Thirteen men. They hauled in shifts. They sang. One night they very nearly had me on the deck.'")
	s.audio.silence()
	await fade(1,.6)
	remove("khalfan")
	travel("dhow",at(82,108),Vector2.RIGHT)
	s.world.player.hide()
	place("khalfan",at(168,104),Vector2.DOWN)
	s.dress = {"juma":"juma"}
	var lying := [["bilal",130,122],["majid",200,122],["juma",232,120]]
	for one: Array in lying: place(one[0],at(one[1],one[2]),Vector2.UP).lie()
	cam(at(178,112),1.6)
	s.world.snap_camera()
	await fade(0,.8)
	await tell("'So I came up my own rope, to ask them. They were so glad. Juma kissed my head.'")
	await say("juma:work","He's cold as a fish! Get him a blanket. Get him two!")
	await ask(["Let me go."])
	await read(["juma:work|Never.","juma:work|You think I'd let go of you? I've got the scars. Go to sleep, you idiot. We've got you."])
	await ask(["Please. Let go of the rope."])
	await say("majid:land","He's dreaming. Khalfan, you're home. You're all right.")
	quiet()
	for one: Array in lying: face(one[0],at(one[1],one[2]-20))
	await wait(1.0)
	await tell("They slept. It was very quiet. There was no wind at all. There was a mallet by the water jars.")
	var tries := 0
	while true:
		var pick := await ask(["Lie down. Try to sleep.","Pick up the mallet"])
		if pick==1: break
		quiet()
		sfx("tug",-8)
		await wait(1.3)
		await tell(["He lay down. The rope was still round his waist. Even asleep, Juma had the other end wrapped round his hand.","He lay down. He could hear her, under the planks, setting out two cups.","It was the same night. It was going to go on being the same night."][mini(tries,2)])
		tries += 1
	await walk("khalfan",[at(150,104)],22)
	face("khalfan",at(150,140))
	for text in ["Break the boat","Again","Again"]:
		await ask([text])
		quiet()
		sfx("crack",-2)
		await wait(1.1)
	await wait(.8)
	await say("juma:work","Khalfan? What's that noise?")
	await say("khalfan:soft","Nothing. Go back to sleep.")
	music("dread")
	quiet()
	await wait(1.4)
	await fade(1,1.0)
	await tell("'I told myself they'd come where I was. That it wasn't dying. I had a house there. I thought they'd have houses.'")
	await tell("'They don't have houses. They have the end of a rope.'")
	for one: Array in lying: remove(one[0])
	s.dress = {}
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
	await read([["khalfan|Yes.","khalfan:soft|I keep waiting for somebody to say it. It isn't any lighter."],["khalfan|Because you're being called. And because I'm tired of folding shirts."],["khalfan|No. I don't have anything to say to it either."]][pick])
	await read(["thani|That was you. In Juma's house.","khalfan|I put everything back.","khalfan|He had a pearl. I told you, it shone. They come from down there, those. They're not jewels. They're doors.","khalfan|With that in your hand you can go all the way down, and it'll bring one up. That's what it's for."])
	if await ask(["Then we'll bring Juma home.","Why not go yourself?"])==1: await read(["khalfan|I opened my own line. There's nothing holding me to anything. I'd never get past the first dark.","khalfan|It has to be somebody who's loved up here. I looked around the whole beach, Thani. It's you."])
	await read(["khalfan|Find the pearl. I'll hold your rope."])
	await wait(.8)
	await read(["thani|No. Salem will.","khalfan|...","khalfan:soft|Yes. All right. That's fair. Salem."])
	mark("truth")
	note("khalfan_truth")
	note("the_law")
	await fade(1,.7)
	enter("d3_pearl")
	s.go("village",at(690,466),Vector2.LEFT)
	s.clock.minutes = s.state.minutes
	s.audio.release()
	await fade(0,.7)
	s.ui.chapter("Midday","Juma had hidden something from everybody but one")

# ---------------------------------------------------------------- the pearl

## Either the player has worked it out, or has heard enough that anybody would.
func ready() -> bool:
	return s.knows("float_guess") or flag("hint_maryam") and flag("hint_yousef")

func maryam_hint() -> void:
	if flag("hint_maryam"):
		await chat("maryam").call()
		return
	await read(["thani|Did Juma ever talk about a pearl?","maryam|Juma talked about everything except that. But he and Obaid were giggling like boys all last winter.","maryam|He told Obaid, 'I've got a house in my pocket. A roof and four walls for the boy.' Then he said it wasn't in his pocket any more.","maryam|He'd given it to the one person who'd never lose it, and who'd never think to look."])
	mark("hint_maryam")
	note("hint_pocket")

func yousef_hint() -> void:
	if flag("hint_yousef"):
		await chat("yousef").call()
		return
	await read(["yousef|You want to know about Juma? He came to me for cork. Good cork. I gave him a price like a brother.","yousef|Then he comes back and wants WAX, and a fine needle, and won't say why. For a child's float!","yousef|And the thing sinks! My cork! I've never been so insulted. What sort of cork sinks, Thani?"])
	mark("hint_yousef")
	note("hint_wax")

func the_float() -> void:
	if not ready():
		await chat("saeed").call()
		return
	note("float_guess")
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
		await read(["salem|He came to my bed. He put his hand on my head.","salem|If I'd gone, he'd have stayed home. There'd be no... Thirteen men, Thani, for one fever."])
		if await ask(["It was his hand, not your fever.","Then hold on for me."])==0: await say("salem","Say that to me again next year. I'll need it then too.")
		else: await say("salem","Yes. Yes. That I can do.")
	else: await read(["salem|Then don't tell me the rest. I can see there's a rest.","salem|Later. When you're back on deck."])
	await read(["salem|One tug, two tugs, three tugs. I know it better than my prayers.","salem|You pull three times and I'll have you up before the third. I swear it."])
	mark("salem_ready")
	note("salem_ready")
	await say("salem","Sunset, then. If there's anyone you want to see first, see them.")

func tell_maryam() -> void:
	await read(["maryam|You've come to tell me something. You've got your hands behind you."])
	var pick := await ask(["Tell her what happened to Obaid","Tell her Khalfan's story was true","Leave it for now"])
	if pick==2: return
	if pick==1:
		mark("told_maryam",2)
		await read(["thani|Obaid was asleep. It was just as he said.","maryam|Mm."])
		await wait(.8)
		await say("maryam","You're a worse liar than he is. But thank you. I'll keep them both.")
		return
	mark("told_maryam",1)
	await tell("I told her all of it. She went on folding the same cloth.")
	await read(["maryam|And you're going down there. For Juma.","thani|Yes.","maryam|And Obaid?"])
	await wait(1.6)
	await tell("The pearl would bring up one. I'd known that since the morning. I hadn't thought of it as a thing I'd have to say to anybody.")
	await say("maryam","No. Don't answer. I shouldn't have asked you.")
	await wait(.8)
	await say("maryam","If you see him, tell him Fatima's lost a tooth.")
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
	if flag("dream_lamp"):
		await wait(.6)
		await read(["thani|Alya. Your lamp's in the roof.","alya|...I've turned this house over. Who told you that?","thani|I dreamed it was on the ceiling."])
		await wait(1.0)
		await tell("She stood on the chest and put her hand up between the palm trunks. It came out grey with dust, holding a lamp.")
		await read(["alya|He used to hide it, so I'd have to call him in to light it.","alya|I'd forgotten that. I'd started remembering him as somebody who mended baskets."])
		mark("found_lamp")

func hamad_truth() -> void:
	await read(["thani|You stopped too soon the other night. There's more of it.","hamad|There's always more of it."])
	await wait(1.0)
	await read(["hamad|My brother called for three nights. I was nine. I knew his voice like I know my own feet.","hamad|My father sat on my chest. He put his hands over my ears, and he was crying, and he said, 'It's Bu Darya. It's Bu Darya.'","hamad|On the fourth night it was quiet, and everybody thanked God."])
	await wait(1.2)
	await read(["hamad|I've told that story to every child in this village for forty years. I tell it very well.","hamad|You had it before the others. All on your own, when you were six.","hamad|Your mother brought you. She said you kept getting up at night and going to the door.","thani|...Why, if you knew?","hamad|Because my father did answer. Once, when he was young. He got his friend back.","hamad|And his own brother walked into the sea the same night, and nobody pushed him. The sea doesn't give, Thani. It trades."])
	mark("hamad_truth")
	note("it_trades")
	note("told_at_six")
	var options := ["Then I'll be careful what I trade.","You should tell them the real one."]
	if flag("dream_well"): options.append("Rashid says it's his turn to count.")
	var pick := await ask(options)
	if pick==2:
		await wait(1.6)
		await read(["hamad|Who told you his name?","thani|He did. He said you always hide in the same place.","hamad|...Behind the jars.","thani|He knows. He's been letting you win."])
		await wait(1.4)
		await tell("He laughed until he had to hold on to the coffee pot. I'd never told him anything before that he didn't already have a story for.")
		mark("rashid_told")
	elif pick==1:
		await say("hamad","Yes.")
		await wait(.6)
		await say("hamad","If anybody calls from out there again, I believe I'll answer. I'm old. What would it want with me?")

## The plan the notebook never writes down for you: twenty hands, and it weighs nothing.
func wants(key: String) -> bool:
	if not s.knows("hold_them") or flag(key): return false
	match key:
		"hold_maryam": return int(s.state.flags.get("told_maryam",0))==1
		"hold_umm": return int(s.state.flags.get("told_umm",0))==1
		"hold_hamad": return flag("hamad_truth")
	return true

func whole() -> bool:
	return ["hold_maryam","hold_umm","hold_hamad","hold_saeed"].all(func(key): return flag(key))

func hold_maryam() -> void:
	await read(["thani|He's still got a rope on him, Maryam. They all have. It's only that nobody's holding the other end.","maryam|Say that again.","thani|If somebody up here held it, he'd belong up here. That's how it works. That's all that ever kept Khalfan from her."])
	await wait(1.0)
	if await ask(["Come to the dock tonight. When he calls, answer him.","I can't promise he'll be alive."])==1:
		await say("maryam","I've washed his shirts for five weeks. Did you think I was waiting for you to promise something?")
	await say("maryam","I'll bring the long rope. The one he said was too good to use.")
	mark("hold_maryam")

func hold_umm() -> void:
	await tell("I told her what I wanted, as quietly as I could.")
	await wait(.7)
	await read(["umm_majid|You want me to stand on the dock in the middle of the night and SHOUT AT THE SEA?","thani|Yes.","umm_majid|Five weeks I've been told to keep my voice down."])
	await wait(.6)
	await say("umm_majid","I'll need my good shawl.")
	mark("hold_umm")

func hold_hamad() -> void:
	if s.knows("hamads_rope"): await read(["thani|You've got a rope on the last post. Fourteen fathoms. You buy a new one every spring."])
	else: await read(["thani|I'm going to ask everybody to come to the dock tonight, and answer."])
	await wait(1.2)
	if s.knows("hamads_rope"): await read(["hamad|It rots, in the salt.","hamad|I couldn't answer him. I'd been told not to, and then I'd told everybody else. But I thought, he can have hold of something."])
	else: await read(["hamad|There's a rope down there already. On the last post.","hamad|I couldn't answer him, Thani. But I thought, he can have hold of something."])
	await read(["thani|Forty years you've been holding on.","hamad|I've been TIED on. It's not the same. A post can't feel three tugs."])
	await wait(.8)
	await say("hamad","Tonight I'll take it off the post.")
	mark("hold_hamad")

func hold_saeed() -> void:
	await read(["thani|Saeed. I need somebody to knock on doors.","saeed|Like Khalfan did?","thani|Just like that. Everybody who can hold a rope. On the dock, when it's dark.","saeed|What do I tell them?"])
	var pick := await ask(["That somebody else needs them.","The truth."])
	await say("saeed",["That's always true.","All of it? Even Umm Majid? ...I'll whisper."][pick])
	mark("hold_saeed")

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

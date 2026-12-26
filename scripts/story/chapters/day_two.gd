extends "res://scripts/story/kit.gd"
## Khalfan is kind all day. Every kindness is a little different from the last one.
const CLUES := ["heard_maryam","heard_umm","heard_saeed"]

func rehearse(index: int) -> void:
	if index>s.PHASES.find("d2_wake"):
		for key in ["basket_back","dived"]: mark(key)
		for id in ["mended","the_dive"]: s.state.note(id)
	if index>s.PHASES.find("d2_food"):
		for key in ["heard_maryam","heard_umm","heard_saeed","no_wind"]: mark(key)
		for id in ["story_night","story_dawn","story_noon","three_stories","no_wind"]: s.state.note(id)
	if index>s.PHASES.find("d2_supper"):
		mark("supper")
		s.state.note("supper")
	if index>s.PHASES.find("d2_search"): s.state.note("searched")
	if index>s.PHASES.find("d2_night"): s.state.note("dream_deck")

func all_heard() -> bool:
	return CLUES.all(func(key): return flag(key))

func cast(zone: String) -> Array:
	var out := []
	match s.state.phase:
		"d2_wake":
			if zone=="village":
				if flag("basket_back"): out.append(person("khalfan",712,466,learn_to_dive,true,Vector2.LEFT))
				out.append(person("obaid",204,404,chat("obaid"),false,Vector2.UP))
				out.append(person("yousef",568,455,chat("yousef")))
				out.append(person("fatima",420,392,chat("fatima")))
			if zone=="weaver": out.append(person("maryam",155,146,chat("maryam")))
			if zone=="fisher": out.append(person("alya",301,134,chat("alya"),false,Vector2.LEFT))
			if zone=="dates_family": out.append(person("saeed",180,128,chat("saeed")))
		"d2_food":
			if zone=="village":
				out.append(person("saeed",712,466,fish_with_saeed if not flag("heard_saeed") else chat("saeed"),not flag("heard_saeed"),Vector2.RIGHT))
				out.append(person("salem",660,590,no_wind if all_heard() else chat("salem"),all_heard(),Vector2.RIGHT))
				out.append(person("obaid",204,404,count_donkeys,false,Vector2.UP))
				out.append(person("yousef",568,455,chat("yousef")))
				out.append(person("hamad",403,380,chat("hamad")))
			if zone=="weaver":
				out.append(person("maryam",155,146,maryam_story if not flag("heard_maryam") else chat("maryam"),not flag("heard_maryam")))
				out.append(person("fatima",128,132,chat("fatima")))
			if zone=="guest": out.append(person("umm_majid",171,142,umm_story if not flag("heard_umm") else chat("umm_majid"),not flag("heard_umm")))
			if zone=="fisher": out.append(person("khalfan",160,150,khalfan_noon))
		"d2_supper":
			if zone=="fisher":
				out.append(person("khalfan",160,150,supper,true))
				out.append(person("alya",301,134,chat("alya"),false,Vector2.LEFT))
			if zone=="village":
				out.append(person("saeed",424,392,chat("saeed"),false,Vector2.UP))
				out.append(person("hamad",403,380,chat("hamad")))
				out.append(person("salem",660,590,chat("salem"),false,Vector2.RIGHT))
			if zone=="weaver": out.append(person("maryam",155,146,chat("maryam")))
		"d2_search":
			if zone=="clay_family": out.append(person("saeed",222,132,chat("saeed"),false,Vector2.LEFT))
		"d2_night":
			if zone=="village" and not flag("alya_line"): out.append(person("alya",444,386,night_walk,false,Vector2.RIGHT))
			if zone=="dates_family": out.append(person("saeed",180,128,chat("saeed")))
	return out

func spots(zone: String) -> Array:
	var out := []
	var phase: String = s.state.phase
	if zone=="dates_sleep":
		if phase=="d2_night": out.append(spot("bed",145,106,"Sleep",sleep_two,true))
		else: out.append(thing("bed",145,106,"My mat","I'd slept. I wouldn't say I'd rested."))
		out.append(thing("mandoos",244,90,"My mother's chest","My grandfather's pearl scales, wrapped in a cloth. And under them, the sandal.") if s.knows("other_sandal") else spot("mandoos",244,90,"My mother's chest",s.chapters[0].mothers_chest))
	if zone=="dates":
		if phase=="d2_wake" and not flag("basket_back"):
			prop("furniture/basket",at(196,160)).add_to_group("dressing")
			out.append(spot("basket",196,160,"Juma's basket",basket_back,true))
		out.append(thing("jars",102,166,"Water jars","Full to the lip. He must have gone to the well in the dark."))
	if zone=="village": out.append_array(s.chapters[0].landmarks())
	if zone=="clay_family" and phase=="d2_search":
		out.append(spot("bedding",124,112,"Juma's bedding",func(): await _clue("seen_bedding","Slit along the seam, and sewn shut again. The stitches were small and even. Juma's never were."),not flag("seen_bedding")))
		out.append(spot("chest",264,104,"Juma's chest",func(): await _clue("seen_chest","Everything was out of it, and then everything was back. The shirts were folded. Juma never folded a shirt in his life."),not flag("seen_chest")))
		out.append(spot("floor",192,142,"The floor",func(): await _clue("seen_floor","Footprints, drying white at the edges. I touched one and tasted it. Salt. They came in from the door. None of them went out."),not flag("seen_floor")))
	return out

func objective() -> String:
	match s.state.phase:
		"d2_wake": return "Khalfan is waiting on the dock" if flag("basket_back") else "Look outside, by the gate"
		"d2_food":
			if all_heard(): return "Tell Salem what doesn't fit" if s.knows("three_stories") else "Something in those stories itches"
			var left := []
			if not flag("heard_maryam"): left.append("Maryam")
			if not flag("heard_umm"): left.append("Umm Majid")
			if not flag("heard_saeed"): left.append("Saeed")
			return "Food for: "+", ".join(left)
		"d2_supper": return "Supper at Khalfan and Alya's"
		"d2_search": return "Look around Juma's house" if _left()>0 else "Take Saeed home"
		"d2_night": return "Go home and sleep"
	return ""

func thoughts() -> Array:
	match s.state.phase:
		"d2_wake": return ["Khalfan said he'd have to take the basket all apart to mend it properly."] if not flag("basket_back") else ["He's offered to teach me to dive, the way Juma was going to."]
		"d2_food":
			if all_heard(): return ["Three kind stories, one after another. I've written them all down, and I keep turning back to them.","I could hold one page against another. Or I could take it to Salem, who knew that boat."] if not s.knows("three_stories") else ["Salem's on the beach. He's Khalfan's friend. He should hear it first."]
			return ["Maryam's house is by the well. Umm Majid is in the guest house, south of the watchtower. Saeed is at the end of the dock.","I have Obaid's nose clip and Majid's finger guard to give back."]
		"d2_supper": return ["Their house is the one nearest the dock."]
		"d2_search": return ["Juma's is the clay house in the south-west. It's been empty since the boats left."]
		"d2_night": return ["Somebody is standing by herself, east of the well."] if not flag("alya_line") else ["'If your line ever goes slack, say my name. Quietly.'"]
	return []

func goals() -> Array:
	match s.state.phase:
		"d2_wake": return [{"zone":"dates","at":at(196,160)}] if not flag("basket_back") else [{"zone":"village","at":at(712,466)}]
		"d2_food":
			if all_heard(): return [{"zone":"village","at":at(660,590)}]
			var out := []
			if not flag("heard_maryam"): out.append({"zone":"weaver","at":at(155,146)})
			if not flag("heard_umm"): out.append({"zone":"guest","at":at(171,142)})
			if not flag("heard_saeed"): out.append({"zone":"village","at":at(712,466)})
			return out
		"d2_supper": return [{"zone":"fisher","at":at(160,150)}]
		"d2_search":
			var out := []
			for one in [["seen_bedding",124,112],["seen_chest",264,104],["seen_floor",192,142]]:
				if not flag(one[0]): out.append({"zone":"clay_family","at":at(one[1],one[2])})
			return out
		"d2_night": return [{"zone":s.HOME,"at":at(145,106)}]
	return []

func tick(zone: String, _where: Vector2) -> void:
	if s.state.phase=="d2_search" and zone=="clay_family" and _left()==0: s.run(tidy)

func _left() -> int:
	return ["seen_bedding","seen_chest","seen_floor"].filter(func(key): return not flag(key)).size()

func _clue(key: String, text: String) -> void:
	mark(key)
	await tell(text)

# ---------------------------------------------------------------- the basket and the dive

func basket_back() -> void:
	sfx("rug",-12)
	await tell("Juma's basket was by the gate, mended. The weave was so tight I couldn't find where the new part began.")
	await tell("Then I saw that there wasn't an old part. He'd taken it apart to the last strand and built it again.")
	mark("basket_back")
	note("mended")
	await wait(.4)
	place("khalfan",at(224,176),Vector2.UP)
	await walk("khalfan",[at(218,162)],50)
	face("thani","khalfan")
	cam(["khalfan","thani"])
	await read(["khalfan|There was nothing in it, by the way. Only basket.","thani|What would there be?","khalfan|Fish, I'd hope.","khalfan|Juma told me he'd have you diving this summer. Come down to the dock. I owe him that much."])
	await fade(1,.4)
	remove("khalfan")
	await fade(0,.4)

func learn_to_dive() -> void:
	cam(["khalfan","thani"])
	await read(["khalfan|Rope round your waist. Stone on your foot. Clip on your nose. Now you're a diver.","khalfan|There's no counting down there. You sing it. In your head. When the song runs out, so have you.","khalfan|Get what you came for, and tug three times. Don't be proud. Proud men are very easy to lift."])
	if await ask(["Who holds the rope?","What if I can't come up?"])==0: await say("khalfan","I do.")
	else: await say("khalfan","Then I bring you up. That's the whole arrangement.")
	await say("khalfan:soft","I've got you.")
	await fade(1,.5)
	s.dive.start("bay")
	s.audio.restart("breath")
	sfx("splash")
	await fade(0,.6)
	s.dive.control = true
	s.ui.notify("Swim down. Three tugs bring you up.")
	await s.dive.hauled
	await _surface()
	var first: int = s.dive.found
	if first==0: await read(["khalfan|Nothing? Everyone's first dive is nothing. Juma's was a sandal.","khalfan|They're on the bottom, out past the posts. Swim to one and prise it off."])
	elif first<4: await read(["khalfan|%s. You see? You're a rich man already." % ["","One","Two","Three"][first],"khalfan|The big ones are further out. Once more, while the light's good."])
	else: await read(["khalfan|Look at that! And you're still talking. Juma said you had a chest like a goat.","khalfan|Once more. The big ones are further out."])
	await _second_dive(first)
	await _opened()

func _surface() -> void:
	s.audio.silence()
	sfx("splash",-6)
	s.dive.control = false
	await wait(.7)

func _second_dive(first: int) -> void:
	var taken := []
	for shell: Dictionary in s.dive.oysters:
		if shell.got: taken.append(shell.id)
	await fade(1,.4)
	s.dive.start("bay",{"taken":taken})
	s.dive.found = first
	s.audio.restart("breath")
	sfx("splash")
	await fade(0,.4)
	s.dive.control = true
	s.dive.allow_haul = false
	# The rope catches once the player has gone out to the coral, or after most of a breath.
	while s.dive.pos.x<430 and s.dive.breath>.42: await get_tree().process_frame
	s.dive.control = false
	s.dive.rising = false
	s.dive.shake = 1
	sfx("creak",-3)
	await wait(.9)
	await tell("The rope had gone round something behind me.")
	quiet()
	for i in 3:
		sfx("tug",-6)
		s.dive.shake = .6
		await wait(.4)
	s.audio.silence()
	var dim := create_tween()
	dim.tween_property(s.dive,"breath",.04,2.6)
	sfx("heart",-4)
	await wait(1.5)
	sfx("heart",-2)
	await wait(1.0)
	s.dive.holder_hide = true
	s.dive.ally = at(200,14)
	s.dive.ally_on = true
	sfx("splash",-12)
	var goal: Vector2 = s.dive.pos+Vector2(-26,-2)
	var swim := create_tween()
	swim.tween_property(s.dive,"ally",goal,2.1).set_trans(Tween.TRANS_SINE)
	await swim.finished
	await tell("Khalfan was beside me. He wasn't in any hurry. He looked at the rope the way you'd look at a child who'd got himself stuck in a jar.")
	quiet()
	sfx("slack",-8)
	await wait(.5)
	await tell("There were no bubbles. I noticed that afterwards.")
	quiet()
	s.dive.allow_haul = true
	var up := create_tween().set_parallel()
	up.tween_property(s.dive,"pos",at(182,4),2.4).set_trans(Tween.TRANS_SINE)
	up.tween_property(s.dive,"ally",at(164,6),2.4).set_trans(Tween.TRANS_SINE)
	up.tween_property(s.dive,"breath",.0,2.4)
	await up.finished
	await _surface()

func _opened() -> void:
	await fade(1,.5)
	var haul: int = s.dive.found
	s.dive.stop()
	place("khalfan",at(712,462),Vector2.RIGHT)
	s.world.player.position = at(729,465)
	face("thani","khalfan")
	cam(["khalfan","thani"])
	s.world.snap_camera()
	s.audio.release()
	await fade(0,.6)
	await tell("I was sick over the side. When I could look up, he was sitting next to me, coiling the rope. His palms were open to the red.")
	await read(["thani|Your hands.","khalfan|That's what they're for.","thani|You're not even breathing hard."])
	await wait(1.0)
	await read(["khalfan|I'm an old hand at it.","khalfan:soft|I told you. I've got you."])
	if haul>0:
		sfx("prise")
		await wait(.4)
		await tell("We opened the oysters with his knife. %s" % ("Nothing, and nothing, and one seed pearl the size of a sesame." if haul<6 else "One after another, nothing. Then two seed pearls, and one as big as a lentil."))
		sfx("pearl",-6)
		await say("khalfan","That's a week of rice. Men have died for less.")
	else: await say("khalfan","No oysters, one rescue. I've had worse mornings.")
	await read(["khalfan|Now go home and lie down, before Juma's ghost has words with me.","khalfan|And come to the beach after. I've got an idea, and I need every hand in the village. So far I've got mine."])
	mark("dived")
	note("the_dive")
	await fade(1,.6)
	enter("d2_net")
	remove("khalfan")
	s.go("village",at(560,500),Vector2.DOWN)
	s.clock.minutes = s.state.minutes
	s.world.snap_camera()
	await fade(0,.7)
	s.ui.chapter("Afternoon","He'd knocked on every door there was")

# ---------------------------------------------------------------- three kindnesses

func maryam_story() -> void:
	await tell("I gave her the rice, and then the nose clip. She turned it over until she found the bead.")
	await read(["maryam|He wore it. I told him he'd be laughed at. He said, that's what it's for.","maryam|Khalfan came this morning, before anybody was up. He sat there, where you are. He was so kind, Thani.","maryam|He told me Obaid was asleep. It was the middle of the night, and he never woke. He didn't know a thing about it."])
	if await ask(["I'm glad he told you.","Did he say anything else?"])==0: await say("maryam","So am I. I slept, after. I actually slept.")
	else: await read(["maryam|He asked if Obaid had ever kept something for Juma. Something small.","maryam|I said Obaid couldn't keep a secret for the length of a street."])
	await _heard("heard_maryam","story_night")

func umm_story() -> void:
	await read(["umm_majid|Put it there. THERE. What's this?","thani|Majid's finger guard. It was with the gear."])
	await tell("She found the red thread with her thumb. She didn't need to look for it.")
	await read(["umm_majid|You'll have to shout. That sailor shouted. Such a polite boy.","umm_majid|He said it was dawn. They were at prayer, all in a row on the deck. My son had his forehead to the wood.","umm_majid|What mother could ask for better? Eh?"])
	if await ask(["(shout) GOD HAVE MERCY ON HIM!","(quietly) At dawn?"])==0: await read(["umm_majid|He was NINETEEN, not deaf."])
	else: await read(["umm_majid|Dawn. That's what I said.","umm_majid|I can hear you perfectly well when you whisper, Thani. It's shouting I can't stand."])
	await _heard("heard_umm","story_dawn")
	await read(["umm_majid|You've got your mother's ears, you know. She used to stop them up for you. Candle wax, every night, the year your father went.","umm_majid|I said to her, he'll end up like me. She said, 'God willing.'"])
	note("wax_ears")

func fish_with_saeed() -> void:
	cam(["saeed","thani"])
	await read(["saeed|I'm fishing for supper. Hold this, I'll do the net.","thani|You're using the float as a weight?","saeed|It's a terrible float. It's a very good weight."])
	await s.line.play({"tugs":[1,2,3],"fish":true,"haul":5,"intro":"Wait for it."})
	sfx("splash",-8)
	await read(["saeed|I got one! A small one. Don't tell Yousef, he'll want to salt it.","saeed|Khalfan came and sat with me. He told me about Baba.","saeed|It was noon. They had the line out, and Baba was singing, and a wave came up all at once out of the sun.","saeed|He said Baba didn't even stop singing. He just went on doing it further down."])
	if await ask(["Do you believe him?","That sounds like your father."])==0: await read(["saeed|I believe the singing."])
	else: await read(["saeed|It does, doesn't it?","saeed|Only, Baba doesn't sing at noon. He sleeps."])
	await _heard("heard_saeed","story_noon")

func _heard(key: String, page: String) -> void:
	mark(key)
	note(page)

## Salem will get there with the player, or a little behind, but never ahead.
func no_wind() -> void:
	if not s.knows("three_stories"):
		if not flag("salem_asked"):
			mark("salem_asked")
			await read(["salem|You've got a face on you.","thani|Khalfan's been round to the families. Something he said is wrong, and I can't find it.","salem|Khalfan? He's been nothing but good to them."])
			await read(["salem|Then say it to me the way they said it to you. Not how the men died. When."])
			return
		await read(["thani|Maryam said it was the middle of the night. Umm Majid said dawn.","salem|And the boy?","thani|Noon."])
		await wait(1.0)
		s.state.note("three_stories")
	else: await read(["salem|You've got a face on you.","thani|He told Maryam it was night. He told Umm Majid it was dawn. He told Saeed it was noon."])
	await wait(1.0)
	await read(["salem|A man could mix up dawn and night.","salem|Nobody mixes up noon."])
	if s.knows("no_wind"):
		await read(["thani|And he told Saeed there was a wave. Salem, your curtain.","salem|What about my curtain?","thani|You watched it for eight days. You said it never moved."])
		await wait(1.6)
		await tell("I saw him go back into that room and lie down, and look at the door.")
		await read(["salem|There was no wind.","salem|There wasn't a wave on this whole coast."])
	else:
		await read(["thani|And a wave, he told Saeed. Out of the sun. What was the weather that week?"])
		await wait(1.2)
		await read(["salem|I was lying in bed with nothing to look at but the door. The curtain didn't move. Not for eight days.","salem|There was no wind, Thani. There wasn't a wave on this whole coast."])
	mark("no_wind")
	note("no_wind")
	await say("salem","He's my friend. Ask him. Ask him kindly. There'll be a reason.")
	await fade(1,.6)
	enter("d2_supper")
	await fade(0,.8)
	s.ui.chapter("Evening","Khalfan and Alya had asked me to supper")

func count_donkeys() -> void:
	if flag("seven"):
		await read(["obaid|I'm not counting them again. Whatever's in there can stay in there."])
		return
	mark("seven")
	await read(["obaid|Count those for me. My eyes are fine. Just count them."])
	await tell("Seven.")
	await read(["obaid|I own six.","obaid|Every noon since the boats came in. By the time the shade comes round, six again.","obaid|My grandmother said there's a donkey that walks at noon, to eat children who won't nap. I'm fifty-one. I went straight in and had a nap."])
	note("noon_donkey")

func khalfan_noon() -> void:
	if not flag("alya_missing"):
		mark("alya_missing")
		await read(["thani|Where's Alya?","khalfan|She goes out at midday. She's always back when the shadows are.","khalfan|She says it's too hot to be looked at. Come for supper tonight. She'll be here for that."])
		note("alya_noon")
	else: await say("khalfan","My hands are fine. Stop looking at them. Go and see to the families.")

# ---------------------------------------------------------------- supper

func supper() -> void:
	await fade(1,.5)
	place("khalfan",at(150,146),Vector2.RIGHT)
	place("alya",at(204,140),Vector2.LEFT)
	s.world.player.position = at(178,158)
	face("thani","khalfan")
	cam(at(178,146))
	s.world.snap_camera()
	prop("furniture/dates_plate",at(160,154))
	prop("furniture/brazier",at(222,158))
	await fade(0,.6)
	await tell("Fish and rice from one dish. Alya tore the best of it off the bone and pushed it to my side without looking.")
	await read(["khalfan|I used to burn the rice, Alya tells me.","alya|You used to complain that I did."])
	await wait(.7)
	await _put_to_him()
	s.audio.silence()
	await say("khalfan:soft","None of them suffered. That part I'll swear on whatever you like.")
	await wait(.7)
	face("alya","khalfan")
	await tell("His headscarf had slipped. He wound it again, left over right. Every other man I know winds it right over left.")
	cam("alya")
	await say("alya","Eleven years, and you've changed your winding.")
	await say("khalfan","Have I?")
	await say("alya","I pour a man's coffee every morning. I'd like to know who he is. That's all.")
	await wait(1.4)
	await say("khalfan:soft","So would I.")
	await wait(.6)
	mark("supper")
	note("supper")
	sfx("knock",-3)
	await wait(.7)
	place("saeed",at(228,168),Vector2.LEFT)
	await walk("saeed",[at(206,158)],110)
	cam(["saeed","thani"])
	await read(["saeed|Thani! I went to get Baba's drum. Somebody's been in our house.","saeed|It's all TIDY."])
	await fade(1,.6)
	enter("d2_search")
	s.go("village",at(505,512),Vector2.DOWN)
	s.clock.minutes = s.state.minutes
	s.audio.release()
	s.world.snap_camera()
	await fade(0,.7)

## Whatever the player has noticed can be laid on the table. He has an answer for all of it, and every answer costs him something.
func _put_to_him() -> void:
	var said := []
	while said.size()<3:
		var pages := [["three","The three stories",true],["wind","There was no wind",s.knows("no_wind")],["lamp","The lamp",s.knows("three_stones")],["hands","No bubbles, under the water",s.knows("the_dive")],["donkey","Where Alya goes at noon",s.knows("alya_noon") or s.knows("noon_donkey")]]
		var left := pages.filter(func(page): return page[2] and not page[0] in said)
		var options: Array = left.map(func(page): return page[1])
		if "three" in said: options.append("Eat your supper")
		await tell("There was a gap in the talk, the size of a question." if said.is_empty() else "He waited. He was good at waiting.")
		var pick := await ask(options.slice(-5))
		var skipped := maxi(0,options.size()-5)
		if pick+skipped>=left.size(): return
		said.append(left[pick+skipped][0])
		match said[-1]:
			"three":
				await read(["thani|You told Maryam it was night.","khalfan|Yes.","thani|You told Majid's mother it was dawn. You told Saeed it was noon."])
				await wait(1.2)
				await say("khalfan","Which one of them should I have told the truth?")
				var answer := await ask(["All of them.","Maryam. She can bear it.","Tell me, then."])
				await read([["khalfan|All right. Go and knock on Umm Majid's door and shout it at her.","khalfan|I've watched you with her. You'd get as far as the gate."],["khalfan|She can. That's why I couldn't. She'd have thanked me for it."],["khalfan|You're not a widow, Thani. You don't get a story. You get your supper."]][answer])
			"wind":
				await read(["thani|Salem says there was no wind that week.","khalfan|Salem had a fever.","thani|His curtain didn't."])
				await wait(1.6)
				await tell("He laughed. It was a real one. Then he looked at his hands until it had gone.")
				await say("khalfan:soft","You're quicker than Juma said. He said you were quick.")
			"lamp":
				await read(["thani|You mended that basket in the dark.","khalfan|My fingers know the way."])
				await say("alya","They didn't use to. You used to put your foot in the bucket.")
				await wait(1.0)
				await say("khalfan","Then the sea's done me some good.")
			"hands":
				await read(["thani|When you came down for me. There weren't any bubbles."])
				await wait(1.0)
				await read(["khalfan|I was holding my breath.","thani|So was I. There were bubbles.","khalfan|You were frightened. It's the frightened ones that leak. Have some more fish."])
			"donkey":
				await read(["thani|Alya. Where do you go, at noon?"])
				await wait(1.4)
				await tell("It was Khalfan who stopped eating.")
				await read(["alya|Where there's shade, and nobody asking.","alya|It's a rude question, Thani. It's also the first one anybody's asked me in five weeks."])
		await wait(.5)

func tidy() -> void:
	cam(["saeed","thani"])
	face("thani","saeed")
	face("saeed","thani")
	await read(["saeed|Thieves don't fold.","thani|No. This one was looking for something small. And he was sorry about it.","saeed|How can you tell he was sorry?"])
	await tell("I looked at the shirts. He'd squared the corners.")
	if await ask(["Because he put it all back.","I can't. I just hope so."])==0: await say("saeed","That's not sorry. That's hiding.")
	else: await say("saeed","Hamad says hoping's what gets you in the end.")
	note("searched")
	await fade(1,.6)
	enter("d2_night")
	travel("village",at(335,216),Vector2.DOWN)
	s.clock.minutes = s.state.minutes
	await fade(0,.7)
	await tell("I put Saeed to bed with his float. When I went back out to close the gate, the air smelled of perfume, the heavy kind, for weddings. Nobody was getting married.")

# ---------------------------------------------------------------- Alya, and the second dream

func night_walk() -> void:
	cam(["alya","thani"])
	await read(["alya:night|You're supposed to run, you know.","thani|From you?","alya:night|A woman alone at night, smelling this good? Your grandmother must have told you."])
	var names := ["Umm Al Duwais. She has sickles for hands.","You're Alya. You give me the best of the fish."]
	if s.knows("seventh"): names.append("Matar's not the only one who can count to seven.")
	var called := await ask(names)
	if called==2:
		await wait(1.2)
		await tell("She put her head back and laughed out loud. It was the first time I'd heard it. Two streets away, something in the pen laughed too.")
		await read(["alya:night|All those children sent in for their naps, for all those years.","alya:night|Nobody ever once came out and said good afternoon."])
	elif called==0: await read(["alya:night|Hands like sickles. Yes. And donkey's feet. They do go on about the feet.","alya:night|She only ever hurt men who followed her home. Nobody asks why they were following."])
	else:
		await wait(.6)
		await say("alya:night","That's a better answer than I'm used to.")
	await read(["alya:night|Khalfan never ran. The first one. He said good evening and asked if I was lost.","alya:night|I've been looking after that house for eleven years because a man asked if I was lost."])
	await walk("alya",[at(462,386)],24)
	face("alya","thani")
	await read(["alya:night|He went aboard, and I felt it, here. As if I'd had hold of a rope.","alya:night|One night it went tight. Then I felt him decide something. And I opened my hand.","thani|You let go?","alya:night|I was angry. He'd promised me the summer. I thought, then go."])
	await wait(1.2)
	await read(["alya:night|What came back has his face, and it's gentle, and it doesn't know where we keep the lamp.","alya:night|Listen. You're going to do something brave, because Juma raised you.","alya:night|If your line ever goes slack, say my name. Quietly. I don't come for shouting.","alya:night|I won't open my hand twice."])
	mark("alya_line")
	note("alya_line")
	await fade(1,.6)
	remove("alya")
	await fade(0,.7)
	await tell("There was one set of footprints in the sand where we'd been standing. I'm fairly sure they were mine.")

func sleep_two() -> void:
	await fade(1,1.4)
	s.audio.silence()
	await wait(.8)
	travel("dhow",at(82,108),Vector2.RIGHT)
	place("khalfan",at(236,108),Vector2.RIGHT)
	cam_off()
	s.world.snap_camera()
	music("dread")
	await fade(0,2.0)
	await tell("The deck was wet, and there was no wind at all.")
	await tell("Every rope on the rail was tight. Every one had a man on the end of it.")
	await walk("thani",[at(210,112)],36)
	await tell("Somebody was standing at the rail with his back to me, holding all of them.")
	await s.line.play({"tugs":[3],"dead":true,"haul":5})
	await wait(.6)
	await walk("thani",[at(219,110)],30)
	await tell("I had my hands on the rope. I had them on it. They closed on nothing, like a hand in a dream.")
	face("khalfan",at(236,130))
	await tell("The man at the rail was soaked through. He wasn't angry. He looked like somebody setting down something heavy.")
	quiet()
	s.audio.silence()
	await wait(.8)
	sfx("slack",-2)
	await tell("He opened his hand.")
	await fade(1,.5)
	sfx("whistle",-8)
	await wait(2.6)
	note("dream_deck")
	enter("d3_wake")
	travel(s.HOME,at(158,122))
	s.clock.minutes = s.state.minutes
	s.ui.chapter("Day Four","Saeed's mat was empty")
	await wait(.6)
	await fade(0,1.2)

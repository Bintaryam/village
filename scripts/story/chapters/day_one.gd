extends "res://scripts/story/kit.gd"
## The evening before, the boat, and the first night. Everybody is still being polite.

func rehearse(index: int) -> void:
	if index>s.PHASES.find("prologue"): note_all(["last_evening"])
	if index>s.PHASES.find("d1_wake"): note_all(["one_man"])
	if index>s.PHASES.find("d1_after"):
		for key in ["salem_met","gear_sorted","coffee","alya_asked","shovel","savings","savings_back"]: mark(key)
		mark("cups",3)
		note_all(["salem_fever","gear","khalfan_coffee","three_stones","old_rope","rope_money"])
	if index>s.PHASES.find("d1_fire"):
		mark("fire")
		note_all(["bu_darya"])
	if index>s.PHASES.find("d1_night"): note_all(["calling","dream_dock"])

func note_all(ids: Array) -> void:
	for id: String in ids: s.state.note(id)

# ---------------------------------------------------------------- prologue

func prologue() -> void:
	s.go("village",at(709,468),Vector2.RIGHT)
	s.world._curtain.modulate.a = 1
	music("land")
	place("juma",at(730,463),Vector2.LEFT)
	place("saeed",at(695,472),Vector2.RIGHT)
	cam(at(716,462))
	s.world.snap_camera()
	await wait(.6)
	await tell("The evening before the boats left, Saeed dropped his float off the end of the dock.")
	await fade(0,1.2)
	await read(["saeed|It went straight down!","juma|A float that sinks. Only my son could own one.","saeed|You made it!","juma|Then only your father could have made it."])
	face("juma","thani")
	await read(["juma|Thani. Come here. Hold this.","thani|Your line? You never let anyone hold your line.","juma|You're not anyone. You eat my fish."])
	await walk("thani",[at(715,468)],40)
	await read(["juma|Listen. A man down there can't shout. The rope is all the voice he's got.","juma|One tug, give me more rope. Two, leave me be, I'm working. Three...","thani|Bring you up.","juma|Three, you bring me up. You don't finish your tea. You don't stop to think."])
	quiet()
	sfx("splash")
	remove("juma")
	var rope := _rope(at(724,454),at(746,480))
	cam(at(730,470))
	await wait(1.0)
	await s.line.play({"tugs":[1,2,1,3],"lesson":true,"haul":8,"intro":"Feel for him."})
	rope.queue_free()
	sfx("splash")
	place("juma",at(730,463),Vector2.LEFT)
	cam(at(716,462))
	await wait(.8)
	await read(["juma|There. One bad float.","saeed|Baba!","juma|Show me your hands, Thani. Burned?","thani|A little."])
	if await ask(["I was afraid to let go.","I'd have held all night."])==0: await say("juma","Good. Stay afraid. That's the whole job.")
	else: await say("juma","All night, he says. Three breaths and he's a captain.")
	face("juma","saeed")
	await read(["juma|And you. Keep this dry.","saeed|It's a float.","juma|Keep it dry anyway."])
	mark("float_seen")
	await wait(.6)
	sfx("tune_a",-5)
	await tell("He sang while he coiled the rope. 'Hand over hand, the night is long.' It's the song the whole crew hauls to.")
	await tell("He always stopped before the last line.")
	await read(["thani|What comes after that?","juma|The end. You only sing the end when the man's back on deck.","juma|It's bad luck to finish a song with somebody still in the water."])
	await read(["juma|My basket's by your door. The bottom's gone. Mend it before I'm home or I'll tell everyone.","juma|And look after him. Four months. You won't even notice."])
	await fade(1,1.6)
	s.audio.silence()
	await wait(.8)
	await tell("The boats came home at the end of the summer.")
	await tell("All but one.")
	quiet()
	note_all(["last_evening"])
	s.ui.chapter("THE RED ISLAND","",4.2)
	sfx("whistle",-9)
	await wait(4.4)
	enter("d1_wake")
	travel(s.HOME,at(158,122))
	s.audio.release()
	s.ui.chapter("Day One","Five weeks after the last boat came in")
	await fade(0,1.4)

func _rope(from: Vector2, to: Vector2) -> Line2D:
	var rope := Line2D.new()
	rope.width = 1
	rope.default_color = Color("e3c591")
	rope.points = PackedVector2Array([from,from.lerp(to,.5)+Vector2(0,4),to])
	rope.z_index = 4
	s.world.zone.add_child(rope)
	return rope

# ---------------------------------------------------------------- who and what is where

func cast(zone: String) -> Array:
	var out := []
	match s.state.phase:
		"d1_wake": pass
		"d1_after":
			if zone=="village":
				out.append(person("salem",662,590,salem_first if not flag("salem_met") else (sort_gear if not flag("gear_sorted") else chat("salem")),not flag("gear_sorted"),Vector2.RIGHT))
				out.append(person("saeed",716,466,saeed_dock,false,Vector2.RIGHT))
				out.append(person("hamad",403,380,chat("hamad")))
				out.append(person("obaid",204,404,chat("obaid"),false,Vector2.UP))
				out.append(person("yousef",568,455,chat("yousef")))
				out.append(person("noura",273,405,chat("noura")))
				out.append(person("mohammed",250,409,chat("noura"),false,Vector2.RIGHT))
			if zone=="fisher":
				out.append(person("khalfan",160,150,khalfan_coffee if flag("basket") and not flag("coffee") else chat("khalfan"),not flag("coffee")))
				out.append(person("alya",301,134,alya_stones if not flag("alya_asked") else (alya_savings if flag("savings") and not flag("savings_back") else chat("alya")),not flag("alya_asked") or flag("savings") and not flag("savings_back"),Vector2.LEFT))
			if zone=="weaver":
				out.append(person("maryam",155,146,maryam_shovel if flag("alya_asked") and not flag("shovel") else chat("maryam"),flag("alya_asked") and not flag("shovel")))
				out.append(person("fatima",128,132,chat("fatima")))
			if zone=="guest": out.append(person("umm_majid",171,142,chat("umm_majid")))
		"d1_fire":
			if zone=="village":
				out.append(person("hamad",388,358,fire,true))
				for one in [["obaid",366,372],["yousef",362,388],["salem",414,386],["saeed",396,398],["fatima",380,400],["mohammed",410,398]]: out.append(person(one[0],one[1],one[2],chat(one[0]),false,Vector2(388-one[1],374-one[2])))
			if zone=="weaver": out.append(person("maryam",155,146,chat("maryam")))
			if zone=="guest": out.append(person("umm_majid",171,142,chat("umm_majid")))
		"d1_night":
			if zone=="dates_family": out.append(person("saeed",180,128,saeed_awake if not flag("saeed_night1") else chat("saeed"),not flag("saeed_night1"),Vector2.DOWN,flag("saeed_night1")))
	return out

func spots(zone: String) -> Array:
	var out := []
	var phase: String = s.state.phase
	if zone=="dates_sleep":
		if phase=="d1_night": out.append(spot("bed",145,106,"Sleep",sleep_one,true))
		else: out.append(bed("Still warm. I'd been sleeping badly since the boats came in."))
		out.append(spot("mandoos",244,90,"My mother's chest",mothers_chest))
	if zone=="dates":
		if not flag("basket") and phase in ["d1_wake","d1_after"]:
			prop("furniture/basket",at(196,160)).add_to_group("dressing")
			out.append(spot("basket",196,160,"Juma's basket",take_basket,phase=="d1_after"))
		out.append(thing("jars",102,166,"Water jars","Half full. Saeed fills them without being asked. He's been doing everything without being asked."))
	if zone=="village":
		out.append_array(landmarks())
		if phase=="d1_fire": flames()
		if phase=="d1_after":
			if flag("alya_asked") and not flag("savings"): _stones(out)
			if not flag("gear_sorted"):
				for one in [["furniture/rope",648,600],["furniture/chest",676,606],["furniture/basket",654,612]]: prop(one[0],at(one[1],one[2])).add_to_group("dressing")
	if zone=="dates_family" and phase in ["d1_wake","d1_after"]: out.append(thing("saeed_mat",139,120,"Saeed's mat","Rolled, tied and pushed to the wall, the way a guest does it. He's slept here since the boats left."))
	if zone=="clay_family": out.append(thing("juma_chest",118,98,"Juma's chest","Shirts, a broken pipe, a fish hook in a twist of cloth. The hook I caught my first fish on. He'd kept it."))
	return out

func landmarks() -> Array:
	var post := prop("investigation/mooring_post",at(739,459))
	post.add_to_group("dressing")
	_row(at(358,354),false)
	_row(at(228,397),true)
	return [
		spot("shells",380,360,"Shells by the wall",shells),
		spot("feed",252,400,"Dates by the fence",seven_heaps),
		spot("ledger",618,472,"Yousef's account book",account_book),
		thing("well",424,378,"The well","The rope has worn a groove in the stone as deep as my finger. My grandfather's hands, and his."),
		thing("tower",604,622,"The watchtower","Nobody's climbed it since the last raid, except boys on a dare."),
		thing("notice",633,182,"The mosque","Cool and swept. Somebody has left a lamp trimmed for the men who aren't back."),
		spot("post",738,468,"The rope on the last post",old_rope),
		thing("stall",576,424,"The stall","Fish, stacked in salt. Yousef says it keeps for a year. Nobody's ever left it long enough to check.")]

func _row(where: Vector2, heaps: bool) -> void:
	var row := preload("res://scripts/story/shells.gd").new()
	row.heaps = heaps
	row.count = 35 if s.day_of(s.state.phase)<2 else 36
	if flag("shell_added"): row.count += 1
	row.position = where
	row.z_index = -1
	row.add_to_group("dressing")
	s.world.zone.get_node("Foreground").add_child(row)

## Three things nobody asks you to look at. Each comes back on the last morning.
func shells() -> void:
	mark("saw_shells")
	if s.day_of(s.state.phase)==1: await tell("Three rows of shells, pushed into the sand by Maryam's gate. Thirty-five. There was a small thumbprint next to each one.")
	elif s.day_of(s.state.phase)==2: await tell("Thirty-six. She's been told he's dead, and she put one down last night anyway.")
	elif flag("shell_added"): await tell("Mine was still there. She'd straightened it.")
	elif s.day_of(s.state.phase)==3:
		await tell("Thirty-six. There was a hole ready for the next one, and nothing in it.")
		if await ask(["Put a shell in it","Leave it"])==0:
			mark("shell_added")
			sfx("sand",-10)
			for old in s.world.zone.get_node("Foreground").get_children():
				if old.is_in_group("dressing") and "count" in old and not old.heaps:
					old.count = 37
					old.queue_redraw()
			await tell("I found one with no chips in it. It took me longer than I'd have liked.")
		else: await tell("It wasn't mine to fill.")
	else: await tell("Thirty-six, and the hole for the next one. The wind had started to fill it in.")
	note("shells")

func seven_heaps() -> void:
	mark("saw_heaps")
	await tell("Dates, in small heaps along the fence. Matar has six donkeys. There were seven heaps.")
	note("heaps")

func account_book() -> void:
	if flag("saw_book"):
		await tell("Shut, with a fish on it.")
		return
	mark("saw_book")
	await tell("It was open. Every house has a page. On Juma's, and Obaid's, and Majid's, there were five weeks of flour and fish.")
	await tell("Under every week, in the same tidy hand, it said 'paid'. I know for a fact that nobody has paid him.")
	if await ask(["Turn to the last page","Close it"])==0: await tell("The last page was Yousef's own. He owed himself a great deal of money.")
	note("account_book")

## Somebody has kept this rope new for forty years. Nobody says so until they are asked the right way.
func old_rope() -> void:
	if not s.knows("old_rope"):
		await tell("A rope, tied to the last post and running straight down into the water. The post is older than I am. The rope is nearly new.")
		note("old_rope")
	else: await tell("The rope on the last post.")
	var pick := await ask(["One tug","Two tugs","Three tugs","Leave it"])
	if pick==3: return
	quiet()
	for i in pick+1:
		sfx("tug",-8)
		await wait(.42)
	await wait(1.6)
	var late: bool = s.clock.is_night() or s.is_after("d2_net")
	if pick==2 and late and not flag("rope_answered"):
		mark("rope_answered")
		sfx("creak",-10)
		await wait(.6)
		await tell("It pulled back. Only a little. The way a hand tightens on yours when its owner's asleep.")
	else: await tell(["Nothing. The rope hung there and dripped.","Nothing. Whoever's down there didn't mind being left alone.","Nothing, for as long as I could hold my breath."][pick])

func _stones(out: Array) -> void:
	var pile := prop("investigation/savings_site",at(322,571))
	pile.add_to_group("dressing")
	out.append(spot("stones",322,565,"Three pale stones",dig_savings if flag("shovel") else func(): await tell("Three stones in a row, as she said. The sand is packed hard. I'd need a shovel."),flag("shovel")))

func objective() -> String:
	match s.state.phase:
		"d1_wake": return "See who's come in, down at the shore"
		"d1_after":
			var left := []
			if not flag("gear_sorted"): left.append("Salem")
			if not flag("coffee"): left.append("Khalfan" if flag("basket") else "Juma's basket")
			if not flag("savings_back"): left.append("Alya" if not flag("alya_asked") or flag("savings") else ("Maryam's shovel" if not flag("shovel") else "the three stones"))
			return "See to: "+", ".join(left)
		"d1_fire": return "Sit with the others by the fire"
		"d1_night": return "Go home and sleep"
	return ""

func thoughts() -> Array:
	var out := []
	match s.state.phase:
		"d1_wake": out.append("Everyone else has gone down already. The beach is south-east, past the watchtower.")
		"d1_after":
			if not flag("gear_sorted"): out.append("Salem is on the beach with the gear the crew left behind.")
			if not flag("basket"): out.append("Khalfan offered to mend Juma's basket. It's in my courtyard, by the gate.")
			elif not flag("coffee"): out.append("Take the basket to Khalfan's house, the one nearest the dock.")
			if not flag("alya_asked"): out.append("Alya didn't go to meet her own husband. She'll be at home, by the kitchen.")
			elif not flag("shovel"): out.append("Maryam has a shovel. Her house is by the well.")
			elif not flag("savings"): out.append("The three stones are south of Juma's house.")
			elif not flag("savings_back"): out.append("Take the pouch to Alya.")
		"d1_fire": out.append("Hamad has lit the fire by the well.")
		"d1_night":
			if not flag("saeed_night1"): out.append("Saeed will be in the family room. I should look in on him first.")
	return out

func goals() -> Array:
	match s.state.phase:
		"d1_wake": return [{"zone":"village","at":at(664,600)}]
		"d1_after":
			var out := []
			if not flag("gear_sorted"): out.append({"zone":"village","at":at(662,590)})
			if not flag("coffee"): out.append({"zone":"fisher","at":at(160,150)} if flag("basket") else {"zone":"dates","at":at(196,160)})
			if not flag("savings_back"):
				if not flag("alya_asked") or flag("savings"): out.append({"zone":"fisher","at":at(301,134)})
				elif not flag("shovel"): out.append({"zone":"weaver","at":at(155,146)})
				else: out.append({"zone":"village","at":at(322,565)})
			return out
		"d1_fire": return [{"zone":"village","at":at(388,358)}]
		"d1_night": return [{"zone":"dates_family","at":at(180,128)}] if not flag("saeed_night1") else [{"zone":s.HOME,"at":at(145,106)}]
	return []

func tick(zone: String, where: Vector2) -> void:
	if s.state.phase=="d1_wake":
		if zone=="dates" and not flag("woken"): s.run(woken)
		elif zone=="village" and (where.x>585 and where.y>540): s.run(gathering)
	elif s.state.phase=="d1_after" and flag("gear_sorted") and flag("coffee") and flag("savings_back"): s.run(evening)

# ---------------------------------------------------------------- morning

func woken() -> void:
	mark("woken")
	place("saeed",at(224,176),Vector2.UP)
	start_walk("saeed",[at(224,166),at(214,158)],80)
	cam(at(216,150))
	await wait(.5)
	await read(["saeed|Thani! There's a boat!","thani|Whose?","saeed|I don't know. It's a boat!"])
	await walk("saeed",[at(224,166),at(224,180)],96)
	remove("saeed")
	sfx("wood",-14)

func take_basket() -> void:
	if s.state.phase=="d1_wake":
		await tell("Juma's basket. The bottom's still gone. I'd had four months to mend it, and then five weeks of not being able to look at it.")
		return
	mark("basket")
	sfx("rug",-12)
	await tell("I picked up Juma's basket. It weighed nothing at all.")

const CROWD := [["obaid",632,600],["yousef",694,617],["hamad",648,586],["maryam",652,603],["fatima",662,622],["noura",647,622],["mohammed",641,611],["umm_majid",634,614],["salem",668,592],["saeed",682,616]]

func gathering() -> void:
	mark("dhow_home",false)
	s.audio.crowd_on = true
	var boat := prop("environment/dhow_0",at(880,640))
	for one: Array in CROWD: place(one[0],at(one[1],one[2]),Vector2.RIGHT)
	place("alya",at(604,578),Vector2.RIGHT)
	await walk("thani",[at(652,628) if here().y>600 else at(627,592),at(660,632-4)] if here().y>600 else [at(627,582),at(676,582)],84)
	face("thani",at(760,606))
	cam(at(704,596),1.0)
	var sail := boat.create_tween()
	sail.tween_property(boat,"position",Vector2(778,640),7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await wait(1.6)
	await read(["obaid|That isn't our boat.","yousef|It's a trader. From up the coast.","maryam|There are men on it. Can anybody count them?"])
	await wait(1.2)
	if sail.is_running(): await sail.finished
	sfx("wood_step",-8)
	place("khalfan",at(728,612),Vector2.LEFT)
	await walk("khalfan",[at(704,608)],30)
	cam(["khalfan","saeed"])
	await wait(1.4)
	await say("saeed","One.")
	s.audio.crowd_on = false
	await wait(1.0)
	await walk("salem",[at(690,600)],30)
	await read(["salem|Khalfan?","khalfan|Salem. You look terrible.","salem|I had a fever. You know I had a fever.","khalfan|I know. I was there."])
	cam(["maryam","khalfan"],1.5)
	await say("maryam","Where are the others?")
	await wait(1.6)
	await say("khalfan:soft","The sea took them, Maryam.")
	await say("maryam","Which of them?")
	await say("khalfan:soft","All of them.")
	await wait(1.4)
	cam("umm_majid")
	await say("umm_majid","What did he say? I can't hear him. What did he say?")
	await wait(1.6)
	await tell("Nobody told her.")
	cam(["saeed","khalfan"])
	await read(["saeed|My father can swim.","khalfan|He can. He was the best of us.","saeed|Then he's only late."])
	await wait(.8)
	cam("hamad")
	await read(["hamad|God have mercy on them.","hamad|A man who comes back from the sea is owed a meal and a bed. The questions can sleep too."])
	await say("yousef","The traders say he was on the sandbar. Sitting up. Like a man whose friends are late.")
	cam("alya")
	await wait(1.0)
	await tell("Alya hadn't come down to the water. She stood at the back with her hands folded, like a guest at someone else's wedding.")
	cam(["khalfan","thani"])
	await walk("khalfan",[here()+Vector2(17,0)],40)
	face("khalfan","thani"); face("thani","khalfan")
	await read(["khalfan|You're Thani. Juma's Thani.","thani|He talked about me?","khalfan|All the way out. You've still got his basket?","thani|It's by my door. The bottom's gone.","khalfan|Then bring it to me. I'm good with broken things."])
	start_walk("khalfan",[at(646,592),at(610,574)],44)
	await wait(1.4)
	start_walk("alya",[at(560,540)],44)
	await wait(1.2)
	await tell("They walked home the way strangers do on a narrow path. She went first, and neither of them mentioned it.")
	await fade(1,.8)
	note("one_man")
	enter("d1_after")
	await fade(0,.8)
	s.ui.chapter("Afternoon","There were things to be done, so people did them")

## The only thing Thani ever says about his father, unless he is made to.
func mothers_chest() -> void:
	await tell("My mother's chest. It smells of her when the lid opens, so I don't open it often.")
	if s.knows("other_sandal"): return
	await tell("Under the cloth there's one sandal, a man's. My father went out one evening when I was six, to bring in a net. She kept the other one, in case he needed it.")
	note("other_sandal")

func demo_end() -> void:
	await fade(1,1.0)
	quiet()
	s.ui.chapter("The Red Island","Three more days, if you want them.",5.0)
	await wait(5.2)

# ---------------------------------------------------------------- afternoon

func salem_first() -> void:
	await read(["salem|Don't stand in the wind. No, that's me. I'm the one who's been ill.","salem|It was my place, Thani. On the boat. I'd taken the captain's money for the season, and spent it.","salem|Then the fever came. Eight days on my back, watching the door curtain. It never moved. I got to know it very well.","salem|Khalfan had promised Alya he'd stay home this year. He came to my bed and put his hand on my head.","salem|He said, 'Stay there. I'll take your place.'"])
	if await ask(["You couldn't have known.","And you let him?"])==0: await read(["salem|That's what everyone says. It's true, too.","salem|It doesn't help at all."])
	else: await read(["salem|I couldn't lift a cup.","salem|But yes. I've asked it that way as well."])
	mark("salem_met")
	note("salem_fever")
	await sort_gear()

func sort_gear() -> void:
	await read(["salem|Help me with this. It's what the crew left ashore. Their families will want it, and I can't make my eyes work.","salem|Fatima puts something pretty on whatever Obaid owns. Majid's mother sews in red thread, so he can't lose it.","salem|And Juma never kept a thing he couldn't sing to."])
	var things := [["A nose clip on a cord. There's one blue bead threaded next to it.",0,"Obaid's. She told him he had to look nice down there. He wore it in front of the whole crew."],["A leather finger guard. There's a line of red stitching inside the cuff.",1,"Majid's. Nineteen years old. She sewed his name in it, look, in case the sea wanted to return it."],["A little clay drum, cracked, with a new skin on it.",2,"Juma's. He'd mended it to take, and then left it so the boy could practise."]]
	for item: Array in things:
		while true:
			await tell(item[0])
			var guess := await ask(["Obaid's","Majid's","Juma's"])
			if guess==item[1]: break
			await say("salem",["No. There'd be something of Fatima's on it.","No. There'd be red thread in it somewhere.","No. You couldn't sing to that."][guess])
		await say("salem",item[2])
	await read(["salem|You take them round. Tomorrow, when they've slept.","salem|I hauled Khalfan's line for eleven years. He dived and I stood there and held on. That's all I ever did.","salem|You trust that man with your breath, Thani. And the one time it mattered, he had somebody else on the rope."])
	mark("gear_sorted")
	note("gear")

func khalfan_coffee() -> void:
	face("khalfan","thani")
	cam(["khalfan","thani"])
	await read(["khalfan|You brought it. Good. Put it there.","khalfan|Sit. Alya's made coffee. I'm told I used to like it."])
	sfx("pour",-8)
	await tell("He poured with his left hand and held the little cup out with his right, the way you should.")
	await read(["khalfan|You drink it like Juma. As if somebody's going to take it off you."])
	var cups := 1
	if await ask(["Hold out the cup again","Shake the cup: enough"])==0:
		sfx("pour",-8)
		cups = 2
		await say("khalfan","Good. Alya says I pour as if I'm bailing a boat.")
		if await ask(["Hold out the cup again","Shake the cup: enough"])==0:
			sfx("pour",-8)
			cups = 3
			await read(["khalfan|That's three. You know what you've done, don't you?","khalfan|If anyone ever comes for this house, you've got to stand in the door with me.","thani|And you'd stand in mine.","khalfan|I would, you know."])
	mark("cups",cups)
	if cups<3: await say("khalfan","Careful man. Juma would have had the pot.")
	await read(["thani|Was it quick?"])
	await wait(1.0)
	await read(["khalfan:soft|It was quick. I'll say so as often as anybody needs me to.","khalfan|Juma was singing. I'll tell you that for nothing. I never did learn how that song ends."])
	face("khalfan",at(196,152))
	await wait(.7)
	await read(["khalfan|Did he leave anything else with you? Besides the basket?","thani|Only Saeed.","khalfan|Hm. Yes. The boy.","khalfan|Leave this with me tonight. I'll have to take it all apart to do it properly."])
	mark("coffee")
	note("khalfan_coffee")

func alya_stones() -> void:
	await read(["thani|You must be glad.","alya|Must I?"])
	await wait(.8)
	await read(["alya|Before he left, he said, 'If I don't come back, dig under the three stones. There's enough there to mend the roof.'","thani|But he came back.","alya|Yes. So now I don't know who it belongs to.","alya|Would you dig it up for me, Thani? They're south of Juma's house. I'd rather he didn't see me doing it.","alya|Maryam has a shovel. Obaid's."])
	mark("alya_asked")

func maryam_shovel() -> void:
	await read(["maryam|Three bowls. Me, Fatima, and whoever's late.","maryam|I know what he said on the beach. I heard him. My hands haven't, that's all.","thani|I came to ask for a shovel.","maryam|Behind the door. Bring it back clean. Obaid never did."])
	mark("shovel")
	sfx("wood",-12)
	await tell("The handle was worn thin in two places. I put my hands somewhere else.")

func dig_savings() -> void:
	face("thani",at(322,565))
	cam(at(322,560))
	for i in 3:
		sfx("dig",-5)
		await wait(.55)
	get_tree().call_group("dressing","queue_free")
	prop("investigation/excavated",at(322,571))
	var pouch := prop("investigation/savings_find",at(322,560))
	pouch.create_tween().tween_property(pouch,"position:y",546.0,.4)
	await wait(.9)
	await tell("A pouch. Coins, two gold earrings, and a comb with a tooth missing. Nobody buries a comb to mend a roof.")
	mark("savings")

func alya_savings() -> void:
	await wait(.4)
	await tell("She held it without opening it.")
	await read(["alya|It's lighter than I remember. It took both of us to bury it. He held the lamp.","alya|I asked him last night where the lamp was. He didn't know we had one.","alya|His agal's on its nail. He keeps hanging his scarf on it, as if it were only a nail."])
	if await ask(["He's been through a lot.","What do you mean?"])==0: await say("alya","So everyone tells me.")
	else: await say("alya","I mean we've lost a lamp, Thani.")
	await say("alya","Thank you. You're a good boy. Don't let anybody make use of it.")
	mark("savings_back")
	note("three_stones")

func saeed_dock() -> void:
	await read(["saeed|I'm not crying. I'm looking.","saeed|He said four months. It's five and a bit. He's never been on time for anything."])
	if await ask(["Sit with him","Tell him to come home"])==0: await tell("We sat with our feet over the edge. He counted the boats. He got the same number I did.")
	else: await say("saeed","When it's dark. He might not have a lamp.")

# ---------------------------------------------------------------- the fire

func flames() -> void:
	var fire_light := Node2D.new()
	fire_light.position = at(388,372)
	fire_light.add_to_group("dressing")
	fire_light.set_script(preload("res://scripts/story/flames.gd"))
	s.world.zone.get_node("Foreground").add_child(fire_light)

func evening() -> void:
	await fade(1,.7)
	enter("d1_fire")
	await fade(0,.8)
	s.ui.chapter("Evening","Hamad lit a fire by the well")

func fire() -> void:
	mark("fire")
	await walk("thani",[at(400,404) if here().y>380 else here()],50)
	for id in ["hamad","obaid","yousef","salem","saeed","fatima","mohammed"]: face(id,at(388,374))
	cam(at(388,372))
	await read(["yousef|So my cousin finds a falcon on his roof. Worth more than the roof. And what does he do?","obaid|He grills it.","yousef|You've heard it.","obaid|I was there. It was dry."])
	await wait(.6)
	await read(["fatima|Tell the one about the sea, Uncle Hamad.","hamad|Not tonight.","mohammed|Please. The one that shouts."])
	await wait(.9)
	face("hamad","saeed")
	await read(["hamad|You're out in a boat. It's dark, and there's no wind. And you hear a man calling from the water.","hamad|He says, 'Help me.' He tells you his name. He says he has children.","hamad|And you're a good man, so you throw him a rope."])
	await say("fatima","And then?")
	await wait(1.2)
	await read(["hamad|And then there's no boat.","hamad|That's Bu Darya. The Father of the Sea. He learned to shout like a drowning man, because he learned what we're like."])
	await read(["saeed|How do you know if it's him or a real man?","hamad|You don't. That's why you never answer.","saeed|Never?","hamad|My father taught me, and I'm teaching you. You turn your face to the land and you keep walking."])
	await wait(.8)
	cam("saeed")
	await say("saeed","What if it's my father?")
	await wait(2.0)
	cam(at(388,372))
	await say("obaid","Eat your dates, boy.")
	note("bu_darya")
	await fade(1,1.0)
	enter("d1_night")
	travel("village",at(568,470),Vector2.LEFT)
	place("salem",at(584,474),Vector2.LEFT)
	cam(["salem","thani"],1.5)
	s.world.snap_camera()
	s.clock.minutes = s.state.minutes
	s.audio.silence()
	await fade(0,1.0)
	await say("salem","I'm that way. Get some sleep. It's what people say, isn't it?")
	await wait(1.4)
	sfx("calling",-4)
	await wait(3.6)
	await tell("Far out, past the last boat, a man was calling.")
	await say("salem","Keep walking.")
	if await ask(["Stop and listen","Keep walking"])==0:
		mark("listened")
		face("thani",at(760,480))
		sfx("calling",-1)
		await wait(4.6)
		await tell("It was one word, over and over, with the front of it washed off. '...ani. ...ani.'")
		await read(["salem|Thani. Don't. Turn round."])
		if await ask(["Call back to him","Turn my face to the land"])==0:
			mark("answered")
			await say("thani","I'M HERE!")
			await walk("salem",[here()+Vector2(9,0)],110)
			await say("salem","Are you mad? You'll drown the whole village!")
			await wait(2.2)
			await tell("The calling stopped at once. As if it had heard me.")
		else: await tell("I turned my face to the land. It's harder than it sounds. Your ears stay where they are.")
	else: await tell("I kept walking. It went on for a long time. I counted the steps to my own door so I'd have something else to hear.")
	note("calling")
	await fade(1,.7)
	travel("village",at(335,216),Vector2.UP)
	remove("salem")
	await fade(0,.7)

func saeed_awake() -> void:
	await read(["saeed|Did you hear it?"])
	var pick := await ask(["It was only the wind.","I heard it."])
	if pick==0:
		mark("lied_wind")
		await read(["saeed|There isn't any wind.","saeed|It's all right. Hamad says you're supposed to pretend."])
	else: await read(["saeed|Hamad said not to answer. So I didn't.","saeed|I put my hands over my ears. Is that the same as turning round?"])
	await tell("I sat with him until his breathing went slow. He had the float in his fist.")
	mark("saeed_night1")

func sleep_one() -> void:
	if not flag("saeed_night1"):
		await tell("I should look in on Saeed first. The family room, across the yard.")
		return
	await fade(1,1.4)
	s.audio.silence()
	await wait(1.0)
	travel("endless_sea",at(300,160),Vector2.LEFT)
	var water: Node2D = preload("res://scripts/story/sea_surface.gd").new()
	water.z_index = -1
	water.drowned = true
	s.world.zone.add_child(water)
	cam_off()
	s.world.snap_camera()
	s.audio.release()
	await fade(0,2.0)
	await tell("I dreamed I was on our dock, and the village was gone from the end of it.")
	quiet()
	await _dream_walk(150)
	await tell("Then I looked down. It was all there, a long way under the dock. Our houses, our well. Somebody had lit every lamp.")
	quiet()
	sfx("whistle",-6)
	await wait(2.4)
	await _dream_walk(108)
	await tell("Somebody was whistling Juma's tune. He got as far as the last line, and waited.")
	water.opened = .01
	await wait(1.4)
	await tell("Down in the water, one by one, the doors were opening.")
	await fade(1,1.8)
	note("dream_dock")
	await s.dream.play()
	enter("d2_wake")
	travel(s.HOME,at(158,122))
	s.clock.minutes = s.state.minutes
	await wait(.6)
	s.ui.chapter("Day Two","Somebody had been to the house before sunrise")
	await fade(0,1.4)

## The dreamer walks. Holding any direction is enough, and so is waiting.
func _dream_walk(x: float) -> void:
	var player: CharacterBody2D = s.world.player
	var patience := 0.0
	while player.position.x>x:
		var delta := minf(get_process_delta_time(),.05)
		patience += delta
		var held: bool = player.movement_input.read_direction().length()>.2
		s.world._touch.visible = s.touch()
		if held or patience>1.6:
			player.turn(Vector2.LEFT)
			player.position.x -= delta*(46 if held else 26)
			player.appearance.show_motion(player.facing,true,delta)
		await get_tree().process_frame
	player.appearance.show_motion(player.facing,false,0)
	s.world._touch.visible = false

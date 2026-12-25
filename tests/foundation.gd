extends SceneTree
var w
var s
var f
var failures: Array[String] = []

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	w = load("res://scenes/world/world.tscn").instantiate()
	root.add_child(w)
	current_scene = w
	await steps(3)
	s = w.story
	f = s.foundation
	check(w.zone_id==f.config.home_room,"Start inside personal home")
	check(f.clock.stamp().day==0 and f.clock.stamp().hour==7,"Day zero morning")
	f.open_start_menu(false)
	check(f.panel.rows[0].id=="new_game" and not w.player.movement_enabled,"Fresh title locks movement and offers a new game")
	f.command("new_game")
	check(not f.at_start and w.player.movement_enabled,"Start unlocks the world")
	f.open_start_menu(true)
	check(f.panel.rows[0].id=="resume","Restored title offers Continue")
	f.command("new_game")
	check(f.panel.rows[0].id=="confirm","Replacing a save requires confirmation")
	f.command("cancel")
	check(f.at_start and f.panel.rows[0].id=="resume","Cancelling replacement retains Continue")
	f.command("resume")
	await steps(25)
	s.on_travel("village",f.config.home)
	s.on_travel(f.config.home,"village")
	check(s.state.houses.is_empty() and s.state.entries.is_empty(),"Home doesn't count as a visited neighbour")
	for hour in [7,12,16,18,22]:
		f.clock.set_hour(hour)
		check(f.clock.period()=={7:"Morning",12:"Midday",16:"Afternoon",18:"Sunset",22:"Night"}[hour],"Configured time period")
	f.lighting._process(0)
	var indoor: Color = f.lighting.modulation.color
	w.open_zone("village")
	f.lighting._process(0)
	var outdoor: Color = f.lighting.modulation.color
	check(indoor.r>outdoor.r and outdoor.r>.35,"Night interiors stay warmer and outdoors remains readable")
	f.clock.set_hour(18)
	f.lighting._process(0)
	var sunset: Color = f.lighting.modulation.color
	f.clock.minutes += .1
	f.lighting._process(0)
	check(absf(sunset.r-f.lighting.modulation.color.r)<.01,"Palette changes smoothly across period boundary")
	w.open_zone(f.config.home_room,"view")
	f.clock.minutes = 420
	var initial: float = f.clock.minutes
	f.clock.tick(60,true)
	check(is_equal_approx(f.clock.minutes,initial+60),"One real minute equals one game hour")
	f.clock.minutes = 1439
	f.clock.tick(2,true)
	check(f.clock.stamp().day==1 and f.clock.stamp().hour==0,"Midnight advances day")
	f.clock.minutes = 420
	s.ui.toggle_notebook()
	await steps(15)
	initial = f.clock.minutes
	await steps(60)
	check(f.clock.minutes==initial,"Notebook pauses clock")
	s.ui.close()
	f.focused = false
	await steps(60)
	check(f.clock.minutes==initial,"Inactive application pauses time")
	f.focused = true
	f._process(30)
	check(f.clock.minutes==initial,"Suspended-frame delta does not advance time")
	f.pause_menu()
	await steps(60)
	check(f.clock.minutes==initial,"Pause menu pauses time")
	f.close_panel()
	await steps(22)
	w.move_player_to(Vector2(244,90))
	await steps(3)
	s.interact()
	await steps(3)
	check(s.ui.mode=="storage" and f.storage.quantities.is_empty(),"Mandoos opens empty")
	check(f._chest.texture.resource_path.ends_with("mandoos_open.png"),"Open chest art")
	f.close_panel()
	await steps(3)
	check(f._chest.texture.resource_path.ends_with("mandoos_closed.png"),"Chest closes")
	f.clock.set_hour(12)
	f.execute("bed")
	check(s.ui.toast=="I'm not tired yet.","Daytime bed feedback")
	f.clock.minutes = 23*60
	var night: int = f.clock.night_id()
	var distribution: Dictionary = {}
	f.sleep.rng.seed = 31
	for i in range(500):
		var hours: int = f.sleep.duration()
		distribution[hours] = int(distribution.get(hours,0))+1
	check(distribution.get(6,0)+distribution.get(8,0)>350,"Six-to-eight hour sleeps are most common")
	var original: Array = f.config.sleep
	f.config.sleep = [{"hours":3,"weight":1}]
	f.clock.frozen = true
	await f.perform_sleep()
	check(f.clock.stamp().day==1 and f.clock.stamp().hour==2,"Short sleep can wake before sunrise")
	check(s.state.last_sleep_night==night and not f.sleep.allowed(f.clock,s.state.last_sleep_night),"Midnight cannot permit a second sleep")
	f.clock.set_hour(22)
	check(f.sleep.allowed(f.clock,s.state.last_sleep_night),"Next night restores eligibility")
	f.config.sleep = original
	f.clock.minutes = 600
	f.clock.frozen = false
	s.state.discover("empty_village")
	var stamp: Dictionary = s.state.entries[0].game_time.duplicate()
	f.clock.minutes += 300
	s.state.discover("empty_village")
	check(s.state.entries.size()==1 and s.state.entries[0].game_time==stamp,"Repeated observation preserves original in-game time")
	check(s.person_name("sailor")=="Khalfan (Pearl diver)" and s.person_name("fisherman")=="Salem (Fisherman)","Stable names and roles")
	check(not s.state.known_names.get("sailor",false),"No name learned before encountering its speaker")
	s._speaker_changed("sailor")
	s.state.discover("returned_sailor")
	check(s.state.entries[-1].summary.begins_with("Khalfan"),"Journal uses a learned name")
	# Dedicated isolated user data in CI/headless tests; all fixture files are removed below.
	f.saves.enabled = true
	f.saves.protected_autosave = false
	for slot in ["autosave","1","2","3"]: f.saves.delete_slot(slot)
	f.storage.definitions.fixture = {"name":"Fixture","description":"Test only","icon":"res://assets/furniture/chest.png"}
	check(f.storage.add("fixture",2) and not f.storage.add("unknown"),"Generic collectible registry accepts stable authored IDs only")
	var snapshot: Dictionary = f.capture()
	check(f.saves.write_slot("autosave",snapshot),"Dedicated autosave writes")
	for slot in ["1","2","3"]:
		check(f.saves.write_slot(slot,snapshot),"Manual slot writes")
		check(not f.saves.write_slot(slot,snapshot),"Overwrite requires confirmation")
		check(f.saves.write_slot(slot,snapshot,true),"Confirmed overwrite succeeds")
	var normal_auto := FileAccess.get_file_as_string(f.saves.path("autosave"))
	var manual := FileAccess.get_file_as_string(f.saves.path("1"))
	f.clock.minutes = 1200
	check(f.apply_snapshot(f.saves.read_slot("1")),"Load validates and restores a manual slot")
	check(f.clock.minutes==snapshot.clock_minutes and f.storage.quantities.fixture==2 and s.state.entries[0].game_time==stamp,"Clock, storage, sleep and journal persist")
	var before_test: Dictionary = f.capture()
	for preset: Dictionary in f.config.checkpoints:
		f.developer.preset(preset)
		check(f.developer.active and f.saves.debug_session,"Checkpoints use isolated saves")
		check(w.zone_id==preset.get("zone",f.config.home_room),"Checkpoint places player coherently")
	check(s.event.completed() and s.event.actors.size()==3,"Aftermath preset includes event state and relevant NPCs")
	f.clock.minutes += 1440
	f.autosave()
	f.developer.exit_session()
	check(f.clock.minutes==before_test.clock_minutes and s.state.entries.size()==before_test.entries.size(),"Exit testing restores exact normal session")
	check(FileAccess.get_file_as_string(f.saves.path("autosave"))==normal_auto and FileAccess.get_file_as_string(f.saves.path("1"))==manual,"Testing never overwrites autosave or manual files")
	ProjectSettings.set_setting("red_island/development_tools",false)
	check(not f.developer.enabled(),"Configuration disables developer tools")
	f.developer.preset(f.config.checkpoints[2])
	check(not f.developer.active,"Disabled checkpoint API cannot enter testing")
	ProjectSettings.set_setting("red_island/development_tools",true)
	# Corrupt/incompatible files are not silently replaced.
	var file := FileAccess.open(f.saves.path("autosave"),FileAccess.WRITE)
	file.store_string("{broken");file.close()
	check(f.saves.read_slot("autosave").is_empty(),"Corrupted save rejected")
	f.saves.write_slot("2",snapshot,true)
	check(f.saves.protected_autosave,"Manual save does not unlock protected autosave")
	f.autosave()
	check(FileAccess.get_file_as_string(f.saves.path("autosave"))=="{broken","Corrupted autosave is preserved")
	f.saves.delete_slot("autosave")
	# Legacy entries retain unknown historical time instead of fabricated dates.
	var legacy: Dictionary = snapshot.duplicate(true)
	legacy.version = 3
	legacy.erase("clock_minutes")
	for entry: Dictionary in legacy.entries: entry.erase("game_time")
	check(f.apply_snapshot(legacy) and s.state.entries[0].game_time==null,"Legacy journal migration does not invent timestamps")
	for slot in ["autosave","1","2","3"]: f.saves.delete_slot(slot)
	f.saves.debug_session = true
	DirAccess.remove_absolute(f.saves.path("autosave"))
	DirAccess.remove_absolute(f.saves.path("autosave")+".bak")
	f.saves.enabled = false
	w.queue_free()
	await steps(4)
	if failures.is_empty(): print("Foundation passed: home, clock, pauses, sleep/night IDs, storage, names, timestamp persistence, save slots, migration, corruption and debug isolation.")
	else:
		for message in failures: push_error(message)
	quit(0 if failures.is_empty() else 1)

func steps(count: int) -> void:
	for i in range(count): await physics_frame

func check(value: bool, message: String) -> void:
	if not value: failures.append(message)

extends "res://scripts/world/world.gd"
## Explicit developer QA export only; production excludes tests and this copied fixture.
func show_start_menu() -> bool:
	return false

func _ready() -> void:
	super._ready()
	story.state.storage_enabled = false
	story.foundation.saves.enabled = false

func _input(event_input: InputEvent) -> void:
	if not event_input is InputEventKey or not event_input.pressed or event_input.echo: return
	match event_input.keycode:
		KEY_0:
			story.state.storage_enabled = true
			story.foundation.saves.enabled = true
			story.save_checkpoint()
		KEY_F11:
			story.foundation.developer.begin()
			var label: String = JavaScriptBridge.eval("window.redIslandCheckpoint || 'Mirror'")
			story.foundation.developer.chapter(label)
			story.ui.toast_time = 0
		KEY_F12:
			story.ui.entries = story.state.entries.duplicate(true)
			if story.ui.entries.is_empty(): return
			story.ui.entries[0].title = "The sound of a familiar voice on the other side of the village"
			story.ui.toggle_notebook()
		KEY_1:
			if story.ui.mode!="": story.ui.close()
			story.state.events.clear()
			story.state.entries.clear()
			story.state.houses.clear()
			story.state.entered.clear()
			story.state.elapsed = 0
			story.state.arrival = 0
			story.state.dispersal = 0
			story.ui.entries = story.state.entries
			open_zone("village")
		KEY_2:
			story.state.events["shoreline_gathering.started"] = true
			story.state.arrival = 12
			open_zone("village")
			move_player_to(Vector2(654,608))
		KEY_3:
			story.start_dialogue("gathering")
		KEY_4:
			for id: String in ["empty_village","shore_gathering","returned_sailor","missing_crew","waiting_return"]: story.state.discover(id)
			story.ui.toggle_notebook()
		KEY_5:
			story.state.events["shoreline_gathering.started"] = true
			story.state.events["shoreline_gathering.completed"] = true
			story.state.arrival = 12
			story.state.dispersal = 18
			open_zone("village")
			move_player_to(Vector2(662,576))
		KEY_7:
			_install_zone(_read_zone("village"),Vector2(716,465))
		KEY_6:
			open_zone("merchant_majlis","view")
		KEY_F9:
			# Seed the ending in this isolated browser fixture, then test real saves.
			var developer: RefCounted = story.foundation.developer
			developer.begin()
			developer.chapter("Dock ready")
			story.foundation.saves.debug_session = false
			developer.active = false
			story.save_checkpoint()
		KEY_F10:
			story.state.discover("merchant_clue")
			story.state.discover("shell_cache")
			_install_zone(_read_zone("merchant"),Vector2(265,135))
		KEY_F2:
			_install_zone(_read_zone("village"), Vector2(509, 512))
		KEY_F3:
			story.state.events["shoreline_gathering.started"] = true
			story.state.events["shoreline_gathering.completed"] = true
			story.state.arrival = 12
			story.state.dispersal = 18
			story._conversation_finished("aisha_shovel")
			_install_zone(_read_zone("weaver"), Vector2(228, 162))
		KEY_F4, KEY_F5, KEY_F6, KEY_F7:
			var spot: Dictionary = story.investigations.data.burials[event_input.keycode - KEY_F4]
			_install_zone(_read_zone("village"), story.EVENT.point(spot.at) + Vector2(-19, 7))

func _process(delta: float) -> void:
	super._process(delta)
	if not is_instance_valid(story) or not is_instance_valid(story.ui): return
	var ids: Array = []
	for entry: Dictionary in story.state.entries: ids.append(entry.id)
	JavaScriptBridge.eval("window.__redIslandQA = "+JSON.stringify({"beat":story.finale.stage,"mode":story.ui.mode,"line":story.ui.line_index,"wait":story.ui.wait,"entries":ids,"at":[player.position.x,player.position.y],"nearest":story.nearest,"scroll":story.ui.book.scroll,"completed":story.event.completed(),"actors":story.event.actors.size(),"pad":_touch.visible,"zone":zone_id,"minutes":story.foundation.clock.minutes,"stamp":story.foundation.clock.stamp(),"dev":story.foundation.developer.active,"rows":story.foundation.panel.rows,"panel_title":story.foundation.panel.title,"panel_scroll":story.foundation.panel.scroll,"chest":story.foundation._chest.texture.resource_path if is_instance_valid(story.foundation._chest) else "","speaker":story.ui.definition.lines[story.ui.line_index].speaker if story.ui.mode=="dialogue" else "","sleep_night":story.state.last_sleep_night,"transition":_transitioning,"reveal":story.ui.dialogue_text.visible_characters,"typewriter":story.ui.typewriter,"sea_done":story.state.events.get("endless_sea.completed",false),"animals":story.investigations.animal_count(),"autosave":story.foundation.saves.read_slot("autosave").get("clock_minutes",-1),"interaction_ready":story._cooldown<=0,"ending_frame":story.finale.cinematic,"version":story.ui.version}))

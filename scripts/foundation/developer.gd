extends RefCounted
## Checkpoints are data, not teleports. Normal saves are never used by test sessions.
var app: Node2D
var normal_snapshot: Dictionary = {}
var active := false
var normal_protected := false

func enabled() -> bool:
	return ProjectSettings.get_setting("red_island/development_tools",false) and not OS.has_feature("production")

func begin() -> void:
	if not enabled() or app.story.world.zone_id == "endless_sea": return
	if active: return
	normal_snapshot = app.capture().duplicate(true)
	normal_protected = app.saves.protected_autosave
	app.saves.protected_autosave = false
	active = true
	app.saves.debug_session = true

func exit_session() -> void:
	if not active: return
	active = false
	app._save_pending = false
	app.saves.debug_session = false
	app.saves.protected_autosave = normal_protected
	app.apply_snapshot(normal_snapshot)
	normal_snapshot.clear()

func preset(definition: Dictionary) -> void:
	if not enabled(): return
	begin()
	if not active: return
	var fresh: RefCounted = app.story.STATE.new()
	var data: Dictionary = fresh.snapshot(definition.get("zone",app.config.home_room),Vector2(191,137))
	for key in ["events","conversations","houses","entered","arrival","dispersal","elapsed","known_names","at"]:
		if definition.has(key): data[key] = definition[key].duplicate(true) if definition[key] is Dictionary or definition[key] is Array else definition[key]
	data.clock_minutes = definition.get("minutes",420)
	data.clock_frozen = false
	data.storage = {}
	app.apply_snapshot(data)
	for observation: Dictionary in definition.get("discoveries",[]):
		app.clock.minutes = observation.minutes
		app.story.state.discover(observation.id)
	app.clock.minutes = definition.get("minutes",420)
	app.story.event.install()
	app.story.save_checkpoint()

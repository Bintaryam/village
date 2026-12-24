extends RefCounted
## The durable checkpoint remains on the village dock until the return completes.
const THRESHOLD := Rect2(725, 454, 15, 24)
const RECOVERY := Vector2(704, 465)
var story: Node2D
var entry_minutes := 0.0
var original_hud := true

func active() -> bool:
	return story.world.zone_id == "endless_sea"

func tick() -> void:
	var world: Node2D = story.world
	if world._transitioning or story.ui.mode != "": return
	if active():
		if world.player.position.x < 116: travel(false)
	elif world.zone_id == "village" and story.event.completed() and not story.state.events.get("endless_sea.completed", false) and not story.state.events.get("finale_agreed",false):
		if THRESHOLD.has_point(world.player.position) and world.player.velocity.x > 0: travel(true)

func travel(entering: bool) -> void:
	var world: Node2D = story.world
	if world._transitioning or entering == active(): return
	world._transitioning = true
	world.player.movement_enabled = false
	if entering:
		entry_minutes = story.foundation.clock.minutes
		original_hud = world._touch.visible
		story.ui.quiet_scene = true
		story.foundation.save_at("village", RECOVERY)
		story.audio.fade_village()
	await world._fade_to(1.0, 0.75).finished
	if entering:
		world.open_zone("endless_sea")
	else:
		world._install_zone(world._read_zone("village"), RECOVERY, Vector2.LEFT)
		story.foundation.clock.minutes = entry_minutes
		story.state.events["endless_sea.completed"] = true
		story.state.discover("endless_sea_swimmers")
		story.ui.quiet_scene = false
		world._touch.visible = original_hud or world._touch.visible
	await world._fade_to(0.0, 0.85).finished
	world.player.movement_enabled = true
	world._transitioning = false
	if not entering: story.save_checkpoint()

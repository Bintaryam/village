extends "res://scripts/island/place.gd"
## The picture you have been looking at since the beginning, from inside.
## Each time you walk out of it, some of its name is gone.
var gone := 0

func _init() -> void:
	arrive = Vector2(214,204)
	solids = [[0,0,384,152]]

func furnish() -> void:
	thing("water",Vector2(178,158),func(): game.pass_to("sea",Vector2(690,606)),16)

func tick(_delta: float) -> void:
	var at := me()
	if at.x>374 or at.x<10:
		world.player.position.x += -356 if at.x>374 else 356
		gone += 1
		prints.clear()
		game.sfx("knock",-14,.7)
		if gone==5: _end()
	if gone>=3: hush = 1

func _end() -> void:
	game.mode = "busy"
	game.save.data.nameless = true
	game.save.write()
	await get_tree().create_timer(5.0).timeout
	game.mode = "play"
	game.wake()

func paint() -> void:
	game.hud.shore(self,t,gone)
	game.hud.name_on(self,gone)

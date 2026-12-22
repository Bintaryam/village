extends "res://scripts/world/world.gd"
## Build only in the developer QA export. Never included in the playable build.
func _ready() -> void:
	super._ready()
	adventure._save_enabled = false
	adventure.other = false
	open_zone("village")

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed: return
	adventure.state.entered = true
	match event.keycode:
		KEY_1:
			adventure.other = false
			open_zone("merchant_majlis","view")
		KEY_2:
			adventure.other = true
			open_zone("merchant_majlis","view")
		KEY_3:
			adventure.other = true
			open_zone("weaver_family","view")
		KEY_4:
			adventure.other = true
			adventure.state.moored = true
			adventure.state.water = true
			open_zone("village","harbour")
		KEY_5:
			adventure.other = true
			open_zone("village","well_square")
		KEY_6:
			adventure.other = false
			open_zone("weaver_family","view")
		KEY_7:
			adventure.other = true
			open_zone("guest_majlis","view")
		KEY_8:
			adventure.other = false
			open_zone("merchant_majlis","view")
			move_player_to(Vector2(147,80))
		KEY_9:
			adventure.other = true
			adventure.state.shutter = true
			adventure.state.tray = 1
			open_zone("merchant_majlis","view")

# Testing

Run everything from the project root with Godot 4.5.1 on the path.

| Command | Checks |
| --- | --- |
| `XDG_DATA_HOME=$(mktemp -d) RED_ISLAND_SAVE=1 godot --headless --path . --fixed-fps 60 --script tests/island.gd` | Plays it all: it falls asleep by itself, every door and find in every world can be walked to, everybody who is lost and what they want, the city, the room and the credits world, starting again, all eleven things and what sitting with each does, rare and uncommon events, both endings and what follows, credits, title, menu, touch, and a torn save |
| The same with `-- only=routes`, `first`, `worlds`, `rest`, `rare` or `end` | One part, so that they can run side by side |
| `XDG_DATA_HOME=$(mktemp -d) RED_ISLAND_SAVE=1 godot --headless --path . --fixed-fps 60 --script tests/wander.gd -- seed=1 hours=2` | Not a pass or fail: a stranger who sees only what is on the screen, and when it finds each thing. Use it for pacing |
| `godot --headless --path . --fixed-fps 60 --script tests/smoke.gd` | Walking, camera, touch, collision, and all 58 day doorways both ways |
| `node tests/browser_smoke.cjs URL` | The Web export with a keyboard, two fingers, and a turned phone |
| `tests/export_safety.gd`, `tests/production_guard.gd` | No notes or tests in the export; no test menu in production |

Add `-- shots=folder` to `island.gd` under a display to save a picture of each screen.

**Test menu.** Development builds: press F1, or touch the small dot at the lower right of the title or menu. On the Web it needs an address ending in `?test`. It jumps to any world or ending, gives every item, makes it evening, fires each rare and uncommon event and erases the save. It can bring people home, open his room, the credits and each title. On the Web it starts from a copy of the ordinary save and keeps its own from then on. A native build needs `-- --test-save` for that. `RED_ISLAND_PRODUCTION=1` removes it. Anything new that is rare or hard to reach gets a line there.

**Only people can check** whether it frightens or moves them, whether anyone can work out the rules without words, how it sounds, and how it plays on a real phone.

# Testing

Run everything from the project root with Godot 4.5.1 on the path.

| Command | Checks |
| --- | --- |
| `XDG_DATA_HOME=$(mktemp -d) RED_ISLAND_SAVE=1 godot --headless --path . --fixed-fps 60 --script tests/island.gd` | Plays it all: every world is reachable, all ten things, all seven rare events, both endings, credits, title, menu, touch, and a torn save |
| `godot --headless --path . --fixed-fps 60 --script tests/smoke.gd` | Walking, camera, touch, collision, and all 58 day doorways both ways |
| `node tests/browser_smoke.cjs URL` | The Web export with a keyboard, two fingers, and a turned phone |
| `tests/export_safety.gd`, `tests/production_guard.gd` | No notes or tests in the export; no test menu in production |

Add `-- shots=folder` to `island.gd` under a display to save a picture of each screen.

**Test menu.** Development builds: press F1, or touch the small dot at the lower right of the title or menu. On the Web it needs an address ending in `?test`. It jumps to any world or ending, gives every item, fires each rare event and erases the save. It does not write to the normal save. `RED_ISLAND_PRODUCTION=1` removes it. Anything new that is rare or hard to reach gets a line there.

**Only people can check** whether it frightens or moves them, whether anyone can work out the rules without words, how it sounds, and how it plays on a real phone.

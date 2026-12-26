# Testing

Run everything from the project root with Godot 4.5.1 on the path.

| Command | Checks |
| --- | --- |
| `python3 tests/validate_content.py` | Zones, doors, and that every speaker, portrait and notebook entry named by the story exists |
| `godot --headless --path . --fixed-fps 60 --script tests/smoke.gd` | Walking, camera, touch, collision, and all 58 doorways both ways |
| `XDG_DATA_HOME=$(mktemp -d) godot --headless --path . --script tests/saves.gd` | Torn, foreign and damaged saves, the backup, and test isolation |
| `tests/run_routes.sh` | A bot plays the whole game with key events, to each of four endings, then once more reloading as it goes |
| `godot --headless --path . --fixed-fps 60 --script tests/notebook.gd` | Holding two pages together, and the shared rope, by touch |
| `godot --headless --path . --fixed-fps 60 --script tests/dreams.gd` | Every dream room by key and controller, waking up unchanged, and that no gull lands in view |
| `node tests/browser_smoke.cjs URL` | The Web export with a keyboard, two fingers, and a turned phone |

The bot fails if it gets stuck, if a line does not fit its box, if a speaker is missing, hidden or behind the box, if a prompt is misplaced, or if a reload changes the story. It runs five routes at once in separate data folders. One route: `godot --headless --path . --fixed-fps 60 --script tests/bot.gd -- route=juma from=d2_food`. Add `large` for large print. Add `shots=folder` under a display to save every line as a picture.

**Test chapters.** Development builds show a chapter list on the title when run natively, or at an address ending in `?test`. They save to a separate file. A new chapter needs an entry in `PHASES`, a `rehearse` step that sets up a truthful past, and a bot route through it. `RED_ISLAND_PRODUCTION=1` removes the list.

**Only people can check** whether it moves them, how the sound feels, how it plays on a real phone, and whether the Emirati voices ring true.

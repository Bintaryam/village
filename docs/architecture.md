# Technical contract

Godot 4.5.1-stable is the release target. Use GDScript, the Compatibility renderer, a 384 × 216 logical viewport, nearest filtering, and a single-threaded Web export. The player's physics position can retain subpixel precision. Snap the displayed camera and art to whole world pixels. Use one continuous village and scene transitions at compound gates and room thresholds. Each courtyard is open-air and each room has an architectural cutaway.

## Content and runtime

- Scenes and scripts for the reusable player, zone assembly, door, and touch input live under `scenes/` and `scripts/`.
- The scene root owns the current zone and one persistent player. Zones are assembled from authored records in `data/zones/`. The village, compounds, and furnished rooms share the same zone schema.
- The background is a PNG at world origin. Foreground art is Y-sorted against the player by its ground contact point. Paint pass-under shadows and traversable floors into the background. Ship textures and complete PNG animation frames as imported resources.
- Rectangle collision coordinates are plan footprints. Use the player's feet as the collision anchor so the visible head can overlap a wall or prop. The entire painted body never needs to fit between collision rectangles.
- Gate and room transitions use paired IDs. Each destination arrival is a point clear of colliders and outside every trigger, on the walkable side of the landing doorway. Leave enough clearance for the player to release held input and reverse direction.

## Zone data

Each zone has a matching `data/zones/<id>.json`. IDs use lowercase letters, digits, and underscores. All positions and dimensions are whole world pixels.

| Field | Meaning |
| --- | --- |
| `id`, `kind` | Stable zone ID and type, with kind `village`, `courtyard`, or `room`. |
| `size`, `ground` | World size `[width,height]` and complete `res://` ground texture path. |
| `markers` | Map from marker ID to `[x,y]`. Village starts at `arrival`. |
| `solids` | List of collision rectangles `[x,y,width,height]` from the upper-left corner. |
| `doors` | List of objects with `id`, `rect` (trigger), `arrival` (local safe landing), `target` (zone ID), and `target_door` (paired door ID). |
| `props` | List with `texture`, `at` (world anchor), optional `offset` (relative texture upper-left, default centered horizontally and resting on anchor), and optional `frames` (complete cycle of textures) with `fps`. |
| `camera_bounds` | Optional rectangle limiting the camera, otherwise the full zone. Rooms and courtyards can add background margins to frame the interior. |

Player artwork uses `res://assets/sprites/player.png` with four columns and four rows of 16 × 24 pixels. Rows are south, west, east, north. Column zero is idle. Walking cycles through columns 1, 2, 3, 2. The bottom centre is the feet anchor.

The desktop accepts WASD and arrow keys. Touch gets a directional control that supports holding, pointer changes, and release/cancellation. The Web shell owns browser safe-area and scrolling policy. Doors need no button.

## Red Island opening

`data/story/opening.json` defines the event, cast, authored paths, dialogue, conditional availability, follow-ups, inspections and discoveries. `scripts/story/` separates persistent state, scripted event staging, visual NPCs, audio, modal presentation and the notebook. `opening.gd` integrates these with the existing world and independent interaction finger; player movement and zone geometry retain their original owners. NPCs share `scenes/npc/npc.tscn` and four-direction 16 × 24 sheets, use authored routes and never block doorways or the player.

A visit counts only after a village-to-courtyard entry and that compound's subsequent exit. Rooms do not count. Arrival and dispersal use saved event flags and elapsed values; actor paths and the vessel start beyond the camera. Conversation completion applies authored event/discovery IDs. Definitions can require completed events or witnessed discovery IDs; inspections may optionally register authored discoveries. `game_state.discover(id)` is also available to environmental and future event triggers; it deduplicates and appends the authored entry at observation time. Only witnessed entries are presented.

`user://red_island_v3.json` stores visits, event and conversation states, ordered discoveries, epoch-millisecond timestamps, sequence numbers, mute and a safe player checkpoint. It does not import the old experimental save. Invalid files start fresh; unsafe positions fall back to the village arrival. Modal dialogue restarts from its first line after reload, without awarding an incomplete conversation's discovery. The browser storage test verifies actual page reload persistence.

For browser UI checks, `tools/export_story_qa.sh` temporarily installs `tests/visual_story.gd` into a separate QA export and restores the production scene through an EXIT trap. Its staging shortcuts and state bridge never enter the production export. The Actions workflow tests both exports but uploads only `build/web` as the playable artifact/Pages content.

## v0.0.3 foundation

`data/story/characters.json` maps stable actor IDs to personal names, roles and original art. Dialogue resolves labels from these definitions; learning a speaker's name permits authored named journal summaries at discovery time. Existing entries are never retimestamped. The reused home IDs are `dates`, `dates_sleep`, `dates_family` and `dates_store`; display names and home exclusion live in `foundation.json`.

`scripts/foundation/` separates the configurable global clock, inexpensive atmosphere, weighted sleep/night-cycle rules, empty item registry and quantities, atomic save slots, and isolated developer presets. `foundation.gd` routes their small modal menus through a shared scrollable panel and integrates with the existing story controller. New item definitions provide stable IDs, names, descriptions and icons; adding registered quantities signals an autosave. The empty registry creates no story collectibles.

Save schema 4 stores game-minute clock, sleep-night ID, learned names, event/conversation/house states, original per-entry in-game timestamps, environmental state, storage and a validated scene/position. Files are staged before replacing a slot, with a previous-file backup. Invalid/incompatible originals are kept and autosave protection persists even when a manual slot is saved. The original v3 journal is read once if no new save exists; older entry times remain explicitly unknown. A migration marker prevents deleted modern autosaves from resurrecting an old journal.

Developer presets are structured definitions in `foundation.json`, not teleports alone. A test session captures the normal in-memory snapshot and uses a dedicated debug file; normal manual slots are unavailable there. Exiting restores the captured normal state and autosave protection. Reload defaults to normal play. The central project development flag and a `production` export feature independently disable every developer entry point. Version comes from `application/config/version`; the export injects a Git identifier into HTML for development HUD display. The Pages workflow still publishes only the existing `build/web` output after approval.

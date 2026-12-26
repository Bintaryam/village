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

## Story

`scripts/story/story.gd` owns the game above the village: the title, the current phase, who stands where, interaction, guidance, the notebook, menus and saving. The story is a list of phases (`PHASES`), each handled by one chapter script in `scripts/story/chapters/`.

| A chapter provides | For |
| --- | --- |
| `cast(zone)`, `spots(zone)` | People and things to use here, now |
| `objective()`, `thoughts()`, `goals()` | The line at the top, the notebook's first page, the arrows |
| `tick(zone)` | Scenes that begin by themselves |
| `rehearse(phase)` | A truthful past, so tests can begin at any phase |

Scenes are ordinary coroutines written with the verbs in `kit.gd` (`say`, `tell`, `choose`, `walk`, `cam`, `note`, `flag`). `story.run(scene)` saves before and after and never during, so a scene is either done or not done. `dive.gd` is the side view under water, `line.gd` the rope held from above, `game_ui.gd` the text and menus, `coastal_audio.gd` the sound.

`dream.gd` owns the walkable dreams and `dream_room.gd` paints them. Rooms are built in memory, not in `data/zones/`, and nothing is saved while asleep. A new room needs an entry in `ROOMS`, a painter, a page in `PAGES` and a step in `tests/dreams.gd`.

`tools/extract_text.py` collects every line for a translator. Text already passes through `tr()`. Arabic would also need a new bitmap font and a mirrored notebook.

Export features: `production` hides the test chapters, and `demo` ends after the first night.

`data/story/links.json` lists which notebook pages belong together and what is said when they are joined. Joining writes a page like any other, so chapters only ask `s.knows(id)`. No link may be the only way forward.

Phase names are older than the calendar: `d2_food` is on Day Three and `d3_*` on Day Four (`DAYS`). Saves use the names, so they stay.

`state.gd` holds flags, notes, phase, minutes, zone and position in `user://the_red_island.json`, with the previous save beside it as `.bak`. A damaged file falls back to the backup. Endings reached survive New Game. Test sessions use a separate file. Older games' saves are neither read nor removed.

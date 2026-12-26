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

## The game above the village

`scripts/island/game.gd` owns modes (title, play, menu, test, credits), sleeping and waking, what is carried, rare events, Umm Al Duwais and the ending. `hud.gd` draws the title, symbols, menu, credits and test menu. `sound.gd` plays the beds and falls silent with a place's `hush`. `save.gd` keeps one file, `user://red_island_dreams.json`, with a `.bak`; the ending reached survives erasing.

By day the player is in the zones above. `places/day.gd` adds what can be used there and what changes. Each dream is one script in `places/`, built in memory on `place.gd`: it gives a size, solids, an arrival, what can be used (`thing`), what moves (`tick`), how it is painted (`paint`, `over`, `glow`) where its undiscovered things are (`secrets`), which of them need stillness (`patient`), and its doors (`way`, `landing`). `place.gd` also holds what every world shares: doors and their light, the old man, sitting with each thing, glints. `game.today` lists what is different by day (`DAY.TODAY`), and `game.some(id, odds)` rolls an uncommon dream event. A new world needs an entry in `PLACES`, a way in and out, a line in the test menu and steps in `tests/island.gd`.

The `production` export feature removes the test menu.

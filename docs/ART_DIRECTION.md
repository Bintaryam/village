# Red Island · Art direction

A fictional Emirati Gulf village drawn from the coastal building traditions of Al Jazirah Al Hamra in Ras Al Khaimah. The visual setting is a pre-oil coastal settlement at a warm, settled hour. 

## Drawing standard

| Element | Rule |
| --- | --- |
| Screen and grid | 384 × 216 logical pixels. Use a 16 × 16 construction rhythm and place individual details on whole pixels. A source pixel always occupies one world pixel. |
| View | Orthographic top-down plan with south-facing wall elevations visible. North points up. Use the same projection in the village, courtyards, and rooms. |
| Player | Draw in 16 × 24 cells. Feet are the sort and collision anchor. Use clear white kandura folds and light ghutra with a fine dark agal. Distinguish the four silhouettes at native size. |
| Doors | Usually 16–20 px clear width, with 20–26 px tall south elevations. Use dark timber jambs and a contrasting threshold. Keep the walkable opening visually clear. |
| Walls | Typical thickness 6–8 px in plan. Show about 10–16 px of south-facing elevation on a perimeter wall, with higher room volumes, occasional parapets, and restrained timber beam ends. |
| Furniture | Low seating about 11–16 px deep, woven mats about 20–60 px long, storage chests about 12–20 px wide, and small pots about 5–10 px. Leave room to pass and turn. |
| Light | Upper left. Top and upper-left planes take warmer light. Cast shadows extend down-right in compact, hard-edged shapes, using a shifted local colour. |
| Texture | Cluster grain selectively around masonry seams, plaster wear, tracks, wave marks, and woven edges. Let broad planes rest. Reserve darkest values for timber, openings, and a few contact accents. |

## Palette

Use nearby variants for material changes and animation. Colours are sRGB.

| Material | Base | Light | Dark |
| --- | --- | --- | --- |
| Sand | `#cfad79` | `#e3c591` | `#af895d` |
| Plaster and coral stone | `#d5b78d` | `#f1d9ad` | `#a37d60` |
| Weathered timber | `#805b47` | `#ae8057` | `#4d3e36` |
| Gulf water | `#4c9691` | `#79b6a5` | `#346b75` |
| Date palms | `#638060` | `#95a36e` | `#40594d` |
| Woven cloth and clay | `#a36653` | `#cc946a` | `#6e514b` |
| Kandura | `#dedbca` | `#fff3d8` | `#a89f92` |

Compose around the shore, layered compound silhouettes, and narrow lanes that occasionally open into sunlit yards. Reuse materials and proportion rules across varied plans. Give majlis rooms low wall seating and woven floor coverings, place sleeping and storage objects according to use, and keep work yards open to the sky. Draw modest religious architecture through its enclosure, prayer-hall massing, and small minaret. Avoid decorative religious text.

Use authored raster patterns for final in-game art. Texture generators may arrange hand-designed pixel marks and repeat material patterns from a recorded seed. Building footprints, routes, furnishings, and shoreline composition are authored.

The local heritage reference documents varied courtyard plans, sikkas connecting houses to the souq and mosque, and construction with coral blocks, beach rock, mangrove beams, and date palm matting. These inform the village's materials and relationships. [Ras Al Khaimah Tourism · Al Jazeera Al Hamra](https://visitrasalkhaimah.com/discover/attractions/al-jazirah-al-hamra/)

## Character identity and home

Keep 16 × 24 feet-anchored four-direction cells, shared idle/walk timing, and the existing pixel density. Men vary in complexion, facial hair and age. Every man ashore wears a white kandura and ghutra with a black agal, which is the only dark thing on him. Khalfan alone wears a white head wrap and no agal. Divers at sea wear undyed work clothes and a head wrap. Adult women have shaded black abayas and black shaylas, and a few bronze/gold facial pixels suggesting the brow, cheek wings and nose ridge of an Emirati burqa. Keep the eye opening readable from the front and side. Girls are smaller, in patterned dresses with uncovered hair and no burqa; boys have simple child-sized clothing. All designs are original, with no Freej characters or costumes copied.

The home reuses the modest dates compound. A small woven threshold identifies it. The mandoos uses warm dark timber, brass bands, corner ornaments, latch and a hinged lid, at the established furnishing scale. Day/night palette modulation stays readable; interiors retain warmer light than outdoors.

## Dreams

Dream worlds are laid out by `scripts/island/places/` from the seamless ground and objects in `assets/dream/`, one strong idea and one ground each, at the same pixel size. Darkness is a soft-edged pool, coloured, never plain black. Big things may be enlarged whole. Lamplight is never tinted. Leave the mosque lit, closed and unaltered.

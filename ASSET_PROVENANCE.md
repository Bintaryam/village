# Asset provenance

## Version 1.0.0

All original, drawn or synthesized here with Python, Pillow and NumPy. `last_art.py` draws the tall man, the spit, the sleeper, `npc/woman_black.png` (from this project's own sheet) and every seated figure again without seams; run it after `playtest_art.py`. `last_audio.py` makes the beds `grove`, `wedding`, `city` and `flat`. The new places and titles are drawn in code. `store_art.py` puts the tall man and the child into the store pictures; `tools/trailer.gd` films the trailer and, with `stills=`, the screenshots.

## Version 0.5.1

`playtest_art.py` redraws `seated_*`, `child_rest` and adds `child_small`, `child_rest_small`, `washing_*` and `bu_darya`, all from this project's own sheets or drawn with Pillow. `bed_washing` now comes from `island_more_audio.py`.

## Version 0.5.0

All original, drawn or synthesized here.

| Files | Source |
| --- | --- |
| `assets/dream/` | `dream_art.py`, drawn with Pillow and NumPy. Seated people and the resting child are cut from this project's own walking sheets |
| `bed_boat`, `bed_alley`, `bed_garden`, `bed_shore`, `her`, `call`, `far_*`, `frag_*`, `water*` in `assets/audio/` | `island_more_audio.py`, synthesized with NumPy. No recordings, samples or voices. `call` is a low horn tone, not singing |

## Version 0.4.0

All original, drawn or synthesized here.

| Files | Source |
| --- | --- |
| `assets/audio/bed_*.ogg`, `wind.wav`, `static.wav`, `home_tune.ogg` | `island_audio.py`, synthesized with NumPy. No recordings, samples or voices |
| `assets/sprites/child.png` | This project's own walking sheet with the face painted out |
| `assets/investigation/noon_donkey_*.png` | This project's donkeys without their ground shadow |
| Dream worlds, the title shore, item symbols | Drawn in code (`scripts/island/`) |
| `store/art/screenshots/` | The running game |

The 0.3.0 portraits, voices, most music and the Jersey 20 face were removed; the notes below describe the history.

## Version 0.3.0

All original, drawn or synthesized here, except the typeface.

| Files | Source |
| --- | --- |
| `assets/npc/` men and women, `assets/portraits/` | `dress.py`, `portraits.py`, `cast.py`: white kanduras, black agals, black abayas |
| `assets/audio/dream.ogg`, footsteps, `voice_0` to `voice_5` | `score.py`, synthesized with NumPy |
| `assets/fonts/red_island_large.*` | `large_font.py`, from **Jersey 20**, The Soft Type Project, SIL Open Font License 1.1, in `assets/fonts/OFL-Jersey.txt` |
| `assets/icon.png`, `store/icons/`, `store/art/` | `store_art.py`. Screenshots and the trailer are the running game |

## Version 0.2.0

All original, drawn or synthesized here. `score.py` was rewritten with a new theme: every `.ogg` except `under` replaced, along with the tune, whistle, `three` and `haul_drum`. It uses reed, plucked string, low string and hand drum, with no singing. The distant calling voice is the one from 0.1.0. `portraits.py` adds `majid_land` and `bilal_land`. The title, gulls, net, footprints and sunken village are drawn in code (`title.gd`, `gulls.gd`, `net.gd`, `footprints.gd`, `sea_surface.gd`).

## Version 0.1.0 · The Red Island

Every addition is original, drawn or synthesized by the scripts below, with one exception: the typeface.

| Files | Source | Notes |
| --- | --- | --- |
| `assets/portraits/` | `portraits.py` | 48 × 52 faces with moods, Pillow |
| `assets/deep/` | `deep.py` | The bay, the deep, swimmers and the pearl |
| `assets/npc/{juma,obaid,saeed,mohammed,yousef}.png` | `cast.py` | Recoloured and redrawn from this project's own walking sheets to match the portraits |
| `assets/investigation/dhow.png` | `deck.py` | Earlier deck with its puzzle pieces painted out |
| `assets/audio/*.ogg` and new `.wav` | `score.py` | Eight pieces and the effects, synthesized with NumPy. No recordings, samples or generative service |
| `assets/fonts/red_island_17.*` | `pixel_font.py` | Bitmap made from **Handjet** Regular, The Handjet Project, SIL Open Font License 1.1, kept in `assets/fonts/OFL.txt` |

`python3 tools/asset_generation/<script>` regenerates each. Sections below are older. Some of the art and sound they describe has since been removed, though the scripts can still draw it.

## The last crossing

`tools/asset_generation/final_sea.py` uses the existing Pillow pipeline and original sailor and swimmer pixels to draw three foreground swimmers, a distant reflection and six transformation poses. The dock and water are the original sea ground. These project assets share the existing permission terms.

The character, village, materials, furnishings, landmarks, boats, and environmental animations were created for this prototype. The in-game artwork uses original drawn pixels and authored patterns. Heritage references informed materials and building types. No reference photographs, commercial game art, downloaded sprites, generation-model images, or audio samples are embedded.

The generator uses **Python 3.12.14** and **Pillow 13.0.0**. Run `python3 tools/asset_generation/build_art.py` at the project root with that dependency installed. The renderer uses Pillow's integer-coordinate drawing primitives. Fixed seed `410271` and local deterministic seeds vary pixel clusters on materials. Authored geometry determines village routes, compound plans, scenery placement, and every doorway. Generated textures and zone records are checked in so Godot and the Web workflow can build directly from source.

The prototype makes no separate third-party asset grant. The exported Godot runtime and its bundled components are under their upstream licenses. The distribution includes the pinned engine's license and copyright notices from [Godot 4.5.1-stable](https://github.com/godotengine/godot/tree/4.5.1-stable).

## Milestone 02

Original additions include cushions, household fabrics, sandals and cooking details in the existing interior generator; mechanism sprites, counterpart materials and environmental surfaces in `tools/asset_generation/other_side.py`; and integer-coordinate state overlays in the adventure renderer. All follow the existing 16 px construction rhythm and native source-pixel scale. Counterpart textures derive solely from this project's original art. New illustrations and patterns are original project assets, without external samples or downloaded artwork. Traditional floor seating, woven geometric motifs, domestic coffee service, reed shade and fishing equipment are contextual domestic references, not sacred inscriptions.

The same generator creates six deterministic mono PCM WAV files (22,050 Hz, 16 bit) using Python's standard library: filtered coastal noise, a quiet resonant atmosphere, footsteps, wood, a chime and an original three-note motif. No recordings, third-party music, voices or generative services were used. Regenerate with `python3 tools/asset_generation/build_art.py` followed by `python3 tools/asset_generation/other_side.py`. Python 3.12 and Pillow integer drawing retain the original pipeline. These additions have the same project permission status as the existing artwork.

## Milestone 03 · Red Island

`tools/asset_generation/npcs.py` creates nine original reusable NPC sheets using the existing player as the male clothing/proportion source, shared original pixel components for women and the sailor, and native-pixel child variants. All sheets keep 16 × 24 feet-anchored cells and the established four directions. The sailor has a work shirt, striped wizar waist wrap, overlapping isama head wrap, worn cloth shading and exposed lower legs; he does not wear a full kandura. Women use modest long garments and head coverings in subdued indigo, olive and brown. No sacred text, modern accessories, downloaded art or external generation service is used. The existing original dhow is reused for the arrival.

The same Python 3.12/Pillow generator synthesizes `assets/audio/crowd.wav`: filtered breath-like noise and quiet tones suggest distant, indistinct murmurs, with no intelligible speech, voices, external samples or third-party music. Existing coast, footsteps, wood and the original motif are reused. Run `python3 tools/asset_generation/npcs.py` after the existing village art is present. The additions retain the existing project's asset permission status.

## Version 0.0.3

`tools/asset_generation/identity.py` builds original Emirati clothing variants from this project's existing sprite parts and integer-coordinate drawing primitives. It includes adult male age/complexion/wrap variants, five embroidered dress palettes with black shaylas and bronze facial burqa shapes, uncovered child-girl hair/dresses, simple child-boy clothing, and two original mandoos lid states. No copyrighted animation characters, costumes, downloaded reference pixels or external generation service are used. The home marker is an original woven textile in the existing palette. Regenerate with `npcs.py` followed by `identity.py`; existing village geometry and player artwork remain unchanged.

## Dhow and dwelling

`tools/asset_generation/voyage.py` draws the original mirror, dhow deck and dwelling with Python and Pillow, reusing this project's furniture and coral under the same terms. The deck's marked rope sequence is fictional.

## Version 0.0.4

`identity.py` revises the existing native-resolution sprite sheets with white male clothing, shaded black abayas and shaylas, bronze Emirati facial burqas with visible eyes, and age-appropriate children’s dress. Rashed retains the original maritime sprite. `investigation_art.py` draws three original donkey variants, burial marks, a shovel and button, and a water-only scene using the project's own dock drawing. Both use the existing Python/Pillow art pipeline.

`village_audio.py` synthesizes an original oud-inspired plucked theme, three brief wordless vowel-like samples, and four foot-contact sounds plus a digging scrape. The theme uses original phrases and rests. Dialogue changes each sample’s pitch and timing through character profiles. Assets use the project’s existing permission terms. No third-party recordings or sampled game audio are included.

## The forgotten pearl

The shell-marked stone and luminous pearl are original native-resolution vector drawings using integer pixel geometry and the project palette. The finale reuses existing coastal audio and adds no audio recordings.

## Narrative 13

The revised deck, household traces, mirrors and three adult working crews are original project pixel art derived from the village sprites by [revised_voyage.py](tools/asset_generation/revised_voyage.py). Run it after the earlier voyage generator. The dockless water uses the same original seeded surface in investigation_art.py. Same project permissions. See [Tidal Audio](tools/asset_generation/TIDAL_AUDIO.md) for original synthesis and reproduction details.

Milestone 14 furniture sprites and water Foley are original procedural assets from `tools/asset_generation/culture.py` (Python 3 and Pillow), authored for Red Island. The dhow callback reuses the game's original motif as a fictional musical cue. It does not represent an archival Alnahma performance.

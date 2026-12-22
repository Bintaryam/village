# Asset provenance

The character, village, materials, furnishings, landmarks, boats, and environmental animations were created for this prototype. The in-game artwork uses original drawn pixels and authored patterns. Heritage references informed materials and building types. No reference photographs, commercial game art, downloaded sprites, generation-model images, or audio samples are embedded.

The generator uses **Python 3.12.14** and **Pillow 13.0.0**. Run `python3 tools/asset_generation/build_art.py` at the project root with that dependency installed. The renderer uses Pillow's integer-coordinate drawing primitives. Fixed seed `410271` and local deterministic seeds vary pixel clusters on materials. Authored geometry determines village routes, compound plans, scenery placement, and every doorway. Generated textures and zone records are checked in so Godot and the Web workflow can build directly from source.

The prototype makes no separate third-party asset grant. The exported Godot runtime and its bundled components are under their upstream licenses. The distribution includes the pinned engine's license and copyright notices from [Godot 4.5.1-stable](https://github.com/godotengine/godot/tree/4.5.1-stable).

## Milestone 02

Original additions include cushions, household fabrics, sandals and cooking details in the existing interior generator; mechanism sprites, counterpart materials and environmental surfaces in `tools/asset_generation/other_side.py`; and integer-coordinate state overlays in the adventure renderer. All follow the existing 16 px construction rhythm and native source-pixel scale. Counterpart textures derive solely from this project's original art. New illustrations and patterns are original project assets, without external samples or downloaded artwork. Traditional floor seating, woven geometric motifs, domestic coffee service, reed shade and fishing equipment are contextual domestic references, not sacred inscriptions.

The same generator creates six deterministic mono PCM WAV files (22,050 Hz, 16 bit) using Python's standard library: filtered coastal noise, a quiet resonant atmosphere, footsteps, wood, a chime and an original three-note motif. No recordings, third-party music, voices or generative services were used. Regenerate with `python3 tools/asset_generation/build_art.py` followed by `python3 tools/asset_generation/other_side.py`. Python 3.12 and Pillow integer drawing retain the original pipeline. These additions have the same project permission status as the existing artwork.

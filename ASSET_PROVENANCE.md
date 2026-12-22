# Asset provenance

The character, village, materials, furnishings, landmarks, boats, and environmental animations were created for this prototype. The in-game artwork uses original drawn pixels and authored patterns. Heritage references informed materials and building types. No reference photographs, commercial game art, downloaded sprites, generation-model images, or audio samples are embedded.

The generator uses **Python 3.12.14** and **Pillow 13.0.0**. Run `python3 tools/asset_generation/build_art.py` at the project root with that dependency installed. The renderer uses Pillow's integer-coordinate drawing primitives. Fixed seed `410271` and local deterministic seeds vary pixel clusters on materials. Authored geometry determines village routes, compound plans, scenery placement, and every doorway. Generated textures and zone records are checked in so Godot and the Web workflow can build directly from source.

The prototype makes no separate third-party asset grant. The exported Godot runtime and its bundled components are under their upstream licenses. The distribution includes the pinned engine's license and copyright notices from [Godot 4.5.1-stable](https://github.com/godotengine/godot/tree/4.5.1-stable).

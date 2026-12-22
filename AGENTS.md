# Where the Tide Rests

Build a warm, restrained, fictional Emirati coastal village inspired by the traditional settlements of Ras Al Khaimah. Treat the creative director's phone playtest as the main feedback loop. Scope is environmental exploration through Milestone 01. Get creative direction before adding mechanics, story, progression, or other systems.

- Pin editor, CI, and official export templates to Godot **4.5.1-stable**. Use GDScript, Compatibility, and a single-threaded Web export. Keep runtime dependencies native to Godot.
- Keep the 384 × 216 viewport, 16 px construction grid, nearest filtering, and integer world art placement. Read [ART_DIRECTION.md](ART_DIRECTION.md) before adding assets. Preserve projection, palette, shadow direction, and feet anchors.
- Use the village's historical visual language with care. Respect the use of domestic, work, and religious spaces. Document the context of new cultural references and keep source art original or appropriately licensed.
- Keep reusable player, input, zone assembly, and doorway logic in `scenes/` and `scripts/`. Author geometry, solids, and placement in `data/zones/`, using the [zone contract](docs/architecture.md). Keep doorway IDs stable and pairs reciprocal. Keep entrances visible and every landing clear.
- Place art in `assets/` and generation sources in `tools/asset_generation/`. Record origin, tool version, and permission status in [ASSET_PROVENANCE.md](ASSET_PROVENANCE.md).
- Validate import, content connectivity, movement, collision, and transitions after map changes. Export and smoke-test under a URL subdirectory. Inspect actual gameplay in a compact touch viewport. Report emulation and on-device checks separately.
- Work on a branch and prepare a pull request. Keep the user's repository visibility and Pages settings as they are unless authorized to change them. PR runs build and validate. Pages publishing requires an approved main-branch workflow with `PUBLISH_PAGES` enabled. Ignore export binaries, editor caches, and local secrets.

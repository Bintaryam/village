# Repository audit

**Prompt 01 baseline** · `origin/main` at `9574c7f`, merged PR #5. `project.godot` identifies Red Island **v0.0.4**, with 4.5 project features and Compatibility rendering. The Actions editor/template pin is **Godot 4.5.1-stable**. A fresh archived checkout ran the suites with official 4.5.1 using disposable user storage.

The audit began on a clean `version-0.0.4-investigations` at `7d81db7`. Its file tree matched the fetched merged revision. Local `main` was behind the remote, so `design-foundation` was created from `origin/main`. Milestone branches for 01–04 and the `checkpoint/milestone-02` and `checkpoint/before-v003` refs preserve earlier work. No worktree changes existed to carry forward. These are audit-time observations, not live branch status.

## Architecture and assets

- `scenes/` provides world, zone, door, player, touch and shared NPC scenes. `scripts/world/` keeps one player across authored zones. `data/zones/` holds ground assets, collision footprints, props, room markers and reciprocal doors.
- `scripts/input/` and `scripts/player/` separate input, character motion and animation. `scripts/story/` integrates the opening, dialogue UI, notebook, actors, investigations, supernatural transition and audio. `scripts/foundation/` covers clock, lighting, sleep, persistence, storage, settings and developer sessions. `scripts/ui/` has a reusable list panel.
- `data/story/` authors cast IDs, opening and investigation data, foundation settings and the separate dock encounter zone. `assets/` contains existing house and room art, original character sheets, sprites, props, dhows, environmental art and generated audio. `tools/asset_generation/` is reusable original-art source. See [art direction](../../ART_DIRECTION.md) and [provenance](../../ASSET_PROVENANCE.md).
- `tests/` and `tools/` support validation, export and browser fixtures. `web/` provides the shell and notices. `.github/workflows/web.yml` pins CI, builds and tests the release, and controls Pages. See the [zone contract](../architecture.md) for authoring conventions, with older milestone descriptions treated as historical.

## Implementation status

| System | Classification | Observed evidence and limit |
| --- | --- | --- |
| Engine, build version and directory structure | Implemented and verified | Official engine, project metadata, tracked paths and Web preset inspected. The pinned Web export is single-threaded. |
| Player movement and camera | Implemented and verified | `player.gd` owns movement and foot collision. `world.gd` bounds and snaps the camera. Native smoke checks movement, animation and camera. |
| Interaction and touch controls | Implemented and verified | Nearest eligible authored point or actor is resolved by `opening.gd`. Touch and interaction controls are independent. Existing tests cover multi-touch, release, and Chromium emulation. Physical device behaviour is unverified in this audit. |
| NPC scenes and cast | Implemented but requiring refinement | Shared `npc.tscn` and native-scale pose sheets, stable cast IDs and scripted post-gathering placement. Maryam has no runtime ID. Boy artwork differs from the new head-wrap direction. |
| Dialogue and content | Implemented but requiring refinement | Authored JSON, event/discovery conditions, skippable typing and configurable babble. Tests cover the original conversation and evidence response. The future Rashed referral and Salem account are absent. |
| Opening and scripted events | Implemented and verified | Three completed neighbouring-compound visits or a 120-second active exploration fallback. Home excluded. The dhow arrival, existing conversation, dispersal and repopulation use authored staging. Exact “washed ashore” staging is not observed. |
| Notebook and tracking | Partially implemented | Deduplicated entries preserve order and in-game stamps. Tested through dialogue and persistence. Observation/Lead/Encounter kinds and structured knowledge attribution are planned. |
| Clock and day/night | Implemented and verified | Global game-minute clock, periods, day rollover, modal and suspension handling, and different room/outdoor modulation. Native suite passed. |
| Sleeping | Implemented and verified | Home sleeping mat, nighttime eligibility and night-cycle ID across midnight. Weighted duration, fade and autosave tested by existing coverage. |
| Mandoos and storage | Implemented and verified | Existing home chest, open/close art and item registry. An unclaimed collectible enters storage once. Owned evidence remains separate. |
| Autosave and Restart Game | Implemented and verified | Schema 4 snapshot, one ordinary autosave, validated safe landing, confirmed restart and separate preferences. Previous save files are retained, with migration fallback. Existing suites cover recovery, corruption handling and browser reload. |
| Developer tools | Implemented and verified | Coherent checkpoints, time, travel, reset, dialogue, audio and branch test controls. Separate debug save, captured normal state and production feature guard. Active configuration is checked at build time. |
| Environmental audio and presentation | Implemented but requiring refinement | Authored wave and crowd ambience, original theme, surface footsteps and pitched dialogue with independent settings. Source and provenance observed. Listening quality and physical phone audio were not assessed during this audit. |
| Character, architectural and reusable art | Implemented but requiring refinement | Original pixel assets and generators are present. Existing village, rooms, variants and collision layouts are reusable. Asset provenance is documented. Exact historical authenticity and wearing conventions beyond the references are unverified. |
| Scene transitions | Implemented and verified | Door travel preserves the player and uses safe landings. Validation and native traversal cover 30 village zones and 58 endpoints. Special dock travel has distinct recovery and return behaviour. |
| Investigative branches and Endless Sea | Partially implemented | Post-gathering residents, shovel, two authored finds, Rashed's evidence response, donkey counts and the first optional dock visit are present. Tests cover collection and one-time return. Proposed future branch accounts and swimming figures are absent. |
| Pearl, coral and supernatural revelations | Planned but not implemented | Future designs appear in the register. No deliberate pearl return, release use or public character reveal was found in the shipped runtime. |
| GitHub Actions | Implemented and verified | [Run 51224091579](https://github.com/Bintaryam/village/actions/runs/51224091579) succeeded for the merged baseline, including Web and browser checks. Browser evidence is CI emulation, separate from this audit's local native rerun. |
| GitHub Pages | Implemented and verified | Deployment `8778085841` succeeded for the same revision. The [public game shell](https://bintaryam.github.io/village/) returned build stamp `9574c7f`. The workflow gates deployment on eligible main runs and `PUBLISH_PAGES`. No live device playtest was performed. |
| Physical phone/Safari | Unknown or not verified | CI evidence establishes Chromium emulation only. A real phone pass should verify touch, audio activation, settings and storage under the final deployment origin. |

## Preservation and next work

Keep the 384 × 216 pixel grid, existing environment and audio, collision and safe arrivals, stable actors and authored opening, followed by the current village branches. Preserve the notebook and single autosave. Do not expand gameplay during this audit.

Incremental opportunities include extending existing dialogue conditions with explicit knowledge provenance, adding notebook kinds through a compatible migration, and giving each later chapter data-driven checkpoints. The [decision register](DECISION_REGISTER.md) flags contradictions that should be resolved before content changes.

Potential risks, inferred from code structure rather than reproduced failures:

- `opening.gd` and `foundation.gd` coordinate many cross-system actions. More direct dependencies could make load, dialogue and debug transitions hard to reason about. Extend existing data and interfaces before adding systems.
- Actor, door, discovery and save IDs cross file boundaries. Renaming or changing meanings can break older progress and conditions. Preserve IDs and test migration in isolated storage.
- Optional sea return, event timing and multiple discovery orders can interact with saves. Test suspended tabs, reload at either side of a transition and skip paths. Browser storage may be unavailable, cleared or tied to an origin.
- QA export temporarily substitutes a fixture scene and restores it afterward. Keep it out of the playable package. Confirm release configuration explicitly because test tools can be enabled in development exports.
- Author-only documents contain spoilers. Keep them out of player-facing UI and exports. Review their intended audience before pushing to a public repository.

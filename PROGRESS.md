# Milestone 01 · Coastal village

The exploration prototype includes seven accessible courtyard houses, 22 furnished rooms, and an interconnected exterior with sikkas, a shore and walkable pier, dhows, a well, souq, buri, date grove, donkey enclosure, and mosque exterior. The village, courts, and rooms use the same data-driven assembler. The player persists across doors and draws alongside foreground props according to the feet anchor.

## Verification

| Check | Result |
| --- | --- |
| Godot 4.5.1-stable | Clean project import and single-threaded Compatibility Web export using the matching official template |
| Layout validation | All 30 zones connected. All 58 doorway endpoints paired, with clear arrivals and walkable approaches. |
| Native Godot smoke test | All 58 doorway crossings, keyboard and touch movement, directional frame cycles, camera following, wall collision, and player persistence passed. |
| Chromium Web smoke test | Loaded under `/web/` without cross-origin isolation. Desktop input, mobile-emulated touch hold and release, a simultaneous touch, scrolling prevention, and portrait resizing passed. |
| GitHub Actions | Workflow passed `actionlint` locally. Hosted workflow and Pages execution are pending. |
| Art regeneration | 130 PNGs and 30 JSON zone files reproduced byte-for-byte from the generator. |
| On-device playtest | Pending on a physical phone. The portrait view uses letterboxing to preserve the pixel grid. |

The Web build contains a roughly 37 MiB uncompressed Godot WebAssembly runtime. First load time depends on the connection. GitHub Actions validates pull requests. The Pages deployment is opt-in on `main`.

## In-game captures

- [Coastal village](docs/screenshots/01-coastal-village.png)
- [Shore and harbour](docs/screenshots/02-shore-and-harbour.png)
- [Residential sikka](docs/screenshots/03-residential-sikka.png)
- [Merchant courtyard](docs/screenshots/04-merchant-courtyard.png)
- [Furnished majlis](docs/screenshots/05-furnished-majlis.png)
- [Fisher's sleeping room](docs/screenshots/06-fisher-sleeping-room.png)
- [Mobile Web interface in landscape](docs/screenshots/07-mobile-web-landscape.png)
- [Mobile Web interface in portrait](docs/screenshots/08-mobile-web-portrait.png)

## Milestone 02 — The Other Side

Implemented a complete exploration journey with environmental interactions, persistent shared world changes, four connected mechanisms, a conclusion, optional atmospheric incidents, richer domestic furnishings and original synthesized sound. Preserved the Godot 4.5.1 target, zone contracts, mobile movement and approval-gated Pages workflow. Added checkpoint recovery and an independent multi-touch action button. Developer-only content details live separately from player documentation.

Local checks: pinned-engine import and Web export; content validation across 30 zones and 58 doorway endpoints; existing movement/touch/door smoke suite; complete progression and checkpoint recovery suite; Chromium desktop and mobile emulation with simultaneous touches and portrait resize. Rendered QA scene captures were inspected, and label, landing and rendering issues corrected. No actual phone or Safari test has been performed, and first-play duration/discoverability need the creative director's playtest. Browser storage and autoplay policies remain platform-dependent.

## Milestone 03 — Red Island: The Returned Sailor

The previous experiment is checkpointed on `checkpoint/milestone-02`. Its transitions, progression, encounters and conclusion are removed from runtime. The original village, rooms, art, controller, animations, collisions, doors, coastal audio, movement pad and interaction button remain. Red Island adds the configured ten-person arrival/gathering, exact supplied dialogue and three follow-ups, gradual dispersal, modular NPC sprites, and a chronological five-observation notebook. A separate versioned local save preserves witnessed discovery order and event progress.

Validation includes all 30 zones/58 doorways, distinct completed visits and repeat exclusion, fallback, offscreen arrival, NPC route clearance, all conversation lines and silence, dispersal, both notebook follow-up orders, deduplication, modal control restoration (including doorway travel), multi-touch interaction and malformed-save recovery. Web checks use actual Chromium mobile emulation for dialogue, touch scrolling, J, portrait and real browser reload persistence; screenshots were inspected and shoreline occlusion corrected. Actual phone/Safari testing remains pending. No further story, ending or supernatural encounter is implemented.

## Version 0.0.3 — home, identity and development foundation

Preserves the Returned Sailor opening and adds named cast definitions, original adult/child clothing variants, the reused personal dates-house base, empty brass-fitted mandoos, a configurable Day 0 clock, readable day/night palettes, once-per-night weighted sleep, timestamped observations, an autosave and three confirmed manual slots. Developer checkpoints/time/navigation use an isolated save and restore normal play on exit. A central visible version and development commit identifier distinguish builds.

Native checks cover all original navigation, home-visit exclusion, opening progression, time/day rollover, modal/inactive pauses, sleep night IDs, original notebook timestamps, storage, manual slots, corruption protection, migration and developer isolation. Actual Chromium phone emulation exercises the five-tap entry, named dialogue, storage, time changes, night lighting, sleep, three manual files, confirmation, browser reload and portrait HUD. Rendered home, clothing, menus and night views were inspected. Physical phone/Safari testing remains pending. No further story chapter, supernatural encounter or collectible content is added.

## Returned Sailor · v0.0.5

v0.0.5 adds clock-driven rest and separate investigation topics for Rashed and Salem, with timestamped notebook observations, developer controls, clothing refinements and quieter audio.

## v0.0.6 · The Buried Things

Adds four recognizable sand clues to the existing village. Aisha’s shovel is in the middle of the fisher courtyard. The three-stone pouch goes back to Alya, the diving cord and living coral remain evidence, and the shell fossil goes to the Mandoos. Existing pewter-button saves remain valid. The coral’s shore placement is provisional. Salem and Rashed respond independently. Adds entrance plaques, headwear corrections, swimmers in the optional dock encounter, and isolated excavation checkpoints.

## v0.0.10 · Village polish

Eleven more rooms reward inspection. Street details respond to distance, time and the gathering. Existing conversations support period-specific lines and recognition of earlier discoveries. The notebook jumps to either end of the active filter. The signal lines, mirror and dwelling have new visual feedback. No new story gates or save fields. Use the existing village, time, Mirror, Dhow signal and Dwelling checkpoints to compare.

## v0.0.11 · Narrative reconstruction

The revised investigation, conditional testimony and final sequence supersede earlier milestone descriptions. See [the author-only tracker](docs/05-production/RECONSTRUCTION.md) for save migration and testing.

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

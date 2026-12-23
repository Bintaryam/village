# Red Island

Build a warm, restrained, fictional Emirati coastal village inspired by the traditional settlements of Ras Al Khaimah. Treat the creative director's phone playtest as the main feedback loop. The Returned Sailor opening, player home, global clock, sleeping and Mandoos form the foundation. Version 0.0.4 adds village life, first investigations and the optional Endless Sea encounter. Preserve the village and reusable controls. Do not add further story chapters, puzzles, identities, transformations or supernatural encounters without creative direction.

- Pin editor, CI, and official export templates to Godot **4.5.1-stable**. Use GDScript, Compatibility, and a single-threaded Web export. Keep runtime dependencies native to Godot.
- Keep the 384 × 216 viewport, 16 px construction grid, nearest filtering, and integer world art placement. Read [ART_DIRECTION.md](ART_DIRECTION.md) before adding assets. Preserve projection, palette, shadow direction, and feet anchors.
- Use the village's historical visual language with care. Respect the use of domestic, work, and religious spaces. Document the context of new cultural references and keep source art original or appropriately licensed.
- Keep reusable player, input, zone assembly, and doorway logic in `scenes/` and `scripts/`. Author geometry, solids, and placement in `data/zones/`, using the [zone contract](docs/architecture.md). Keep doorway IDs stable and pairs reciprocal. Keep entrances visible and every landing clear.
- Place art in `assets/` and generation sources in `tools/asset_generation/`. Record origin, tool version, and permission status in [ASSET_PROVENANCE.md](ASSET_PROVENANCE.md).
- Validate import, content connectivity, movement, collision, and transitions after map changes. Export and smoke-test under a URL subdirectory. Inspect actual gameplay in a compact touch viewport. Report emulation and on-device checks separately.
- Work on a branch and prepare a pull request. Keep the user's repository visibility and Pages settings as they are unless authorized to change them. PR runs build and validate. Pages publishing requires an approved main-branch workflow with `PUBLISH_PAGES` enabled. Ignore export binaries, editor caches, and local secrets.

## Permanent continuity rules

Red Island's existing game is its permanent foundation. Develop it incrementally. Never restart it or replace the village with generated content. Preserve completed architecture, houses, interiors, environments and artwork unless a specific refinement is requested. Extend existing systems in place and avoid duplicate or unnecessary architecture. Preserve movement, mobile controls, interaction, existing dialogue and the shoreline gathering, notebook, clock, Mandoos, autosave, Web export and deployment. A documentation request does not authorize runtime changes.

Check the branch and working tree before editing. Make a Git checkpoint before significant changes. Preserve uncommitted developer work, using a separate branch or worktree if needed. Never use destructive Git commands to solve ordinary development problems. Obtain approval before merging or publishing.

## Documentation authority

Use approved repository documents as the creative reference. Read the [decision register](docs/05-production/DECISION_REGISTER.md) and relevant design records before changing story or gameplay. Update affected documents together when decisions change. Record important decisions as CONFIRMED CANON, APPROVED DESIGN DIRECTION, PROPOSED IDEA, UNRESOLVED, INTENTIONALLY AMBIGUOUS, or REJECTED. The running game is evidence of implementation, not proof of canon. Surface contradictions between the build, documentation and new direction. Never silently pick an interpretation or invent missing decisions. Keep private author knowledge out of player-facing text until the player learns it.

## Developer testing and release checks

Whenever implementing a new gameplay mechanic, story event, character state, discovery, item, location or progression milestone, evaluate whether it should be accessible, configurable or testable through the developer tools.

Where appropriate, add trigger and reset controls, story checkpoints, coherent state presets, location teleportation, NPC dialogue-state testing, item and discovery configuration, time manipulation, and state inspection. Consider this in every implementation milestone. Every new chapter needs checkpoints so the developer can test new content without replaying the opening. Isolate developer sessions from normal player autosaves and disable the tools for production configurations.

Ordinary play uses one autosave and a confirmed Restart Game action. Use disposable user storage when testing saves, migration or restart. Test different discovery orders, optional branches and reloads for softlocks, chronology and dialogue consistency. Preserve actual in-game discovery times.

## Context Efficiency and Documentation Usage

Before each assignment, read AGENTS.md and the current instructions, select only genuinely relevant documents using [PROJECT_INDEX.md](docs/PROJECT_INDEX.md), and inspect the actual implementation when runtime behavior matters. Do not automatically read every file in `docs/`.

The immediate task is the implementation specification. The latest explicit creative-director instructions override earlier provisional ideas. AGENTS.md holds permanent technical and continuity rules; the decision register records creative status; the story documents are the narrative reference; gameplay and progression documents guide their features. Treat CONFIRMED CANON, APPROVED DESIGN DIRECTION, PROPOSED IDEA, UNRESOLVED, INTENTIONALLY AMBIGUOUS and REJECTED distinctly. Identify contradictions and never invent missing decisions.

Reuse existing systems, IDs and data structures. Avoid unnecessary subagents, duplicate investigations, repeated documentation and full-document summaries unless requested. Update only affected documents after changes, record approved decisions and unresolved questions, and distinguish the implemented game from intended design.

The public repository's Story Bible, True Chronology and character dossiers contain major spoilers. Keep author documents out of player-facing exports and game UI.

# Testing plan

Audit evidence appears in the [repository audit](REPOSITORY_AUDIT.md). It separates fresh local verification from existing CI evidence and physical phone testing.

- **Isolate the environment.** Run tests using an archived or separate checkout and disposable Godot user data. Use fresh browser contexts for save and reload tests. Never test restart or write fixtures against a player's live saves. Review diffs for scope before committing.
- **Preserve the baseline.** Run `tests/validate_content.py`, the Godot suites `smoke.gd`, `story.gd`, `foundation.gd`, and `investigations.gd`, and Web subdirectory smoke tests. Compare the pinned release and build stamp. Confirm QA fixtures are excluded and the production configuration disables developer controls.
- **Exercise phones.** Use desktop Chromium and mobile emulation for movement, interaction, notebook and settings. Record a separate real phone/Safari pass for touch targets, orientation, audio after a gesture and browser storage. Record build, browser and whether the test was simulated or physical.
- **Check progression and evidence.** Exercise normal and timed opening triggers, multiple branch orders and skipping optional encounters. Check that NPCs only reference acquired knowledge and that observations, testimony and confirmed evidence stay distinct. Assert chronological order, immutable in-game timestamps and duplicate prevention. Include checkpoint coverage for every new chapter.
- **Check recovery.** Verify suspension, sleep boundaries, supported save migration, interrupted transitions and reload on either side of a major event. Confirm invalid saves remain protected, Restart requires consent, settings persist and the debug session leaves the normal autosave intact.

## Returned Sailor · v0.0.5

Investigation coverage includes refusal, paused game clock, rest snapshot restoration, waking independently of Salem, topic availability and dream deduplication.

## Buried Things · v0.0.6

The investigations suite checks pre-gathering clues and signs, early excavation, legacy button saves, Alya’s handoff, both coral conversation orders, time and ownership persistence, and isolation when resetting evidence. The exported phone emulation captures the fisher entrance, all four sites and swimmers. It uses the real touch interaction to borrow, dig and reload. Inspect captured images for readable signage, foreground clearance and clothing details.

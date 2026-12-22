# Developer only — milestone 02 spoilers

Do not include this document, test fixtures, solutions, or screenshots of hidden content in player-facing reports or PR descriptions. This fictional village has no claim to supernatural events at any heritage site. The optional incidents are original, unnamed, and deliberately do not impersonate specific folklore figures or religious traditions.

## Experience and solution

The village well is the crossing. Its three textile-like marks foreshadow the return stone and the recurring woven diamond. Interact with its worn stone to cross; it remains a reversible crossing throughout progression. After the first crossing, still-water bowls in the weaver family room and merchant majlis offer local crossings. They always land south of the fissure. Essential discoveries are repeatable.

The counterpart's three channels visibly lead from recognizable houses/harbour to the return basin. Bright moving dashes distinguish an active connection without relying on sound. The connected mechanisms are four compact environmental puzzles:

1. **Tide:** loosen the normal harbour mooring. The rope moves a counterpart timber causeway, allowing a physical walk east to its water-gate. Open the gate to feed the well's water inlet. The visible rope and distant timber handle provide clues. Returning and retracting the rope is reversible; no counterpart-side action can remove the bridge beneath the player.
2. **Wind:** extend the runner in the normal weaver family room. The two floor stripes become the counterpart fissure. The shared textile spans it; walk north across the weave and open the reed screen. Wind dashes animate and the second inlet moves. A local bowl makes comparison and recovery short.
3. **Light:** open the normal merchant majlis shutters. In the counterpart their light falls on the copper tray. Rotate it east (orientation 1) toward the receiving bowl's stitched diamond. The actual beam shows wrong orientations. Both tray rotation and shutter are reversible; either can be set in advance.
4. **Return:** the carved basin beside the counterpart well has a rotating lip. Its outlet must face the east receiving diamond, with water, breeze and reflected light arriving. Turn the lip east, then touch it again to let the connected current pass. These are visible environmental inputs rather than discovered-clue flags. The well itself continues to cross realities, so the player can revise any mechanism.

The conclusion returns to a clear village landing, restores warm art and coastal sound, leaves free movement, and preserves completion. A small woven fragment remains damp beside the well; the runner motifs and the normal well's marks foreshadow it. The well can no longer restart the journey. Menu → Restart journey → confirm starts fresh.

Optional incidents: an offshore silhouette at the harbour; an impossible boat and a second cup ring in the guest majlis; inward-facing footprints at the date-house sleeping mats. The pearl storeroom has a nonessential salt/knocking inspection. These use proximity or simple inspection, no AI or combat. Re-entry repeats proximity events; none controls progression.

## Runtime and verification

`adventure.gd` owns the small persistent state, data transformation, contextual interaction, environmental overlays, audio and checkpoint. Existing zone, player and doorway scripts continue to own assembly, movement and travel. Interaction range is 27 world pixels; cooldown is 0.4 seconds; echoed keys and held touches do not retrigger. The action finger is independent of the movement finger.

Checkpoints use `user://tide_checkpoint.json`, version 2. Restore validates types, enums, zone, bounds, solids and door sensors; an unsafe landing falls back to the well square. Invalid saves start fresh. Save at interactions, doorway arrivals, completion, and application focus loss. Saving is disabled in automated headless runs. Headless runs omit audio playback to avoid artificial accelerated-time playback queues; browser runs exercise loaded audio resources. Browser storage clearing/private mode can discard progress.

Run `tests/validate_content.py`, `tests/smoke.gd`, `tests/adventure.gd`, Web export, and `tests/browser_smoke.cjs`. The progression test uses actual E/touch events, physics walking across changed surfaces, reversible crossings, state serialization, malformed-save handling, completion and counterpart doorway clearance. Zone setup shortcuts keep the test fast; this is not a human timing or discoverability study.

`tests/visual_fixture.gd` is a developer-only inherited world script for a separate QA export; temporarily substitute it for the main scene script while exporting into `build/qa`, then restore. Copy it into `scripts/adventure/visual_fixture.gd` for that build because tests are excluded from exports. It exposes number-key scene views only in that QA build. Never substitute it in a production export. QA captures belong in ignored `build/visual`. Production export excludes tests and developer documentation.

Regenerate art with `build_art.py` then `other_side.py`. Counterpart material assets preserve construction scale but combine authored surface changes, the fissure, displaced domestic objects, water strata, channels, mechanisms and event art. Audio is deterministic synthesis, not samples. No runtime plugins or external dependencies were added.

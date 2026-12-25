# Red Island game design

> **Milestone 13 supersedes conflicting earlier material below.** Use the [current scene and dependency record](../05-production/RECONSTRUCTION.md) and [decision register](../05-production/DECISION_REGISTER.md) for Khalfan, evidence, supernatural access and the ending.

**Design blueprint · Prompt 03 · author spoilers.** Preserve the existing village, player controller, gatherings, mobile interaction, journal, time, saves, Web export and deployment. [Repository audit](../05-production/REPOSITORY_AUDIT.md) identifies what is implemented; this document describes approved direction and proposals, not completed gameplay. Existing root [opening design](../../GAME_DESIGN.md) remains historical reference.

## Core loop and systems

Explore → observe → interact → discover → record meaningful knowledge → experiment → open new possibilities. Three early investigations are independently available. Leads retain actionable context; meaningful discovery gives understanding, a response or a fair next possibility. Revisiting a location must provide new context, not repetitive travel. No arbitrary searching, excessive dialogue, padding or required optional encounters.

| System | Baseline and direction |
| --- | --- |
| Movement and interaction | Existing player and mobile controls, E/Space and contextual interaction remain. Add no competing movement scheme. |
| NPCs and dialogue | Existing authored cast, gathering and simple paths; extend knowledge-aware responses via [NPC design](NPC_AND_DIALOGUE.md). |
| Notebook and knowledge | Existing chronological entries, in-game time and deduplication; propose Observation, Lead and Encounter with source attribution and order-safe flags. See [discovery map](../03-progression/DISCOVERY_MAP.md). |
| Clock and sleep | Existing global day/night and night-cycle sleep. Optional time observations should recur, not expire forever. |
| Excavation and Mandoos | Four authored clues use the existing shovel and excavation animation. The fossil is stored, the gold is returned, and diving cord and coral remain evidence. |
| Lantern, mirrors and puzzles | **Proposed:** context-specific reveals and reciprocal traversal; details, unlocks and story fit need approval. [Catalogue](PUZZLES_AND_INTERACTIONS.md). |
| Save/restart | Existing single autosave, confirmed restart and isolated developer sessions. Future state must migrate safely and recover from transitions. |
| Sound and atmosphere | Existing environmental sounds and music, visual alternatives for clues. Initial sea silences village ambience, freezes in-game time and returns safely. |
| Optional encounters | Donkey evidence and initial sea visit enrich, but never gate, main understanding. |

## Locations

IDs are design references only. New spaces are proposals and must justify their production cost; no replacement map.

| ID / place | Purpose, connections and discoveries | NPCs, timing, secrets and story value |
| --- | --- | --- |
| L01 Player home | Existing base connected to village; Mandoos and sleep. | No obligatory NPC. Sleep respects night cycle; personal continuity. |
| L02 Village and compounds | Existing central routes to homes, souq, grove and coast; early exploration and later revisits. | Empty before E01; populated after E02. Homes hold ordinary life and testimony. |
| L03 Rashed's home | Existing courtyard connected to village; player can follow or find later. | Rashed after dispersal; evidence-sensitive dialogue, no requirement to follow immediately. |
| L04 Fisher courtyard | Existing route from village; shovel availability. | Aisha explains where the shovel lies. It is visible from the open courtyard entrance. |
| L05 Clay house / stones | Three pale stones mark Alya’s pouch. Its ownership is recorded on return. | Accessible independent of conversation, no timing gate. A separate sand patch south of the Fisher’s House holds the diving cord. |
| L06 Shoreline and dhow | Existing coast/dock connection, gathering and maritime evidence. | Crowd then Salem and others; existing arrival untouched. Provides investigation context. |
| L07 Donkey enclosure | Existing village destination, time-based animal counts. | Obaid and animals; midday variation recurs, optional pattern and Alya connection. |
| L08 Familiar courtyard / mirror | Proposed paired version of an existing place; connects to L12 via I06. | NPCs and exact placement undecided; meaningful changed architecture, safe return. |
| L09 Hidden underground place | Proposed entrance from an existing site; relevant personal evidence or architecture. | No NPC or specific time assumed; optional P04, never a required unmarked pixel. |
| L10 Endless Sea | Existing initial dock encounter and future deliberate return; connects to L06. | Initial visit has no ordinary sounds or elapsed time; swimmers treading water at different distances. Later deeper route and occupants are unresolved. |
| L11 Palm grove and wells | Existing or adapted village spaces; proposed clues grounded in normal use. | Time-dependent clues only where recurrent; optional cache or memory, avoid empty expansion. Verify exact existing landmarks before implementation. |
| L12 Supernatural village | Proposed recognizable counterpart reached by selected mirrors. | Altered spatial relationships and L08 revisit; no automatic new story, hostile AI or irreversible exit. Rules and extent unresolved. |
| L13 Optional hidden environments | Only add a compact room, impossible courtyard or maritime location if it gives context or a new interpretation. | NPCs and time depend on approved content; no essential truth solely here. |

Flow, classification, and every node's developer checkpoint are in [master flowchart](../03-progression/MASTER_FLOWCHART.md). Test different discovery orders and softlock recovery before any implementation milestone is considered complete.

## Returned Sailor · v0.0.5

Rashed rests for 90 minutes of active game-clock progress after his first home interaction. Dialogue, suspension, menu time and sleep jumps do not advance that counter.

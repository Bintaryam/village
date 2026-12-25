# Discovery and notebook map

> **Milestone 13 supersedes conflicting earlier material below.** Use the [current scene and dependency record](../05-production/RECONSTRUCTION.md) and [decision register](../05-production/DECISION_REGISTER.md) for Khalfan, evidence, supernatural access and the ending.

**Design proposal, author spoilers.** Existing notebook entries are timestamped and ordered, with stable IDs; entry kinds and structured leads are future work. Retain their original timestamps and runtime IDs on migration. Use [knowledge IDs](KNOWLEDGE_GRAPH.md) to distinguish observation, attributed testimony, inference and verification.

Observation records a meaningful fact personally noticed or learned. Lead records an actionable clue with its source and context. Encounter records a significant experience. Not every strange detail is a Lead. Store stable discovery ID, title, type, source/speaker, full relevant context, names, location, object, time/environmental condition when meaningful, open question, in-game day and time at discovery, monotonically increasing sequence, related knowledge IDs and unresolved/discovered status. Preserve old timestamps; update a lead's status without rewriting its discovery time. Show chronological memories, not progress percentages or a quest checklist.

| ID | Trigger and proposed title/type | Knowledge and safe content | Node |
| --- | --- | --- | --- |
| D01 | Exit first other house while empty · An Empty Village / Observation | Houses quiet; no inhabitants seen | N02 |
| D02 | Observe gathering · A Gathering by the Sea / Observation | Dhow and crowd observed | N03 |
| D03 | Finish group dialogue · The Returned Sailor / Observation | Rashed's claim attributed; K04 | N03 |
| D04 | Rashed directs player to Salem · A Fisherman's Account / Lead | Who, why and where Salem may be found; K04 | N05 |
| D05 | Alya explains savings · Three Stones / Lead | Alya says her husband buried household savings near three distinctive stones, and Aisha lent him a shovel; ask Aisha where it is and identify the stones. Do not invent Alya's knowledge of a precise location. K10 | N06 |
| D06 | Salem describes expedition · Before the Voyage / Observation | His account of illness, replacement and friendship, attributed; K01–K03 | N07 |
| D07 | Obtain shovel · Borrowed Shovel / Observation | Actual acquisition and source; K08. Skip entry if it adds no meaningful information beyond D05. | N08 |
| D08 | Recover savings · Beneath the Stones / Observation | Visible possessions, ownership only if learned; K09 | N09 |
| D09 | Find coral / hear reaction · Living Coral / Lead and separate Observations | Describe appearance; separate actual reaction from attribution of origin; K05/K06. Separate runtime IDs `living_coral`, `salem_coral_reply`, and `rashed_coral_reply`. | N10 |
| D10 | Diving cord found · The Diving Cord / Lead | Braided pearl-diving equipment. No individual owner identified; K11 | N11 |
| D11 | Unclaimed shell fossil · A Shell in Stone / Observation | Stored in Mandoos. Legacy button entries are retained | N11 |
| D12 | Compare counts · The Donkeys / Observation | Only actual counts and times observed; K12. No named creature. | N12 |
| D13 | Safe return from first sea encounter · A Moment at Sea / Encounter | Preserve exact proposed text below and encounter timestamp; K07 | N13 |
| D14 | Evidence compared or NPC responds · Conflicting Accounts / Observation | Explicit source and precise discrepancy, no automatic guilt; K11/K13 | N14 |
| D15 | Cross working mirror · A Familiar Place / Encounter | What was witnessed, no asserted cause; K14 | N15 |
| D16 | Lantern reveals feature · In the Lantern's Light / Observation | Visible feature, K15 | N15 |
| D17 | Enter hidden place · A Hidden Place / Observation or Lead | Record actual clue and remaining question; K15 | N16 |
| D18 | Obtain corroborated evidence · The Missing Crew / Observation | Separate testimony, inference, corroboration; K18 | N17 |
| D19 | Learn about pearl · An Unusual Pearl / Lead | Actual source and limits; K16; never assert location before discovered | N18 |
| D20 | Deliberately visit sea · The Endless Sea / Encounter | Directly observed differences; K17 | N19 |
| D21 | Witness ending · The Last Pearl / Encounter | Only if notebook remains accessible; K20 | N20 |
| D22 | Encounter optional midday pattern or approved Alya reveal | Separate IDs for genuinely different observations; K12/K19 only when acquired | N21 |

**D13 wording for new encounters since v0.0.6:** “For a moment, I thought the village had disappeared. There was nothing but water in every direction. There were people everywhere, swimming, although none of them seemed to be going anywhere. Perhaps I was daydreaming.” Earlier witnesses retain their original entry. It is available once after the gathering, without a day restriction, and is never necessary for the main story. Freeze time on entry, record the captured in-game time on return, and recover safely on reload.

Existing fisherman and waiting-woman follow-ups and other authored discoveries remain in the live journal; this table describes major design nodes, not a replacement or deletion list. Future authored IDs must map to existing runtime IDs without losing entries. Evaluate every discovery via an isolated debug grant, reset, timestamp and alternative-order test.

## Returned Sailor · v0.0.5

D06 is implemented as `salem_account`. Rashed’s separate `deck_dream` observation records his account without assigning a supernatural explanation.

v0.0.6 uses `three_stones` for Alya’s Lead, `aisha_shovel` for Aisha’s location Lead, `borrowed_shovel` for pickup, and `savings_returned` for the ownership handoff. All entries keep the clock stamp and discovery order. The sea’s newer entry uses `endless_sea_swimmers` so earlier saves keep their witnessed account.

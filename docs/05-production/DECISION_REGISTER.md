# Decision register

## Milestone 13 · supersedes earlier conflicts

**CONFIRMED CANON** · The returned diver is Khalfan. Juma taught the protagonist to fish. Khalfan sinks the dhow by choice. Love, a prohibited human marriage in the mermaid’s community, and banishment motivate the search. Khalfan steals the pearl, frees his wife, transforms and destroys the dock. The protagonist remains trapped. Three later vessels show the cost. This is fictional mythology.

**APPROVED DESIGN DIRECTION** · [Current scene contract](RECONSTRUCTION.md). Aisha must offer the shovel. No early mirror or pearl. Optional folklore remains independent.

**REJECTED** · Old voluntary transfer, village return, marked mast, pull sequence, cup reward and instructions from the survivor. **INTENTIONALLY AMBIGUOUS** · Alya’s bargain, loss of children and the released wife’s future. **UNRESOLVED** · How the beach coral came ashore.

**Baseline.** Prompt 01 records author decisions alongside v0.0.4 as deployed at `9574c7f`. Dates below use milestone references. Secret story information belongs here and in author documents until a player-facing reveal is approved.

| Status | Source | Decision |
| --- | --- | --- |
| CONFIRMED CANON | Prompt 01 | Red Island takes place in a fictional Emirati coastal village. The protagonist is a young adult Emirati man living there. |
| CONFIRMED CANON | Prompt 01 | Author knowledge: Rashed is Bu Darya. Alya is his first wife. His second wife, the Mermaid, saves him and is banished after marrying him. He deliberately sacrifices the crew to remain with her and returns to seek a special pearl. |
| CONFIRMED CANON | Prompt 01 | Salem genuinely fell ill, Rashed took his place, and the two are childhood friends. Salem's knowledge of the sea is incomplete. Alya waits for Rashed and independently becomes connected to the supernatural, eventually being associated with Umm Al Duwais. |
| APPROVED DESIGN DIRECTION | Prompt 01 | Preserve the shipped village, opening conversation and dispersal. Continue with free, nonlinear investigation, optional encounters, the existing notebook and phone-first interaction. |
| APPROVED DESIGN DIRECTION | Prompt 01 | Fictional late traditional pearling setting, English, original consistent pixel art, culturally grounded clothing and furnishing. The player home and Mandoos remain. |
| APPROVED DESIGN DIRECTION | Prompt 01 | Develop independent Rashed, Alya/Aisha and Salem lines. Relevant discoveries can change dialogue. The keeper's midday anomaly stays optional, with no required creature identification. |
| APPROVED DESIGN DIRECTION | v0.0.4 / Prompt 01 | The Endless Sea is real. A later pearl allows deliberate access even if the initial dock encounter was missed. A reload in the initial encounter must have a safe recovery route. |
| APPROVED DESIGN DIRECTION | Prompt 01 | Add Observation, Lead and Encounter as notebook kinds. Leads keep actionable details and their original in-game time. Distinguish firsthand experience, testimony, inference, corroboration and author truth. |
| APPROVED DESIGN DIRECTION | Prompt 01 | Retain Godot, Web export and Pages. Ordinary saves use one autosave and confirmed Restart Game. Each new chapter needs an isolated test checkpoint and checks for multiple discovery orders. |
| PROPOSED IDEA | Prompt 01 | The Endless Sea contains drowned and banished beings. Proposed staging includes numerous figures swimming in place. The community's laws, transformed forms and the optional creature among the animals need further rule approval. |
| PROPOSED IDEA | Prompt 01 | Rare pearls from supernatural clams can release one trapped individual and lose their power after use. Pearlers may have harvested them unknowingly. Living colourful coral is a gift from the Mermaid and is separate from Alya's savings. |
| PROPOSED IDEA | Prompt 01 | Optional evidence of unusual animals, missing children and midday disappearances. Additional digging outcomes may include possessions, gold, jewellery, coral, unusual objects or nothing. The full contents and ownership are undecided. |
| UNRESOLVED | Prompt 01 | Exact year, protagonist name and family background. Alya's independent motivations and the particulars of her connection to Himarat Al Gayla and Obaid. How and when the identities and expedition truth can be verified. |
| UNRESOLVED | Prompt 01 | Relationship between pearl access and single-use release, coral's function, final branch connections and resolution of the central mystery. |
| INTENTIONALLY AMBIGUOUS | v0.0.4 / Prompt 01 | The first sea visit may feel like a daydream to the player. The initial evidence need not conclusively identify Himarat Al Gayla. Preserve uncertainty in player-facing material. |
| REJECTED | Prompt 01 | Restarting the project, replacing the village, rewriting the shoreline gathering, or using ordinary story changes as a reason to duplicate working systems. Treating every unusual event as an explicit quest and presenting fictional mythology as documented folklore are also out of scope. |

## Differences that require resolution before implementation

| Topic | Observed in v0.0.4 | Prompt 01 direction and handling |
| --- | --- | --- |
| Arrival | A dhow and assembled villagers arrive by scripted paths. The scene does not show a wash-up. The authored lines include “How did you make it back?” | “Washed ashore” describes the intended background. Resolve how it relates to the visible dhow arrival before altering anything. Keep the gathering intact. |
| Maryam | No entry in character definitions. Aisha and Alya are the named speaking women in and after the gathering. | Maryam is described as a woman from the gathering. Confirm her role without renaming or reusing another character's ID. |
| Rashed / Salem | Rashed rests and can recognize a crew member's cord. Salem's follow-up concerns the returning dhow and missing crew. | The referral, friendship and illness account are future dialogue, with the precise placement and knowledge gates still open. |
| Buried savings | Aisha provides the clue and the existing shovel can be borrowed in the fisher courtyard. A crew member's cord and an unclaimed pewter button are the implemented finds. | The planned lead starts with Alya's household savings and Aisha lending the shovel. Establish whether the current cornerstones are retained, supplemented or recontextualized before writing dialogue or changing flags. |
| Endless Sea presentation | Empty water and dock, with no human figures. The earlier milestone asked for an empty liminal encounter. | Prompt 02 and Prompt 03 approve swimming figures as future direction; preserve the live scene while implementation and reconciliation are pending. |
| Boys' clothing | White child garments are present, with uncovered hair in the inspected boy generator. | White isamas are the current art direction. Record as refinement rather than regenerate art in this audit. |
| Older records | Root `GAME_DESIGN.md` and portions of `docs/architecture.md` describe earlier milestones. They mention five entries, older timestamps or manual slots. | Preserve these records. For present runtime behaviour use the audit and source. For future direction use the approved decisions here. |

## Prompt 02 narrative decisions and consistency review

Prompt 02's **CONFIRMED** corresponds to this register's **CONFIRMED CANON**; its **APPROVED DIRECTION** and **PROPOSED** correspond to **APPROVED DESIGN DIRECTION** and **PROPOSED IDEA**. Earlier proposed items below are superseded only to the extent explicitly specified here. The game remains at the audited implementation baseline.

| Status | Decision |
| --- | --- |
| CONFIRMED CANON | Rashed destroys the dhow deliberately, causing the crew's deaths. The mermaid approaches and saves him; their relationship develops over repeated encounters. Her prohibited marriage leads to banishment. Alya becomes Umm Al Duwais before his return, connected to Obaid and an animal associated with Himarat Al Gayla. |
| CONFIRMED CANON | Special pearls originate in extraordinary supernatural clams, release exactly one trapped individual and lose their power on use. Such pearls have entered human hands; the central pearl reached the village, but its ownership and route are unresolved. The sea contains drowned and banished beings from different backgrounds and periods. |
| APPROVED DESIGN DIRECTION | Numerous swimming figures are intended for the initial Endless Sea encounter. Their current absence is a build discrepancy, not an authorized change in this documentation milestone. The mermaid remains visually indistinct. |
| PROPOSED IDEA | The five-act structure and final sequence in the story bible are provisional. Alya's proposed protective motive and the mermaid's desire for chosen connection require review. |
| UNRESOLVED | Exact year; the protagonist's name, family, work and personal stake; Maryam's identity; individual crew fates; Rashed's sacrifice and transformation mechanics; Alya's motive and transformation mechanism; the mermaid's knowledge of the crime; governance, pearl location and access/use relation; final player agency and transfer of the pearl. |
| INTENTIONALLY AMBIGUOUS | The encounter may initially feel like a daydream and Himarat Al Gayla need not be identified. The mermaid's appearance and the ending's emotional interpretation remain open to players. |

### Review of narrative weaknesses

| Issue | Assessment and possible resolution | Approval |
| --- | --- | --- |
| Independent motivations and relationships | Rashed's rescue motive is concrete and Salem's grief has a basis. Alya's protective motive and the mermaid's desire for connection are proposals, not established facts; Obaid's and the creature's independent aims remain open. Develop their choices without making Alya an infallible judge or the mermaid responsible for murder. | Required for new motives. |
| Sacrifice and transformation | Wanting to remain explains his choice but does not establish why he equates departure with killing everyone, nor how his transformation works. Explore his reasoning and the means while keeping responsibility with him and avoiding an invented rule requiring murder. | Required. |
| Marriage and banishment | The prohibited marriage explains the stated consequence; who enforces it and how remain unknown. Keep law minimal until agreed, and distinguish fictional law from real marriage practices. | Required for mechanism. |
| Pearl provenance and return | Rashed's search is concrete and historical human harvesting supplies a plausible route, but the specific pearl's custody and his knowledge of its location are absent. Establish evidence for a chain of custody and his lead before scripting them. | Required. |
| Pearl access and release | Later deliberate entry and a one-use rescue both exist, but whether entry consumes the pearl is unspecified. Consider entry as non-consuming and release as consuming, subject to approval; preserve access for players who missed the first visit. | Required. |
| Salem | A genuine illness and friendship support his involvement, while survivor guilt supplies emotional stakes. Stage conclusions in response to evidence, avoid giving him knowledge he could not have. | Specific dialogue requires review. |
| Alya and the donkey | The pre-return connection is established but does not yet explain her transformation or why she lures men. Explore independent desires and limits with the keeper and animal as meaningful influences, not a punishment for marriage. | Required. |
| Ending and other victims | One release makes Rashed's choice consequential, but pearl transfer, player agency and other captives' outcomes are unset. Develop a fair causal route without treating the crew as interchangeable or automatically redeeming Rashed. | Required. |
| Historical and folklore grounding | Broad coastal inspiration and traditional figures are identified, but precise clothing, domestic practice and oral variants need sources and cultural review. Separate documented heritage, regional oral accounts and game inventions. | Research and review required. |
| Arrival, clue, cast and sea staging | Shipped dhow arrival versus wash-up; Aisha's current clue versus Alya's planned lead; Maryam's absent ID; empty water versus intended figures all remain differences. Preserve current behaviour and decide reconciliation before implementation. | Required. |

## Prompt 03 progression decisions and audit

**APPROVED DESIGN DIRECTION:** Preserve the existing gathering, three independent early investigations and optional one-time dock visit. The intended first sea visit includes swimming figures and the exact new D13 wording in [discovery map](../03-progression/DISCOVERY_MAP.md); both differ from the shipped empty-water encounter and its existing entry. No deadline or initial-visit prerequisite for later pearl access. Prompt 03 directs future mirrors, a lantern and a supernatural village; their rules, acquisition, spatial extent and necessity remain **PROPOSED/UNRESOLVED**, with no authority to implement them now. The five-act order remains provisional. Prompt 02's narrative facts remain the reference; this prompt advances design direction without silently resolving its open story decisions.

| Audit issue and impact | Proposed mitigation and unresolved decision |
| --- | --- |
| Lead dead ends: Alya's account could name Aisha without indicating how to find her or the shovel. | Give an ordinary repeatable location clue and preserve the contextual Lead. Resolve Aisha's exact role and the existing fisher-courtyard placement before writing content. |
| Repeated backtracking: coral, cord and savings could force visits with no new payoff. | Permit evidence-first discovery, acknowledge already completed actions, and expose responses only when new information exists. Exact NPC paths and transfer rules remain open. |
| Hidden mandatory requirements: optional dock, donkey or an unmarked mirror could block the ending. | Never gate the main route on the initial sea or donkey pattern; visibly cue required mechanisms and provide corroborating sources. Mandatory evidence set, mirror rules and pearl location require approval. |
| Contradictory knowledge: finding coral does not tell every NPC, or prove its origin. | Separate found, shared, heard, inferred, corroborated and response-seen flags. Test multiple available topics and timestamp preservation. Exact verification evidence is unresolved. |
| Early discovery: digging before Alya speaks could block ownership or dialogue. | Keep sites physically discoverable, record observations conservatively, and offer ownership context and return later. Decide how the new family site relates to the existing cord site. |
| Unrewarding areas and excessive scope: a full alternate map or random excavations could add travel without meaning. | Reuse village foundations, propose compact purposeful changes, remove sites that lack context and leave deeper sea unplanned. Scale and first implementation slice require approval. |
| Narrative inconsistency: wash-up versus shipped dhow; first sea's figures versus shipped empty scene; final pearl transfer and crew fates are not explained. | Preserve shipped staging until explicit reconciliation. Treat figures as future direction and final route as provisional; do not invent ownership, fates or Rashed's mechanism. |
| One-use pearl can create a softlock if entry consumes its release power or reload happens mid-transition. | Decide entry and release semantics before implementation; design non-consuming entry as one proposed option, protect state at safe boundaries, and test missed encounter, spent state and reload. |

## Returned Sailor · v0.0.5

APPROVED DESIGN DIRECTION · Milestone 1: Rashed’s recovery is independent of Salem’s account. The dream is ambiguous, and neither conversation changes the gathering or reveals author-only information.

## Milestone 2 · The Buried Things

**APPROVED DESIGN DIRECTION** · The three stones now mark Alya’s savings. A separate site holds a pearl-diving cord without an assigned owner. A shell fossil replaces the button for future digs. Existing button entries, excavation flags and Mandoos contents stay valid. Aisha lends the tool from her existing home and keeps it in the centre of the fisher courtyard. House plaques identify both places before entry. Boys and ordinary men wear white ghitras and black agals. The initial Endless Sea now depicts swimmers without making the encounter mandatory.

**PROPOSED IDEA** · The coral site beside an old mooring post just north of the dock is provisional. **UNRESOLVED** · Its route from Rashed’s possessions to that location is unknown to the player and undecided in the chronology.

## Milestones 09–10

**APPROVED DESIGN DIRECTION** · Salem recalls an older merchant buying the pearl. The unclaimed cache lies beside the shell-marked stone in the existing merchant courtyard. Identification and agreement are separate from possession. Crossing retains the pearl. Rashed uses it once to free his wife and leaves the crew in the water. Her later fate remains **INTENTIONALLY AMBIGUOUS**. The ending is fixed, and the optional sea visit and Alya and donkey investigations remain independent.

## Milestone 11

**APPROVED DESIGN DIRECTION** · Physical evidence and testimony carry the revelations. Rashed identifies his role in the crew’s deaths through the cut lashings. His supernatural form is shown at the shoreline. Alya’s experience and the scent link her to the nighttime encounter. **INTENTIONALLY AMBIGUOUS** · The terms and motives of Alya’s transformation, the cause of the old disappearances, and the released wife’s later fate.

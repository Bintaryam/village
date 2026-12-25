# Knowledge graph and dialogue state

> **Milestone 13 supersedes conflicting earlier material below.** Use the [current scene and dependency record](../05-production/RECONSTRUCTION.md) and [decision register](../05-production/DECISION_REGISTER.md) for Khalfan, evidence, supernatural access and the ending.

**Author spoilers · Prompt 03.** The [story bible](../01-story/STORY_BIBLE.md) is author truth. The table describes proposed player knowledge; source flags and entry kinds are not yet implemented. Existing authored entries and IDs remain intact during any future migration. Distinguish W witnessed, H heard and attributed, I inferred and V independently corroborated. One source never silently promotes a claim to verified truth. `M?` means possible main path, not an approved gate; O is optional; C conditional. D references [discoveries](DISCOVERY_MAP.md), N references [flowchart nodes](MASTER_FLOWCHART.md).

| ID | Obtain / status | Notebook | Reactions and downstream nodes | Class |
| --- | --- | --- | --- | --- |
| K01 | Salem says he expected to sail / H | D06 | Rashed; N14 | C |
| K02 | Salem describes illness / H | D06 | Rashed; N14 | C |
| K03 | Salem says Rashed replaced him / H | D06 | Rashed; N14 | C |
| K04 | Hear Rashed say he cannot remember / H, existing | D03 | Salem when discussed; N14 | M? |
| K05 | See unusual living coral / W | D09 | Salem and Rashed independently; N14 | C |
| K06 | Salem recognizes coral as unusual / H, not supernatural proof | D09 follow-up, `salem_coral_reply` | Rashed has a separate response; N14 | C |
| K07 | Witness initial sea / W | D13 | No NPC knows unless shared; later N19 independent | O |
| K08 | Obtain shovel / W | D07 if meaningful | Aisha; N09/N11 | C |
| K09 | Unearth savings / W; ownership inferred until supported | D08 | Alya; N09 return | C |
| K10 | Alya recalls stones and Aisha's loan / H | D05 | Aisha; N08/N09 | C |
| K11 | Find a diving cord and hear one mariner identify its use / W+H | D10, D14 separately | Salem if shown; N14 | O |
| K12 | Observe donkey counts at different periods / W | D12 | Obaid may discuss only observed counts; N21 | O |
| K13 | Notice mismatch between claims and independently obtained evidence / I, V only with suitable independent corroboration | D14 | Rashed/Salem; N17 | C |
| K14 | Cross an approved working mirror / W | D15 | Reactions only after communication; N16 | C |
| K15 | See lantern reveal a feature / W | D16/D17 | Appropriate witness only; N16 | C |
| K16 | Learn pearl function from an eventual source / H until corroborated | D19 | Rashed if player actually shares; N19/N20 | M? |
| K17 | Observe deliberate sea return / W | D20 | No automatic universal NPC knowledge; N20 | M? |
| K18 | Reconstruct crew's fate / I then V only when sufficient evidence is approved | D18 | Salem, Rashed; N20 | M? |
| K19 | Learn Alya's identity through an approved reveal / W or V only as designed | D22 or a separate authored entry | Relevant NPC only when informed | C |
| K20 | Observe Rashed's final choice / W | D21 if notebook remains available | Ending | M? |

## Order examples and safe dialogue selection

- Coral → Salem: K05 permits a specific question; Salem gives K06, explicitly limited to unusual appearance. Salem first → coral: general expedition conversation remains, then a new coral response becomes available. Coral → Rashed → Salem: record only the witnessed reaction, then Salem's independent limited account. None requires the others first.
- Dig before Alya's lead: excavation records only what was seen; Alya can later identify or accept the belongings. Speaking first provides context without becoming a digging prerequisite. Cord before Salem or Rashed: either may be shown it, but each response uses only their own knowledge.
- Separate predicates for `observed`, `told_to_npc`, `reply_seen` and `verified`; never treat seeing an object as having shown it. Queue new responses by evidence, mark each delivered individually, and fall back to short repeat lines. If multiple evidence topics are available, offer all via sequential contextual lines or revisit without erasing any. No proposed choice tree is required.

| Character | Default | New information states | Safety |
| --- | --- | --- | --- |
| Rashed | Rest; future Salem referral | After Salem K01–03; cord K11; coral K05; later supported K13/K18 | Distinguish his claims from author truth. One response must not consume another; conceal identity until approved reveal. |
| Salem | Existing follow-up | Expedition account K01–03; coral K05 → K06; contradiction K13 | Does not know mermaid, Bu Darya or pearl function initially. |
| Alya | Existing waiting response | Savings lead K10; K09 return; later evidence about Rashed only once communicated | Do not infer hidden identity or unestablished knowledge. |
| Aisha | Existing burial clue | Shovel location and acquisition tracked separately, K08 | Early shovel pickup does not erase later context. |
| Obaid | Ordinary keeper | Only observations actually shared, e.g. K12 | No named creature explanation; time changes alone do not imply player observed them. |

## Returned Sailor · v0.0.5

K01–K03 are now available as Salem’s attributed testimony via the stable runtime discovery ID `salem_account`.

## Excavation state in v0.0.6

The `living_coral` discovery enables a local offer to each mariner. Starting the exchange sets `coral_shown_salem` or `coral_shown_rashed`. Completing it separately records the conversation and attributed reply. Neither exchange uses up the coral or unlocks the other. Rashed’s courtyard still follows his rest rules. The `alya_savings_returned` event records the owner accepting the pouch and differs from the persistent `alya_savings` dig flag.

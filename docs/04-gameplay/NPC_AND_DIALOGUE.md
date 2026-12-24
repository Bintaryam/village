# NPC and dialogue design

> **Milestone 13 supersedes conflicting earlier material below.** Use the [current scene and dependency record](../05-production/RECONSTRUCTION.md) and [decision register](../05-production/DECISION_REGISTER.md) for Khalfan, evidence, supernatural access and the ending.

Extend the existing data-driven dialogue and stable actor IDs. Use authored, short lines, speaker names already known to the player, skippable typewriter and mobile controls. Background villagers need ordinary greetings, not schedules or biographies. There are no live AI conversations or elaborate choice trees. The original gathering and dispersal are preserved.

Each meaningful response checks event availability, player knowledge and whether that knowledge was actually shared. Maintain separate evidence-discovered and response-seen flags. If several topics are available, keep each available after another has been heard; short repeat responses prevent conversational spam without consuming undiscovered topics. On an early find, later introductions acknowledge what has already happened. Do not let NPCs know another character's testimony or a private discovery automatically. [Knowledge graph](../03-progression/KNOWLEDGE_GRAPH.md) defines the states and order examples.

Rashed (`sailor`) rests and later responds to Salem's account, the cord, coral and justified contradictions; his claims are not author truth. Salem (`fisherman`) offers credible maritime memories and genuine survivor guilt, not supernatural certainty. Alya (`waiting_woman`) discusses savings and later recovered belongings without exposing her hidden identity. Aisha (`woman_question`) explains the shovel loan from the weaver courtyard and points to the middle of the fisher courtyard. Obaid (`keeper`) remains an ordinary friendly keeper, not an expositor for the optional mystery. Maryam has no established runtime ID; resolve her identity before adding content. Other named characters retain IDs and modest roles.

Every future dialogue milestone needs coherent checkpoints, direct state inspection, replay/reset, competing-topic and different-order tests, mobile readability, and isolated save verification. Names, locations and story facts remain subject to [decision register](../05-production/DECISION_REGISTER.md).

## Returned Sailor · v0.0.5

v0.0.5 implements separate Rashed refusal, awake, Salem follow-up and dream topics. Salem’s expedition account can precede or follow the first home visit.

## Buried Things interactions

Alya’s established follow-up remains available. Her next conversation supplies the Three Stones Lead. She accepts the pouch after it is unearthed, including when the player digs before hearing her account. Salem and Rashed each receive a contextual Show Coral prompt when available. They respond independently, and Rashed’s rest still controls his availability in his courtyard. The two mariners can identify the diving cord’s practical purpose without claiming an owner.

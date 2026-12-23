# Red Island project index

Red Island is a top-down Emirati folklore mystery in Godot **4.5.1-stable**. The main project branch is `main`. The last verified implemented milestone is **v0.0.4**, with the returned sailor opening, populated village and initial investigations; see the [repository audit](05-production/REPOSITORY_AUDIT.md) and `project.godot`. Current focus is maintaining the design foundation for incremental future development. Future story and mechanics in design documents are not necessarily implemented.

The repository is public. The Story Bible, Character Dossiers and True Chronology contain major spoilers; keep them out of player-facing exports and game UI. The [decision register](05-production/DECISION_REGISTER.md) defines creative status. Latest explicit creative-director instructions take precedence over earlier provisional ideas. Permanent technical rules are in [AGENTS.md](../AGENTS.md). Do not treat a proposal as canon merely because it is documented.

| Document | Purpose | When Codex needs it |
| --- | --- | --- |
| [Story Bible](01-story/STORY_BIBLE.md) | Underlying narrative reference | Story and character changes |
| [Character Dossiers](01-story/CHARACTER_DOSSIERS.md) | Motivations and relationships | NPC and dialogue changes |
| [True Chronology](01-story/TRUE_CHRONOLOGY.md) | Underlying timeline | Timeline and revelation changes |
| [Supernatural Rules](02-world/SUPERNATURAL_RULES.md) | Fictional supernatural consistency | Supernatural features |
| [Master Flowchart](03-progression/MASTER_FLOWCHART.md) | Intended player progression | Story progression changes |
| [Knowledge Graph](03-progression/KNOWLEDGE_GRAPH.md) | Knowledge and conditional dialogue | Discovery and dialogue changes |
| [Discovery Map](03-progression/DISCOVERY_MAP.md) | Notebook and discoveries | Journal changes |
| [Game Design](04-gameplay/GAME_DESIGN.md) | Systems and core loop | Gameplay mechanics |
| [Items and Abilities](04-gameplay/ITEMS_AND_ABILITIES.md) | Item behavior | Item implementation |
| [Puzzles and Interactions](04-gameplay/PUZZLES_AND_INTERACTIONS.md) | Puzzle specifications | Puzzle implementation |
| [Decision Register](05-production/DECISION_REGISTER.md) | Creative decisions and open matters | Creative changes |
| [Repository Audit](05-production/REPOSITORY_AUDIT.md) | Existing architecture and baseline | Major architecture changes |
| [Testing Plan](05-production/TESTING_PLAN.md) | Validation guidance | Implementation milestones |

## Selecting context

Read AGENTS.md and the task first. Choose the minimum relevant references; examples are guides, not mandatory bundles. Inspect runtime files when changing behavior.

- NPC dialogue: relevant dossier sections, knowledge graph, [NPC and dialogue](04-gameplay/NPC_AND_DIALOGUE.md), runtime dialogue definitions.
- Excavation: game design, items, puzzles and current excavation implementation.
- Supernatural locations: supernatural rules, flowchart and relevant world architecture.
- Notebook: discovery map, knowledge graph, notebook and persistence code.
- Character or story: story bible, relevant dossiers, chronology when applicable and decision register.
- Major architecture: audit, [architecture](architecture.md) and relevant source.

## Key unresolved decisions

Protagonist's name and background; Rashed's sacrifice and transformation mechanics; Alya's motivation and transformation; the mermaid's community and banishment mechanism; the special pearl's custody, location and access rules; the player's role in the ending; and reconciliation of shipped arrival, burial clues and sea presentation with future plans. Maryam's runtime identity is also unresolved. See the decision register for details and classifications.

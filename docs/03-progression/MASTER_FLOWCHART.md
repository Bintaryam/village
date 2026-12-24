# Master progression blueprint

> **Milestone 13 supersedes conflicting earlier material below.** Use the [current scene and dependency record](../05-production/RECONSTRUCTION.md) and [decision register](../05-production/DECISION_REGISTER.md) for Khalfan, evidence, supernatural access and the ending.

**Author spoilers · Prompt 03.** The original v0.0.4 investigation network is mapped in [PROGRESSION.md](../../PROGRESSION.md). This document combines implemented nodes (I), approved direction (A) and proposed connections (P); P requires creative approval. Names like `D01` below are planning IDs, not migrations or claims about existing runtime IDs. See [knowledge](KNOWLEDGE_GRAPH.md), [discoveries](DISCOVERY_MAP.md), [puzzles](../04-gameplay/PUZZLES_AND_INTERACTIONS.md) and [roadmap](../05-production/DEVELOPMENT_ROADMAP.md). The washed-ashore account and visible dhow staging remain unresolved; preserve the existing scene.

Legend: solid arrows describe intended progression; dotted arrows offer optional or conditional connections. `M` indicates a provisional main-path node, `O` optional, `C` conditional, `X` one-time optional encounter. No one-time content is required for completion. The design deliberately leaves final gates undecided rather than inventing canon.

## Whole journey

```mermaid
flowchart TD
 H["N01 Home · I/M"] --> V["N02 Empty village · I/M"] --> G["N03 Gathering · I/M"] --> P["N04 Populated village · I/M"]
 P --> R["N05 Rashed · I+C"]
 P --> A["N06 Alya lead · I/C"]
 P --> S["N07 Salem account · A/C"]
 P -.-> D["N12 Donkeys · I/O"]
 P -.-> E["N13 Dock encounter · I/X"]
 A --> SH["N08 Shovel · I/item"] --> B["N09 Savings excavation · I/C"]
 S -.-> R
 B -.-> R
 P -.-> C["N10 Living coral · I/C"]
 C -.-> R
 C -.-> S
 SH -.-> XS["N11 Other excavations · I/O"] --> M["Mandoos · I/item"]
 R -.-> Q["N14 Contradictions · P/knowledge"]
 S -.-> Q
 C -.-> Q
 Q -.-> T["N15 Mirror crossing and lantern · P/items"]
 T -.-> U["N16 Hidden places and evidence · P/location"]
 U -.-> K["N17 Crew and sea revelations · P/revelation"]
 K -.-> PE["N18 Special pearl · A/item"]
 PE --> ES["N19 Deliberate sea return · A/location"]
 ES -.-> F["N20 Rashed's choice and ending · P/revelation"]
 D -.-> AL["N21 Alya and the midday mystery · P/O"]
 E -.-> ES
 classDef implemented fill:#d7ead6,stroke:#527252;
 classDef proposed fill:#f7e4c5,stroke:#9b7440;
 classDef optional fill:#dbe4f3,stroke:#536885;
 classDef item fill:#f5ddbd,stroke:#8c6634;
 classDef revelation fill:#ead7e6,stroke:#805875;
 class H,V,G,P,A,B,C implemented;
 class R,S,Q,T,U,K,AL proposed;
 class D,E,XS optional;
 class SH,M,PE item;
 class F revelation;
```

## Opening and linked investigations

```mermaid
flowchart LR
 G["N03 Gathering"] --> R["N05 Follow or find Rashed"]
 G --> A["N06 Alya remembers savings"]
 G --> S["N07 Salem's account"]
 A --> AI["Aisha and fisher courtyard"] --> SH["N08 Borrow shovel"] --> B["N09 Three stones"] --> OW["Offer belongings to Alya"]
 SH -.-> X["N11 Other sites"]
 X -.-> CO["Crew cord · existing"] -.-> R
 P["N10 Coral · provisional shore site"] -.-> S
 P -.-> R
 S -.->|account, not truth of crime| R
```

## Node contract

Each row gives player action and trigger, discovery, notebook, reward/connection, classification and developer checkpoint (CP). IDs link to discovery `Dxx`, knowledge `Kxx`, items `Ixx`, locations `Lxx`, events `Exx` in the linked documents. A checkpoint must configure a coherent state and stay isolated from normal saves.

| ID | Action and trigger | Discovery / notebook | Reward and connections | Class / CP |
| --- | --- | --- | --- | --- |
| N01 | Wake at L01 | Home; no ordinary entry | Base and Mandoos I02; N02 | I/M · start CP |
| N02 | Explore; exit distinct non-home compounds | D01 after first exit while empty | Three distinct exits OR existing timed fallback activates E01; N03 | I/M · visit-count and fallback CP |
| N03 | Approach and interact after E01 | D02 on observation, D03 on conversation completion | Existing dialogue; dispersal E02; N04 | I/M · ready/after CP |
| N04 | Explore after E02 | Populated village; no automatic extra entry | N05–N13 available independently | I/M · populated CP |
| N05 | Follow or later find Rashed at L03 | Default response; future Salem referral D04 | K04; conditional evidence replies; N07/N14 | I/C · home and dialogue CP |
| N06 | Speak to Alya after E02 | Lead D05: savings, three stones and Aisha’s loan | N08/N09; clue remains accessible | I/C · lead before/after excavation CP |
| N07 | Ask Salem about expedition when relevant | D06 attributed illness, replacement and friendship | K01–K03; N05/N14 | A/C · before/after evidence CP |
| N08 | Borrow I01 in the open centre of L04; Aisha can explain from her courtyard | Separate loan and pickup memories | Dig designated sites; N09/N11 | I/C · grant/remove shovel CP |
| N09 | Dig recognizable stones with I01; no dialogue flag required | D08 pouch and separate return entry | Offer to Alya; no Mandoos transfer; N14 | I/C · early-dig/return CP |
| N10 | Uncover I04 near the old mooring post just north of the dock | D09 discovery and separate testimony from each person | Present to Salem or Rashed in either order; N14 | I/C · provisional placement and reactions CP |
| N11 | Examine justified sand with I01 | Diving cord D10 or shell fossil D11 | Cord to either mariner; fossil to I02 | I/O · reset each site CP |
| N12 | Visit L07, compare ordinary and midday periods | D12 actual observations only | N21; pattern, no forced creature identification | I/O · time and count CP |
| N13 | Walk dock threshold after E02 | D13 upon safe return; original timestamp, clock frozen | Optional initial perspective; independent N19 | I/X with swimming figures · enter/reload/reset CP |
| N14 | Present evidence or compare accounts | D14 attributed contradiction only when supported | New conversations; possible N15/N17 routes await design | P/C · all evidence orders CP |
| N15 | Discover proposed working mirror and I03 lantern | D15 when crossing / D16 on lantern discovery | Context-specific alternate spaces; N16 | P/C · both sides, grant, reset CP |
| N16 | Revisit a familiar place using a fair visual clue | D17 on discovery of proposed hidden architecture | Leads to N17 or optional detail; exact sites undecided | P/C · entrances and exits CP |
| N17 | Corroborate independent evidence | D18 separates allegation and verification | Proposed understanding of crew, mermaid and banishment; N18 | P/C · different evidence orders CP |
| N18 | Find I05 through an undecided route | D19 when actually identified | N19; origin, owner and required knowledge unresolved | A/C · grant, transfer, reset CP |
| N19 | Deliberately enter sea using I05, regardless of N13 | D20 direct experience | Access for final route; no predetermined consumption rule | A/C · first-visit skipped and reload CP |
| N20 | Witness Rashed's choice in proposed ending | D21 only if player witnesses | One release, transformation and sea; conclusion | P/M · coherent final-state CP |
| N21 | Revisit midday evidence / encounter Alya's later story | D22 observation, not compulsory named Lead | Optional interpretation; Alya's main revelation route remains undecided | P/O · times, reset, identity visibility CP |

**Gate review:** Solid graph links define only the opening and the excavation branch. The shovel and site clues are physically available from the opening. N14–N20 are a narrative sequence, not approved hard requirements. The required evidence set, pearl transfer and mandatory route are unresolved; prototype alternate paths before choosing gates. The initial visit cannot be missable by waiting for a day; X means only that it is one-time and can be skipped for the whole playthrough. Exact initial notebook wording is specified in [DISCOVERY_MAP.md](DISCOVERY_MAP.md).

## Returned Sailor · v0.0.5

N05 and N07 now include the v0.0.5 home rest and Salem account. Salem is independent of the clock and does not gate Rashed waking.

In v0.0.6 the three pale stones mark Alya’s pouch. The diving cord uses its existing save ID at a separate sand patch. The fossil replaces the button for new finds. Legacy button saves remain valid. N10’s gameplay placement is provisional. How the coral reached the shore is unresolved.

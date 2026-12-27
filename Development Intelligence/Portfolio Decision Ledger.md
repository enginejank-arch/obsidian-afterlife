# Portfolio Decision Ledger

**Purpose:** durable record of accepted, denied, deferred and superseded decisions across the game portfolio.  
**Authority:** this ledger records portfolio-wide decisions. Game-specific decisions remain in their project decision authority and are linked here only when a reusable lesson or cross-project policy is involved.

## Decision status vocabulary
- **Accepted:** explicitly approved by the authorized human/owner.
- **Denied:** explicitly rejected by the authorized human/owner.
- **Deferred:** decision intentionally postponed; no adoption.
- **Proposed:** recommendation awaiting an authorized decision.
- **Superseded:** replaced by a later decision; retain both records.
- **Withdrawn:** proposal withdrawn by its originator; retain provenance.
- **Observed:** factual discovery, not a decision.

## Required decision record
| Field | Required content |
|---|---|
| Decision ID | Stable ID, e.g. DI-DEC-0001 |
| Title / question | The precise question being decided |
| Scope | Portfolio, shared system, named game, or workstream |
| Status | One status above |
| Decision authority | Person/role who explicitly approved or denied; unknown if not recorded |
| Date | Decision date, or unknown |
| Context | Why the question arose |
| Alternatives | Material options considered, including rejected options |
| Outcome | Exact accepted/denied choice |
| Rationale | Concise explanation tied to evidence and constraints |
| Evidence | Vault links, source links, tests, measurements, source commit |
| Consequences | What changes and what must not change |
| Transferability | Directly reusable / adaptable / case study / not transferable |
| Revisit trigger | New evidence or condition that warrants reconsideration |
| Related records | Project decision, contract, code, research, lesson links |

## Current baseline
No new portfolio-wide design decision is inferred by creating this ledger. Existing approved and denied outcomes remain in their canonical records until reviewed and linked. The first migration task is to index those records without changing their approval state.

## Rules
1. Never convert a suggestion, analysis or assistant recommendation into an accepted decision.
2. Never delete denied or superseded decisions.
3. Preserve original reasoning and evidence; add a correction as a dated amendment.
4. Separate the decision from its implementation status.
5. A game-specific decision cannot silently become a portfolio rule.
6. If two authorities conflict, record the conflict and request an owner ruling rather than choosing by convenience.

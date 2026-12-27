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

## Owner-approved decisions captured in the migration

### DI-DEC-0001 — Obsidian vault is the single source of truth
- **Scope:** portfolio-wide, including canonical project source code.
- **Status:** Accepted.
- **Decision authority:** Owner.
- **Date:** 2026-12-26.
- **Outcome:** The complete Obsidian vault is the single source of truth for portfolio knowledge, requirements, decisions, canonical code, research, assets and history. GitHub is the vault's synchronization/version-control channel, not a competing authority.
- **Rationale:** The owner explicitly clarified that the vault, not GitHub, is authoritative. The owner also stated that updating the correct GitHub target proves delivery through the agreed sync path.
- **Consequences:** Canonical project code belongs in each game's vault Source Code folder. External project repositories are import provenance or derived export targets. A successful update to the designated vault repository/branch is accepted as sync delivery proof for that channel.
- **Evidence:** [[00 - Vault Home]], [[AFTERLIFE - Vault Canonicalization and Document Lifecycle Register]], [[Games/Project 001 - Ruined Season/Source Code/README]].
- **Revisit trigger:** Owner explicitly changes the authority model.

### DI-DEC-0002 — Project 001 official title is Ruined Season
- **Scope:** Project 001 current identity and all current-facing game-development references.
- **Status:** Accepted.
- **Decision authority:** Owner.
- **Date:** 2026-12-26.
- **Outcome:** Use **Ruined Season** exactly. “Afterlife” remains historical provenance only. “Ruin Season” is an earlier spelling error, not the current title.
- **Rationale:** Explicit owner naming instruction.
- **Consequences:** Update current project homes, dashboards, indexes, game-specific research and code documentation. Preserve historical file names, source identifiers and commit provenance until dependency-safe migration.
- **Evidence:** [[Development Intelligence/Official Project Rename and Development Intelligence Policy]], [[Games/Project 001 - Ruined Season/README - Project 001]].
- **Revisit trigger:** Owner explicitly renames the game again.

### DI-DEC-0003 — Restore canonical source code into the vault
- **Scope:** Project 001 code authority and organization.
- **Status:** Accepted.
- **Decision authority:** Owner.
- **Date:** 2026-12-26.
- **Outcome:** Store the runtime and prototype code in the Ruined Season Source Code folder inside the Obsidian vault. Keep runtime source separate from prototypes and preserve source import provenance.
- **Rationale:** The owner clarified that the vault is the single source of truth and identified the empty source-code folder as missing required content.
- **Consequences:** The 57 Lua/Luau files and three supporting JSON files imported from the historical project source snapshot are now canonical vault content. The former project repository is not authoritative.
- **Evidence:** [[Games/Project 001 - Ruined Season/Source Code/README]], [[Games/Project 001 - Ruined Season/Source Code/Import Manifest]].
- **Revisit trigger:** Owner explicitly changes source storage or export workflow.

### DI-DEC-0004 — Future organization prompts require planned, evidence-led migration
- **Scope:** Future portfolio-wide organization, restructuring, rename and deep-research tasks.
- **Status:** Accepted.
- **Decision authority:** Owner.
- **Date:** 2026-12-26.
- **Outcome:** Add one additive section to the master rules requiring planning, parallel research workstreams with one canonical editor, project isolation, provenance, preservation, safe renames, validation and an auditable completion record.
- **Rationale:** Owner explicitly authorized a master-rule update if necessary to govern future organization prompts.
- **Consequences:** The new section was appended once; all prior master-rule text remains intact.
- **Evidence:** [[Always follow this rule no matter what]], [[Architecture/Portfolio Organization and Migration Workboard]].
- **Revisit trigger:** Owner directs a future rule amendment.

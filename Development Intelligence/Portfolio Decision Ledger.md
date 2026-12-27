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


## Project decision authority crosswalk — Ruined Season

**Purpose:** make the status of Project 001 decision history visible to the portfolio without duplicating or overriding the game-specific decision authority. Full game decisions remain in the Project 001 authorities linked below.

### Canonical Project 001 baselines

The Project 001 register lists the following as **canonical decisions to carry forward** from the current Project Dashboard, Multiplayer Foundation Architecture and Asymmetric Multiplayer Specification. This is a record of the current documented baseline; the underlying records do not provide a separate approver/date/approval event for each individual item, so this index does not invent that metadata.

| Project baseline | Current documented position | Scope / transferability |
|---|---|---|
| Minimum match-start composition | One Survivor + one human-controlled controller (1v1) on every V1 map | Ruined Season only; approved by OD-064. This is a minimum support floor, not a maximum roster. |
| Larger match population / role distribution | Maximum Survivors, larger lobby sizes, ratios and simultaneous controller count remain Pending under OD-060 | Ruined Season only; historical 5–9 and 8–12 proposals remain unapproved. |
| V1 content architecture | Five dedicated map/threat combinations across two distinct pillars | Ruined Season only; approved by OD-063. |
| Monster survival | Hollow Forest/Warden; Rookery Fairgrounds/Bellman; Ashglass Foundry/Breaker | Ruined Season-only threat fantasy; detailed new abilities remain proposals pending greybox validation. |
| Disaster survival | Forgotten Valley/Tempest; Cinderline Ridge/Wildfire | Ruined Season-only environment-controller fantasy; controller runtime architecture and tuning remain to be implemented/validated. |
| Authority model | Server-authoritative role assignment, gameplay state, objectives, resources, damage, inventory and rewards | Adaptable security/authority principle; exact modules and rules remain Ruined Season-specific |
| Match ownership | MatchService is the sole match phase and winner owner | Adaptable separation-of-ownership pattern; the contract implementation is not yet runtime verified |
| Lobby/match continuity | Public/private matchmaking, map vote and return continuity belong to the shared lobby/match architecture | Adaptable architecture concept; detailed policy remains project-specific and several return rules are pending |

**Canonical source:** [[Architecture/Design Reconciliation and Owner Decisions]] and the current Project 001 design/architecture specifications.

### Historical match-structure proposal disposition — superseded by OD-060/OD-064 approvals

The 5–9 player proposal and the 8–12 / exactly-one-threat proposal remain preserved historical alternatives, not owner-denied decisions. At the time of this earlier review, OD-064 had approved the 1 Survivor + 1 human controller minimum and OD-060 had not yet been decided. The later OD-060 approval now requires scale-up beyond the two-player minimum while leaving exact maximum population, role ratio and additional-controller policy unspecified.

### Owner decision status (historical snapshot; superseded by the 27 December owner approvals)

The consolidated Project 001 owner-decision brief contains 64 decision IDs (OD-001 through OD-064). At that earlier review point the status was **62 Pending / 2 Approved / 0 Rejected**. The subsequent owner approvals recorded on 27 December 2026 supersede that snapshot.

**Canonical sources:**
- [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]]
- [[Games/Project 001 - Ruined Season/Decisions and Risks]]
- [[Architecture/Design Reconciliation and Owner Decisions]]

A Pending recommendation is not accepted policy. A rejected request/result state in an API contract is not the same as an owner-rejected product decision.

### Shared-system adoption status

Project 001's shared-system register lists SH-001 through SH-003 as inherited portfolio governance foundations. SH-004 through SH-007 remain Candidates and are marked Not adopted by Project 001. This is a candidate/adoption status, not evidence of an owner-denied implementation or a permanent rejection.

### Portfolio decision retention rule

- Store portfolio-wide accepted/denied decisions here with explicit provenance and approval metadata.
- Store game-specific decision content in that game's canonical register; add a cross-reference here only when it creates a portfolio-wide rule or reusable lesson.
- Preserve superseded drafts, declined shared-system candidates and pending alternatives; do not collapse these states into “rejected.”
- A project decision becomes a portfolio lesson only after its transferability is assessed and the receiving project is free to adopt, adapt or decline it.


## Project 001 decision-status amendment — 27 December 2026

The previous summary incorrectly described the 5–9 proposal as superseded by an approved 8–12 / exactly-one-threat baseline. At that review point OD-060 was Pending and neither proposal was approved. On 27 December 2026, OD-063 and OD-064 subsequently approved the five-map/two-pillar content scope and one Survivor + one human controller as the minimum supported match start. OD-060 remains Pending for population sizes/ratios beyond that minimum. The current owner register contains 62 Pending / 2 Approved / 0 Rejected.


### OD-063 / OD-064 — Project 001 V1 scope update (27 December 2026)

- **OD-063 — Approved, Project 001 only:** five dedicated V1 map/threat combinations: three monster-survival maps (Hollow Forest/Warden, Rookery Fairgrounds/Bellman, Ashglass Foundry/Breaker) and two player-controlled disaster maps (Forgotten Valley/Tempest, Cinderline Ridge/Wildfire). The two pillars must remain mechanically distinct.
- **OD-064 — Approved, Project 001 only:** every map supports a match beginning with exactly one Survivor and one human-controlled threat controller. Required objectives and counterplay must work with one Survivor.
- **OD-060 — Historical pending status only; superseded 27 December 2026:** the owner subsequently approved scale-up beyond the two-player floor. Maximum population, role ratio, additional human-controller support and exact scaling rules remain unspecified. The historical 5–9 and 8–12 proposals are not adopted as the scaling specification.
- Canonical details: [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]], [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]].
- These are game-specific product decisions, not portfolio-wide defaults. A future game must make its own choices.

**Historical Project 001 decision status at that review point:** 62 Pending / 2 Approved / 0 Rejected.




### Current Project 001 owner approvals — 27 December 2026

The Project Owner explicitly approved OD-001 through OD-059 in the sequential decision review, with later clarifications incorporated into the applicable entries. OD-060 through OD-062 were also explicitly approved:
- **OD-060 — Approved:** every V1 map must support a match starting with exactly one Survivor and one human-controlled Threat Controller (two players), and the match must scale up with more players. Maximum population, role ratio, additional human-controller support and exact scaling rules remain unspecified. No AI takeover or multi-threat requirement is implied.
- **OD-061 — Approved:** adapt the historical AFTERLIFE Art Direction Bible into [[Art/Ruined Season Art Direction Bible]], the governing Ruined Season visual authority.
- **OD-062 — Approved:** separate reusable standards into [[Shared Systems/Material Surface and Damage-State Standards]] and Ruined Season-specific mapping into [[Art/Ruined Season Material Palette and Damage-State Mapping]]. Retain the former mixed-scope path as a compatibility/provenance index.
- **OD-063 / OD-064 — Approved:** five-map/two-pillar V1 scope and one-Survivor/one-human-controller minimum support on every map.

These are Project 001 decisions, not portfolio-wide game-design defaults. Current owner register status: **0 Pending / 64 Approved / 0 Rejected**. Remaining TBD values are parameters or implementation work, not pending approval of the stated directions.


### Owner approval provenance update — 27 December 2026

The current canonical owner register is at commit fe043ed289061c72db05f0d3275eed66f3290dfb, authored by repository owner enginejank-arch with the message “Finalize owner approval register OD-001–OD-064 and OD-060–OD-062 migration”. It records 0 Pending / 64 Approved / 0 Rejected. The 62 Pending / 2 Approved status above is explicitly a historical review-time snapshot, superseded by this later owner approval. OD-060 through OD-062 are approved as detailed in the current owner register; OD-063/OD-064 remain approved.


## Final owner approval status — 27 December 2026

The canonical owner register's final approval commit is fe043ed289061c72db05f0d3275eed66f3290dfb (repository owner enginejank-arch). It records **0 Pending / 64 Approved / 0 Rejected**. OD-060, OD-061 and OD-062 are approved as detailed in the owner register and OD-060–OD-062 Vault Migration Report; OD-063/064 remain approved. Earlier 62/2 counts in this record are historical snapshots and are superseded. Source implementation, verification and release gates remain separate.


## Current canonical owner status — final reconciliation — 27 December 2026

The canonical Project 001 owner register records **0 Pending / 64 Approved / 0 Rejected**. This current state supersedes all earlier review-time 60/0 and 62/2 status statements retained in this ledger.

- OD-001–OD-059: approved in the sequential owner review, with the clarifications recorded in the canonical owner register.
- OD-060: approved two-player start floor (one Survivor + one human-controlled map Threat Controller) and scale-up beyond that floor. Exact maximum, role ratio, additional-controller policy and scaling curve remain unspecified.
- OD-061: approved adaptation of the historical AFTERLIFE Art Direction Bible into [[Art/Ruined Season Art Direction Bible]].
- OD-062: approved separation of reusable material standards and Ruined Season-specific palette/mapping; the original mixed-scope source is preserved.
- OD-063/OD-064: approved five-map/two-pillar scope and minimum one-Survivor/one-human-controller support on every map.

See [[Architecture/2026-12-27 Ruined Season OD-060-OD-062 Vault Migration Report]] for the migration record. Remaining TBDs are parameters, contract details or implementation tasks—not pending approval of these directions.

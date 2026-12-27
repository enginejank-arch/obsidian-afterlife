# AFTERLIFE — Portfolio and Project Dashboard

> **Portfolio source of truth:** [[00 - Vault Home]] · [[AFTERLIFE - Portfolio Charter and Multi-Game Operating Model]]  
> **Project 001:** [[Games/Project 001 - AFTERLIFE/README - Project 001]]  
> **Last structural review:** 2026-12-26

## 1. Portfolio identity

AFTERLIFE is an expandable game-development portfolio and canonical knowledge source. The portfolio can contain indefinitely many games and shared systems.

- **Project 001 / Goal 001:** the game named AFTERLIFE.
- **Additional games:** none registered yet.
- **Shared systems:** registry established; promotion and per-game adoption are deliberate, versioned steps.
- **Knowledge vault:** `enginejank-arch/obsidian-afterlife`.
- **Project 001 source:** `enginejank-arch/Afterlife`.

## 2. Project 001 — game identity

AFTERLIFE is a Roblox asymmetric multiplayer survival-horror game. Its documented initial experiences are:
- **The Forgotten Valley:** survivors face a player-controlled environmental disaster.
- **The Hollow Forest:** survivors face a player-controlled monster, the Warden.

The shared experience emphasizes teamwork, readable counterplay, resource management, shelter/crafting, suspense and replayability. Exact player counts, match policies and win conditions are governed by current game specifications and owner decisions.

## 3. Truth and implementation status

<mark>V1 is not a functional, operational or monetized release.</mark>

The 2026-12-26 source review and continuation record identify significant gaps, including:
- Incomplete MatchPlace gameplay composition.
- Missing or incomplete inventory, resource, crafting, shelter, combat, survivor-state, threat, results and return-flow implementation.
- Missing client/shared source tree and client HUD.
- Missing authored map templates/assets and incomplete map/catalog alignment.
- Unresolved persistence, reward, transfer and individual-escape implementation.
- Zero PlaceId sentinels and empty monetization catalogs in the reviewed source baseline.
- Prototypes and design documents exist, but do not establish production integration or runtime verification.

The source repository has a separate prototype library. Prototype code is not included in Roblox runtime mappings unless deliberately promoted and integrated. See [source repository](https://github.com/enginejank-arch/Afterlife) and [prototype library](https://github.com/enginejank-arch/Afterlife/tree/main/prototypes).

**Do not report a feature as implemented, tested, operational or monetized without current repository/runtime evidence.** Refresh the source audit before making a new implementation-status claim.

## 4. Vault organization and integrity

- Current Vault inventory (main @ be6c47a4e3968d2530d9c366eb3d0edcc2374dfd): 356 tracked files / 318 Markdown documents / 38 SVG files / 0 Lua or Luau files across 14 top-level folders; 94 Research Markdown documents.
- The 315-document pre-Wave-4 corpus has structural validation coverage through recursive 306-document baseline scans and targeted revalidation of later changes. Wave 4's 15 changed/new documents received targeted wiki-link validation (227 links checked); Wave 5's 15 changed files received targeted validation (437 links checked, zero broken or ambiguous). The complete 318-document corpus has not yet received a fresh full recursive scan.
- Research and generated asset pack indexes cover their complete document collections.
- Project 001 now has a shared-system adoption register and a decisions/risks navigation index; reusable templates are available for future games.
- Four API contract files now have normalized canonical filenames; their former double-period paths remain compatibility stubs. Five `Untitled` paths are also retained compatibility stubs with active backlinks. See [[2026-12-26 AFTERLIFE Vault Index Coverage and Integrity Audit]].
- Semantic authority: Waves 1–6 findings are recorded; all 94 current Research Markdown documents have document-level dispositions, while the full 318-document semantic audit remains in progress. SA-029/SA-030 corrected residual reward ownership wording. Current Git-tracked inventory is 356 files / 318 Markdown / 38 SVG. The connected/local Obsidian vault sync and untracked native content are not verified by GitHub inspection alone (SA-023/024). See [[Architecture/AFTERLIFE Semantic Authority and Contradiction Audit]].
- External URL/asset reachability, factual freshness, complete per-document semantic review and live Obsidian inventory/sync remain open; structural path/link integrity is validated for the 315-document pre-Wave-4 baseline plus targeted validation of all 15 changed/new Wave 4 documents; a fresh full 318-document scan remains open.

## 5. Project 001 development order

1. **P0 — source and architecture truth:** maintain the source-to-contract register; resolve owner decisions; establish exact system ownership and constructor dependencies.
2. **P0 — multiplayer lifecycle:** lobby, match transfer, arrival admission, persistence ownership, recovery and shutdown.
3. **P0 — gameplay transaction foundations:** trusted interactions, inventory/resource transactions, crafting and shelter atomicity.
4. **P0 — complete match composition:** threat/combat/survivor state, objectives, map runtime and readiness gates.
5. **P0 — outcomes and continuity:** individual escape, immutable results, durable rewards, return transfer and recovery.
6. **P1 — client experience:** shared/client source structure, HUD, screen state, input and accessibility.
7. **P1 — authored content:** versioned map manifests, templates, map assets, resource/recipe/shelter/threat catalogs.
8. **P1 — economy and operations:** real catalog IDs, receipt handling, fair monetization, analytics, privacy and incident operations.
9. **Release gates:** automated/static checks, Roblox Studio integration, multiplayer playtests, operational drills and explicit release approval.

Priority order is a planning framework; current blockers and owner approvals remain in the linked decision register and latest reconciliation.

## 5. Portfolio expansion order

For each future game:
1. Register the project ID and create its project home.
2. Define its unique game vision and scope.
3. Identify shared-system candidates.
4. Adopt/configure/extend/decline each relevant shared system with pinned versions.
5. Create a separate source repository or clearly defined source boundary.
6. Establish game-specific acceptance, testing and release gates.

Do not delay Project 001 by inventing future games, and do not constrain future games to Project 001's architecture where the reuse case is not proven.

## 6. Canonical navigation

- [[AFTERLIFE - Portfolio Charter and Multi-Game Operating Model]]
- [[AFTERLIFE - Unified Knowledge Map]]
- [[Games/README - Game Portfolio]]
- [[Shared Systems/README - Shared Systems Registry]]
- [[Games/Project 001 - AFTERLIFE/Project 001 - Current Specification Index]]
- [[Architecture/2026-12-26 AFTERLIFE Consolidated Owner Decision Brief and Approval Register]]
- [[Architecture/2026-12-26 AFTERLIFE Cross-Repository Source of Truth Register]]
- [[AFTERLIFE - Creative Production & Code Index]]
- [[Research/00 - Deep Research Navigation]]

## Vault-wide review

- [[Architecture/AFTERLIFE Vault-Wide Review Workboard]] tracks the multi-lens review of all vault domains, remaining per-document dispositions and live-Obsidian completion gates.
- Repository status and live Obsidian synchronization are separate facts. Current Git-tracked inventory is not a certification of local settings, attachments, canvases or untracked content.

## 7. Governance

Preserve [[Always follow this rule no matter what]]. Owner approval remains required for changes to master rules, scope, unresolved policy decisions and production promotion. Research and assistant-generated proposals are not approvals.


## AFTERLIFE V1 implementation status — 26 December 2026

**V1 is not functional, operational or monetized.** The latest read-only source audit confirms:
- PlaceId sentinels remain zero and the monetization catalogs remain empty.
- MatchPlaceBootstrap does not compose MatchRuntimeService or the full gameplay graph.
- Profile leases lack unique token/generation fencing and per-user serialized mutation ordering.
- RewardService has no immutable-result input or durable per-player grant-delivery ledger and depends on missing RewardPolicy.
- ObjectiveService lacks a trusted interaction-proof envelope, deterministic dependency-failure propagation and per-player escape state.
- MapLoader lacks MapVersion/manifest-hash provenance and deep marker validation.
- Map voting lacks VoteId generation; stale delayed finalization can affect a newer vote and zero votes leave MapId unset.
- Production src/client and src/shared layers, HUD, authored runtime map assets and complete gameplay domains remain missing. Existing prototype UI files do not satisfy those gates.

Continue from [[Architecture/2026-12-26 P0-J Profile Reward Objective Map and Lobby Source Drift Audit]] and [[Research/2026-12-26 AFTERLIFE V1 Blocking Gate Reconciliation P0-H P0-I]]. Source remains read-only; no tests, Studio execution, playtesting or deployment.


Canonical P0-B/P0-E continuation: [[Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]].


## Vault integrity update
- The five original `Untitled` Project 001 documents are preserved under [[Games/Project 001 - AFTERLIFE/Legacy/README - Legacy Source Documents]] with descriptive filenames; old paths are navigation stubs.
- Conflicting early player-count proposals (5–9 and 8–12) are explicitly unresolved and require owner decision; neither is treated as approved.
- Historical, superseded repository-authority statement: an earlier dashboard said the Project 001 source repository was the sole code location. That claim no longer applies. Current canonical code lives at [[Games/Project 001 - Ruined Season/Source Code/README]] inside this vault; `enginejank-arch/Afterlife` is the historical import baseline. The 36 prototype modules remain isolated under `prototypes/` and are not runtime-integrated.
- See [[AFTERLIFE - Vault Canonicalization and Document Lifecycle Register]] for filing, authority and redundancy rules.


## Wave 5 Research disposition

All 94 current Research Markdown documents have document-level dispositions in [[Research/AFTERLIFE Research Corpus Document Disposition Ledger]] (92 pre-existing documents plus the two Wave 5 review artifacts). This does not complete claim-level evidence verification or the full-vault semantic audit.


## Wave 6 architecture ownership reconciliation

SA-029 and SA-030 corrected the remaining stale RewardService-calculates-rewards wording in the broad Match Gameplay Integration contract and Inventory/Progression ownership table. Current target: RewardPolicy calculates the immutable RewardPlan during MatchResultsService finalization; MatchResultsRepository persists the immutable result aggregate and grant/return ledgers; RewardService delivers persisted grant obligations through PlayerDataService. No reward amounts, eligibility thresholds, or pending owner decisions were changed. See [[Architecture/AFTERLIFE Semantic Authority and Contradiction Audit]] and [[Architecture/AFTERLIFE Vault-Wide Review Workboard]].


## Current owner-authority correction — 26 December 2026

This document is retained as a historical dashboard snapshot and compatibility path. Its earlier statements that AFTERLIFE is the current project title or that `enginejank-arch/Afterlife` is the current source location are superseded.

- **Current game title:** Ruined Season.
- **Single source of truth:** the complete Obsidian vault.
- **Canonical Project 001 source:** [[Games/Project 001 - Ruined Season/Source Code/README]] inside this vault.
- **External repository:** `enginejank-arch/Afterlife` is the historical source-import baseline only; any future export is derived from the vault.
- **Current dashboard:** [[Development Intelligence/Portfolio Dashboard]].
- **Current project home:** [[Games/Project 001 - Ruined Season/README - Project 001]].

Retain the preceding material for provenance. Do not use its former repository authority or project naming as current instructions.

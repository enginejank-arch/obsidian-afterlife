# Ruined Season — V1 Release Readiness and Human Playtest Gate Reconciliation

**Review date:** 26 December 2026  
**Status:** Static source/design audit only. V1 is **not functional, operational or monetized**. Human playtesting is **blocked**.

## Current gate status

| Gate | Scope | Current status |
|---|---|---|
| G0 | Tracked vault/source baseline, inventory and blockers | Complete for the tracked vault tree; GitHub is the authorized direct vault delivery path |
| G1 | Design, contracts, numeric policies and owner decisions | Owner decisions complete: **0 Pending / 64 Approved / 0 Rejected**; contract/design reconciliation and evidence gates remain in progress |
| G2 | Complete server gameplay systems and end-to-end composition | Incomplete; important gameplay, transaction, result and return modules are absent; MatchPlace composition is incomplete |
| G3 | Production client/shared experience | Not started as production runtime; no production client/shared tree; all 36 Lua/Luau prototype modules are explicitly marked prototype_not_runtime_integrated |
| G4 | Authored maps and content assets | Not started in runtime; 38 editable SVG concept-source files and 13 pack notes exist, but no authored runtime map templates/manifests, rigged animation assets or binary production models/audio are in the tracked tree |
| G5 | Persistence, transfer, results, rewards and recovery | Incomplete; lease fencing, per-user ordered mutation, immutable result/reward/return ledgers and repository ownership remain unresolved |
| G6 | Platform production setup | Not started; LobbyPlaceId and MatchPlaceId remain zero sentinels; no Studio place verification |
| G7 | Monetization | Not started; catalog is empty and real product/pass IDs, prices and approved grants are absent |
| G8 | Operations, analytics, privacy, safety and support | Design drafted; not operationally verified |
| G9 | Human playtest entry | **Blocked** until G1–G8 are complete, separately verified under authorization, and the owner explicitly opens the gate |

## Source baseline verified

- Canonical executable source is inside [[Games/Project 001 - Ruined Season/Source Code/README]] in the Obsidian vault. GitHub is a synchronization/version-control channel, not a competing source authority.
- Tracked source inventory: 21 runtime Lua/Luau files, 36 prototype Lua/Luau files, 3 JSON metadata/project files and 9 supporting Markdown records.
- All 57 code files and all 3 JSON files have matching original-import and current canonical hash records. The prototype catalog lists 36 entries and every catalog path resolves.
- JSON parsing is recorded for both Rojo project mappings and the prototype catalog. This does **not** establish Luau syntax validity, runtime correctness, integration or Studio behavior.
- Three legacy DataStore names remain deliberately unchanged for continuity; MapLoader retains an explicit old map-folder fallback until Studio assets are inspected and migrated.

## Current P0/P1 release blockers

1. **P0-A — transfer and durable record ownership:** MatchBackend remains the current transfer writer; MatchRecordRepository extraction and ambiguous-write/recovery semantics remain proposed and owner-pending.
2. **P0-B/P0-K — profiles and shutdown:** current lease ownership is JobId/expiry based; LeaseToken/LeaseGeneration fencing, one ordered per-user mutation queue, lifecycle generation and coordinated shutdown are not implemented.
3. **P0-C — gameplay transactions and trusted interaction:** InventoryService, ResourceService, CraftingService, ShelterService and TrustedInteractionAdapter are absent; atomic transaction and authorization boundaries remain design work.
4. **P0-D — MatchPlace readiness/composition:** MatchPlaceBootstrap does not construct and start the complete MatchRuntimeService/MatchService/role/map/objective/reward dependency graph.
5. **P0-E — immutable results, rewards and return:** MatchResultsService/Repository, durable per-player grant delivery and return ledgers/coordinator are absent; disconnected-player recovery is not complete.
6. **P0-F/P0-G — lobby/map-vote/match lifecycle:** vote generation/no-vote policy and exact phase/outcome/disconnect behavior require contract completion, owner decisions and verification.
7. **P0-H/P0-I — lobby membership and admission:** cross-server transfer recovery, full roster admission and bootstrap event wiring remain incomplete.
8. **P1 — maps, threat, combat, survivor and escape:** runtime content and several gameplay modules are missing; candidate maps, quantities and balance values remain unapproved/TBD.
9. **P1 — client/shared, accessibility and communication:** UI/HUD/audio prototypes are not production runtime; client state/remotes/input/accessibility and device/network behavior are unverified.
10. **P1 — monetization, analytics, privacy and operations:** empty catalog, no approved real product IDs/prices, no operational receipt/refund/support/incident/privacy/analytics evidence.

## Owner decisions and release authority

- [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]] is the canonical owner-only decision register. OD-001 through OD-064 are approved in the canonical owner register. OD-060 approves the two-player minimum and scale-up direction; OD-061 approves the Ruined Season Art Direction Bible; OD-062 approves the shared/material-specific standards split; OD-063 approves five-map scope; OD-064 approves the one-Survivor/one-controller floor. Remaining TBD values are implementation/design parameters, not pending approval of these directions.
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]] is the current implementation-to-requirement evidence matrix.
- P0-A through P0-K and the P1 reconciliation records provide current domain contracts and source-drift findings. Proposed contracts are not owner approvals or implementation.
- Numeric budgets, retention periods, prices, PlaceIds, roster thresholds, map policies, reward amounts and other owner-only choices remain open. No defaults are silently promoted.

## Human playtest gate

Human playtesting cannot begin until the V1 is fully functional, operational and monetized; G1–G8 are complete; required static, automated, Studio, multiplayer, device, recovery, privacy and operations verification is recorded under separate authorization; and the owner explicitly opens G9.

No implementation, automated tests, Studio execution, playtests, live experiments, publishing or deployment occurred in this review.

## Historical source

[[Research/Legacy Source Archive/99 - AFTERLIFE Ordered V1 Readiness Gates Dependency Register and Human Playtest Entry Criteria]] is retained as the original dated gate snapshot and provenance. It is not the current authority; use this gate summary and the current Implementation Traceability Matrix.


## Owner decision update — OD-063 / OD-064 (27 December 2026)

The owner register now records two approved Project 001 decisions:

- **OD-063 — Approved:** five dedicated V1 map/threat combinations: Hollow Forest/Warden, Rookery Fairgrounds/Bellman, Ashglass Foundry/Breaker, Forgotten Valley/Tempest, and Cinderline Ridge/Wildfire. Three maps belong to the monster-survival pillar and two to the player-controlled disaster-survival pillar; those pillars remain mechanically distinct.
- **OD-064 — Approved:** every V1 map must support a match beginning with exactly one Survivor and one human-controlled threat controller. Required objectives and counterplay must be viable for one Survivor.
- **OD-060 — Approved:** every V1 map must support exactly one Survivor and one human-controlled Threat Controller at minimum, and scale up to more players. Maximum population, role ratio, additional controller policy and exact scaling remain TBD; historical 5–9 and 8–12 proposals are not approved limits.

The current owner register count is **0 Pending / 64 Approved / 0 Rejected**. These approvals establish content scope and minimum supported match composition only. They do not approve implementation, tests, Studio execution, human playtesting, monetization, publishing or deployment.

**Impact on release gate:** G1 remains incomplete because other owner decisions and contract/policy reconciliations remain open. G2 and subsequent gates remain incomplete. G9 human playtest entry remains blocked. The five-map greybox and 1v1 validation plan is still proposed and unexecuted; see [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]].


## Owner-decision authority refresh — 27 December 2026

The final owner approval register commit fe043ed289061c72db05f0d3275eed66f3290dfb records **0 Pending / 64 Approved / 0 Rejected** and explicitly approves OD-060 through OD-062. This supersedes the earlier 62 Pending / 2 Approved review-time snapshot. These approvals do not authorize source implementation, testing, Studio execution, monetization verification, publishing, deployment or human playtesting.

- OD-060 is approved: every V1 map supports a match starting with exactly one Survivor and one human-controlled Threat Controller, and the match scales up with more players. Maximum population, role ratio and additional human-controller policy remain unresolved parameters; no AI takeover or multi-threat requirement is implied.
- OD-061 is approved: [[Art/Ruined Season Art Direction Bible]] is the governing visual authority, adapted from the preserved historical AFTERLIFE Bible.
- OD-062 is approved: shared reusable material standards and Ruined Season-specific palette/mapping are separated.

This updates documentation authority only. Readiness gates, runtime implementation, tests, monetization verification and playtest authorization remain independently evidence-gated.


## P0 source revalidation — OD-064 minimum and five-map admission

A fresh static read of the current tracked Lua source confirms that the approved 1 Survivor + 1 human controller minimum and five-map scope are not implemented end-to-end:

| File | Current source evidence | Consequence |
|---|---|---|
| `LobbyPolicy.lua` | `MIN_PLAYERS = 8` (line 7); `CanStart` rejects counts below the minimum (line 157); map validation accepts only ForgottenValley/HollowForest (lines 84–85) | A two-player 1v1 match cannot pass lobby readiness; only two maps accepted |
| `MultiplayerConfig.lua` | MinimumPlayers=8, PreferredPlayers=10, MaximumPlayers=12 (lines 6–8); validator hard-codes those values (line 106) | Legacy 8–12 policy is enforced, not merely displayed |
| `LobbyService.lua` | StartLobby calls LobbyPolicy.CanStart (line 442); map selection accepts only ForgottenValley/HollowForest (lines 424–425) | Lobby start and map selection block OD-063/064 requirements |
| `MatchService.lua` | Roster validation uses MinimumPlayers/MaximumPlayers (lines 127–128); VALID_MAPS contains only ForgottenValley/HollowForest (lines 9–10) | Match admission and runtime validation reject the new scope |
| `MapVoteService.lua` | MAPS contains only ForgottenValley/HollowForest (lines 9–10); vote counts/tie resolution enumerate only those two (lines 85, 114, 121, 128–129) | Three approved maps cannot enter voting/finalization |
| `MapLoader.lua` | Valid map registry contains only ForgottenValley/HollowForest (lines 9–10) | Three approved maps cannot load |
| `ObjectiveService.lua` | Map validation accepts only ForgottenValley/HollowForest (line 119) | Three approved maps cannot initialize objectives |

**Release effect:** G2 remains incomplete. OD-064's 1v1 floor and OD-063's five-map scope are approved design requirements, not runtime capabilities. The required change is a coordinated admission/config/map-registry/objective integration across the full lobby → transfer → MatchPlace path. Changing MIN_PLAYERS alone is insufficient. No source was modified, no tests were run and no implementation authorization is inferred.


## Runtime source audit — 27 December 2026

The complete bounded static review of all 21 runtime Lua/Luau modules is recorded in [[Architecture/Ruined Season Runtime Source Static Audit 2026-12-27]]. It confirms the OD-064 1+1 admission blocker, OD-063 two-map runtime allowlists, incomplete MatchPlace gameplay composition, profile lease fencing gaps and incomplete durable result/reward/return pipeline. Monetization receipt code exists but product catalog is empty. G2 remains incomplete; G9 remains blocked. No source or tests changed.

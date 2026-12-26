# AFTERLIFE — V1 Release Gate Traceability and Evidence Ledger

Date: 2026-12-26  
Source baseline: `enginejank-arch/Afterlife` `main` at `9733b942f10268550db2de0096c1ddced47c277f`  
Vault baseline: `research/phase-1-foundation`  
Method: static reconciliation of the V1 gate, source-to-runtime matrix, API contracts, research reviews, and current GitHub tree.  
No runtime, Studio, test, or playtest evidence collected.

## Purpose

Translate the V1 Operational and Monetization Gate into a traceable evidence ledger. A source file or design contract is not proof that a system is integrated or operational. Every gate must remain in its own status until evidence exists.

## Gate status summary

| Gate area | Current evidence | Current status | Blocking evidence / work |
|---|---|---|---|
| Repository and source control | 38 tracked files: README, two Rojo mappings, two bootstraps, 19 server services, 14 research docs | Source-authored / Static-reviewed in reviewed areas | Source inventory does not prove place integration or V1 completeness |
| Waiting Room | Bootstrap constructs LobbyService, MapVoteService, PlayerDataService, profile sessions, monetization, backend, coordinator, and WaitingRoomServer | Source-authored; statically reviewed | Real PlaceId/configuration, client UI, operational observation, unresolved lifecycle policies |
| MatchPlace admission | Bootstrap constructs backend, profile data/session, arrival admission, and receipt service | Source-authored; partially composed | Gameplay composition root absent; admission chain is not a playable match |
| Match gameplay | MatchService, ObjectiveService, MapLoader, RewardService, MatchRuntimeService, RoleService, RoleHistoryStore modules exist | Source-authored; not integrated in MatchPlace bootstrap | Full composition, approved policies, map content, threat kits, survivor systems, UI, recovery |
| Map/content | MapLoader expects ForgottenValley and HollowForest template hierarchies | Designed/source-dependent; content unverified | No tracked map models/manifests, objective/resource/shelter content, or complete spawn-capacity contract |
| Transfer and recovery | MatchBackend/Coordinator/Arrival source and multiple static reviews | Source-authored; static-reviewed | Durable operator queue, lease-token fencing, restart reconciliation, ambiguous launch disposition, late callback monotonicity |
| Profile persistence | PlayerDataService and PlayerProfileSessionService source exist | Source-authored; static-reviewed | Unique durable lease token/generation, worker fencing, schema/ledger entry validation, bounded storage, migration/recovery |
| Rewards and outcomes | RewardService and MatchService source exist | Source-authored; static-reviewed | Approved RewardPolicy/DisconnectPolicy, immutable settlement manifest, per-player settlement status, integrated outcome lifecycle |
| Monetization | MonetizationService receipt handler exists; catalog is intentionally empty | Receipt infrastructure source-authored; not monetized | Real product/pass IDs, approved versioned grant schema, grant fingerprint, UI, entitlement application, support/refund/reconciliation |
| Operations and player protection | Some logging and bounded retry behavior exists in source | Partially designed/source-authored | Operational health signals, durable incident queue, moderation/reporting, exploit response, privacy/retention and support procedures |
| Mobile, PC, accessibility | Product requirement documented | Designed; unverified | Client UI, input implementations, accessibility and device-specific integration |
| Platform configuration | Config contains intentional PlaceId sentinels and startup guards | Not platform-configured | Owner-supplied published LobbyPlace/MatchPlace IDs, real Creator Hub product IDs, settings and permissions |
| Human playtesting | V1 gate explicitly says not achieved | Not authorized | User's complete functional + operational + monetized V1 condition and explicit authorization |

## Evidence classification rules

- **Designed:** requirement or intended behavior exists in a document.
- **Source-authored:** code exists in the repository.
- **Static-reviewed:** source was inspected without execution.
- **Integrated:** dependencies are instantiated and connected by the correct place bootstrap.
- **Platform-configured:** real published place/product IDs and platform settings are supplied.
- **Operationally observed:** actual published Roblox operation is evidenced under an authorized process.
- **Playtest-authorized:** owner explicitly opens the human playtest phase after the V1 gate.
- **Verified:** evidence supports the exact claim and scope.
- **Unverified:** evidence is absent, incomplete, or not authorized to obtain.

A single module can be Source-authored and Static-reviewed while its feature remains Not integrated, Not platform-configured, and Operationally unverified.

## Critical sequencing dependencies

1. Resolve owner decisions and approved policies before finalizing behavior: AI threat fallback, threat/survivor disconnect and rejoin, no-vote fallback, map selection, reward policy, retention/shutdown behavior, and any scope changes.
2. Complete authored content contracts and map manifests before integrating MapLoader/ObjectiveService.
3. Define trusted server adapters and shared survivor systems before calling objectives or match lifecycle playable.
4. Integrate RoleHistoryStore/RoleService, MapLoader, ObjectiveService, RewardService, MatchService, and MatchRuntimeService in MatchPlace only after policies and dependencies are approved.
5. Establish durable recovery ownership for transfer, profile lease, role-history saga, outcome cleanup, and reward settlement.
6. Complete client UI, accessibility, mobile/PC interaction, moderation, telemetry, support, and privacy operations.
7. Configure real platform IDs and products only after approved configuration and fulfillment contracts.
8. Keep the playtest gate closed until the entire V1 is fully functional, operational, and monetized, then obtain explicit authorization.

## No-testing directive

This ledger is not a test plan and does not authorize testing. The user instruction remains:

- No testing.
- No Studio sessions.
- No runtime simulations.
- No human playtesting before complete functional, operational, monetized V1 and explicit authorization.
- No publishing or deployment.

Research/09's future playtest framework remains deferred. The existence of a future verification requirement does not permit performing it now.

## Current conclusion

The current repository contains a meaningful multiplayer and persistence foundation, but the V1 gate is not achieved. MatchPlace gameplay composition, map assets and objective content, core survivor/threat systems, client UI, approved reward/disconnect policies, real platform configuration, full monetization, and operations readiness remain incomplete or unverified.

No overall completion percentage is asserted: the gates are dependent and not meaningfully additive. No code source changes or runtime validation are part of this document.


## Repository inventory correction — 2026-12-26

The current game `main` tree at `c90ddd4e9efc713c04119c12132262f6cb5faf3f` contains **40 tracked files**, not 38: README, two Rojo mappings, two bootstraps, 19 server services, and 16 research documents (Research/00–15). Research/14 and Research/15 are newly present since the previous inventory. The latest commit adds Replay findings to Research/13; it does not alter gameplay source. All release-gate statuses and blockers in this ledger remain unchanged. A larger research library is not evidence of integration, platform configuration, operational observation, or V1 completion.


## Repository inventory correction — 2026-12-26 (41 files)

The current game `main` tree at `ca949969718a2d8956d2b64d8e67f91367edcc75` contains **41 tracked files**, not 40: README, two Rojo mappings, two bootstraps, 19 server service modules, and 17 research documents (Research/00–16). Research/16 adds a cross-platform data brief and 12 proposed future experiments. The latest commit changes only the Research/00 index. No gameplay source changed and all integration, configuration, operational, and monetization blockers remain. The experiment list does not authorize tests or playtesting.


## Repository inventory correction — 2026-12-26 (42 files)

The current game `main` tree at `26d25ae9ab95df2afa58d5583ca7926c89ec6d0a` contains **42 tracked files**: README, two Rojo mappings, two bootstraps, 19 server services, and 18 research documents (Research/00–17). Research/17 adds cross-platform 2027 trend/retention strategy. The latest inspected commit changes only Research/14. No gameplay source changed; all V1 integration, configuration, operational and monetization statuses remain unchanged. Research/17's proposed tests are not authorized by the user's no-testing directive.


## Repository inventory correction — 2026-12-26 (43 files)

The current game `main` tree at `d759c3cd0f2f83caf9a9fbe5eb24bd33a4d6c69b` contains **43 tracked files**: README, two Rojo mappings, two bootstraps, 19 server services, and 19 research documents (Research/00–18). Research/18 is a quantitative data appendix. The latest inspected commit changes only Research/11. No gameplay source changed. The evidence appendix does not alter V1 gate statuses; platform metrics are not evidence of Afterlife retention or readiness.


## MatchPlace composition and ownership-fencing addendum — 2026-12-26

The current MatchPlace bootstrap is admission/profile/receipt infrastructure only. It does not construct RoleHistoryStore, RoleService, MapLoader, ObjectiveService, RewardService, MatchService, or MatchRuntimeService. The full gameplay composition is not integrated; RewardPolicy and DisconnectPolicy remain owner-approved dependencies.

Research/38 adds MATCH-005: ResolveMatch can resume after a yielding reward grant and write through `_match` after Destroy clears it. It also adds DATA-007: JobId-only durable ownership cannot distinguish a stale Player A operation from Player B after a same-server reconnect; the post-write local Player check is too late to prevent a committed mutation. Required design is exact match/session generation fencing and durable recovery visibility.

No game source changed. No tests, Studio, runtime simulations, human playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Repository inventory correction — 2026-12-26 (46 files)

The current game main tree at `347d436050b5834de504fba2a28e08b5e93b1f77` contains **46 tracked files**: README, two Rojo mappings, two bootstraps, 19 server services, and 22 research documents (Research/00–21). Research/19–21 are newly indexed competitor, concept/monetization, and retention research. The latest commit changes only Research/00. No gameplay source changed; all release gate statuses remain unchanged. The competitor and concept research does not prove product demand, live competitor retention, revenue, integration, or V1 readiness. The suggested prototypes/experiments remain unauthorized under the no-testing directive.


## Latest source-head reconciliation — 2026-12-26

A subsequent game-repository commit advanced main to `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`. Its only changed file is `Research/20 - Top 100 Future Viral Roblox Game Concepts and Monetization Experiments.md`; it consolidates the monetization tactic list at exactly 100 numbered entries and moves three guardrails into an always-on note. The recursive tree remains 46 files: 22 research docs, 19 server services, two bootstraps, two Rojo mappings, and README. No gameplay source changed. This is a research-only update; no prototype, test, monetization experiment, or implementation was run or authorized.


## Map/content evidence addendum — Wave 23 — 2026-12-26

The current game main head is `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`; its latest commit changes only Research/20. The recursive inventory remains 46 tracked files (README, two Rojo mappings, two bootstraps, 19 server services, 22 research docs); no map models/manifests, UI/client source, or new gameplay services were added.

Research/40 and the MapLoader API Contract define design-only acceptance evidence for map package schema/version/fingerprint, 11-survivor plus one-threat capacity, objective graph budgets/reachability, failure propagation, final-escape cardinality, resource/shelter schemas, and trusted interaction adapters. These are Designed requirements only. Actual map content remains Unverified and not platform-integrated. Proposed graph limits are unapproved. No source implementation, validator, Studio, tests, runtime observation, playtesting, publishing, or deployment occurred. The human playtest gate remains closed; V1 remains incomplete and not monetized.


## Role-history recovery evidence addendum — Wave 24 — 2026-12-26

Research/41 and the RoleHistoryStore API Contract define design-only controls for the durable two-key role selection saga. New ROLE-008 and ROLE-009 cover permissive malformed-record normalization and operations resuming after service destruction. Existing ROLE-005 is refined with ClaimToken/ClaimGeneration fencing; ROLE-006 requires independent Pending-claim discovery; ROLE-002 requires terminal MatchId uniqueness evidence instead of immediate deletion. RoleHistoryStore/RoleService remain Source-authored, not Integrated into MatchPlace, and Operationally unverified. No implementation or tests were performed.


## Transfer recovery evidence addendum — Wave 25 — 2026-12-26

Research/42 adds TRANSFER-007: a delayed TeleportAsync error path may regress a Completed transfer to Pending because the transform checks StartToken but not terminal State or complete arrival evidence. The contract requires Completed/Arrived monotonicity, token/generation-fenced per-user retries, attempt-level dispatch records, and durable recovery discovery independent of local watchers. TRANSFER-002/003/006 and ARRIVAL-002 are refined, not duplicated. All remain source-authored/static-reviewed design blockers; no implementation, tests, runtime observation, or playtesting occurred.


## Shared gameplay systems evidence addendum — Wave 26 — 2026-12-26

Research/43 and Shared Gameplay Domain API Contract v1 add Designed-only boundaries for shared Survivor systems and map-specific Threat capabilities. The README still confirms these systems are absent from the tracked source tree. Inventory/resources/crafting/shelters, health/rescue, Environment/day-night/Blackout, Threat abilities, client UI/input, and trusted adapters remain Unimplemented/Unintegrated/Unverified. Match resources and temporary state are designed to remain match-scoped; persistent profiles and immutable reward settlement stay separate. No source code, tests, Studio, runtime, publishing, deployment, or playtesting occurred. V1 remains incomplete and not monetized.


## Wave 53 evidence addendum — Roblox client/presentation coverage — 2026-12-26

Research/71–75, the descriptive-path Luau engineering reference, and two API contracts add design coverage for boot-to-return journey, remote authorization/snapshot semantics, Luau/runtime/networking/physics/performance, animation/camera/audio, responsive UI/HUD/input/accessibility, and Survivor/Threat loops. Game Research/33 already provides a broad technical field guide; Research/34 records the client/presentation gap. The current game tree still has no client/shared source mapping, UI/HUD, input controller, animation presentation, or camera/audio controller. All new artifacts are Designed only. No source implementation, GUI, assets, tests, Studio, visual validation, runtime observation, monetization configuration, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.


## Cross-repository Creator research evidence addendum — Wave 53

Reconciled the game repository's Research/33–38, descriptive-path Roblox Production Engineering Deep Reference, Core Server Source Audit Pass 1, and 1,030-visual / 1,020-audio idea banks (Research/23–24) with vault Research/71–75. The descriptive-path Creator Research Catalog is the catalog/coverage map. These documents provide source-backed platform research and project design, but no client/shared source, UI/HUD, animation/audio/VFX assets, map assets, or gameplay integration is established. Visual/audio prompt banks are not validated deliverables. All work remains Designed/static-reviewed; no testing, Studio, runtime, publishing, deployment, or playtesting occurred.


## Wave 54 evidence addendum — Lobby and map-vote projection

Research/73 and the Lobby Snapshot and Map Vote Projection Contract record source-observed snapshot shapes and PROJ-001–PROJ-010. Lobby Revision does not advance on CastVote; vote counts/lifecycle are not included in LobbyNotification; delayed vote finalization has no dedicated push event; GetMapVote is the current aggregate query; timestamps mix clock domains; NoVotes finalizes without SelectedMapId; and successful finalization differs from the query snapshot shape. These are source/design findings, not runtime-reproduced failures. No remote/client/schema change, polling interval, timestamp migration, or policy approval occurred. No tests, Studio, visual validation, runtime, publishing, deployment, or playtesting occurred.


## Cross-repository idea-bank count correction

The latest game Research/34 audit confirms 1,030 uniquely numbered visual prompts in Research/23 and 1,020 uniquely numbered audio prompts in Research/24. These are prompt banks, not validated or approved assets. The latest game main reviewed for this correction is `fae4bcc9d73f7430225e8618cb3d889e950fb9b0`; the source tree remains server-only for client/presentation purposes.


## Wave 55 evidence addendum — design and retention research

Research/74–79 adds source-labeled cross-platform trends, cohort retention definitions, ethical retention rules, visual/audio prompt banks, 2026 creator signals, and AFTERLIFE-specific prioritization. Game Research/39–47 adds complementary trend/retention/competitive evidence. The vault's 1,000/1,000 prompt banks and game repository's 1,030/1,020 banks are separate inventories; unique cross-repository concepts have not been deduplicated or empirically validated. Latest game main `f6b6bf20bd12b0ea32c74e10cffdda39d50eb6c6` has 81 files and 57 Research docs, with no client/shared source. No implementation, tests, Studio, runtime observation, publishing, deployment, or playtesting occurred.

| Lobby policy and membership | `src/server/Services/LobbyPolicy.lua`, `LobbyService.lua`, `MultiplayerConfig.lua` | Source updated: 2-player minimum, permanent 12-player maximum, exactly 1 Threat Controller + 1–11 Survivors; preferred size 10 remains provisional | **Partially aligned with OD-060/OD-064:** LobbyPolicy and MultiplayerConfig now admit the approved 1 Survivor + 1 human Threat Controller floor. Full MatchBackend → MatchArrivalService → MatchRuntime/MatchService admission, role assignment and runtime behavior remain unverified; preferred matchmaking population remains TBD. |# Ruined Season — Implementation Traceability and Release Readiness Matrix

**Project:** 001 — Ruined Season  
**Scope:** current vault-canonical source snapshot and its matching contracts/design indexes  
**Review date:** 2026-12-27  
**Status:** Static evidence only. This is not an owner-approved specification, test report or release certification.

## Truth labels
- **Present:** source or written specification exists in the vault.
- **Partial:** some modules exist but full end-to-end behavior or dependencies are missing.
- **Missing:** no runtime implementation exists in the reviewed `src/` tree.
- **Blocked:** implementation requires an owner decision, external configuration, authored content or another upstream gate.
- **Not verified:** no automated test, Studio run or runtime evidence was available.

A document, prototype or code file does not prove integration. A source module does not prove the feature works in Roblox Studio.

## Runtime implementation matrix

| Domain | Vault source evidence | Current status | Main gap / next proof |
|---|---|---|---|
| Lobby policy and membership | `src/server/Services/LobbyPolicy.lua`, `LobbyService.lua`, `MultiplayerConfig.lua` | Source updated: match minimum 2, permanent maximum 12, exactly 1 Threat Controller + 1–11 Survivors; preferred population 10 remains provisional | **Partially aligned with OD-060/OD-064:** LobbyPolicy and MultiplayerConfig now admit the approved 1 Survivor + 1 human Threat Controller floor. Full MatchBackend → MatchArrivalService → MatchRuntime/MatchService admission, role assignment and runtime behavior remain unverified; preferred matchmaking population remains TBD. |
| Waiting-room client boundary | `WaitingRoomServer.lua`, `WaitingRoomBootstrap.server.lua` | Present; action allowlist, schema checks, rate limiting and server-side delegation | Client UI/remotes are not integrated; exercise all negative authorization/rate-limit cases |
| Map voting | `MapVoteService.lua` | Present; server-side vote membership and finalization; legacy allowlist has two maps | Expand the allowlist to all five approved V1 MapIds in the same authorized change as MatchService/MapLoader/ObjectiveService; retain VoteId/generation, tie/no-vote and disconnect tests. |
| Match transfer backend | `MatchBackend.lua`, `MatchRecordRepository.lua`, `MatchCoordinator.lua` | Partial; Phase A repository adapter now owns the legacy DataStore/key and same-LobbyId in-process FIFO; MatchBackend remains the public facade | MatchBackend no longer performs direct DataStore calls. Transform callbacks remain in MatchBackend; exact attempt correlation, ordered retry, RecordRevision, LaunchUnknown recovery, restart reconciliation and full fault verification remain open. |
| Match arrival admission | `MatchArrivalService.lua` | Present as a service; verifies source and durable roster context | MatchPlace composition is incomplete; test source spoofing, wrong reserved server, missing/late roster members and datastore outage |
| MatchPlace runtime composition | `MatchPlaceBootstrap.server.lua`, `MatchRuntimeService.lua`, `MatchService.lua` | Critical partial | MatchPlace bootstrap does not construct or start MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService, RewardService or DisconnectPolicy; build and test the complete composition root |
| Player profiles and leases | `PlayerDataService.lua`, `PlayerProfileSessionService.lua` | Partial; load/renew/release and UpdateAsync profile mutation exist | Lease is JobId-scoped, not per-acquisition fenced; no per-user operation queue spans writes/retries/cache publication; test overlap, same-job reacquisition, stale release and shutdown |
| Role fairness | `RoleHistoryStore.lua`, `RoleService.lua` | Present as modules; persistent role history and assignment logic exist | Verify atomic fairness under concurrent servers, idempotent match commits and disconnect/rejoin policy |
| Map loading | `MapLoader.lua`; five V1 design-only manifests under Design/Maps/Manifests | Partial; server-owned templates are validated and cloned for two IDs only | Current whitelist allows only ForgottenValley/HollowForest; no authored runtime map templates/assets or manifest compiler integration. Add three MapIds only with approved templates and controller-mode compatibility; version-pin map context. |
| Objective graph/progress | `ObjectiveService.lua` | Partial; objective dependencies, cycle checks and bounded interaction IDs exist | Trusted world-interaction adapter is missing; validate distance, object identity, prompt ownership, line-of-sight, rate, role and roster before progress updates |
| Inventory/resources/crafting/shelter | No runtime modules in `src/` | Missing | Implement atomic server-owned transactions and contracts before wiring content and UI |
| Combat/survivor state/threat abilities/escape | No complete runtime modules in `src/` | Missing | Reconcile role-specific abilities, counterplay, damage, downed/revive, individual escape and match outcomes before integration |
| Match results and durable rewards | `RewardService.lua`, profile reward transaction code | Partial | RewardPolicy and full outcome/return composition are absent; online-session-only grant path does not provide durable disconnected-player delivery; implement immutable results and recoverable per-player grants |
| Monetization receipts | `MonetizationService.lua`, `MonetizationCatalog.lua` | Partial | Receipt path and profile PurchaseId record exist; catalog is intentionally empty; real IDs, grants, concurrency, offline rejoin and cross-place receipt delivery need approval/testing |
| Client/shared runtime | No production `src/client` or `src/shared` tree | Missing | Define stable remote protocol/state snapshots and accessibility rules, then add production client modules; current UI modules are prototypes |
| Audio and UI experiments | 28 audio and 8 UI prototype modules under `prototypes/` | Prototype only | Review dependencies, event wiring, performance/accessibility and asset licensing; do not count as runtime implementation |
| Analytics and live operations | Research and instrumentation specifications in vault | Design/research only | Implement first-party events, cohort definitions, incident/rollback/privacy/operations procedures and verify in a live test environment |

## Critical architecture findings

### 1. MatchPlace is not composed end-to-end
The MatchPlace bootstrap currently creates backend, profile, monetization and arrival services. It does not create the match gameplay dependency graph. The existing MatchRuntimeService requires MatchArrivalService, ProfileSessionService and MatchService, but is not wired into the bootstrap. As a result, durable arrival admission and profile load do not demonstrate that the match is initialized or started.

**Required gate:** write a complete composition diagram and constructor table; wire the exact dependency graph; add bounded startup, player departure, shutdown and recovery behavior; then test a full reserved-server match.

### 2. Persistence ownership and lease fencing remain critical
Historical baseline: MatchBackend opened `AFTERLIFE_MatchTransfers_v1` directly and used `L_<LobbyId>` keys. A Phase A MatchRecordRepository adapter is now present and owns the store/key/read/write operations; MatchBackend still supplies transform callbacks. PlayerDataService's lease uses JobId and expiry without a per-acquisition fence. These are separate ownership problems and must not be fixed by introducing two writers or a partially compatible schema.

**Required gate:** owner decision on repository ownership; preserve current schemas/keys during any extraction; design per-acquisition lease fencing and per-user serialized mutation; prove recovery after ambiguous writes and server overlap.

### 3. Reward delivery must survive disconnects
RewardService delegates reward math to an injected RewardPolicy, which is appropriate, but no approved RewardPolicy is present in runtime. GrantRewardTransaction requires a loaded owned profile session. A player who leaves before grant completion therefore needs a durable result/grant record and a recovery path independent of an active profile session.

**Required gate:** immutable match result; one durable per-player grant intent; payload fingerprint/idempotency; retry/acknowledgement/retention semantics; tests for disconnect, rejoin, duplicate processing and shutdown.

### 4. Map voting needs operation identity
MapVoteService stores one vote state per LobbyId; WaitingRoomServer schedules delayed finalization by LobbyId. The current FinalizeVote reads the active state's EndsAt and rejects calls before that deadline, so an old callback cannot finalize a replacement vote early. It can still invoke finalization on a later, already-expired generation because VoteId/VoteRevision is not carried.

**Required gate:** generate immutable VoteId or generation; include it in scheduled finalization and compare against the currently active vote before state mutation.

### 5. Game content and client experience are not present in runtime source
MapLoader expects authored templates with survivor spawns, threat spawn, objective definitions, resource spawns and shelter zones. No authored runtime maps/assets are present in the source snapshot. The 36 prototype modules comprise audio and client UI experiments; they are not production client/shared source.

**Required gate:** author and validate maps/manifests; define trusted interaction adapters and full gameplay state; implement client protocol/UI; perform mobile and network testing.

## Release blockers confirmed in the reviewed baseline

1. MatchPlace runtime composition is incomplete.
2. LobbyPlaceId and MatchPlaceId remain zero sentinels.
3. No authored runtime map templates/assets are present.
4. Inventory, resource, crafting and shelter runtime services are absent.
5. Threat abilities, combat, survivor-state and escape implementation are incomplete/missing.
6. Match result, reward and return lifecycle is incomplete; RewardPolicy/DisconnectPolicy are missing or unapproved.
7. Production client/shared runtime is absent.
8. Monetization catalog has no approved real product/pass identifiers or grants.
9. No automated test suite or recorded Roblox Studio/runtime/playtest evidence is present.

## Required verification ladder

1. **Static validation:** parse project/catalog JSON; validate every required module path and constructor dependency; run Luau lint/type checks where available.
2. **Unit/service tests:** test pure policies and every service's invariants using fake dependencies.
3. **Integration tests:** test lobby → transfer → reserved server → admission → profile → match start → outcome → result/reward → return.
4. **Fault injection:** datastore throttling/ambiguous writes, duplicate events, player disconnect, partial roster, teleport failure, server shutdown, stale callbacks and profile lease overlap.
5. **Roblox Studio verification:** two-place published/test experience with secure teleport settings and isolated test data.
6. **Multiplayer playtest:** role fairness, counterplay, readability, onboarding, completion, device/network matrix.
7. **Release approval:** real PlaceIds, content, monetization catalogue, analytics/privacy/operations, rollback and explicit owner approval.

## Related authority
- [[Games/Project 001 - Ruined Season/README - Project 001]]
- [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]]
- [[Games/Project 001 - Ruined Season/Decisions and Risks]]
- [[Games/Project 001 - Ruined Season/Source Code/README]]
- [[Development Intelligence/Deep Research - Ruined Season Project Audit]]
- [[Development Intelligence/Portfolio Decision Ledger]]
- [[Development Intelligence/Transferability and Lessons Library]]
- [[Architecture/Portfolio Organization and Migration Workboard]]



## Acquisition, first-session and player-evidence gate — Wave 20 (26 December 2026)

**Status: Not measured.** The project has no verified live acquisition cohort, Creator Analytics, first-session telemetry, uncoached player test or mature retention data in this vault review.

### Traceability

| Evidence / requirement area | Current source of truth | Current state | Required verification |
|---|---|---|---|
| Discovery promise and mode presentation | [[Research/2026-12-26 Ruined Season Market and Platform Research Delta]]; current mode specifications | Proposed presentation/validation principles; no measured comprehension | Compare pre-join expectation with selected mode, actual role and first-play reality. |
| Organic Home RFY acquisition | Roblox Creator Analytics after launch; Roblox Discovery definitions linked in the market research | No private analytics inspected; no RFY cohort data | Track impressions, plays, PTR and first-play bounce for organic RFY users only. Keep other sources distinct. |
| Early session clarity | Project event schema to be approved and implemented | First meaningful action, role/mode comprehension and stalled-decision events not verified | Observe uncoached first session from join through first objective and threat interaction. |
| Longitudinal retention | Creator Analytics and mature acquisition cohorts | D1/D2–7/D8–28 not measured | Report cohort maturity; do not treat immature windows as zero. |
| Co-play and party continuity | Approved party/transfer/match lifecycle contracts | Not runtime-verified | Test invite/join, host departure, mixed-skill party, disconnect/rejoin and return flow. |
| Fairness and accessibility | Role/threat/gameplay contracts and client accessibility specs | No validated playtest evidence | Segment role, mode, device/input and network where sample size supports it; verify audio-independent cues, motion controls and input parity. |

### Platform metric semantics

The current Roblox Recommended for You model uses multiple signals. PTR and first-play bounce refer to the first session for users who organically joined through Home RFY. The documented first-play bounce bands are under 60 seconds and 61–180 seconds. D1, D2–7 and D8–28 measure later behavior of the originally RFY-acquired cohort; those players may subsequently return through Continue or another surface. Search, sponsored, friend/social and other sources are distinct acquisition cohorts.

These platform definitions are not targets or guarantees. No success threshold is set by this matrix. A longer session is not automatically a better experience; the goal is accurate expectations, useful play, fairness and player value.

### Release gate

Before a discovery/retention claim is made, the project must have:
1. Accurate title/icon/thumbnail/description/gameplay presentation for the selected mode.
2. A complete, functioning first-session route and understandable role/objective/counterplay.
3. Server-defined event semantics and a privacy-reviewed analytics plan.
4. Separately identified acquisition cohorts and mature observation windows.
5. Uncoached player evidence for both threat fantasies, multiple roles, devices and network conditions.
6. A documented correction loop when observed friction disagrees with the intended design.

This section creates no new owner-approved feature, numerical target, monetization decision or release authorization. See [[Research/2026-12-26 Ruined Season Market and Platform Research Delta]] and [[Development Intelligence/Deep Research - Ruined Season Project Audit]] for the evidence and interpretation.


## Vault source inventory and import-integrity verification — 26 December 2026

A fresh recursive tree and manifest check confirms the canonical vault source folder contains **69 files**:
- **21 runtime Lua/Luau files** under `src/`;
- **36 prototype Lua/Luau files** under `prototypes/`;
- **3 JSON files** (two Rojo mappings and the prototype catalog);
- **9 supporting Markdown records**.

The Import Manifest contains 60 original-import hash records and 60 current-canonical hash records. All **57/57 Lua/Luau files and 3/3 JSON files** match both their recorded original source-commit blobs and their current canonical vault Git blobs. The original source commit is `c3ead1ce57277879550c4d96e1f05c16aef8cee3`. The 36-entry prototype catalog has zero missing paths and marks every entry `prototype_not_runtime_integrated`.

The two Rojo mappings parse as JSON and identify `RuinedSeason` and `RuinedSeason-MatchPlace`. The runtime index lists the 19 service modules and both bootstrap entry points. This confirms file presence, manifest/hash integrity and navigation coverage only.

The documented runtime naming exceptions remain intentionally preserved: `AFTERLIFE_PlayerProfiles_v1`, `AFTERLIFE_RoleHistory_v1`, `AFTERLIFE_MatchTransfers_v1`, and the temporary `AfterlifeMaps` fallback while existing Studio assets are inspected/migrated. These are persistent storage/asset compatibility identifiers, not permission to perform a blind rename.

**Validation boundary:** no Luau parser/linter, automated tests, Roblox Studio execution, live DataStore/TeleportService exercise, multiplayer test or playtest was run. Hash integrity does not establish correctness, integration or readiness.


---

## Five-map V1 scope traceability addendum — 2026-12-27

**Owner decisions:** OD-063 approves five dedicated map/threat combinations (three monster maps, two disaster maps). OD-064 requires every map to support one Survivor + one human-controlled controller. These decisions authorize the design/content scope; they do not imply runtime support.

| V1 map | Design specification | Design-only manifest | Source MapLoader support | Runtime content status |
|---|---|---|---|---|
| Hollow Forest / Warden | [[Games/Project 001 - Ruined Season/Design/Maps/01 - Hollow Forest Map Specification]] | [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/HollowForest.manifest]] | MapId allowlisted | No approved template/assets; not runtime-ready |
| Forgotten Valley / Tempest | [[Games/Project 001 - Ruined Season/Design/Maps/02 - Forgotten Valley Map Specification]] | [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/ForgottenValley.manifest]] | MapId allowlisted | Existing source still lacks controller-only runtime context, manifest version pinning and map template/assets |
| Rookery Fairgrounds / Bellman | [[Games/Project 001 - Ruined Season/Design/Maps/03 - Rookery Fairgrounds Map Specification]] | [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/RookeryFairgrounds.manifest]] | Not allowlisted | No runtime template, markers, authored assets or ability definitions |
| Ashglass Foundry / Breaker | [[Games/Project 001 - Ruined Season/Design/Maps/04 - Ashglass Foundry Map Specification]] | [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/AshglassFoundry.manifest]] | Not allowlisted | No runtime template, markers, authored assets or ability definitions |
| Cinderline Ridge / Wildfire | [[Games/Project 001 - Ruined Season/Design/Maps/05 - Cinderline Ridge Map Specification]] | [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/CinderlineRidge.manifest]] | Not allowlisted | No disaster-controller runtime context, hazard implementation, template or assets |

Shared content and validation:
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/SharedCatalog.v1]] — design-only item/kit/buildable/recipe/controller catalog. Numeric definitions and approval remain unresolved.
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]] — proposed 1v1 and map-specific test matrix; not executed.
- [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]] — ordered source and service dependencies.

### Source/runtime blockers after documentation implementation

1. MapLoader map whitelist and ObjectiveService map-ID validation still need authorized changes for three new map IDs.
2. Disaster Controller role and input context must not require an embodied hunter character; current ThreatSpawn marker contract needs a deliberate compatibility/migration design.
3. MapManifestCompiler is not implemented and current runtime does not pin MapVersion/catalog revisions.
4. TrustedInteractionAdapter is missing; the current ObjectiveService legacy progress method is not a safe direct remote boundary.
5. Extraction readiness remains distinct from individual Survivor escape; per-UserId escape service and result integration remain incomplete.
6. Current MatchPlace bootstrap is not an end-to-end composition of MatchRuntimeService, MatchService, RoleService, MapLoader and ObjectiveService.
7. No runtime templates, map geometry, approved art/audio assets, or five-map tests were created in this documentation pass.

**Current truth:** Five-map V1 design scope and map specifications are present in the canonical vault. Runtime implementation and verification remain blocked/not performed.


## OD-064 pre-implementation gap — historical baseline, superseded for the lobby floor

At the time of this historical audit, the source enforced an eight-player minimum in LobbyPolicy/LobbyService. The lobby floor has since been changed to two players in the canonical source; the remaining full-path and runtime verification requirements below remain open.

MapVoteService, MatchService, MapLoader and ObjectiveService also have fixed two-map allowlists/initializers. The minimum match floor and five-map portfolio must be implemented through one coherent admission-to-runtime change, not separate isolated constants.

Required exit evidence:
- one Survivor and one correct human controller can create/start a lobby under the approved readiness policy;
- the exact roster survives transfer and destination admission;
- RoleService assigns the intended roles;
- MatchRuntime initializes a controller-appropriate context (embodied hunter versus environment controller);
- the selected map and all gameplay services accept the same immutable map/catalog version;
- every required objective can be completed sequentially by the one Survivor;
- individual escape and result resolution complete correctly.

This is a documented blocker. No source change or runtime proof occurred in this pass.


## Static source revalidation — 27 December 2026

Current main source re-read confirms these exact blockers:
- `LobbyPolicy.lua:7` sets `MIN_PLAYERS = 8`; `LobbyPolicy.lua:157` rejects lower counts; lines 84–85 permit only ForgottenValley/HollowForest.
- `MultiplayerConfig.lua:6–8` sets 8 minimum / 10 preferred / 12 maximum; line 106 validates those exact values.
- `LobbyService.lua:442` delegates StartLobby readiness to LobbyPolicy; lines 424–425 restrict map selection to two map IDs.
- `MatchService.lua:127–128` applies the 8–12 config to roster admission; lines 9–10 allow only two map IDs.
- `MapVoteService.lua:9–10, 85, 114, 121, 128–129` enumerates only ForgottenValley/HollowForest in voting and tie resolution.
- `MapLoader.lua:9–10` accepts only those two maps.
- `ObjectiveService.lua:119` validates only those two map IDs.

This independently confirms the existing OD-064 P0 admission blocker and OD-063 five-map runtime blocker. The full change must be coordinated across LobbyPolicy, MultiplayerConfig, LobbyService, MapVoteService, MatchService, MapLoader, ObjectiveService, role context and MatchPlace composition. The source code is unchanged; this is static review only.


## Runtime source audit reference — 27 December 2026

[[Architecture/Ruined Season Runtime Source Static Audit 2026-12-27]] is the consolidated bounded review of all 21 tracked runtime Lua/Luau modules. It records exact P0 evidence for 1v1 admission, five-map allowlists, incomplete MatchPlace composition, profile lease fencing, MatchBackend record ownership and the outcome/reward/return pipeline. It also distinguishes the implemented ProcessReceipt foundation from the intentionally empty monetization catalog. Static review only; no code or tests changed.


## Owner approval status update — 27 December 2026

The canonical owner register now records **0 Pending / 66 Approved / 0 Rejected**. OD-060 fixes the permanent 12-player match maximum and exactly one Threat Controller plus 1–11 Survivors; preferred matchmaking population remains provisional. OD-061 establishes the Ruined Season Art Direction Bible; OD-062 establishes the split between shared standards and Ruined Season material mapping; OD-063/064 approve five-map scope and the 1+1 minimum; OD-065/066 approve group integrity and 1–24 social lobby capacity. These approvals do not imply runtime verification.


## Final owner approval state — 27 December 2026

The canonical owner register at commit fe043ed289061c72db05f0d3275eed66f3290dfb records **0 Pending / 64 Approved / 0 Rejected**. OD-060 approves the two-player start floor and scale-up; OD-061 establishes the Ruined Season Art Direction Bible; OD-062 establishes the shared/reusable material standard split; OD-063/064 approve five-map scope and 1+1 minimum. Earlier 62/2 statements are historical. These approvals do not establish implementation or verification.


## OD-064 source implementation addendum — 27 December 2026

The canonical source now implements the approved two-player admission floor in:
- `src/server/Services/MultiplayerConfig.lua`: `MinimumPlayers = 2`; validation enforces the approved floor and validates the provisional preferred/maximum values relationally rather than hard-coding 8/10/12.
- `src/server/Services/LobbyPolicy.lua`: `MIN_PLAYERS = 2`, `MIN_CAPACITY = 2`; lobby capacity and start readiness accept the 1+1 minimum.
- Existing consumers `LobbyService`, `MatchBackend`, `MatchService` and `RoleService` consume these shared configuration/policy values; their full end-to-end path has not yet been runtime-verified.

Historical source snapshot only: at that point preferred size 10 and maximum 12 were provisional. Superseded by the latest OD-060 approval: permanent maximum 12, exactly one Threat Controller and 1–11 Survivors; preferred matchmaking population remains provisional.

**Verification boundary:** source and contract text were updated in the vault. No Luau parser, automated tests, Roblox Studio session, live server, teleport/DataStore exercise or human playtest was run. The historical blocker notes above describe the pre-change source state and are superseded for the minimum lobby-admission constants only. Five-map runtime support, MatchPlace composition, profile/result/reward/return integrity and release readiness remain open.


## P0-A repository extraction implementation addendum — 27 December 2026

The canonical source added `MatchRecordRepository.lua`, injected from both place bootstraps. It preserves the existing `AFTERLIFE_MatchTransfers_v1` / `L_<LobbyId>` storage contract and provides same-LobbyId in-process FIFO serialization. MatchBackend delegates reads/writes and no longer calls DataStoreService directly.

Remaining gaps: repository-owned named transition operations, transform relocation, ordered retry, RecordRevision, exact transfer-attempt correlation, LaunchUnknown and partial-arrival recovery, process restart reconciliation, and runtime verification. This is partial P0-A implementation, not release readiness.


## OD-065 — group-integrity matchmaking traceability addendum

| Requirement | Source / contract | Current evidence | Remaining gate |
|---|---|---|---|
| Whole queued groups remain in one match | `MatchmakingAllocator.lua`; MatchmakingAllocator API Contract | Pure planner source present on feature branch; GroupId is allocated atomically in the plan | Atomic reservations, stale revision checks, concurrent conflict handling and queue service integration |
| Existing Forming matches are actively filled | `MatchmakingAllocator.lua` | Oldest eligible groups are considered first; best-fit existing match is selected | Automated deterministic and property tests; queue orchestration |
| New matches pack remaining whole groups | `MatchmakingAllocator.lua` | Deterministic first-fit-decreasing group packing | Automated packing/edge-case tests; server reservation |
| Full group of 12 starts with one Threat | RoleService source + RoleService contract + OD-065 | Current RoleService selects one member from the full roster; permanent owner-approved maximum is 12; exact role composition is 1 Threat + 11 Survivors at full size | Match transfer, RoleService integration, map/controller readiness and MatchPlace startup |
| Multi-party transfer preserves source groups | MatchCoordinator / MatchBackend composite transfer target | Current implementation is single-LobbyId; gap explicitly documented | Versioned durable composite schema, repository ownership, retries, process recovery and migration plan |

**Truth label:** planner source present; integration partial/missing; no test or runtime verification. Do not mark OD-065 end-to-end complete until every gate above is closed.


## OD-065 V2 composite transfer source traceability — 27 December 2026

| Requirement | Source | Current evidence | Remaining gate |
|---|---|---|---|
| Additive durable composite record without changing V1 | `MatchRecordRepository.lua`, `CompositeMatchTransfer.lua` | `M_<MatchId>` methods share the existing store/repository; V1 `L_<LobbyId>` path retained | Automated compatibility and concurrent UpdateAsync tests |
| Composite schema validates disjoint party membership | `CompositeMatchTransfer.lua` | Exact group/member/user mapping, unique roster, revision and attempt state validation authored | Luau parse/type checks and property tests |
| MatchBackend is the only durable facade | `MatchBackend.lua` | V2 prepare/claim/launch-state/arrival/failure/read methods added | Full facade conformance tests and queue integration |
| Source server dispatches only its own group | `MatchBackend.lua:LaunchCompositeGroup` | Validates source job, lobby snapshot, revision, ready membership and connected players; persists claims before teleport | Queue/orchestrator calls, MessagingService outbox, Studio multi-server tests |
| Composite arrivals use exact per-player attempt | `MatchArrivalService.lua`, `MatchBackend.lua` | Destination reads per-player attempt map and validates durable composite record | TeleportInitFailed exact-options correlation tests, actual reserved-server tests |
| Source lobby completion follows composite completion | `MatchCoordinator.lua` target | Not implemented | Composite reconcile watcher and idempotent per-source LobbyService completion |
| Gameplay starts after full roster + profile readiness | `MatchRuntimeService.lua`, MatchPlace bootstrap | Existing MatchRuntimeService exists but is not composed by MatchPlaceBootstrap | Compose RoleService/MatchService/map/controller barriers and verify 1+1 and 12-player case |

**Truth label:** composite persistence/facade/dispatch/arrival source partial; global queue, coordinator lifecycle and MatchPlace runtime remain missing. No parser, automated tests, Studio or live platform validation performed.


## OD-065 local queue source traceability — 27 December 2026

| Requirement | Source | Current evidence | Remaining gate |
|---|---|---|---|
| Explicit party queue opt-in | `LobbyService.QueueLobby`; `WaitingRoomServer.QueueLobby` | Host-only queue action with selected map, all-ready members and at least one connected player | Client UI wiring; automated authorization/readiness tests |
| Solo players can wait without starting alone | `LobbyPolicy.CanQueue` | Queue minimum is one; `CanStart` still requires configured minimum two | Queue allocator and 1+1 integration tests |
| Queue age and membership stable while queued | `LobbyService` | Queued state blocks ordinary membership/settings/readiness changes; departure invalidates snapshot | Durable queue ledger and cross-server stale revision tests |
| Local group reservation is revision-fenced | `LobbyService.LockQueuedGroup` / `ReleaseQueuedGroup` | Expected revision, complete ready snapshot, server StartToken; release preserves queue age | Durable two-phase allocation claim/ack, race tests |
| Composite transfer V2 | Repository, CompositeMatchTransfer, MatchBackend, MatchArrivalService | Source modules authored; exact attempt and source-server checks | Queue worker/outbox, MatchCoordinator composite completion, MatchPlace runtime |

**Truth label:** local queue/reservation API and composite transfer facade are source-present; global distributed matchmaking and runtime verification remain incomplete.


## OD-065 composite coordinator and queue API traceability — 27 December 2026

| Requirement | Source | Current evidence | Remaining gate |
|---|---|---|---|
| Explicit party queue action | LobbyService, WaitingRoomServer, LobbyPolicy | Host-only QueueLobby/UnqueueLobby; one-player queue eligibility; rate-limited strict remotes | Client UI wiring and automated tests |
| Revision-fenced local group reservation | LobbyService | LockQueuedGroup validates exact revision and full ready membership; StartToken remains server-only | Durable cross-server reservation claim/ack and release reconciliation |
| V2 composite durable state | MatchRecordRepository, CompositeMatchTransfer | M_ namespace in existing sole writer; exact group/member/attempt validation | Concurrent DataStore tests and parser/type checks |
| Source-group transfer | MatchBackend | Source JobId/place/snapshot/member validation; per-player attempt claims; TeleportAsync to shared ReservedServerId | Queue/outbox dispatch worker and live multi-server tests |
| Destination composite arrival | MatchArrivalService, MatchBackend | Exact player attempt map, MatchId/GroupId and actual reserved-server validation | Actual teleport/arrival race tests |
| Source lobby completion | MatchCoordinator | Composite reconciliation watcher completes local lobby only on whole-record Completed | Worker restart/recovery and multi-source integration |
| 12-player threat assignment | RoleService + MatchPlace runtime | Existing RoleService selects one threat from final roster | MatchPlace runtime composition; exact 12-player test |

**Truth label:** local queue API and V2 composite persistence/dispatch/admission source are partial; global queue worker/outbox and MatchPlace gameplay composition remain blockers. No runtime verification.


## OD-065 final static source review notes — 27 December 2026

The local queue actions are host-authorized and rate-limited. Internal queued snapshot, group-lock and reservation-release APIs are not exposed through remotes. MatchCoordinator checks the actual source JobId/PlaceId before it changes a source lobby to Transferring. MatchBackend checks the same source identity again, exact lobby token/revision, map and complete ready member snapshot before dispatch. These are source-level guards only; no parser, automated tests or Roblox execution has verified them.


## OD-066 social lobby capacity traceability — 27 December 2026

| Requirement | Source | Current evidence | Remaining gate |
|---|---|---|---|
| Social lobby supports 1–24 players | MultiplayerConfig, LobbyPolicy, LobbyService | Separate LobbyMinimumPlayers/LobbyMaximumPlayers config; capacity validation and settings use 1–24 | Automated create/join/settings tests and UI range validation |
| Match still requires at least 2 | MultiplayerConfig, LobbyPolicy, RoleService | Match MinimumPlayers remains 2; CanStart rejects one-player matches | End-to-end 1+1 MatchPlace test |
| Match maximum is permanent 12 under OD-060 | MultiplayerConfig, LobbyPolicy, MatchBackend | MatchMaximumPlayers=12; CanStart/LockQueuedGroup reject >12 | Permanent 12-player maximum is owner-approved under OD-060 |
| Oversized queued group stays intact | MatchmakingAllocator, LobbyService | Planner defers group > match maximum; LockQueuedGroup rejects >12 without splitting | Durable queue persistence and defer/retry tests for 13–24 groups |

**Truth label:** 1–24 social lobby versus approved 2–12 match bounds and 1–24 social lobby separation are source-present; global queue and runtime verification remain incomplete.


## OD-066 — 1–24 social lobby capacity versus match roster capacity

| Requirement | Source | Current evidence | Remaining gate |
|---|---|---|---|
| Lobby can stage 1–24 members | MultiplayerConfig, LobbyPolicy, LobbyService | Separate LobbyMinimumPlayers=1/LobbyMaximumPlayers=24; create/settings/join validation consumes lobby bounds | Automated create/join/settings and client UI range tests |
| Solo can queue but cannot start alone | LobbyPolicy, LobbyService, WaitingRoomServer | QueueLobby accepts one ready member; CanStart still requires two | End-to-end 1+1 MatchPlace test |
| Match maximum is permanent 12 under OD-060 | MultiplayerConfig, LobbyPolicy, MatchBackend | Match MaximumPlayers=12 is permanent; StartLobby and LockQueuedGroup reject >12 | Permanent 12-player maximum and 1 Threat + 1–11 Survivors composition are approved under OD-060 |
| 13–24 player party is never split | MatchmakingAllocator, LobbyService | Planner defers oversized group intact; local reservation refuses groups above match max | Durable global queue persistence and defer/retry tests |

**Truth label:** OD-066 source separation authored; global queue and runtime verification incomplete.

# Ruined Season — Implementation Traceability and Release Readiness Matrix

**Project:** 001 — Ruined Season  
**Scope:** current vault-canonical source snapshot and its matching contracts/design indexes  
**Review date:** 2026-12-28  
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
| Social lobby and match capacity | `src/server/Services/LobbyPolicy.lua`, `LobbyService.lua`, `MultiplayerConfig.lua` | Partial: canonical main source has a 2-player minimum and one shared 12-player ceiling; it does not yet separate 1–24 social-lobby capacity from 2–12 match capacity | OD-060/065/066 require the fixed 2–12 match roster and separate 1–24 social Waiting Room. Main-source capacity separation and full end-to-end admission remain incomplete; draft PRs are not merged verification evidence. |
| Matchmaking and group integrity | No complete durable queue/allocator/dispatch runtime in canonical main | Partial/design-only | OD-060/065/066/067 require a 12-player target, approximately 30-second fill, valid underfilled start at expiry, whole-group placement, intact 2/3-player Survivor parties and separately gated active backfill. Durable cross-server queue, atomic reservations and dispatch outbox remain open under issue #95. |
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

The final canonical owner register at commit fe043ed289061c72db05f0d3275eed66f3290dfb records **0 Pending / 64 Approved / 0 Rejected**. OD-060 approves a two-player minimum start and scale-up direction; OD-061 establishes the Ruined Season Art Direction Bible; OD-062 establishes the split between shared standards and Ruined Season material mapping; OD-063/064 approve five-map scope and the 1+1 minimum. Earlier 62/2 counts are historical. These approvals do not imply source implementation or verification.


## Final owner approval state — 27 December 2026

The canonical owner register at commit fe043ed289061c72db05f0d3275eed66f3290dfb records **0 Pending / 64 Approved / 0 Rejected**. OD-060 approves the two-player start floor and scale-up; OD-061 establishes the Ruined Season Art Direction Bible; OD-062 establishes the shared/reusable material standard split; OD-063/064 approve five-map scope and 1+1 minimum. Earlier 62/2 statements are historical. These approvals do not establish implementation or verification.


## OD-064 source implementation addendum — 27 December 2026

The canonical source now implements the approved two-player admission floor in:
- `src/server/Services/MultiplayerConfig.lua`: `MinimumPlayers = 2`; validation enforces the approved floor and validates the provisional preferred/maximum values relationally rather than hard-coding 8/10/12.
- `src/server/Services/LobbyPolicy.lua`: `MIN_PLAYERS = 2`, `MIN_CAPACITY = 2`; lobby capacity and start readiness accept the 1+1 minimum.
- Existing consumers `LobbyService`, `MatchBackend`, `MatchService` and `RoleService` consume these shared configuration/policy values; their full end-to-end path has not yet been runtime-verified.

The existing preferred size of 10 and maximum/technical ceiling of 12 are explicitly provisional source values only. They are not approved population requirements. OD-060's final maximum, Survivor/controller ratio, additional human-controller policy and scaling curve remain TBD.

**Verification boundary:** source and contract text were updated in the vault. No Luau parser, automated tests, Roblox Studio session, live server, teleport/DataStore exercise or human playtest was run. The historical blocker notes above describe the pre-change source state and are superseded for the minimum lobby-admission constants only. Five-map runtime support, MatchPlace composition, profile/result/reward/return integrity and release readiness remain open.


## P0-A repository extraction implementation addendum — 27 December 2026

The canonical source added `MatchRecordRepository.lua`, injected from both place bootstraps. It preserves the existing `AFTERLIFE_MatchTransfers_v1` / `L_<LobbyId>` storage contract and provides same-LobbyId in-process FIFO serialization. MatchBackend delegates reads/writes and no longer calls DataStoreService directly.

Remaining gaps: repository-owned named transition operations, transform relocation, ordered retry, RecordRevision, exact transfer-attempt correlation, LaunchUnknown and partial-arrival recovery, process restart reconciliation, and runtime verification. This is partial P0-A implementation, not release readiness.


## OD-067 social lobby architecture addendum — 27 December 2026

Added [[Architecture/Ruined Season OD-067 Five-Map Social Lobby and Matchmaking Architecture]]. This establishes the social hub at 1–24 members separately from the standard match roster at 2–12 (exactly one human Threat Controller and 1–11 Survivors), with a 30-second fill window, immediate launch when a valid 12-player roster is secured, underfilled launch at expiry only for a valid roster, party integrity, and five-map destination/catalog requirements.

**Status:** Architecture handoff created. This is not source implementation or runtime verification. The inspected GitHub source snapshot remains inconsistent with the latest vault source addendum: LobbyPolicy/MultiplayerConfig in the fetched source still showed the historical 8/10/12 values, while the vault matrix records the 2-player start-floor change. Do not patch from a stale assumption. Refresh the exact branch/head and reconcile source ownership before implementation. The current MapVoteService source also has a two-map allowlist and generation-unbound delayed finalization. No client/shared production UI tree was found in the inspected source layout. 

## Lobby design document — 27 December 2026

Created [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Five-Map Social Lobby Design Document]]. It defines the proposed Junction refuge/dispatch theme, central rotunda, three Monster and two Disaster destination bays, party/dispatch UX, 1–24-player crowd design, audiovisual direction, accessibility, greybox/playtest gates and production asset checklist. **Status: design document created; working theme and spatial concept require owner review; no implementation or playtest evidence.**


## Lobby shop and monetization workstream — 27 December 2026

Created canonical design/architecture artifacts:
- [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Experience Design]] — player-facing Outfitter & Exchange shop integrated into The Junction.
- [[Architecture/Ruined Season Shop and Monetization Architecture]] — product/catalog contracts, ownership, purchase lifecycle, receipt integrity, profile fencing, versioning, support and release gates.
- [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Catalog Proposal]] — proposed SKU planning slots for Survivor outfits, five Threat cosmetics, emotes and profile banners; no real product IDs or prices.

GitHub implementation tracker: https://github.com/enginejank-arch/Afterlife/issues/4 — Implement Ruined Season lobby shop, cosmetic catalog and durable purchase ownership.

**Verified source baseline:** current main-branch MonetizationCatalog is intentionally empty. MonetizationService and PlayerDataService primitives exist; profile Currency and OwnedCosmetics/EquippedCosmetics fields exist. This does not establish a completed shop, client inventory, approved catalog, final grant policy or live product configuration. Research/61, Research/65 and Research/72 identify receipt/profile integrity work still required, including durable catalog/grant-version fingerprints and cross-server/profile-session concurrency safeguards.

**V1 recommendation:** deterministic cosmetic commerce only; no premium currency, paid random items, paid power, paid consumables, subscriptions or trading. Real IDs and prices remain unapproved. No source implementation or purchase testing is claimed by these documents.

**Status:** Design = documented proposal; Source = not implemented; Integration = not implemented; Studio purchase verification = not run; Published commerce = not configured.


**Additional platform blocker identified:** current `MonetizationService:HasGamePass` calls `UserOwnsGamePassAsync`. Roblox's current Pass documentation states this may return true during a free trial. Permanent cosmetic grants must use `GetPassOwnershipAsync` and require `Owned == true`; `Active` without `Owned` is temporary access and must not be saved as permanent inventory. The architecture document now records this correction and evaluates `MarketplaceService:OpenShop(player)` as the native purchase/discovery overlay. See https://create.roblox.com/docs/production/monetization/passes and https://create.roblox.com/docs/production/monetization/shop.


## Junction shop — first source implementation increment (27 December 2026)

**Implementation branch:** https://github.com/enginejank-arch/Afterlife/tree/feature/ruined-season-junction-shop-v1  
**Draft pull request:** https://github.com/enginejank-arch/Afterlife/pull/5

Source increment adds:
- `src/server/Services/CosmeticCatalog.lua`: versioned catalog with 18 hidden Draft planning slots; no active SKUs or platform IDs. The single `CommerceEnabled = false` hard gate is in MonetizationCatalog.
- `src/server/Services/ShopService.lua`: server-owned safe snapshots, profile-session gating, strict remote request schema, per-player rate limiting, owned/equipped snapshots, compatibility validation and equip/unequip operations.
- `src/client/ShopController.client.lua`: persistent Shop entry, responsive category browser, owned inventory presentation and native Roblox Shop handoff, disabled until the server confirms active products and commerce is enabled.
- `default.project.json`: maps client source to StarterPlayerScripts.
- `WaitingRoomBootstrap.server.lua`: constructs and starts ShopService under bootstrap ownership.
- `MonetizationService.lua`: separates permanent pass ownership (`GetPassOwnershipAsync().Owned`) from temporary trial access (`Active`); legacy `HasGamePass` now means permanent ownership only.

**Static checks:** updated Rojo JSON parsed successfully; static source inspection confirms the shop remote/profile gate/rate limit/commerce hard gate/native Shop handoff/permanent pass API. GitHub Actions/status lookup returned no push workflow runs or commit checks. No Luau compiler, Studio, automated test, sandbox purchase or live runtime execution was available/performed.

**Current status:**
- Server catalog/snapshot/equip boundary: source implemented, static-reviewed only.
- Client persistent shop panel: source implemented, static-reviewed only.
- Platform Shop handoff: source implemented but disabled by hard gate.
- Live catalog/products/grants/prices: intentionally absent.
- Physical Outfitter & Exchange world model/proximity interaction: not implemented; no lobby environment assets exist in current source tree.
- Item preview models/art: not implemented.
- Receipt tombstone CatalogVersion/GrantDefinitionVersion/payload fingerprint: source implemented in the current branch; runtime/sandbox verification and legacy tombstone reconciliation remain outstanding.
- Profile acquisition-token fencing and per-user ordered mutation queue: not implemented (Research/65 and Research/72 remain governing blockers).
- Purchase sandbox, pass trial start/expiry, runtime/device and published commerce verification: not run.

This is a partial source implementation, not a completed shop or production-ready monetization. Keep PR #5 draft and commerce disabled until P0 receipt/profile integrity and runtime verification are complete.


### Counter interaction adapter follow-up — 27 December 2026

The server `ShopService` now discovers CollectionService-tagged `JunctionShopCounter` BaseParts or Models and binds an Outfitter & Exchange ProximityPrompt. Trigger handling validates player/profile state, character root, server-measured interaction distance and raycast line of sight before firing `ShopOpen` to that player. The client listens for `ShopOpen` and opens the same shop panel used by the persistent navigation button. The actual Junction counter model and tag placement remain outstanding because no lobby environment asset is present in the repository.

Latest source head at this update: https://github.com/enginejank-arch/Afterlife/commit/30d095b54604a12d127b072686397673d61ba002. PR #5 remains draft.


## Five-map runtime foundation — increment 01 (27 December 2026)

| Requirement | Source evidence | Status | Verification |
|---|---|---|---|
| Single V1 map/threat identity registry | `src/server/Services/MapCatalog.lua` in Afterlife PR #6 | Partial source implementation | Static inspection only |
| Five-map threat-role mapping | `RoleService.lua` resolves roles through MapCatalog | Partial source implementation | Static inspection only |
| Five-map lobby map voting | `MapVoteService.lua` validates and tallies all five catalog IDs | Partial source implementation | Static inspection only |
| Five-map MapLoader ID allowlist | `MapLoader.lua` uses MapCatalog for known IDs | Partial source implementation; template/controller contract incomplete | Static inspection only |

**Source branch:** https://github.com/enginejank-arch/Afterlife/tree/feature/ruined-season-five-map-runtime-foundation  
**Draft PR:** https://github.com/enginejank-arch/Afterlife/pull/6  
**Source head:** `818efd2540407264c1ca4db4ba198bafa9c0cd9a`

**Not complete:** physical map assets/templates; Rookery Fairgrounds, Ashglass Foundry and Cinderline Ridge manifests; versioned manifest compiler; Disaster Controller interface without a physical monster spawn; unique threat abilities and server authority; objective world adapters; MatchPlace composition and upstream P0 profile/results/return work; 1v1 gameplay validation; runtime/Studio verification. Existing MapLoader still expects a physical `ThreatSpawn` BasePart for every map, so this increment does not make Disaster maps loadable. All five catalog entries remain `RuntimeReady = false`.

No Luau parser, automated test suite, Roblox Studio session, live server, playtest, publish or deployment was performed. This is an incremental source change under draft review, not a completed map implementation.


### Catalog and pass-entitlement implementation follow-up

The source catalog contains 18 stable internal Draft CosmeticIds aligned to the proposed assortment (3 Survivor outfits, 5 Threat variants, 4 emotes, 6 profile banners). All are `Status = Draft`, have no platform product IDs and are omitted from player snapshots. The single `MonetizationCatalog.CommerceEnabled=false` switch prevents the native Shop handoff.

ShopService now maps a cosmetic to a permanent pass only when the server GamePassCatalog entry names the exact same CosmeticId. It derives ownership through `GetPassOwnershipAsync().Owned`; temporary `Active` trial access is never treated as owned. A profile equip mutation may accept a verified external entitlement only after this server-side check. No live pass or product is configured.


### Latest implementation head — 27 December 2026

The shop branch has advanced to commit https://github.com/enginejank-arch/Afterlife/commit/30d095b54604a12d127b072686397673d61ba002. It contains the shop UI/catalog and purchase-integrity source increments. The catalog now contains 18 Draft-only CosmeticIds (not 18 active products). ShopService validates exact pass-to-CosmeticId mappings, checks permanent pass ownership, and only accepts a verified pass entitlement for equip after server validation. PlayerDataService's optional entitlement flag is internal and only supplied by ShopService after the ownership check. The CommerceEnabled hard gate remains false.

GitHub Actions and commit status lookup for this head returned no runs/checks. No Luau compiler, Studio, sandbox purchase or runtime execution was available. PR #5 remains draft.


### Final source snapshot for this implementation pass — 27 December 2026

Latest branch head: https://github.com/enginejank-arch/Afterlife/commit/30d095b54604a12d127b072686397673d61ba002. The current PR is draft and reports mergeable=true. The client refreshes its owned snapshot after a successful game-pass purchase prompt. The tagged counter prompt enforces server-configured range and line of sight. Static checks confirmed the Rojo client mapping, 18 Draft-only catalog entries, commerce hard gate, server remote/profile/rate-limit controls, compatibility validation, exact pass-to-cosmetic mapping, permanent pass ownership and bootstrap wiring.

No GitHub Actions runs or commit status checks were returned. No Luau compiler, Studio runtime, purchase sandbox or published verification was performed. PR #5 remains draft; no merge or commerce enablement is authorized by this status note.


## Current owner-contract reconciliation — 27 December 2026

This section supersedes earlier statements that the maximum match population, lobby-capacity separation or group rules remain undecided. It records approved requirements separately from current source status.

### Approved requirements

- **OD-060:** standard match capacity is 2–12; exactly one human Threat Controller and 1–11 Survivors. Target 12 over an approximately 30-second fill window; launch a valid full roster immediately; at expiry launch any valid roster of at least 2, including 1v1.
- **OD-065:** queued groups are indivisible across matches; fill compatible Forming matches with whole groups first.
- **OD-066:** social Waiting Rooms are 1–24; match capacity remains 2–12. A one-player lobby is valid but cannot start a match. Groups larger than 12 remain intact and deferred.
- **OD-067:** premade parties of 2 or 3 are intact Survivor groups; the complete party must fit. Active backfill is Survivor-only and requires explicit server-authored BackfillOpen state and exactly one existing Threat Controller.
- **OD-068:** post-match choices are per-player and opt-in; continuation preserves party integrity unless members explicitly consent to leave; new matches use fresh roles and MatchIds.
- **OD-063/064:** V1 remains five dedicated map/threat pairings; each must support the 1v1 floor.

### Canonical main-source findings

Static inspection of the current canonical main source confirms the requirements are not yet fully implemented:

- **Capacity separation:** MultiplayerConfig still exposes a shared 12-player maximum and LobbyPolicy derives both lobby capacity and match capacity from it. The main source does not yet enforce the 1–24 social-lobby envelope separately from the 2–12 match envelope.
- **Matchmaking:** the canonical main source does not yet contain a complete durable cross-server matchmaking queue, atomic group reservation and dispatch-outbox implementation for the approved fill behavior.
- **Group/party behavior:** the approved whole-group, 2/3-player party and continuation requirements are not yet established as a complete durable runtime service path.
- **Five-map catalog:** LobbyPolicy, MapVoteService, MatchService, MapLoader and ObjectiveService still contain two-map allowlists in the reviewed main source. The five map specs/manifests remain design inputs, not proof of runtime readiness.
- **MatchPlace:** the current bootstrap does not compose the complete RoleService, MatchService, MapLoader, ObjectiveService and MatchRuntimeService gameplay lifecycle.
- **Shop:** the canonical main MonetizationCatalog remains empty. MonetizationService and profile ownership primitives exist, but the production shop/client inventory, physical Outfitter environment, real IDs, approved grants and purchase verification are not complete in canonical main.

### Open implementation work

- **Issue #95:** durable cross-server matchmaking queue, atomic group reservations and dispatch outbox. Open; implementation and verification remain incomplete. The issue records partial local source-server pieces on a draft branch (queue/unqueuing, revision-fenced group locks, composite launch and completion watcher), but the durable Q_GLOBAL ledger, atomic cross-server allocation claim, reservation acknowledgement/abort, outbox lease/worker, MessagingService wake-up and restart recovery remain unimplemented. Do not mark #95 complete because contracts or local source scaffolding exist.
- **Issue #96:** composite match admission, RoleService and gameplay runtime composition in MatchPlace. Open; implementation and verification remain incomplete. MatchArrivalService can emit RosterCompleted after authoritative composite arrival, but MatchPlaceBootstrap still does not construct/subscribe MatchRuntimeService, RoleService, MatchService, MapLoader or ObjectiveService. No gameplay start or threat assignment is proven; do not mark #96 complete until the complete runtime composition and 1+1/12-player verification exist.
- **PR #90 / #91 / #93:** draft, unmerged branches for OD-065/066/067/068 and associated source/contract work. They are not merged canonical-main implementation evidence.
- **PR #92 / OD-069:** PR #92 remains draft/unmerged source work, not implementation evidence. OD-069 itself is owner-approved with modification and is in the requirements baseline: unified population-first queue; no player role choice/tickets/preferences; RoleService assigns exactly one Threat Controller and all other participants Survivors. Source implementation and verification remain incomplete until evidenced.
- **Afterlife repository PR #5:** draft shop increment in the derived/external implementation repository. It is not canonical-main source and is not runtime verification evidence.

### Verification boundary

No Luau parse/type check, automated test suite, Roblox Studio run, live multi-server test, purchase sandbox test, deployment, publish or human playtest is claimed by this documentation update. The owner-approved requirement state is 68 approved decisions; source and runtime readiness remain separately tracked.

### Expansion boundary

[[Games/Project 001 - Ruined Season/Design/Extra Threat and Map Expansion Register]] contains four post-V1 concept candidates. None is an approved V1 map, runtime MapId, shop SKU or production dependency. Shared architecture may be prepared for reuse, but expansion-specific content remains feature-gated and separately versioned.


## Purchase-integrity implementation update — 27 December 2026

The current implementation branch now contains source changes for the Research/65 and Research/72 P0 profile/receipt integrity requirements:
- PlayerDataService profile schema v2 and per-acquisition LeaseToken.
- Exact JobId + LeaseToken checks for mutation, renewal and release, with expiry checked inside UpdateAsync.
- Active legacy schema-v1 locks without a token are preserved unchanged and remain occupied until expiry.
- Bounded per-user FIFO queue for all profile DataStore writes; retries and cache publication occur inside queue ownership.
- Shutdown admission control, exact-token release and bounded accepted-work drain.
- Developer-product ProductKey, CatalogVersion, GrantDefinitionVersion and deterministic canonical payload fingerprint, recomputed by both MonetizationService and PlayerDataService.
- Receipt tombstones include ProductId, ProductKey, CatalogVersion, GrantDefinitionVersion, PayloadFingerprint, GrantedAt and AppliedProfileRevision. Replayed PurchaseIds with mismatched metadata or legacy tombstones lacking fingerprints are conflicts, never a second grant.

**Remaining blockers:** no real Creator Hub products/pass IDs or prices; no legacy receipt reconciliation/support process; no RewardTransaction payload fingerprint or durable reward outbox; no approved RewardPolicy; no Luau compiler/Studio/runtime/purchase sandbox verification. Schema-v2 profiles cannot be read by old schema-v1 code, so deployment requires a controlled server drain/rollout barrier and compatible rollback plan. Commerce remains disabled.


### Synchronized implementation branch status — 27 December 2026

Latest source head: https://github.com/enginejank-arch/Afterlife/commit/9f640288d8b893ff70296a8880b66c822585f646. The shop branch is now up to date with main (61 commits ahead, 0 behind); draft PR #5 reports mergeable=true. The shop panel now distinguishes Owned, For Sale and Earnable entries. The profile/receipt source implementation is present, but no Luau compiler, Studio, automated test, purchase sandbox or live transaction has been run. Commerce remains disabled.

Deployment remains gated: schema-v2 profile data cannot be read by schema-v1 code. Drain old servers before publishing and retain a schema-v2-compatible rollback path. Legacy receipt tombstones without fingerprints require explicit support reconciliation; RewardTransaction fingerprints/outbox and approved RewardPolicy remain outstanding.


### Pass purchase refresh and detail preview follow-up — 27 December 2026

ShopController now has an item detail/preview surface. ShopService forwards only approved public preview image asset IDs and alt text; draft/unpublished entries remain hidden. No final preview assets exist in the current catalog.

Pass purchase completion is now observed on the server. ShopService listens to server-side `PromptGamePassPurchaseFinished`, independently checks `GetPassOwnershipAsync().Owned`, and only then sends `ShopRefresh`. The client does not treat prompt completion as proof of ownership. Roblox documents `MarketplaceService:OpenShop` as requiring `PromptExternalPurchase`; the current StarterPlayerScripts LocalScript is outside a sandboxed container. If script sandboxing is enabled later, the capability must be explicitly granted and Studio-verified.

Latest source branch status should be refreshed against PR #5 before release; no runtime verification is claimed.


### Latest shop source head — 27 December 2026

Latest branch head: https://github.com/enginejank-arch/Afterlife/commit/d80d3344b214c071e60790317c44502246df877d. Branch compares 71 commits ahead of main, 0 behind; draft PR #5 reports mergeable=true. The current source includes a client item-detail/preview surface with server-filtered preview metadata, plus server-authoritative pass purchase refresh after `GetPassOwnershipAsync().Owned`. Roblox documents `OpenShop` as requiring `PromptExternalPurchase`; current LocalScript is unsandboxed. No sandbox capability configuration is currently needed, but any future sandboxing change must explicitly grant and verify this capability.

No final preview assets or live products exist. Commerce remains disabled. No runtime, Studio, sandbox-purchase or automated test evidence exists.


## Junction physical shop-area implementation — 27 December 2026

Source branch: https://github.com/enginejank-arch/Afterlife/tree/feature/ruined-season-junction-shop-area-sync (stacked on the store/shop source branch; draft integration PR: https://github.com/enginejank-arch/Afterlife/pull/7 (mergeable)).

- [x] Add a dedicated lobby shop-area service without changing store/catalog ownership.
- [x] Wire the area service into WaitingRoomBootstrap after ShopService starts.
- [x] Preserve an existing authored JunctionShopArea or an existing JunctionShopCounter tag; do not create a duplicate.
- [x] Generate an open-front Outfitter & Exchange greybox only when no area/counter exists.
- [x] Tag the generated OutfitterCounter with JunctionShopCounter so the existing server distance/line-of-sight prompt adapter binds it.
- [x] Support exact placement through a designer-authored JunctionShopAreaAnchor BasePart.
- [ ] Place/adjust the anchor against the final Operations Rotunda greybox and verify circulation with 24 players.
- [ ] Run Luau parse/type checks and Roblox Studio server/client execution.
- [ ] Verify touch, gamepad, keyboard/mouse and shop prompt behavior in Studio.

The generated greybox is source-implemented but not runtime-verified. The current repository does not include the final Junction environment; the default spawn-relative placement is provisional. Store items/catalog/prices/purchases remain owned by the parallel store workstream and were not modified by this change.


## Lobby Shop navigation source increment — 27 December 2026

- [x] Add a first-class Shop navigation action to the LobbyScreen composition prototype.
- [x] Inject the destination through `actions.onShop`; keep shop authority and panel ownership in the existing ShopController.
- [x] Preserve the existing persistent StarterPlayerScripts Shop entry and physical counter-to-same-panel path.
- [ ] Add an active production lobby composition root and wire `actions.onShop` to the existing ShopController panel.
- [ ] Verify one Shop panel instance, touch/gamepad/keyboard navigation, close/back behavior and the physical counter path in Roblox Studio.
- [ ] Validate navigation and physical-counter reachability with the 24-player social-lobby occupancy target.

The source prototype is implemented, but `prototypes/` is excluded from active Rojo mappings and no runtime host currently supplies the callback. Do not mark lobby navigation end-to-end complete. The store/catalog owner boundary is unchanged. No Luau parser, automated tests or Studio runtime verification were performed.


## Junction shop source reconciliation — 27 December 2026

**Status: structural implementation present in a stacked feature branch; not runtime verified and not commercially approved.**

The Obsidian shop experience, monetization architecture, and catalog proposal have been reconciled into [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Codex Handoff Specification]]. The handoff is an implementation contract, not an owner approval of V1 paid commerce. The V1 GDD's question of whether V1 includes a store/paid monetization remains open; the source kill switch must remain off.

Afterlife integration branch: `feature/ruined-season-junction-shop-area-sync`, based directly on `feature/ruined-season-junction-shop-v1`. It contains the shop foundation, physical `JunctionShopAreaService`, shared counter tag contract, and the shop Codex handoff/status documentation. A client source change now hides categories with no published inventory and reselects a visible category after refresh. The physical greybox is fallback-only; authored placement and 24-player circulation still require Studio review.

**Evidence boundary:** source and documentation commits exist; no Luau compiler, approved automated test runner, Roblox Studio session, device test, 24-player crowd test, purchase sandbox, or live transaction has been executed. Draft catalog items remain hidden; product tables remain empty and `CommerceEnabled` remains false. Legacy receipt reconciliation, schema-v1/v2 rollout/rollback, reward outbox/fingerprints, product assets/IDs/grants, and operational support policy remain blockers.


### Shop preview/navigation source update — 27 December 2026

Afterlife branch `feature/ruined-season-junction-shop-area-sync` now exposes the client-local `PlayerGui.AfterlifeShop.OpenShopRequest` event and supports local 3D Model previews plus Survivor-compatible Accessory try-on from `ReplicatedStorage.ShopPreviewAssets`. The prototype LobbyScreen binds to the event as a fallback, while preferring an injected callback. Model/Accessory previews are cloned into a local ViewportFrame/WorldModel, scripts and interactive descendants removed, parts anchored, and clones are not placed in Workspace. Accessory try-on attaches only to a sanitized clone of the local avatar after a matching Attachment check; it never modifies the live avatar or server/profile state.

**Remaining distinction:** the prototype LobbyScreen is still excluded from active Rojo runtime mappings and no production lobby composition root is present. The persistent Shop button and physical counter are the active entry points. No approved preview Model/Accessory assets exist. Full outfit replacement, Threat rig try-on, emote animation preview, production lobby host integration, Studio validation, device testing and 24-player circulation review remain open. Static source changes do not establish runtime proof.


The detailed preview asset packet and QA contract is [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Preview Asset Authoring Guide]]. Current implementation commit for the accessory try-on path: `ae5827c9ab39e1df6075ca12bfd6d9d0bc4d4a71`, with follow-up compatibility and sanitation hardening in later commits on the same branch.


## Production lobby shop-bridge integration audit — 27 December 2026

**Outcome: blocked by the production lobby composition dependency; no replacement lobby state/navigation architecture was created.**

- Rechecked canonical Obsidian main and the current Afterlife shop-area branch. The shop branch's active Rojo tree contains `src/client/ShopController.client.lua`, but no production lobby UI/composition root. Its existing `PlayerGui.AfterlifeShop.OpenShopRequest` BindableEvent remains the correct client-local integration seam; the shop controller remains the sole owner of the shop panel.
- Located Afterlife PR #1 / `feature/client-lobby-ui-v1`, which adds `src/client/AfterlifeClient.client.lua` and maps it through Rojo. It is still a draft PR, not canonical main or part of the shop-area branch. Its current UI source hardcodes a 10-slot lobby creation request and exposes only Forgotten Valley/Hollow Forest vote choices, so it is not reconciled with the approved 1–24 social-lobby and five-map V1 requirements in this vault.
- Do not copy or merge that draft client root into the shop branch as if it were production-ready, and do not create a second router, lobby state store, or replacement screen architecture. Do not change ShopController/catalog/purchase ownership to compensate.
- Once the production lobby client root is reconciled with the canonical lobby/party/map/queue contracts and accepted into the active runtime branch, its existing composition should inject a shop action that fires `PlayerGui.AfterlifeShop.OpenShopRequest`. The action must remain optional and must not alter lobby state, matchmaking, map selection, or server authority.

**Evidence:** Afterlife shop branch `feature/ruined-season-junction-shop-area-sync`; draft PR #1 https://github.com/enginejank-arch/Afterlife/pull/1; lobby architecture issue #3 https://github.com/enginejank-arch/Afterlife/issues/3; existing shop bridge source in `src/client/ShopController.client.lua`. No Luau parser, automated test, Studio session, device test, or runtime verification was performed in this audit.


## Latest lobby composition / shop bridge dependency refresh — 27 December 2026

**Status: still blocked on the production client composition architecture; no production lobby integration is claimed.**

Re-audited the latest shop-compatible implementation stack, Afterlife draft PR #10 (`codex/rs-od065-queue-shop-integration-v3`), rather than relying only on the earlier shop-area branch snapshot:

- PR #10 is stacked on the latest Junction shop-area branch and preserves the existing ShopController and shop-area services. Its active `src/client` tree still has no production lobby state adapter, navigation host, LobbyScreen mount, or client composition root; the LobbyScreen and ScreenRouter remain under `prototypes/` and excluded from active Rojo mappings.
- The server-side lobby and matchmaking work does not create a client navigation architecture. `LobbyService`, `MapVoteService`, and `WaitingRoomServer` remain server-owned and are not substitutes for the missing client composition layer.
- The shop bridge remains ready and unchanged: `PlayerGui.AfterlifeShop.OpenShopRequest` is a client-local BindableEvent owned/listened to by the existing ShopController. The prototype LobbyScreen's `actions.onShop` callback is the intended dependency-injection seam.
- PR #1 remains unsuitable as the production root: it hardcodes a 10-slot lobby creation request and only two map-vote choices, and its monolithic UI/request/state handling is not reconciled with the canonical 1–24 social-lobby, five-map, party-aware navigation and state contracts.

**Next valid implementation dependency:** establish/reconcile the canonical production client state/snapshot adapter and navigation/composition host, then mount the existing LobbyScreen and inject `actions.onShop = function() shopRequest:Fire() end` from that root. Do not introduce another shop panel, duplicate catalog/commerce logic, or a parallel lobby state store/router. Keep the lobby/shop integration gate open until the production root consumes the seam and Roblox Studio/device verification is recorded.

**Evidence:** Afterlife PR #10 https://github.com/enginejank-arch/Afterlife/pull/10; PR #1 https://github.com/enginejank-arch/Afterlife/pull/1; issue #3 https://github.com/enginejank-arch/Afterlife/issues/3; canonical OD-067 architecture and current source branch audit. No Luau parser, automated test, Roblox Studio session, device test, or runtime verification was performed in this refresh.


## Client composition contract re-audit — 27 December 2026

Re-audited the actual source contracts while attempting the production lobby/shop integration:

- `ReplicatedStorage.AfterlifeRemotes.LobbyRequest` is a RemoteFunction and `LobbyNotification` is a RemoteEvent. `WaitingRoomServer` exposes the existing strict action protocol: CreateLobby, JoinLobby, JoinPrivateLobby, LeaveLobby, UpdateLobbySettings, SetReady, GrantPrivateInvite, StartMapVote, CastMapVote, GetMapVote, GetPublicLobbies, GetLobbySnapshot, StartLobby and CancelStart. Responses are sanitized `{Success, Snapshot, Reason}` envelopes; notifications carry revisioned snapshots.
- The authoritative LobbyService snapshot includes Id, HostUserId, Privacy, Capacity, MapId, State, Revision, Members, CreatedAt, UpdatedAt, QueueStatus and QueueQueuedAt. Member snapshots include UserId, JoinOrder, JoinedAt and Ready. The production client must treat these as server-owned and revision-fence incoming notifications.
- The current MapCatalog contains all five stable V1 MapIds, but every entry has `RuntimeReady = false`. A client destination portfolio must distinguish known design identity from runtime availability and must not imply that any map is launchable solely because it is catalogued.
- The existing prototype LobbyScreen is presentation-only and accepts `actions.onShop`, but its current view model only renders a limited lobby summary. The prototype ScreenRouter owns a module-local mounted root but does not acquire state, subscribe to authoritative notifications, or define the missing client navigation/state lifecycle.
- PR #1 remains a draft monolithic LocalScript, not an accepted production architecture. It hardcodes a 10-member lobby creation request and only two map vote choices. PR #10's active Rojo runtime tree still maps only `src/client/ShopController.client.lua`; prototype lobby screens/router remain excluded.

**Implementation outcome:** no production client root, state store, router, or replacement navigation architecture was created in this pass. That is intentional: the milestone explicitly prohibits inventing a replacement for the missing canonical lobby state/navigation architecture. The shop bridge itself is already implemented and unchanged. The missing dependency is an owner-approved production client state/navigation/composition contract that consumes the existing server protocol and five-map catalog with truthful runtime-readiness handling.

**Next authorized implementation sequence:** accept/reconcile the production client state and navigation contract; implement its state adapter against the existing LobbyRequest/LobbyNotification protocol with monotonic revision fencing; mount the existing presentation through the single composition root; inject `actions.onShop` to fire the existing client-local `AfterlifeShop.OpenShopRequest` BindableEvent; then verify the single panel lifecycle, navigation, physical counter path, matchmaking independence, touch/gamepad/keyboard behavior and 24-member lobby occupancy in Roblox Studio.

**Verification boundary:** this is a source/documentation audit only. No Luau parser, automated test, Studio session, device test, 24-player crowd test or runtime integration was performed.

## Production lobby client state/navigation architecture prerequisite — 27 December 2026

**Status: architecture authored and separately tracked; production implementation not yet started.**

The owner authorized authoring the missing production lobby client state/navigation architecture as a separate prerequisite rather than silently embedding a replacement architecture inside the shop bridge milestone.

- Afterlife PR #12 adds `Design/ProductionLobbyClientStateAndNavigationArchitecture.md` on a branch based on the latest shop-compatible OD-065 stack (PR #10 head `439c7fb2f019e30a091d5f4602d55e4c1e8663e6`).
- Afterlife issue #11 tracks review, implementation, tests and Studio verification.
- The proposal defines a single production composition root; a remote gateway for the existing LobbyRequest RemoteFunction and LobbyNotification RemoteEvent; one revision/identity-fenced snapshot store; a controller; one navigation lifecycle; injected screen view models/actions; and a ShopBridge that fires the existing client-local `PlayerGui.AfterlifeShop.OpenShopRequest` BindableEvent.
- ShopController remains the only shop-panel owner. No store/catalog/purchase code was changed.
- The architecture preserves server authority and explicitly prohibits client-authored membership, readiness, map availability, queue timing, roles, match roster or start authorization.
- All five stable map identities remain displayable, but current MapCatalog entries remain `RuntimeReady=false`; the UI must not imply playability.
- PR #10 explicitly records that WaitingRoomServer/client queue actions are not wired. Queue controls therefore remain disabled until the server adapter publishes the accepted action and payload contract.
- The proposal records unresolved vote, party, role, host-migration, disconnect and transfer policies as open dependencies rather than inventing them.

**Current gate:** PR #12 is draft and architecture-only. No production client source modules, Rojo mapping, automated tests, Luau checks, Roblox Studio session, device verification or end-to-end shop navigation have been added or run. Review/accept the architecture, then implement the gateway/store/controller/router/composition root and inject the existing shop bridge. The lobby/shop milestone remains open until implementation and runtime evidence exist.

Evidence:
- Architecture PR: https://github.com/enginejank-arch/Afterlife/pull/12
- Tracking issue: https://github.com/enginejank-arch/Afterlife/issues/11
- Parent OD-065 stack: https://github.com/enginejank-arch/Afterlife/pull/10


## Production lobby client implementation tranche — 27 December 2026

**Status: first production client implementation tranche committed in draft PR #13; runtime verification remains open.**

After the owner authorized implementation of the separately tracked lobby state/navigation prerequisite, the production branch `codex/rs-production-lobby-client-runtime` was created from the architecture PR #12 branch and draft implementation PR #13 was opened.

Implemented in the active `src/client` Rojo mapping:
- `AfterlifeClient.client.lua` composition root.
- `LobbyRemoteGateway` for the deployed `LobbyRequest` RemoteFunction and `LobbyNotification` RemoteEvent.
- `LobbySnapshotStore` with safe snapshot copying, lobby identity fencing, monotonic revision acceptance and subscription lifecycle.
- `LobbyController`, `LobbyNavigationController`, `ScreenRouter` and a production lobby UI.
- `ShopBridge` which fires the existing `PlayerGui.AfterlifeShop.OpenShopRequest` BindableEvent. The existing ShopController remains the only shop-panel owner.
- Initial UI flows: public/private lobby creation, public discovery and join, private join by supplied lobby ID, readiness, leave, explicit snapshot refresh, host private invite grants by online UserId, and display of all five V1 destination identities.
- Queue actions are not fabricated or exposed because WaitingRoomServer does not currently publish them and the sanitized snapshot does not contain queue fields.

Source reconciliation corrected an earlier architecture note: the actual `LobbyService.copySnapshot` payload contains only `Id`, `HostUserId`, `Privacy`, `Capacity`, `MapId`, `State`, `Revision`, `Members`, `CreatedAt`, and `UpdatedAt`. Member rows contain `UserId`, `JoinOrder`, `JoinedAt`, and `Ready`. Internal queue fields are not part of the current client snapshot contract.

A server-side fail-closed gate was added: `LobbyService:StartLobby` checks `MapCatalog.IsRuntimeReady` before locking the lobby, and `WaitingRoomServer` sanitizes/exposes `MapNotRuntimeReady`. All five current V1 MapCatalog entries are still `RuntimeReady=false`.

Test source added and registered in `test.project.json`:
- Eight snapshot-store tests covering initial acceptance, stale/equal revisions, foreign identity rejection, explicit identity change, malformed member rejection, public list sorting and identity-guarded clearing.
- Five-map MapCatalog readiness baseline test.

Static contract audit passed:
- All 14 client-controller actions exactly match the current WaitingRoomServer allowlist.
- Existing ShopController owns/creates the BindableEvent consumed by ShopBridge.
- Production client files are included by the existing `src/client` Rojo mapping.
- No queue action is exposed.
- Map runtime-readiness gate and sanitized rejection reason are both present.

**Open limitations:** the server protocol has no authenticated current-player-lobby lookup, so reconnect restoration is not implemented; queue status/actions are not exposed; map-vote UI and live readiness publication are incomplete; private invite delivery/friend discovery is not invented; and the client StartLobby method remains disabled pending a trusted readiness contract. The new tests have not been run; no Luau analyzer, Roblox Studio session, device/input verification, shop panel runtime check, multi-client test or 24-player crowd test is claimed.

Evidence:
- Architecture PR #12: https://github.com/enginejank-arch/Afterlife/pull/12
- Implementation PR #13: https://github.com/enginejank-arch/Afterlife/pull/13
- Tracking issue #11: https://github.com/enginejank-arch/Afterlife/issues/11
- Parent shop/matchmaking implementation PR #10: https://github.com/enginejank-arch/Afterlife/pull/10


## Lobby client follow-on protocol and map-vote integration — 27 December 2026

The first PR #13 implementation tranche has been extended and the architecture/status documents in the implementation branch now reflect these changes:

- Added authenticated WaitingRoomServer action `GetMyLobby`. It resolves the caller's current lobby from the authenticated Player and returns only that lobby snapshot, or a successful empty result when the caller is not in a lobby. The production client calls it on startup to restore lobby state after reconnect.
- Added rate-limited `GetMapCatalog`, returning only MapId, DisplayName, Pillar, ThreatArchetypeId, ControllerMode and RuntimeReady. Manifest paths and server internals are not exposed.
- Production lobby UI now consumes the server map catalog, supports map-vote start/cast/status refresh when a map is runtime-ready, and only exposes Start Match for a selected map that the server catalog reports ready.
- MapVoteService rejects starting a vote when no V1 map is runtime-ready and rejects votes for non-ready maps.
- LobbyService independently checks MapCatalog.IsRuntimeReady before locking a lobby for StartLobby.
- The controller's supported action set now exactly matches all 16 WaitingRoomServer actions. Both new read actions have MultiplayerConfig rate limits.
- Added a fail-closed map-vote assertion to the MapCatalog readiness self-test.

Latest static audit: all 16 client actions match the server allowlist; the existing ShopController-owned BindableEvent is the bridge target; production files are under the active src/client mapping; no queue action is exposed; map vote/start readiness checks and sanitized error are present.

All five V1 maps remain RuntimeReady=false in the current source baseline. Map voting and match launch are therefore intentionally unavailable until map runtime implementation and readiness are completed. Queue status/actions, party subgroup queueing and dispatch remain separate incomplete OD-065 work. Tests are authored/registered but not executed; no Luau analyzer, Studio session, device/input or crowd verification is claimed.

Updated evidence:
- Implementation PR #13: https://github.com/enginejank-arch/Afterlife/pull/13
- Tracking issue #11: https://github.com/enginejank-arch/Afterlife/issues/11
- Parent OD-065 PR #10: https://github.com/enginejank-arch/Afterlife/pull/10


## Lobby snapshot identity race guard — 27 December 2026

A final source pass identified a leave/rejoin race: a delayed notification from a prior lobby must not be able to repopulate an empty client store after the player has left. `LobbySnapshotStore:Apply` now rejects notifications when there is no established current lobby identity; only an explicit authenticated GetMyLobby/create/join/GetLobbySnapshot response may establish or switch identity. Added a ninth snapshot-store test for this condition.

The implementation PR #13 and implementation status now report nine snapshot-store tests. Tests remain authored/registered but unexecuted in Studio.


## Pre-restore notification reconciliation — 27 December 2026

A second snapshot race guard now covers a notification arriving after the authenticated GetMyLobby request has begun but before its response returns. The store buffers such notifications by lobby ID and revision without making them current. When the authenticated restore response arrives, only a buffered snapshot for that same confirmed lobby can supersede the older response. Pending notifications are cleared on leave/no-lobby/identity change. This prevents both stale lobby resurrection and loss of a newer server revision during startup.

The snapshot-store self-test suite now contains ten cases, including the pre-restore notification race. The implementation PR #13 and status document reflect the count. Runtime tests remain unexecuted.


## Lobby snapshot structural validation hardening — 27 December 2026

The snapshot store now validates structural invariants before caching server data: valid privacy/state/capacity, finite timestamps, integer user/member ordering fields, unique member UserIds, member count within capacity, and host/member consistency (including empty/transfer states). Added an eleventh snapshot-store test rejecting duplicate member identities. This complements revision/identity fencing and the pre-restore notification reconciliation buffer.

PR #13 and its implementation status document now report eleven snapshot-store tests. They remain unexecuted; no Luau analyzer or Roblox Studio verification is claimed.


## Shop bridge client contract test — 27 December 2026

Added `tests/ShopBridgeTest.client.lua` and registered it in `test.project.json`. In an isolated test PlayerGui it creates the exact `AfterlifeShop.OpenShopRequest` BindableEvent contract, invokes ShopBridge, asserts the event fired, and asserts no duplicate AfterlifeShop panel was created. The test is source-authored and registered but not executed. It does not replace runtime verification with the actual ShopController.


## Party-scoped queue admission implementation increment — 28 December 2026

**Project source repository:** `enginejank-arch/Afterlife`  
**Branch:** `codex/rs-party-queue-admission`  
**Commit:** `05ff8c6131237c7cc63e44016f90e2f54e298f1d`  
**Draft stacked PR:** [#15](https://github.com/enginejank-arch/Afterlife/pull/15), based on OD-065/OD-067 integration branch `codex/rs-od065-queue-shop-integration-v3`.

This increment adds a source-server queue-admission boundary on top of the existing PartyService / durable group queue foundation:

- Adds MatchmakingQueueAdmissionService to persist intact party/solo group tickets through MatchmakingQueueRepository.
- Exposes strict, rate-limited WaitingRoomServer actions `QueueGroup` and `UnqueueGroup`.
- Preserves the approved 2–3 member Survivor-party unit; solo tickets remain the only `ControllerOrSurvivor` candidates.
- Preserves the original queue-admission LobbyRevision so unrelated lobby changes do not invalidate durable cancellation.
- Keeps uncertain durable writes pending and avoids unsafe source-state rollback while a group may be reserved.
- Adds eight deterministic service-double tests to `test.project.json`.

**Verification status:** the eight new tests are authored and registered but not executed. The previously reported 23 passing tests use deterministic service doubles and establish contract/source behavior only; they do not establish live Roblox multiplayer operation. No Luau analyzer, Roblox Studio, live DataStore/MessagingService/TeleportService, cross-server queue dispatch, multi-client, or player-count verification is claimed.

**Not completed by this increment:** global queue worker selection/dispatch, cross-lobby match reservation and transfer, production client queue controls, full MatchPlace runtime composition, durable result/reward/return integration, and party-aware requeue. The current MapCatalog readiness gate remains fail-closed; this increment does not mark any map runtime-ready.

**Source synchronization note:** this is a committed project-repository branch and draft PR, not a merge to `main`. The tracked Obsidian Source Code snapshot has not yet been promoted to this branch's source state; the source/authority discrepancy remains recorded separately. Keep committed, merged, runtime-verified and released states distinct.


### Queue invalidation and enqueue-race follow-up — 28 December 2026

The same draft PR #15 now advances to project-repository commit `32033b0b318d4dc09e9501929f74ed13479e33fa`. PartyService publishes explicit party/solo group identity and queue status on invalidation events. MatchmakingQueueAdmissionService tracks admitted tickets, removes durable queue records after unreserved local invalidation, preserves reserved groups for reservation-unlock recovery, and fences the race where invalidation occurs while a durable enqueue is yielding. The admission test suite now contains eleven authored/registered deterministic cases, including invalidation cleanup and the enqueue/invalidation race. These tests remain unexecuted; the 23 earlier passing deterministic tests remain contract/source checks only, not live Roblox evidence.


## MatchPlace fail-closed readiness increment — 28 December 2026

**Project source branch:** `enginejank-arch/Afterlife` / `codex/rs-matchplace-runtime-composition`  
**Current commit:** `43bd6df364fbd3cd6c415cf5f6babaa3ac1a53a8`  
**Draft stacked PR:** [#17](https://github.com/enginejank-arch/Afterlife/pull/17), based on party queue admission PR #15.

This increment adds a structural MatchPlace readiness gate requiring the declared gameplay, persistence, policy, result, reward, return and shutdown modules, plus at least one runtime-ready map. It reports missing module names and every map not yet runtime-ready. MatchBackend refuses new transfer preparation for an unready map; MatchArrivalService keeps a player unadmitted before recording arrival when the durable match record references an unready map; MapLoader refuses to access templates for an unready map. MatchPlaceBootstrap now blocks startup before creating its runtime lock or starting arrival/profile/monetization services when the gate fails.

**Current observed gate:** the MapCatalog has no runtime-ready maps. Required modules still absent include MatchRecordRepository integration, inventory/resource/crafting/shelter/threat/combat/survivor-state systems, approved Reward/Disconnect/SurvivorVictory policies, MatchResultsRepository/MatchResultsService, return transport/arrival/coordinator and ShutdownCoordinator. The gate intentionally blocks startup; this is not a claim that runtime composition is complete.

Seven deterministic tests for gate reporting and map-load readiness are authored and registered but not executed. The 23 previously reported passing deterministic tests remain source/contract evidence only, not live Roblox multiplayer evidence. No Studio, live DataStore, MessagingService, TeleportService or multiplayer verification is claimed.

The next implementation work remains full MatchPlace service construction and event wiring, then immutable result/reward/return aggregate and party-aware requeue. Exact store/key/schema, policy versions, destination/fallback, retry/grace and retention choices remain explicit owner gates; no defaults were invented.


## Durable result aggregate repository increment — 28 December 2026

**Project source branch:** `enginejank-arch/Afterlife/codex/rs-durable-results-repository`  
**Current commit:** `8e5ce5b989b6c37592c9b5bd12c25dc7c8fd2e9c`  
**Draft stacked PR:** [#18](https://github.com/enginejank-arch/Afterlife/pull/18), based on MatchPlace readiness PR #17.

Adds MatchResultsRepository as the single per-MatchId aggregate writer: immutable Result + RewardPlan, GrantDeliveryLedger, per-player ReturnLedger and monotonic RecordRevision. It provides idempotent finalization, per-MatchId FIFO serialization, grant claim/apply/conflict, return-obligation creation/claim/arrival/failure, schema checks and ledger reconciliation.

No storage or policy defaults are invented. The constructor requires injected Store, KeyBuilder, SchemaVersion, ClaimLeaseSeconds and pure/non-yielding ReturnFailurePolicy. The MatchPlace gate now also requires MatchResultsStoreProvider and ReturnFailurePolicy.

Twenty-one deterministic service-double tests are authored/registered but not executed. The 23 earlier passing tests remain contract/source checks only. No live DataStore, Studio, MessagingService, TeleportService or multiplayer verification is claimed.

**Integration remains incomplete:** MatchResultsRepository is not yet wired to MatchService, MatchPlaceBootstrap, MatchResultsService, RewardService or ReturnToHubCoordinator. RewardPolicy, MatchResultsService, StoreProvider, ReturnFailurePolicy, return transport/arrival, ShutdownCoordinator and several gameplay services remain required. The MatchPlace gate remains closed; no runtime-ready maps are currently registered. Exact schema/key, reward policy, destination/fallback, retry/grace and retention remain owner gates.


## Stacked implementation verification snapshot — 28 December 2026

The current source work is split into three clean, open draft PRs:

- PR #15 — party-scoped queue admission, based on `codex/rs-od065-queue-shop-integration-v3`.
- PR #17 — MatchPlace fail-closed readiness and map gating, based on PR #15.
- PR #18 — MatchResultsRepository aggregate, based on PR #17.

GitHub reports all three PRs as mergeable/clean; none is merged to `main`. The combined branch currently registers 55 test cases across six server test scripts. The incremental PRs add 39 cases (11 queue-admission, 7 MatchPlace/map-readiness, 21 result-repository); these new cases have not been executed. The owner's 23 previously passing tests are deterministic service-double contract/source evidence only, not live Roblox multiplayer evidence. No live Studio/DataStore/MessagingService/TeleportService or multiplayer verification is claimed.


## Durable result, reward and per-player return integration increment — 28 December 2026

**Project source branch:** `enginejank-arch/Afterlife/codex/rs-results-reward-integration`  
**Current commit:** `222ffc08d7b62d95f4261060444c96dad5b7388a`  
**Draft stacked PR:** [#19](https://github.com/enginejank-arch/Afterlife/pull/19), based on durable result repository PR #18.

This increment adds MatchResultsService with injected result builder/validator, RewardPolicy and stable operation identity; MatchService now commits Result + complete RewardPlan through MatchResultsRepository before entering Results. RewardService now claims durable GrantDeliveryLedger obligations and applies grants only through PlayerDataService under an active player profile lease. PlayerDataService persists GrantId + payload fingerprint atomically with the profile delta, making profile-side replay idempotent.

ReturnToHubCoordinator now creates/claims per-player return obligations, resolves destinations only through an injected versioned DestinationPolicy, delegates launch/reconciliation to an injected transfer backend, and accepts destination-confirmed arrival context through a verified-arrival handoff. It does not call TeleportService directly. MatchService enters Returning only after return obligations are durable and does not close/clean up the match until every result participant has a verified return. Unapproved destinations and ambiguous launch outcomes fail closed; no silent public fallback or party merge is implemented.

Fourteen new deterministic service-double cases are authored and registered across two test scripts. They are not executed. The 23 previously passing deterministic tests remain contract/source behavior evidence only, not live Roblox multiplayer evidence.

**Remaining hard gates:** MatchPlaceBootstrap still does not construct/wire the result, reward and return runtime. ResultBuilder, ResultValidator, RewardPolicy, result/operation versions and result retry scheduler are required injected dependencies. MatchResultsRepository StoreProvider, DataStore name/scope/key/schema, claim lease and ReturnFailurePolicy remain unresolved injected configuration. ReturnTransferBackend and ReturnArrivalService implementations are absent. Destination policy version, original-lobby/private-party continuity, fallback destination, retry/grace and retention remain owner gates. MapCatalog still has zero runtime-ready maps; gameplay systems and policies remain incomplete. The MatchPlace readiness gate must continue to block startup.

No Luau analyzer, Roblox Studio, live DataStore, TeleportService, MessagingService, live multiplayer or end-to-end verification is claimed. The Obsidian Source Code snapshot is not synchronized to this project branch; the existing cross-repository source-authority discrepancy remains documented and unresolved.


## Follow-on return-arrival and retry hardening — 28 December 2026

The same draft PR #19 branch now advances to `enginejank-arch/Afterlife/codex/rs-results-reward-integration`, commit `23954c45179ba1c06a61154fe74ec060ca1e8b95`. GitHub reports PR #19 open, draft and mergeable; it is stacked on PR #18 and is not merged.

The increment now also includes LobbyPlace-side ReturnArrivalService. It validates MatchPlace source PlaceId/GameId, MatchId/ResultId/ReturnId/UserId/ReturnAttemptId, destination policy version and approved destination; it requires an injected idempotent continuity restoration policy before writing verified arrival to MatchResultsRepository. Continuity and arrival-write retries use an injected scheduler. MatchService waits for the coordinator's ReturnReady signal before entering Returning when return-obligation creation is uncertain. Result-finalization retries are also injected; deterministic Invalid/Conflict outcomes are blocked rather than blindly retried.

The branch now registers 75 deterministic service-double cases across nine server test scripts. Twenty new cases are authored in this result/reward/return increment; none has been executed. The 23 previously reported passing deterministic tests remain contract/source checks only, not live Roblox multiplayer evidence. The repository has no GitHub Actions workflow in this branch, and no Luau analyzer, Studio, live DataStore, TeleportService, MessagingService or multiplayer verification is claimed.

Remaining gates are unchanged: neither place bootstrap constructs the full runtime; ReturnTransferBackend and complete cross-place wiring are absent; ResultBuilder/Validator/RewardPolicy and storage/retry configuration remain injected; private-party continuity, fallback, retry/grace and retention remain owner decisions; five maps remain not runtime-ready. The MatchPlace readiness gate must remain closed.


## Follow-on per-player return hardening — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` advanced to commit `ef1883f2265443d22afb595bcec3e4907a566c11`; draft stacked PR [#19](https://github.com/enginejank-arch/Afterlife/pull/19) is open and GitHub reports it clean/mergeable against PR #18.

ReturnToHubCoordinator now requires a deterministic, versioned destination policy, independently tracks retryable participants, and does not let one blocked destination suppress another participant's progress. Uncertain failure writes are reconciled before retry. ReturnArrivalService requires an idempotent continuity-restoration policy and an injected retry scheduler; pending continuity and arrival-ledger writes are retried without marking return complete prematurely. MatchService waits for durable return obligations and all verified arrivals before cleanup.

The branch now registers 76 deterministic service-double cases across nine server test scripts; 21 cases were added in this tranche. None of these new cases has been executed. The 23 previously reported passing tests remain deterministic contract/source checks only, not live Roblox multiplayer evidence. No Luau analyzer, Roblox Studio, live DataStore, TeleportService, MessagingService or multiplayer validation is claimed.

No bootstrap wiring, ReturnTransferBackend, complete cross-place event path, ResultBuilder/Validator/RewardPolicy, storage provider or map readiness has been added. Owner decisions for destination continuity/fallback/retry/grace/retention remain gates; all five maps remain not runtime-ready. Do not merge or treat MatchPlace as production-ready on this evidence alone.


## Follow-on readiness gate hardening — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` advanced to commit `c6c3fcfe6c902cc68ae4fc4c8e6e99a8c07c9ebd`; draft stacked PR [#19](https://github.com/enginejank-arch/Afterlife/pull/19) remains open against PR #18.

MatchPlaceReadinessGate now explicitly requires ResultBuilder, ResultValidator, ResultRetryScheduler, RewardRetryScheduler, ReturnDestinationPolicy, ReturnContinuityPolicy and ReturnRetryScheduler in addition to the existing result/reward/return repository and transport modules. This makes unresolved policy/config dependencies visible as exact startup blockers rather than allowing partial composition to pass.

The current branch registers 77 deterministic service-double cases across nine test scripts. Twenty-two cases are newly authored in the result/reward/return/readiness increment; they are not executed. The 23 previously reported passing tests remain deterministic service-double contract/source evidence only, not live Roblox multiplayer evidence.

The MatchPlace and WaitingRoom bootstraps still do not construct the complete cross-place result/reward/return runtime. ReturnTransferBackend, result builder/validator/policy, store provider and retry/policy implementations remain absent. All five maps remain not runtime-ready. Keep MatchPlace fail-closed; do not represent this branch as production-ready.


## Source/test fixture reconciliation — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` now verifies at commit `be5e4ccbd9eeabc8089ae8346e67793c44cd9aac`; draft PR #19 head tracks this commit. The destination arrival test double now explicitly satisfies the service's idempotent continuity-policy requirement. The return coordinator test double explicitly declares its destination policy deterministic, matching the fail-closed constructor contract.

The branch still registers 77 deterministic service-double cases across nine scripts. Twenty-two cases in this tranche are authored/registered but not executed. No runtime or live Roblox verification is implied.


## Party-aware requeue source increment — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` now includes `RequeueCoordinator.lua` and an optional WaitingRoomServer `RequeueMatch` action. Current source head at this increment: `6185f5aac60101ca967b03d31b2ab85498b5ded3`; draft stacked PR [#19](https://github.com/enginejank-arch/Afterlife/pull/19).

The coordinator accepts an explicit post-return requeue request only when the caller belongs to the immutable result, every current party member is also in that result and has a Completed ReturnLedger entry, the caller is the current party leader, and an injected deterministic PartyContinuityPolicy validates the original party identity. It delegates the actual durable ticket to QueueAdmissionService/PartyService; duplicate requests replay the same queue ticket. It does not create invites, merge parties, split parties, automatically requeue, or choose a fallback destination.

The WaitingRoomServer action is optional and uses the existing QueueGroup rate-limit policy. WaitingRoomBootstrap does not yet construct/inject RequeueCoordinator, so the action currently fails closed with RequeueUnavailable. There is no production client requeue control. The new RequeueCoordinator test suite has eight deterministic service-double cases, authored/registered but not executed.

The source branch now registers 85 deterministic cases across ten server test scripts. Thirty cases are newly authored in the result/reward/return/requeue/readiness tranche and remain unexecuted. The 23 previously reported passing tests remain deterministic service-double contract/source evidence only, not live Roblox multiplayer evidence.

PartyContinuityPolicy, MatchResultsRepository StoreProvider/schema/key/lease, ReturnTransferBackend, ReturnArrivalService bootstrap wiring, ResultBuilder/Validator/RewardPolicy, destination/fallback/retry/grace/retention and map runtime readiness remain explicit gates. All five maps remain not runtime-ready. No live Roblox or cross-server party continuity verification is claimed.


## Requeue action source checkpoint — 28 December 2026

The current project source branch head is `697c0fadc99aaa58eaadc7aa050e5cb7668d76f3` on `codex/rs-results-reward-integration`; draft stacked PR #19 is open, clean/mergeable against PR #18. WaitingRoomServer now exposes the optional RequeueMatch request with MatchId/ResultId validation and reuses the existing QueueGroup rate-limit policy. Safe validation reasons are preserved for client responses.

The requeue coordinator and eight deterministic service-double cases are committed and registered, but WaitingRoomBootstrap does not inject the coordinator. RequeueMatch therefore remains fail-closed as RequeueUnavailable until the MatchResultsRepository store provider and deterministic PartyContinuityPolicy are supplied. There is no client requeue control. The durable queue ticket remains owned by the existing queue admission repository; no separate requeue ledger is invented.

Current source branch: 85 registered deterministic service-double cases across ten server test scripts. Thirty newly authored cases in the result/reward/return/requeue/readiness increment remain unexecuted. The 23 previously reported passing tests remain contract/source evidence only, not live Roblox multiplayer evidence.


## Return transport contract implementation checkpoint — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` now includes ReturnTransferBackend following the existing vault contract API (`Start`, `LaunchReturn`, `GetAttemptStatus`, `OnTeleportInitFailed`, `Destroy`). Current source commit: `bbc1c5c53691f61a0623a994919118ac8c2f4275`; draft stacked PR #19 remains open on top of PR #18.

The adapter validates destination PlaceId against an explicit Config allowlist, requires injected TeleportOptions construction and failure classification, includes only non-secret attempt correlation in TeleportData, and correlates TeleportInitFailed to the exact options/attempt. It does not mutate ReturnLedger or access DataStore. ReturnToHubCoordinator records classified failures through MatchResultsRepository. Unknown or process-restart-missing attempt state remains unresolved and is not relaunched blindly.

Seven ReturnTransferBackend deterministic service-double cases are authored/registered but not executed. The current source branch registers 93 cases across eleven server test scripts. The 23 previously reported passing tests remain deterministic contract/source evidence only, not live Roblox multiplayer evidence.

The adapter is not wired into MatchPlaceBootstrap; its approved Config, TeleportOptions factory, failure classifier, ReturnFailurePolicy, StoreProvider, destination policy and retry/grace decisions remain gates. ReturnArrivalService is not wired into WaitingRoomBootstrap. No live TeleportService or cross-place return validation is claimed.


## Return transport API alignment and verification checkpoint — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` advanced to commit `f9544c6df6ce63194550c3d533870239d0f76d62`; draft stacked PR #19 is open and GitHub reports it clean/mergeable against PR #18.

ReturnTransferBackend now follows the vault contract surface: `Start`, `LaunchReturn(player, returnSnapshot, attemptIdentity)`, `GetAttemptStatus(returnId, returnAttemptId)`, `OnTeleportInitFailed` and `Destroy`. It requires an approved Config with LobbyPlaceId/destination allowlist, injected TeleportOptions construction and sanitized failure classification, plus Clock/Logger/HttpService. It validates the destination allowlist, keeps secret access credentials out of TeleportData, and correlates TeleportInitFailed to the exact TeleportOptions and attempt tuple. ReturnToHubCoordinator now consumes GetAttemptStatus and writes only classified failure outcomes through MatchResultsRepository. Unknown or process-restart-missing attempt state remains unresolved; it is never treated as safe to relaunch.

The branch now registers 94 deterministic service-double cases across eleven server test scripts; 39 cases were authored in this results/reward/return/requeue/readiness increment and have not been executed. The 23 previously reported passing tests remain deterministic contract/source evidence only, not live Roblox multiplayer evidence. No live DataStore, TeleportService, Roblox Studio, cross-place or multiplayer validation is claimed.

The adapter is not composed by MatchPlaceBootstrap. Its approved Config/factory/classifier, ReturnFailurePolicy, StoreProvider/schema/key/lease, destination/continuity/retry policy and LobbyPlace arrival/bootstrap wiring remain gates. RequeueCoordinator is not injected into WaitingRoomServer, so RequeueMatch remains unavailable. All five maps remain not runtime-ready.


## OD-069 existing-Forming-match implementation increment — 27 December 2026

**Draft source PR:** [Afterlife #56](https://github.com/enginejank-arch/Afterlife/pull/56), based on queue-admission PR #15 and durable queue PR #10.

Implemented:
- MatchmakingPolicy.SelectExistingFormingMatch prioritizes compatible existing Forming reservations before new-roster creation, uses queue age/stable tie-breaks, and rejects player role-choice fields.
- MatchmakingQueueRepository adds one-player-capable initial reservation, OpenFormingReservation, atomic AppendReservationGroups, stable queue generation, worker lease re-fencing and deadline-aware commit.
- MatchmakingQueueMessagingAdapter and MatchmakingQueueWorker are composed in WaitingRoomBootstrap. The worker polls the durable queue ledger, holds a fenced single-writer lease, publishes source-JobId lock/unlock messages and advances whole-group Forming reservations through the full-12 / 30-second gate.
- Full 12-player commit is immediate; valid 2–11 player commit is blocked until the original 30-second deadline. Whole parties remain intact and the final Threat-candidate slot is protected.

Authored/registered tests: 58 across seven test scripts — 13 policy, 10 queue-repository, 6 messaging-adapter, 3 worker, 7 MatchRecordRepository, 8 MatchBackend transfer-attempt and 11 admission cases. **Not executed** in Roblox Studio or a Luau runtime.

Still blocked:
- Queue worker currently commits source-group reservations and persists dispatch outbox items, but does not consume dispatches or create composite MatchId records.
- MatchRecordRepository Phase A is extracted/injected in both place bootstraps; MatchBackend no longer writes DataStore directly. Phase A tests are authored but not executed.
- MatchBackend transfer-attempt IDs, TeleportInitFailed options correlation, LaunchUnknown fail-closed state and individual retries are authored, but not runtime verified.
- Composite MatchId record storage and MatchBackend V2 subset-roster transfer remain deferred under OD-003 until Phase A is verified stable.
- Production client queue controls and MatchPlace runtime composition are incomplete.
- All five V1 map entries remain RuntimeReady=false.
- No live DataStore, MessagingService, TeleportService, multi-server, published test-universe or human playtest evidence exists.

The worker is composed but must not be treated as operational matchmaking: actual PlaceIds remain zero sentinels, all five maps remain RuntimeReady=false, dispatch outboxes are not consumed, and the composite transfer / MatchPlace readiness / verification gates are incomplete. Research and official platform cross-references: [[Research/101 - OD-069 Existing Forming Match Fill Roblox Cross-Reference]].


**Cross-branch authority warning:** source PR #32 claims OD-070 party-member Threat eligibility, but OD-070 is absent from the canonical owner-decision register and conflicts with OD-067's Survivor-only premade-party rule. This implementation branch follows canonical OD-067 until the Project Owner records/resolves OD-070. OD-069's prohibition on player role choice is independent and remains binding.


## Live GitHub reconciliation — 2026-12-28 (Agent 1)

**Authority and evidence note:** This addendum records the current GitHub implementation review. It does not silently promote any open PR to merged or any authored test to executed evidence. GitHub remains the executable implementation authority; this vault remains the design/decision authority.

### MatchPlace five-map gate update

- Agent 1 opened draft PR [#68 — enforce exact canonical five-map catalog](https://github.com/enginejank-arch/Afterlife/pull/68), stacked on PR #59. PR #68 is open and unmerged.
- The change adds an explicit canonical MapId set: `AshglassFoundry`, `CinderlineRidge`, `ForgottenValley`, `HollowForest`, and `RookeryFairgrounds`.
- MatchPlace readiness now reports missing canonical IDs and unexpected/duplicate catalog IDs and blocks when the catalog is not exactly the five-map V1 set.
- Two regression cases were added to `MatchPlaceReadinessGateTest`; the suite now contains eight authored cases. The existing `test.project.json` mapping was checked and remains registered.
- Verification level: source review and test registration only. The eight cases have **not** been executed. No Roblox Studio, reserved-server, multiplayer, DataStore, MessagingService, TeleportService or human-playtest verification is claimed.

### Unchanged release blockers

- The MatchPlace bootstrap still requires a complete, source-verified service composition root and ordered startup wiring. PR #68 is a narrow map-catalog gate improvement, not completion of that composition.
- All five maps remain non-production-ready until Agent 3's physical content, approved version bundles, exact markers, runtime map validation and required external assets are complete.
- Production PlaceIds remain external configuration and must not be fabricated.
- Open PRs remain proposals until merged and their integrated checks/evidence are verified. Draft/mergeable status is not production verification.

### Agent 1 next integration sequence

1. Reconcile the PR #59 MatchPlace composition stack against the live main branch and current PR head/base SHAs; do not assume unrelated branches share a common base.
2. Resolve exact constructor signatures and adapter ownership for MatchService, MatchRuntimeService, RoleService, map loading, results/rewards/return and shutdown.
3. Construct the MatchPlace graph before starting arrival event producers; wire MatchRuntimeService to RosterCompleted and ProfileLoaded before MatchArrivalService starts.
4. Keep the map-version bundle, roster revision and transfer identity pinned through arrival and map loading.
5. Add executable integration tests and record Studio/multiplayer evidence separately.

**Current status:** MatchPlace composition remains **Critical partial**. PR #68 tightens one readiness boundary; it does not close P0-D or authorize G9 human playtesting.


## Agent 1 integration update — 2026-12-28 (second live reconciliation)

### New implementation PR

- Draft PR [#69 — assemble per-match gameplay runtime graph](https://github.com/enginejank-arch/Afterlife/pull/69) is open, unmerged and based on PR #67's MatchPlace lifecycle head.
- PR #69 selectively imports Agent 2's Threat ability runtime/config/target/movement modules and PR #59's GameplayCatalog, MapResourceDefinitionCompiler and ResourceService work. It does not replace the Agent 2/3/4 ownership boundaries.
- Added `GameplayRuntimeFactory`: validates durable match/roster/map identity, rechecks the authoritative MatchService snapshot, compiles approved gameplay definitions, constructs SurvivorState/Combat/Inventory/Resource/Crafting/Shelter/Threat/interaction services in order, checks service readiness and unwinds in reverse order.
- MatchPlace readiness now requires the exact canonical five-map set, all five maps runtime-ready, and the additional runtime factory/Threat/catalog/compiler modules.
- Added exact ProtectedVolumes stable-ID validation to MapLoader. Resource definitions compile against the immutable ServerStorage template; runtime services initialize against the active map clone.
- Added a source conflict register at `Design/Agent1RuntimeIntegrationConflictRegister.md` in PR #69.

### Critical source/contract blockers

- The current MatchBackend/GetMatchRecord source still returns MapId and roster but does not durably carry MapVersion, MapVersionBundle or RosterRevision. TeleportData still carries MatchId/LobbyId only. The factory requires those durable fields and rejects incomplete records; it does not reconstruct a version bundle from the current catalog.
- The current MatchBackend and MatchRecordRepository API contracts are proposed/implementation-pending. The P0-A reconciliation says the exact new transfer schema/API tuple remains pending owner approval and Phase A must preserve the existing store/key/schema. No new transfer schema, StartAttemptId/TransferId migration or PlayerTransferAttemptId implementation is claimed here.
- Agent 3 must confirm and author exact ProtectedVolumes IDs for the maps, and provide the stable interaction-marker-to-active-instance mapping. MapManifestCompiler does not currently emit manifest.Interactions; the factory therefore requires an explicit ResolveInteractionManifest binding.
- Agent 2's MatchOutcomeCoordinator is present but is not yet the canonical MatchService outcome path; Agent 2 must finish that lifecycle integration.
- The MatchPlace bootstrap still does not construct the core MatchService/results/reward/return/publisher graph or wire GameplayRuntimeFactory into GameplayRuntimeService. PR #69 is a per-match factory integration tranche, not completion of the bootstrap.
- GameplayCatalog and ThreatAbilityCatalog remain design-only/unapproved; no production item, recipe, buildable, ability or balance defaults have been invented.

### Verification and release status

- `test.project.json` contains 50 registered suites; every mapped test file exists.
- Source and project mapping were inspected. The tests have not been executed; no Luau/TestEZ runner or GitHub Actions workflow was available on the inspected branch.
- No Roblox Studio, reserved-server, multiplayer, DataStore, MessagingService, TeleportService, deployment or human-playtest verification is claimed.
- PR #68 is a separate draft five-map readiness-gate change stacked on PR #59. PR #69 is a separate draft runtime-factory integration stacked on PR #67. Both remain unmerged.

**Status remains Critical partial.** The factory is fail-closed against the current incomplete transfer record and unapproved runtime configuration. It must not be described as a complete, constructible production runtime until the transfer tuple is approved/implemented, the core bootstrap graph is wired, the map/interaction interfaces are complete, and executable/runtime verification is obtained.


### Additional P0 composition conflict — results and return interfaces

A fresh constructor audit of the live PR #67 integration stack found that the return graph is not currently constructible even when its modules exist:

- `ReturnToHubCoordinator.new` requires `TransferBackend.ReconcileReturnAttempt`, but the current `ReturnTransferBackend` does not expose that method.
- `ReturnArrivalService.new` requires `DestinationPolicy.ValidateArrival`, but the current `ReturnDestinationPolicy` exposes `ResolveDestination` and no arrival validator.
- `ReturnArrivalService` invokes the retry callback with a per-player user ID and return-attempt identity, while `ReturnRetryScheduler.GetCallback` exposes a match-scoped matchId/numeric-attempt callback signature.
- MatchService depends on ReturnToHubCoordinator, so these mismatches block the complete MatchService and MatchPlace composition graph.

Agent 1 has recorded this as C8 in PR #69's conflict register. The reconciliation must preserve one durable return attempt identity, bounded retries and idempotent completion; no new return schema or PlaceId policy is being invented. The core bootstrap remains blocked until the existing owner contracts are reconciled.


### Owner-decision integrity check — PR #32 OD-070 claim

PR #32's description calls its PartyGroups/member-generation implementation an owner-approved OD-070 contract. A fresh search of the canonical Obsidian decision register found approved decisions through OD-069 and no approved OD-070 entry. The PR claim is therefore not accepted as design authority. Agent 1 posted a clarification request on PR #32 and recorded this as C9 in PR #69's conflict register. Until the exact approved vault decision path/commit is supplied or the PR claim is corrected, party continuity remains governed by OD-065, OD-067 and OD-068; no OD-070 behavior or additional MatchRecord schema is treated as approved.


### OD-069 queue and Phase A transfer integration update

Agent 1's PR #69 branch now selectively integrates PR #56's OD-069 `MatchmakingPolicy.SelectExistingFormingMatch`, `MatchmakingQueueRepository.OpenFormingReservation/AppendReservationGroups`, durable queue worker and MessagingService adapter, plus their tests. The policy enforces whole-party fit, SurvivorOnly for premade groups and ControllerOrSurvivor for solo groups. The queue worker writes a durable dispatch outbox but does not consume it; it is not started in WaitingRoomBootstrap because the current MatchCoordinator is lobby-scoped and the Phase B composite MatchId/transfer schema is not approved.

The same branch integrates Phase A MatchRecordRepository injection into both WaitingRoomBootstrap and MatchPlaceBootstrap and per-player LaunchAttemptId tracking/retry from PR #56. MatchArrivalService now requires LaunchAttemptId and MatchBackend.RecordArrival checks it against the durable per-player attempt map, rejecting stale arrivals. Duplicate arrivals using the current attempt remain idempotent. The durable record still does not contain MapVersion, MapVersionBundle or RosterRevision; the factory therefore fails closed until the exact Phase B tuple is approved and implemented.

### OD-067 role invariant follow-up

A source audit found ResultValidator still contains an explicit rule/comment permitting a party group to contain the Threat Controller. This conflicts with OD-067 and is not supported by the vault (no OD-070 exists). Agent 1 updated PartyContinuityPolicy to version `RS_PARTY_CONTINUITY_V2`, requiring every member of an intact premade party to have Role == Survivor before party requeue; solo requeue remains independent. Agent 1 posted a coordination request on PR #66 for Agent 2 to align ResultValidator. Agent 1 has not modified Agent 2's ResultValidator.

**Status remains Critical partial.** Durable queue reservation and per-player Phase A transfer are integrated as code, but dispatch consumption, the Phase B transfer tuple, full bootstrap composition, result policy reconciliation, production map/config readiness and runtime verification remain blockers.


### Verification inventory correction — PR #69 latest source

The Agent 1 integration branch now registers **53 test suites** (up from the earlier 50-suite snapshot). The project JSON parses and every registered test path exists, including the new MatchBackend transfer-attempt, OD-069 queue worker/messaging, and GameplayRuntimeFactory suites. This remains registration/static source validation only; none of the suites have been executed in Luau/TestEZ or Roblox Studio.


### Queue safety gate

Because the OD-069 worker currently writes dispatch outbox records without a consumer that can create a validated composite transfer, Agent 1 has not started it in WaitingRoomBootstrap. MatchmakingQueueAdmissionService now requires an explicit DispatchConsumerReady callback; WaitingRoomBootstrap supplies false and new Enqueue attempts fail closed with `MatchmakingDispatchConsumerUnavailable` before source party state or durable queue state is changed. Cancellation of existing queued tickets remains available. A registered regression test verifies this behavior.


### Agent 2 latest source reconciliation — OD-067 and disconnect recovery

The latest Agent 2 ResultValidator source (PR #66 head `d6897ccff275330d650ea18e6eaf6c3ad864f9c0`) now requires every member of a `Party` group to have `Role == "Survivor"`; solo groups may contain the Threat Controller. Agent 1 imported this latest source. The prior ResultValidator OD-070 conflict is resolved in the current Agent 1 integration branch. PR #32's unsupported OD-070 description claim remains unverified and must not be treated as an owner decision.

A separate disconnect-recovery issue remains open: latest MatchService marks `DisconnectedUserIds[userId]` before calling MatchOutcomeCoordinator.HandleDisconnect. If that coordinator returns `Pending`, later HandlePlayerRemoving calls short-circuit, and no bounded replay is currently visible. Agent 1 requested clarification/fix on PR #66; Agent 2 owns this lifecycle policy. Disconnect recovery is not considered complete until this path is made retryable and tested.


### Latest Agent 1 synchronization and composition correction

The Agent 1 integration branch has synchronized the latest Agent 2 PR #66 source at head `d6897ccff275330d650ea18e6eaf6c3ad864f9c0`, including the current MatchService with ObjectiveInteractionAdapter/PhaseRevision, ThreatAbilityRuntime, MapHazardService, effect catalogs, Combat/SurvivorState/Threat services, MatchOutcomeCoordinator, ResultSnapshotBuilder and ResultValidator. The latest ResultValidator explicitly enforces Survivor-only members for Party groups, resolving the previous OD-067 result validation conflict.

GameplayRuntimeFactory was corrected after this source sync: MatchService.InitializeMatch owns the core role, survivor, combat, threat, objective, hazard, wildfire, controller, escape and outcome initialization. GameplayRuntimeFactory now constructs only Inventory, Resource, Crafting, Shelter and TrustedInteraction per-match services, checks core readiness and identity, and unwinds only the auxiliary graph. It no longer constructs duplicate core services. A construction test verifies this boundary.

MatchRuntimeService now destroys GameplayRuntimeService and MatchService after terminal startup failure or shutdown. Cleanup remains retryable if a destroy call fails; a registered test covers the second unwind attempt.

**Test inventory correction:** `test.project.json` now contains **63 registered suites** and every mapped path exists. This is registration and static source verification only; tests have not been executed in Luau/TestEZ or Roblox Studio.

The Agent 2 disconnect recovery question remains open: MatchService marks a user disconnected before HandleDisconnect can return Pending, and no bounded replay is visible. Agent 1 requested clarification on PR #66; Agent 2 owns the outcome policy.


## Agent 4 client experience continuation — 2026-12-28

- Client restoration and state reliability tranche committed to `enginejank-arch/Afterlife` branch `codex/agent4-client-experience-completion-2026-12-28`, PR #71 stacked on PR #65.
- Restored the full PR #62 Survivor HUD, MatchClientSettings, MatchRemoteProvisioner, Survivor publication bridge/providers, two design contracts and six omitted tests. The test project registers 35 unique paths.
- Fixed role reveal to use recipient-only OwnRole; notification rendering to use DomainType and re-render terminal phases; accepted initial Inventory DomainRevision=0; reject unknown and unreachable phases; imported the registered-domain publisher API and added Phase/ServerTimestamp to notification envelopes. MatchRemoteProvisioner creates the canonical `ReplicatedStorage/RuinedSeasonRemotes` folder.
- Imported Agent 2's ThreatController, added its MatchPlace mapping, shared session accessibility preferences, high contrast/native text preference/transparency handling, gamepad/touch/keyboard targeting, cancel overlay and server-confirmed movement-effect result display.
- Remaining P0: Agent 1 must construct the MatchPlace service graph (current bootstrap passes nil required services), call/inject MatchRemoteProvisioner, register SurvivorClientSnapshotProviders plus a self-only Match provider, compose/start SurvivorClientPublicationBridge and MatchStatusRequest recovery, port the Phase/ServerTimestamp notification fix and ThreatController mapping into PR #69, and update MatchService:SetRoster to pass Agent 2's required baseContext. Agent 2 must confirm Threat allowed phases and decide whether to publish ongoing self-only movement state. Agent 3 must review shelter/resource map references.
- Static verification: GitHub Actions run #176 passed; three Rojo projects built, 107 Luau files compiled and 35 test paths validated. No TestEZ, Roblox Studio, device, multiplayer, live-service, publish or deployment verification is claimed.
- Detailed evidence: [[Research/2026-12-28 Agent 4 Client Experience Audit and Completion]] and [[Design/Agent4 Client Experience Crosswalk]].


## Agent 4 client phase fencing and latest publisher reconciliation — 2026-12-28

- PR #71 imports Agent 1's latest RegisterDomain/PublishDomain/PublishAll(player) publisher API, adds Phase and ServerTimestamp to notification envelopes, and tests the required notification fields. MatchRemoteProvisioner owns canonical RuinedSeasonRemotes creation.
- MatchClientState mirrors MatchService.ALLOWED_TRANSITIONS and rejects impossible/backward phase changes; legal forward skips are accepted only with a sufficient PhaseRevision delta. Added regression coverage for legal skip and invalid rollback.
- PR #69 remains blocked: MatchPlaceBootstrap required services are nil; MatchRemoteProvisioner is not composed; provider domains and self-only Match provider are not registered; SurvivorClientPublicationBridge is not started; ObjectiveService:SetRoster callsite lacks baseContext; ThreatController mapping is absent.
- GitHub Actions run #221 passed three Rojo builds, 107 Luau compiles and 35 registered test-path checks. No TestEZ/Studio/device/multiplayer/live-service verification is claimed.


## Agent 4 role projection and current static validation — 2026-12-28

- PR #71 adds MatchClientRoleSnapshotProvider, which validates the invoking Player against the pinned match roster/RoleService and projects only OwnRole at RosterRevision. Agent 1 must register it as the Match domain in MatchPlace.
- Current PR #69 publisher API matches SurvivorClientPublicationBridge and carries Phase/ServerTimestamp notification fields; PR #71 tests the envelope. MatchRemoteProvisioner creates the canonical RuinedSeasonRemotes folder.
- MatchClientState mirrors MatchService.ALLOWED_TRANSITIONS for snapshots/notifications, rejecting impossible/backward phases while permitting legal revision-consistent forward skips.
- PR #69 remains blocked by nil required services, missing remote provisioner injection, missing provider/bridge/Match provider registration, missing ThreatController mapping and ObjectiveService:SetRoster's missing baseContext argument.
- GitHub Actions run #251 passed three Rojo builds, compiled 109 Luau files and validated 36 registered test paths. No TestEZ/Studio/device/multiplayer/live-service verification is claimed.


## Remaining player-facing provider dependencies — 2026-12-28

- No approved client providers are currently composed for resource collection feedback, crafting preview/results, shelter placement/repair operation status, personal extraction eligibility/progress, shared objective completion/escalation, Results, Rewards, Return transfer or reconnect/recovery status.
- Agent 1/2/3 have been asked on PRs #69/#66/#70 to define only authorized self-only/public projections and operation identity/status/retry semantics. Agent 4 will not invent payload fields or mutation behavior.
- Threat HUD displays server-projected ability/resource/cooldown/hazard state and server-confirmed movement effect results; ongoing self-only movement state and allowed ability phases remain Agent 2 dependencies.


## Terminal client presentation and latest validation — 2026-12-28

- Threat HUD hides in-play objective/hazard/resource/target/ability controls during Results/Returning/Closed and shows a compact status panel. Survivor Results distinguishes summary pending from unavailable reward status; Returning remains pending until hub handoff.
- GitHub Actions run #372 passed three Rojo builds, compiled 109 Luau files and validated 36 registered test paths. TestEZ/Studio/device/multiplayer/live-service validation remains outstanding.


## Notification and reconnect recovery gates — 2026-12-28

- Client validates notification EventType/Payload/OperationId/EventId/domain revision/phase fence/server timestamp and retains a defensive LastNotification view. GitHub Actions run #372 passed 109 Luau compiles and 36 registered test-path checks.
- No current snapshot provider implements ProjectSafeNotification; server notification publication remains fail-closed until approved per-domain projectors exist.
- Client listens for MatchStatusResponse but does not send MatchStatusRequest. Agent 1 must define the request envelope, server validation/handler and complete recipient-scoped recovery snapshot before client retry is wired.


## Threat ability availability contract — 2026-12-28

- Threat HUD gates ability presentation using the server-published ActivationPhaseAllowlist from GetAbilitySnapshot; the current catalog allows Active only. Client remains non-authoritative for activation, targets, resource spending and cooldowns.
- GitHub Actions run #372 passed three Rojo builds, 109 Luau compiles and 36 registered test-path checks.


## Provider-unavailable and connection recovery UX — 2026-12-28

- ThreatController distinguishes server-reported Unavailable/Rejected from NotFound and shows a compact actionable unavailable state for Threat players, restoring the player camera and hiding in-play controls. Non-Threat NotFound remains hidden.
- Survivor connection failures use concise player-facing unavailable/incomplete guidance; partial publication states that other domains synchronize independently.
- GitHub Actions run #372 passed three Rojo builds, 109 Luau compiles and 36 registered test-path checks. No Studio/TestEZ/device/multiplayer/live-service verification is claimed.

## Local source reconciliation — 2026-12-28

Reconciled the currently available source checkout at `D:\Downloads\ruined season\ruined season` against the release gates above. This checkout is separate from the vault and contains its own `src/`, `Design/`, `tests/`, Rojo project files and README. The available source README and current tree still describe a foundation rather than a launch-ready game.

Current local evidence:

- 24 Lua source files are present under `src/`. The tree includes server services, a MatchPlace bootstrap and WaitingRoom bootstrap, but no production client/shared source tree is present in this checkout.
- `MultiplayerConfig.lua` still sets both `LobbyPlaceId` and `MatchPlaceId` to zero sentinels; these are owner-supplied deployment values and must not be invented.
- `Design/Maps/` contains encounter-flow documents and YAML manifest drafts, but this does not establish authored map assets or runtime-ready maps.
- The source README explicitly says MatchPlace gameplay composition and multiple V1 systems remain incomplete. Its older dated continuation entries are not current release evidence and must be read against the actual source tree.
- The vault's later entries cite CI checks on PR branches (including 109 Luau compiles and 36 registered test paths). Those checks do not prove that the separate local source checkout contains the same merged revision or that the game works in Studio/live Roblox.
- The source repository's Git metadata cannot currently be read by this sandbox due to Git's dubious-ownership check. No global Git safe-directory setting was changed. Therefore source HEAD, branch, divergence and sync status remain unverified.

Release assessment: **not launch-ready**. The hard blockers remain production PlaceIds, complete MatchPlace composition, authored/runtime-ready maps and player-facing gameplay, client integration, approved result/reward/disconnect policies, monetization configuration, and operational/live verification. The next engineering increment should first make the source checkout identity and sync state verifiable, then close the highest-priority runtime composition gaps without weakening fail-closed gates or fabricating owner-controlled values. Only verification and sync checks have been run or are authorized under the current project instruction; no playtest, publish or deployment was performed.

## Current source integration checkpoint — 2026-12-28

The earlier local-source reconciliation above is superseded. A local branch `codex/ruin-season-integration-20261228` now tracks the newest coherent local integration candidate found in the fetched source refs: `origin/agent01/map-manifest-compiler-port-2026-12-28`. It preserves the five-map compiler, MatchPlace startup scaffolding, gameplay/client/shop modules, OD-070 reconciliation, and the Agent 08 QA artifacts as source history. This branch is separate from `main`; no blind merge was performed because merge preview showed conflicts in core service, map manifest, bootstrap and project-mapping files. The candidate remains a local integration branch and has not been published.

**MatchPlace correction:** `MatchPlaceBootstrap.server.lua` leaves `MatchService`, `MatchRuntimeService`, `MatchSnapshotPublisher`, results/reward/return services, and `GameplayRuntimeService` nil before passing them to `MatchPlaceStartupCoordinator`. The configured zero PlaceID sentinels also stop startup before graph construction. The MatchPlace player journey is therefore not operational, regardless of the broad module coverage in this integration branch.

Implemented on this branch:

- Added the owner-confirmed UniverseId `10796067101` to `MultiplayerConfig`, with positive-integer validation.
- Added `game.GameId` checks to both WaitingRoom and MatchPlace bootstraps so either place fails startup outside the approved experience.
- Added and registered `MultiplayerConfigUniverseIdTest.server.lua`, covering valid place IDs plus zero and fractional UniverseId rejection.
- Updated the source README to identify the current integration branch and distinguish integrated code from production readiness.

Verification performed: Rojo 7.8.1 built `default.project.json`, `match.project.json`, and `test.project.json`; `git diff --check` reported no whitespace errors. The new test was registered but not executed. Studio was used for read-only place inventory only; no TestEZ, Studio gameplay, live Roblox, multi-client, DataStore/Teleport, or publish verification is claimed.

Release blockers remain: LobbyPlaceId and MatchPlaceId are zero sentinels; map content is prototype/design-only and all five maps remain `RuntimeReady=false`; owner-approved/operational policy and platform configuration gates remain; and human Studio/gameplay verification is outstanding. Source and vault work are locally saved; the owner retains publication.

### Roblox Studio place topology and map-authoring evidence — 2026-12-28

Read-only Studio inventory confirmed six cloud-persisted places under UniverseId `10796067101`: the RUINED SEASON lobby (`129601452026814`) and five named map places (Hollow Forest `120385527717327`, Forgotten Valley `70709548992582`, Rookery Fairgrounds `87346987472056`, Ashglass Foundry `79242835386204`, Cinderline Ridge `132106697538411`). Each map place's Workspace currently contains one `Greybox R1` model (observed total Workspace descendant counts: Hollow 251, Forgotten 164, Rookery 203, Ashglass 188, Cinderline 233). This is structural observation only; it is not a traversal, gameplay, or visual quality test.

The current source architecture and approved authoring contract use a shared MatchPlace that loads a selected map template from `ServerStorage/AfterlifeMaps`. The five separately listed map places contain greybox authoring content; their existence does not establish that they are runtime match destinations or production templates. Do not assign those map place IDs to the singular `MatchPlaceId` without an owner-approved topology change. The lobby ID is visible in Studio, but config remains fail-closed until the shared-MatchPlace destination and its production place ID are confirmed. The Studio evidence and source/docs therefore agree that the UniverseId is `10796067101` while the runtime PlaceId mapping still needs confirmation.


### Studio visual prototype pass — 2026-12-28

Adapted `studio/BuildFiveMapVisualPass.lua` to consume either the aggregate prototype set or exactly one R1 map model with `RegionMarkers` in a separate authoring place. The pass writes a deterministic, replaceable `VisualPass_PrototypeOnly` folder; all parts are non-colliding and marked prototype-only. Applied it in Studio Edit mode to all five existing map places and saved the Team Create versions: Hollow Forest v9 (52 generated descendants), Forgotten Valley v9 (46), Rookery Fairgrounds v9 (72), Ashglass Foundry v10 (61), Cinderline Ridge v9 (59). Structural inspection confirmed all five folders and `RuntimeReady=false`.

This improves greybox visual identity for review. It does not supply production art, change gameplay or readiness, prove traversal, or publish the places. Publication remains with the Project Owner.

### Test inventory at current local branch — 2026-12-28

`test.project.json` has 85 registered server Scripts (84 in the selected integration stack plus the new `MultiplayerConfigUniverseIdTest`). The three Rojo projects build and all five map IDs exist in `MapCatalog`, `MapManifestCatalog`, and their YAML manifests with `runtimeReady: false`. The test files were not executed because this checkout has no `.tools/bin/lune` or `.tools/bin/lune-test.luau`; the previous independent 83-suite results are historical and are not a result for this branch. No package installation or network test setup was performed.

### Repeated Studio structural smoke check — 2026-12-28

A repeated Edit-mode check passed for all five saved prototype passes. Each map retained `RuntimeReady=false`; each child `VisualPass_PrototypeOnly` folder retained `PrototypeOnly=true` and `RuntimeReady=false`; every generated BasePart was non-colliding and prototype-marked. Generated BasePart counts were Hollow Forest 38, Forgotten Valley 25, Rookery Fairgrounds 40, Ashglass Foundry 38, and Cinderline Ridge 38. The check verifies structure and prototype fences only, not traversal, runtime loading, gameplay, or production art quality.

### Current branch build and configuration check — 2026-12-28

On the current local source branch head, Rojo 7.8.1 successfully built `default.project.json`, `match.project.json`, and `test.project.json`. Static consistency checks found all five V1 map IDs in both runtime catalogs, all five YAML manifests present with `runtimeReady: false`, the confirmed UniverseId `10796067101`, and both PlaceID values still at zero fail-closed sentinels. This is not Luau test execution or live-service verification.
## OD-070 owner-decision reconciliation — 2026-12-28

The earlier warnings in this matrix that OD-070 was absent, unapproved, or superseded by a blanket Survivor-only initial party role rule are historical snapshots and are superseded by the current owner decision record [[Architecture/2026-12-28 Ruined Season Authored V1 Documentation Cross-Reference and Blanket Approval]] and the canonical decision register cited there. The Project Owner approved the clarification that any member of an intact admitted party may be selected by the authoritative RoleService as the match's sole Threat Controller during initial final-roster assignment; every other member of that party is a Survivor in the same match.

Atomic party admission and whole-group fit remain required. This clarification does not enable client role choice and does not change the separately gated Survivor-only Active backfill rule. The current game source implementation and authored regression coverage are recorded in `Design/OD-070-PartyRoleEligibilityReconciliation.md`. Those suites are registered, but this entry does not claim they have executed in Roblox Studio or TestEZ. Current local automated verification is tracked in `QA/CurrentInventory.md` and `QA/ReleaseReadiness.md`.

The source implementation and current integration tests therefore follow OD-070. Preserve the preceding dated entries as history; do not use their former unapproved-decision conclusion as current authority.

## V1 shop/catalog approval reconciliation — 2026-12-28

Older entries in the shop handoff, shop experience design and this matrix state that shop inclusion or product presentation remains an open owner decision. Those statements are superseded by the current Project Owner directive and [[Architecture/2026-12-28 Ruined Season Authored V1 Documentation Cross-Reference and Blanket Approval]] §4.5: the complete V1 shop/catalog presentation and launch catalog are approved for implementation. This authorizes the product design and presentation work; it does not mark any planning item production-complete.

Real Roblox product/pass IDs, current platform prices, server grant definitions, and verified asset ownership/license provenance remain external inputs. Commerce stays fail-closed until the actual integration packet exists. Launch catalog artwork, icons, descriptions, compatibility, lifecycle and truthful unavailable states must still be authored and recorded. No product is called published or purchase-tested without its actual evidence.

## Fresh local QA recheck — 2026-12-28

The current source checkout was rechecked at `f9b8da5f`. `npm run qa:verify` passed with 84/84 registered test scripts and required coverage contracts. `npm run qa:shop-art` passed for 18 stable catalog IDs and 36 source SVG files. `npm run qa:syntax` is blocked because `luau-compile` is unavailable; `npm run qa:tests` is blocked because `.tools/bin/lune-test.luau` is missing, so zero suites executed. No new test result is inferred from registered files.

The standalone Rojo gate initially failed because the PATH Aftman shim could not locate its home directory. With process-local `ROJO_BIN` set to the pinned Rojo 7.8.1 executable in the user's Aftman tool storage, `default.project.json`, `match.project.json`, and `test.project.json` all built successfully. This is build evidence only. All five map places remain prototype greyboxes; no map, MatchPlace gameplay, multi-client, service, purchase, publish or deployment validation is claimed. The release remains NO-GO.

## Pinned Windows QA execution — 2026-12-28

The pinned Windows Luau 0.751 compiler, Lune 0.11.2 runtime, and `lune-test` 0.3.2 runner were installed in the source checkout's ignored `.tools/bin`. Luau and runner SHA-256 values matched their repository pins; Lune reported 0.11.2 and matched official release-size metadata. At integration head `e6c6c833`, syntax compilation passed for 231 files. All 84 registered Lune scripts executed twice after a concurrent Agent 1 sync settled: 42 passed, 25 failed, 17 blocked. The blockers are 15 unsupported fake Roblox instance-class cases and 2 scheduler/yield cases. Failures remain 15 assertion/contract and 10 runtime cases. Per-suite reproductions are recorded in source `QA/ReleaseReadiness.md`; no failure was recast as blocked. Selene 0.33.0 stopped before lint because it could not obtain its Roblox standard-library/API dump. Project registration, shop artwork and all three Rojo builds passed. Release remains NO-GO; no Studio gameplay or live service validation is claimed.

## Selene and shop-preview repair — 2026-12-28

Selene 0.33.0 completed after public Roblox API dump retrieval was permitted: full `src tests` lint reported 3 errors and 1,190 warnings. The errors remain in server-owned code (CombatService duplicate `IsPaused`, ReturnToHubCoordinator duplicate branch body, RoleService early function assignment); `src/client` reports 0 errors and 48 warnings. The active ShopController had an undeclared `previewImage` reference in its image/model/placeholder preview path. The source now creates a full-frame `CatalogImagePreview` ImageLabel; syntax, source-client lint, project checks, shop-art validation and Rojo builds passed after the repair. The Lune suite result remains 42 passed, 25 failed and 17 blocked. The open lobby Studio place did not contain the source ShopController, so UI rendering/device validation is not claimed.

## Pending threat asset generation — 2026-12-28

Started two original Studio avatar-generation jobs under the approved threat presentation direction: Warden Field Pursuer R02 in Hollow Forest (`23a2ba7e-b9b9-49a0-b1d6-d22c7c7e9084`) and Bellman Midway Toll R01 in Rookery Fairgrounds (`398d16bf-5cb0-4bd5-94b1-978d97dcc280`). Both remained running at the recorded checkpoint. The prompts and provenance are stored in source `Art/Threats/Warden/animations.json` and `Art/Threats/Bellman/animations.json`. Neither candidate has an asset ID, visual review, runtime integration, or production-ready status. No animation package is claimed complete.

## Current post-repair QA snapshot — 2026-12-28

At source head `c139473d`, project registration (84/84), shop artwork (18 IDs/36 SVGs), all three Rojo builds, and Luau syntax (231 files) passed. The full Lune run remains 42 passed, 25 failed, 17 blocked. Full Selene has 3 server-source errors and 1,190 warnings; `src/client` has 0 errors/48 warnings after the ShopController preview ImageLabel repair. The current source QA report lists each failed suite and observed result. The two Studio avatar jobs remain pending. No production map, live client UI, multi-client, external service, publish, or deployment verification is claimed.

## Waiting Room and latest QA update — 2026-12-28

Source now includes an active Waiting Room client controller at `src/client/WaitingRoomController.client.lua`, using the existing `LobbyRequest` / `LobbyNotification` contract for public lobby browse/join, party create/invite/accept, readiness, map vote, queue and dispatch state. It is included in the default Rojo mapping. This is client source evidence; actual lobby service composition and multi-client interaction/teleport behavior remain unverified in Studio.

At the later shared source head `244ca1fd`, syntax passed for 233 Luau files, project registration passed 84/84, shop art passed (18 IDs/36 SVGs), and all three Rojo builds passed using pinned local tools. The latest full Lune run was 43 passed, 24 failed, 17 blocked, with 15 unsupported fake instance classes and 2 scheduler/yield emulation blockers. This supersedes the earlier 42/25/17 total for this later snapshot but does not clear the test gate. Selene on the new Waiting Room controller reported 0 errors/51 warnings. Refer to source `QA/ReleaseReadiness.md` and the newest `.artifacts/qa/lune-test-results.json` for current detail. Release remains NO-GO.

## Latest integrated update — 2026-12-28 (`d59baaae`)

The newest full 84-suite Lune run returned **44 passed, 23 failed, 17 blocked**. This supersedes the 43/24/17 result above for the later source snapshot; use source `.artifacts/qa/lune-test-results.json` and `QA/ReleaseReadiness.md` for the current suite identities. The blocked cases remain unsupported fake Roblox instance classes and scheduler/yield emulation. No failures were recast as blocked.

The Waiting Room now has a source contract validator (`npm run qa:client`), which passes 16 server-allowed action checks and checks snapshot/error, invitation, vote/queue and input/inset paths. Syntax compilation passed for 233 Luau files, all three Rojo builds passed, 84/84 registrations passed, and shop art passed. Selene reports 0 errors/51 warnings on WaitingRoomController and 0 errors/0 warnings on `studio/BuildThreatSilhouetteCandidates.lua`.

Threat candidate state is current: Warden R02 is saved in Hollow Forest Team Create v15 with original primitive hood/mantle dressing. Bellman R01 remains the primitive-dressed AvatarGen checkpoint in Rookery v12; Bellman R02 is saved in Rookery v13 with the original generated bell mesh (`119374205620752`, MeshId `89565874270025`). Both character candidates remain runtime- and production-false. No animations, gameplay VFX/audio mapping, runtime integration, Studio multiplayer lobby validation, or production threat approval is claimed.


## Canonical/derived source compatibility recheck — 2026-12-28

The local canonical vault source remains the reviewed 22-module runtime snapshot. A separate derived checkout at `D:\Downloads\ruined season\ruined season` is locally on `main`, commit `3a6a7ddd7a6d0a0c025257cad0cb183d429671e1`; its remote state could not be refreshed. The derived service folder has 105 Lua files. Its MatchPlaceCompositionFactory has 61 direct service requires; 54 modules are absent by filename from canonical vault runtime. The 20 same-name modules have no identical SHA-256 files, and several public APIs differ substantially. These counts are local static inventory, not integration or runtime evidence.

The derived bootstrap also omits `MatchThreatControllers` and `ReturnTransferBackend` from the service map passed to MatchPlaceStartupCoordinator even though both are required and returned by the composition factory. The coordinator rejects missing required services before startup, so the derived source graph has a statically identified startup blocker. This finding has not been executed or test-reproduced.

Canonical status remains: MatchPlace gameplay composition is **missing/blocked** in the vault runtime. The derived graph is a migration source candidate, not integrated canonical code. Place IDs remain zero sentinels; all five maps remain `RuntimeReady=false`. See [[Architecture/Ruin Season Autonomous Execution Ledger]] and [[API Contracts/MatchPlaceBootstrap]] for the dependency/API deltas and next migration gate.


## OD-070 implementation/evidence correction — 2026-12-28

The OD-070 owner decision is present in [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]] §20 and was ratified in the blanket approval. In canonical runtime source, `MatchService:InitializeMatch` passes the complete final roster to `RoleService:AssignRoles`, which considers every supplied roster member for Threat selection. Static source review therefore supports initial OD-070 eligibility; the role path does not carry a Survivor-only party restriction. This is source review only and does not prove atomic party transfer, active backfill behavior or runtime assignment.

The previously cited `Design/OD-070-PartyRoleEligibilityReconciliation.md` is absent from the canonical vault, so the earlier claim that OD-070 regression tests are recorded there is withdrawn. Canonical `Source Code/test.project.json` registers 12 scripts, but 11 mapped files are absent; only `tests/MatchmakingQueueServiceTest.server.lua` is present. There is no canonical `RoleServiceTest.server.lua` or `MatchBackendPartyRoleEligibilityTest.server.lua`, and no registered test was executed. The derived checkout's separate tests do not count as canonical evidence. Preserve this as a test coverage gap rather than changing the source-complete status to test-verified.


## Derived branch identity correction — 2026-12-28

The derived source checkout is actually on local branch `codex/ruin-season-integration-20261228` at `d8f6c2676ca036e63e78f22e14381b6494f0cebd`, tracking cached `origin/agent01/map-manifest-compiler-port-2026-12-28` and 141 commits ahead. Its local `main` is separately `3b3b3a2d` tracking cached `origin/main`. Tracked files are clean and `.obsidian/` is untracked. This supersedes the immediately preceding note that called the derived checkout `main` at `3a6a7ddd...`. The remote could not be reached, so the ahead count is only against cached refs. See [[Architecture/Ruin Season Autonomous Execution Ledger]].

## Match client reducer reconciliation — 2026-12-28

The active local source branch `codex/ruin-season-integration-20261228` is the implementation authority for this cross-reference. At source/test head `99b30ee8`, review found that `src/match/client/MatchClientState.lua` rejected numeric `MapVersion` identities and initial snapshot `DomainRevision = 0`, despite the protocol allowing both. It also lacked the legal forward-phase recovery validation described in the current client crosswalk. The reducer now preserves finite numeric or non-empty string map versions, accepts non-negative integer snapshot domain revisions, and validates snapshot/notification phase transitions against the exact `MatchService.ALLOWED_TRANSITIONS` graph. It accepts a forward phase skip only when the incoming revision delta can account for the shortest legal path; stale, unreachable, unknown and conflicting updates fail closed. Snapshot payloads are recursively copied and frozen at ingress.

`MatchClientStateTest` now covers numeric map version, revision-zero initial Inventory, caller mutation isolation, legal Active→FinalObjective skip, and unreachable Active→Preparation rejection. Pinned Luau syntax passed for 233 files; the focused client-state test passed; full Lune results remain 44 passed / 23 failed / 17 emulator-blocked. The existing source QA release record has the exact remaining failure identities. No Studio, device, multiplayer, or live-service verification is claimed. Release remains NO-GO.

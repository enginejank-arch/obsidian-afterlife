# Ruined Season — MatchPlace Composition, Lifecycle and Reward Ownership Design

**Date:** 2026-12-26
**Lifecycle:** Foundational architecture document with historical sections. Use [[Architecture/Ruined Season Architecture Canonical Authority and Conflict Register]] and P0-A/P0-D/P0-E/P0-K for current proposed transfer, readiness, result and profile boundaries.  
**Design version:** 1.0  
**Status:** Static architecture proposal — owner decisions and contract reconciliation pending  
**Repositories reviewed:** `enginejank-arch/obsidian-afterlife` and `enginejank-arch/Afterlife`, branch `main`  
**Source commit reviewed:** `2cd70cd2c68debe2332c4e600618c37ca0ffa973`  
**Execution boundary:** No implementation, tests, playtests, Studio/runtime execution, publishing or deployment.

---

## 1. Executive conclusion

The MatchPlace source contains the modules needed to begin a match, but the destination bootstrap currently constructs only:

- MatchBackend
- PlayerDataService
- MatchArrivalService
- PlayerProfileSessionService
- MonetizationService

It starts profile sessions, monetization and arrival admission. It does **not** construct or start MatchRuntimeService, MatchService, RoleService, RoleHistoryStore, MapLoader, ObjectiveService or RewardService.

The next design task is therefore not another isolated service contract. It is one coherent MatchPlace composition and lifecycle boundary with explicit dependency ownership, startup order, event order, shutdown order, reward durability and failure policy.

The existing code also reveals a critical reward/session-lifecycle interaction: PlayerProfileSessionService releases a departing player's profile on PlayerRemoving, while MatchRuntimeService also handles PlayerRemoving and MatchService may immediately resolve the match and issue rewards to every roster member. PlayerDataService:GrantRewardTransaction requires the target player's profile to remain loaded in the current server session. A disconnected participant can therefore make reward completion remain pending after their profile has been released. This must be resolved in the contract before the composition is treated as complete.

## 2. Source baseline and confidence

The source repository currently has 89 tree entries and 21 tracked Lua files: 19 service modules and two server bootstraps. This is a Git tree inventory and static source review only.

The latest source commit is `2cd70cd2c68debe2332c4e600618c37ca0ffa973` (`docs: index cross-repository V1 readiness research`). The prior Research/49 document referenced an earlier source commit; update its baseline when the source changes again.

### Present source primitives

- WaitingRoom: LobbyPolicy, LobbyService, MapVoteService, MatchCoordinator, MatchBackend, WaitingRoomServer.
- MatchPlace: MatchArrivalService, MatchRuntimeService, MatchService, MapLoader, ObjectiveService, RoleService, RoleHistoryStore.
- Shared persistence/economy primitives: PlayerDataService, PlayerProfileSessionService, RewardService, MonetizationService, MonetizationCatalog.
- Two bootstraps and separate Rojo mappings.

### Absent source/content layers

- InventoryService, ResourceService, CraftingService, ShelterService and ThreatService.
- RewardPolicy and an approved DisconnectPolicy.
- MatchResultsService, ReturnToHubCoordinator and a MatchRecordRepository module.
- Trusted objective/world-interaction adapter and map interaction bindings.
- Server-authored map templates and objective/resource/shelter content.
- Client UI, HUD, input, camera, audio and animation source.
- A real monetization catalog; DeveloperProducts and GamePasses are empty.
- Published PlaceIds; MultiplayerConfig still requires positive nonzero IDs.

No missing component is assumed to exist merely because a vault contract describes it.

## 3. Proposed single-owner dependency graph

```text
MatchPlaceBootstrap
  ├── MultiplayerConfig
  ├── MatchBackend (current durable transfer-record implementation)
  ├── PlayerDataService
  │    └── PlayerProfileSessionService (Mode = Match)
  ├── MatchArrivalService
  ├── RoleHistoryStore
  │    └── RoleService
  ├── MapLoader
  ├── ObjectiveService
  │    └── MapLoader + RoleService
  ├── RewardPolicy [MISSING / owner approval]
  │    └── RewardService
  │         └── PlayerDataService / future EconomyService
  ├── DisconnectPolicy [MISSING / owner approval]
  ├── MatchService
  │    └── RoleService + MapLoader + ObjectiveService + RewardService
  └── MatchRuntimeService
       └── MatchArrivalService + PlayerProfileSessionService + MatchService
```

The graph is a design proposal, not a claim that constructors or contracts have already been reconciled. One instance of each server-scoped owner must be injected into all consumers. No service may construct a private duplicate of PlayerDataService, RoleHistoryStore, MapLoader, ObjectiveService or MatchService.

## 4. Construction and startup ordering

### 4.1 Preflight

1. Load and validate MultiplayerConfig.
2. Confirm the process is the configured MatchPlace.
3. Confirm it is a reserved server with the expected private-server identity.
4. Acquire the existing duplicate-runtime lock.
5. Load every required ModuleScript and fail closed when a required dependency is absent.
6. Do not start player admission or expose gameplay remotes before all required service instances exist.

### 4.2 Construct shared owners

Construct in dependency order:

1. MatchBackend.
2. PlayerDataService.
3. MatchArrivalService using the shared MatchBackend.
4. PlayerProfileSessionService in Match mode using the shared PlayerDataService and MatchArrivalService.
5. RoleHistoryStore and RoleService using the same DataStoreService and Config.
6. MapLoader using ServerStorage and Workspace.
7. ObjectiveService using the shared MapLoader and RoleService.
8. RewardService using PlayerDataService and a versioned, approved RewardPolicy.
9. MatchService using RoleService, MapLoader, ObjectiveService, RewardService, Config and an approved DisconnectPolicy.
10. MatchRuntimeService using MatchArrivalService, PlayerProfileSessionService and MatchService.
11. MonetizationService using the same PlayerDataService and ProfileSessionService as all other persistent systems.

RewardPolicy and DisconnectPolicy are blockers, not values for the bootstrap to invent. Their absence must prevent the match runtime from being represented as ready.

### 4.3 Start event consumers before event producers

Proposed start order:

1. Start PlayerProfileSessionService so it subscribes to MatchArrivalService.PlayerAdmitted.
2. Start MatchRuntimeService so it subscribes to MatchArrivalService.RosterCompleted, ProfileSessionService.ProfileLoaded and Players.PlayerRemoving.
3. Start MonetizationService after the shared profile/session owner exists. Receipt processing must remain retryable until the player profile is loaded and durable.
4. Start MatchArrivalService last; it is the producer of PlayerAdmitted and RosterCompleted events.

This ordering matters. MatchArrivalService fires RosterCompleted from inside the final arrival path before the same player-added handler subsequently fires PlayerAdmitted. MatchRuntimeService must wait for every roster member's profile-loaded state rather than assuming that RosterCompleted implies all profiles are loaded.

## 5. Match lifecycle and readiness

The destination must not equate a connected Player with an admitted player.

Proposed readiness chain:

1. Reserved server identity matches the prepared transfer.
2. Join source and transfer metadata pass validation.
3. MatchBackend confirms the player's identity against the durable roster and actual ReservedServerId.
4. MatchArrivalService records arrival and emits PlayerAdmitted.
5. PlayerProfileSessionService acquires the profile session for that admitted player.
6. MatchRuntimeService waits for the complete locked roster and all profile sessions.
7. MatchService initializes the exact MatchId and MapId from the completed durable record.
8. MapLoader loads the matching server-authored map template.
9. ObjectiveService initializes the map's objective graph.
10. RoleService commits exactly one threat selection and the complete role assignment.
11. ObjectiveService receives the authoritative roster.
12. MatchService transitions from Lobby to Preparation; phase timers then own the match progression.

The current MatchService initialization order is MapLoader → ObjectiveService → RoleService → ObjectiveService.SetRoster. Preserve explicit rollback for every failed stage. No client may supply the MapId, roster, role assignment, winner or objective completion outcome.

## 6. Critical reward/profile lifecycle conflict

### Observed source interaction

- PlayerProfileSessionService connects to Players.PlayerRemoving and calls PlayerDataService:ReleaseProfile.
- MatchRuntimeService also connects to Players.PlayerRemoving and calls MatchService:HandlePlayerRemoving after match start.
- MatchService can resolve a threat disconnect immediately, or resolve survivor elimination when the active survivor count reaches zero.
- MatchService.ResolveMatch calls RewardService for the entire assignment set.
- RewardService loops over every participant and calls PlayerDataService:GrantRewardTransaction.
- PlayerDataService:_updateOwnedSession requires the user to remain in its in-memory loaded-session maps and the Player instance to remain in Players.

The order of PlayerRemoving listeners must not be treated as a durable correctness guarantee. Once the profile session is released, the reward path for that participant can return ProfileNotLoaded. RewardService then returns RewardPending and MatchService retries a bounded number of times, but the departed player's session may never be reacquired in that server.

### Required contract decision

Before source changes, select and document one durable grant strategy:

**Option A — persistent grant independent of live session:** PlayerDataService exposes a server-only, idempotent durable reward operation that can safely update the profile by UserId while enforcing session fencing and conflict rules. This must not allow a stale server to mutate a newer session.

**Option B — durable pending-grant ledger:** MatchResults/RewardService persists a grant obligation independently of the departing profile session. A later valid profile owner reconciles it exactly once.

**Option C — approved departure/session handoff:** MatchPlace retains profile ownership only for a bounded, explicit result/reward finalization window, with a recovery policy for server shutdown and uncertain writes. A departed Player cannot be assumed to remain available for session-bound APIs.

Do not solve this by relying on event callback order, silently skipping departed users, granting from client data, or generating a new transaction ID on retry. Owner approval is required for the recovery and retention policy.

## 7. Durable match-record ownership conflict

The vault's MatchRecordRepository contract says it is the sole durable record storage owner, with MatchBackend as orchestration. The current source MatchBackend directly creates `AFTERLIFE_MatchTransfers_v1` and owns key construction, reads, UpdateAsync transitions and destination record retrieval. No MatchRecordRepository module exists in the source tree.

There must be exactly one canonical owner. Proposed reconciliation:

- Keep MatchBackend as the current public orchestration API.
- Canonical proposed target: MatchRecordRepository is MatchBackend's private sole persistence dependency; MatchArrivalService calls only the MatchBackend facade. Owner approval OD-001 and migration authorization remain pending.
- Do not allow both modules to write the same records or define competing key/schema versions.
- Define how immutable match results and per-player return records attach to the existing transfer record or to a separate versioned result store.
- Preserve staged-commit semantics because Roblox DataStore does not provide a transaction across independent keys.

The choice of storage decomposition, migration and retention is still open.

## 8. MapLoader and ObjectiveService content compatibility

The current MapLoader expects:

```text
ServerStorage
  └── AfterlifeMaps
       ├── ForgottenValley (Model)
       └── HollowForest (Model)
```

Each map Model must contain:
- SurvivorSpawns (Folder with at least one direct BasePart child).
- ThreatSpawn (BasePart).
- ObjectiveDefinitions (Folder).
- ResourceSpawns (Folder).
- ShelterZones (Folder).

ObjectiveService reads child Folder/Configuration definitions from ObjectiveDefinitions. Each definition currently uses attributes:
- ObjectiveId
- Name
- Description (optional)
- ObjectiveType
- RequiredProgress
- RequiredPlayers (defaults to 1)
- Dependencies (comma-separated IDs)
- IsFinalEscape (boolean)

ObjectiveService already checks duplicate IDs, missing/self dependencies and graph cycles. The future map manifest should therefore be a content-authoring schema that compiles or maps deterministically to this runtime shape. It must not silently introduce a second incompatible graph format.

The current map loader validates required folders but the source repository has no actual map templates or authored marker content. A manifest must also define stable spawn/interaction marker IDs, region ownership, resource node identity, shelter placement tags, asset references, versioning, localization keys and streaming classifications. Coordinates and asset IDs must come from the actual approved Roblox place, never be fabricated in documentation.

## 9. Objective interaction trust boundary

ObjectiveService has server-side UpdateProgress and CompleteObjective methods, but there is no authored trusted world-interaction adapter in the source repository.

Required design boundary:
- Server owns objective definitions, prerequisites, eligible roster, allowed phase, progress caps and final escape state.
- Client submits only an interaction intent and a stable interaction target identifier.
- Server resolves the target against the loaded map and validates distance, line-of-sight or interaction rules as approved, role, phase, objective state, cooldown, rate limit and interaction idempotency.
- The adapter derives progress from server-owned configuration; clients never submit arbitrary progress amounts or completion flags.
- The adapter records a stable interaction ID and returns a sanitized reason/result snapshot.
- ObjectiveService remains the state owner; the adapter does not mutate internal tables.

This design must be aligned with ResourceService, CraftingService, ShelterService and ThreatService so there is one authoritative interaction pipeline rather than separate remotes with inconsistent validation.

## 10. Monetization and discovery design update

Roblox's current official Discovery documentation identifies long-term retention and long-term monetization as the value goal. The prominent signals include play-through rate, first-play bounce, play days per user and playtime per user; intentional co-play, qualified sessions, spend days and Robux spent are also relevant. The signal windows include Day 1, Days 2–7 and Days 8–28. Roblox says metrics are calculated per user, not as total player counts, and ad-acquired engagement is excluded from organic Recommended for You ranking.

The 2026 Roblox Replay reports more than 130 million daily active users, over 90 billion hours spent on the platform, and horror search interest up 24% year over year. It also reports players try around 18 new games monthly. These are platform-level context, not a forecast that Ruined Season will succeed.

Design implications:
- The first-session loop must explain survivor/threat roles quickly and reduce early confusion.
- Match flow should support intentional co-play and repeat sessions without coercive daily attendance.
- Discovery metadata, thumbnails and gameplay previews must accurately represent the five-map, two-pillar asymmetric survival fantasy.
- Monetization should be designed after the core loop and retention value are credible; do not use paid power or misleading giveaways as substitutes for product quality.
- Developer-product IDs, gamepass IDs, prices, benefit definitions and purchase-place ownership must come from the published Creator Dashboard. The current catalog is intentionally empty.
- Keep receipt handling idempotent by PurchaseId and durable before returning PurchaseGranted. Match rewards remain a separate idempotency namespace.

No pricing, product mix, subscription scope or purchase-place policy is selected here.

## 11. Required contract reconciliation queue

### P0 — MatchPlace and durable lifecycle
1. Update MatchPlaceBootstrap contract to match the actual dependency graph and consumer-before-producer start order.
2. Define RewardPolicy and DisconnectPolicy ownership and owner-approved semantics.
3. Resolve departed-player reward durability and profile release ordering.
4. Confirm owner approval of the MatchBackend facade + private MatchRecordRepository single-writer boundary and the Phase A migration policy.
5. Align MatchResultsService/ReturnToHub with current MatchService phases, MatchBackend and LobbyService.
6. Define shutdown/drain semantics for receipts, rewards, profile sessions and pending transfer records.

### P1 — Gameplay/content
1. Align map manifest schema with MapLoader and ObjectiveService's current folder/attribute contract.
2. Author both map templates' objective IDs, edges, marker IDs and final escape definitions.
3. Define ResourceService, InventoryService, CraftingService and ShelterService atomic transaction semantics as one cross-service operation model.
4. Define ThreatService ability/action contracts, counterplay and map-specific kits.
5. Author server-side interaction adapter and stable interaction ID policy.

### P2 — Player experience and operations
1. Complete client role reveal, lobby, HUD, objective, inventory, crafting, shelter, threat controls, camera, input, audio, animation and accessibility design.
2. Define analytics event dictionary, privacy classes, retention and operational recovery.
3. Define product catalog governance, support workflow, refund policy, feature kill switches and rollback records.

## 12. Future ideas register

These are future proposals, not V1 commitments:
- A match incident timeline linking arrival, profile readiness, role commit, objectives, result, reward and per-player return.
- A generated service dependency/readiness matrix sourced from contract metadata.
- A map-manifest authoring catalog that compiles to the current Roblox Instance/attribute contract.
- A sanitized operations explorer keyed by MatchId, UserId, OperationId and PurchaseId.
- A versioned reward definition simulator before any reward values are approved.
- A replay-safe highlight event format that never exposes hidden survivor positions.
- Map-specific threat telegraph libraries with matching visual, audio, haptic and accessibility cues.
- A first-session role comprehension path that works without voice chat.
- A cosmetic-only identity collection with clear earnable/premium parity boundaries.
- A creator-safe post-match recap template based on immutable aggregate events.

## 13. Status

- [x] Latest source branch and tracked Lua inventory refreshed.
- [x] Actual MatchPlace bootstrap compared with service constructors.
- [x] Consumer-before-producer event ordering identified.
- [x] Departed-player reward/profile-session conflict identified.
- [x] MatchBackend/MatchRecordRepository ownership conflict documented.
- [x] MapLoader and ObjectiveService content schema reconciled at design level.
- [x] Current official Roblox Discovery and Replay evidence incorporated.
- [ ] Owner decisions on reward/disconnect/recovery policies.
- [ ] MatchPlace, match record, reward and return contracts reconciled.
- [ ] Map manifests and gameplay catalogs completed.
- [ ] Implementation separately authorized.
- [ ] Verification separately authorized.
- [ ] Production approval.

Ruined Season — One match owner, one durable outcome, one recoverable reward per player.


---

## Deeper source reconciliation — durable reward, roster loss and result ordering (2026-12-26)

See [[Disconnected Reward Outbox and Profile Reconciliation Design]] for the complete proposed protocol.

New verified details:
- MatchRuntimeService does not handle PlayerRemoving before `_started`; a departure after roster completion but before profile readiness can strand startup.
- The current MatchService → RewardService call supplies a mutable snapshot, not a finalized MatchResultsService result.
- PlayerDataService's duplicate reward transaction path checks transaction type but not the original grant payload. Stable identity must include RewardDefinitionVersion and a canonical payload fingerprint; a changed payload is Conflict.
- PlayerDataService has no explicit per-user serialized request queue across concurrent callers. Current Roblox player-data guidance recommends ordered per-key requests, bounded retries and jitter.

Canonical proposed V1 design: MatchResultsRepository owns one per-MatchId aggregate containing immutable Result + RewardPlan + GrantDeliveryLedger + ReturnLedger. RewardService dispatches grants from that ledger and applies each through PlayerDataService under the current profile lease; MatchResultsRepository acknowledges Applied only after profile-side confirmation. A separate RewardOutboxRepository is a future non-authoritative materialization/scaling option only, not a second V1 authority. See [[Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]].

Recommended MatchPlace order: construct all dependencies; start profile-session, MatchResultsRepository grant-delivery and runtime consumers; start monetization; start MatchArrivalService last. Shutdown preserves durable Result/RewardPlan/GrantDeliveryLedger/ReturnLedger obligations, drains receipts and safely hands off pending grants/returns before profile release. Owner policies for pre-start roster loss, partial roster, disconnect outcome, return fallback and retention remain unresolved.

Current platform research is expanded in source [Research/51](https://github.com/enginejank-arch/Afterlife/blob/main/Research/51%20-%20AFTERLIFE%20Durable%20Reward%20Outbox%20and%20MatchPlace%20Lifecycle%20Reconciliation.md). No Lua source, tests or runtime artifacts were changed or executed.


---

## MatchPlace lifecycle source addendum — 2026-12-26

Direct source review confirms the current MatchPlace bootstrap constructs only MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. It does not construct or start the full gameplay dependency graph.

A critical event-order fact is now recorded: MatchArrivalService fires RosterCompleted inside the final arrival handler before Start() fires PlayerAdmitted for that same player. Therefore MatchRuntimeService must subscribe to RosterCompleted and ProfileLoaded, and PlayerProfileSessionService must subscribe to PlayerAdmitted, before MatchArrivalService.Start() is called.

MatchRuntimeService currently handles PlayerRemoving only after _started. A locked-roster departure during profile loading can leave _allProfilesLoaded false indefinitely. The recommended conservative policy is RosterLossPending and abort-to-return; reduced-roster continuation requires a new durable roster revision.

Source Research/67 provides the full composition graph, consumer-before-producer start order, immutable result/grant/return sequence and one shutdown coordinator design.


---

## OD-063 / OD-064 V1 map and minimum-roster update — 2026-12-27

The prior discovery/onboarding wording referred to a two-map asymmetric fantasy. OD-063 now approves five dedicated map/threat combinations across two pillars: three embodied hunters and two environment controllers. Discovery metadata, onboarding and match previews must explain both pillar fantasies and identify the selected map/controller accurately.

OD-064 requires every map to support one Survivor + one human-controlled controller. This changes lobby capacity, role assignment, MatchPlace admission, objective graph assumptions, map loading, UI readiness and disconnect/outcome behavior. The current lobby source still enforces an eight-player minimum and current map services recognize only two maps; this is a product/source mismatch, not a completed implementation.

See [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]] and [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]].


---

## Global matchmaking to MatchPlace handoff cross-reference — 2026-12-27

The MatchPlace admission/runtime barrier begins only after a queue allocator has committed an immutable roster and the source transfer backend has issued the corresponding transfer. The reviewed global queue source currently stops at admission/repository primitives: no worker is wired to select groups, lock whole parties, commit a cohort, drain dispatch outbox or bridge the resulting group transfer to MatchCoordinator.

The current MatchPlace source branch also does not construct MatchRuntimeService or the full gameplay/results/reward/return composition. Thus two distinct gates must not be collapsed into one:

1. **Lobby queue/dispatch gate:** queue admission → worker lease → deterministic whole-party selection → source locks → reservation commit → durable dispatch → transfer.
2. **MatchPlace runtime gate:** trusted arrival → complete durable roster → all profile leases → versioned map/role/gameplay initialization → authoritative Active state.

No client should render the active match HUD or enable gameplay before the second gate is satisfied. See [[Production/Ruined Season Model and Animation Production/Research Addendum - Global Matchmaking Queue Dispatch and Match Client State Integration]] and [[Production/Ruined Season Model and Animation Production/Research Addendum - MatchPlace Composition Event Ordering Canonical State and Service Ownership]].


---

## Queue worker prototype versus current PartyService integration — 2026-12-27

A composed queue worker and dispatch service exists on the separate `codex/rs-durable-matchmaking-queue-v5` branch, but its admission/role schema treats the entire locked lobby as one ticket and permits any roster member to be Threat. It is not compatible with the newer PartyService schema-v2 queue, where 2–3 member premade groups are SurvivorOnly and solos are the only ControllerOrSurvivor candidates.

The current party-aware branch still lacks a worker/dispatch consumer for its BeginReservation → source group lock/ack → CommitReservation → dispatch/unlock outbox protocol. The worker should be ported as a deliberate new implementation against schema v2, not cherry-picked as v5 source.

Even v5's MatchPlaceBootstrap does not construct MatchRuntimeService, MatchService, MapLoader, ObjectiveService or the full result/reward/return graph. Its queue MatchArrivalService can emit RosterCompleted, but the bootstrap has no gameplay consumer. Queue completion and playable MatchPlace readiness remain separate gates.

See [[Production/Ruined Season Model and Animation Production/Research Addendum - Queue Worker Branch Reconciliation Party Eligibility Completion Outbox and Storage Scaling]] for exact branch comparison, v5 CI evidence, source completion-notification gap, duplicate dispatch risk and the v2 integration target.


---

## OD-067 composite transfer branch — full MatchPlace consumer is composed, but role parity is broken — 27 December 2026

A newer composite queue branch now starts MatchRuntimeService before MatchArrivalService and constructs the gameplay, results, rewards and return graph. This corrects the earlier missing MatchPlace RosterCompleted consumer in the older queue prototypes.

However, static source inspection found a fatal handoff defect: MatchService passes roleEligibilityByUserId into RoleService, which properly excludes SurvivorOnly Party members from Threat candidacy, but RoleService then only emits assignments for candidateUserIds. Those omitted Party members are not spawned by MapLoader and are omitted from the ObjectiveService survivor roster. MatchService then rejects the full roster as InvalidRoleAssignments. Full MatchPlace composition is not operational until assignments include all players while Threat selection remains restricted to solo candidates.

Other composite queue blockers include global dispatch outbox claims before source-server validation, no retry path for per-player InitFailed, 24-hour compaction of Dispatched-but-unresolved reservations and incomplete VersionBundle enforcement. See [[Production/Ruined Season Model and Animation Production/Research Addendum - Composite Queue Service Cross Server Dispatch Role Assignment Partial Arrival and Map Version Gates]].

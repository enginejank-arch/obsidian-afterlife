# Ruined Season — P0-D MatchPlace Exact Constructor, Dependency and Readiness Reconciliation

**Date:** 26 December 2026  
**Status:** Source-aligned composition design; proposed, owner approval pending  
**Source baseline:** MatchPlaceBootstrap and current server service constructors on main  
**Execution boundary:** Vault-only design/documentation. No game source edits, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Current MatchPlace composition truth

The current MatchPlaceBootstrap constructs and starts only:
- MatchBackend;
- PlayerDataService;
- MatchArrivalService;
- PlayerProfileSessionService;
- MonetizationService.

Startup order in source:
1. Construct MatchBackend.
2. Construct PlayerDataService.
3. Construct MatchArrivalService using MatchBackend facade.
4. Construct and start PlayerProfileSessionService, subscribing to PlayerAdmitted.
5. Construct and start MonetizationService.
6. Start MatchArrivalService last.

This correctly places the profile-session PlayerAdmitted consumer before arrival production. It does not construct/start MatchRuntimeService or the gameplay dependency graph. The current cleanup destroys MonetizationService, ProfileSessionService, ArrivalService, PlayerDataService and MatchBackend; no gameplay/result/outbox/return/shutdown coordinator exists in the bootstrap.

## 2. Exact constructor matrix — existing source modules

The table records actual current source constructor requirements, not guesses.

| Module | Current constructor inputs | Current source status | Target composition role |
|---|---|---|---|
| MatchBackend | TeleportService, Players, HttpService, DataStoreService, Config; optional Clock/Logger | Exists; directly owns DataStore today | Stable transfer facade; future injected private MatchRecordRepository |
| PlayerDataService | Players, DataStoreService; optional Clock, JobId, lease config | Exists | Sole profile writer |
| MatchArrivalService | Players, Backend, PrivateServerId, PlaceId, ExpectedPlaceId, ExpectedSourcePlaceId, ExpectedGameId, retry settings | Exists | Destination admission producer |
| PlayerProfileSessionService | Players, PlayerDataService, Mode="Match", MatchArrivalService | Exists | Profile loading after PlayerAdmitted |
| MonetizationService | MarketplaceService, Players, PlayerDataService, ProfileSessionService, ProductCatalog, GamePassCatalog | Exists | One receipt/entitlement owner if purchases are supported in this place |
| RoleHistoryStore | DataStoreService; optional Clock | Exists | Persistent role fairness history |
| RoleService | Players, Config, HistoryStore; optional Clock/Random | Exists | Match role assignment |
| MapLoader | ServerStorage, Workspace; optional TemplateFolderName | Exists | Server-owned map template validation/load/cleanup |
| ObjectiveService | Players, MapLoader, RoleService; optional Clock | Exists | Objective graph/progress |
| RewardService | PlayerDataService, RewardPolicy | Exists | Legacy match reward orchestrator; policy module absent |
| MatchService | Players, Config, RoleService, MapLoader, ObjectiveService, RewardService, DisconnectPolicy function; optional Clock | Exists | Match phase/outcome owner |
| MatchRuntimeService | Players, MatchArrivalService, ProfileSessionService, MatchService | Exists | Roster/profile readiness and start coordinator |

Important: the MatchRuntimeService API contract now describes MatchResultsService, ReturnToHubCoordinator and ShutdownCoordinator dependencies, but the current source constructor accepts only the four dependencies above. That is an explicit source/contract version mismatch; do not silently pass unsupported fields and assume they are consumed.

## 3. Exact constructor and contract mismatches

### 3.1 MatchBackend / repository
Source MatchBackend still requires DataStoreService and constructs its own store. The proposed MatchBackend contract requires MatchRecordRepository. No repository source module exists. P0-A specifies the compatibility-preserving facade extraction.

### 3.2 MatchService policy shape
Current MatchService source asserts DisconnectPolicy is a function and stores it as a callback. The current MatchService contract's later policy revision defines a versioned DisconnectPolicy object with Evaluate(snapshot, disconnectEvent, policyVersion). These are not interchangeable. Finalize one interface before any source change. SurvivorVictoryPolicy is also a required explicit policy in the later contract but is not a current source constructor dependency.

### 3.3 RewardService/result shape
Current RewardService source requires PlayerDataService and RewardPolicy, and exposes AwardMatchRewards(matchId, outcome, matchSnapshot). Current later contracts require immutable finalized result, versioned RewardPlan, durable reward outbox and profile-side fingerprinted grant API. RewardPolicy source module and outbox/result modules are absent. Do not treat the current method as satisfying the future immutable-result contract.

### 3.4 MatchRuntimeService lifecycle dependencies
Current source runtime only waits for RosterCompleted and ProfileLoaded and then calls MatchService.InitializeMatch/StartMatch. The later contract adds result, return and shutdown coordination plus pre-start abort/recovery. Those dependencies and lifecycle methods are not in the current source constructor.

### 3.5 Missing runtime services
No source modules exist for InventoryService, ResourceService, CraftingService, ShelterService, ThreatService, CombatService, SurvivorStateService, EscapeCoordinator, MatchResultsRepository, MatchResultsService, ReturnToHubCoordinator, ShutdownCoordinator or trusted world-interaction adapters.

## 4. Proposed dependency graph

This graph is a construction plan, not a final constructor signature for missing modules.

### Layer A — platform and persistence primitives
- Roblox services: Players, ServerStorage, Workspace, DataStoreService, TeleportService, HttpService, MarketplaceService.
- Config validation and server clock.
- MatchRecordRepository (missing source; private persistence owner after P0-A).
- PlayerDataService (existing profile persistence primitive).
- RoleHistoryStore (existing persistent role history).

### Layer B — transfer and profile boundaries
- MatchBackend (existing public facade; inject repository after separate authorization).
- MatchArrivalService (existing; calls MatchBackend only).
- PlayerProfileSessionService (existing; subscribes to PlayerAdmitted).
- MonetizationService (existing; only if purchase/receipt processing is enabled in this place).

### Layer C — match domain foundations
- MapLoader (existing).
- RoleService (existing; depends on RoleHistoryStore).
- InventoryService (missing).
- ObjectiveService (existing; depends on MapLoader and RoleService).
- ResourceService (missing; depends on match/map context and InventoryService).
- CraftingService (missing; depends on immutable MatchContext, InventoryService and recipe catalog).
- ShelterService (missing; depends on immutable MatchContext/map manifest and InventoryService; optional Objective event adapter).
- ThreatService (missing; depends on match context, RoleService, MapLoader, Config/Clock and approved ability definitions).
- CombatService (missing; owns character damage/effect state).
- SurvivorStateService (missing; owns canonical per-player participation state).
- EscapeCoordinator (missing; coordinates trusted individual escape with ObjectiveService and SurvivorStateService).

### Layer D — outcome, rewards and return
- RewardPolicy (missing; explicit versioned owner-approved policy).
- DisconnectPolicy (missing; explicit versioned owner-approved policy).
- SurvivorVictoryPolicy (missing; explicit versioned owner-approved policy).
- MatchService (existing; phase/outcome owner, but policy interface and service integrations require reconciliation).
- MatchResultsService (missing; immutable result owner).
- MatchResultsRepository (missing; canonical Result + RewardPlan + GrantDeliveryLedger + ReturnLedger aggregate).
- RewardService (existing legacy orchestrator; must be reconciled to immutable result/outbox design).
- ReturnToHubCoordinator (missing; per-player return obligations through transfer facade).
- ShutdownCoordinator (missing; one bounded drain owner).

### Layer E — readiness coordinator
- MatchRuntimeService (existing but incomplete) becomes the lifecycle coordinator.
- It consumes durable roster completion, per-player admission, profile-loaded events and domain readiness acknowledgements.
- It commits Active only after every required service is Ready for the exact MatchId and context revision.
- It routes pre-start departure/failure to explicit abort/return recovery and active departures to MatchService/SurvivorStateService policy.

Do not make MatchService a second owner of inventory, combat, participant states or map context. It consumes snapshots/events from those owners and remains sole phase/winner authority.

## 5. Consumer-before-producer startup order

All dependencies must be constructed before any producer is started.

Proposed order:
1. Validate config, place identity and reserved-server identity; create duplicate-runtime guard.
2. Construct persistence primitives and MatchRecordRepository.
3. Construct MatchBackend facade and PlayerDataService.
4. Construct MatchArrivalService with MatchBackend.
5. Construct PlayerProfileSessionService with PlayerDataService and MatchArrivalService.
6. Construct RoleHistoryStore, RoleService, MapLoader and all gameplay services with shared instances.
7. Construct policy objects and result/reward/outbox/return/shutdown services after their contracts are finalized.
8. Construct MatchService with the exact approved policy interface and all required domain adapters.
9. Construct MatchRuntimeService with the complete lifecycle graph.
10. Start PlayerProfileSessionService so it subscribes to PlayerAdmitted.
11. Start RewardService's ProfileLoaded grant dispatcher and MatchResultsRepository result/return recovery consumers.
12. Start MatchRuntimeService so it subscribes to RosterCompleted, ProfileLoaded and PlayerRemoving, including pre-start departures.
13. Start MonetizationService only after profile/receipt ownership is ready and only if this place supports purchase/receipt processing.
14. Start other domain event consumers/readiness adapters.
15. Start MatchArrivalService last.

The current final-arrival event order is RosterCompleted before PlayerAdmitted for that player. This is safe only if the runtime treats the events as separate facts and waits for the later ProfileLoaded acknowledgement.

## 6. Readiness barriers

Each required service must acknowledge:
- MatchId;
- MapId/MapVersion;
- ConfigVersion;
- RosterRevision;
- service schema/catalog version;
- status Ready/Pending/Failed;
- stable reason code;
- context revision.

Ready is valid only for the exact current MatchId and context revision. A stale acknowledgement cannot satisfy a newer initialization.

### Gate A — Transfer roster complete
- MatchArrivalService has durable Accepted state for every member of the locked roster under the approved arrival policy.
- No player may enter gameplay before admission.
- TeleportData is only a lookup hint.

### Gate B — Profile ready
- Every exact roster Player instance is admitted.
- Every matching profile session is loaded under the current lease.
- No duplicate/foreign profile session exists.
- Pending profile loads keep match start closed.

### Gate C — Map and domain initialized
- MapLoader validates and loads the exact MapId/MapVersion template.
- ObjectiveService validates the objective graph and binds roster.
- RoleService assigns exactly one threat and remaining survivors.
- InventoryService initializes every admitted participant.
- Resource/Shelter/Crafting/Threat/Combat/Survivor/Escape services initialize against the same immutable context.
- Every required marker/catalog reference resolves.
- No required service may be silently downgraded to optional.

### Gate D — Result/reward/return recovery ready
- Result repository and reward outbox are available for durable obligations.
- Return coordinator is constructed and recovery consumers are subscribed.
- Policy versions are explicit and owner-approved.
- Shutdown coordinator owns the drain plan.

### Gate E — Active commit
- All required readiness acknowledgements match the same MatchId/context revision.
- All exact roster participants remain connected and profile-ready.
- MatchService initializes and commits Active only once.
- Client presentation may show Active only after server commit.

## 7. Pre-start roster loss and asynchronous cancellation

Current MatchRuntimeService subscribes to PlayerRemoving only after _started becomes true. A roster member leaving after RosterCompleted but before all profiles load can leave _allProfilesLoaded false indefinitely.

Required future design:
- Subscribe to PlayerRemoving before MatchArrivalService starts.
- Track participant state per exact Player instance and UserId.
- Before Active, any locked-roster departure enters PreStartRosterLoss; do not silently shrink the roster.
- Preserve an immutable abort/return obligation and require the approved policy for rejoin/grace/reduced roster.
- Use lifecycle generation/cancellation token for every yielding initialization stage.
- Revalidate roster and profile lease after each yielding call and immediately before Active commit.
- Destroy/Abort invalidates stale tasks; late completion cannot start the match.
- Do not kick the roster as a substitute for durable abort/return recovery.

The existing contract's AbortLockedRoster recommendation is not owner-approved until explicitly accepted.

## 8. Failure cleanup and shutdown

### Startup failure
- Stop new admissions.
- Keep all unadmitted players out of gameplay.
- Preserve transfer and profile records.
- Cancel startup generation.
- Destroy only successfully constructed instances, in reverse dependency order.
- If any player has been admitted, create/reconcile the approved abort and per-player return obligations before cleanup.
- Do not report operational readiness or silently discard a pending result/reward/return.

### Shutdown
One ShutdownCoordinator:
1. Enters Draining and freezes new match/economy actions.
2. Stops new arrivals/admissions.
3. Stops new gameplay mutations and captures the current authoritative snapshots.
4. Preserves immutable results, reward outbox and return obligations.
5. Drains per-user profile queues and receipt work within an approved bounded budget.
6. Releases only matching profile lease tokens.
7. Destroys runtime/domain services and map instances in reverse dependency order.
8. Preserves all Pending/Unknown durable records for recovery.

The current bootstrap's cleanup callback does not provide this full lifecycle.

## 9. Exact contract/source gaps to close

- MatchRuntimeService constructor and API must match its expanded contract dependencies.
- MatchService's source DisconnectPolicy function must be reconciled with the versioned policy object contract.
- SurvivorVictoryPolicy must be explicit and owner-approved.
- RewardService legacy AwardMatchRewards must be replaced by immutable result + durable outbox handshake under separate implementation authorization.
- MatchPlaceBootstrap contract must list all shared service instances and one lifecycle owner.
- Missing gameplay services need final constructor and readiness contracts before implementation.
- Map templates and server-only marker folders must exist before Gate C can pass.
- MatchRecordRepository must be the single durable transfer writer; MatchArrivalService remains a facade consumer.
- RosterCompleted must be replayable/queryable or runtime subscription must be guaranteed before producer start.

## 10. Future ideas

- Dependency graph generated from constructor schemas and contract dependencies.
- Startup readiness dashboard with per-service MatchId/context revision and reason codes.
- Lifecycle generation trace for initialization, abort and shutdown.
- Pre-start participant timeline for admission/profile/departure/return.
- One reverse-order cleanup registry derived from ownership rather than a handwritten list.
- Recovery queue view for outbox, receipts, result and return obligations.
- Contract drift report comparing source constructor asserts to API contract dependencies.

## 11. Owner decisions still open

- Approve or revise AbortLockedRoster.
- Reconnect/grace behavior before Active.
- Reduced-roster continuation policy (not assumed).
- Exact required/optional service list per map.
- Policy object interface and version governance.
- MatchRuntimeService constructor extension and shutdown ownership.
- Place-specific receipt handler/purchase surface.
- Shutdown and queue budgets.
- Player-facing recovery/return destination.

## 12. Status

- [x] Current MatchPlaceBootstrap source construction/start/cleanup read.
- [x] Existing source constructor requirements inventoried.
- [x] Existing MatchRuntimeService and MatchService dependency gaps recorded.
- [x] Missing gameplay/result/return services distinguished from existing modules.
- [x] Consumer-before-producer order and final-arrival event order recorded.
- [x] Readiness gates and pre-start roster-loss issue mapped.
- [x] Failure cleanup/shutdown ownership proposed.
- [ ] Owner approval of policies and service requirements.
- [ ] MatchPlaceBootstrap/MatchRuntimeService/MatchService contracts reconciled.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

**No game source files were modified. No tests, Studio/runtime execution, publishing, deployment or playtesting occurred.**


## Result/reward/return aggregate owner correction — 26 December 2026

Use MatchResultsRepository as the single durable owner of Result + RewardPlan + GrantDeliveryLedger + ReturnLedger. Do not construct a separate authoritative RewardOutboxRepository in the V1 graph. The separate outbox document is a future alternative only. MatchRecordRepository remains the initial Lobby-to-Match transfer owner. Return transport remains a separate adapter/facade design decision; see [[2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]].


## Additional required service owners — 26 December 2026

The source-aligned graph also includes the existing proposed [[../API Contracts/MapHazardService - API Contract]] as the sole environmental state owner, [[../API Contracts/TrustedInteractionAdapter - API Contract]] as the client/world interaction trust boundary and [[../API Contracts/PingService - API Contract]] for voice-independent team pings if enabled by the map manifest. They remain missing source modules. A generic UseItemCoordinator is not authorized until item-use effects and their domain owners are approved; remote protocol ItemUse must fail closed without a registered definition.


## Role history/profile ownership clarification — 26 December 2026

RoleHistoryStore is a separate fairness persistence domain, not a PlayerDataService profile subrecord. MatchPlace constructs one RoleHistoryStore and injects it into RoleService; PlayerProfileSessionService/PlayerDataService do not own or release it. See [[../API Contracts/RoleHistoryStore - API Contract]] and [[2026-12-26 P0-B Role History Persistence Ownership Reconciliation]].


## Player profile session adapter contract follow-on

See [[../API Contracts/PlayerProfileSessionService - API Contract]]. The adapter must start before MatchArrivalService, after MatchRuntimeService and RewardService have subscribed to ProfileLoaded. PlayerRemoving must mark departure and drain the exact per-user queue before lease release; no direct race with ShutdownCoordinator.


## MatchRuntimeService source audit cross-reference

See [[../API Contracts/MatchRuntimeService - API Contract]] revision 1.2 for exact current source gaps: pre-start PlayerRemoving is not handled, retries are hard-coded at five seconds, permanent failure is Kick-only, Destroy does not invalidate a lifecycle generation or clean partial initialization, and async startup does not revalidate before Active commit. These are static findings, not runtime-tested failures.


## Owner approval reconciliation — 27 December 2026

The following lifecycle principles are owner-approved and supersede the earlier blanket “owner approval of policies” status:

- **OD-005/OD-060/OD-064:** MatchPlace admission must accept the exact two-player floor (one Survivor + one human-controlled map Threat Controller), preserve the intended roster, and support scale-up beyond that floor. A reduced roster is not silently permitted. Exact maximum and role scaling remain TBD.
- **OD-022:** a Threat Controller disconnect receives a grace period, then an explicit forfeit if the controller does not return; no automatic AI replacement in V1.
- **OD-023:** a Survivor may rejoin only through fresh server-verified MatchReconnect admission and a valid profile lease; terminal outcomes cannot be reversed.
- **OD-013/OD-014/OD-015/OD-017:** result/reward/return recovery uses the single MatchResultsRepository aggregate and independent per-player return obligations; pending rewards do not strand other returns.
- **OD-018/OD-019:** ShutdownCoordinator is the single shutdown owner, with bounded/configurable drain budgets and unresolved work preserved.

Still open are exact required/optional service lists per map, concrete policy interfaces/version governance, constructor signatures, exact pre-Active reconnect/grace parameters, receipt surfaces per place and numeric operational budgets. These are contract/parameter reconciliation items, not grounds to reverse the approved policy boundaries. No source implementation or verification is implied.


## Five-map / lifecycle branch stack re-audit — 27 December 2026

See [[../Research/2026-12-27 Ruined Season Match Lifecycle Causality Admission Recovery and Branch Stack Audit]].

The broad PR #14 draft now constructs the basic MatchPlace gameplay graph and starts MatchRuntimeService before MatchArrivalService. This is a useful partial composition, but it is not the complete target graph: the old runtime still misses pre-start loss/abort-return, and the PR #14 branch does not compose MatchResultsRepository/MatchResultsService/ReturnToHubCoordinator/ShutdownCoordinator. It retains legacy RewardService and requires RewardPolicy/DisconnectPolicy modules not supplied by that patch. All five maps remain RuntimeReady=false.

The separate matchmaking-v4 branch improves the lobby 1–24 / match 2–12 bounds and adds pre-start roster invalidation, but LobbyService/MapVoteService still support only two maps, and the new RosterInvalidated event has no durable abort/return consumer. PR #18/#19 and PR #27/#28 are separate draft stacks. No one branch currently proves the full integrated lifecycle.

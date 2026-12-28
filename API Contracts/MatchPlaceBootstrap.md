Ruined Season — MatchPlaceBootstrap API Contract

Module: MatchPlaceBootstrap.server.lua
System: MatchPlace startup and admission lifecycle
Version: 1.0
Status: Owner-approved OD-060/OD-070 admission constraints incorporated; source composition and Studio verification pending
Depends on: MatchRecordRepository.lua, MatchBackend.lua, MatchArrivalService.lua, MatchService.lua, RoleService.lua, MapLoader.lua

---

1. Purpose

"MatchPlaceBootstrap.server.lua" is the server startup entry point for the reserved Ruined Season MatchPlace.

It constructs the destination-side record and admission services, validates the reserved-server environment, registers player lifecycle handlers, and ensures that no player enters active match gameplay before MatchArrivalService accepts them.

It does not implement lobby matchmaking, teleport initiation, map gameplay, role assignment, or player progression.

---

2. Ownership

MatchPlaceBootstrap owns:

- MatchPlace startup and shutdown.
- Configuration validation.
- Shared destination-side service construction.
- PlayerAdded and PlayerRemoving connection lifecycle.
- Admission-to-runtime handoff.
- Startup failure handling.
- Prevention of gameplay activation before admission.

MatchRecordRepository owns durable initial Lobby-to-Match transfer records and arrival writes. MatchBackend is the public facade over that repository in each server process.

MatchArrivalService owns destination admission decisions and requests durable record reads/writes through MatchBackend; it does not call MatchRecordRepository directly.

MatchService owns match phases, timers, match-level outcome policy and lifecycle. MatchResultsService owns immutable result finalization and the result aggregate. RoleService owns role assignment; MapLoader and gameplay services own map and objective execution.

MatchBackend is the public transfer facade in both places: LobbyPlace uses it for source-side preparation/launch/reconciliation, while MatchPlace uses it for destination-side durable record lookup and arrival recording. MatchArrivalService consumes the facade.

---

3. Required Configuration

The bootstrap must require explicit configuration:

- Experience GameId.
- LobbyPlaceId.
- MatchPlaceId.
- Approved source PlaceId allowlist.
- Expected place-access policy.
- MatchRecordRepository DataStore name and scope.
- MatchBackend server-side facade configuration and repository injection.
- Match record schema version.
- Supported map identifiers.
- Logging and privacy policy.
- MatchService configuration.
- MapLoader registry and manifest configuration.

No production PlaceId, DataStore name, or credential may be invented.

The configured MatchPlaceId must match game.PlaceId at runtime.

---

4. Environment Validation

Before gameplay initialization, the bootstrap must validate:

- Current game.PlaceId matches configured MatchPlaceId.
- Current game.GameId matches configured experience.
- game.PrivateServerId is non-empty.
- game.PrivateServerOwnerId equals 0, indicating a reserved server.
- Required modules and configuration are valid.

A public server or player-owned VIP server must not be treated as a valid reserved match destination.

A valid reserved-server environment does not by itself authorize any player; every player still requires MatchArrivalService validation.

---

5. Construction Order

The intended startup sequence is:

1. Load and validate server-only ModuleScripts.
2. Validate MatchPlace configuration and current environment.
3. Construct one MatchRecordRepository using the same durable record schema as LobbyPlace.
4. Construct one MatchBackend facade with the repository injected.
5. Construct one MatchArrivalService using the MatchBackend facade.
6. Construct one RoleService.
7. Construct one MapLoader using validated map manifests.
8. Construct one MatchService using the shared RoleService and MapLoader in a non-active state.
9. Connect Players.PlayerAdded and Players.PlayerRemoving handlers.
10. Process players already present after handlers are connected.
11. Begin per-player admission.
12. Accumulate only durably accepted roster members in server memory.
13. Initialize MatchService only after the authoritative transfer-completion policy is satisfied.
14. Keep the match inactive until the approved roster/partial-arrival policy permits match start.

The startup process must be idempotent and must not create duplicate event connections or service instances.

---

6. Player Admission Handoff

For each Player:

1. Keep the player outside active gameplay.
2. Call MatchArrivalService:ValidateAndRecordArrival(player).
3. If Accepted, add the player to the bootstrap's temporary admitted-player set. Do not start gameplay or assign a role yet.
4. If Pending, keep the player unadmitted and follow the bounded repository recovery policy.
5. If Rejected, do not add the player to the active roster and invoke the approved rejection/recovery route.
6. Never trust client requests to bypass this flow.

MatchService must not initialize from a roster that bypasses MatchArrivalService and the durable transfer-completion policy.

---

7. Match Activation Gate

MatchService must remain uninitialized until the authoritative transfer policy is satisfied.

Required conditions:

- The MatchId and TransferId are canonical.
- The current server matches the durable ReservedServerId.
- All admitted players are members of the authoritative roster.
- Arrival state has been recorded durably.
- The approved roster-completion policy has been satisfied.
- The match configuration and selected MapId are valid.

OD-060 supersedes this historical note. The upstream matchmaking service may dispatch any valid 2–12 roster with exactly one human Threat Controller and 1–11 Survivors. A valid full 12-player roster starts immediately; at the approximately 30-second fill-window expiry, an available valid roster of at least 2 starts. MatchPlace validates the committed roster; it does not run a second matchmaking fill window.

---

8. Player Removal

When a player leaves during admission or an active match:

- Notify MatchArrivalService and MatchService through their documented public APIs.
- Preserve the durable fact that the player arrived.
- Record departure state separately from arrival state.
- Do not delete the player's roster entry.
- Do not mark the entire transfer completed or failed because one player left.
- Ensure repeated PlayerRemoving handling is safe.

MatchService owns match-lifecycle consequences of an admitted player's departure; gameplay-specific behavior remains with the relevant gameplay service.

---

9. Startup and Repository Failure

If required modules, configuration, reserved-server identity, or repository access cannot be validated:

- Do not initialize or start MatchService.
- Do not admit players.
- Do not load the active map for unvalidated players.
- Preserve existing durable records.
- Log only sanitized diagnostic information.
- Return a stable Pending/Rejected operational state as appropriate.

A temporary DataStore outage must not be treated as proof that a player is unauthorized or that a match record does not exist.

The exact player-facing waiting, timeout, return-to-lobby and support experience remains an open product/operations decision.

---

10. Shutdown

The bootstrap must:

- Stop new admission work.
- Disconnect owned event connections.
- Ask MatchService to stop according to its lifecycle contract.
- Preserve durable match and arrival records.
- Destroy MatchArrivalService, MatchBackend and MatchRecordRepository resources in reverse dependency order.
- Never delete unresolved transfer records.
- Never mark the transfer complete merely because the server is shutting down.

The platform may terminate a server without graceful shutdown; durable records must remain sufficient for source-side reconciliation.

---

11. Security and Place Access

- MatchPlace scripts and authoritative assets remain server-only until needed.
- Configure secure place access for restricted match subplaces in Creator Dashboard.
- Maintain an explicit approved source PlaceId allowlist.
- Validate every player even when secure place access is enabled.
- Never expose StartToken, AttemptKey, private record keys or internal routing metadata to clients.
- Never rely on teleport data alone for authorization.

Secure place access reduces direct subplace entry risk but does not replace server-side admission checks.

---

12. Required Future Verification

Release requirements must eventually cover:

- Invalid place configuration.
- Public server rejection.
- VIP server rejection.
- Reserved server identity validation.
- Duplicate initialization.
- PlayerAdded race handling.
- Existing players at startup.
- Admission pending and rejection paths.
- No gameplay activation before acceptance.
- Repository outage behavior.
- MatchService initialization with the finalized admitted roster.
- PlayerRemoving during admission.
- Server shutdown with pending arrivals.
- Recovery after abrupt server termination.
- Secure place access configuration.

No tests or playtests were performed during this design-only session.

---

13. Implementation Status

- [x] MatchPlace startup ownership documented.
- [x] Reserved-server environment checks specified.
- [x] Admission-locked startup specified.
- [x] Repository and arrival service dependency specified.
- [x] MatchService/RoleService ownership sequence specified.
- [x] MapLoader construction dependency specified.
- [x] Player lifecycle and shutdown boundaries specified.
- [ ] MatchService integration finalized.
- [ ] MatchPlace configuration finalized.
- [ ] Lua bootstrap authored.
- [ ] Place access settings configured.
- [ ] Verification completed.
- [ ] Approved for production.

---

Ruined Season — MatchPlace Bootstrap


---

## Bootstrap integration addendum — proposed contract 1.1

The gameplay integration and economy contracts require Bootstrap to construct one shared instance of every approved service and inject dependencies without circular construction.

MatchPlaceBootstrap construction must eventually account for:
- MatchRecordRepository
- MatchBackend facade
- MatchArrivalService
- MapLoader
- RoleService
- InventoryService
- ResourceService (contract authored; implementation pending)
- ShelterService (contract authored; implementation pending)
- CraftingService (contract authored; implementation pending)
- ObjectiveService
- ThreatService (contract authored; implementation pending)
- RewardService (contract authored; implementation pending)
- MatchService

The exact order must follow finalized constructor dependencies. Do not instantiate a service whose contract is missing or guess constructor signatures. This addendum records the required future dependency graph, not permission to implement it.

ReceiptHandler and EconomyService belong to the durable player/economy ownership boundary and must have one clearly designated bootstrap owner. Do not register MarketplaceService.ProcessReceipt independently in multiple places.

Bootstrap must not open active gameplay until MatchService confirms the shared readiness protocol. Shutdown must preserve pending durable match, receipt and reward operations for reconciliation.

No implementation or verification was performed.


---

## Bootstrap integration addendum — proposed contract 1.2 (2026-12-26)

The following proposed services and ownership boundaries now exist in the vault:
- PlayerDataService owns persistent player profile sessions and profile-level durable mutations.
- EconomyService owns currency/catalog semantics and delegates profile persistence to PlayerDataService.
- ReceiptHandler is the sole ProcessReceipt callback owner for each running server; no other script or service may overwrite the callback.
- MatchResultsService finalizes immutable Result; pure versioned RewardPolicy calculates the RewardPlan during finalization, and MatchResultsRepository persists it with GrantDeliveryLedger and ReturnLedger. RewardService only delivers persisted GrantDeliveryLedger obligations through PlayerDataService under a valid profile lease; it does not calculate/recalculate rewards or own EconomyService currency policy.
- RoleService uses the separate RoleHistoryStore for persistent threat-fairness history; PlayerDataService remains the profile owner.
- MatchResultsService finalizes immutable match results; ReturnToHubCoordinator owns return orchestration through MatchResultsRepository ReturnLedger and ReturnTransferBackend. Return arrival is verified by ReturnArrivalService in LobbyPlace.

### Proposed LobbyPlace bootstrap responsibilities

The WaitingRoomBootstrap dependency graph must include exactly one shared PlayerDataService, EconomyService and ReceiptHandler lifecycle owner, alongside the existing LobbyPolicy, LobbyService, MatchBackend, MatchCoordinator and WaitingRoomServer instances. Role-history and player profile reads must use that shared profile owner. Receipt processing must not be registered by multiple independent modules.

### Proposed MatchPlace bootstrap responsibilities

MatchPlaceBootstrap must initialize only the profile/economy capabilities actually required in MatchPlace. If developer-product purchases can be initiated or receipts can be delivered in MatchPlace, the place still needs the same single ReceiptHandler ownership policy and PlayerDataService session discipline. If no purchase surface exists there, do not construct redundant purchase UI/logic; preserve one clear callback owner per server process.

### Construction and shutdown constraints

- Final constructor dependencies and initialization order must be reconciled before any implementation.
- One service instance per server process; inject shared instances.
- Do not create separate PlayerDataService sessions for EconomyService, RoleService and ReceiptHandler.
- Do not release a profile session while a critical receipt/reward transaction is pending or uncertain.
- Shutdown must stop new mutations, preserve pending durable operations and release profile ownership only under the approved fencing/recovery policy.
- This addendum does not resolve retention, retry, session lease or shutdown timeout values.

**Status:** Proposed integration design only. No code, tests, Studio execution or deployment were performed.


---

## MatchPlace composition addendum — 2026-12-26

**Status:** Proposed dependency/lifecycle reconciliation; source implementation pending.

Current source MatchPlaceBootstrap constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService only. The following source modules exist but are not yet constructed/started by the bootstrap: RoleHistoryStore, RoleService, MapLoader, ObjectiveService, MatchService and MatchRuntimeService. RewardService exists but requires a missing RewardPolicy. MatchService requires a missing DisconnectPolicy.

Proposed construction graph and lifecycle are documented in [[MatchPlace Composition and Lifecycle Design]]. The critical startup rule is consumer-before-producer:
1. Start PlayerProfileSessionService so it subscribes to PlayerAdmitted.
2. Start MatchRuntimeService so it subscribes to RosterCompleted and ProfileLoaded.
3. Start other adapters only after their dependencies are constructed and profile ownership exists.
4. Start MatchArrivalService last so no admission event can be emitted before consumers are connected.

MatchRuntimeService must wait for every durable roster member to be present and profile-loaded before MatchService.InitializeMatch/StartMatch.

The MatchPlace shutdown design must explicitly address active reward/receipt operations before profile sessions are released. The current profile-session service releases on PlayerRemoving while MatchRuntimeService also routes PlayerRemoving to MatchService; this conflicts with RewardService granting every participant through session-bound PlayerDataService methods. See the lifecycle design for unresolved recovery options.

No reward, disconnect, profile retention, timeout or partial-roster policy is selected here. No source implementation or verification was performed.


---

## Durable reward and pre-start roster lifecycle addendum — 2026-12-26

The proposed composition graph now includes MatchResultsRepository, MatchResultsService, RewardService grant delivery and ReturnToHubCoordinator. The separate RewardOutboxRepository is a future materialization alternative only. Canonical startup and consumer-before-producer order are recorded in [[../Architecture/2026-12-26 P0-D MatchPlace Exact Constructor Dependency and Readiness Reconciliation]] and [[../Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]].

Important correction to readiness coverage: MatchRuntimeService currently forwards PlayerRemoving only after `_started` is true. A roster member leaving after RosterCompleted but before every profile is loaded can leave the runtime waiting indefinitely. Add an explicit pre-start roster-loss state and owner-approved policy; do not silently reduce the roster or invent a timeout.

Required startup: start PlayerProfileSessionService; start RewardService's ProfileLoaded grant dispatcher; start MatchRuntimeService's roster/profile/departure consumers; start MonetizationService after its dependencies; start MatchArrivalService last. The last arrival handler emits RosterCompleted before PlayerAdmitted for that player, so the later ProfileLoaded signal is expected to satisfy the final gate.

Required shutdown: stop new actions/admission, preserve finalized Result, RewardPlan, GrantDeliveryLedger and ReturnLedger obligations, drain receipts and hand off recoverable grants/returns, then release profile leases through the ordered queue and destroy dependencies in reverse order. Exact drain budget, startup fallback and roster-loss behavior remain owner decisions. No implementation or verification performed.


---

## Pre-start roster liveness and fallback addendum — proposed revision 1.3

Current MatchRuntimeService listens to PlayerRemoving only after `_started` becomes true. If a locked roster member departs after RosterCompleted but before all profiles are loaded, the current readiness predicate can remain false indefinitely and no pre-start roster-loss transition is recorded.

Required readiness states:
- AwaitingRoster
- RosterFinalized
- LoadingProfiles
- RosterLossPending
- InitializingWorld
- ReadyToStart
- Starting
- Active
- Aborting
- Returning
- Closed
- RecoveryRequired

On any locked-roster departure before ReadyToStart:
1. Record the exact departed UserId and phase/revision.
2. Freeze automatic match start.
3. Do not silently remove the player from the durable roster.
4. Do not assign a new role or recompute rewards against a changed roster without a new durable roster revision.
5. Distinguish pre-dispatch underfilled matchmaking (OD-060) from post-dispatch roster loss. OD-060 permits a valid 2–12 roster to be dispatched at fill-window expiry; it does not authorize silently shrinking an already-reserved MatchRecord. After dispatch, any roster change requires an explicit repository-committed revision and revalidation of the 2–12 / exactly-one-Threat / 1–11-Survivor rules. Until an owner-approved roster-loss policy is implemented, fail closed rather than start below 2 or invent a replacement role.
6. Preserve profile/reward/return obligations for the departed participant.

The current `_rejectRoster` behavior kicks connected members after non-retryable initialization failure. The future composition should prefer an explicit ReturnToHubCoordinator or reconnectable recovery state rather than dropping players without a safe destination. Exact player messaging and fallback destination remain owner policy.

This is a liveness contract proposal, not an implemented state machine.


---

## Current source ordering and pre-start lifecycle re-audit — Research/86 — 2026-12-26

Current MatchPlaceBootstrap does not construct MatchRuntimeService/MatchService/RoleService/MapLoader/ObjectiveService/RewardService. When these are composed, required order is:
- start PlayerProfileSessionService (subscribes to PlayerAdmitted);
- start MatchRuntimeService (subscribes to RosterCompleted/ProfileLoaded/PlayerRemoving);
- start return/result recovery consumers;
- start MatchArrivalService last (producer).

MatchArrivalService fires RosterCompleted inside HandlePlayerAdded before Start's admit() wrapper fires PlayerAdmitted for the final player. This is safe only if runtime treats RosterCompleted as roster-complete and waits for ProfileLoaded; it must not assume profile readiness.

Current MatchRuntimeService only handles PlayerRemoving after _started. A locked roster member leaving while profiles load leaves _allProfilesLoaded false indefinitely. It has no pre-start abort state, readiness deadline, durable abort result or return-to-hub action. Its async initialization task also needs cancellation/revalidation if roster membership changes or Destroy occurs.

Research/86 recommends AbortLockedRoster as the conservative pre-start policy: freeze, persist AbortedPreStart, create per-player return obligations, do not silently reduce roster. Reconnect grace, timeout values and consolation policy remain owner decisions. No source implementation or testing occurred.


---

## Result/reward/return shutdown handoff — proposed revision 1.3 — 2026-12-26

MatchPlace cleanup is not complete merely because MatchService phase timers reach Closed. Research/88 requires durable immutable Result + RewardPlan + per-player GrantDeliveryLedger + ReturnLedger before releasing match-owned resources. Shutdown coordinator preserves unresolved grants/returns; it must not require every profile grant to be Applied if PlanDurable obligations can be safely handed off.


---

## Exact source constructor and readiness reconciliation — proposed revision 1.4

**Status:** Proposed; owner approval pending.

The current MatchPlaceBootstrap constructs only MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. The exact existing constructor matrix and proposed missing-service graph are documented in [[../Architecture/2026-12-26 P0-D MatchPlace Exact Constructor Dependency and Readiness Reconciliation]].

Required lifecycle order after the full graph is authorized:
1. Construct all shared service instances and policy dependencies.
2. Start PlayerProfileSessionService (PlayerAdmitted consumer).
3. Start MatchResultsRepository GrantDeliveryLedger/ProfileLoaded consumer and result/return recovery consumers.
4. Start MatchRuntimeService (RosterCompleted/ProfileLoaded/PlayerRemoving consumers, including pre-start departure).
5. Start MonetizationService only if the place supports purchases and the single profile/receipt owner is ready.
6. Start MatchArrivalService last.

MatchArrivalService fires RosterCompleted before PlayerAdmitted for the final arriving player. These events represent different milestones. RosterCompleted is not ProfileLoaded or MatchRuntimeReady.

Bootstrap must not construct an incomplete graph and then admit players. Required services/policies/templates fail closed before admission. No service constructor may be guessed; use its finalized API contract. Shutdown and partial-start cleanup are owned by one ShutdownCoordinator after that design is approved.


---

## Profile/receipt/grant-delivery/shutdown ownership addendum — proposed revision 1.5

**Status:** Proposed; owner approval pending.

The MatchPlace bootstrap must construct one shared PlayerDataService/profile-session owner and exactly one receipt callback owner if this place supports purchases. RewardService grant dispatcher and MatchRuntimeService must subscribe to ProfileLoaded before MatchArrivalService starts. ProfileSessionService must not independently race shutdown lease release against pending queue operations.

One ShutdownCoordinator owns the server's persistence-sensitive BindToClose lifecycle. It freezes new work, preserves result/reward/return/receipt/transfer obligations, drains per-user queues within an approved bounded budget and releases only exact LeaseToken/LeaseGeneration ownership. No independent participant may register a competing BindToClose cleanup path.

See [[../API Contracts/ShutdownCoordinator - API Contract]] and [[../API Contracts/MatchResultsRepository - API Contract]].


---

## Unified result/reward/return persistence owner — proposed revision 1.6

**Status:** Proposed; owner approval pending.

Construct one shared MatchResultsRepository as the sole durable owner of the per-MatchId Result + RewardPlan + GrantDeliveryLedger + ReturnLedger aggregate. MatchResultsService, RewardService and ReturnToHubCoordinator receive the same repository instance through public methods. Do not construct a separate authoritative RewardOutboxRepository for the same grant facts in V1.

MatchRecordRepository remains separate and owns initial lobby-to-match transfer records only. A ReturnTransferBackend (or explicitly approved generic transfer facade) handles server-side return teleport transport without owning result/reward/return persistence. Exact constructors and transfer methods require final contract approval before implementation.


---

## Result and return destination services — proposed revision 1.7

**Status:** Proposed; owner approval pending.

The complete MatchPlace graph must construct one MatchResultsRepository shared by MatchResultsService, RewardService and ReturnToHubCoordinator. It must also construct one ReturnTransferBackend transport adapter. LobbyPlace requires a separate ReturnArrivalService that validates return admission through the same MatchResultsRepository aggregate before LobbyService restores membership.

MatchRecordRepository remains the initial lobby-to-match transfer owner only. MatchResultsRepository owns result/reward/return facts. No dual-writer or separate authoritative RewardOutboxRepository is allowed in the proposed V1 graph.


---

## Environmental, interaction and communication service graph — proposed revision 1.8

**Status:** Proposed; owner approval pending.

The complete MatchPlace graph must include:
- MapHazardService as the sole environmental state owner;
- TrustedInteractionAdapter as the validated client/world interaction boundary;
- PingService if voice-independent pings are enabled in the approved manifest;
- ThreatService routes environmental effects to MapHazardService, character effects to CombatService and structure damage to ShelterService.

These modules are absent from current source. A generic UseItemCoordinator is not required until approved item-use definitions exist; no arbitrary item-use remote is enabled by default.


---

## PlayerProfileSessionService lifecycle contract reference — proposed revision 1.9

PlayerProfileSessionService has its own [[PlayerProfileSessionService - API Contract]]. It owns only PlayerAdded/PlayerAdmitted subscription and profile load orchestration; PlayerDataService owns profile leases/data. MatchPlace must start it before MatchArrivalService, after RewardService and MatchRuntimeService have subscribed to ProfileLoaded. PlayerRemoving release must be coordinated through the per-user queue and exact LeaseToken/LeaseGeneration; no independent immediate release may race pending operations or shutdown.


## Source reconciliation addendum — 2026-12-26

Current MatchPlaceBootstrap constructs only MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. It starts ProfileSessionService before MatchArrivalService, correctly allowing the profile service to subscribe to PlayerAdmitted. However, it does not subscribe any consumer to MatchArrivalService.RosterCompleted and does not construct/start MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService, RewardService, results repository, return transfer or threat/survivor/escape gameplay services. Thus current MatchPlace source records arrivals but has no event handoff that composes a gameplay match. Cleanup covers only the five constructed services.

Target dependency order: subscribe the complete-roster lifecycle consumer and all other event consumers before MatchArrivalService:Start; wait for verified complete roster and all profile leases; hold players in non-interactive staging; initialize the complete runtime graph with lifecycle-generation fencing and rollback; activate gameplay only after readiness commits. This is a target, not implemented source. No tests or source changes.


## Source reconciliation addendum — 2026-12-26 (P0-J)

MatchPlaceBootstrap remains incomplete: it constructs backend, player data, arrival, profile-session and monetization services only. It does not construct MatchRuntimeService or the gameplay dependency graph. Startup order currently starts ProfileSessionService before MatchArrivalService (required for PlayerAdmitted), but there is no RosterCompleted consumer because MatchRuntimeService is not composed.

The target composition order must subscribe both consumers before arrival starts:
1. Construct durable backend and profile persistence owner.
2. Construct arrival service.
3. Construct ProfileSessionService and start its PlayerAdmitted subscription.
4. Construct full gameplay graph and MatchRuntimeService; subscribe RosterCompleted/ProfileLoaded/PlayerRemoving before arrival Start.
5. Construct durable result/reward/return and lifecycle coordinator dependencies; register shutdown ownership.
6. Start MatchArrivalService only after all consumers and failure handlers are ready.
7. Keep arrivals non-interactive until roster/profile/map/service readiness commits for the same MatchId and context revision.

This is a target design, not an implementation claim. The current source still has no complete gameplay graph or production client/shared layer. See [[2026-12-26 P0-J Profile Reward Objective Map and Lobby Source Drift Audit]].


---

## OD-060/065/066/070 — binding MatchPlace admission and roster rules — 27 December 2026

- Matchmaking (not MatchPlace) targets 12 valid participants over an approximately 30-second fill window. A full valid 12 starts immediately; at expiry any available valid roster of 2–12 may dispatch.
- MatchPlace admission accepts only the exact committed roster for the reserved MatchId. It must validate exactly one human Threat Controller and 1–11 Survivors; the valid minimum is 1 Threat + 1 Survivor.
- The selected MapId/MapVersion/catalog revisions are immutable transfer context. MatchPlace must not substitute a default map or infer a different map from the destination place.
- RoleService assigns roles from the complete final roster. PartyId/GroupId remains atomic admission metadata but does not exclude a party member from Threat selection (OD-070). Active-match backfill remains Survivor-only (OD-067).
- A one-player social lobby is valid but is never a valid MatchPlace roster.
- Pre-start disconnect after dispatch is not the same as matchmaking's underfilled start. Do not silently shrink a reserved roster; use an explicit roster revision/recovery policy or fail closed.
- This is an owner-approved requirement addendum, not evidence that the current bootstrap composes the full gameplay graph or has passed Studio/multiplayer tests.

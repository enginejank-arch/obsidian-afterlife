# 2026-12-26 AFTERLIFE P0-I Bootstrap Event Wiring and Match Gameplay Admission Composition Audit

**Status:** Static source composition audit; design only  
**Source:** WaitingRoomBootstrap.server.lua and MatchPlaceBootstrap.server.lua on main  
**Execution:** No tests, implementation, Studio execution, playtests or deployment.

## 1. Waiting Room bootstrap — current composition

Current WaitingRoomBootstrap:
1. Validates MultiplayerConfig and LobbyPlaceId.
2. Constructs LobbyService and MapVoteService.
3. Constructs PlayerDataService and PlayerProfileSessionService; starts profile sessions immediately.
4. Constructs MonetizationService with the currently empty DeveloperProducts/GamePasses catalogs; starts receipt service.
5. Constructs MatchBackend and MatchCoordinator.
6. Constructs WaitingRoomServer adapter and starts it.
7. On startup failure or BindToClose, destroys owned services in reverse construction order; LobbyService receives explicit shutdown authorization.

### Gaps and risks
- No durable transfer recovery scan is started on bootstrap; MatchCoordinator only watches operations initiated in this process.
- No explicit lobby service state restoration exists after Waiting Room server restart; only MatchBackend records persist.
- ProfileSessionService is started before the rest of the lobby stack, so PlayerAdded can begin profile loading during partial bootstrap. This is acceptable only if no lobby action is exposed until adapter startup and ProfileSessionService gating is enforced by WaitingRoomServer.
- Config validation currently blocks startup while PlaceId sentinels remain zero; this is correct fail-closed behavior, not proof of a published operational place.
- Empty monetization catalogs permit the service to start but do not constitute monetization readiness.

## 2. MatchPlace bootstrap — actual current composition

Current MatchPlaceBootstrap constructs only:
- MatchBackend
- PlayerDataService
- MatchArrivalService
- PlayerProfileSessionService
- MonetizationService

It starts ProfileSessionService before MatchArrivalService. This correctly lets ProfileSessionService subscribe to MatchArrivalService.PlayerAdmitted before arrival starts. MonetizationService also starts before arrival.

It then calls MatchArrivalService:Start() and binds cleanup to shutdown.

### Critical missing event composition
- No subscriber is connected to MatchArrivalService.RosterCompleted.
- No MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService, RewardService, threat/combat/survivor/escape services, results repository, return-transfer service or map manifest compiler is constructed here.
- Therefore the current bootstrap admits and records players but does not turn the completed roster into a gameplay match.
- The RosterCompleted event is fired only when the backend says every roster member has arrived. Because no listener is wired, this event currently has no gameplay composition consumer.
- No MatchRuntimeService Start/Initialize path is invoked, and no readiness barrier waits for both complete roster and all profile sessions.
- Cleanup only destroys the five constructed services. No runtime/gameplay lifecycle exists to stop, persist, resolve or return.

## 3. Exact dependency and event ordering required by the target

1. Validate published PlaceIds and reserved-server identity.
2. Construct MatchBackend and PlayerDataService.
3. Construct MatchArrivalService.
4. Construct ProfileSessionService and subscribe to PlayerAdmitted before MatchArrivalService:Start.
5. Construct and subscribe the complete-roster lifecycle consumer to RosterCompleted before MatchArrivalService:Start.
6. Construct result/reward/return dispatch consumers before any match lifecycle can resolve an outcome.
7. Start MatchArrivalService only after every event consumer is subscribed.
8. On RosterCompleted, hold all participants in non-interactive staging until all profiles are loaded and the durable transfer record, map manifest/version, and roster are verified.
9. Initialize map, objectives, roles, runtime and gameplay dependencies in a defined rollback-safe order.
10. Enter gameplay only after all initialization milestones are committed and lifecycle generation remains current.
11. On shutdown, stop admission, drain or checkpoint active lifecycle work, preserve durable result/reward/return obligations, release exact profile leases, and then destroy dependencies in reverse order.

This sequence is a target contract, not implemented source.

## 4. Cross-check with P0-H

P0-H identified:
- LaunchRequested ambiguous transfer recovery.
- Bounded MatchCoordinator watchers without startup enumeration.
- RetryLimitReached leaving the lobby Transferring.
- Missing per-player terminal transfer states.
- MatchArrivalService public method lacking internal admission concurrency control.
- Missing non-interactive staging.

P0-I confirms the next boundary is also absent: even after the entire roster arrives, no current bootstrap consumer composes gameplay from RosterCompleted.

## 5. Ordered design actions

1. **P0-I1 — Define RosterCompleted as the single admission-to-runtime handoff.** Payload must include immutable MatchId, LobbyId, map identity/version, exact roster, reserved server identity, schema version and transfer revision.
2. **P0-I2 — Add explicit RosterAdmissionCoordinator design.** Own event subscription, one-time handling, readiness barrier and lifecycle generation; do not overload MatchArrivalService.
3. **P0-I3 — Define profile-ready barrier.** All expected roster profiles must be loaded and lease-owned before role assignment/gameplay.
4. **P0-I4 — Compose missing runtime graph.** MatchRuntimeService and all required services/repositories must be created in consumer-before-producer order with exact constructor contracts and rollback.
5. **P0-I5 — Define staging and failure return.** No player can interact with objectives/resources/escape or be attacked before gameplay activation; initialization failure must produce a durable abort/return obligation.
6. **P0-I6 — Define shutdown and partial initialization recovery.** Cleanup must be generation-fenced and idempotent; it must not destroy event publishers before consumers stop or discard durable obligations.
7. **P0-I7 — Add startup recovery ownership.** Pending transfer records must be reconciled before admitting new match runtime work.

## 6. Ideas for later

- Make RosterCompleted an outbox-backed, durable transition rather than a transient BindableEvent-only notification; a replacement process should be able to observe that all arrivals completed.
- Store a RuntimeInitializationJournal with milestones (admitted, profiles-ready, map-loaded, objectives-ready, roles-assigned, runtime-active) and cleanup obligations.
- Use a single generation token across bootstrap, admission, profile readiness and runtime initialization so stale asynchronous continuations cannot activate an obsolete match.
- Build a structured MatchPlace readiness snapshot with each dependency state and a fail-closed activation decision.
- Treat empty monetization catalog as a non-blocking feature-disabled state only if that is explicitly approved; it does not satisfy monetization gate.

## 7. Status

- [x] Read both current bootstrap files in full.
- [x] Confirm current MatchPlace service construction and cleanup list.
- [x] Confirm no RosterCompleted subscriber is connected in MatchPlaceBootstrap.
- [x] Confirm no gameplay runtime service is constructed or started by MatchPlaceBootstrap.
- [ ] Reconcile MatchPlaceBootstrap and MatchRuntimeService contracts with this exact event wiring.
- [ ] Update ordered V1 gate register to include durable roster-to-runtime handoff.
- [ ] Owner approval of abort/return and profile-readiness policies.

**No source files were changed. No tests or runtime execution were performed.**

## Draft gameplay composition verification — 27 December 2026

See [[../Research/2026-12-27 Ruined Season Match Lifecycle Causality Admission Recovery and Branch Stack Audit]].

PR #14 now constructs a broad gameplay dependency graph, starts MatchRuntimeService before MatchArrivalService, and only then starts arrival production. That correct ordering closes the historical no-RosterCompleted-consumer gap on this branch. It does not close the full composition gate: result/reward/return/shutdown owners are absent from that bootstrap; pre-start roster invalidation is not durable; RewardPolicy/DisconnectPolicy are required but not supplied in the PR patch; and all map entries remain design-only. The default-main bootstrap remains a separate source snapshot. Preserve exact branch/ref attribution in all implementation claims.

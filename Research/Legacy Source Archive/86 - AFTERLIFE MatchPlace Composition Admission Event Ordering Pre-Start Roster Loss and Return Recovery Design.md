# 86 - AFTERLIFE MatchPlace Composition, Admission Event Ordering, Pre-Start Roster Loss and Return Recovery Design

**Date:** 2026-12-26  
**Phase:** P0 architecture/design only.  
**Source baseline:** MatchPlaceBootstrap, MatchArrivalService, PlayerProfileSessionService and MatchRuntimeService on main.  
**No implementation, tests, Studio/runtime execution or playtesting.**

## 1. Executive recommendation

Build MatchPlace as a dependency graph with consumers subscribed before producers. Construct and start profile admission and MatchRuntimeService before starting MatchArrivalService. MatchArrivalService is the final producer because it fires PlayerAdmitted and RosterCompleted. MatchRuntimeService must observe RosterCompleted, ProfileLoaded and PlayerRemoving before any admission can occur.

Before the match starts, any locked-roster departure, profile failure, readiness timeout or initialization failure must freeze startup and enter an explicit AbortingPreStart state. Recommended default is abort the entire locked roster and return remaining connected participants through a durable return flow; do not silently shrink the roster. A reduced roster requires a new durable roster revision and owner approval. A reconnect grace path is optional future policy, not assumed.

## 2. Current source facts

### MatchPlaceBootstrap
Current MatchPlaceBootstrap constructs only MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. It starts PlayerProfileSessionService before MatchArrivalService, which is correct for listening to PlayerAdmitted. It does not construct MatchRuntimeService, MatchService, RoleService, RoleHistoryStore, MapLoader, ObjectiveService or RewardService.

### MatchArrivalService
- Validates SourcePlaceId/SourceGameId, teleport data, durable MatchId/LobbyId, roster membership and actual PrivateServerId through MatchBackend.
- Fires RosterCompleted inside HandlePlayerAdded when the final arrival is recorded and GetMatchRecord succeeds.
- Returns to Start's admit() function only after HandlePlayerAdded completes; Start then sets admission attribute and fires PlayerAdmitted.
- Therefore RosterCompleted fires before PlayerAdmitted for the final player.
- Pending DataStore validation retries admission later.
- RosterCompleted has no durable replay API; a consumer that subscribes after the event can miss it.

### PlayerProfileSessionService
- Match mode listens to MatchArrivalService.PlayerAdmitted and starts profile loading.
- ProfileLoaded fires only after PlayerDataService.LoadProfile succeeds.
- PlayerRemoving releases the profile and clears the profile-loaded attribute.
- It is currently started before MatchArrivalService in the bootstrap.

### MatchRuntimeService
- Listens to RosterCompleted, ProfileLoaded and PlayerRemoving.
- _tryStart returns until all roster Player instances exist and all profiles are loaded.
- PlayerRemoving is handled only if _started is already true.
- If a locked-roster player leaves before all profiles load, no pre-start loss state is recorded and _allProfilesLoaded remains false indefinitely.
- No roster/profile/readiness timeout exists.
- _tryStart spawns an asynchronous initialization/start task; it does not revalidate the full roster immediately before and after yielding initialization operations.
- Destroy disconnects event connections but does not cancel an already-running _tryStart task through a generation/cancellation token.
- Initialization/start failure kicks the entire remaining roster; no durable abort result or return-to-hub flow is invoked.

## 3. Required event order

### Construction order
1. Validate Config and reserved MatchPlace identity.
2. Construct MatchBackend (repository facade).
3. Construct PlayerDataService.
4. Construct MatchArrivalService but do not Start it.
5. Construct PlayerProfileSessionService.
6. Construct map/gameplay services and RoleHistoryStore.
7. Construct RewardService with approved RewardPolicy.
8. Construct MatchService with approved DisconnectPolicy and all gameplay dependencies.
9. Construct MatchResultsService and ReturnToHubCoordinator.
10. Construct MatchRuntimeService with all required services.

### Start/subscription order
1. Start PlayerProfileSessionService so it subscribes to PlayerAdmitted.
2. Start MatchRuntimeService so it subscribes to RosterCompleted, ProfileLoaded and PlayerRemoving.
3. Start ReturnToHub/MatchResults recovery consumers and shutdown coordinator.
4. Start MatchArrivalService last; it connects Players.PlayerAdded and admits already-present players.
5. MatchArrivalService is the only component that begins producing admission/roster events.

This ensures both profile and runtime consumers exist before the final arrival can fire RosterCompleted and PlayerAdmitted.

### RosterCompleted before PlayerAdmitted
This ordering is intentional and safe only if MatchRuntimeService treats RosterCompleted as "the durable roster is complete" rather than "all profiles are loaded." It records the immutable roster and waits. The final PlayerAdmitted event then triggers profile load; ProfileLoaded later calls _tryStart. Do not assume RosterCompleted implies profile readiness.

## 4. Pre-start roster state machine

Proposed states:
- WaitingForArrivals
- RosterComplete
- ProfilesLoading
- ReadyToInitialize
- Initializing
- ReadyToStart
- Starting
- Active
- AbortingPreStart
- ReturnPending
- Closed

Participant states:
- TransferPending
- Admitted
- ProfileLoading
- Ready
- DepartedPreStart
- ProfileFailed
- ReturnPending
- Returned
- ActiveDisconnected
- Escaped/Eliminated/Disconnected (active match domain)

### Rules
- Roster membership is immutable for one MatchId.
- Any departure before Active freezes startup and transitions to AbortingPreStart.
- A profile load failure for a roster member freezes startup.
- A readiness deadline expiry freezes startup.
- Map/role/objective initialization failure before Active freezes startup and cleans partially initialized resources.
- No reduced roster without a new durable roster revision and owner-approved policy.
- Reconnect grace is not automatic. If later approved, rejoin must prove exact MatchId, reserved server, roster membership and a fresh valid profile lease; no same-token reuse.
- Once Active, PlayerRemoving is delegated to MatchService and canonical SurvivorState/DisconnectPolicy. Profile reward obligations are preserved by the durable outbox, not listener order.

## 5. Recommended pre-start policy

**Default recommendation: AbortLockedRoster.**

When any locked roster participant leaves or fails profile admission before Active:
1. Atomically set MatchAttempt state AbortingPreStart with reason and RecordRevision.
2. Freeze new match gameplay/start actions.
3. Do not assign normal win/loss or gameplay reward.
4. Persist an immutable AbortedPreStart result for audit/return coordination.
5. Preserve already-admitted participant profile leases only until their return state is safely handed off; do not allow further gameplay/economy mutation.
6. Return remaining connected participants to LobbyPlace through ReturnToHubCoordinator using a stable ReturnId and durable target identity.
7. Departed participant is not teleported from a missing Player object; a later lobby rejoin can reconcile the durable return/result state.
8. If return teleport is pending/uncertain, keep ReturnPending and retry per-player using exact transfer-attempt correlation.
9. Close/cleanup map/objective/role state only after durable abort/result/return obligations exist.

Owner decisions: whether to add a reconnect grace period, whether a pre-start consolation reward exists, exact timeout and retry windows, and how a participant who leaves before abort receives a lobby notification.

## 6. Revalidation around asynchronous initialization

MatchRuntimeService must not treat one initial _allProfilesLoaded check as permanent.

Required sequence:
- On RosterCompleted, capture MatchId, immutable roster and record revision.
- Wait until all roster members are admitted and profile-loaded.
- Before starting initialization, confirm every exact Player instance remains connected and every profile session is active.
- Initialize map/objectives/roles with a cancellable generation token.
- After each yielding dependency operation, verify MatchRuntime generation, service state, roster presence and profile lease readiness.
- If any participant leaves during initialization, abort and clean partial resources; do not continue to StartMatch.
- Immediately before Active transition, perform a final roster/profile barrier and atomically commit start state.
- Only after start commit does PlayerRemoving route to active-match disconnect policy.
- A stale asynchronous _tryStart task must not initialize or start after Destroy/AbortingPreStart.

## 7. Readiness and timeout semantics

Separate:
- arrival validation timeout;
- full-roster arrival deadline;
- profile-load retry deadline;
- gameplay initialization deadline;
- active match timers.

Do not reuse a single generic timeout. A timeout does not prove a player cheated or a DataStore record is invalid; it creates a durable Pending/Aborting state with a reason. Exact values remain owner-approved and must be modeled against Roblox teleport and DataStore behavior.

If arrival is pending due to DataStore unavailability, keep player unadmitted and retry within a bounded window. If the full roster never arrives, the durable lobby/transfer coordinator must close or reconcile the attempt; MatchPlace must not wait forever.

## 8. Return-to-hub contract

Each return obligation is immutable:
- ReturnId;
- MatchId;
- ResultId;
- UserId;
- source reserved-server identity;
- target LobbyPlaceId;
- return reason (Results, AbortedPreStart, DisconnectRecovery);
- attempt ID/revision;
- state Pending/Claimed/TeleportRequested/Arrived/Completed/RecoveryRequired.

The ReturnToHubCoordinator:
- never depends on a live Player object to preserve the obligation;
- only teleports a currently connected exact Player;
- uses server-owned TeleportOptions and durable return data;
- retries only the failed participant;
- confirms lobby arrival through a durable return/admission repository;
- treats unknown TeleportAsync outcomes as Pending;
- does not double-teleport a player already recorded as arrived;
- retains return obligations through server restart and shutdown.

A lobby arrival validates source place/game, ReturnId, UserId and durable result/return record. Client TeleportData is a lookup hint, not authority.

## 9. Shutdown integration

The single shutdown coordinator:
1. freezes new arrivals and mutations;
2. transitions a not-yet-active match to AbortingPreStart if roster is incomplete;
3. preserves active match/result/outbox/return obligations;
4. stops new MatchRuntime initialization;
5. cancels async startup generation;
6. drains profile queues and releases token-matched leases;
7. leaves unresolved durable returns/results pending for next server;
8. runs under the single BindToClose callback and bounded 30-second platform window.

## 10. API contract additions

MatchRuntimeService:
- Start() subscribes before MatchArrivalService starts.
- OnRosterCompleted(matchRecord)
- OnProfileLoaded(player, profile)
- OnPlayerRemoving(player)
- BeginAbort(reason, participantId?)
- RevalidateRoster(stage)
- BeginInitialization(generation)
- CommitActive(generation)
- GetReadinessSnapshot()
- BeginShutdown()

MatchArrivalService:
- RosterCompleted is emitted once per MatchId and replayable through GetRosterState/GetCompletedRoster.
- PlayerAdmitted is emitted after durable admission and before profile loading.
- Duplicate admission calls are idempotent.
- Consumer subscription order is enforced by bootstrap, not inferred.

ReturnToHubCoordinator:
- CreateReturnObligations(resultEnvelope)
- BeginReturn(userId, returnId)
- RecordLobbyArrival(returnId, player, arrivalContext)
- ReconcileReturn(returnId)
- GetReturnStatus(returnId)

Exact signatures and durable repository ownership must be reconciled before implementation.

## 11. Acceptance criteria (not executed)

- Runtime subscribes before ArrivalService starts.
- RosterCompleted before last PlayerAdmitted does not cause early start or missed profile readiness.
- Departure before Active enters AbortingPreStart and cannot leave match stuck indefinitely.
- Profile load failure and readiness timeout are explicit durable states.
- No silent roster reduction.
- Async initialization revalidates roster/profile state after yielding work.
- Destroy/shutdown cancels stale initialization tasks.
- Abort produces immutable result and per-player return obligations.
- Return retries only failed participants and is idempotent across restart.
- Active disconnect uses canonical MatchService policy and durable reward outbox.

No tests were run; these are design acceptance criteria only.

## 12. Status

- [x] MatchArrivalService and MatchRuntimeService source re-read.
- [x] RosterCompleted-before-PlayerAdmitted ordering confirmed.
- [x] Pre-start PlayerRemoving gap confirmed.
- [x] Initialization race and stale async task risks documented.
- [x] Required bootstrap construction/start order specified.
- [x] AbortLockedRoster default recommendation documented.
- [x] Return-to-hub durable contract specified.
- [ ] Owner approval of pre-start policy and timeout values.
- [ ] API contract reconciliation.
- [ ] Implementation separately authorized.
- [ ] Testing/verification separately authorized.
- [ ] Production approval.

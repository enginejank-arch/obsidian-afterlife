# Ruined Season — PlayerProfileSessionService API Contract

**Version:** 1.0  
**Status:** Proposed contract aligned to committed source; owner approval pending  
**System:** Player Profile Admission / Session Lifecycle  
**Execution boundary:** Design only. No source implementation, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Purpose

PlayerProfileSessionService coordinates PlayerDataService profile acquisition with place-specific player admission. It does not own profile fields or DataStore writes.

- Lobby mode: begin profile loading for PlayerAdded and already-connected Players.
- Match mode: begin profile loading only after MatchArrivalService confirms admission.
- Publish ProfileLoaded only after PlayerDataService confirms a valid current profile lease.
- Ensure consumers are connected before the producer MatchArrivalService begins emitting PlayerAdmitted.

PlayerDataService remains the sole owner of profile storage, schema, lease fencing and per-user FIFO mutations.

## 2. Ownership

- PlayerProfileSessionService owns lifecycle subscriptions and profile load orchestration.
- PlayerDataService owns profile DataStore access, exact LeaseToken/LeaseGeneration, cache, ordered writes and release.
- MatchArrivalService owns destination transfer admission.
- MatchRuntimeService consumes ProfileLoaded and roster/departure events.
- RewardService consumes ProfileLoaded to dispatch durable MatchResultsRepository GrantDeliveryLedger obligations.
- MonetizationService consumes profile readiness for receipts.
- ShutdownCoordinator owns freeze/drain/release ordering.

PlayerProfileSessionService must not write profile keys directly or clear SessionLock itself.

## 3. Constructor

PlayerProfileSessionService.new(dependencies)

Required:
- Players;
- PlayerDataService;
- Mode: Lobby or Match.

Required in Match mode:
- MatchArrivalService.

Optional:
- Clock;
- Config with approved profile load retry/backoff policy;
- Logger.

Current source has hard-coded three load attempts and task.wait(10 * attempt). These values are committed behavior but not approved operational policy; move to validated config only under separate implementation authorization.

## 4. Events

- ProfileLoaded(player, safeProfileSnapshot, leaseGeneration)
- ProfileLoadFailed(player, reasonCode, attemptSummary)
- ProfileDepartureStarted(player, departureId, profileRevision)
- ProfileReleased(player, releaseStatus, profileRevision)

Current source only exposes ProfileLoaded. The additional events are proposed and require implementation.

Do not expose LeaseToken to clients or UI. LeaseGeneration may be a sanitized internal correlation only.

## 5. Public API proposal

- PlayerProfileSessionService.new(dependencies)
- Start() -> Started | AlreadyStarted | ServiceUnavailable
- IsLoaded(player) -> boolean
- GetProfileReadiness(player) -> Ready | Pending | Failed, safeSnapshotOrNil, reason
- BeginDeparture(player, departureId) -> Pending | Released | AlreadyReleased | Conflict | Unavailable, snapshotOrNil, reason
- BeginShutdown(deadlineContext) -> Draining | Drained | RecoveryRequired, summaryOrNil, reason
- Destroy() -> Destroyed | AlreadyDestroyed, reason

The current source exposes Start, IsLoaded and Destroy only. Proposed methods are not implemented.

## 6. Startup ordering

### LobbyPlace
1. Construct one shared PlayerDataService.
2. Construct PlayerProfileSessionService in Lobby mode.
3. Connect ProfileLoaded consumers (EconomyService, RoleHistoryStore/RoleService where needed, WaitingRoomServer readiness).
4. Start PlayerProfileSessionService to subscribe to PlayerAdded and existing Players.
5. Start MonetizationService after profile/receipt ownership is ready.
6. Start WaitingRoomServer after required dependencies are ready.

### MatchPlace
1. Construct PlayerDataService.
2. Construct MatchArrivalService but do not start admission.
3. Construct PlayerProfileSessionService in Match mode.
4. Connect RewardService grant-ledger and MatchRuntimeService ProfileLoaded consumers.
5. Start PlayerProfileSessionService to subscribe to MatchArrivalService.PlayerAdmitted.
6. Start MatchRuntimeService roster/profile/departure consumers.
7. Start RewardService grant dispatcher and MonetizationService where required.
8. Start MatchArrivalService last.

The final arrival handler may emit RosterCompleted before PlayerAdmitted for that player; the later ProfileLoaded event satisfies the readiness barrier. Consumers must be subscribed before MatchArrivalService starts.

## 7. Profile load and failure semantics

- Exact Player instance and current connection are checked before load and after yielding.
- Duplicate load requests for the same UserId are coalesced only for the same Player instance/session.
- Retry only retryable reasons such as ProfileLocked, DataStoreUnavailable or PersistencePending.
- Permanent schema/config/validation errors fail closed.
- If profile cannot be acquired, player remains blocked from lobby/match actions and receives a safe recovery message.
- A load completing after PlayerRemoving must release only the exact acquired LeaseToken/LeaseGeneration; it cannot release a newer same-UserId session.
- ProfileLoaded is emitted only after PlayerDataService publishes the exact current session and safe snapshot.

## 8. PlayerRemoving/departure correction

Current source immediately calls PlayerDataService.ReleaseProfile from PlayerRemoving. This can race:
- pending profile writes/retries;
- reward grant attempts for the full roster;
- receipt callback work;
- a new same-UserId acquisition on the same server.

Target:
1. Mark departure and stop new profile mutations for the departing Player instance.
2. Drain accepted per-user FIFO operations in order.
3. Preserve unresolved durable result/reward/receipt obligations; do not require the departed profile session to remain open for future reward delivery.
4. Release only the exact LeaseToken/LeaseGeneration after the queue is settled.
5. If outcome remains uncertain, preserve operation identity and let the lease expire; never clear a newer lease.
6. Record a sanitized departure/release status.

The PlayerRemoving listener must not race ShutdownCoordinator. ShutdownCoordinator is the only owner of global shutdown order; PlayerProfileSessionService delegates release to PlayerDataService through the coordinated lifecycle.

## 9. Destroy and shutdown

Current Destroy disconnects listeners and releases loaded profiles sequentially. PlayerDataService:Destroy also releases profiles, so cleanup may attempt duplicate releases.

Target Destroy:
- disconnects only owned subscriptions;
- stops new profile acquisitions;
- delegates drain/release to ShutdownCoordinator;
- does not independently release profiles while a queue or receipt/reward operation is unresolved;
- is idempotent;
- destroys ProfileLoaded/other BindableEvents only after consumers are disconnected.

No second BindToClose callback is registered by this service.

## 10. Privacy/security

- No profile contents, lease tokens or DataStore keys are exposed to clients.
- Player identity derives from the actual Player instance.
- A profile being loaded does not imply match admission; MatchArrivalService admission remains separate.
- A player with an unloaded profile cannot perform purchases, lobby start or match actions that require profile state.
- Logs contain sanitized UserId correlation only where permitted, lease generation not token, reason code and profile revision.

## 11. Future ideas

- Profile lifecycle timeline: Admitted → Loading → Loaded → DeparturePending → Draining → Released.
- Reconnect profile status screen using safe reason codes.
- Queue depth/oldest operation age included in profile readiness diagnostics.
- Profile migration report tied to schema version and lease generation.
- One support trace joining MatchId, PlayerAdmitted, ProfileLoaded, grant ledger and return ledger.

## 12. Owner decisions

- Profile load retry count/backoff and user-facing rejoin policy.
- Lease duration/renewal cadence and departure drain budget.
- Whether receipt processing is supported in MatchPlace.
- Profile release policy for pending operations at departure.
- Retention and support lookup permissions.
- Whether new lifecycle events are exposed to other services.

## 13. Status

- [x] Current source behavior statically inspected.
- [x] Lobby/Match mode admission boundary specified.
- [x] Consumer-before-producer startup ordering specified.
- [x] PlayerRemoving/profile release conflict recorded.
- [x] Duplicate cleanup and lease fencing dependencies recorded.
- [ ] Owner approval of retry/departure/shutdown policies.
- [ ] PlayerDataService/ShutdownCoordinator contract alignment.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

No implementation or tests were performed.


## Shutdown participant-hook clarification — proposed revision 1.1

`BeginShutdown(deadlineContext)` is a **participant-local hook** invoked by the single ShutdownCoordinator; it is not an independent global shutdown owner. It may stop new profile admissions, report readiness/drain status and coordinate per-user work, but it must not register BindToClose, choose the global deadline/order, or independently release profiles outside the coordinator's drain protocol.

PlayerProfileSessionService remains the admission/loading lifecycle adapter. PlayerDataService remains the sole profile writer and exact lease-token release executor. ShutdownCoordinator owns global drain order and invokes this service's participant hook. BeginDeparture marks one exact Player instance as departing and preserves the per-UserId FIFO/lease-fencing rules; Destroy disconnects owned listeners and delegates drain/release rather than racing PlayerDataService.Destroy.

This clarifies the existing BeginShutdown signature without renaming it or adding a second shutdown coordinator. Owner approval of retry/departure/shutdown values remains pending.


## Owner approval reconciliation — OD-008–OD-011 and OD-018–OD-019 — 27 December 2026

The approved lifecycle boundary is: PlayerProfileSessionService orchestrates player session lifecycle; PlayerDataService owns token/generation-fenced durable profile mutation and release through the per-UserId FIFO; legacy JobId-only writers are drained before fencing authority; and ShutdownCoordinator alone owns process-wide shutdown and BindToClose. This service participates in shutdown but does not own a competing global deadline or release path. Bounded queue/retry/shutdown values remain TBD under OD-010/OD-019. Exact constructor and participant tuple reconciliation remains required.


## OD policy crosswalk — approved profile lifecycle boundary — 27 December 2026

OD-008–OD-011 and OD-018–OD-019 approve this lifecycle boundary: PlayerProfileSessionService orchestrates player session lifecycle; PlayerDataService owns token/generation-fenced durable profile mutation and release through the per-UserId FIFO; legacy JobId-only writers are drained before fencing authority; and ShutdownCoordinator alone owns process-wide shutdown and BindToClose. This service participates in shutdown but does not own a competing global deadline or release path. Bounded queue/retry/shutdown values remain TBD under OD-010/OD-019. Exact constructor and participant tuple reconciliation remains required.


## Canonical source race addendum — 27 December 2026 (RS-PERSISTENCE-RESEARCH-008)

The current _loading map is keyed only by UserId. PlayerRemoving clears _loading[UserId] immediately, while the prior async _load worker also clears that same key when it completes. If a new Player instance joins before the old worker completes, the old worker may clear the new instance's in-flight marker. A late successful old load also calls PlayerDataService.ReleaseProfile(oldPlayer), which is unsafe until PlayerDataService release is fenced by exact durable LeaseToken/LeaseGeneration.

Required: coalesce only requests for the same Player instance and local generation; never let an older worker clear a newer marker; treat PlayerRemoving as a departure/drain transition rather than an unconditional uncoordinated release; delegate exact token-fenced release through PlayerDataService's per-UserId FIFO. Global shutdown order remains owned by one ShutdownCoordinator.

The source behavior is a static race inference; it was not reproduced. See [[Research/2026-12-27 Ruined Season Profile Lease Fencing Transfer Attempt Correlation and Cross-Repository Drift Audit]].

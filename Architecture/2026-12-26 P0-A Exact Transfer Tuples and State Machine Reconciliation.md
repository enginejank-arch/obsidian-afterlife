# Ruined Season — P0-A Exact Transfer Tuples and State Machine Reconciliation

**Date:** 26 December 2026  
**Status:** High-level transfer policy approved under OD-001–OD-007/OD-060; exact status/tuple and source reconciliation remain open  
**Source baseline:** MatchBackend, MatchCoordinator and MatchArrivalService on main  
**Execution boundary:** Vault-only design. No source edits, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Current source behavior versus intended contract

### MatchBackend current public behavior

| Method | Current source return shape | Important current behavior |
|---|---|---|
| PrepareMatch | boolean, preparedMatchOrNil, reasonOrNil | Creates MatchId and ReservedServerId; no StartAttemptId or TransferId |
| ReconcileStart | status, preparedMatchOrNil, reasonOrNil | Accepted / Rejected / Pending |
| LaunchTransfer | boolean, statusOrReason | true + Launched/Completed; false + Pending/definitive reason |
| RecordArrival | boolean, admissionSnapshotOrReason | Persists Arrivals[UserId] = true; returns Arrived/Completed snapshot |
| GetMatchRecord | recordOrNil, reasonOrNil | Reads one LobbyId record and returns a sanitized projection |
| RetryFailedPlayers | boolean, statusOrReason | Retries recorded FailedUserIds; currently accepts Launched or Pending |
| ReconcileTransfer | status, reasonOrNil | Currently returns Completed, NotLaunched, RetryLimitReached, Launched or Pending |

### MatchCoordinator current behavior

- ReconcileTransfer watcher handles Completed, NotLaunched, Launched/Pending and RetryLimitReached.
- It does not have an explicit Partial branch, even though the contract lists Partial.
- Launched and Pending both lead to RetryFailedPlayers calls in the watcher.
- BeginTransfer only permits launch after NotLaunched; Pending and Launched are not treated as permission for a new full-group launch.
- Local in-flight guards are process-local; durable backend state remains authoritative.

### MatchArrivalService current behavior

- Reads Player:GetJoinData() and validates source game/place before calling MatchBackend.
- Calls RecordArrival and GetMatchRecord through the MatchBackend facade.
- Fires RosterCompleted from HandlePlayerAdded when the durable record reports Completed.
- Start fires PlayerAdmitted after HandlePlayerAdded returns accepted. For the final arriving player, RosterCompleted fires before PlayerAdmitted.
- Temporary repository Pending leaves the player unadmitted and schedules retry; definitive rejection kicks the player.
- RosterCompleted means durable roster arrival completion only; it does not mean profiles are loaded or gameplay is ready.

## 2. Required status vocabulary

The following is the proposed aggregate vocabulary. It replaces ambiguous use of Pending for multiple distinct lifecycle facts.

| Aggregate status | Meaning | Full group launch permitted? | Per-player retry permitted? |
|---|---|---:|---:|
| Prepared | Durable preparation committed; no launch claim exists | Yes, once through a guarded launch claim | No |
| LaunchClaimed | Exact LaunchAttemptId claimed; invocation outcome not yet durably resolved | No | No |
| LaunchUnknown | TeleportAsync invocation or its outcome is uncertain | No | Only after exact per-player failure evidence |
| Launched | TeleportAsync accepted or at least one verified arrival proves launch occurred; roster not complete | No | Only exact failed player attempts |
| PartiallyArrived | At least one ArrivalVerified and at least one roster member unresolved/failed | No | Only exact failed player attempts |
| Completed | Every member of the locked roster satisfies the approved arrival completion policy | No | No |
| FailedAll | Every exact current player attempt is definitively failed and no valid arrival exists | Only via explicit recovery policy, never automatically | Policy-dependent |
| RecoveryRequired | Durable evidence is conflicting or the reconciliation horizon requires operator/owner decision | No | No automatic retry |
| Cancelled | Guarded cancellation before launch evidence or explicit recovery authorization | No | No |

Per-player transfer status:
- NotAttempted
- AttemptClaimed
- TeleportRequested
- ArrivalVerified
- InitFailed
- RetryEligible
- RetryClaimed
- RetryExhausted
- RecoveryRequired

ArrivalVerified is monotonic. A later failure callback cannot erase it. A retry uses a new PlayerTransferAttemptId while preserving MatchId, TransferId and ReservedServerId.

## 3. Exact facade tuple proposal

The first compatibility extraction should preserve the current public method signatures where practical. These are proposed stable tuple contracts; they are not implemented source changes.

### PrepareMatch(player, snapshot, startToken)
- Accepted: true, preparedMatch, nil
- Rejected: false, nil, definitiveReason
- Pending: false, nil, reason

PreparedMatch schema version is explicitly versioned. Legacy source records do not yet contain StartAttemptId/TransferId; Phase A compatibility reads must not fabricate them.

### ReconcileStart(lobbyId, startToken)
- Accepted: "Accepted", preparedMatch, nil
- Rejected: "Rejected", nil, definitiveReason
- Pending: "Pending", nil, reason

Accepted must return the exact canonical prepared match for the same LobbyId/start token. A retry never creates a second MatchId/ReservedServerId.

### LaunchTransfer(lobbyId, startToken, preparedMatch, snapshot)
- Launched: true, "Launched"
- AlreadyCompleted: true, "Completed"
- Pending/LaunchUnknown: false, "Pending"
- Rejected: false, definitiveReason

A boolean true is not proof all players arrived. The durable aggregate state is authoritative.

### ReconcileTransfer(lobbyId, startToken)
- Completed: "Completed", snapshot, nil
- NotLaunched: "NotLaunched", snapshot, nil
- Launched: "Launched", snapshot, nil
- PartiallyArrived: "Partial", snapshot, nil
- LaunchUnknown: "Pending", snapshot, reason
- FailedAll: "FailedAll", snapshot, nil
- RecoveryRequired: "Pending", snapshot, reason
- Unavailable/unknown response: "Pending", nil, reason

NotLaunched is valid only when durable evidence proves no launch claim/invocation could have occurred. A timeout, exception, missing in-memory guard or elapsed retry window is not proof.

### RecordArrival(lobbyId, matchId, player, reservedServerId)
- Accepted: true, admissionSnapshot, nil
- DuplicateAccepted: true, originalAdmissionSnapshot, nil
- Pending: false, nil, "Pending"
- Rejected: false, nil, definitiveReason

The stored arrival envelope should include MatchId, TransferId, UserId, ArrivalAttemptId, actual reserved server identity, destination PlaceId, source PlaceId, arrival time and RecordRevision. Do not store Player instances.

### GetMatchRecord(lobbyId, matchId, reservedServerId)
- Found: sanitizedRecord, nil
- Pending: nil, "Pending"
- NotFound: nil, "NotFound" only after authoritative absence
- Conflict: nil, "IdentityMismatch"
- UnsupportedSchema: nil, "UnsupportedSchema"

### RetryFailedPlayers(lobbyId, startToken, preparedMatch)
- RetryStarted: true, "Launched"
- NoEligibleFailedPlayer: false, "NoRetryEligible"
- RetryAlreadyClaimed: false, "Pending"
- RetryLimitReached: false, "RetryLimitReached"
- Uncertain: false, "Pending"
- Rejected: false, definitiveReason

A retry is permitted only for a specific player whose exact current PlayerTransferAttemptId has a durable definitive InitFailed record and no ArrivalVerified fact. Aggregate Pending alone is never sufficient.

## 4. Exact MatchCoordinator reconciliation behavior

The coordinator must:
1. Claim its process-local in-flight guard before the first yielding operation.
2. Call MatchBackend.ReconcileTransfer.
3. On Completed, call LobbyService.CompleteTransfer using the exact StartToken; set local completed only after LobbyService confirms.
4. On NotLaunched, allow one guarded LaunchTransfer using the existing canonical prepared match.
5. On Launched, continue reconciliation; do not launch the group again. Retry only exact per-player failures.
6. On Partial, preserve arrivals and unresolved members; retry only exact per-player failures under approved policy.
7. On Pending/LaunchUnknown, preserve state and continue bounded reconciliation; do not retry the group or infer failure.
8. On FailedAll, enter the owner-approved recovery/abort path; do not silently allocate a new MatchId.
9. On RecoveryRequired/RetryLimitReached, preserve records and escalate to the approved recovery owner.
10. On malformed/unknown status, treat as Pending and log a sanitized reason code.

The coordinator must not infer NotLaunched from process-local state.

## 5. Teleport failure and arrival ordering

For every launch and per-player retry:
- persist LaunchAttemptId / PlayerTransferAttemptId before invoking TeleportAsync;
- include non-secret attempt correlation in TeleportData;
- inspect TeleportInitFailed's TeleportOptions argument;
- compare player, destination and exact attempt identity against the durable record;
- record only the matching player's failure;
- ignore stale failure callbacks for state mutation;
- preserve ArrivalVerified even if a delayed failure event arrives;
- do not mark FailedAll until a durable reconciliation barrier confirms all exact current attempts failed and no arrival exists.

A group TeleportAsync call may fail once per player. Each event must be correlated independently.

## 6. Roster completion and MatchPlace event ordering

The current source fires RosterCompleted before PlayerAdmitted for the final arriving player. Preserve the fact that these events represent different milestones:
- RosterCompleted: every required roster arrival has a durable Accepted fact.
- PlayerAdmitted: this Player instance has passed destination admission and may begin profile loading.
- ProfileLoaded: the matching profile session is ready under its current lease.
- MatchRuntimeReady: all required gameplay dependencies and every roster profile are ready for the current MatchId/context revision.
- Active: MatchService has committed match start.

All event consumers must subscribe before MatchArrivalService starts. MatchRuntimeService must wait for both roster completion and all required ProfileLoaded events. RosterCompleted must be replayable or queryable so a late consumer cannot miss the one-shot event.

## 7. Current implementation gaps retained

- TeleportInitFailed fifth TeleportOptions parameter is ignored.
- No StartAttemptId, TransferId, LaunchAttemptId or PlayerTransferAttemptId is persisted.
- TeleportData has MatchId/LobbyId only.
- Per-player arrival is a boolean, not an attempt-scoped arrival envelope.
- ReconcileTransfer has no Partial return; it collapses states.
- MatchCoordinator contract and source behavior differ on Partial.
- RetryFailedPlayers accepts aggregate Pending rather than requiring exact definitive failure evidence.
- All-failed transition can race a late arrival.
- Current record is one mutable LobbyId key and can replace previous terminal history.
- No per-key ordered queue or repository module exists in source.

## 8. Owner decisions still open

- Exact minimum/partial-roster policy.
- Individual retry versus whole-match abort.
- Maximum attempt counts and reconciliation horizon.
- FailedAll recovery and operator authority.
- Return/compensation for players who arrive while others fail.
- Terminal retention/archive period.
- Whether partial arrival can ever start a reduced roster (not assumed).
- Exact profile readiness and match start barrier.

## 9. Official platform references

- [TeleportService API](https://create.roblox.com/docs/reference/engine/classes/TeleportService) — server-only TeleportAsync, group teleport and per-player TeleportInitFailed behavior.
- [TeleportOptions API](https://create.roblox.com/docs/reference/engine/classes/TeleportOptions) — ReservedServerId and GetTeleportData.
- [Teleport between places](https://create.roblox.com/docs/projects/teleport) — TeleportData visibility/security and reserved-server routing.
- [Data stores](https://create.roblox.com/docs/cloud-services/data-stores) — UpdateAsync callback cannot yield.
- [Data store best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices) — per-key retry ordering and jitter.
- [Data store error codes and limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits) — failed writes can have unknown outcomes.

## 10. Future ideas

- Transfer state timeline view with per-player attempt history.
- Reconciliation snapshot diff tool keyed by RecordRevision.
- Recovery decision record requiring explicit actor/reason.
- A replayable roster-completion snapshot API instead of a one-shot event.
- Safe return workflow for a participant whose teammates cannot complete transfer.
- Source/contract tuple conformance matrix maintained in the Vault.

## 11. Status

- [x] Current source return shapes inspected.
- [x] Missing Partial status and coordinator mismatch identified.
- [x] Aggregate Pending vs LaunchUnknown ambiguity documented.
- [x] Retry eligibility narrowed to exact per-player failure evidence.
- [x] Arrival event order and separate readiness milestones documented.
- [x] High-level transfer policy approved under OD-001–OD-007/OD-060.
- [ ] Exact status vocabulary, method tuples, facade return compatibility and source conformance.
- [ ] MatchBackend/MatchCoordinator/MatchArrivalService contract tuple updates.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

**No source code, tests, Studio/runtime execution, publishing, deployment or playtesting occurred.**


## Owner approval reconciliation — OD-001–OD-007 and OD-060 — 27 December 2026

The policy decisions that were marked owner-pending in this draft have since been resolved at the policy level:

- **OD-001/OD-002:** MatchBackend is the only public transfer-persistence facade; MatchRecordRepository is its private sole durable writer. Phase A preserves the existing `AFTERLIFE_MatchTransfers_v1` store, `L_<LobbyId>` key and existing record/caller behavior. No dual writer or unapproved migration.
- **OD-004:** `LaunchUnknown` remains unresolved until exact attempt/arrival reconciliation; never automatically relaunch the whole group while the launch outcome is unknown.
- **OD-005/OD-064:** preserve the exact intended roster; every map supports one Survivor plus one human-controlled Threat Controller. Missing arrivals do not authorize silent reduced-roster continuation.
- **OD-006:** retry only the player whose exact current `PlayerTransferAttemptId` has definitive retry-eligible failure evidence; create a new player-attempt ID while retaining MatchId, TransferId and reserved destination. Missing arrival alone is not failure.
- **OD-007:** preserve unresolved records until reconciliation; archive only verified terminal records under an explicit retention policy.
- **OD-060:** scale beyond the 1+1 start floor. Maximum population, role ratio, additional human-controller policy and exact scaling curve remain TBD.

Accordingly, the prior checkbox for owner approval of the policy direction is satisfied. The exact method/tuple spelling, facade return compatibility, contract-to-contract consistency and source conformance remain implementation-preparation work. Numeric retry limits, reconciliation horizons and retention values remain TBD under the approved bounded/configurable policy; do not infer values. Source implementation and verification are still separately gated.

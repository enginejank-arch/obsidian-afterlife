# Ruined Season — FormingMatch Queue Index Contract

**Version:** 1.0 (proposed integration contract)  
**Status:** Required durable repository extension; implementation pending  
**Implementation issue:** Obsidian #95

## 1. Purpose

Q_GLOBAL must represent open Forming matches durably so MatchmakingAllocator can fill compatible existing matches before creating new ones. A pure allocator plan is not operational until its ExistingMatchAssignments can be committed atomically.

## 2. Authority and storage

- Q_GLOBAL UpdateAsync remains authoritative for queued groups, FormingMatch summaries, reservations, worker lease/fence, dispatch outbox and unlock outbox.
- M_<MatchId> is authoritative for composite transfer, per-group launch and arrival facts after composite preparation.
- The Q_GLOBAL FormingMatch entry is the authoritative pre-dispatch composition index; it is not a second independent match-result store.
- One MatchRecordRepository writer owns all L_<LobbyId> and M_<MatchId> record writes.

## 3. FormingMatch record

Required fields:
- SchemaVersion
- MatchId (stable, preassigned)
- MapId (immutable exact selected map)
- State: Forming | Reserving | Dispatching | Dispatched | Aborted
- Capacity = 12
- CohortStartedAt (preserved across append/retry)
- CreatedAt / UpdatedAt
- Revision
- Groups: exact complete PartyService group snapshots
- UserIds: derived unique roster index
- RosterSize
- ReservationId / CompositeRecordRevision when transitioned
- ReservedServerId only after composite preparation

No client-supplied field is authoritative.

## 4. Required repository operations

- GetFormingMatches(mapId?): returns cloned snapshots under the current worker fence.
- CreateFormingMatch(workerId, fence, input): atomically creates a stable FormingMatch with complete groups and initial cohort time.
- AppendGroupsToFormingMatch(workerId, fence, matchId, expectedRevision, groups): atomically appends whole groups only while State=Forming; validates same MapId, capacity, no duplicate GroupId/UserId, exact revisions and unique members; preserves CohortStartedAt.
- BeginFormingMatchReservation(workerId, fence, matchId, expectedRevision, reservationId): atomically changes Forming -> Reserving and creates the reservation from the complete existing + appended group set.
- AbortFormingMatchReservation(workerId, fence, matchId, reservationId, reason): records abort and returns still-valid groups to queue without resetting QueuedAt.
- CommitFormingMatchReservation(workerId, fence, matchId, reservationId, compositeRecordRevision, reservedServerId): records durable M_<MatchId> link and creates one dispatch outbox item per source group.
- ReconcileFormingMatches(workerId, fence, compositeLookup): recovers Reserving/Dispatching entries against M_<MatchId> before any requeue.

## 5. Atomic append invariants

- Only State=Forming accepts append.
- Exact MapId equality is mandatory.
- Party/solo groups are indivisible.
- Final roster cannot exceed 12.
- No duplicate GroupId or UserId across existing and added groups.
- Existing cohort start time and every group's QueuedAt are preserved.
- A match transitions out of Forming once; no append after reservation/dispatch begins.
- Full roster (12) becomes immediately eligible for reservation; 2–11 becomes eligible only after the original approximately 30-second fill window; fewer than 2 never dispatches.
- Append races use expected Revision and fail closed on stale snapshots.
- Repeated append with the same operation identity/payload is idempotent; same identity with different payload is a conflict.

## 6. Recovery

- A reservation that has not created an M_<MatchId> record may be safely aborted and its still-valid groups requeued.
- If M_<MatchId> exists, reconcile it before abort/requeue; never create a second composite match or duplicate dispatch.
- Dispatch outbox state is durable and per source group.
- A missed MessagingService message is recovered by polling.
- Worker lease/fence prevents stale workers from appending, reserving or committing.

## 7. Verification

- Concurrent append to one FormingMatch.
- Append vs transition-to-Reserving race.
- Duplicate user/group and stale revision rejection.
- Existing match best-fit allocation and 12-player cap.
- Full 12 immediate start; 2–11 after 30 seconds; under-2 rejection.
- Abort before/after composite record creation.
- M_<MatchId> reconciliation and outbox idempotency.

**No implementation or runtime verification is implied by this contract.**

## 8. Implementation evidence — PR #119

The following Q_GLOBAL repository primitives are implemented in draft PR #119:
- Additive FormingMatches field with backward-compatible reads of existing schema-version-2 state that predates the field.
- GetFormingMatches, CreateFormingMatch and AppendGroupsToFormingMatch.
- Create/append operations are idempotent by operation identity and exact group-id payload.
- Append is guarded by expected FormingMatch revision, exact MapId, whole-group membership, unique users/groups and the 12-player cap; CohortStartedAt and every QueuedAt are preserved.
- BeginFormingMatchReservation moves a valid 2–12 roster into the existing lock/commit/abort pipeline.
- CommitFormingMatchReservation requires a composite-record revision and ReservedServerId before producing per-source-group dispatch outbox items.
- Abort transitions to Aborting and does not requeue until every source unlock is acknowledged; original queue age is preserved.
- Reservation count enforcement now counts dictionary entries rather than relying on the length operator.
- Regression suite FormingMatchQueueIndexTest is registered in test.project.json.

**Evidence limitation:** These are source-level changes and authored tests. Luau parsing/type checking, TestService execution, concurrent DataStore UpdateAsync behavior and Roblox Studio/multiserver verification have not been run in the available environment. The MatchmakingQueueService worker and group-scoped composite transfer adapter remain unimplemented.

## 9. Cancellation and lock-readiness implementation — PR #123

- RemoveGroupFromFormingMatch removes one complete group only while State=Forming and only at the caller's expected revision; operation IDs make retries idempotent.
- CohortStartedAt is recomputed from the remaining groups after removal. Removing the last group marks the record Cancelled, which is excluded from allocation and retained only for bounded terminal cleanup.
- GetReadyReservations returns only reservations whose exact selected-group count is fully represented in LockAcks and whose worker fence is current.
- MatchmakingAllocator is copied into the canonical runtime source tree; the queue service must invoke it per MapId because the pure planner intentionally treats MapId as an orchestration boundary.
- Regression suite FormingMatchQueueMutationTest covers age recomputation, idempotent removal, cancellation of empty matches and all-source-lock readiness.

**Evidence limitation:** Test cases are authored and registered, not executed in Roblox Studio. Cross-server MessagingService and DataStore concurrency still require integration testing.

## 10. Queue worker integration — PR #125

- MatchmakingAllocator is invoked separately per MapId; it fills existing Forming matches before creating new ones.
- MatchmakingQueueService persists one group per PartyService queue ticket, evaluates the approved 12-player/30-second policy, locks exact source groups, prepares one M_<MatchId> reserved-server record and commits one dispatch outbox item per source group.
- Dispatch outbox items carry complete trusted group-lock snapshots; the source server claims and dispatches only its own local group.
- MessagingService is only a wake-up mechanism; Q_GLOBAL polling and outboxes recover missed messages.
- PR #126 wires QueueGroup/UnqueueGroup remotes and starts the worker in WaitingRoomBootstrap.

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

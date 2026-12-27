# Ruined Season — MatchmakingQueueRepository API Contract

**Version:** 1.0  
**Status:** Target contract; implementation pending  
**Parent decision:** OD-065  
**Implementation issue:** #95

## 1. Ownership

MatchmakingQueueRepository is the sole durable owner of queued group snapshots, allocation intents, reservation acknowledgements and dispatch outbox entries.

It is separate from MatchRecordRepository:
- MatchmakingQueueRepository owns queue/allocation/dispatch workflow.
- MatchRecordRepository remains the sole writer for match transfer records V1 and V2.
- MatchBackend is the only public transfer facade.
- QueueRepository is not a transfer-record writer and must not mutate M_<MatchId> records.

No LobbyService, MatchCoordinator, MatchBackend, MatchArrivalService or client module may directly access the queue DataStore.

## 2. Initial storage shape

The first correctness implementation uses one bounded authoritative ledger key, `Q_GLOBAL`, in a dedicated `AFTERLIFE_MatchmakingQueue_v1` DataStore. One UpdateAsync transaction can therefore enforce uniqueness and claim a set of groups atomically across map selections and source servers.

The ledger contains:
- SchemaVersion.
- Monotonic LedgerRevision.
- QueuedGroups keyed by GroupId.
- Allocations keyed by AllocationId.
- ActiveMatches keyed by MatchId.
- DispatchOutbox keyed by AllocationId + GroupId.
- Processed operation identities for idempotent replay.
- Bounded terminal history/compaction metadata.

The queue is deliberately bounded. Exact group/record limits and compaction thresholds require size analysis and telemetry before production; reaching capacity fails closed and never silently evicts active groups or allocations. Sharding is a future scaling decision and cannot be introduced without preserving cross-partition duplicate-player protection.

## 3. Queue entry

A trusted server snapshot contains:
- GroupId and LobbyId.
- LobbyRevision.
- complete Members: UserId, JoinOrder, JoinedAt, Ready.
- sorted UserIds.
- MapId.
- original QueuedAt.
- SourcePlaceId and SourceJobId.
- QueueEntryRevision.
- State = Queued / Reserving / Allocated / Dispatching / Completed / Deferred / Cancelled.

The repository accepts 1–24 member social lobby groups, validates structural identity and duplicate GroupIds/UserIds across every active queue/allocation/match state, and keeps the configured match maximum separate from lobby capacity. A group larger than current match capacity is stored intact as Deferred; it is not reserved or split. Client payloads are never accepted as authoritative queue entries.

## 4. Private API

Proposed methods:

- `ReadSnapshot() -> ledger, status, reason`
- `EnqueueGroup(groupSnapshot, operationId) -> entry, status, reason`
- `RemoveQueuedGroup(groupId, expectedQueueRevision, operationId) -> status, reason`
- `ClaimAllocation(allocationId, matchId, plan, expectedLedgerRevision, operationId) -> allocation, status, reason`
- `AcknowledgeReservation(allocationId, groupId, sourceJobId, lobbyId, lockedRevision, startToken, members, operationId)`
- `BeginAbort(allocationId, reason, operationId)`
- `AcknowledgeRelease(allocationId, groupId, sourceJobId, startToken, operationId)`
- `CommitAllocation(allocationId, operationId)`
- `RecordCompositePrepared(allocationId, matchId, reservedServerId, operationId)`
- `ClaimDispatch(allocationId, groupId, sourceJobId, leaseId, now)`
- `RecordDispatchOutcome(allocationId, groupId, leaseId, state, operationId)`
- `GetPendingWork(sourceJobId) -> durable outbox items`
- `ReconcileExpiredLeases(now) -> recoverable work`

All operations use stable operation IDs, expected revisions and canonical payload identity. Duplicate same-payload calls replay the original outcome; reused operation IDs with changed payloads return Conflict. UpdateAsync transforms are deterministic, non-yielding and side-effect-free.

## 5. Atomic allocation rules

- Run MatchmakingAllocator against the exact queued snapshots and current Forming match snapshots.
- Existing compatible Forming capacity is considered first.
- Queue age is preserved; ties use stable GroupId ordering.
- Best-fit placement reduces residual unusable capacity.
- Solo players are one-member groups.
- New match plans use deterministic first-fit-decreasing packing.
- Every group is assigned to at most one MatchId.
- No UserId appears in more than one active group/allocation/match.
- Oversized groups are deferred intact.
- Existing Forming matches become immutable at the dispatch barrier.
- The final roster must contain at least the configured minimum two players; a one-player group may remain Forming while compatible players are queued.

## 6. Two-phase group reservation

### Allocation intent
ClaimAllocation atomically marks all selected groups Reserving under one AllocationId and persists the complete plan, expected source revisions, source JobIds and preassigned MatchIds. No teleport is allowed.

### Local source lock
Each source server calls LobbyService.LockQueuedGroup for its own group and exact LobbyRevision. The server returns a generated StartToken, locked revision and complete ready member snapshot. The queue repository accepts an acknowledgement only from the recorded SourceJobId with an exact payload match.

### Commit or abort
CommitAllocation succeeds only after every selected group has an exact reservation acknowledgement. On any failure, BeginAbort marks the entire allocation Aborting; each source server releases only its own exact StartToken and acknowledges. The allocation returns groups to Queued only after all extant locks are reconciled. An unknown source-server outcome remains unresolved; do not partially dispatch or silently unlock.

## 7. Dispatch outbox

After CommitAllocation:
1. MatchBackend prepares one V2 composite record through MatchRecordRepository.
2. RecordCompositePrepared stores the exact MatchId/ReservedServerId link in the queue ledger.
3. One durable outbox item is created for each source group.
4. Source servers poll GetPendingWork and may also be awakened by MessagingService.
5. ClaimDispatch uses a lease/fencing identity; expired leases are reconciled against the composite transfer record before any retry.
6. Each source server invokes MatchCoordinator.BeginCompositeTransfer for its own lobby only.
7. Dispatch completion is reconciled from MatchBackend's durable M_ record; MessagingService is never treated as proof.

## 8. Existing Forming matches and start timing

A Forming match may accept whole groups only before any group dispatch claim. Once dispatch begins, the roster is immutable.

An allocation pass fills already-existing compatible Forming capacity before creating new match plans. It does not wait for PreferredPlayers after a valid 1+1 roster is available. This resolves fill priority without indefinite waiting: fill with queued compatible groups visible in the current allocation transaction, then start the valid minimum roster.

## 9. Failure and recovery

- Stale lobby revision: abort/recompute; preserve original queue age.
- Source disconnect before lock: reservation remains pending until lease/reconciliation policy proves it can be released.
- Partial lock acknowledgements: no dispatch; abort and release exact locks.
- Duplicate allocation worker: same AllocationId/operation payload returns prior outcome.
- Duplicate MessagingService message: no effect without a durable matching outbox lease.
- Source process restart: poll durable work; revalidate local lobby; missing in-memory lobby cannot be treated as present.
- Queue ledger unknown write: read/verify before replay.
- Capacity reached: fail closed; never drop active group/alloc.
- Composite transfer LaunchUnknown: reconcile M_ record; never blind whole-group replay.

## 10. Verification

- Global duplicate UserId/GroupId property tests.
- Queue age preservation and deferred group tests.
- Concurrent ClaimAllocation races and stale revision conflicts.
- Two-phase reservation with partial acknowledgement, abort and lost source server.
- Outbox lease expiration, duplicate/missed wakeups and worker restart.
- Existing Forming match fill priority and no-post-dispatch mutation.
- DataStore size/budget/load analysis and compaction tests.
- V1 transfer compatibility, V2 transfer integration and Studio multi-server validation.

## 11. Implementation status

- [x] Target protocol documented in [[../Architecture/2026-12-27 Ruined Season Cross-Server Matchmaking Queue and Reservation Protocol]].
- [ ] Queue DataStore repository authored.
- [ ] Queue service/orchestrator authored.
- [ ] Queue/alloc/outbox schemas and bounded retention implemented.
- [ ] Two-phase source reservation implemented.
- [ ] Source server polling/dispatch/reconciliation implemented.
- [ ] Tests, parser/type checks and live multi-server verification.

**No queue repository implementation or end-to-end distributed matchmaking is implied by this contract.**

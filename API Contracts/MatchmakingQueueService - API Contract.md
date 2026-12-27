# Ruined Season — MatchmakingQueueService API Contract

**Version:** 1.0  
**Status:** Target contract; implementation pending  
**Owner decision:** OD-065  
**Implementation issue:** #95

## 1. Responsibility

MatchmakingQueueService coordinates local LobbyService snapshots, the durable MatchmakingQueueRepository, MatchmakingAllocator, MatchBackend and MatchCoordinator.

It is the only runtime orchestration owner for:
- publishing queued local groups to the global queue;
- allocating compatible whole groups;
- initiating two-phase local group reservations across source servers;
- committing/aborting allocations;
- preparing the composite transfer record;
- dispatching durable per-source-group outbox work;
- reconciling source-lobby and composite-match completion.

It does not own lobby membership, transfer persistence, role assignment or MatchPlace gameplay.

## 2. Dependencies

Required server-only dependencies:
- LobbyService.
- MatchmakingQueueRepository.
- MatchmakingAllocator.
- MatchBackend.
- MatchCoordinator.
- MessagingService (wake-up only).
- Players.
- MultiplayerConfig.
- Clock/Logger.

No client-provided GroupId, members, JobId, LobbyRevision, QueuedAt, StartToken, MatchId or ReservedServerId is accepted.

## 3. Lifecycle

### Queue snapshot publication
- Subscribe to LobbyService.LobbyChanged.
- On Queued, publish the complete trusted snapshot to MatchmakingQueueRepository.
- On Unqueued, membership change, close or invalidation, remove only the exact queued revision if it has not been reserved.
- Periodically reconcile all local GetQueuedSnapshots snapshots against the durable queue ledger.
- Preserve original QueuedAt; do not reset age on retry/defer.
- Do not enqueue a group twice when events repeat.

### Allocation pass
- Read one authoritative queue ledger snapshot.
- Build deterministic group and Forming-match inputs.
- Run MatchmakingAllocator.
- Revalidate every selected group revision in ClaimAllocation.
- Allocate whole groups only.
- Fill existing compatible Forming matches before creating new matches.
- Accept complete 1–24 member social lobby snapshots; one-person groups may wait unless they can join a final roster with at least one other player.
- Defer any complete group larger than configured match capacity (currently 12 provisionally) intact, preserving original QueuedAt and membership.
- Do not delay a valid 1+1 final roster for PreferredPlayers.

### Distributed reservation
- Claim all selected groups in one durable allocation intent.
- Notify/poll each source JobId.
- Each source worker calls LobbyService.LockQueuedGroup with exact expected revision.
- Acknowledge exact StartToken, locked revision and members.
- Commit only when every source group is locked and acknowledged.
- On any conflict, abort the whole allocation and release every acknowledged lock using its exact token.
- Unknown acknowledgements remain pending until reconciled; never dispatch a partial allocation.

### Composite preparation and dispatch
- Prepare one V2 composite record using the complete locked group snapshots.
- Persist the exact M_ MatchId and ReservedServerId link into the queue ledger.
- Create durable per-group outbox work.
- Wake source servers through MessagingService; missed messages are recovered by polling.
- Source workers invoke MatchCoordinator.BeginCompositeTransfer only for local groups.
- Source workers never teleport another server's Player instances.
- Reconcile the full composite M_ record and complete each local lobby only after whole-match Completed.

## 4. Matchmaking policy

- Group integrity is a hard constraint.
- Role assignment is independent from group membership.
- A 12-player group remains one match; RoleService may choose one Threat and eleven Survivors.
- A 13–24 player social group may queue but is deferred intact under the current provisional 12-player match ceiling.
- Groups of 3, 5, 6 or any other fitting size may share a match.
- 3+5+4 may fill a 12-player roster when present in the same allocation pass.
- 3+5+6 cannot fit one 12-player match and must be packed into separate matches.
- No player is duplicated.
- A group that does not fit is deferred intact.
- Existing Forming matches are considered first, but no new groups are appended after dispatch starts.
- The current 12-player ceiling remains provisional, not a permanent owner-approved maximum.

## 5. Concurrency and idempotency

- Every allocation has a stable AllocationId and preassigned MatchId.
- Every source reservation uses LobbyRevision and StartToken fencing.
- Every dispatch item has a durable lease/fencing identity.
- Every retry reuses the exact operation identity/payload or creates a new explicitly linked attempt.
- Duplicate events/messages are harmless.
- Source server restart resumes from durable outbox state.
- No timeout alone proves a group lock or teleport failed.
- LaunchUnknown is reconciled from M_ transfer facts, never blindly replayed.

## 6. Security

- Internal lock, release, dispatch and allocation APIs are never exposed as remotes.
- QueueLobby/UnqueueLobby are the only client-facing queue controls and carry no client-defined identity data.
- Source JobId, PlaceId, LobbyRevision, StartToken and complete membership are server-derived.
- TeleportData is correlation only; MatchBackend and MatchArrivalService verify against durable records.
- MessagingService messages are hints; a matching durable allocation/outbox record is mandatory.

## 7. Required observability

Emit structured events for:
- queue add/remove/defer;
- allocation claimed/committed/aborted;
- reservation ack/conflict/release;
- dispatch claim/launch/unknown/arrival;
- composite completion;
- stale revision, duplicate group/player and capacity rejection;
- oldest queue age, queue depth, active allocations, outbox age and reconciliation count.

Do not log StartToken, per-player transfer tokens or reserved-server credentials.

## 8. Verification

- Deterministic allocation and priority tests.
- Two or more waiting-room servers with groups distributed across JobIds.
- 12-player party and 1+1 start.
- 3+5+4 and 3+5+6 packing.
- Solo queueing and group fill.
- Concurrent allocator races and duplicate-player rejection.
- Stale revision, disconnect, source server shutdown and missed MessagingService wakeup.
- Partial reservation rollback and outbox lease recovery.
- Partial teleport/LaunchUnknown/late arrival and source-lobby completion.
- No deployment or human playtest without separate authorization.

## 9. Implementation status

- [x] Local LobbyService queue/unqueue and revision-fenced lock APIs authored.
- [x] MatchmakingAllocator pure planner authored.
- [x] MatchBackend composite facade and MatchCoordinator source lifecycle authored.
- [ ] MatchmakingQueueRepository.
- [ ] MatchmakingQueueService.
- [ ] Cross-server two-phase reservation and outbox worker.
- [ ] Client queue UI integration.
- [ ] MatchPlace runtime composition.
- [ ] Automated tests and Roblox multi-server verification.

**This is the target contract; no distributed queue service is yet operational.**

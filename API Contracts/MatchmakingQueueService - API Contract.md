# Ruined Season — MatchmakingQueueService API Contract

**Version:** 2.0 (proposed integration contract)  
**Status:** Design contract; implementation and runtime verification pending  
**Authority:** OD-060, OD-065, OD-066, OD-067, OD-070 and the current owner decision register  
**Implementation issue:** Obsidian #95  
**Supersedes:** Whole-lobby QueueLobby/UnqueueLobby contract v1.0 from the PR #93 branch

## 1. Responsibility

MatchmakingQueueService is the only orchestration owner for the cross-server queue lifecycle. It coordinates PartyService, MatchmakingQueueRepository, MatchmakingAllocator, MatchmakingPolicy, MatchBackend/CompositeMatchTransfer, MatchCoordinator and MessagingService.

It owns:
- trusted solo/party queue snapshot publication and reconciliation;
- durable FormingMatch creation and whole-group append;
- existing Forming-match allocation before new match creation;
- preferred-12 / 30-second fill policy and underfilled expiry;
- group-level two-phase reservation and source-server lock acknowledgements;
- composite M_<MatchId> preparation and per-source-group dispatch outbox;
- dispatch claim, retry, LaunchUnknown and restart recovery.

It does not own lobby membership, party membership, role assignment, map content, transfer-record persistence, or MatchPlace gameplay.

## 2. Owner-approved invariants

- Social lobby: minimum 1, maximum 24.
- Standard match: minimum 2, maximum 12.
- Exactly one human Threat Controller; up to 11 Survivors.
- A valid match has at least one Survivor and one Threat Controller.
- Matchmaking aims for 12 players with an approximately 30-second fill window.
- If 12 valid players are secured sooner, start immediately.
- If fewer than 12 are secured at expiry, start with the available valid roster if it contains at least 2 players.
- Party identity remains an atomic admission group but does not disqualify any party member from Threat selection.
- Party size is 2–3; a solo queue group is one player. A social lobby is not itself a queue group.
- Existing compatible Forming matches are filled before creating new Forming matches.
- Exact MapId is preserved; no map fallback or substitution.
- Active-match backfill remains Survivor-only; OD-070 changes initial match role eligibility, not active-match continuity.

No additional population, priority, balance or commercial values may be inferred.

## 3. Dependencies and ownership

Required server-only dependencies:
- PartyService: QueueGroup, UnqueueGroup, GetQueuedGroups, LockQueueGroup, ReleaseQueueGroup.
- MatchmakingQueueRepository: Q_GLOBAL queue, FormingMatch index, reservations, worker lease, dispatch and unlock outboxes.
- MatchmakingAllocator: pure outer allocation across Forming matches and queued whole groups.
- MatchmakingPolicy: deterministic per-MapId roster selection and fill-window decision.
- MatchBackend / CompositeMatchTransfer: durable composite transfer preparation and per-group launch claims.
- MatchCoordinator: source-server-local group dispatch only.
- MatchRecordRepository: sole writer for L_<LobbyId> V1 and additive M_<MatchId> V2 records.
- MessagingService: wake-up hint only.
- Players, MultiplayerConfig, Clock and Logger.

LobbyService remains the social-lobby authority and supplies revisioned snapshots; it is not the queue-group owner.

## 4. Trusted group publication

PartyService is the source of truth for queue groups:
- Solo: exactly one member.
- Party: exactly 2–3 members.
- The queue snapshot contains GroupId, GroupKind, GroupGeneration, GroupRevision, LobbyId, LobbyRevision, MapId, SourcePlaceId, SourceJobId, QueuedAt, RoleEligibility and exact member identity/order/join timestamps.
- RoleEligibility is normalized to ControllerOrSurvivor for initial formation; legacy SurvivorOnly party snapshots are accepted only as a migration compatibility input and normalized.
- Group membership is atomic. The allocator never splits a party.
- QueueGroup fails closed unless the selected MapId is known and RuntimeReady.
- Clients may request QueueGroup/UnqueueGroup but may not supply GroupId, members, JobId, PlaceId, MapId, revisions, QueuedAt, StartToken, MatchId or transfer identifiers.
- Repeated events are idempotent; original QueuedAt is preserved.

## 5. Durable FormingMatch allocation

Q_GLOBAL is the authoritative queue and FormingMatch index. See the FormingMatch Queue Index contract.

Allocation pass:
1. Read the fenced Q_GLOBAL snapshot.
2. Partition queued groups and Forming matches by exact MapId.
3. Run MatchmakingAllocator.Plan with whole groups and compatible open Forming matches.
4. Apply ExistingMatchAssignments first using an atomic append transaction that validates the combined existing + added roster, capacity, unique users/groups, MapId and Forming state.
5. Create new FormingMatch records only for groups not assigned to an existing match.
6. Do not append groups after a FormingMatch transitions to Reserving/Dispatching.
7. Evaluate each FormingMatch through MatchmakingPolicy.BuildRoster. Full 12 starts immediately; a valid 2–11 roster starts only when its original cohort fill window expires.
8. Keep an invalid or under-minimum roster in Forming state; never dispatch fewer than 2.

MatchmakingAllocator is the outer cross-match planner. MatchmakingPolicy is the per-match MapId roster/fill policy. They must not implement competing sources of truth.

## 6. Group-level distributed reservation

- Claim a stable reservation intent and preassigned MatchId under the worker lease/fence.
- Request locks for exact PartyService groups by SourceJobId.
- Each source server calls PartyService.LockQueueGroup with expected lobby revision, group revision and generation.
- Acknowledge the returned group StartToken, locked lobby revision, locked group revision, generation and exact members.
- Commit only after every selected group is locked and acknowledged and the combined roster is valid.
- On any stale revision, disconnect, changed membership or source-server mismatch, abort the entire reservation and release every acknowledged group using its exact token/revisions.
- Unknown acknowledgements remain pending until reconciled. A timeout is not proof that a lock failed.
- The social lobby remains Open. Do not call LobbyService.MarkTransferring or complete the entire lobby when one party group is dispatched.

## 7. Composite preparation and dispatch

- Prepare one V2 M_<MatchId> record from the exact committed group-lock snapshots.
- Preserve V1 L_<LobbyId> records and existing transfer compatibility.
- Store the M_<MatchId> link and ReservedServerId in the durable Q_GLOBAL reservation before dispatch.
- Create one durable dispatch outbox item per source group.
- Wake source servers through MessagingService; every worker also polls durable outbox state.
- A source worker may launch only the group whose SourceJobId matches its own JobId and only Players currently present on that server.
- The source worker validates the PartyService group lock, not a lobby-wide Transferring state.
- The source worker never teleports another server's Player instances.
- A dispatch acknowledgement follows a durable composite group claim/launch attempt. LaunchUnknown remains reconciled from M_<MatchId>; never blindly replay TeleportAsync.
- One group's dispatch or completion must not close, transfer or otherwise mutate unrelated groups in the same social lobby.
- The MatchPlace arrival gate validates MatchId, GroupId, user identity, per-player transfer attempt and ReservedServerId against M_<MatchId>.

## 8. Concurrency, recovery and security

- Q_GLOBAL UpdateAsync is authoritative for queue, FormingMatch, reservation, worker fencing and outbox state.
- M_<MatchId> is authoritative for composite transfer/arrival facts.
- MessagingService is only a wake-up hint.
- Every allocation, reservation, group lock, dispatch and player transfer has a stable idempotency/fencing identity.
- Duplicate events, retries and stale workers are harmless.
- Worker lease expiry increments a fence; stale workers cannot mutate queue state.
- Reconcile Q_GLOBAL reservations/outboxes against M_<MatchId> before requeueing any group.
- Do not infer failure from timeout alone.
- No secrets, StartTokens, player transfer tokens or reserved-server credentials in logs.
- All remote inputs are validated server-side; all queue/lock/dispatch APIs are internal, never remotes.

## 9. Required verification

- Deterministic allocator tests: best-fit, FFD, existing Forming first, map partitioning, 12 cap, whole-group integrity.
- MatchmakingPolicy tests: 1+1 underfilled after expiry, full 12 immediate, 2–11 after 30 seconds, no launch below 2, exact MapId, legacy Party normalization.
- Q_GLOBAL tests: create/append FormingMatch, concurrent append, duplicate groups/users, stale revisions, reservation/abort/commit, worker lease fencing, outbox recovery.
- PartyService tests: group lock/unlock, lobby remains Open, unrelated party remains unaffected, disconnect and group generation changes.
- Cross-server tests with multiple JobIds: source locks, worker wake-up/polling, dispatch, partial source failure, server restart.
- Composite tests: per-group claim, LaunchUnknown, duplicate arrival, late arrival, definitive failure, exact transfer attempts and reserved-server admission.
- No Studio, multiplayer, DataStore or TeleportService verification is claimed until executed in Roblox Studio/staging.

## 10. Implementation status

- [x] PartyService group snapshot and group-lock primitives authored on PR #102/#115.
- [x] Q_GLOBAL queue/reservation/dispatch-outbox primitives authored on PR #102/#115.
- [x] Pure MatchmakingAllocator authored on PR #93.
- [x] Per-match MatchmakingPolicy authored on PR #102/#109/#115.
- [x] Composite transfer V2 primitives authored on PR #93.
- [x] Durable FormingMatch create/append/remove, revision fencing, cancellation and ready-reservation repository primitives (PRs #119/#123).
- [x] PartyService group-scoped CompositeMatchTransfer/MatchCoordinator adapter and M_<MatchId> repository namespace (PR #121).
- [x] MatchmakingQueueService worker module: per-MapId allocation, existing-Forming-first fill, queue/unqueue, worker fencing, group lock/unlock, composite preparation/commit, dispatch outbox and recovery (PR #125).
- [x] WaitingRoomServer QueueGroup/UnqueueGroup remote actions, rate limits, and WaitingRoomBootstrap composition/startup wiring (PR #126).
- [ ] Lobby client queue controls and queue-status presentation.
- [ ] Cross-server MessagingService, DataStore concurrency, TeleportAsync and Roblox Studio/multiplayer verification.

**The server-side queue path is implemented in draft PRs #119/#121/#123/#125/#126; it is not launch-verified or merged.**

## 11. Server adapter implementation — PR #126

- WaitingRoomServer accepts only the action name for QueueGroup/UnqueueGroup; the client cannot supply GroupId, MapId, SourceJobId, revisions or player membership.
- QueueGroup/UnqueueGroup are rate-limited through MultiplayerConfig and call the server-owned MatchmakingQueueService.
- WaitingRoomBootstrap creates one Q_GLOBAL repository and one queue worker per LobbyPlace server, shares the same source JobId across PartyService/MatchBackend/MatchCoordinator/QueueService, subscribes MessagingService before opening the remote adapter, and destroys services in reverse dependency order.
- StartLobby remains rejected with PartyQueueRequired; a 1–24 player social lobby is not itself a match roster.

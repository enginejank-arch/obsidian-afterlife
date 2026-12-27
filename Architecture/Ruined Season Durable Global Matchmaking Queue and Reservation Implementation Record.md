# Ruined Season — Durable Global Matchmaking Queue and Reservation Implementation Record

**Date:** 2026-12-27  
**Canonical authority:** Obsidian vault  
**Implementation branch:** `codex/rs-durable-matchmaking-queue-v5`  
**Status:** Integrated queue-to-MatchService handoff source implementation; GitHub Luau/contract/Rojo verification passed on canonical and derived branches; Roblox runtime/gameplay verification not yet performed.

## Approved operating constraints

- Social Waiting Room lobbies hold 1–24 players.
- A match contains 2–12 players, exactly one human Threat Controller and at least one Survivor.
- The worker aims for 12 players, launches a full roster immediately, and permits an underfilled roster only after the 30-second fill window.
- Parties are selected in full or deferred in full. A party is never split to fill capacity.
- Matchmaking is map-scoped. Current source queue IDs are `ForgottenValley` and `HollowForest`, matching the existing MapVoteService and RoleService allowlists. Do not silently treat the remaining three V1 map pairs as runtime-ready.

## Source implementation

### Durable authority — `MatchmakingQueueRepository.lua`

- DataStore-backed whole-party ticket enqueue/cancel with duplicate-user exclusion.
- Queue worker leases with monotonically increasing fencing tokens.
- Atomic roster reservation against the current queue state and existing deterministic party-packing policy.
- Frozen roster entries carry UserId, JoinOrder, JoinedAt, PartyId, TicketId, Role and ThreatRole.
- Exactly one Threat and at least one Survivor are required before reservation commit.
- Immutable reserved-server destination binding; once set, the destination cannot be replaced.
- Durable per-source-server outbox entries for every selected party.
- Arrival ledger keyed by user ID; each arrival must match reservation, MatchId, reserved server identity, ticket and source server.
- `CompleteReservation` marks a fully Arrived reservation Completed only after a durable result commit ID is supplied. Completion is idempotent and unlocks those users for a new queue ticket, preserving direct Results-to-Requeue.
- A party outbox is completed only when every member of that ticket has been durably admitted. The reservation reaches Arrived only when the full frozen roster is admitted.
- Rollback remains limited to pre-dispatch Reserved records. A reservation with a destination is not silently rolled back or requeued.

### Queue admission — `MatchmakingQueueAdmissionService.lua`

- WaitingRoom StartLobby locks the social-lobby roster and creates an idempotent ticket using the server start token as stable ticket identity.
- The map selection chooses the map-specific queue.
- Ticket records retain party revision, source JobId, exact member IDs/join timestamps and the original start token.
- Cancellation first removes the still-queued ticket, then revision-checks the lobby unlock. A reserved/dispatched ticket cannot be cancelled as if it were still queued.

### Worker — `MatchmakingQueueWorker.lua`

- Every Waiting Room server runs a polling worker; the DataStore lease/fence chooses the current owner.
- Full rosters launch immediately; underfilled rosters wait for the approved fill window.
- RoleService selects the human Threat using RoleHistoryStore compare-and-commit fairness; the remaining roster is assigned Survivor.
- The deterministic reservation identity allows the same role-selection operation to be retried after a worker crash.
- The worker commits the frozen reservation, binds one generated ReservedServerId, claims per-party outbox entries and publishes wake-up messages to each source JobId topic.
- MessagingService is not the queue authority. The durable outbox and periodic polling remain authoritative recovery mechanisms.
- A crash after reservation commit but before destination binding is recovered by scanning Reserved records and attaching a destination under the current worker fence.

### Source-server dispatch — `MatchmakingQueueDispatchService.lua`

- Each source server subscribes to its own dispatch and completion topics.
- A dispatch must match the durable outbox attempt and source JobId.
- Before teleport, the service verifies the exact private lobby start token and the remaining source-party roster. It marks the lobby Transferring before PlayerRemoving can invalidate the start.
- The entire not-yet-arrived portion of a party is teleported together using the same immutable ReservedServerId. Already-arrived members are excluded from retry; members still in transit remain part of the frozen party and are not replaced.
- TeleportAsync returning is not treated as successful arrival and does not acknowledge the outbox. A later worker pass republishes expired dispatch attempts.
- Once MatchPlace confirms every member of a party, it publishes a completion wake-up to the source server, which closes the lobby.

### MatchPlace admission — `MatchArrivalService.lua` and `MatchPlaceBootstrap.server.lua`

- MatchPlace constructs the same queue repository against the shared DataStore.
- Arrival still validates source PlaceId and GameId.
- Queue TeleportData is only a lookup hint. The durable repository verifies MatchId, ReservationId, QueueId, exact frozen UserId/TicketId membership, source JobId and actual game.PrivateServerId.
- Role, ThreatRole, MapId, JoinedAt and JoinOrder are applied from the durable frozen record, not client data.
- Per-party outbox completion occurs only after all party members arrive; full-roster completion is emitted only after every frozen member arrives.

## Files changed in this wave

Runtime:
- `src/server/Services/MatchmakingQueueWorker.lua`
- `src/server/Services/MatchmakingQueueAdmissionService.lua`
- `src/server/Services/MatchmakingQueueDispatchService.lua`
- `src/server/Services/MatchArrivalService.lua`
- `src/server/Services/MatchService.lua`
- `src/server/Services/EscapeCoordinator.lua` (synced, not yet composed)
- `src/server/Services/RoleService.lua` (frozen-role validation/application)
- `src/server/Services/LobbyService.lua`
- `src/server/Services/WaitingRoomServer.lua`
- `src/server/Services/MultiplayerConfig.lua`
- `src/server/WaitingRoomBootstrap.server.lua`
- `src/match/MatchPlaceBootstrap.server.lua`

Tests/build:
- `tests/MatchmakingQueueRepositoryTest.server.lua`
- `tests/MatchmakingQueueWorkerTest.server.lua`
- `tests/MatchmakingQueueDispatchServiceTest.server.lua`
- `tests/RoleServiceFrozenAssignmentsTest.server.lua`
- `tests/MatchArrivalRecordAdapterTest.server.lua`
- `tests/run-contract-tests.luau`
- `test.project.json`
- `.github/workflows/ruined-season-matchmaking.yml`

## Recovery semantics

| Failure point | Recovery behavior |
|---|---|
| Worker crashes before reservation commit | Lease expires; next worker takes a higher fence and retries |
| Worker crashes after reservation commit, before destination binding | Next worker finds Reserved record and binds a destination |
| Worker crashes after destination binding | Destination remains immutable; next worker processes durable pending outbox |
| MessagingService publish fails | Outbox remains Dispatching until lease expiry; worker republishes |
| Source server receives duplicate/stale message | Exact current outbox attempt is required; stale messages are ignored |
| TeleportAsync errors or some players fail | No outbox acknowledgement; worker retries same reserved destination after dispatch lease expiry |
| Some party members have arrived | Arrival ledger excludes them; only remaining party members are sent together |
| Source server dies | Durable reservation/outbox remain. If every not-yet-arrived party member reconvenes in one new source server, a fenced worker rebinds the outbox to that JobId and marks it as a recovery dispatch; the new server validates the frozen ticket and dispatches without the old in-memory lobby. If members are split across multiple new servers, the party remains pending; cross-server party reconstitution is still open. |
| MatchPlace DataStore read/write fails | Admission returns Pending and retries; no unverified player enters gameplay |
| Duplicate arrival | Durable arrival write is idempotent; completed party acknowledgement is replay-safe |
| Match result committed | MatchService/result lifecycle must call CompleteReservation with the durable result commit ID; only then can the roster be queued again |

## Automated and runtime verification

GitHub Actions verification has passed on both the canonical Obsidian branch and the derived runtime branch. The workflows:
1. Compile every runtime and test Luau file with the official Luau compiler.
2. Build the Waiting Room `default.project.json`.
3. Build the MatchPlace `match.project.json`.
4. Build the isolated `test.project.json`.

Contract tests executed in the official Luau VM with deterministic service doubles: 5/5 policy, 7/7 repository/reservation/arrival/rebind, 1/1 worker, 1/1 dispatch, 6/6 frozen-role validation and 3/3 MatchService record-adapter cases (23/23 total). Canonical vault compiled 35 Luau files; derived runtime compiled 33. All three Rojo projects (Waiting Room, MatchPlace, isolated test project) built in both repositories.

Evidence: [Canonical workflow run](https://github.com/enginejank-arch/obsidian-afterlife/actions/runs/52173582164) and [runtime mirror workflow run](https://github.com/enginejank-arch/Afterlife/actions/runs/52172176443).

**Verification boundary:** Luau compilation, deterministic contract execution and all three Rojo builds are verified green in GitHub Actions. The deterministic tests use service doubles and do not emulate Roblox engine behavior. Roblox Studio/live DataStore, MessagingService, TeleportService, multi-server arrival, partial-transfer, source-server death and crash-recovery tests remain mandatory; CI green is not a substitute for those live tests.

## Frozen MatchService handoff

`MatchArrivalService.BuildRuntimeMatchRecord` converts the fully arrived durable reservation into the transfer-complete record shape expected by MatchService, including stable join-order roster IDs and frozen RoleAssignments. `RoleService.ValidateFrozenAssignments`/`ApplyFrozenAssignments` validate exactly one map-appropriate Threat and apply those roles without a second fairness selection. `MatchService.InitializeMatch` consumes the frozen assignments when present. `EscapeCoordinator.lua` is synchronized as a server-side extraction coordinator but is not yet composed into MatchPlace.

## Remaining integration gates

1. Execute the deterministic contract suite in Roblox Studio in addition to the already-green Luau VM suite.
2. Run multi-server tests with live DataStore, MessagingService and TeleportService, including duplicate messages, publish outage, TeleportInitFailed, partial arrival, source server shutdown and worker takeover.
3. Implement multi-server source-party reconstitution for members who reconnect to different new source servers.
4. Connect the durable MatchService result-commit event to CompleteReservation so direct Results-to-Requeue is live; the repository method is implemented and tested, but the result lifecycle is not wired.
5. Compose the MatchPlace RosterCompleted consumer and full profile-readiness/gameplay startup graph. The reservation-to-MatchService record adapter and frozen-role application are implemented, but MatchPlaceBootstrap still does not construct MatchRuntimeService, MatchService, MapLoader, ObjectiveService, EscapeCoordinator or full gameplay services. RewardPolicy/DisconnectPolicy approvals and runtime map templates are still missing.
6. Never split or silently shrink parties whose source server no longer exists; all-member reconvening recovery is implemented, cross-server reconvening remains open.
7. Extend queue IDs and threat-role mappings to all five approved V1 map/threat pairs only when their runtime map manifests and controllers are ready; the current MapCatalog marks all five RuntimeReady=false and queue allowlist remains two legacy maps; map voting/start is fail-closed until a map manifest/template is ready.
8. Define queue record/outbox archival, retention and capacity through load tests before production traffic.

## Scale guardrails

The initial implementation retains 128 tickets, 32 reservations and 64 outbox entries per map queue. Reaching a limit fails closed. These are defensive prototype limits, not approved product limits or final production scale/retention settings.

## Completion rule

Do not mark global matchmaking or issue #95 complete until source admission, worker fencing, reservation recovery, per-party dispatch, MatchPlace arrival, restart recovery and the runtime tests work together. Do not mark issue #96 complete until the complete MatchPlace gameplay composition and 1v1/12-player end-to-end tests also pass.


## Social-lobby party scope gate

The current `QueueAdmissionService` creates one durable ticket from the entire `LobbyService` membership snapshot. It preserves that group as one atomic party and rejects groups larger than 12; it does **not** yet provide `PartyService` membership, multiple independent parties within a 24-member social lobby, party invitations/leadership, or separate queue admission per party. This is intentionally fail-closed (no splitting), but it does not yet satisfy the full OD-067 social-hub model. A dedicated PartyService and party-scoped queue/dispatch validation are required before calling party-aware public matchmaking complete.
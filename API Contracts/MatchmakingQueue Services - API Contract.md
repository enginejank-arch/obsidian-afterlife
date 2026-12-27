# Matchmaking Queue Services — API Contract

**Project:** Ruined Season  
**Revision:** 1.0 — 27 December 2026  
**Status:** Source-integrated contract; Roblox runtime verification pending.  
**Authority:** Obsidian vault.  
**Scope:** Global map-scoped queue admission, party preservation, worker fencing, reservation, source dispatch and MatchPlace arrival.

## Ownership

| Service | Owns | Must not own |
|---|---|---|
| MatchmakingQueueRepository | Durable queue tickets, worker lease/fence, frozen reservation, destination, dispatch outbox and arrival ledger | Client state, map-vote decisions, live Player instances |
| MatchmakingQueueAdmissionService | Convert a server-locked lobby group into a durable party ticket; queued cancellation | Cross-server allocation or teleport |
| MatchmakingQueueWorker | Polling, lease ownership, roster packing, fair Threat selection, reservation commit, destination binding, dispatch wake-ups and eligible source rebind | Source-lobby membership mutation, client authorization |
| MatchmakingQueueDispatchService | Source-server subscription, local whole-party presence check, exact lobby lock validation and dispatch handoff | Queue authority or acknowledgement before destination arrival |
| MatchBackend | Shared reserved-server transfer facade; validates the durable queue reservation/outbox/attempt and invokes TeleportAsync | Queue record persistence or role assignment |
| MatchArrivalService | Trusted-source check and durable destination admission | Trusting TeleportData as roster/role authority |

## Fixed V1 queue invariants

- Social Waiting Room capacity: 1–24.
- Match roster: 2–12.
- Exactly one human Threat Controller; at least one Survivor.
- Target roster: 12. Full rosters launch immediately. Underfilled rosters require the 30-second fill window to expire.
- Parties are atomic: select the whole party or defer the whole party. Never split.
- A party larger than 12 is rejected at queue admission; it is not left in the queue forever and is not silently divided.
- Queue keys are map-scoped. Current source allowlist is `ForgottenValley` and `HollowForest`, matching current MapVoteService and RoleService source. The five-map expansion is a separate integration gate.

## Data contracts

### Queue ticket

Required fields:
- `TicketId`: stable idempotency identity derived from the locked lobby start token.
- `PartyId`, `PartyRevision`, `StartToken`.
- `SourceServerId`: source JobId.
- `Members[]`: UserId and JoinedAt.
- `EnqueuedAt`, `State`.

### Frozen reservation

Required fields:
- `ReservationId`, `MatchId`, `QueueId`, `MapId`, `QueueFence`.
- `SelectedTicketIds[]` and immutable `SelectedTickets[]`.
- `Roster[]`: UserId, JoinOrder, JoinedAt, PartyId, TicketId, Role, ThreatRole.
- Exactly one Threat and at least one Survivor.
- `ReservedServerId` and `PlaceId`, bound once and never replaced.
- `Arrivals`: durable UserId-to-accepted ledger.
- State progression: Reserved → DispatchReady → Arriving/Dispatched → Arrived → Completed. Completed requires a server-side durable result commit ID through CompleteReservation.

### Per-party outbox

Required fields:
- OutboxId, ReservationId, MatchId, TicketId, PartyId, PartyRevision, StartToken.
- SourceServerId, UserIds, State, Attempts, AttemptId, LeaseUntil, WorkerFence.
- Optional RecoveryDispatch and PreviousSourceServerId.
- Dispatch is not complete when MessagingService publishes or TeleportAsync returns. It is complete only when every ticket member has been durably admitted at MatchPlace.

## API responsibilities

### MatchmakingQueueAdmissionService

- `EnqueueLockedLobby(player, snapshot, startToken)`
  - Requires the host and a locked server-owned snapshot.
  - Validates map allowlist and party size.
  - Uses a stable ticket ID so retries cannot create duplicate party tickets.
- `CancelLobby(player, expectedRevision)`
  - Removes only a still-Queued ticket.
  - Then unlocks the lobby with an exact revision check.
  - A Reserved/Dispatching party returns MatchmakingPending; it is not falsely reported cancelled.

### MatchmakingQueueWorker

- `ProcessQueue(queueId)`, `ProcessOnce()`, `Start()`, `Destroy()`.
- Acquires/renews a DataStore lease and checks its fencing token before every mutation.
- Builds a deterministic whole-party roster.
- Calls RoleService/RoleHistoryStore for exactly one fair Threat selection.
- Uses a deterministic reservation identity anchored to the first selected ticket so worker retries repeat the same role-selection operation.
- Commits reservation, binds ReservedServerId and publishes per-source-server wake-ups.
- Polls DataStore continuously; MessagingService is only an acceleration layer.

### MatchmakingQueueDispatchService and MatchBackend

- Dispatch subscriber accepts only the current outbox attempt for its own SourceServerId.
- For a normal dispatch, it validates the exact private lobby start token and current not-yet-arrived party roster, then marks the lobby Transferring.
- MatchBackend `DispatchQueueParty(queueId, reservation, outbox, players, attemptId, sourceServerId)` verifies:
  - exact reservation/match/map/place identity;
  - current Dispatching state and exact AttemptId/SourceServerId;
  - all pending ticket members are present and are real Player instances in this server;
  - every supplied player belongs to the frozen ticket in the reservation.
- MatchBackend uses one immutable `TeleportOptions.ReservedServerId` and carries only lookup identifiers in TeleportData.
- The source server never acknowledges the outbox on TeleportAsync return.

### MatchArrivalService

- Validates SourcePlaceId and SourceGameId against the configured Lobby place/experience.
- Treats TeleportData as lookup hints only.
- Calls `MatchmakingQueueRepository:RecordArrival`, which verifies QueueId, ReservationId, MatchId, actual game.PrivateServerId, exact UserId/TicketId membership and current source server identity.
- Applies Role, ThreatRole, MapId, MatchId, QueueId, ReservationId, JoinOrder and JoinedAt from the durable reservation.
- Publishes PartyArrived only after every member of that ticket has arrived.
- Emits RosterCompleted only after the complete frozen match roster has arrived, adapting the reservation into MatchService's transfer-complete input shape with frozen RoleAssignments.

### Reservation completion and direct requeue

- `CompleteReservation(queueId, reservationId, matchId, resultCommitId)` is idempotent for the same durable result commit ID.
- It accepts only a fully Arrived reservation and verifies every frozen roster member has an arrival ledger entry.
- A different result commit cannot overwrite a completed reservation.
- EnqueueParty excludes Completed reservations from active-member de-duplication, allowing direct Results-to-Requeue after the result commit.
- The repository API and tests exist; the full MatchService/MatchRuntimeService result-commit caller remains an integration gate.

## Recovery and failure behavior

- DataStore errors return Pending and do not authorize admission or rollback.
- Expired worker leases can be taken over only with a higher fence.
- Dispatch attempt leases expire and are republished by the worker.
- Old/stale source messages are ignored when the outbox attempt no longer matches.
- Duplicate arrivals are idempotent.
- A partial party arrival records each accepted member; retries target only members not yet arrived, while preserving the party ticket.
- If the original source server dies and every not-yet-arrived member reconvenes in one new source server, the worker may rebind the expired outbox to that new JobId under its fence. The new server may dispatch only the frozen pending party members and skips the unavailable old in-memory lobby.
- If party members reconnect across multiple new servers, the party remains pending. Multi-server party reconstitution is not implemented; never split the party or silently reduce the roster.
- Reservation rollback is pre-dispatch only. A destination-bound or dispatched reservation is not released through the queued-ticket cancellation path.

## Verification requirements

- **Completed in GitHub Actions:** canonical vault and derived runtime workflows passed Luau compile, deterministic contract execution (23/23 cases) and all three Rojo project builds. See the implementation record for run links and file counts.
- Luau compile for all runtime/test files.
- Rojo build for Waiting Room, MatchPlace and isolated test project.
- Execute repository, worker and dispatch contract tests in Roblox runtime.
- Multi-server tests for DataStore contention, worker takeover, MessagingService outage/replay, TeleportInitFailed, partial arrival, duplicate arrival, source-server death, reconvened-party rebind and MatchPlace restart.
- Verify the MatchPlace RosterCompleted consumer/profile readiness/gameplay graph separately; queue arrival does not imply gameplay runtime is active.

## Current known limitations

- EscapeCoordinator source is synchronized but not yet composed into MatchPlace gameplay startup.

- Current queue allowlist has two legacy entries, not all five V1 maps. MapCatalog marks all five V1 maps `RuntimeReady=false`, so map voting/start remains fail-closed and no V1 map is currently production-playable.
- Parties larger than 12 are rejected. The current social-lobby model treats the lobby membership as one queue party; sub-party grouping inside a 24-player social hub is not implemented.
- Source-server rebind requires all not-yet-arrived members to reconvene in one new server. Cross-server reconvening is not implemented.
- MatchArrivalService now emits a MatchService-compatible transfer-complete record and MatchService applies the frozen RoleAssignments without rerunning Threat selection. MatchPlaceBootstrap still does not construct the full MatchRuntimeService/MatchService gameplay graph from RosterCompleted; reward/disconnect policy and map-template gates remain open.
- The 128-ticket / 32-reservation / 64-outbox limits are fail-closed prototype bounds, not production capacity or retention policy.
- CI compile/build is not live Roblox runtime verification.

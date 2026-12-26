# AFTERLIFE — MatchCoordinator API Contract v1.1

Status: Initial implementation committed; process-restart recovery remains incomplete.

## Purpose and ownership

MatchCoordinator owns start orchestration, transfer initiation, local operation guards, and bounded reconciliation. LobbyService owns lobby lifecycle and start tokens. MatchBackend owns durable reserved-server records, teleport calls, arrival records, and retry leases. WaitingRoomServer owns client requests and safe responses.

## Dependencies

- LobbyService
- Backend
- Players
- Config (validated TransferRecovery settings)
- Optional Logger

The bootstrap constructs one shared coordinator instance.

## Public API

- AcceptStart(player, snapshot, startToken)
- BeginTransfer(lobbyId, startToken, preparedMatch, snapshot)
- ReconcileStart(lobbyId, startToken)
- ReconcileTransfer(lobbyId, startToken)
- RecoverTransfer(lobbyId, startToken, player)
- Destroy()

## Start flow

1. WaitingRoomServer calls LobbyService:StartLobby(player).
2. LobbyService returns an authorized snapshot and secret server-side start token.
3. WaitingRoomServer calls MatchCoordinator:AcceptStart.
4. AcceptStart validates the exact snapshot/token and asks MatchBackend to PrepareMatch idempotently.
5. On definitive acceptance, WaitingRoomServer immediately calls BeginTransfer with the prepared match.
6. If preparation is uncertain, MatchCoordinator starts a bounded start-reconciliation watcher.
7. The watcher proceeds only after ReconcileStart returns Accepted with a valid prepared record and LobbyService still validates the exact start token.
8. A definitive rejection may be cancelled using the current revision. Pending is never treated as rejection.

## Transfer flow

BeginTransfer(lobbyId, startToken, preparedMatch, snapshot):
- Claims the local in-flight guard before yielding.
- Calls LobbyService:MarkTransferring with the exact token.
- Uses the authoritative snapshot returned by LobbyService.
- Reconciles the durable backend record.
- Launches only when backend status permits.
- Does not mark completion because TeleportAsync returned.
- Starts a bounded transfer watcher for Launched/Pending states.

## Reconciliation watchers

Initial provisional settings:
- StartReconcileAttempts = 12
- TransferReconcileAttempts = 24
- IntervalSeconds = 5

Start watcher:
- Pending continues within the bounded window.
- Accepted plus valid prepared record triggers BeginTransfer.
- Rejected may trigger revision-protected cancellation.
- Exhaustion leaves the lobby locked; it does not guess that the start failed.

Transfer watcher:
- Completed triggers LobbyService:CompleteTransfer(lobbyId, startToken, true).
- NotLaunched permits an idempotent launch attempt while the backend launch budget remains.
- Launched/Pending calls RetryFailedPlayers for confirmed failed non-arrived players.
- RetryLimitReached stops automatic retry.
- Uncertain states never cause an unguarded full-roster relaunch.

## Partial-arrival policy

MatchBackend retries only confirmed failed non-arrived players into the same ReservedServerId, using per-player retry leases and bounded attempts. The coordinator does not retry players already recorded as arrived.

If a failed player is no longer connected to the source server, or retry attempts are exhausted, the transfer remains unresolved for operator recovery.

## Completion

Only MatchBackend's durable Completed state is authoritative. The coordinator then calls LobbyService:CompleteTransfer with explicit trusted confirmation. Local completion state is set only after LobbyService succeeds.

## Shutdown and recovery limits

Destroy prevents new operations and stops local watchers while preserving durable backend records. It does not falsely complete pending transfers.

Current limitation: active watcher state is in memory. The next production step is a bounded process-start recovery path that enumerates or indexes durable pending transfers and reconciles them without creating duplicate launches.

## Current implementation

src/server/Services/MatchCoordinator.lua
src/server/Services/MatchBackend.lua

The coordinator is constructed by WaitingRoomBootstrap with the shared Config object. Both published PlaceIds remain zero sentinels, so startup intentionally fails closed until real values are supplied.


## Recovery ownership addendum — static review 2026-12-26

The current start/transfer watchers are process-local bounded loops. They stop after configured reconciliation windows or process destruction, and no startup enumeration/recovery queue is present in the inspected source. Define durable discovery of unresolved transfer records across Waiting Room server restarts, operator visibility, lease ownership, retry disposition, and terminal closure. A local watcher is an execution mechanism, not durable recovery ownership. Coordinate with TRANSFER-003 and existing TRANSFER-001 / LOBBY-005. See `04 - Research/23 - Transfer Recovery and Lobby Commitment Static Review.md`.

No source edits or tests were performed.

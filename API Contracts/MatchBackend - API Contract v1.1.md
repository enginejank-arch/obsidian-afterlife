# AFTERLIFE — MatchBackend API Contract v1.1

Status: Source implementation exists on main; transfer recovery contract remains incomplete; static-reviewed; process-restart recovery and operational behavior unverified.
Supersedes legacy AccessCode assumptions in v1.0.

## Purpose

MatchBackend prepares reserved match destinations, records transfer state durably, launches the authoritative roster, reconciles uncertain outcomes, and validates destination arrivals.

## Modern reserved-server routing

Use:
- HttpService:GenerateGUID(false) to create a ReservedServerId.
- Instance.new("TeleportOptions").
- TeleportOptions.ReservedServerId.
- TeleportService:TeleportAsync(placeId, players, options).

Do not make legacy ReserveServerAsync / ReservedServerAccessCode fields mandatory. Roblox Creator Docs state that the legacy access-code flow remains for backward compatibility and recommend ReservedServerId for new work.

Official source:
https://github.com/Roblox/creator-docs/blob/c8bbcdb645a1c1530019f35c33d5dcc8d6668d81/content/en-us/projects/teleport-private-servers.md

## Prepared match schema

- MatchId: non-secret correlation ID.
- LobbyId: authoritative lobby ID.
- StartToken: secret server-side idempotency credential.
- PlaceId: published MatchPlace ID.
- ReservedServerId: stable destination server ID.
- MapId: finalized map selection.
- RosterUserIds: unique authoritative roster sorted by UserId.
- Roster: authoritative UserId, JoinOrder, and Unix JoinedAt entries sorted by JoinOrder.
- Arrivals: server-recorded UserId map.
- FailedUserIds: server-recorded failed teleport map.
- RetryingUserIds: per-player retry lease map.
- RetryAttempts: per-player bounded retry count.
- LaunchAttempts: bounded full-roster launch count.
- State: Prepared, LaunchRequested, Launched, Pending, NotLaunched, Rejected, Cancelled, Completed.
- CreatedAt / UpdatedAt.

No AccessCode is required by the modern path. ReservedServerId is not sent to clients.

## Durable idempotency

The exact identity is (LobbyId, StartToken). Preparation retries recover the same MatchId and ReservedServerId. A new attempt must not replace a non-terminal record. Transfer records must survive process restarts.

The current implementation uses one DataStore record per lobby key. This assumes a lobby ID is unique and not reused after a terminal transfer.

## Preparation

PrepareMatch(player, snapshot, startToken):
- Validate the host and authoritative snapshot.
- Require 8–12 unique connected players.
- Require finalized MapId.
- Require configured MatchPlaceId.
- Create/recover the prepared record using UpdateAsync.
- Return the prepared-match object without credentials.

## Launch

LaunchTransfer(lobbyId, startToken, preparedMatch, snapshot):
- Claim the durable Prepared → LaunchRequested transition before TeleportAsync.
- Claim a local per-operation guard before yielding.
- Resolve Players from server-owned UserIds.
- Use ReservedServerId in TeleportOptions.
- Send only non-secret MatchId and LobbyId as TeleportData.
- Never interpret a successful request submission as confirmed arrival.
- If the outcome is uncertain, preserve Pending and do not launch again automatically.

## Reconciliation

- Prepared / NotLaunched: no active launch is confirmed; a launch may be attempted if the full-launch retry budget remains.
- LaunchRequested: outcome is uncertain; do not launch again.
- Launched: launch request succeeded; wait for destination arrivals.
- Pending: uncertain; do not launch again.
- Completed: every roster UserId has been durably recorded as arrived.
- RetryLimitReached: the bounded full-launch retry budget is exhausted.
- Rejected / Cancelled: definitive terminal preparation outcome.

TeleportInitFailed is recorded per player. Only when every roster member has a failure record and no arrival record may the transfer be marked NotLaunched.

## Arrival validation

RecordArrival(lobbyId, matchId, player, privateServerId):
- Validate the server Player.
- Read the durable transfer record.
- Require exact MatchId.
- Require actual game.PrivateServerId to match ReservedServerId.
- Require UserId to be in the authoritative roster.
- Require a launch-related state.
- Add the arrival idempotently with UpdateAsync.
- Mark Completed only when every roster UserId has arrived.

TeleportData is a lookup hint, not authorization. The backend record and actual reserved-server identity are authoritative.

## Partial arrivals and bounded retry

- The coordinator runs bounded reconciliation watchers for uncertain preparation and transfer outcomes.
- A full-roster launch is claimed durably before TeleportAsync and is capped by MaxFullLaunchAttempts.
- If no TeleportAsync call occurred because a roster member disconnected before launch, the backend returns the record to NotLaunched.
- TeleportInitFailed records failure per UserId.
- If every roster member failed and no one arrived, a bounded full-roster launch retry is permitted.
- If only some players failed, RetryFailedPlayers claims per-player retry leases and retries only those confirmed non-arrived players.
- Retries target the same PlaceId and ReservedServerId.
- Each player has a bounded MaxPlayerTransferRetries count and a lease that prevents concurrent retry calls.
- A full roster launch is capped by MaxFullLaunchAttempts.
- Current provisional settings: player retry limit 3, full launch limit 2, retry lease 90 seconds.
- RecordArrival clears that player's failure and retry lease.
- A partial group must never trigger an unguarded duplicate full-roster launch.
- If a player disconnects from the source place or the retry budget is exhausted, the record remains unresolved for operator recovery.
- Server-process restart recovery is still incomplete because the in-memory coordinator does not enumerate all pending transfer records at bootstrap.

## Current implementation status

Implemented in src/server/Services/MatchBackend.lua. The MatchPlace arrival adapter is in src/server/Services/MatchArrivalService.lua. MatchCoordinator includes bounded start and transfer reconciliation watchers. Both actual PlaceIds are deliberately invalid until supplied from the published experience.

## Open production gates

- Add process-restart enumeration/recovery for pending records.
- Define transfer-record retention and cleanup.
- Add operational alerting and an operator reconciliation tool.
- Define behavior for a match server that shuts down after partial arrival.
- Ensure the lobby record and match transfer record have compatible retention.
- Review the bounded retry values after operational telemetry is available.


## Static review addendum — 2026-12-26 (research 23)

RetryFailedPlayers currently claims a player with LeaseUntil + Attempt but no unique owner token. A yielding TeleportAsync can outlive the lease, allowing another process to claim the same player while the first worker is still active. Specify a durable retry claim token/generation, conditional side-effect/result ownership, and an explicit ambiguous-side-effect window. See `04 - Research/23 - Transfer Recovery and Lobby Commitment Static Review.md` (TRANSFER-002).

LaunchTransfer persists `LaunchRequested` before TeleportAsync. ReconcileTransfer returns Pending for this state and the source has no durable claim lease, restart enumerator, or operator disposition. Specify safe arrival/platform reconciliation and an operator-visible unresolved state; never blindly relaunch an ambiguous teleport. See TRANSFER-003.

TeleportInitFailed currently resolves the event against a process-local UserId mapping without an event-correlated operation ID. Define one active operation per player/destination, generation-conditional mapping, and treat uncorrelated notifications as diagnostic pending reconciliation. See TRANSFER-004.

No source changes or tests were performed.

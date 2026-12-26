# AFTERLIFE — MatchBackend API Contract v1.1

Status: Updated implementation direction based on official Roblox Creator Docs in GitHub.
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
- RosterUserIds: unique authoritative roster.
- Arrivals: server-recorded UserId map.
- FailedUserIds: server-recorded failed teleport map.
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

- Prepared / NotLaunched: no active launch is confirmed; a launch may be attempted.
- LaunchRequested: outcome is uncertain; do not launch again.
- Launched: launch request succeeded; wait for destination arrivals.
- Pending: uncertain; do not launch again.
- Completed: every roster UserId has been durably recorded as arrived.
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

## Partial arrivals

The initial implementation records per-player failures and arrivals. It does not yet implement a safe missing-player retry workflow. A partial group remains Launched/Pending and must not trigger a duplicate full-roster launch. Implement a separately idempotent retry of only confirmed non-arrived players before claiming full transfer recovery.

## Current implementation status

Implemented in src/server/Services/MatchBackend.lua. The MatchPlace arrival adapter is in src/server/Services/MatchArrivalService.lua. Actual PlaceId is deliberately invalid until supplied from the published experience.

## Open production gates

- Add missing-player retry/recovery.
- Define transfer-record retention and cleanup.
- Add operational reconciliation worker.
- Define behavior for a match server that shuts down after partial arrival.
- Ensure the lobby record and match transfer record have compatible retention.

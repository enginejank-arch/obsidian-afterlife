# AFTERLIFE — MatchArrivalService API Contract

Status: Initial implementation committed; match runtime integration pending.

## Purpose

MatchArrivalService is the MatchPlace admission gate. It must not allow a player into gameplay until the durable backend confirms that the player belongs to the expected reserved match.

## Dependencies

- Players
- MatchBackend
- PrivateServerId from game.PrivateServerId
- PlaceId from game.PlaceId
- ExpectedPlaceId from validated MultiplayerConfig

## PlayerAdded flow

1. Confirm this server is the configured MatchPlace.
2. Confirm game.PrivateServerId is non-empty and the server is a reserved server.
3. Read player:GetJoinData().TeleportData.
4. Require LobbyId and MatchId as non-secret correlation fields.
5. Call MatchBackend:RecordArrival with the actual game.PrivateServerId.
6. Backend verifies the durable record, exact MatchId, exact ReservedServerId, roster membership, and launch state.
7. Mark the player as admitted only after the durable arrival record succeeds.
8. Keep temporary persistence failures in Pending admission and retry; do not treat a transient DataStore outage as proof of an invalid transfer.
9. Reject an invalid or unauthorized arrival.

## Security

TeleportData is not proof of authorization. The backend record and actual reserved server identity are required. StartToken and ReservedServerId must not be exposed to the client.

## Current implementation

Implemented in src/server/Services/MatchArrivalService.lua and wired through src/match/MatchPlaceBootstrap.server.lua. The service currently marks AfterlifeMatchAdmission as Accepted only after durable validation.

## Deferred

- Arrival UX while admission is Pending.
- Safe handling of players who disconnect during pending admission.
- MatchService startup only after the complete roster is admitted.
- Recovery for partial arrivals and missing players.

# AFTERLIFE — MatchArrivalService API Contract

Status: Implemented and wired into MatchPlaceBootstrap.

## Purpose

Admit only players who were transferred from the configured LobbyPlace into the exact reserved MatchPlace server for a durable match record.

## Required validation

- MatchPlace runtime PlaceId equals Config.MatchPlaceId.
- The server is a reserved server with non-empty game.PrivateServerId.
- Player:GetJoinData returns TeleportData containing bounded MatchId and LobbyId.
- SourcePlaceId equals Config.LobbyPlaceId.
- SourceGameId equals the current experience GameId.
- MatchBackend record matches LobbyId, MatchId, and actual game.PrivateServerId.
- The record roster contains the player.
- MatchBackend durably records the arrival.

TeleportData contains only MatchId and LobbyId. It never contains StartToken or ReservedServerId.

## API

- HandlePlayerAdded(player)
- Start()
- Destroy()

## Server attributes

After successful backend admission:
- AfterlifeMatchAdmission = Accepted
- AfterlifeLobbyJoinedAt = verified Unix JoinedAt
- AfterlifeLobbyJoinOrder = verified lobby JoinOrder

Attributes are server-authored and are not authority for client-submitted requests.

## Events

- PlayerAdmitted: fires for each individually verified player after durable arrival recording.
- RosterCompleted: fires with the durable MatchBackend record after all roster UserIds have arrived.

PlayerProfileSessionService listens to PlayerAdmitted in MatchPlace. MatchRuntimeService listens to RosterCompleted and waits for every profile to load before initializing the match.

## Failure behavior

- Invalid source, transfer data, reserved server, roster, or match record fails closed.
- Transient backend errors remain Pending and are retried within the configured admission retry window.
- Duplicate arrivals are idempotent.
- No match gameplay begins from client-supplied transfer data alone.

## Current implementation

src/server/Services/MatchArrivalService.lua
src/match/MatchPlaceBootstrap.server.lua


## Lifecycle cancellation addendum — static review 2026-12-26

The current implementation can yield inside backend admission and resume after Destroy. A future source correction must give every admission worker a captured lifecycle generation/token, invalidate it during Destroy, and re-check it after every yielding backend operation and immediately before setting admission attributes or firing PlayerAdmitted/RosterCompleted. Delayed retry callbacks must carry the same token. No event may be published after teardown. See `04 - Research/19 - Admission Profile and Objective Graph Static Review.md` (ARRIVAL-002). This is a design requirement only; source was not changed.

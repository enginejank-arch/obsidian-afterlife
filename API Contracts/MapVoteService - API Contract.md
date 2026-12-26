# AFTERLIFE — MapVoteService API Contract

Version: 1.0
Status: Implementation committed; runtime integration pending.

## Purpose and ownership

MapVoteService owns temporary vote windows, eligible voter checks, vote counts, tie resolution, and final map selection. LobbyService remains the sole owner of the lobby record and commits the final MapId. MapVoteService must never mutate LobbyService internal tables.

Supported map IDs:
- ForgottenValley
- HollowForest

## Required dependencies

- Players
- LobbyService
- Clock
- Random

## Required operations

- StartVote(lobbyId, durationSeconds)
- CastVote(player, lobbyId, mapId)
- GetVoteSnapshot(lobbyId)
- FinalizeVote(lobbyId)
- CancelVote(lobbyId)
- Destroy()

## Rules

- A vote can start only for an existing Open lobby.
- The vote duration must be an integer from 5 through 120 seconds.
- Each current lobby member may hold one vote.
- A member may change their vote before the deadline.
- Non-members and disconnected players cannot vote.
- Counts are derived from server-owned vote records.
- At the deadline, only votes from current lobby members count.
- A tie is resolved by server-side random selection among tied map IDs.
- No votes means no map selection. The vote closes and the host may start a new vote.
- Starting a new vote clears any stale previous MapId through LobbyService.
- Finalization commits the winning MapId through LobbyService:SetMapSelection.
- The selected MapId is included in safe lobby snapshots.
- StartLobby is rejected until a MapId has been committed.

## Security

Clients cannot set the selected map directly, change vote totals, extend the vote window, or finalize a vote. The adapter may expose StartVote only to the current host; CastVote derives the lobby from the caller's server-side membership.

## Current implementation

Implemented in src/server/Services/MapVoteService.lua. WaitingRoomServer exposes StartMapVote, CastMapVote, and GetMapVote. LobbyService exposes ClearMapSelection and SetMapSelection.

## Deferred

- Map vote UI and live count presentation.
- Public matchmaking auto-starting a vote at the correct point in lobby fill.
- Private group vote continuity between completed matches.
- Anti-collusion policy for coordinated vote manipulation.

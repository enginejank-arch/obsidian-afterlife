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


## Static source reconciliation — 2026-12-26

Status clarification: Source module exists on `main`; current behavior was statically reviewed. Runtime integration and operational behavior remain unverified.

Exact source observations:
- Constructor requires Players and LobbyService; Clock and Random are optional and default to os.clock and Random.new().
- StartVote clears prior MapId before opening a new vote.
- CastVote replaces the caller's previous vote.
- GetVoteSnapshot exposes aggregate counts only, not per-user selections.
- FinalizeVote filters votes against current lobby membership.
- No-vote finalization sets Finalized=true and SelectedMapId=nil, returning NoVotes. The host can start a new vote because StartVote permits replacing a finalized vote.
- CancelVote removes the in-memory state, but the reviewed WaitingRoomServer/LobbyService lifecycle does not invoke it on lobby closure.
- Destroy clears all vote records.

### Required lifecycle follow-up

The service should receive an idempotent lobby-closed lifecycle notification and call CancelVote for that lobby. Cancellation must be serialized against FinalizeVote or use a generation token so a deferred finalizer cannot commit after cancellation. This is a missing lifecycle integration, not a missing CancelVote API.

The source also stores vote state only in memory. A process restart discards active votes; no persistence requirement has been approved.

No source code, tests, runtime behavior, Studio settings, or deployment were changed.

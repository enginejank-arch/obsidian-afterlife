# AFTERLIFE — MapVoteService API Contract v1

Status: Source module exists on main; this contract records current public module behavior and required lifecycle follow-up. Static-reviewed; integration and operational behavior unverified.

## Purpose

Server-authoritative map voting for Open Waiting Room lobbies. The service stores per-lobby vote state and commits the winning map through LobbyService.

## Source module

`src/server/Services/MapVoteService.lua`

## Dependencies

- `Players`: current connected-player authority.
- `LobbyService`: GetSnapshot, ClearMapSelection, SetMapSelection.
- Optional `Clock`: non-yielding clock function; defaults to os.clock.
- Optional `Random`: random source; defaults to Random.new().

Constructor validates dependencies and clock function.

## Supported maps

- `ForgottenValley`
- `HollowForest`

No client-supplied map identifier outside this allowlist is accepted.

## API

### `StartVote(lobbyId, durationSeconds)`

- Requires service available.
- Requires string lobby ID.
- Duration must be an integer from 5 through 120 seconds.
- Requires existing Open lobby.
- Rejects when an unfinalized vote already exists for the lobby.
- Clears existing LobbyService map selection before creating the vote.
- Creates state with StartedAt, EndsAt, empty Votes, and Finalized=false.
- Returns `true, snapshot, nil` or `false, nil, reason`.

### `CastVote(player, lobbyId, mapId)`

- Requires connected Player instance.
- Requires supported map ID.
- Requires active, unfinalized vote and current time before EndsAt.
- Requires existing Open lobby and current membership.
- One vote per UserId; a later vote replaces the prior selection.
- Returns updated aggregate snapshot.

### `GetVoteSnapshot(lobbyId)`

Returns LobbyId, StartedAt, EndsAt, aggregate VoteCounts, Finalized, and SelectedMapId. It does not expose the per-user vote table.

### `FinalizeVote(lobbyId)`

- Requires service available, existing vote, and current time at/after EndsAt.
- Requires lobby still exists and remains Open.
- Counts only votes from current lobby members.
- If no valid votes exist, marks vote finalized with no SelectedMapId and returns `NoVotes`.
- If one map has more votes, selects it.
- If tied, selects randomly from the tied map candidates.
- Commits selection through LobbyService:SetMapSelection.
- On commit failure, the vote remains unfinalized for a later retry.
- On success, returns selected map, counts, and resulting lobby revision.

### `CancelVote(lobbyId)`

Removes vote state for the supplied lobby ID. It is idempotent for absent entries. Current WaitingRoomServer/ LobbyService lifecycle does not call it when a lobby closes.

### `Destroy()`

Marks service destroyed and clears all vote state.

## Lifecycle and integration requirements

1. LobbyService remains the authority for lobby state and map selection.
2. WaitingRoomServer must authorize StartVote as host before invoking the service.
3. MapVoteService itself verifies membership for CastVote.
4. Vote finalization must not mutate a non-Open lobby.
5. Lobby closure must cancel and release the corresponding vote state through an idempotent lifecycle hook. This hook is not currently wired in the reviewed source.
6. CancelVote must be safe if called while finalization is pending; the caller must serialize lifecycle transitions or use a generation/version check.
7. No-vote behavior is currently a terminal finalized vote without map selection. StartLobby then remains blocked by MapSelectionRequired. Product owner must decide whether to require a new vote, allow host selection, or approve a deterministic default.
8. Vote state is currently in-memory only. Server restart discards active votes; no persistence requirement has been approved.
9. Closed lobby retention and vote diagnostic retention must share an explicit bounded policy; no retention duration is assumed.

## Error reasons currently present in source

- ServiceUnavailable
- InvalidLobbyId
- InvalidVoteDuration
- LobbyNotOpen
- VoteAlreadyActive
- InvalidPlayer
- InvalidMapId
- VoteNotActive
- VoteClosed
- NotInLobby
- VoteNotFound
- VoteStillOpen
- NoVotes

Underlying LobbyService errors may also be returned.

## Security and privacy

- Do not expose individual player votes through snapshots.
- Keep host authorization in the trusted server adapter.
- Keep membership validation in MapVoteService.
- Client requests may only provide the action and map ID; server derives lobby membership from LobbyService.
- Do not trust client vote totals or selected-map claims.

## No-testing / no-implementation boundary

This contract documents current source and follow-up requirements only. No source code, tests, runtime behavior, Studio settings, or deployment were changed.

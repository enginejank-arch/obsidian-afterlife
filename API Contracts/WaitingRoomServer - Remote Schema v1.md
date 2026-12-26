# AFTERLIFE — WaitingRoomServer Remote Schema v1

Status: Initial adapter implementation committed.

## Remote instances

Folder: ReplicatedStorage.AfterlifeRemotes

- RemoteFunction: LobbyRequest
- RemoteEvent: LobbyNotification

LobbyRequest is a strict action envelope. Unknown actions and unexpected fields are rejected. Player identity is always derived from the RemoteFunction caller.

## Client request payloads

| Action | Allowed fields |
|---|---|
| CreateLobby | Action, Settings |
| JoinLobby | Action, LobbyId |
| JoinPrivateLobby | Action, LobbyId |
| LeaveLobby | Action |
| UpdateLobbySettings | Action, Settings |
| SetReady | Action, Ready |
| GrantPrivateInvite | Action, TargetUserId |
| StartMapVote | Action, VoteDurationSeconds |
| CastMapVote | Action, MapId |
| GetMapVote | Action |
| GetPublicLobbies | Action |
| GetLobbySnapshot | Action, LobbyId |
| StartLobby | Action |
| CancelStart | Action, ExpectedRevision |

Settings accepts only Capacity and Privacy. MapId accepts only ForgottenValley or HollowForest. TargetUserId must be a positive integer and is resolved to a server Player.

## Response schema

- Success: boolean
- Snapshot: safe server-generated snapshot or nil
- Reason: fixed client-safe allowlist value or nil

Never return StartToken, ReservedServerId, backend transfer records, Player references, or internal exception text.

## Notifications

LobbyNotification sends:
- Type: server-generated change type
- Snapshot: safe copied lobby snapshot

Notifications are delivered only to players currently in the snapshot membership. Private lobby data is not broadcast to unrelated clients.

## Rate limiting

Per-player token buckets are configured centrally in MultiplayerConfig. Initial values are provisional and must be reviewed using production telemetry before public release. Rate-limit rejection must not mutate lobby state.

## Start flow

1. LobbyService validates host, readiness, player count, and finalized MapId, then returns a locked snapshot and secret token.
2. MatchCoordinator validates the current locked revision and prepares/reconciles the match.
3. If preparation is definitively rejected, the adapter may attempt revision-protected CancelStart.
4. If preparation is pending or uncertain, preserve the start; do not cancel.
5. On accepted preparation, immediately call BeginTransfer.
6. Once the lobby is Transferring, do not reopen it because of a timeout.
7. The client receives only safe status and snapshot data.

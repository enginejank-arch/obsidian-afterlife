# AFTERLIFE Lobby Snapshot and Map Vote Projection Contract

Version: 1.0
Status: Proposed source-reconciled contract — implementation not authorized
Related: [[Client Protocol and Presentation Contract]], [[Security and Remote Authorization Contract]], [[Client Journey, Remote Protocol, and HUD Surface Coverage Blueprint]], [[Lobby Snapshot, Map Vote, and Client Projection Contract Review]]

## 1. Authority

- LobbyService owns lobby membership, host, privacy, capacity, selected map, state, and lobby revision.
- MapVoteService owns the active vote, individual server-held votes, aggregate counts, finalization, and winner selection.
- WaitingRoomServer is the client-facing adapter. It validates requests and returns sanitized projections.
- The client renders projections and sends intent only. It does not own membership, readiness, vote counts, winner selection, lobby state, or revisions.

## 2. Current source projection (as-is)

### Lobby snapshot

- Id
- HostUserId
- Privacy
- Capacity
- MapId
- State
- Revision
- Members[]: UserId, JoinOrder, JoinedAt, Ready
- CreatedAt
- UpdatedAt

### Vote snapshot

- LobbyId
- StartedAt
- EndsAt
- VoteCounts: ForgottenValley, HollowForest
- Finalized
- SelectedMapId

Successful FinalizeVote returns a distinct winner result with LobbyId, SelectedMapId, VoteCounts, Finalized, and LobbyRevision. NoVotes returns a failure reason with no snapshot.

These are current source facts, not a guarantee of stable future wire compatibility.

## 3. Client interpretation

- Lobby Revision orders lobby mutations only.
- Vote counts require a distinct future VoteRevision; Lobby Revision does not change on CastVote.
- Vote StartedAt/EndsAt currently use the server-local monotonic clock. Do not treat as UTC.
- Lobby CreatedAt/UpdatedAt and member JoinedAt use different default clock domains.
- Client-side countdowns are advisory; server deadline checks are authoritative.
- A vote click is pending local intent until server acceptance.
- No client-side vote winner or count calculation is authoritative.
- NoVotes is a terminal state with no selected map.
- A full snapshot query is the recovery path where the current adapter exposes one; no RemoteEvent replay guarantee exists.

## 4. Future versioned envelope requirements

A future protocol revision should define ProtocolVersion, RequestId, AggregateType, AggregateId, AggregateRevision, SnapshotKind, EventId, stable public reason, explicit time domain, and schema version. A vote aggregate must have its own lifecycle identity and revision, separate from lobby revision.

Any wire change requires an explicit migration and compatibility plan. Existing source behavior must not be silently described as if it already provides these fields.

## 5. Privacy and security

- Do not expose individual voter identity or selection unless a separate approved product policy explicitly requires it.
- Never expose Player Instances, server-only member fields, start tokens, profile keys, or backend identifiers.
- Validate membership and lobby state on every vote mutation.
- Server filters final counts to current eligible lobby members.
- Rate-limit queries and mutations using owner-approved budgets; current defaults are provisional.

## 6. Failure and resync

Clients distinguish InvalidRequest, NotInLobby, LobbyNotOpen, VoteNotActive, VoteClosed, VoteStillOpen, NoVotes, RateLimited, and InternalError where surfaced by the adapter. Pending and terminal states must not be collapsed into one generic success state. Reconnect requires authoritative snapshot resync; missed RemoteEvents are not assumed replayable.

## 7. Non-goals

This contract does not approve map options beyond the current source IDs, vote duration policy, tie policy, client polling cadence, retention, timestamps migration, UI design, or any source implementation.

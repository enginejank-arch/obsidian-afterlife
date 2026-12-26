# Wave 54 — Lobby Snapshot, Map Vote, and Client Projection Contract Review

Date: 2026-12-26
Status: Source-reconciled design review; no implementation authorized
Game source branch: main
Source revisions:
- `LobbyService.lua` — `7a26d1dbfe7de81c324168119a7e824b07d2c2d9`
- `MapVoteService.lua` — `5827da1724bfe8287262e477e420a7c53d8434e2`
- `LobbyPolicy.lua` — `5f6a7412e350736fbb62827c11c5814541df8a55`
- `MultiplayerConfig.lua` — `3cacff933d2cc41a58e73092adb052ab1029d58`
- `WaitingRoomServer.lua` — `1d7f082c91527968638430ca6315ddcc763b6c0d`
Related: [[Client Journey, Remote Protocol, and HUD Surface Coverage Blueprint]], [[Client Surface and Remote Traceability Matrix]], [[AFTERLIFE Client Protocol and Presentation Contract]], [[AFTERLIFE Security and Remote Authorization Contract]]

## 1. Executive summary

Wave 54 expands the Wave 53 remote inventory to the exact lobby snapshot and map-vote projection structures. It confirms:
- Lobby snapshots are copied projections with top-level lobby identity, host, privacy, capacity, selected map, state, revision, member list, and creation/update timestamps.
- Member entries expose UserId, JoinOrder, JoinedAt, and Ready. The Player Instance and server-only member fields are not included in the snapshot.
- Lobby revision increments on lobby mutations through `_touch`; vote cast/count changes do not touch the lobby revision.
- Map vote snapshots expose LobbyId, StartedAt, EndsAt, VoteCounts, Finalized, and SelectedMapId.
- Individual voter identities and individual votes are not exposed in the vote snapshot.
- The current RemoteEvent only carries lobby change type and lobby snapshot. It does not carry vote counts or vote lifecycle events.
- Vote counts therefore require explicit GetMapVote requests under the current adapter; no vote-update push event is implemented in the inspected source.
- The current default LobbyService clock is `os.clock`, while member JoinedAt defaults to `os.time`. The two fields use different clock domains; clients must not compare them as if they shared an epoch.
- Vote timing also uses the injected `os.clock` domain. It is suitable as a server-local elapsed-time basis, not as a portable wall-clock timestamp.

These are source observations, not an assertion that all clients consume these fields. No client code was found.

## 2. Exact lobby snapshot schema

The source `copySnapshot` projection returns:

| Field | Type / shape | Source | Client interpretation |
|---|---|---|---|
| Id | string | lobby.Id | Opaque lobby identifier; do not parse or construct |
| HostUserId | number or nil | lobby.HostUserId | Display host identity only through an approved player-name projection; do not infer authority client-side |
| Privacy | `Public` or `Private` | lobby.Privacy | Display state, not an access token |
| Capacity | integer | lobby.Capacity | Maximum member slots |
| MapId | string or nil | lobby.MapId | Currently `ForgottenValley`, `HollowForest`, or nil |
| State | `Open`, `Locked`, `Transferring`, `Closed` | lobby.State | Server-owned lifecycle state |
| Revision | positive integer | lobby.Revision | Monotonic within this in-memory lobby instance as touched; do not assume durable/global revision |
| Members | array | copied and sorted by JoinOrder then UserId | Roster projection |
| CreatedAt | number | `_now()` at creation | Uses injected LobbyService clock; default `os.clock` |
| UpdatedAt | number | `_now()` on mutation | Same clock domain as CreatedAt |

### Member item

| Field | Type | Notes |
|---|---|---|
| UserId | number | Player identity key |
| JoinOrder | number | Monotonic lobby-service join sequence |
| JoinedAt | number | Uses `_wallClock()`; default `os.time` |
| Ready | boolean | Server-owned readiness state |

The live member object also contains a Player reference, but `copySnapshot` deliberately does not replicate it. Never add Player Instances or server-only member metadata to a client projection.

## 3. Snapshot invariants and revision semantics

Source observations:
- A new lobby starts at Revision 1.
- `_touch` increments Revision and updates UpdatedAt.
- Member join, leave, PlayerRemoving, settings update, readiness update, map selection/clear, start lock/cancel, transfer-state change, and transfer completion touch the lobby.
- Vote creation calls ClearMapSelection, which touches and publishes a lobby snapshot.
- CastVote changes only MapVoteService's in-memory vote state; it does not touch LobbyService or publish LobbyChanged.
- Vote finalization with a winner calls SetMapSelection, which touches and publishes the resulting lobby snapshot.
- Vote finalization with no votes sets MapVoteService state Finalized and SelectedMapId=nil, but does not touch or publish a lobby snapshot.
- GetPublicSnapshots includes only State=Open and Privacy=Public and sorts by Id.
- A private snapshot is hidden from non-members by the WaitingRoomServer adapter. A non-member cannot inspect a non-open public lobby.

Proposed client rules:
1. Treat Revision as the ordering field for the lobby aggregate only.
2. Do not use Lobby Revision as a vote revision; vote cast/count mutations do not increment it.
3. Ignore a lobby snapshot only when the client can establish it is older than the last accepted snapshot from the same lobby lifecycle. Lobby IDs are opaque; a closed lobby followed by a newly created lobby is a distinct lifecycle.
4. A lobby notification is a projection update, not a durable event log.
5. After reconnect or a detected gap, request GetLobbySnapshot when the caller is authorized; do not assume missed events are replayed.
6. Do not assume Closed snapshots remain discoverable through public listing.
7. Treat nil HostUserId as a valid source state in Transferring/empty or Closed lifecycle cases; it is not automatically a corrupt snapshot.

## 4. Clock-domain hazard

LobbyService constructor defaults:
- `Clock = os.clock`
- `WallClock = os.time`

The lobby projection sets:
- CreatedAt and UpdatedAt from `_now()` (default monotonic process clock).
- Member JoinedAt from `_wallClock()` (default Unix wall clock).

MapVoteService defaults its clock to `os.clock` and uses it for StartedAt and EndsAt.

Implications:
- CreatedAt/UpdatedAt and JoinedAt are not comparable timestamps under defaults.
- MapVote StartedAt/EndsAt are server-local monotonic values; do not render them as calendar dates or compare them with client wall clock.
- A client countdown may be a visual estimate only. The server's VoteClosed/VoteStillOpen and FinalizeVote result remain authoritative.
- If a future protocol needs user-visible absolute timestamps, define a single explicit UTC epoch field and document clock-skew behavior. Do not silently reinterpret current fields.

No code change is proposed in this review; any timestamp schema migration needs explicit design and implementation authorization.

## 5. Exact map-vote snapshot

The ordinary GetVoteSnapshot projection returns:

| Field | Type | Meaning |
|---|---|---|
| LobbyId | string | Lobby aggregate identifier |
| StartedAt | number | Server-local monotonic start reading |
| EndsAt | number | Server-local monotonic deadline |
| VoteCounts | object | `{ ForgottenValley: number, HollowForest: number }` |
| Finalized | boolean | Whether vote is terminal |
| SelectedMapId | string or nil | Winner if selected; nil for no-vote finalization |

When FinalizeVote succeeds with a winner, it returns a slightly different object:
- LobbyId
- SelectedMapId
- VoteCounts
- Finalized=true
- LobbyRevision (the revision returned by SetMapSelection)

That winner result omits StartedAt and EndsAt. Do not assume every vote snapshot path has identical fields. A future versioned contract should normalize the shape explicitly.

### Vote privacy

The snapshot includes aggregate counts only. It does not expose:
- voter UserIds;
- each voter's selected map;
- vote-change history;
- per-player eligibility explanations.

The current CastVote implementation allows a member to overwrite their own vote before deadline. Aggregate counts are recalculated from the current per-user vote map.

## 6. Vote lifecycle and edge cases

1. StartVote requires an existing Open lobby, a whole-number duration from 5 through 120 seconds, and no active unfinalized vote.
2. StartVote clears current MapId first, causing a lobby revision change and LobbyChanged publication.
3. StartVote stores StartedAt and EndsAt using the MapVoteService clock and returns a vote snapshot.
4. CastVote requires a connected Player, one of the two hard-coded map IDs, an active non-finalized vote, a non-expired deadline, an Open lobby, and current membership.
5. GetVoteSnapshot computes counts from the current vote map; it does not return voter identities.
6. FinalizeVote refuses before EndsAt and requires the lobby still be Open.
7. FinalizeVote counts only votes from current lobby members.
8. A positive tie is broken randomly after sorting candidate map IDs; the sort gives stable candidate ordering, but selection remains random.
9. NoVotes finalizes the vote with no SelectedMapId and returns `false, nil, "NoVotes"`.
10. A successful winner commits MapId to LobbyService, incrementing lobby Revision and publishing LobbyChanged.
11. The WaitingRoomServer StartMapVote handler schedules a delayed FinalizeVote call but does not expose its return value through a dedicated completion event.
12. No dedicated vote-changed notification is emitted when CastVote changes counts.

## 7. Current client refresh and rate-limit implications

Source defaults in MultiplayerConfig are provisional:
- GetMapVote: token bucket Capacity 8, RefillPerSecond 2.
- GetLobbySnapshot: Capacity 8, RefillPerSecond 2.
- GetPublicLobbies: Capacity 6, RefillPerSecond 1.
- CastMapVote: Capacity 3, RefillPerSecond 1/3.
- StartMapVote: Capacity 1, RefillPerSecond 1/30.

These values are active source defaults but explicitly provisional and must not be treated as approved production budgets.

Design implications:
- Do not build a high-frequency vote polling loop from the client. It can exhaust the request budget and is unnecessary for the current design.
- A future push event for aggregate vote counts would need a stable event envelope, lifecycle identity, rate budget, and resync query.
- If polling is retained, define a conservative backoff, stop polling after Finalized, and reconcile on focus/reconnect without assuming a fixed universal interval.
- The client must not optimistically update authoritative VoteCounts after a click; display local pending selection separately until the server response returns.

## 8. Contract normalization proposal (not current implementation)

A future versioned lobby projection should specify:
- ProtocolVersion;
- AggregateType and AggregateId;
- AggregateRevision;
- SnapshotKind (full vs patch);
- server-issued EventId for push events;
- RequestId for request/response correlation;
- stable public reason code;
- explicit timestamp domain (UTC epoch vs server-monotonic duration);
- schema version for nested roster and vote structures;
- compatibility and unknown-field behavior.

A future vote projection should specify:
- VoteId or vote lifecycle generation;
- LobbyId;
- VoteRevision independent of Lobby Revision;
- StartedAt/EndsAt with explicit time domain;
- allowed MapOptions catalog revision;
- aggregate counts;
- Finalized;
- SelectedMapId;
- terminal reason (e.g. WinnerSelected or NoVotes);
- LobbyRevision only as a separate cross-aggregate reference.

Do not introduce these fields into the existing wire format without a deliberate protocol version and migration plan.

## 9. Findings and gaps

| ID | Finding | Severity / consequence | Required disposition |
|---|---|---|---|
| PROJ-001 | Lobby CreatedAt/UpdatedAt and member JoinedAt use different default clock domains | High for display/sort/elapsed calculations | Explicit timestamp semantics; no client comparison today |
| PROJ-002 | Vote snapshot lacks independent revision | High for ordering/reconciliation | Add vote lifecycle/revision in future protocol design |
| PROJ-003 | Vote counts do not publish on CastVote | High for live vote UX | Define push or conservative refresh contract |
| PROJ-004 | StartMapVote delayed finalization result is not surfaced through a vote event | Medium/high for no-vote and terminal UX | Define terminal vote projection and resync path |
| PROJ-005 | Successful finalization response differs from ordinary GetVoteSnapshot shape | Medium for typed clients | Normalize versioned response shape |
| PROJ-006 | Lobby Revision does not advance for vote count changes | High if clients misuse it for all lobby activity | Separate aggregate revisions |
| PROJ-007 | No-vote terminal state has no dedicated notification | Medium/high for waiting UI | Publish a vote terminal projection in future design |
| PROJ-008 | Polling limits are provisional and token-bucket based | Medium for client refresh architecture | Avoid fixed high-rate polling; owner-approved budget later |
| PROJ-009 | Map options are hard-coded in MapVoteService and lobby policy | Medium for content extensibility | Versioned map catalog/content manifest later |
| PROJ-010 | Lobby snapshots are in-memory and not durable | High for reconnect/restart assumptions | Keep lifecycle/transfer authority separate; no durable snapshot claim |

## 10. Owner decisions and release gates

No owner decision is resolved here. Relevant dependencies include:
- OWNER-001/006: roster, readiness, map-vote/no-vote and start policy.
- OWNER-004/005: empty lobby and retention.
- OWNER-007–012: transfer/rejoin and participant lifecycle.
- OWNER-013–019: map catalog, map identity, objective and outcome.
- OWNER-027–032: operations, retention, production and release evidence.

Gate linkage:
- G1: policy-approved map vote and lobby semantics.
- G2: reconnect/resync and durable lifecycle correctness.
- G3: destination runtime admission and match state.
- G4: versioned map catalog and actual content.
- G5: complete client projection and screen behavior.
- G7: operational observability for stuck votes/transfers and safe reconciliation.

## 11. Deferred ideas

- Typed snapshot schema definitions with field optionality and enum registries.
- Lobby and vote aggregate sequence diagrams, including no-vote and tie paths.
- Vote event push protocol and server-side event coalescing design.
- UTC display timestamp plus monotonic deadline contract.
- Snapshot resync response and compatibility matrix.
- Map catalog revision and per-map presentation metadata.
- Lobby browser card information hierarchy and privacy-safe host display.
- State transition table for Open → Locked → Transferring → Closed.
- Vote lifecycle cleanup/retention policy and stale state reconciliation.
- Static contract-to-source field drift report.

## 12. Explicit non-actions

No game source or client code, remote, schema, Rojo mapping, UI asset, map catalog, configuration, or platform setting changed. No tests, Studio sessions, simulations, visual validation, publishing, deployment, monetization setup, or playtesting occurred. No owner decision, polling interval, retention rule, time format migration, or production rate budget was approved.

V1 remains incomplete, operationally unverified, and not monetized. Human playtesting remains deferred until a complete, operational, monetized V1 exists and the owner separately authorizes it.

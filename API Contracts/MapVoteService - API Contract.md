# Ruined Season — MapVoteService API Contract

**Version:** 1.0  
**Status:** Proposed contract — owner approval pending; implementation pending  
**System:** Lobby Map Selection / Public and Private Voting  
**Execution boundary:** Design only. No source implementation, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Purpose

MapVoteService owns one server-authoritative map vote lifecycle for an eligible lobby/context. It stores votes in memory for the current lobby server and commits the selected MapId through LobbyService. It does not own lobby membership, match transfer or map loading.

The current source implementation supports one initial lobby vote only. Public matchmaking voting and private between-match voting require separately approved contexts and are not assumed implemented.

## 2. Ownership

- MapVoteService owns VoteId/VoteRevision, vote eligibility, vote counts, tie resolution, finalization and cancellation.
- LobbyService owns lobby state, membership, host, MapId selection and lobby revision.
- WaitingRoomServer owns RemoteFunction request validation, rate limits and client notifications.
- MatchCoordinator owns match start/transfer after map selection.
- MapLoader owns loading the selected map after destination admission.
- Client presents a safe vote snapshot only.

MapVoteService cannot mutate LobbyService private tables; it uses GetSnapshot/ClearMapSelection/SetMapSelection public methods.

## 3. Constructor

MapVoteService.new(dependencies)

Required:
- Players;
- LobbyService;
- Clock;
- Random or approved deterministic tie-break provider;
- optional Config with vote duration/context policy;
- Logger.

## 4. Vote envelope

- VoteId: server-generated unique ID for one vote generation.
- VoteRevision: monotonic revision for vote state.
- LobbyId and LobbyRevisionAtStart.
- VotingContext: InitialLobby, PublicQueue or PrivateBetweenMatch only when approved.
- StartedAt/EndsAt.
- EligibleRosterRevision and eligible UserIds.
- Votes keyed by UserId with latest MapId and vote revision.
- Finalized/Cancelled/NoVotes state.
- SelectedMapId and VoteCounts.
- TieBreakPolicyVersion.

Client cannot supply VoteId, VoteRevision, eligible roster, vote counts, tie result or lobby revision.

## 5. Public API proposal

### StartVote
StartVote(hostPlayer, lobbyId, durationSeconds, context, expectedLobbyRevision):
- Succeeded, voteSnapshot, nil
- AlreadyApplied, originalVoteSnapshot, nil
- Rejected, nil, reason
- Conflict, nil, reason
- Pending, nil, reason
- Unavailable, nil, reason

Validates exact connected host Player, Open lobby, expected lobby revision, approved voting context, map allowlist and duration bounds. It clears prior MapId through LobbyService and creates a new VoteId/VoteRevision.

### CastVote
CastVote(player, lobbyId, voteId, mapId):
- Succeeded, voteSnapshot, nil
- AlreadyApplied, voteSnapshot, nil
- Rejected, nil, reason
- Conflict, nil, reason
- Pending, nil, reason
- Unavailable, nil, reason

Validates exact connected Player, current lobby membership, eligible roster revision, current VoteId, open/unexpired state and map allowlist. One current vote per UserId; a new vote replaces that member's prior vote.

### GetVoteSnapshot
GetVoteSnapshot(player, lobbyId):
- Found, safeVoteSnapshot, nil
- NotFound, nil, reason
- Pending, nil, reason
- Unavailable, nil, reason

Only current lobby members receive the safe snapshot. No hidden UserIds or private party metadata are exposed.

### FinalizeVote
FinalizeVote(lobbyId, voteId, expectedVoteRevision):
- Finalized, voteSnapshot, nil
- AlreadyFinalized, originalVoteSnapshot, nil
- NoVotes, voteSnapshot, reason
- Cancelled, voteSnapshot, reason
- Conflict, nil, reason
- Pending, nil, reason
- Unavailable, nil, reason

Must match the exact VoteId and expected revision. A stale delayed timer cannot finalize a newer vote. Finalization filters to currently eligible roster members and commits SelectedMapId through LobbyService.SetMapSelection.

### CancelVote
CancelVote(lobbyId, voteId, reasonCode):
- Cancelled, voteSnapshot, nil
- AlreadyCancelled, originalVoteSnapshot, nil
- Conflict, nil, reason
- Pending, nil, reason
- Unavailable, nil, reason

A lobby transition away from Open invalidates/cancels the current vote. Cancelled vote cannot be finalized later.

## 6. Tie and no-vote policy

Current source uses a random tie-break among tied leaders. This is not an approved product policy until owner confirms it.

Possible policies:
- Random among tied maps;
- host chooses among tied maps;
- deterministic rotation among tied maps.

NoVotes currently leaves MapId nil, so LobbyService.StartLobby returns MapSelectionRequired. Proposed contract returns a visible NoVotes snapshot and leaves lobby open for a repeat vote or explicit host choice. Do not invent a default map.

## 7. Timing and stale task protection

- Duration is validated against owner-approved bounds.
- Each scheduled finalize callback carries exact VoteId and VoteRevision.
- A callback whose VoteId/revision no longer matches is StaleEvent and cannot mutate current vote.
- If lobby closes, becomes Locked or membership policy invalidates the vote, cancel/invalidate the active generation.
- A new vote cannot be finalized by an older delayed task.
- Current source task.delay(VoteDurationSeconds) passes only LobbyId; it must be upgraded in a separately authorized implementation to carry VoteId.

## 8. Rejoin and membership semantics

Current source filters votes against current lobby membership at finalization, but a member who leaves and rejoins with the same UserId retains their previous vote in the in-memory Votes dictionary.

Whether rejoin retains or resets a vote is an owner decision. The contract requires a versioned policy:
- PreserveVoteOnRejoin;
- ResetVoteOnLeave;
- or another explicit policy.

No vote from a non-member may count at finalization.

## 9. Contexts and continuity

Current source supports only InitialLobby. Do not imply public queue voting or private between-match voting exists.

If additional contexts are approved, each must define:
- eligible voter set and roster revision;
- party continuity and join/leave lock;
- map allowlist;
- tie/no-vote policy;
- deadline/timeout behavior;
- how the selected MapId binds to MatchId/MapVersion;
- behavior if a voter disconnects/rejoins.

## 10. Future ideas

- Vote timeline and revision-aware UI.
- Host-visible tie/no-vote resolution.
- Map preview cards bound to MapVersion and approved asset.
- Vote participation analytics without storing private profile data.
- Private party between-match map choice with explicit roster lock.

## 11. Owner decisions

- AllReady readiness policy.
- Voting contexts in V1.
- Host permission and cancellation policy.
- Duration range.
- Tie-break policy.
- No-vote behavior.
- Rejoin vote retention.
- Map preview and selection locking.
- MapVersion binding and party continuity.

## 12. Status

- [x] Current source behavior documented.
- [x] VoteId/VoteRevision and stale delayed timer protection specified.
- [x] Host/member eligibility and tie/no-vote behavior specified.
- [x] Rejoin semantics and context scope recorded.
- [ ] Owner approval of voting policies.
- [ ] WaitingRoomServer/LobbyService/MapVoteService contracts aligned.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

No implementation or tests were performed.


## Source reconciliation addendum — 2026-12-26 (P0-J)

The current source stores vote state by LobbyId only and has no VoteId/VoteRevision. WaitingRoomServer's delayed callback later calls FinalizeVote(LobbyId). FinalizeVote reads the current vote state and checks its EndsAt before mutation, so an old callback cannot finalize a replacement vote before that replacement's deadline. If the replacement is already expired, the old callback can invoke its finalization before the replacement's own timer callback; this is cross-generation coupling, not early finalization. Zero eligible votes finalizes with SelectedMapId=nil, leaving no guaranteed lobby MapId.

Required contract alignment:
- StartVote creates server-owned VoteId and VoteRevision; the delayed task carries both.
- FinalizeVote(lobbyId, voteId, expectedVoteRevision) no-ops or returns Conflict if the active generation differs.
- Finalization is idempotent for the same vote identity.
- Capture LobbyRevision/eligible-roster revision at start and explicitly define roster-change semantics.
- NoVotes is an explicit terminal vote outcome, but LobbyService must preserve a valid MapId invariant. The default-map or require-new-vote behavior is an owner decision; do not silently invent it.
- Cancel/restart invalidates the previous generation, making stale delayed callbacks harmless.

See [[2026-12-26 P0-J Profile Reward Objective Map and Lobby Source Drift Audit]].


## Source reconciliation addendum — stale vote-generation timer risk — 2026-12-27

The current source implementation does not yet satisfy the VoteId/VoteRevision stale-callback protection specified above:

- `MapVoteService:StartVote(lobbyId, durationSeconds)` stores only LobbyId, StartedAt, EndsAt, Votes and Finalized; it does not generate VoteId or VoteRevision.
- `WaitingRoomServer` schedules `task.delay(VoteDurationSeconds, ... FinalizeVote(lobbyId))` without capturing a vote-generation identity.
- A finalized vote permits a new vote to start. If the prior delayed callback runs after the new vote has replaced the lobby's state, it calls `FinalizeVote(lobbyId)` against the new state. The current `EndsAt` check returns `VoteStillOpen` until the replacement's deadline; after that deadline, the old callback can finalize the already-expired replacement before its own timer callback.
- The proposed contract requires VoteId + expected revision so an old timer cannot act on a newer generation, even after that generation's deadline. This is a strict lifecycle-isolation/source-contract gap, not a reproduced early-finalization bug or approved gameplay change.

**Required correction before implementation authorization:** generate a server-owned VoteId/VoteRevision for each vote; capture the exact generation in the delayed callback; make FinalizeVote reject stale IDs/revisions; cancel/invalidate old callbacks on replacement/cancel/destroy. Add deterministic tests where the first timer is delayed, a second vote starts, then the first callback executes both before and after the second vote's EndsAt. Under strict generation isolation both callbacks must return StaleEvent without mutating the second vote; under deadline-only semantics, explicitly revise the contract. No runtime source was changed in this audit.


---

## OD-060/OD-063/OD-070 — exact V1 map allowlist for initial lobby voting — 27 December 2026

The approved V1 MapId allowlist for initial lobby voting is:

- HollowForest — Hollow Forest / Warden
- ForgottenValley — Forgotten Valley / Tempest (DisasterController mode)
- RookeryFairgrounds — Rookery Fairgrounds / Bellman
- AshglassFoundry — Ashglass Foundry / Breaker
- CinderlineRidge — Cinderline Ridge / Wildfire (DisasterController mode)

A finalized vote commits one exact MapId to LobbyService. That same MapId must be preserved in the lobby snapshot, queue ticket, reservation/MatchRecord and MatchPlace MapLoader context. An unknown, unapproved or non-runtime-ready MapId fails closed; never substitute a default map.

This addendum approves the five map identities/pairings and exact identity propagation only. It does not approve voting contexts beyond the existing initial-lobby scope, random tie-break policy, vote duration, readiness policy, map assets or RuntimeReady status. The current canonical MapVoteService source still has a two-map allowlist and requires implementation/review.

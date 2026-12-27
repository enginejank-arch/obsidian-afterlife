# AFTERLIFE — P0 Lobby Foundation, Map Vote and Config Source Reconciliation

**Date:** 26 December 2026  
**Status:** Static source/contract reconciliation; proposed, owner approval pending  
**Source baseline:** LobbyPolicy, LobbyService, MapVoteService, MatchCoordinator, WaitingRoomServer, MultiplayerConfig and WaitingRoomBootstrap on main  
**Execution boundary:** Vault-only design/documentation. No game source edits, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Current lobby source composition

WaitingRoomBootstrap constructs:
- LobbyService;
- MapVoteService;
- PlayerDataService;
- PlayerProfileSessionService;
- MonetizationService;
- MatchBackend;
- MatchCoordinator;
- WaitingRoomServer.

It validates MultiplayerConfig and LobbyPlaceId before constructing services. It passes Config.ReadinessPolicy into LobbyService. It starts PlayerProfileSessionService, then MonetizationService, then WaitingRoomServer. MapVoteService is in-memory and has no Start method. WaitingRoomServer creates LobbyRequest RemoteFunction and LobbyNotification RemoteEvent.

The bootstrap has one cleanup callback that destroys owned services in reverse construction order and registers one BindToClose. This is not yet the proposed ShutdownCoordinator lifecycle; the current profile/session cleanup and durable queue drain gaps remain in P0-B.

## 2. LobbyPolicy source/contract mismatch

Current source:
- MIN_PLAYERS=8, PREFERRED_PLAYERS=10, MAX_PLAYERS=12, THREAT_COUNT=1.

These are observed committed source values, not owner-approved match requirements. The 8–12 capacity bounds and one-threat model remain pending under OD-060; do not promote the current constants into canonical gameplay policy without owner approval.
- ValidateCapacity enforces 8–12.
- ValidatePrivacy allows Public/Private.
- ValidateLobby checks state, revision, membership, host, readiness fields and empty-lobby semantics.
- CanStart signature is CanStart(lobby, readinessPolicy).
- CanStart rejects unless readinessPolicy == "AllReady"; then all members must be Ready and connected, and count must be at least 8.

Vault LobbyPolicy contract currently describes CanStart(lobby) without the required readinessPolicy argument. This is a signature mismatch. The contract must be updated to the two-argument API.

The source contract comments state readiness policy must be injected rather than guessed. MultiplayerConfig currently sets ReadinessPolicy="AllReady" and ReadinessPolicyStatus="Provisional". The code passes this provisional value into LobbyService. This is a current implementation behavior, not an owner-approved product decision.

## 3. LobbyService source behavior

Current source:
- Constructor accepts Players, HttpService, Clock, WallClock, IdGenerator, OnLobbyChanged, InviteTtlSeconds and ReadinessPolicy.
- ReadinessPolicy may be nil or "AllReady"; StartLobby then calls LobbyPolicy.CanStart(lobby, ReadinessPolicy).
- StartLobby requires host, selected MapId, all members ready/connected, and at least eight players.
- StartLobby locks the lobby and returns a StartToken to the server caller.
- CancelStart uses expected lobby Revision.
- MarkTransferring and CompleteTransfer require StartToken and backend confirmation.
- CompleteTransfer cannot be called by clients.
- Map selection is set/cleared through LobbyService public methods.
- LobbyService does not own MapVoteService state.

Contract source drift to preserve:
- The current LobbyService contract should state ReadinessPolicy is injected and explicit.
- AllReady is provisional until owner approval; do not silently promote it.
- MapId is mandatory before StartLobby; no-vote behavior must therefore result in another vote or explicit host selection, not an invented default.
- Private party continuity/between-match voting remains outside the current one-lobby vote implementation.

## 4. MapVoteService source inventory

Current source MapVoteService:
- Fixed MAPS allowlist: ForgottenValley, HollowForest.
- Constructor requires Players and LobbyService; accepts Clock and Random.
- StartVote(lobbyId,durationSeconds) accepts integer duration 5–120, requires lobby Open, rejects another unfinalized vote, clears current map selection and creates in-memory vote state.
- CastVote(player,lobbyId,mapId) validates Player instance, map allowlist, active/unexpired vote, Open lobby and membership; each UserId's latest vote overwrites its previous vote.
- GetVoteSnapshot returns counts, start/end times, Finalized and SelectedMapId.
- FinalizeVote filters votes to current lobby members, counts each map and randomly selects among tied leaders.
- NoVotes marks the in-memory state Finalized, leaves SelectedMapId nil and returns false/NoVotes.
- CancelVote clears the in-memory state.
- Destroy clears all votes.
- No MapVoteService API contract exists in the Vault.

## 5. MapVoteService integration gaps

1. StartVote does not receive Player or validate host itself. WaitingRoomServer checks HostUserId before calling it. This is an adapter-only authorization boundary; add defense-in-depth or keep it explicitly documented as a trusted internal-only method.
2. WaitingRoomServer uses task.delay(VoteDurationSeconds) to call FinalizeVote(lobbyId), but the timer is not bound to a VoteId/generation. If a vote is cancelled and a new vote begins before the old timer fires, the old timer can attempt to finalize the new vote.
3. If the lobby closes before the delayed finalize call, FinalizeVote returns LobbyNotOpen without marking/cancelling the active vote. StartVote then continues to reject VoteAlreadyActive.
4. NoVotes marks the vote Finalized but leaves MapId nil. LobbyService.StartLobby then returns MapSelectionRequired. The host must start another vote or explicitly select a map; no fallback is defined.
5. Tie resolution is random through Random:NextInteger; fairness/seed/audit semantics are not specified.
6. A member who leaves and rejoins with the same UserId retains their earlier vote because the vote dictionary is keyed by UserId and FinalizeVote filters only current membership. Whether rejoin retains a vote is an owner policy.
7. Vote state is process-local and lost on server restart. This is acceptable only if lobby state is also process-local and no durable vote recovery is promised.
8. Current implementation covers one initial lobby vote. It does not implement the architecture's public matchmaking vote, private initial vote and private between-match voting as separate policy contexts.
9. MapVoteService has no event/snapshot revision of its own. WaitingRoomServer's GetMapVote can query it, while map selection changes publish through LobbyService. A client needs a clear vote revision/event model to avoid stale UI.
10. VoteDurationSeconds is bounded in source but not a config policy; map-vote policy and owner permission need explicit contract.

## 6. Proposed MapVoteService contract

Create one public API contract with:
- VoteId and VoteRevision;
- LobbyId and LobbyRevisionAtStart;
- voting context (public matchmaking, private initial, private between-match) only when supported;
- StartedAt/EndsAt;
- eligible roster snapshot/revision;
- one current vote per eligible UserId;
- Finalized/Cancelled/NoVotes state;
- VoteCounts and SelectedMapId;
- TieBreakPolicyVersion.

Proposed tuples:
- StartVote(hostPlayer, lobbyId, duration, context, expectedLobbyRevision) -> status, voteSnapshotOrNil, reason.
- CastVote(player, lobbyId, voteId, mapId) -> status, voteSnapshotOrNil, reason.
- GetVoteSnapshot(player, lobbyId) -> Found/NotFound/Pending/Unavailable, safeSnapshotOrNil, reason.
- FinalizeVote(lobbyId, voteId, expectedVoteRevision) -> Finalized/AlreadyFinalized/NoVotes/Cancelled/Conflict/Pending/Unavailable, voteSnapshotOrNil, reason.
- CancelVote(lobbyId, voteId, reason) -> Cancelled/AlreadyCancelled/Conflict/Pending/Unavailable, voteSnapshotOrNil, reason.

Every delayed finalization task carries the exact VoteId and cannot finalize a later vote. A lobby state transition cancels or invalidates the active vote generation. Duplicate votes update the same UserId vote; duplicate finalize returns original result. Tie/no-vote policies remain owner decisions.

## 7. MultiplayerConfig source truth and unresolved values

Current source config includes:
- player counts 8/10/12 and one threat;
- ReadinessPolicy=AllReady with ReadinessPolicyStatus=Provisional;
- InviteTtlSeconds=120 (provisional);
- LobbyPlaceId=0 and MatchPlaceId=0 invalid sentinels;
- MatchTimings values 75/720/180/180/15/10 (provisional);
- RewardRecovery MaxAttempts=12, IntervalSeconds=5 (provisional);
- TransferRecovery StartReconcileAttempts=12, TransferReconcileAttempts=24, IntervalSeconds=5, RetryLeaseSeconds=90, MaxPlayerTransferRetries=3, MaxFullLaunchAttempts=2 (provisional);
- token-bucket RateLimits for lobby actions.

Config.Validate rejects zero/equal PlaceIds, invalid player counts, missing recovery values, invalid timings and rate-limit shapes. These zero sentinels are intentional blockers. No production PlaceId may be invented.

P0-A/P0-B/P0-E reconciliations supersede any assumption that fixed retry counts/lease seconds in the current config are approved production policies. They remain provisional until owner approval and operational evidence.

## 8. WaitingRoomServer source/contract alignment

- Uses one LobbyRequest RemoteFunction and one LobbyNotification RemoteEvent.
- Validates request object/action allowlist and rejects unknown fields.
- Applies per-player action rate limits from MultiplayerConfig.
- StartMapVote checks the invoking player is the host.
- CastMapVote/StartMapVote/GetMapVote require current lobby membership.
- StartLobby calls LobbyService.StartLobby, then MatchCoordinator.AcceptStart, then immediately BeginTransfer only with validated preparedMatch.
- StartToken remains server-side; client does not supply it.
- Current source requires ProfileSessionService dependency and validates profiles before sensitive actions.
- The contract's dependency list should include MapVoteService and ProfileSessionService as current source requires.

## 9. Future ideas

- Vote timeline with VoteId/VoteRevision and host-visible close state.
- Deterministic/auditable tie-break policy version.
- Explicit no-vote host choice or repeat-vote UX.
- Rejoin-vote retention policy.
- Map vote contexts for public queue, private initial and between-match party continuity.
- Lobby readiness and vote state share a versioned client snapshot.
- Config diff/approval register for provisional values.

## 10. Owner decisions still open

- Approve AllReady or alternative readiness policy.
- Approve vote duration range and who may start/cancel.
- Approve tie-break policy.
- Approve no-vote behavior (repeat vote vs host choice).
- Approve rejoin vote retention.
- Approve public/private/between-match voting contexts.
- Approve invitation TTL, lobby retention and empty-lobby behavior.
- Approve provisional match timing and retry/rate-limit values.
- Supply real production PlaceIds only after published experience setup.

## 11. Status

- [x] LobbyPolicy source signature and readiness injection reviewed.
- [x] LobbyService start/map-selection requirements reviewed.
- [x] MapVoteService source behavior and missing contract identified.
- [x] Stale delayed-finalize, no-vote, rejoin and context gaps recorded.
- [x] WaitingRoomServer request/host/rate-limit path reviewed.
- [x] MultiplayerConfig provisional values and zero sentinels recorded.
- [ ] MapVoteService API contract authored/approved.
- [ ] LobbyPolicy/LobbyService/WaitingRoomServer/MultiplayerConfig contracts aligned.
- [ ] Owner approval of readiness/vote/tie/no-vote policies.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

No source files, tests or runtime state were modified.


---

## Owner-approved map roster and minimum start amendment — 2026-12-27

OD-063 approves a five-map V1 content roster across two survival pillars. OD-064 requires every map to support one Survivor + one human controller as the minimum match start.

This source audit's MIN_PLAYERS=8, PREFERRED_PLAYERS=10, MAX_PLAYERS=12, THREAT_COUNT=1, fixed map vote allowlist and LobbyService CanStart minimum are observations of the legacy implementation, not compliant V1 policy. The owner-approved minimum now supersedes the old minimum population requirement. Source changes are required across LobbyPolicy, LobbyService, MultiplayerConfig, MapVoteService, MatchService, RoleService, MatchRuntimeService, MapLoader and ObjectiveService before 1v1 support can be claimed.

The five-map scope and solo validation plan are linked in [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]] and [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map V1 Map Greybox and 1v1 Validation Plan]]. OD-060 is approved for scale-up beyond the two-player minimum. Maximum population, Survivor/controller ratio, additional human-controller policy and exact scaling curve remain TBD.


## OD-060 owner approval reconciliation — 27 December 2026

The earlier pending statement is superseded. OD-060 approves the two-player minimum and requires the match to scale up for larger populations. Existing source values MIN_PLAYERS=8, PREFERRED_PLAYERS=10, MAX_PLAYERS=12 and one-threat constraints remain observed legacy implementation values, not approved limits. The LobbyPolicy/LobbyService/MultiplayerConfig/MapVoteService/MatchService/RoleService/MatchRuntimeService/MapLoader/ObjectiveService migration must implement the 1+1 floor and an evidence-backed scale-up envelope. Maximum population, role ratio, additional human-controller support and scaling curve remain TBD. No runtime change or test is implied.

## OD-065 superseding population clarification — 27 December 2026

The Project Owner has clarified that the lobby is a social Waiting Room hub, not the match itself. Lobby occupancy is minimum 1 and maximum 24. A single-player lobby is valid and may remain Open while its owner waits for friends or public players. Match start separately requires at least two eligible players: one human-controlled Monster or Disaster controller and at least one Survivor.

The earlier source observations of an 8–12 lobby population, the prior two-player minimum applied to lobby capacity, and the provisional 12-player ceiling are superseded. Canonical configuration now separates LobbyMinimumPlayers/LobbyMaximumPlayers from MatchMinimumPlayers/MatchMaximumPlayers. The match roster ceiling is 24, inherited from its originating lobby.

Source branch: `owner/od-065-lobby-match-population-2026-12-27`. Static source edits do not close the integration gate. LobbyService create/join/leave, CanStart, transfer roster, MatchService initialization and RoleService assignment still require automated and Studio end-to-end verification.

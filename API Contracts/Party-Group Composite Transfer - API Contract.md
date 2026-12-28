# Ruined Season — Party-Group Composite Transfer Contract

**Version:** 2.0 (proposed integration contract)  
**Status:** Group-scoped adapter implemented in draft PR #120; runtime verification pending  
**Implementation issue:** Obsidian #95 / #96

## 1. Required distinction

A social lobby is a persistent staging area with 1–24 members. A queue group is either one solo player or one intact 2–3-member party. Multiple queue groups may exist in the same social lobby and may be dispatched to different matches independently.

Therefore:
- Group reservation/dispatch must not set the entire LobbyService snapshot to Transferring.
- One party's dispatch must not complete or close the social lobby.
- Unrelated parties and lobby members must remain in the lobby.
- Matchmaking/transfer must use PartyService group identity and lock revisions.

## 2. Trusted source-group lock snapshot

The source server constructs a server-only snapshot by combining the Q_GLOBAL lock request with PartyService.LockQueueGroup's returned lock:

- GroupId, GroupKind, GroupGeneration
- LobbyId, MapId
- SourcePlaceId, SourceJobId
- ReservationId, MatchId
- ExpectedLobbyRevision, LockedLobbyRevision
- ExpectedGroupRevision, LockedGroupRevision
- Group StartToken
- Exact locked Members: UserId, JoinOrder, JoinedAt, Ready
- Group/lock operation identity and queue fence

PartyService is authoritative for the lock; Q_GLOBAL is authoritative for reservation/outbox. The source server must verify SourceJobId == game.JobId and SourcePlaceId == game.PlaceId.

## 3. Composite M_<MatchId> record

One durable M_<MatchId> record contains:
- MatchId, AllocationId, MapId, PlaceId, ReservedServerId
- MaximumPlayers = 12
- Match state and schema revision
- All selected groups with source identity, group generation/revisions, lobby revisions, StartToken, exact members and per-group dispatch state
- Per-player transfer attempt IDs and arrival/failure state

Creation rejects duplicate groups/users, mixed MapIds, invalid Party sizes, incomplete locks and rosters outside 2–12.

## 4. Source-group dispatch

- MatchCoordinator receives the trusted locked group snapshot, not a lobby-wide start token.
- MatchBackend validates the group against M_<MatchId>, including GroupId, LobbyId, MapId, SourceJobId/PlaceId, StartToken, locked revisions, generation and exact member list.
- MatchBackend teleports only currently connected Players belonging to that group and sets MatchId, GroupId and per-player attempt IDs in TeleportData.
- The source server never teleports Players from another JobId.
- Durable group claim is written before TeleportAsync.
- An uncertain TeleportAsync result becomes LaunchUnknown; never blindly launch the same group again.
- The source social lobby remains Open. Do not call LobbyService.MarkTransferring or _completeLobby for a group-level dispatch.
- Group unlock/requeue on abort is performed by the queue worker through PartyService.ReleaseQueueGroup and Q_GLOBAL unlock acknowledgements, not by completing the entire lobby.

## 5. MatchPlace arrival

- MatchArrivalService reads M_<MatchId> through MatchRecordRepository.
- It validates MatchId, GroupId, user id, per-player transfer attempt, source PlaceId and ReservedServerId.
- It records arrival idempotently.
- A player cannot be admitted by TeleportData alone.
- MatchPlace runtime admission remains closed until the full committed roster, profiles, exact MapId, map runtime and role/controller definitions are ready.
- RoleService assigns exactly one human Threat from the complete roster; PartyId does not restrict eligibility.

## 6. Compatibility

- Preserve existing V1 L_<LobbyId> reads/writes and single-lobby transfer behavior while new V2 records use M_<MatchId>.
- MatchRecordRepository remains the sole writer for both record families.
- Do not create parallel transfer repositories or dual writers.
- Migration/recovery must recognize old V1 records and new V2 records without interpreting one as the other.

## 7. Verification

- Two parties in one social lobby dispatched to different matches; lobby remains Open.
- One group lock/dispatch does not alter unrelated party revisions or membership.
- Exact source JobId/PlaceId enforcement.
- Duplicate dispatch, LaunchUnknown, partial teleport and late arrival.
- Duplicate/unauthorized transfer attempts rejected.
- Composite full roster arrival and result finalization.
- V1 L_<LobbyId> regression tests remain green.

**This contract requires a new group-scoped adapter; PR #93's current lobby-scoped coordinator is not directly compatible.**

## 8. Implementation evidence — PR #121

- CompositeMatchTransfer schema now persists one M_<MatchId> aggregate with ReservationId and exact PartyService group-lock identity: GroupId, GroupKind, GroupGeneration, RoleEligibility, LobbyId, MapId, expected/locked lobby and group revisions, StartToken, source JobId/PlaceId, exact UserIds and Members.
- Multiple queue groups from the same social LobbyId are explicitly supported; LobbyId is not a unique key within a composite match.
- CompositeMatchTransfer validates party size (2–3), solo size (1), unique group/user membership, exact member join metadata, ControllerOrSurvivor eligibility, lock revisions and per-player transfer attempts.
- MatchRecordRepository adds M_<MatchId> ReadMatch/UpdateMatch while preserving L_<LobbyId> V1 reads/writes through one writer and one DataStore.
- MatchBackend adds PrepareCompositeMatch, group claim/launch, LaunchUnknown, definitive failure, arrival and reconciliation methods. It validates the trusted source-group lock snapshot and teleports only the exact local group.
- MatchCoordinator.BeginCompositeTransfer dispatches a locked local group without calling LobbyService.MarkTransferring or completing the social lobby.
- MatchArrivalService accepts both V1 lobby transfers and V2 composite transfers; V2 admission checks MatchId, GroupId, exact player attempt, source PlaceId/GameId and reserved-server identity.
- Registered tests cover same-lobby multiple parties, exact group lock/attempt state, LaunchUnknown/arrival, full roster completion, invalid group/role/lock data, L_/M_ namespace isolation and no lobby-wide state transition.

**Evidence limitation:** Source changes and TestService cases are authored. Luau parser/analyzer, TestService, DataStore concurrency, TeleportAsync, reserved-server and multiplayer Studio execution are unavailable in this environment. MatchPlace gameplay composition remains a blocker; the queue worker is implemented in PR #125 and wired into WaitingRoomBootstrap in PR #126, but has not been runtime-verified.

## 9. Roblox reserved-server API constraint

The implementation uses the current Creator Hub flow: generate one server-side GUID with HttpService:GenerateGUID(false), persist it as the composite ReservedServerId, set TeleportOptions.ReservedServerId and call TeleportService:TeleportAsync(). Reuse that same ReservedServerId for every source-group dispatch to the composite match. Do not introduce deprecated ReserveServerAsync, ReservedServerAccessCode, ShouldReserveServer or TeleportToPrivateServer APIs. TeleportInitFailed provides the retry TeleportOptions; use its TeleportData only to correlate the failed attempt, then reconcile the durable M_<MatchId> state before any retry. Studio Test and Team Test have identifier limitations; see the [Roblox Teleport API verification note](../Research/Roblox%20TeleportOptions%20ReservedServerId%20and%20TeleportAsync%20API%20Verification.md).

## 10. Claim recovery and worker integration — PR #125

- MatchBackend prepared response exposes RecordRevision for Q_GLOBAL commit.
- ReconcileCompositeTransfer converts a stale durable Claimed group to LaunchUnknown after a 30-second operational claim-recovery threshold. This is not a gameplay timer and does not trigger a second TeleportAsync call.
- Dispatch outbox snapshots include exact expected/locked lobby and group revisions, group kind/generation, role eligibility, source JobId/PlaceId, UserIds and Ready-verified Members.
- MatchmakingQueueService renews the worker lease at a bounded interval, processes per-MapId allocation, group lock acknowledgements, composite preparation/commit, unlock outbox, dispatch outbox and committed-record reconciliation.
- Tests are authored and registered; no runtime execution is claimed.

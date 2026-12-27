# Ruined Season — ReturnArrivalService API Contract

**Version:** 1.0  
**Status:** Proposed contract — owner approval pending; implementation pending  
**System:** LobbyPlace Return Admission and Confirmation  
**Execution boundary:** Design only. No source implementation, tests, Studio/runtime execution, publishing, deployment or playtesting.

## 1. Purpose

ReturnArrivalService validates a participant arriving in LobbyPlace from a completed MatchPlace return attempt. It verifies the actual teleport source and the durable MatchResultsRepository ReturnLedger before restoring lobby membership/party continuity.

It is separate from initial MatchArrivalService admission. Initial Lobby-to-Match admission remains owned by MatchArrivalService and MatchBackend/MatchRecordRepository.

## 2. Ownership

- ReturnArrivalService owns destination-side return validation and idempotent arrival confirmation.
- MatchResultsRepository owns the durable Result/RewardPlan/GrantDeliveryLedger/ReturnLedger aggregate.
- LobbyService owns lobby membership and party continuity after confirmed return.
- PlayerDataService owns profile sessions; return arrival does not mutate profile data.
- ReturnTransferBackend owns source-side transport only.

ReturnArrivalService does not create a new match, determine match outcome, grant rewards or mutate initial transfer records.

## 3. Constructor

ReturnArrivalService.new(dependencies)

Required:
- Players;
- MatchResultsRepository;
- LobbyService;
- expected GameId/PlaceId and approved MatchPlace source PlaceId allowlist;
- Clock/Logger.

## 4. Public API proposal

- ReturnArrivalService.new(dependencies)
- Start() -> Started | AlreadyStarted | ServiceUnavailable
- HandlePlayerAdded(player) -> Accepted | Pending | Rejected, returnSnapshotOrNil, reason
- GetReturnAdmission(player) -> Found | NotFound | Pending | Unavailable, snapshotOrNil, reason
- Destroy()

## 5. Validation

For each arriving Player:
1. Validate exact connected Player instance.
2. Read Player:GetJoinData() on the server.
3. Validate SourceGameId and SourcePlaceId against approved experience/MatchPlace configuration.
4. Validate current LobbyPlace PlaceId and approved destination context.
5. Read non-secret ReturnId, ResultId, MatchId, UserId and ReturnAttemptId from TeleportData as lookup hints.
6. Verify UserId matches the exact Player instance.
7. Query MatchResultsRepository for the exact ReturnLedger entry.
8. Verify ResultId/MatchId/ReturnId/ReturnAttemptId and destination policy match.
9. Reject stale or superseded attempts; preserve an already completed matching arrival as idempotent.
10. Record ArrivalVerified/Completed through MatchResultsRepository.
11. Only after durable confirmation ask LobbyService to restore the approved lobby/party membership.

TeleportData is visible to clients and is not authorization. The server must verify the source and durable ledger.

## 6. Return states

- Accepted: exact return attempt durably verified and lobby restoration may proceed.
- DuplicateAccepted: same completed ReturnId/attempt is replayed; return the original result.
- Pending: durable repository unavailable/uncertain; do not create new membership or mark return complete.
- Rejected: definitive identity/source/attempt/destination mismatch.
- RecoveryRequired: durable records conflict or the original lobby/party policy cannot be safely resolved.

A destination arrival is monotonic. A stale failure callback cannot erase ArrivalVerified/Completed.

## 7. Lobby restoration boundary

LobbyService restores membership only after return admission confirms the durable ReturnId. The service must not silently recreate an old private lobby, add a player to a different party, or change public/private matchmaking semantics. If the original lobby no longer exists, use only the owner-approved fallback policy.

## 8. Privacy and security

- No secret credentials or profile payloads in TeleportData.
- Never trust client-provided UserId or return success.
- Do not expose other participants' private return states.
- Logs contain sanitized ReturnId/ResultId correlation and stable reason codes.

## 9. Owner decisions

- Original lobby vs fresh private lobby vs public matchmaking.
- Party continuity when members return at different times.
- Fallback when source lobby no longer exists.
- Late arrival/replay horizon.
- Player-facing Pending/RecoveryRequired experience.

## 10. Status

- [x] Return destination admission boundary defined.
- [x] Initial MatchArrivalService kept separate.
- [x] TeleportData trust and durable ledger validation specified.
- [x] Lobby restoration gated on confirmed return.
- [ ] Owner approval of destination/party policy.
- [ ] Source implementation separately authorized.
- [ ] Verification separately authorized.

No implementation or tests were performed.


## Owner approval reconciliation — OD-015–OD-017 — 27 December 2026

ReturnArrivalService is the destination admission boundary for the distinct return transport flow. OD-015–OD-017 approve durable per-player return obligations, independent progress, original valid/authorized lobby preference, explicit fallback only, no silent public-lobby transfer and no silent party merge. Destination arrival must be server-verified before lobby restoration. Exact fallback and retry policy values remain unspecified; do not invent them.


## OD policy crosswalk — approved return admission rules — 27 December 2026

ReturnArrivalService is the destination admission boundary for the distinct return transport flow. OD-015–OD-017 approve durable per-player return obligations, independent progress, original valid/authorized lobby preference, explicit fallback only, no silent public-lobby transfer and no silent party merge. Destination arrival must be server-verified before lobby restoration. Exact fallback and retry policy values remain unspecified; do not invent them.

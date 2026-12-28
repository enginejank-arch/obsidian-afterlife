# RequeueCoordinator — API Contract

**Project:** Ruined Season  
**Status:** Partial source implementation; runtime wiring and owner policy remain blocked.  
**Project source:** `enginejank-arch/Afterlife`, branch `codex/rs-results-reward-integration`, draft stacked PR #19.  
**Decision basis:** OD-067 states that parties may remain together after a match and requeue without requiring a new invite. This contract does not invent the missing destination/party-continuity policy.

## 1. Responsibility

RequeueCoordinator is the LobbyPlace orchestration boundary for an explicit, player-initiated requeue request after a completed match return. It validates the immutable result and per-player return ledger, confirms the current party is the same approved group that participated, and delegates the actual durable queue ticket to MatchmakingQueueAdmissionService.

It does not:
- Create, merge, split, or silently reform parties.
- Invite or add players.
- Choose a map, controller, role, destination, or fallback.
- Write a second authoritative requeue ledger.
- Bypass PartyService readiness, lobby membership, map readiness, queue capacity, or queue reservation rules.
- Automatically requeue a player when they arrive in the lobby.

## 2. Constructor dependencies

`RequeueCoordinator.new(dependencies)` requires:

| Dependency | Contract |
|---|---|
| Players | Authoritative current Player membership and UserId lookup. |
| Repository | MatchResultsRepository instance. |
| PartyService | Current server-authoritative party snapshot. |
| QueueAdmissionService | Durable whole-group queue admission. |
| PartyContinuityPolicy | Non-empty Version, `Deterministic = true`, and pure `ValidateRequeue` function. |

Missing dependencies fail construction. No continuity defaults are supplied.

## 3. Public operation

`Requeue(player, matchId, resultId)`

Returns `success, queueTicket, reason`.

1. Verify the invoking Player is the current connected instance.
2. Read the MatchResultsRepository aggregate and match the exact MatchId/ResultId.
3. Verify the caller is a participant in the immutable Result.
4. Read the current PartyService snapshot. A party request is leader-only and must contain 2–3 valid members. A non-party caller is treated as a solo group only when PartyService reports no party.
5. Require every current party member to be a participant in the same immutable Result and have ReturnLedger state `Completed`. Solo requests require the caller's return to be Completed.
6. Call the deterministic, versioned PartyContinuityPolicy with the result, current party snapshot, aggregate and exact member IDs. It must approve the current party as the same authorized group from the match; source group identity/generation must be validated from the immutable result and continuity evidence.
7. Call QueueAdmissionService:Enqueue(player). PartyService remains the authority for leader ownership, intact membership, lobby membership, readiness, map runtime readiness and atomic whole-group queue state. MatchmakingQueueAdmissionService/MatchmakingQueueRepository remain the durable queue-ticket authority.

Duplicate clicks replay the existing queue ticket through the queue admission service; this coordinator does not create a competing requeue record.

## 4. Safety and failure behavior

- A non-leader cannot requeue a party.
- A party member absent from the result, or any member without a verified completed return, blocks the entire party requeue.
- A changed/unverifiable party generation or membership is rejected by PartyContinuityPolicy.
- Queue capacity, stale lobby, map readiness, readiness, reservation and persistence outcomes are returned from QueueAdmissionService without rewriting them as success.
- No automatic public-lobby fallback, party merge, or partial-party queue is allowed.
- RequeueCoordinator does not grant a fresh invite; it requires the existing party membership to have been restored by the approved continuity flow.

## 5. Runtime integration status

Source module `RequeueCoordinator.lua` and deterministic service-double tests exist. WaitingRoomServer exposes an optional `RequeueMatch` action using the existing QueueGroup rate-limit policy, but returns `RequeueUnavailable` when no coordinator is injected.

WaitingRoomBootstrap does not yet construct/inject RequeueCoordinator. MatchResultsRepository storage provider, PartyContinuityPolicy, approved destination policy and return continuity implementation are still missing. There is no production client requeue control yet.

## 6. Owner gates

- Exact party continuity identity and restoration across original-lobby return versus alternate destination.
- Whether and how a party may recover if one member does not return or disconnects.
- Destination/fallback policy, retry/grace and retention.
- Exact ResultBuilder participant group identity fields and PartyContinuityPolicy version.

Do not infer or default these decisions.

## 7. Verification boundary

Eight deterministic service-double cases are authored and registered for RequeueCoordinator; they have not been executed. The broader current source branch registers deterministic tests only. No live Roblox multiplayer, live DataStore, TeleportService, cross-server party continuity or client UI verification is claimed.


## Requeue action source checkpoint — 28 December 2026

The current project source branch head is `697c0fadc99aaa58eaadc7aa050e5cb7668d76f3` on `codex/rs-results-reward-integration`; draft stacked PR #19 is open, clean/mergeable against PR #18. WaitingRoomServer now exposes the optional RequeueMatch request with MatchId/ResultId validation and reuses the existing QueueGroup rate-limit policy. Safe validation reasons are preserved for client responses.

The requeue coordinator and eight deterministic service-double cases are committed and registered, but WaitingRoomBootstrap does not inject the coordinator. RequeueMatch therefore remains fail-closed as RequeueUnavailable until the MatchResultsRepository store provider and deterministic PartyContinuityPolicy are supplied. There is no client requeue control. The durable queue ticket remains owned by the existing queue admission repository; no separate requeue ledger is invented.

Current source branch: 85 registered deterministic service-double cases across ten server test scripts. Thirty newly authored cases in the result/reward/return/requeue/readiness increment remain unexecuted. The 23 previously reported passing tests remain contract/source evidence only, not live Roblox multiplayer evidence.


## Return transport contract implementation checkpoint — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` now includes ReturnTransferBackend following the existing vault contract API (`Start`, `LaunchReturn`, `GetAttemptStatus`, `OnTeleportInitFailed`, `Destroy`). Current source commit: `bbc1c5c53691f61a0623a994919118ac8c2f4275`; draft stacked PR #19 remains open on top of PR #18.

The adapter validates destination PlaceId against an explicit Config allowlist, requires injected TeleportOptions construction and failure classification, includes only non-secret attempt correlation in TeleportData, and correlates TeleportInitFailed to the exact options/attempt. It does not mutate ReturnLedger or access DataStore. ReturnToHubCoordinator records classified failures through MatchResultsRepository. Unknown or process-restart-missing attempt state remains unresolved and is not relaunched blindly.

Seven ReturnTransferBackend deterministic service-double cases are authored/registered but not executed. The current source branch registers 93 cases across eleven server test scripts. The 23 previously reported passing tests remain deterministic contract/source evidence only, not live Roblox multiplayer evidence.

The adapter is not wired into MatchPlaceBootstrap; its approved Config, TeleportOptions factory, failure classifier, ReturnFailurePolicy, StoreProvider, destination policy and retry/grace decisions remain gates. ReturnArrivalService is not wired into WaitingRoomBootstrap. No live TeleportService or cross-place return validation is claimed.


## Return transport API alignment and verification checkpoint — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` advanced to commit `f9544c6df6ce63194550c3d533870239d0f76d62`; draft stacked PR #19 is open and GitHub reports it clean/mergeable against PR #18.

ReturnTransferBackend now follows the vault contract surface: `Start`, `LaunchReturn(player, returnSnapshot, attemptIdentity)`, `GetAttemptStatus(returnId, returnAttemptId)`, `OnTeleportInitFailed` and `Destroy`. It requires an approved Config with LobbyPlaceId/destination allowlist, injected TeleportOptions construction and sanitized failure classification, plus Clock/Logger/HttpService. It validates the destination allowlist, keeps secret access credentials out of TeleportData, and correlates TeleportInitFailed to the exact TeleportOptions and attempt tuple. ReturnToHubCoordinator now consumes GetAttemptStatus and writes only classified failure outcomes through MatchResultsRepository. Unknown or process-restart-missing attempt state remains unresolved; it is never treated as safe to relaunch.

The branch now registers 94 deterministic service-double cases across eleven server test scripts; 39 cases were authored in this results/reward/return/requeue/readiness increment and have not been executed. The 23 previously reported passing tests remain deterministic contract/source evidence only, not live Roblox multiplayer evidence. No live DataStore, TeleportService, Roblox Studio, cross-place or multiplayer validation is claimed.

The adapter is not composed by MatchPlaceBootstrap. Its approved Config/factory/classifier, ReturnFailurePolicy, StoreProvider/schema/key/lease, destination/continuity/retry policy and LobbyPlace arrival/bootstrap wiring remain gates. RequeueCoordinator is not injected into WaitingRoomServer, so RequeueMatch remains unavailable. All five maps remain not runtime-ready.

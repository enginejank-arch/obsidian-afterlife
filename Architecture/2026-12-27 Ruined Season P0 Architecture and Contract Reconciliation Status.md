# Ruined Season — P0 Architecture and Contract Reconciliation Status

**Date:** 27 December 2026  
**Status:** Owner-policy crosswalk updated; exact API contract/source reconciliation remains in progress.  
**Authority:** Canonical Project 001 owner register (OD-001–OD-068), direct GitHub access to the canonical Obsidian vault root.  
**Scope:** P0 persistence, transfer, profile lifecycle, result/reward/return, MatchPlace composition, and match admission.

## 1. Current vault integrity snapshot

The recursive Git tree is complete (`truncated=false`) at the current main head. Latest inventory is maintained in [[2026-12-27 Vault Organization Continuation and Current Main Snapshot]].

- Canonical root: 714 tracked files, 607 Markdown.
- Nested historical mirror: 357 files, 319 Markdown.
- All 357 nested paths have canonical-root counterparts; blob comparison: 3 identical, 354 different, 0 missing.
- 43 directories contain direct Markdown; all 43 now have a direct README/index.
- Canonical root is the vault authority. Nested `obsidian-afterlife/` is a preserved historical mirror, not a second current source.

This verifies tracked-tree structure and selected high-risk authority conflicts. It does not claim that every Markdown link, heading anchor, embed, frontmatter field, attachment reference or semantic statement across all 607 canonical Markdown files has been exhaustively checked.

### 1.1 Targeted link validation

A static wiki-link target check was run across ten high-authority records: the owner register, decision ledger, portfolio dashboard, current vault snapshot, this P0 status report, P0-B, MatchBackend, MatchResultsRepository, ShutdownCoordinator and API Contracts README. **195 wiki-link occurrences were checked with zero unresolved targets.** This is targeted validation, not a full 607-document link/anchor/embed scan.

## 2. Owner-policy crosswalk completed

The current owner register is **0 Pending / 64 Approved / 0 Rejected**.

The following P0 architecture documents now contain explicit crosswalks to their owner-approved policy decisions:

- [[2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]] — OD-001–OD-007 and OD-060.
- [[2026-12-26 P0-B Profile Lease Receipt Reward Outbox and Shutdown Reconciliation]] — OD-008–OD-012 and OD-018–OD-019.
- [[2026-12-26 P0-E Exact Result Finalization and Return Transfer Tuple Reconciliation]] — OD-013–OD-017.
- [[2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]] — OD-008–OD-012 and OD-018–OD-019.
- [[2026-12-26 P0-D MatchPlace Exact Constructor Dependency and Readiness Reconciliation]] — OD-005, OD-013–OD-015, OD-017–OD-019, OD-022, OD-023, OD-060 and OD-064.
- [[2026-12-26 P0 Lobby Foundation Map Vote and Config Source Reconciliation]] — OD-060, OD-063 and OD-064.
- [[2026-12-26 P0-G MatchService Phase Outcome and Disconnect Source Drift Audit]] — OD-020–OD-023 and OD-042.

Related API contracts now carry owner-policy crosswalks for MatchBackend, MatchRecordRepository, MatchCoordinator, MatchArrivalService, PlayerDataService, PlayerProfileSessionService, RewardService, MatchResultsRepository, ReturnTransferBackend, ReturnArrivalService, ShutdownCoordinator, MatchService, MatchResults/ReturnToHub and RoleHistoryStore.

Approval of policy boundaries does not automatically approve every proposed method signature, schema field, numeric value or source implementation.

## 3. Current source/contract blockers

### P0-A — initial transfer persistence and recovery

- Phase A extraction is now partially implemented: MatchRecordRepository owns the legacy store/key, GetAsync/UpdateAsync calls and same-LobbyId in-process FIFO; MatchBackend receives it through injection and no longer performs direct DataStore calls. MatchBackend still defines transform callbacks, and ordered retry, revision checks, unknown-write recovery and exact attempt correlation remain open.
- MatchCoordinator currently calls RetryFailedPlayers for aggregate `Launched` and `Pending` states. OD-006 requires definitive failure evidence for the exact current per-player attempt; aggregate Pending/LaunchUnknown is insufficient.
- Exact public return tuples, durable launch-claim ownership, process-restart reconciliation, Partial/LaunchUnknown/FailedAll mapping and terminal per-player recovery still need contract-to-contract reconciliation.
- Phase A must preserve the existing store/key/schema and avoid dual writers. Phase B attempt-history migration remains separately deferred.

### P0-B — profile leases, ordered mutation, reward and shutdown

- The target design requires acquisition-scoped LeaseToken + LeaseGeneration, one FIFO mutation queue per UserId, replay-safe reward fingerprints and one process-wide ShutdownCoordinator.
- Existing source still needs migration from legacy JobId-only lease ownership and independent mutation/release paths.
- Numeric lease, queue, retry, retention and shutdown values remain TBD until operational targets and measurements exist.

### P0-E — result, reward and return

- MatchResultsRepository is the approved single durable owner of immutable Result, immutable RewardPlan, GrantDeliveryLedger and ReturnLedger; it is not yet implemented in runtime source.
- Result/RewardPlan/return-obligation durability must precede Results/return progression. Return must not wait for every grant to be Applied.
- Return transport is separate from initial lobby-to-match transfer; per-player return state and server-verified arrival are required.
- Exact ReturnPolicyVersion, eligible participant snapshot, concrete approved fallback, retry/grace values and exact API tuples remain to be reconciled.

### P0-D — MatchPlace composition and readiness

- Exact constructor signatures, required/optional services, consumer-before-producer startup order, roster/profile/map/result readiness barriers and failure cleanup still require a single reconciled contract.
- Existing source composition does not yet implement the complete approved persistence/result/return dependency graph.

### P0 Lobby/Match lifecycle

- The lobby source now implements the approved two-player floor. Two-map allowlists, incomplete MatchPlace composition, and the missing result/reward/return pipeline remain implementation blockers; preferred/max population values remain provisional.
- Every map must support one Survivor + one human-controlled Threat Controller at match start and scale beyond that floor.
- Exact maximum population, Survivor/controller ratio, additional human-controller policy and scaling curve remain TBD.

## 4. Corrected active documentation authorities

- HUD and MapLoader now point to [[Art/Ruined Season Art Direction Bible]] (OD-061).
- Product and asset briefs now use the approved Art Bible and OD-062 material split where checked.
- [[Development Intelligence/Portfolio Decision Ledger]] and [[Development Intelligence/Portfolio Dashboard]] now surface the final 64/64 owner status.
- Historical review snapshots remain for chronology, but current corrections supersede them.

## 5. Ordered remaining P0 work

1. **P0-A exact transfer contract closure:** reconcile MatchBackend, MatchRecordRepository, MatchCoordinator and MatchArrivalService tuples against OD-001–OD-007; explicitly map current source return shapes to the target facade contract.
2. **P0-B profile lifecycle closure:** reconcile PlayerDataService, PlayerProfileSessionService, RewardService, Monetization/receipt and ShutdownCoordinator contracts against OD-008–OD-012 and OD-018–OD-019. Keep numeric operational values as TBD until measured.
3. **P0-E result/reward/return closure:** reconcile MatchService, MatchResultsService/Repository, RewardPolicy/RewardService, ReturnTransferBackend and ReturnArrivalService contracts against OD-013–OD-017 and OD-020–OD-023.
4. **P0-D MatchPlace composition closure:** produce one exact constructor/dependency/readiness matrix and reconcile all bootstrap/service contracts.
5. **P0 Lobby/Match admission closure:** reconcile LobbyPolicy, LobbyService, MultiplayerConfig, MapVoteService, MatchCoordinator, MatchArrivalService, RoleService, MatchService and MatchRuntimeService to the approved 1+1 floor and scalable population envelope.
6. **Cross-contract conformance pass:** validate every public method name, argument tuple, return tuple, state transition, ownership boundary, error/retry behavior and lifecycle event across producer and consumer contracts.
7. **Owner review only for genuinely unapproved parameters:** do not re-ask already approved architecture decisions; bring forward only exact TBD choices that require owner selection.

## 6. Authorization boundary

This work updated documentation only. No runtime source was changed, no tests were executed, no Roblox Studio session was run, and no assets were built. Runtime implementation, verification, publishing, deployment and human playtesting remain separate gates. Human playtesting remains closed under OD-059 until the full-release conditions are met and the owner explicitly opens the gate.

**Current disposition:** Owner-policy reconciliation is materially advanced. Exact contract tuple closure and implementation readiness remain incomplete.


## Source implementation update — OD-060/OD-064 — 27 December 2026

The canonical vault source now implements the approved 1 Survivor + 1 human-controlled Threat Controller admission floor:
- `MultiplayerConfig.MinimumPlayers = 2`; the validator no longer hard-codes the historical 8/10/12 trio.
- `LobbyPolicy.MIN_PLAYERS = 2` and `MIN_CAPACITY = 2`; its population constants now derive from `MultiplayerConfig` to avoid duplicated limits.
- `LobbyService` consumes `LobbyPolicy`; `MatchBackend`, `MatchService` and `RoleService` consume the shared `MinimumPlayers` value.
- Related MultiplayerConfig, LobbyPolicy, LobbyService, Bootstrap and MatchService API contract passages and the implementation traceability matrix were updated.

The 10-player preferred size and 12-player maximum remain provisional technical values, not approved population policy. Exact maximum, role ratio, additional human-controller policy and scaling curve remain TBD under OD-060.

This is a source-level change only. No Luau parsing, automated test, Roblox Studio execution, live teleport/DataStore test or playtest was run. The 1+1 floor is not certified end-to-end until MatchPlace composition, map/controller support, and complete arrival/readiness flow are implemented and verified.


## P0-A source implementation update — 27 December 2026

The canonical source now contains MatchRecordRepository. WaitingRoomBootstrap and MatchPlaceBootstrap each construct it and inject it into MatchBackend. The repository preserves `AFTERLIFE_MatchTransfers_v1`, `L_<LobbyId>` and the existing record shape. MatchBackend delegates durable reads/writes and no longer constructs the store/key or calls DataStoreService directly.

The repository serializes reads/writes by LobbyId within each process. This is a Phase A adapter, not full P0-A closure: transform callbacks remain in MatchBackend; ordered retry, stable revision checks, exact attempt-scoped TeleportInitFailed correlation, LaunchUnknown recovery, Partial/FailedAll mapping and process-restart reconciliation remain open. No tests or live platform verification were run.


## Owner clarification OD-065 — lobby occupancy versus match start — 27 December 2026

The Project Owner clarified that the Waiting Room is a social lobby hub, not a match instance:

- Lobby occupancy: minimum 1, maximum 24.
- A one-player lobby is valid and can wait for friends or random players.
- Match start: minimum 2 total players.
- Minimum match composition: one human-controlled Monster or Disaster threat controller plus at least one Survivor.
- Match maximum is bounded by the originating lobby roster ceiling of 24.
- The two-player minimum applies to match start, not lobby creation or continued lobby existence.

This supersedes earlier status text that described a two-player lobby minimum or a provisional 12-player lobby ceiling. Canonical source updates separate LobbyMinimumPlayers/LobbyMaximumPlayers from MatchMinimumPlayers/MatchMaximumPlayers. LobbyPolicy uses lobby bounds for capacity validation and match bounds for CanStart; MatchService and RoleService use match-specific fields.

**Verification boundary:** source edits are committed on an owner-policy branch. Luau parsing, unit tests, integration tests and Roblox Studio execution have not yet been run. The lobby-to-match flow must still be tested end-to-end.


## OD-066 population correction — 27 December 2026

The Project Owner has corrected the match ceiling: lobby occupancy remains 1–24, but match admission is 2–12. Every match contains exactly one human-controlled Monster or Disaster threat controller; all remaining participants are Survivors. The maximum composition is 1 threat + 11 Survivors. This supersedes OD-065's inferred MatchMaximumPlayers=24. Canonical MultiplayerConfig now sets MatchMaximumPlayers=12 independently from LobbyMaximumPlayers=24. Static source inspection only; end-to-end role/roster tests remain required.


## OD-067/OD-068 party matchmaking and continuation reconciliation — 27 December 2026

The owner has approved atomic 2–3 player parties, public-match fill/backfill when the complete party fits, and explicit per-player post-match continuation/regrouping.

A pure PartyMatchmakingPolicy.lua module has been added on branch feat/od-067-party-matchmaking-continuity-2026-12-27. It is not a global matchmaking implementation. Remaining architecture dependencies are:

1. PartyService with server-authoritative party membership, invitations, revisioning and placement freeze.
2. Durable cross-server MatchmakingQueueRepository and atomic ticket/roster claims.
3. PartyMatchmakingService for public candidate discovery, complete-party placement, cancellation and reconciliation.
4. MatchAdmissionService for immutable placement-token validation and safe Survivor-only backfill.
5. MatchContinuationService for independent opt-in choices, intact-party continuation, explicit regrouping, fresh role assignment and new MatchIds.
6. P0-E integration so immutable result/reward/return obligations are finalized and durable before continuation decisions.
7. End-to-end multi-server race, disconnect, teleport ambiguity, role and return tests.

**Critical safety rule:** do not enable Active-match backfill until the phase policy, late-join state snapshot, privacy boundary, objective/reward accounting and server-authoritative roster mutation are implemented and tested. The policy kernel requires BackfillOpen=true; production source must keep this false for Active matches until that integration exists.

**Verification boundary:** static source inspection only. No Luau parser, automated tests, Roblox Studio, live DataStore/TeleportService or multi-server verification has run.


## OD-069 unified social lobby and matchmaking reconciliation — 27 December 2026

OD-069 makes the social lobby and solo queue entry explicit and establishes one global queue for initial lobby entry and post-match requeue. It also fixes the population-selection order: active public safe-backfill candidates first, forming public matches second, and new-match assembly only when one solo Threat plus at least one Survivor unit are available.

The working branch feat/od-069-unified-lobby-matchmaking-2026-12-27 adds the architecture specification, updates PartyMatchmakingService v1.1, records OD-069, and changes PartyMatchmakingPolicy to search active safe-backfill candidates before Forming/Open/Preparing candidates while preserving provider order within each tier.

Remaining implementation dependencies:
1. Lobby friend join/invite and party-formation client/server integration.
2. PartyService runtime and revisioned membership.
3. Durable cross-server MatchmakingQueueRepository for solo and party tickets.
4. Solo role-intent orchestration and random Survivor cohort assembly.
5. Atomic cross-server placement claims and destination MatchAdmissionService.
6. MatchContinuationService and MatchResultsRepository integration for direct Results→Requeue.
7. Safe late-join snapshot, objective accounting, privacy and active-backfill phase policy.
8. Client queue/results UX and end-to-end race/disconnect/teleport tests.

**GDD reconciliation:** the old “no late-join dependency” rule remains valid for core match start/completion. It must not be interpreted as prohibiting optional OD-067 active backfill. Active backfill remains disabled until the safety dependencies above are implemented and verified; BackfillOpen must remain false in Active matches until then.

No runtime queue, Roblox Studio session, automated test, live DataStore/TeleportService test or multi-server validation is claimed.


## OD-069 source-boundary addendum — 27 December 2026

A targeted source read identified an additional migration blocker beyond the missing global queue:

- LobbyService public snapshots and JoinLobby are local to one Waiting Room server; public friend invitations and cross-server friend join are not implemented. Existing invitation support is for private lobbies.
- WaitingRoomServer exposes host-driven StartLobby but no solo/party queue operations.
- MatchCoordinator prepares/transfers the complete host-authorized lobby snapshot using LobbyId/StartToken. This cannot remain the public matchmaking route because OD-069 requires individually opted-in solo/party units and 2–12 match rosters independent of 1–24 lobby occupancy.

The OD-069 architecture and contract now require a cross-server LobbyPresenceDirectory, QueueSolo/QueueParty/GetQueueStatus/CancelQueue adapter actions, a durable global queue and a placement-driven match launch/admission path. Preserve the legacy LobbyId/StartToken store/key/schema; do not reuse it as the queue store or add dual writers.

This is a source/contract finding and target architecture only. No LobbyService, WaitingRoomServer, MatchCoordinator or bootstrap runtime integration was changed in this branch.


## OD-069 policy-kernel extension

PartyMatchmakingPolicy now has pure helpers for solo Survivor admission and assembling a valid new-match roster from one solo Threat ticket plus complete Survivor solo/party units. The policy rejects duplicate TicketId/UserId values, party Threat role intent, and compositions without both roles; it caps Survivors at 11. It preserves caller-provided order and does not implement queue fairness.

The helper is not an operational queue: ticket persistence, atomic claims, MatchId creation, reserved-server preparation, teleport and destination admission remain absent. No Luau parser/interpreter, automated tests, Studio or live multi-server verification was available.

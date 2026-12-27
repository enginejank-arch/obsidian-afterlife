# Ruined Season — P0 Architecture and Contract Reconciliation Status

**Date:** 27 December 2026  
**Status:** Owner-policy crosswalk updated; exact API contract/source reconciliation remains in progress.  
**Authority:** Canonical Project 001 owner register (OD-001–OD-066), direct GitHub access to the canonical Obsidian vault root.  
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

The current owner register is **0 Pending / 66 Approved / 0 Rejected**.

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


## OD-065 group-integrity matchmaking update — 27 December 2026

The Project Owner approved OD-065. The canonical source branch now contains a pure `MatchmakingAllocator.Plan(groups, openMatches, maximumPlayers)` planner and a dedicated API contract.

The planner:
- Treats each queued GroupId as an indivisible allocation unit.
- Fills eligible Forming matches first, with queue-age ordering and best-fit placement.
- Packs remaining whole groups into deterministic new match plans.
- Defers an oversized group intact rather than splitting it.
- Does not assign roles, reserve players, mutate lobbies, persist records or transfer players.

The current RoleService source already selects one Threat from the full final roster and assigns all remaining players as Survivors using shared configuration. Its stale 8–12 API-contract minimum is being reconciled to the shared two-player minimum and provisional ceiling.

**Critical integration gap:** current MatchBackend/MatchCoordinator transfer one locked LobbyId and one roster. Combining multiple independent parties in one match requires an explicit atomic reservation service and versioned composite transfer record with per-source-group identity/revision and per-player transfer state. Do not silently change the legacy single-LobbyId record or introduce dual writers. MatchPlace composition remains incomplete.

**Verification:** planner source and contracts are committed on a feature branch only. No Luau parser/type checker, automated test, Roblox Studio, live server, teleport, DataStore or human playtest was run. OD-059 remains closed.


## OD-066 capacity separation update — 27 December 2026

MultiplayerConfig now has separate 1–24 lobby capacity and 2–12 provisional match roster fields. LobbyPolicy validates 1–24 social groups, permits a solo to queue, requires at least two to start, and rejects match starts above the provisional 12-player maximum. LobbyService accepts 1–24 group snapshots for queueing but refuses to lock a group larger than current match capacity; MatchmakingAllocator defers it intact. This is not an approval of a permanent 12-player match maximum.


## OD-066 capacity reconciliation — 27 December 2026

The source now distinguishes social waiting-room capacity (1–24, owner-approved) from match roster capacity (minimum 2, maximum 12 provisional). LobbyService can create and queue a 1–24 player social group. CanStart still requires 2 and rejects above the provisional match ceiling. LockQueuedGroup refuses oversized groups; MatchmakingAllocator defers them intact. This does not approve a permanent 12-player match maximum. Global queue/outbox and MatchPlace runtime remain incomplete.


## Latest owner-decision and execution status — OD-065/OD-066 — 27 December 2026

The canonical owner register now records OD-001 through OD-066 as Approved (0 Pending / 66 Approved / 0 Rejected). OD-065 approves whole-group matchmaking and role independence. OD-066 approves social waiting-room capacity 1–24 separately from match admission (minimum 2; current maximum 12 remains provisional). Source changes for local queue APIs and composite transfer are present on the feature branch. Durable global queue/outbox, two-phase cross-server reservations, MatchPlace gameplay composition, parser/type validation, automated tests and live multi-server verification remain incomplete. PR #93 remains a draft; no deployment or human playtesting is authorized.

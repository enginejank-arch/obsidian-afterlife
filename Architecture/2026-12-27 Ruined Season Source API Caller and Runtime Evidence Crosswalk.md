# Ruined Season — Source, API, Caller and Runtime Evidence Crosswalk

**Review date:** 27 December 2026  
**Repository:** `enginejank-arch/obsidian-afterlife`  
**Source baseline:** `main` commit `f9c8b79321d40b816c5e8368363622ad9a67e218` (source blobs below were rechecked unchanged through `d7042534fef9fbcb3cb11c29e62f10b25399a38b`).  
**Decision/contract baseline:** `main` commit `d1d66c823ada10a24cd053cfed4035eb44015327`  
**Scope:** all 41 canonical API contract/addendum IDs; all 21 Lua/Luau files under `Source Code/src/`; both Rojo place bootstraps; current source callers and static lifecycle evidence.  
**Status:** Static source/API/caller reconciliation. No code was changed; no automated tests, Roblox Studio execution, live server, playtest or deployment was performed.

## Navigation and authority

- Owner decisions: [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]].
- Executive source summary: [[Architecture/Ruined Season Runtime Source Static Audit 2026-12-27]].
- Contract inventory: [[API Contracts/Ruined Season API Contract Inventory and Reconciliation Ledger]].
- Feature/release summary: [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]].
- Runtime source index: [[Games/Project 001 - Ruined Season/Source Code/src/README - Runtime Source Index]].

## Executive result

The API inventory is complete at the document level, but the implementation is not contract-complete. The source tree contains 21 Lua/Luau files: 19 service modules and two place bootstraps. Of 41 canonical API contract IDs:

- 20 have a source module or source analogue present, but presence does not mean the full contract is implemented.
- 21 have no corresponding runtime service/module in the reviewed `src/` tree (some are intentional future proposals or alternatives).
- MatchPlace's current bootstrap does not construct the gameplay runtime graph, even though many of its service modules exist.
- WaitingRoom is partially composed, but its legacy player-count and map allowlists contradict the approved V1 scope.
- Transfer, profile, reward, objective and shutdown boundaries have material source/contract gaps.
- There is no test source directory or `*.spec.lua` / `*.test.lua` suite in the reviewed source tree. Static evidence must not be represented as test evidence.

This report is the detailed source/caller layer. The API inventory remains the document-level contract index; the implementation traceability matrix remains the feature/release summary. Do not copy this entire report into handoffs.

## Authority and truth rules

- OD-063 approves the five-map/two-pillar V1 scope.
- OD-064 approves the minimum of one Survivor plus one human-controlled controller on every map.
- OD-060 is now Approved: every V1 map must support exactly one Survivor plus one human-controlled Threat Controller at start and scale to larger populations. The maximum population, Survivor-to-controller ratio and additional-controller policy remain unspecified. Do not treat the old 8–12 constants as approved product policy.
- Owner decisions govern product policy. Contracts govern intended interface and lifecycle. Source inspection establishes only committed implementation facts.
- A missing module means absent from this `src/` runtime tree, not necessarily absent from design, research or prototypes.
- No contract or source module proves integration, runtime correctness or release readiness.

## 1. Owner-approved policy boundaries — do not reopen

The latest owner register records 0 Pending / 64 Approved / 0 Rejected. These policy decisions are approved; their source implementation and exact interface tuples remain separate work.

| Decisions | Approved policy boundary | Still unspecified / implementation gate |
|---|---|---|
| OD-001/002 | MatchBackend is the sole public initial-transfer persistence facade; MatchRecordRepository is its private sole durable writer. Preserve `AFTERLIFE_MatchTransfers_v1`, `L_<LobbyId>` and current Phase A behavior; no dual writer or unapproved migration. | Exact public tuple compatibility, repository extraction and restart recovery implementation. |
| OD-004–007 | LaunchUnknown remains unresolved absent authoritative evidence; no duplicate whole-group relaunch. Preserve exact roster. Retry only the exact current PlayerTransferAttemptId with definitive retry-eligible failure evidence. Preserve unresolved records. | Numeric retry budgets, reconciliation horizons, retention/compaction and exact tuple spellings. |
| OD-008/009 | Acquisition-scoped LeaseToken + LeaseGeneration fencing; drain legacy JobId-only writers before token fencing becomes authoritative. | Migration barrier and safe old-writer drain implementation. |
| OD-010/011 | Bounded/configurable lease, queue and retry policies; one FIFO mutation queue per UserId covering all profile operations and retries. | Numeric budgets/capacity/backoff chosen from operational evidence. |
| OD-012 | Durable reward obligations survive disconnect; profile delta + GrantId/fingerprint tombstone commit atomically under a valid lease. | Reward definitions/eligibility/amounts and retention values. |
| OD-013–017 | One MatchResultsRepository per-MatchId aggregate owns immutable Result, RewardPlan, GrantDeliveryLedger and per-player ReturnLedger. Returns may proceed once result/plan/return obligations are durable; return processing is independent per player. Prefer original valid/authorized lobby; no silent public fallback or party merge. | Exact schema/key version, eligible participant snapshot, fallback destination, retry/grace values and tuple spellings. |
| OD-018/019 | One process-wide ShutdownCoordinator owns the single BindToClose callback and bounded/configurable drain; unresolved work remains unresolved. | Numeric deadline, participant budgets, queue capacity and recovery/operator procedure. |
| OD-020/021 | Individual Survivor escape is recorded separately; team outcome uses the canonical participant snapshot. A disconnected Survivor is not automatically Escaped or Eliminated; preserve Pending until the approved policy/deadline resolves it. | Exact team threshold/deadline/retention values and source integration. |
| OD-022/023 | Threat Controller disconnect receives grace/pause then explicit forfeit; no automatic AI replacement in V1. Survivor rejoin requires fresh server-verified MatchReconnect and valid profile lease; terminal outcomes cannot be reversed. | Exact grace/reconnect windows and runtime implementation. |
| OD-024/042 | Downed/revive remains optional/unapproved until a complete combat/revive state machine is designed; downed/revive UI remains hidden/disabled. | Full mechanic/state machine design and a separate V1 inclusion decision if desired. |
| OD-060/063/064 | Five-map/two-pillar scope; every map supports exactly 1 Survivor + 1 human-controlled Threat Controller and scales to larger populations. | Maximum population, role ratio, additional-controller policy and exact scale curve. |

Do not relabel these approved directions as pending decisions. Numeric values, remaining interface tuples, source changes and verification are not implicitly approved by the architecture decisions.

## 2. Canonical API ID → source → caller crosswalk

| API ID | Canonical contract | Runtime source / analogue | Current source caller / consumer | Static disposition |
|---|---|---|---|---|
| API-01 | Bootstrap | `WaitingRoomBootstrap.server.lua`; `MatchPlaceBootstrap.server.lua` | Roblox server startup | WaitingRoom constructs Lobby, vote, profile, monetization, backend, coordinator and adapter. MatchPlace constructs backend, profile, arrival and monetization only; gameplay composition absent. |
| API-02 | CombatService / SurvivorStateService | None | None | Design-only; no combat/survivor-state runtime module. |
| API-03 | CraftingService | None | None | Design-only; no crafting runtime module. |
| API-04 | EconomyService / ReceiptHandler | `MonetizationService.lua` is only a partial analogue | Both place bootstraps construct one MonetizationService per server process | No EconomyService/ReceiptHandler module or canonical economy owner. Catalog is empty; receipt grants require live profile session. |
| API-05 | EscapeCoordinator | None | None | Design-only; individual escape ledger absent. |
| API-06 | InventoryService | None | No production caller | Design-only; atomic inventory transaction owner absent. |
| API-07 | InventoryService Atomic Transactions addendum | None | No production caller | Contract addendum only; no runtime transaction implementation. |
| API-08 | LobbyPolicy | `LobbyPolicy.lua` | `LobbyService.lua` | Source implements validators and AllReady CanStart, but hardcodes legacy minimum 8 and capacity 8–12; ValidateLobby also accepts only ForgottenValley/HollowForest. Conflicts with the approved 1+1 floor and five-map scope; OD-060 scale-up direction is approved but exact cap/ratios remain unspecified. |
| API-09 | LobbyService | `LobbyService.lua` | `WaitingRoomServer.lua`, `MapVoteService.lua`, `MatchCoordinator.lua` | In-memory authoritative lobby service exists. Start is blocked below eight members by LobbyPolicy; SetMapSelection accepts only the two historical maps. Not a durable cross-server lobby; revision/token/invite/restart edge cases still require exact tests. |
| API-10 | MapHazardService | None | None | Design-only; no hazard runtime service. |
| API-11 | MapLoader | `MapLoader.lua` | No current MatchPlace bootstrap caller; intended MatchService dependency | Loader exists for two MapIds only and requires an embodied ThreatSpawn. No MapVersion/catalog compiler; constructor and LoadMap tuple are narrower than target contract. |
| API-12 | MapManifestCompiler / Catalog Registry | None | None | Design-only; no compiler/registry runtime module. |
| API-13 | MapVoteService | `MapVoteService.lua` | `WaitingRoomServer.lua` | Legacy signatures; only two MapIds; no VoteId/VoteRevision. Old timer is keyed by LobbyId; current EndsAt guard prevents early finalization, but strict generation isolation is absent. No-vote leaves MapId unset; random tie-break is not owner-approved. |
| API-14 | Match Client / Remote Protocol | No production match client or shared remote protocol | `WaitingRoomServer.lua` creates lobby remotes only | Waiting-room adapter exists; match client/state protocol absent. Prototype UI is not runtime integration. |
| API-15 | Match Outcome Policies | None | `MatchService.lua` expects injected `DisconnectPolicy`; `RewardService.lua` expects `RewardPolicy` | Both policy implementations absent. Constructor dependencies prevent MatchService/RewardService construction without unapproved/missing policies. |
| API-16 | MatchArrivalService | `MatchArrivalService.lua` | `MatchPlaceBootstrap.server.lua`; `PlayerProfileSessionService.lua` subscribes to PlayerAdmitted | Admission module exists and uses MatchBackend facade. Current envelope lacks TransferId/ArrivalAttemptId/MapVersion; public HandlePlayerAdded has no own per-user guard; outer pending retry is indefinite. RosterCompleted fires before final PlayerAdmitted. |
| API-17 | MatchPlaceBootstrap | `MatchPlaceBootstrap.server.lua` | Roblox MatchPlace startup | Partial composition only: MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService, MonetizationService. Does not construct RoleHistoryStore, RoleService, MapLoader, ObjectiveService, MatchService, MatchRuntimeService or RewardService. |
| API-18 | MatchRecordRepository | None | Current `MatchBackend.lua` writes DataStore directly | Contract requires repository as sole durable writer; source directly owns DataStore. No extraction or migration exists. |
| API-19 | MatchResults and ReturnToHub | `MatchService.lua` has phase/outcome logic only | No result/return coordinator caller | MatchResultsService and ReturnToHubCoordinator absent. Current reward-before-Results path is not immutable result finalization. |
| API-20 | MatchResultsRepository | None | No production caller | Proposed durable Result + RewardPlan + GrantDeliveryLedger + ReturnLedger aggregate absent. |
| API-21 | MatchRuntimeService | `MatchRuntimeService.lua` | No bootstrap caller | Module exists but is not instantiated or started. Its current PlayerRemoving handler only forwards after _started; pre-start roster loss can leave readiness waiting. Fixed five-second retry and kick path; no lifecycle generation/cancellation or durable abort/return. |
| API-22 | MultiplayerConfig | `MultiplayerConfig.lua` | Both bootstraps; lobby and match services | Current config fixes MinimumPlayers=8, Preferred=10, Maximum=12, ThreatCount=1 and AllReady. Validate enforces those values. PlaceId zero sentinels correctly fail startup until real IDs are configured. The fixed legacy minimum conflicts with the OD-064/OD-060 1+1 start requirement; a fixed one-controller count does not define the approved scale-up distribution. |
| API-23 | PingService | None | None | Design-only; no ping runtime module. |
| API-24 | PlayerDataService | `PlayerDataService.lua` | Both profile-session services; MonetizationService; RewardService | Sole profile writer in source, but lease is JobId+ExpiresAt only; no durable acquisition fence or per-user FIFO. RenewSession can renew an expired lock while JobId matches. Timestamps are captured before yielding/retrying UpdateAsync. Release clears local state even if durable release fails. Reward/purchase tombstones lack canonical payload fingerprints. |
| API-25 | PlayerProfileSessionService | `PlayerProfileSessionService.lua` | Both place bootstraps; MatchRuntimeService expected consumer | Admission/load orchestration exists. PlayerRemoving releases directly; Destroy separately releases loaded profiles. No ShutdownCoordinator-owned drain/release ordering. |
| API-26 | ResourceService | None | No production caller | Design-only; no resource collection/transaction module. |
| API-27 | ReturnArrivalService | None | None | Design-only; no lobby-side durable return admission. |
| API-28 | ReturnTransferBackend | None | None | Design-only; no per-player return transport adapter. |
| API-29 | RewardOutboxRepository / Dispatcher | None by design | None | Future alternative explicitly non-authoritative for V1. Do not implement alongside MatchResultsRepository unless owner revises authority. |
| API-30 | RewardService | `RewardService.lua` | Expected MatchService dependency; not constructed | Requires missing RewardPolicy. Calculates from mutable match snapshot and grants through loaded-session PlayerDataService. No immutable RewardPlan or durable disconnected-player grant ledger. |
| API-31 | RoleHistoryStore | `RoleHistoryStore.lua` | `RoleService.lua` | Persistent role-history source exists; RoleService composes it. CommitSelection is a recoverable two-key saga (M_MatchId claim → U_UserId versioned increment → M_MatchId Committed). Neither module is constructed in MatchPlace bootstrap. RoleService.FinalizeMatch calls ClearMatchSelection, which removes the M_MatchId idempotency tombstone; a late duplicate AssignRoles for the same MatchId after cleanup could create a new selection and increment another user's history. Preserve a tombstone or prove MatchId uniqueness/replay impossibility. |
| API-32 | ShelterService | None | No production caller | Design-only; no shelter/buildable runtime module. |
| API-33 | MatchCoordinator | `MatchCoordinator.lua` | `WaitingRoomServer.lua`; backend and LobbyService | Exists and has local guards/watchers. Public result shapes are mixed booleans/strings rather than strict status tuples; bounded watchers do not provide restart enumeration or durable escalation. |
| API-34 | ShutdownCoordinator | None | Both bootstraps use independent BindToClose callbacks | No single drain owner, deadline budget or ordered participant lifecycle. PlayerProfileSessionService and PlayerDataService both release profiles independently. |
| API-35 | ThreatService | None | No production caller | Design-only; no threat ability runtime module. |
| API-36 | TrustedInteractionAdapter | None | No production caller | Design-only. ObjectiveService.UpdateProgress accepts caller-supplied amount/interaction ID; do not expose it directly to clients or treat it as trusted world proof. |
| API-37 | WaitingRoomServer | `WaitingRoomServer.lua` | `WaitingRoomBootstrap.server.lua`; Roblox lobby remotes | Exists; constructor receives shared services. Start-map-vote path uses legacy vote signatures; start path consumes MatchCoordinator boolean/status mix. No production client UI is wired. |
| API-38 | MatchBackend | `MatchBackend.lua` | `MatchCoordinator.lua`, `MatchArrivalService.lua` | Exists but is the direct DataStore writer, contrary to repository boundary. Legacy store/key/schema remain. LaunchRequested is ambiguous after crash; no safe durable launch-attempt journal/recovery index. |
| API-39 | MatchService | `MatchService.lua` | No current bootstrap/runtime caller | Exists but requires missing RewardPolicy/DisconnectPolicy dependencies via RewardService and constructor. Uses two-map constraints and enforces the legacy 8–12 roster through MultiplayerConfig; mutable snapshot reward path; no immutable result or individual return lifecycle. |
| API-40 | ObjectiveService | `ObjectiveService.lua` | No current MatchPlace bootstrap caller; expected MatchService/TrustedInteractionAdapter | Exists but validates only two MapIds, has no trusted interaction adapter, accepts progress amount, does not pin map/objective graph version, FailObjective does not cascade dependency failure, and FinalEscapeComplete is team-level not individual escape. |
| API-41 | RoleService | `RoleService.lua` | No current MatchPlace bootstrap caller; expected MatchService | Exists and uses RoleHistoryStore, but maps only ForgottenValley→DisasterController and HollowForest→Warden and is not composed in MatchPlace. Role/disconnect/rejoin policy remains owner-dependent. |

## 3. Exact source-to-contract discrepancies

### 2.1 Lobby population and approved minimum — P0

Source:
- `LobbyPolicy.MIN_PLAYERS = 8`, `MIN_CAPACITY = 8`, `MAX_PLAYERS = 12`.
- `LobbyPolicy.CanStart(lobby, readinessPolicy)` rejects fewer than eight.
- `LobbyService:StartLobby(player)` calls that policy.
- `MultiplayerConfig.Validate` requires exactly 8/10/12.

Authority:
- OD-064 approves one Survivor + one human controller as the minimum.
- OD-060 approves scale-up; maximum population and role ratios remain unspecified.

Finding: current source cannot satisfy the approved 1+1 minimum. Do not merely change MIN_PLAYERS: capacity validation, Config.Validate, role assignment, map vote, transfer roster, arrival, MatchService and objective requirements must be reconciled as one end-to-end slice. Do not invent the maximum or threat distribution.

### 2.2 Five-map scope versus two-map runtime — P0

OD-063 approves:
- ForgottenValley / Tempest
- HollowForest / Warden
- RookeryFairgrounds / Bellman
- AshglassFoundry / Breaker
- CinderlineRidge / Wildfire

Current source accepts only ForgottenValley and HollowForest across the map-dependent runtime path:
- LobbyPolicy.ValidateLobby and LobbyService.SetMapSelection reject other MapIds.
- MapVoteService vote allowlist/counts enumerate only those two.
- MatchService and ObjectiveService reject other MapIds.
- MapLoader registry contains only those two.
- RoleService maps only ForgottenValley→DisasterController and HollowForest→Warden.
- MapLoader expects an embodied `ThreatSpawn` BasePart for every map, which cannot represent the approved environment-only Tempest/Wildfire controller mode.
- MapLoader returns no MapVersion/content revision; LoadMap signature is `LoadMap(mapId, matchId)`.
- LoadMap supports an `AfterlifeMaps` compatibility fallback; GetTemplate does not use the same fallback.

Finding: five-map scope is approved at product level but only two-map source support exists. The three new maps and environment-controller mode are not runtime-ready. Do not add the three IDs to a whitelist before map packages, controller mode, objective graph and versioned MatchContext exist.

### 2.3 Map-vote identity and caller contract — P1/P2

Current source API:
- `StartVote(lobbyId, durationSeconds)`
- `CastVote(player, lobbyId, mapId)`
- `GetVoteSnapshot(lobbyId)`
- `FinalizeVote(lobbyId)`
- `CancelVote(lobbyId)`

WaitingRoomServer schedules `task.delay(duration, FinalizeVote(lobbyId))`.

Target API adds VoteId/VoteRevision, expected lobby revision, eligible roster revision, explicit contexts and strict status tuples. Current FinalizeVote checks the current state's EndsAt, so an old callback cannot finalize a replacement vote early. It can invoke finalization only after the replacement is already expired. This is strict generation-isolation mismatch, not a reproduced early-finalization defect. No-vote finalization leaves MapId unset; random tie-breaking is not owner-approved.

### 2.4 Match transfer ownership and recovery — P0

Current source:
- MatchBackend constructor requires DataStoreService and opens `AFTERLIFE_MatchTransfers_v1`.
- Durable key is `L_<LobbyId>`; current record is legacy schema version 1.
- MatchBackend itself calls GetAsync/UpdateAsync.
- Launch claims `LaunchRequested` before TeleportAsync; if the process crashes between claim and invocation, current source cannot prove whether launch happened.
- Coordinator watchers are bounded and process-local. Watcher exhaustion clears local watcher state; there is no durable startup enumeration/recovery path.
- Current source does not provide the complete proposed Prepared/LaunchClaimed/LaunchUnknown/Launched/Partial/Completed/FailedAll/RecoveryRequired vocabulary.

Target contract requires a single MatchRecordRepository writer behind the MatchBackend facade, attempt identity, per-player transfer ledger, fenced retry ownership and safe restart recovery. This is not a safe rename/refactor: preserve current DataStore name/key/schema until owner-approved migration and rollback plan. Never reset LaunchRequested on timeout alone.


- MatchBackend's TeleportInitFailed listener receives the event but records only a process-local UserId mapping and MatchPlaceId check; it does not use the TeleportOptions argument or a durable PlayerTransferAttemptId. This leaves stale failure-event correlation unproven.
- MatchCoordinator's transfer watcher treats RetryLimitReached as resolved and stops; on watcher-window exhaustion it logs and clears local watcher state. Neither branch creates a durable RecoveryRequired/operator-escalation state. A new coordinator has no source-established pending-record enumeration path.
- MatchCoordinator may call RetryFailedPlayers while aggregate status is Pending, but MatchBackend filters to durable FailedUserIds and active players. This is narrower than a full-group retry; the remaining issue is that failure identity is process-local and not attempt-fenced, not that every Pending status automatically retries the whole roster.

### 2.5 MatchPlace composition and admission — P0

Actual MatchPlace bootstrap constructs and starts:
1. MatchBackend
2. PlayerDataService
3. MatchArrivalService
4. PlayerProfileSessionService
5. MonetizationService

It does not construct/start RoleHistoryStore, RoleService, MapLoader, ObjectiveService, MatchService, MatchRuntimeService or RewardService. MatchService requires RoleService, MapLoader, ObjectiveService, RewardService and DisconnectPolicy. RewardService requires RewardPolicy. Both policy implementations are absent.

MatchArrivalService calls MatchBackend.RecordArrival first and fetches GetMatchRecord only after the final arrival completes the roster; the backend validates the current record during RecordArrival, but the proposed TransferId/attempt-scoped record lookup is absent. RosterCompleted fires before PlayerAdmitted for the final player. ProfileSessionService subscribes to PlayerAdmitted. MatchRuntimeService would need to subscribe to RosterCompleted/ProfileLoaded before arrival Start, but it is not constructed. Current arrival outer retry can continue every ten seconds without a maximum escalation state. The public HandlePlayerAdded path lacks the per-user guard used by Start's PlayerAdded wrapper.

### 2.6 MatchRuntimeService pre-start lifecycle — P0

Current source:
- Waits for all durable roster UserIds to be present and profile-loaded.
- PlayerRemoving is forwarded to MatchService only after `_started` is true.
- A locked roster member can leave after RosterCompleted but before all profiles load; no pre-start abort/return transition is recorded.
- Initialization/start retries use a fixed five-second delay for retryable failures.
- Non-retryable failure kicks connected roster members.
- Destroy disconnects event connections but does not cancel/fence in-flight async work.

The target contract calls for lifecycle generation/cancellation, pre-start roster-loss handling, post-yield revalidation, partial-init cleanup and durable abort/return obligations. The fixed retry loop is not tied to a lifecycle generation and can wake after Destroy; no cancellation fence is checked after the yield. OD-005/OD-060/OD-064 require preserving the exact intended roster and forbid silent reduced-roster continuation. OD-022 approves Threat Controller grace then forfeit with no AI replacement; OD-023 approves fresh server-verified Survivor MatchReconnect under a valid profile lease and forbids reversing terminal outcomes. Exact grace windows and pre-Active abort transition remain to be reconciled; do not invent them.

### 2.7 Profile lease, queue and tombstones — P0

Current source:
- SessionLock contains only JobId and ExpiresAt; no LeaseToken/LeaseGeneration.
- `_updateOwnedSession` captures `now` before entering the retrying/yielding UpdateAsync path.
- `LoadProfile` captures `now` before UpdateAsync/retries.
- `RenewSession` checks only that JobId matches; it does not reject an already-expired ExpiresAt before renewing.
- `ReleaseProfile` clears local profile/player mappings even when durable UpdateAsync fails.
- No per-UserId FIFO spans durable writes, retries, cache publication and release.
- Reward tombstone collision checks only transaction Type; same transaction ID with a changed reward payload can be accepted as already applied.
- Purchase receipt collision checks PurchaseId/ProductId but not a canonical grant fingerprint.

Target design requires per-acquisition fencing, expiry evaluated at transform time, serialized per-user operations, canonical payload fingerprints and durable release/recovery. ProfileSessionService also releases on PlayerRemoving and Destroy; ShutdownCoordinator is absent. These are separate ownership/lifecycle gaps, not one generic “profile bug.”

### 2.8 Objective trust, failure propagation and escape — P0

Current `ObjectiveService:UpdateProgress(player, objectiveId, amount, interactionId, matchId)` checks Player, roster, role, amount and duplicate interaction ID. It does not validate the physical interaction, server-measured range/line-of-sight, target identity, current phase, MapVersion or trusted proof envelope. No TrustedInteractionAdapter source exists.

Additional static findings:
- `FailObjective` marks only the named objective Failed; required descendants are not recursively marked DependencyFailed.
- `RequiredPlayers` counts distinct lifetime contributors, not simultaneous contributors.
- `FinalEscapeComplete` is one match-level boolean; it is not per-player escape state.
- No EscapeCoordinator or SurvivorStateService source exists.

Do not expose UpdateProgress directly through a remote. The trusted adapter must derive progress/operation identity server-side; individual escape must remain separate from extraction readiness.

### 2.9 Results, reward and return — P0

Current RewardService:
- Requires a RewardPolicy that does not exist.
- Calculates grants from a mutable MatchService snapshot.
- Writes grants through PlayerDataService only while the player has a loaded session.
- Uses `MatchId:UserId` transaction IDs without canonical grant payload fingerprints.
- Has no immutable Result/RewardPlan/GrantDeliveryLedger/ReturnLedger aggregate.

Current MatchService calls reward grant before entering Results and retries in memory. A departed player may have had the profile released by PlayerProfileSessionService.PlayerRemoving before the reward loop reaches them. No durable per-player result/grant/return recovery exists.

Owner-approved target policy under OD-012–017 makes MatchResultsRepository the single V1 per-MatchId aggregate for immutable Result, RewardPlan, GrantDeliveryLedger and ReturnLedger. RewardOutboxRepository is explicitly a future alternative and must not be introduced as a competing writer. Return processing may begin once result/plan/return obligations are durable; pending rewards do not strand other returns. Original valid/authorized lobby is preferred; no silent public fallback or party merge.

### 2.11 Role fairness history commit and tombstone lifecycle — P2

`RoleHistoryStore:CommitSelection` is a three-stage cross-key operation: claim `M_<MatchId>` as Pending, increment the selected user's `U_<UserId>` record under expected Version, then mark the match record Committed. A retry after the user record commits but before the match record finalizes is intentionally idempotent because `LastThreatMatchId` prevents a second increment.

The cleanup path weakens that idempotency: `RoleService:FinalizeMatch` calls `RoleHistoryStore:ClearMatchSelection`, which uses RemoveAsync on `M_<MatchId>`. A late duplicate `AssignRoles` for the same MatchId after cleanup can therefore create a new match-selection claim and commit another user history increment. MatchId uniqueness may make this unreachable in the intended lifecycle, but that assumption is not enforced by the store itself.

Disposition: P2 conditional replay/tombstone risk, not a reproduced fairness exploit. Prefer retaining a compact committed tombstone for an approved retention horizon or prove and enforce MatchId uniqueness plus no post-finalization AssignRoles replay. Do not remove the per-match record until that invariant and retention policy are explicit.

### 2.10 Monetization and shutdown — P1

- MonetizationService is the single ProcessReceipt callback owner within each server process and is instantiated in both place bootstraps. This is not itself a cross-process duplicate callback; the unresolved question is one consistent purchase/profile owner and recovery semantics across both places.
- MonetizationCatalog is empty. No real developer product/game pass IDs or approved grants are supplied.
- Receipt handling waits for a live loaded profile and returns NotProcessedYet when the player is absent or the profile is unavailable. This is retryable but not an offline grant ledger.
- ShutdownCoordinator is absent. Each bootstrap registers BindToClose independently. ProfileSessionService and PlayerDataService both attempt profile release; no global drain deadline or ordered shutdown participant graph exists.

## 4. Constructor and caller alignment

| Module | Current constructor/source dependency facts | Caller status |
|---|---|---|
| LobbyPolicy | Pure table; static validators and CanStart(lobby, readinessPolicy) | Required by LobbyService |
| LobbyService | Injects Players, HttpService, Clock, WallClock, optional ReadinessPolicy and callbacks | Constructed in WaitingRoomBootstrap; shared with WaitingRoomServer, MapVoteService and MatchCoordinator |
| MapVoteService | Requires Players, LobbyService; Clock/Random defaults | Constructed in WaitingRoomBootstrap; passed to WaitingRoomServer |
| WaitingRoomServer | Receives Players, ReplicatedStorage, LobbyService, MatchCoordinator, MapVoteService, ProfileSessionService, Config, Clock | Constructed/started in WaitingRoomBootstrap |
| MatchCoordinator | Receives Players, LobbyService, Backend, Config | Constructed in WaitingRoomBootstrap |
| MatchBackend | Requires TeleportService, Players, HttpService, DataStoreService, Config | Constructed in both bootstraps; called by Coordinator and MatchArrivalService |
| MatchArrivalService | Receives Players, Backend, server identity and expected Place/Game IDs, retry config | Constructed/started in MatchPlaceBootstrap |
| PlayerDataService | Receives Players, DataStoreService, Clock | One instance per place server, shared with ProfileSessionService and MonetizationService |
| PlayerProfileSessionService | Receives Players, PlayerDataService, Mode; Match mode also requires MatchArrivalService | Constructed/started in both bootstraps |
| MonetizationService | Receives MarketplaceService, Players, PlayerDataService, ProfileSessionService, product/pass catalogs | Constructed/started in both bootstraps |
| MatchRuntimeService | Requires Players, MatchArrivalService, ProfileSessionService, MatchService | No bootstrap caller |
| MatchService | Requires Players, Config, RoleService, MapLoader, ObjectiveService, RewardService, DisconnectPolicy | No bootstrap caller; required policy absent |
| MapLoader | Requires ServerStorage, Workspace; optional template folder | No bootstrap caller |
| ObjectiveService | Requires Players, RoleService, Config and clock/event dependencies | No bootstrap caller |
| RoleService | Requires Players, RoleHistoryStore, Config/policy inputs | No bootstrap caller |
| RoleHistoryStore | Requires DataStoreService/clock/config | No bootstrap caller |
| RewardService | Requires PlayerDataService and RewardPolicy | No bootstrap caller; RewardPolicy absent |

## 4A. Source public method surface — implementation signatures

This is the committed source method surface, not a claim that every method is contract-approved or called in production.

| Source module | Current public methods | Principal caller / note |
|---|---|---|
| LobbyPolicy | `ValidateCapacity`, `ValidatePrivacy`, `ValidateSettings`, `ValidateLobby`, `CanStart(lobby, readinessPolicy)` | LobbyService; the last method enforces legacy minimum 8. |
| LobbyService | `GetSnapshot`, `GetPlayerLobbyId`, `GetPublicSnapshots`, `CreateLobby`, `JoinLobby`, `JoinPrivateLobby`, `LeaveLobby`, `PlayerRemoving`, `UpdateLobbySettings`, `SetReady`, `GrantPrivateInvite`, `ClearMapSelection`, `SetMapSelection`, `StartLobby`, `CancelStart`, `ValidateStartToken`, `MarkTransferring`, `CompleteTransfer`, `Destroy` | WaitingRoomServer, MapVoteService, MatchCoordinator. |
| WaitingRoomServer | `Start`, `Destroy` plus internal `_handle` / rate-limit / notification methods | Bootstrap; remote adapter. Contract constructor section lists only part of the required dependency set: source also asserts MapVoteService, ProfileSessionService and Config. |
| MapVoteService | `StartVote(lobbyId, durationSeconds)`, `CastVote(player, lobbyId, mapId)`, `GetVoteSnapshot(lobbyId)`, `FinalizeVote(lobbyId)`, `CancelVote(lobbyId)`, `Destroy` | WaitingRoomServer. Contract's proposed VoteId/VoteRevision signatures are not source signatures. Source constructor defaults Clock/Random and requires only Players/LobbyService, unlike the proposed constructor. |
| MatchCoordinator | `AcceptStart(player, snapshot, token)`, `ReconcileStart(lobbyId, token)`, `BeginTransfer(lobbyId, token, prepared, snapshot)`, `RecoverTransfer(lobbyId, token, snapshot)`, `Destroy` | WaitingRoomServer. AcceptStart and BeginTransfer use mixed boolean/string statuses rather than the full contract status enum. |
| MatchBackend | `PrepareMatch`, `ReconcileStart`, `LaunchTransfer`, `RecordArrival`, `GetMatchRecord`, `RetryFailedPlayers`, `ReconcileTransfer`, `Destroy` | MatchCoordinator and MatchArrivalService. Source constructor injects DataStoreService, not MatchRecordRepository. |
| MatchArrivalService | `HandlePlayerAdded`, `Start`, `Destroy`; events `PlayerAdmitted`, `RosterCompleted` | MatchPlace bootstrap; ProfileSessionService listens to PlayerAdmitted. Contract adds TransferId/ArrivalAttemptId and replayable readiness semantics not present in source. |
| MatchRuntimeService | `Start`, `Destroy`; internal `_tryStart`, `_allProfilesLoaded`, `_rejectRoster` | No bootstrap caller. |
| MatchService | `InitializeMatch`, `StartMatch`, `SetPhase`, `EvaluateMatchOutcome`, `ResolveMatch`, `HandlePlayerRemoving`, `GetPhase`, `GetMatchSnapshot`, `Destroy` | No bootstrap caller. Constructor requires missing DisconnectPolicy and RewardService whose RewardPolicy dependency is also absent. |
| MapLoader | `LoadMap(mapId, matchId)`, `GetTemplate(mapId)`, `GetLoadedMap(matchId)`, `DestroyMap(matchId)`, `Destroy` | No bootstrap caller. No Config or MapVersion in source signature. |
| ObjectiveService | `InitializeObjectives(mapId, matchId)`, `SetRoster`, `UpdateProgress(player, objectiveId, amount, interactionId, matchId)`, `CompleteObjective`, `FailObjective`, snapshot/clear methods | No bootstrap caller; no trusted adapter source. |
| PlayerDataService | `LoadProfile`, `RenewSession`, `ReleaseProfile`, `IsLoaded`, `GetProfile`, `GrantRewardTransaction`, `GrantPurchase`, `SpendCurrency`, `EquipCosmetic`, `Destroy` | PlayerProfileSessionService, MonetizationService, RewardService. Proposed GetProfileSnapshot/ApplyProfileTransaction/GetOperationStatus/ReconcilePendingOperations/Shutdown APIs are absent. |
| PlayerProfileSessionService | `Start`, `IsLoaded`, `Destroy`; event `ProfileLoaded` | Both bootstraps; MatchRuntimeService expected but not composed. Proposed departure/shutdown events and methods absent. |
| RewardService | `AwardMatchRewards(matchId, outcome, mutableSnapshot)`, `Destroy` | No bootstrap caller; requires missing RewardPolicy and is not the proposed persisted-ledger dispatcher. |
| RoleHistoryStore | `GetSnapshot`, `GetMatchSelection`, `CommitSelection`, `GetHistory`, `ClearMatchSelection`, `Destroy` | RoleService; not MatchPlace-composed. |
| RoleService | `AssignRoles`, `GetPlayerRole`, `GetAssignments`, `IsThreat`, `IsSurvivor`, `ClearAssignments`, `GetAssignmentHistory`, `FinalizeMatch`, `Destroy` | MatchService expected; not MatchPlace-composed. |
| MonetizationService | `Start`, `ProcessReceipt`, `HasGamePass`, `GetGamePassBenefit`, `Destroy` | Both bootstraps; empty catalog means no product/pass grants can be resolved. |
| MultiplayerConfig | `Validate` | Both bootstraps and services; exact 8/10/12 enforcement conflicts with approved 1+1 minimum. |

### Additional contract metadata drift

### Exact public tuple and method mismatches

| Boundary | Contract target | Current source/caller | Consequence |
|---|---|---|---|
| LobbyPolicy readiness and population | Contract target now exposes `CanStart(lobby, readinessPolicy)` and requires the approved 1+1 floor with configurable scale-up; `ReadinessPolicy` remains provisional | Source `CanStart(lobby, readinessPolicy)` matches the signature, but enforces `MIN_PLAYERS=8`, capacity 8–12 and AllReady behavior | Signature is now aligned; policy behavior is not. Do not treat source constants or provisional AllReady as approved requirements. |
| LobbyService transfer completion | `CompleteTransfer(lobbyId, startToken)`; backend confirmation is an ownership precondition | Source signature is `CompleteTransfer(lobbyId, startToken, backendConfirmed)`; MatchCoordinator passes literal `true` only after backend says Completed | Contract omits a source parameter. Keep the trusted coordinator as the only caller; replace a caller-controlled boolean with a typed backend-confirmation result or explicitly document the trusted boolean boundary. |
| Lobby mutation concurrency | Every mutation atomic; revision checks protect stale changes | Only `CancelStart` accepts an expected revision. Settings/readiness/map mutations do not take an expected revision. | Stale concurrent client requests can overwrite a newer lobby choice; add per-mutation expected revision or document serialization guarantees and test them. |
| WaitingRoomServer constructor | Contract constructor section lists Players, ReplicatedStorage, LobbyService and MatchCoordinator; dependency header separately names MapVoteService/ProfileSessionService | Source asserts MapVoteService, ProfileSessionService and Config as required constructor dependencies too | Contract constructor list is incomplete and can produce a bootstrap that satisfies the prose header but fails source construction. |
| MapVoteService constructor/API | Required Clock/Random/Config/Logger; StartVote(hostPlayer, lobbyId, duration, context, expectedLobbyRevision); CastVote(player,lobbyId,voteId,mapId); FinalizeVote(lobbyId,voteId,expectedRevision) | Source requires only Players/LobbyService, defaults Clock/Random; StartVote(lobbyId,duration), CastVote(player,lobbyId,mapId), FinalizeVote(lobbyId) | Caller must supply host authorization outside the service; there is no generation, expected revision, context or stable status tuple. |
| MapLoader constructor/API | Config-driven versioned registry; LoadMap returns pinned context; GetMapContext/UnloadMap | Source requires ServerStorage/Workspace; LoadMap(mapId,matchId), GetTemplate/GetLoadedMap/DestroyMap; no MapVersion | Source cannot enforce manifest version/content hash or target cleanup/context API. |
| MatchBackend constructor/API | Inject MatchRecordRepository; strict prepared/transfer/arrival tuples with TransferId and per-player attempt identity | Source requires DataStoreService, constructs legacy store, and uses LobbyId/StartToken/MatchId/ReservedServerId; ReconcileTransfer returns status/reason, not status/snapshot/reason | Durable writer ownership and tuple/version contract are not implemented. |
| MatchCoordinator result tuples | AcceptStart returns Accepted/Rejected/Pending; transfer outcomes include Partial/LaunchUnknown/RecoveryRequired | Source AcceptStart returns boolean true/false or string "Pending"; BeginTransfer returns boolean/status; backend reconciliation lacks Partial | Current WaitingRoomServer explicitly handles `true` and `"Pending"`, but source and contract status vocabularies differ and recovery states cannot be surfaced. |
| MatchArrivalService entrypoint | ValidateAndRecordArrival returns Accepted/Rejected/Pending with attempt-scoped arrival envelope | Source HandlePlayerAdded returns boolean/result and calls RecordArrival(LobbyId,MatchId,Player,PrivateServerId); it has no TransferId/ArrivalAttemptId | Current caller works with a boolean but cannot distinguish durable attempt identity or conflict by attempt. |
| MatchRuntimeService lifecycle API | Start, callbacks for roster/profile/departure, abort, revalidation, generation, shutdown and readiness snapshot | Source exposes Start/Destroy; event handlers are private and only current PlayerRemoving after Active is forwarded | Target abort/readiness/shutdown lifecycle is not implemented. |
| PlayerDataService API | Profile snapshot, operation status, transaction envelope, reconciliation and shutdown APIs with lease token/generation | Source exposes LoadProfile/RenewSession/ReleaseProfile/GetProfile and direct grant/spend/equip methods | No token/fence, per-user queue or operation-ledger query/reconciliation API. |
| PlayerProfileSessionService API | ProfileLoaded/Failed/Departure/Released events and BeginDeparture/BeginShutdown | Source exposes ProfileLoaded, Start, IsLoaded and Destroy | No explicit departure/drain status for a central shutdown owner. |
| RewardService API | Dispatch persisted GrantDeliveryLedger obligations; no reward calculation | Source AwardMatchRewards(matchId,outcome,mutableSnapshot), injected RewardPolicy and inline PlayerDataService grants | Wrong ownership and input model; no persisted grant claim/acknowledgement/recovery. |
| ObjectiveService API | ApplyTrustedProgress with server-authored proof and IngestDomainEvent | Source UpdateProgress(player,objectiveId,amount,interactionId,matchId) accepts amount and ID as arguments | Caller-provided progress is not a trusted physical-interaction proof; keep method internal until adapter replaces it. |


- `WaitingRoomServer - API Contract` dependency header names MapVoteService/ProfileSessionService, but its constructor section lists only Players, ReplicatedStorage, LobbyService and MatchCoordinator. Source additionally requires MapVoteService, ProfileSessionService and Config.
- `MapVoteService - API Contract` proposes required Clock/Random/Config/Logger and VoteId-based methods; source requires Players/LobbyService and supplies Clock/Random defaults.
- `MatchArrivalService - API Contract` proposes Config/Clock and a TransferId/ArrivalAttemptId envelope; source injects explicit server identity fields and only consumes LobbyId/MatchId from TeleportData.
- `MapLoader - API Contract` requires Config and versioned map context; source requires ServerStorage/Workspace and accepts only MapId/MatchId.
- `PlayerProfileSessionService - API Contract` proposes ProfileLoadFailed/ProfileDepartureStarted/ProfileReleased and BeginDeparture/BeginShutdown; source exposes ProfileLoaded, Start, IsLoaded and Destroy only.
- Several contract headers still say “implementation pending” even where a partial source module exists. Treat that phrase as contract approval/target status only when the body clearly distinguishes current source; do not use it as a source-presence fact.

## 4B. Additional method-signature parity checks

These checks compare committed source declarations with the canonical contract method surfaces. They establish static signature alignment only; they do not establish runtime correctness.

| Module | Source signature result | Contract result |
|---|---|---|
| LobbyPolicy | `ValidateCapacity(capacity)`, `ValidatePrivacy(privacy)`, `ValidateSettings(settings)`, `ValidateLobby(lobby)`, `CanStart(lobby, readinessPolicy)` | Method names/parameter order aligned after the contract was corrected to include readinessPolicy. Source behavior remains nonconformant: min 8/capacity 8–12, two-map allowlist and provisional AllReady. |
| RoleService | `AssignRoles(players, mapId, matchId, waitingSinceByUserId?)`, `GetPlayerRole(playerOrUserId)`, `GetAssignments(matchId)`, `IsThreat(playerOrUserId)`, `IsSurvivor(playerOrUserId)`, `ClearAssignments(matchId)`, `GetAssignmentHistory(userId)`, `FinalizeMatch(matchId)`, `Destroy()` | Parameter order and result tuple (`success, assignments, reason`) align. Contract now documents the optional waiting-time map. Source still supports only two maps, fixed one-threat and legacy size bounds. |
| RoleHistoryStore | `GetSnapshot(candidateUserIds)`, `GetMatchSelection(matchId)`, `CommitSelection(expectedVersion, selectedUserId, matchId, assignedAt)`, `GetHistory(userId)`, `ClearMatchSelection(matchId)`, `Destroy()` | Contract now lists Destroy. Core method shapes align; ClearMatchSelection currently removes the match tombstone and creates the conditional replay risk described in §3.11. |
| MultiplayerConfig | `Validate(config?) -> (boolean, reason?)` | The contract described validation behavior but omitted the callable method. A source public API signature is now documented. Its current defaults still enforce legacy 8–12/one-threat and must not be treated as approved target values. |

The remaining exact-tuple discrepancies are listed in §3. Do not collapse source signatures and target contracts into one presumed interface when a compatibility adapter is required.
## 5. Dependency order and minimum safe integration sequence

Do not wire all modules at once. The minimum safe sequence is:

1. **Owner decisions:** do not reopen OD-001–024 or OD-060–064. Apply their approved boundaries. Resolve only remaining parameters and interface choices: maximum population/role ratios/additional-controller policy; AllReady readiness policy; map-vote tie/no-vote behavior; exact reward eligibility/amounts; pre-Active abort transition; fallback destination; retry/lease/retention/shutdown budgets and policy versioning.
2. **Contract normalization:** establish one current signature/status tuple per source module and mark old signatures subordinate. Update WaitingRoomServer callers in the same change as MapVoteService/MatchCoordinator API changes.
3. **Persistence foundation:** design lease fencing/FIFO/fingerprint/release semantics and MatchBackend repository extraction without changing persistent identifiers until migration approval. Add fault-injection tests before integration.
4. **MatchPlace dependency graph:** implement approved RewardPolicy/DisconnectPolicy and durable result/return owners; construct consumers before producers. Subscribe MatchRuntimeService and ProfileSessionService before MatchArrivalService starts.
5. **Roster/readiness:** make RosterCompleted replayable/queryable or otherwise provably subscribed-before-start; validate every roster member and profile after every yield; define pre-start departure and failure return path.
6. **Map/gameplay context:** build five-map versioned catalog, embodied/environment controller interfaces, map manifests and authored templates; pin MapVersion/ObjectiveGraphVersion into match context.
7. **Trusted gameplay transactions:** implement TrustedInteractionAdapter, inventory/resource/craft/shelter transaction ownership, objective event ingestion, individual escape and immutable result evidence.
8. **Reward/return:** commit immutable result and reward plan before per-player delivery; persist grant/return ledgers; recover departed players on rejoin.
9. **Shutdown and verification:** one ShutdownCoordinator; deterministic unit/service tests, integration/fault-injection tests, then Studio two-place and multiplayer tests. No release claim until all gates are evidenced and owner-approved.

## 6. Regression test requirements derived from source

These are test specifications, not claims that tests exist or have passed.

- **Lobby 1v1:** one Survivor + one controller can form/start when all approved readiness requirements are met; two-player roster remains exact through transfer/admission; larger population behavior must implement the approved OD-060 scale-up direction without inventing the still-unspecified cap or role ratios.
- **Map scope:** each of five MapIds maps to the correct controller mode; Tempest/Wildfire do not require an embodied ThreatSpawn; missing version/template fails closed.
- **Vote generation:** timer A runs after vote B starts both before and after B's deadline; strict generation contract returns StaleEvent and leaves B unchanged; no-vote and tie outcomes follow approved policy.
- **Transfer ambiguity:** crash after durable LaunchRequested but before/after TeleportAsync; restart must not full-group relaunch without authoritative evidence; stale TeleportInitFailed must not mutate a newer player attempt.
- **Arrival:** duplicate PlayerAdded/HandlePlayerAdded calls; RosterCompleted-before-PlayerAdmitted; pending retry exhaustion; late subscriber; wrong reserved server; wrong source; duplicate/conflicting ArrivalAttemptId.
- **Match readiness:** roster member leaves before all profiles load; a profile load completes after lifecycle cancellation; destroy during InitializeMatch/StartMatch; no kick-only path without durable abort/return.
- **Profile lease:** expired lease cannot renew; same JobId reacquisition creates distinct fence; delayed UpdateAsync transform rechecks time at execution; stale release/write cannot mutate new owner; durable release failure retains recoverable local state.
- **Transactions:** same transaction ID/same fingerprint is AlreadyApplied; same ID/different payload is Conflict for rewards, receipts and spends; retry order remains per UserId; cache only publishes committed revision.
- **Objective trust and solo viability:** caller cannot choose progress amount/target/phase; adapter validates distance/LOS/role/phase/MapVersion; dependency failure cascades; each required graph path and RequiredPlayers threshold must be completable by one Survivor; extraction readiness does not imply individual escape.
- **Reward/return:** disconnect before grant, during grant and after grant-before-ack; duplicate dispatcher; same MatchId/ResultId after rejoin; one participant return failure does not block other participants.
  - **Role history:** inject failure after U_<UserId> update but before M_<MatchId> Committed; retry must not increment twice. Race two servers claiming one MatchId with different users; exactly one selection commits. Race two MatchIds against the same user Version; one receives VersionConflict and retries from a fresh snapshot. After FinalizeMatch cleanup, replay the same MatchId and verify a retained tombstone rejects it (or verify the enforced MatchId uniqueness boundary).
- **Objective solo path:** for each of five versioned maps, traverse every required objective dependency path with one Survivor; reject any required node whose RequiredPlayers exceeds one or whose resource/shelter gate is unreachable; optional co-op bonuses must not block completion.
- **Shutdown:** one global deadline; stop new mutations; drain queues; persist pending obligations; release leases only after durable drain; idempotent repeated BindToClose/Destroy.

## 7. Source file inventory and evidence hashes

All hashes below are Git blob SHAs from the reviewed source snapshot.

| Runtime file | Blob SHA |
|---|---|
| `src/match/MatchPlaceBootstrap.server.lua` | `940c33e579655c1f602a98cd12929d4b19565867` |
| `src/server/WaitingRoomBootstrap.server.lua` | `250d3f233e34630ba5041d571b5f843e4434e2e1` |
| `src/server/Services/LobbyPolicy.lua` | `a9b02a1274cc54b84ac569e62de2a51f957bf6cd` |
| `src/server/Services/LobbyService.lua` | `34ad6138489880f411c9e5b85265a93e1e1b0c52` |
| `src/server/Services/WaitingRoomServer.lua` | `51a6fb9ffc04e2413937eefed54b53448083499a` |
| `src/server/Services/MapLoader.lua` | `a4c2274baced7f78aa2aa56f42faface2918b180` |
| `src/server/Services/MapVoteService.lua` | `9aaa33c24dfeabdad090dcf8f0dccce2945bb1f3` |
| `src/server/Services/MatchArrivalService.lua` | `cb4d2683243cbbd983a9574c0e0f51727f246c94` |
| `src/server/Services/MatchBackend.lua` | `76788d32d525e57dc4b440de0b41021de952f658` |
| `src/server/Services/MatchCoordinator.lua` | `eefdaf391320da6dfee5d9c7185d6263d2b916e2` |
| `src/server/Services/MatchRuntimeService.lua` | `dd8a1c8cdf4312284e18d777a975d5afee447f35` |
| `src/server/Services/MatchService.lua` | `294a0ab1fcab44f2bc8966bda5167477b90d3715` |
| `src/server/Services/MonetizationCatalog.lua` | `38c9c189dd198b6190bc68a8b7802328eb05a166` |
| `src/server/Services/MonetizationService.lua` | `4b0fa8958ee3c48784c594e7475f320dec64f65c` |
| `src/server/Services/MultiplayerConfig.lua` | `016ebb57acd631dbebfb07bb9b8d341b14de19b1` |
| `src/server/Services/ObjectiveService.lua` | `82d2e6594124277d888cd7130ea29b4910585563` |
| `src/server/Services/PlayerDataService.lua` | `dfcac69df3d765d624b9a0d96ccda846fe5b915a` |
| `src/server/Services/PlayerProfileSessionService.lua` | `73374e6223898613267143b27ccb57c0a57e6eef` |
| `src/server/Services/RewardService.lua` | `d472f88f557b58d79ad6f863903b107574960c65` |
| `src/server/Services/RoleHistoryStore.lua` | `d02b00a297025710875e93f9616069cc1579a69e` |
| `src/server/Services/RoleService.lua` | `6cca8e1a8e24c503f01b63d2b8a981c56cf16a6b` |

All 21 runtime Lua/Luau source hashes are recorded.

## 8. Remaining work and closure criteria

This crosswalk now maps 41/41 canonical API IDs to source/caller status and inventories/hashes all 21 tracked runtime Lua/Luau files. It lists the public method surface of 20 implemented modules, enumerates 13 major source/contract tuple or policy mismatches, and records four additional signature-parity checks. The crosswalk is complete as an inventory and major-boundary map; the full line-by-line tuple/caller conformance audit and runtime validation remain open.

Still open:
- Finish exact method-tuple, return-shape, status-enum, identity-key, revision, retry and supersession review for every method in the 20 implemented modules, including lower-level methods not listed in the major-mismatch table.
- Verify every indirect caller/consumer against the latest canonical signatures, especially MatchService/RoleService, MatchResultsRepository/RewardService, MatchBackend/MatchCoordinator/MatchArrivalService and PlayerDataService/MonetizationService.
- Complete RoleHistoryStore concurrency fault-injection analysis and MonetizationService/receipt edge-case review.
- Build and execute unit/service/fault-injection tests; no test suite was found in the reviewed source tree.
- Run Studio two-place and multiplayer tests; Studio/runtime access was not available in this audit.
- Implement approved architecture changes only after the source crosswalk, owner-selected numeric parameters and test plans are reviewed. No source code was changed in this pass.

No source code, runtime behavior, owner decision or persistent DataStore schema was changed by this crosswalk.

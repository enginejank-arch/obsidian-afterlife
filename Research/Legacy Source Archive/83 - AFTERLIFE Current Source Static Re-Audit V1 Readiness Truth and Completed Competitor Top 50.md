# 83 - AFTERLIFE Current Source Static Re-Audit, V1 Readiness Truth and Completed Competitor Top 50

**Audit date:** 2026-12-26 | **Branch:** main | **Mode:** static source reading and design/research only.

No code execution, tests, Studio, playtests, implementation, publishing or deployment occurred.

## 1. Current source inventory

Current source tree snapshot: 123 tracked entries; 21 Luau files (19 server service modules and 2 bootstraps). No src/client or src/shared tree exists. No authored map templates/assets exist. No Lua source files were added during Research/65–82.

The 19 services are LobbyPolicy, LobbyService, MapLoader, MapVoteService, MatchArrivalService, MatchBackend, MatchCoordinator, MatchRuntimeService, MatchService, MonetizationCatalog, MonetizationService, MultiplayerConfig, ObjectiveService, PlayerDataService, PlayerProfileSessionService, RewardService, RoleHistoryStore, RoleService and WaitingRoomServer.

Bootstraps: src/server/WaitingRoomBootstrap.server.lua and src/match/MatchPlaceBootstrap.server.lua.

## 2. Production readiness

- LobbyPlaceId and MatchPlaceId are zero sentinels. Config.Validate rejects them, so startup intentionally blocks.
- ReadinessPolicy is AllReady but marked provisional; owner approval is still open.
- Match timings, retry values and rate limits are provisional.
- MonetizationCatalog DeveloperProducts and GamePasses are empty.
- MonetizationService is the current ProcessReceipt owner. It acknowledges only after GrantPurchase succeeds.
- Purchase tombstones record PurchaseId, ProductId and GrantedAt, but no CatalogVersion, GrantDefinitionVersion or canonical payload fingerprint.
- HasGamePass uses UserOwnsGamePassAsync and returns one boolean; it does not distinguish temporary trial access from permanent Owned.
- No Creator Hub ProductIds, PassIds, prices or approved grant definitions exist.

**Status:** no production startup, no live products, no monetized V1.

## 3. MatchPlace composition

MatchPlaceBootstrap constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. It starts profile-session listeners before MatchArrivalService, which is the correct consumer-before-producer order for PlayerAdmitted.

It does not construct/start MatchRuntimeService, MatchService, RoleService, RoleHistoryStore, MapLoader, ObjectiveService or RewardService. It also lacks CombatService, SurvivorStateService, ThreatService, Inventory/Resource/Crafting/Shelter, MatchResults and ReturnToHub modules.

MatchService constructor requires Players, Config, RoleService, MapLoader, ObjectiveService, RewardService and DisconnectPolicy. RewardService separately requires PlayerDataService and RewardPolicy. These dependencies are not composed by the current MatchPlace bootstrap.

**Status:** admission/profile foundation exists; gameplay runtime is not composed.

## 4. Persistence and reward integrity

### 4.1 Profile lease is not acquisition-fenced
Durable SessionLock stores JobId and ExpiresAt only. It has no unique per-acquisition LeaseToken/generation. LoadProfile permits same-JobId reacquisition. _updateOwnedSession compares JobId and expiry, but captures now before the yielding UpdateAsync and uses that stale value inside the transform. RenewSession checks JobId only. ReleaseProfile clears the lock when JobId matches and does not verify the exact Player object or lease generation.

The local heartbeat generation stops an old heartbeat task but does not fence stale durable operations from an older same-server acquisition.

**Required design:** unique opaque LeaseToken/generation per successful acquisition; persist JobId + token + expiry; compare exact token and current expiry inside every mutation/renewal/release transform; evaluate current time inside the transform; bind local Player identity and token.

### 4.2 No per-user ordered persistence queue
PlayerDataService wraps DataStore operations with bounded retries, but has no per-UserId serialized queue spanning acquisition, mutation, renewal, release, retries and in-memory profile publication. Concurrent operations can race in cache publication and ordering.

**Required design:** one per-user queue/actor, bounded depth, stable operation IDs, explicit pending/conflict statuses, retry with jitter and no same-key reentrant waits.

### 4.3 Departed-player reward/profile release conflict
PlayerProfileSessionService listens to PlayerRemoving and calls ReleaseProfile. RewardService loops the full assignment roster and calls GrantRewardTransaction. That grant path uses _updateOwnedSession, which requires a currently loaded profile and a Player object in the current server's session map. A player who leaves before reward commit may have their profile released first. Do not rely on PlayerRemoving listener order.

**Required design:** durable result/outbox obligations independent of live Player objects, or bounded profile handoff; immutable grant IDs and payload fingerprints; retry/reconciliation across sessions.

### 4.4 Receipt tombstone identity is incomplete
GrantPurchase checks PurchaseId and ProductId, then stores ProductId/GrantedAt. It does not compare canonical grant payload fingerprint or catalog/grant versions.

**Required design:** PurchaseId + ProductId + ProductKey + CatalogVersion + GrantDefinitionVersion + canonical payload fingerprint committed atomically; retain old definitions for receipt replay.

### 4.5 Shutdown is not one coordinated drain
BindToClose calls cleanup and services release profiles, but no single coordinator freezes new mutations, drains all per-user queues, preserves unresolved outbox receipts/results and releases only matching token-fenced leases.

**Required design:** one idempotent shutdown coordinator, bounded queue drain, durable pending obligations and token-fenced release.

## 5. MatchBackend persistence ownership

MatchBackend directly owns AFTERLIFE_MatchTransfers_v1, constructs key L_ + LobbyId and performs GetAsync/UpdateAsync. It has no per-key serialized queue/retry wrapper. One current record per LobbyId can overwrite prior terminal attempt/history. LaunchRequested is a conservative at-most-once claim.

The vault MatchRecordRepository contract says the repository owns durable match record persistence, while source MatchBackend owns it directly. Exactly one owner must be chosen.

TeleportAsync is an external side effect; a DataStore transaction cannot guarantee exactly-once teleport. If a server claims LaunchRequested and crashes before/after invoking TeleportAsync, a later process cannot safely infer whether teleport occurred. Preserve conservative at-most-once launch and explicit reconciliation.

## 6. Match outcomes, combat and escape

ObjectiveService UpdateProgress validates Player instance, roster membership, objective state and role authorization. It does not validate trusted world interaction identity, server-side distance, line of sight, phase, cooldown or map instance; the trusted server interaction adapter is missing.

Interaction idempotency is capped at 256 IDs per player per objective and 1,024 per objective.

Completing an objective marked IsFinalEscape sets one boolean FinalEscapeComplete. GetOutcomeSnapshot returns only SurvivorEscapeComplete; it does not return escaped UserIds, ActiveSurvivorCount or canonical participant states. Source does not implement individual CompleteEscape(player).

MatchService maintains ActiveSurvivorCount and decrements it in HandlePlayerRemoving. It reads outcomeSnapshot.ActiveSurvivorCount only if present, but ObjectiveService does not return it. It treats the final objective boolean as SurvivorVictory rather than proving each individual escape. ResolveMatch calls RewardService before committing Outcome/Results; no immutable finalized result/outbox exists.

DisconnectPolicy is injected but final threat disconnect/rejoin/AI fallback policy remains unapproved and unwired.

Missing source modules: CombatService, SurvivorStateService, Health/downed/revive/effects domain, EscapeCoordinator, ThreatService, InventoryService, ResourceService, CraftingService, ShelterService, MatchResultsService, ReturnToHubCoordinator and MatchRecordRepository.

## 7. Map, client and content readiness

MapLoader expects ServerStorage/AfterlifeMaps/{MapId} Models with SurvivorSpawns folder, ThreatSpawn BasePart, ObjectiveDefinitions folder, ResourceSpawns folder and ShelterZones folder. No authored map templates/assets exist.

No client/shared source tree exists. No client HUD, lobby/match UI, objective board, inventory/crafting/shelter UI, input mapping, camera, audio or animation delivery source exists. These remain design documents.

## 8. Competitor Top 50 completion

The curated Top 50 database now accounts for all 50 ranked positions across Research/73–82. Six titles repeat at multiple ranks, so there are 44 distinct experiences.

This closes the initial title-level scan, not the deeper competitor program. Remaining:
- full in-game purchase prompt inventories with capture date/region;
- 90-day official update/event timelines;
- consistent top-20 YouTube long-form/Shorts/TikTok samples;
- creator concentration and 7/30/90-day repeat sampling;
- evidence normalization and contradictory source resolution;
- private retention/revenue only where developers disclose it.

Public visits, favorites, active users, session estimates and creator views are snapshots/proxies—not D1/D7/D30, payer conversion, ARPPU or revenue.

## 9. Actual V1 status

- Lobby server foundation exists.
- Match transfer/admission and profile primitives exist.
- MatchPlace gameplay composition is incomplete.
- Profile lease fencing, ordered writes, durable reward outbox and shutdown drain are unresolved.
- Combat, individual escape, threat, inventory/resource/crafting/shelter and results/return modules are absent.
- Client/shared code and map assets are absent.
- Production PlaceIds are zero sentinels.
- Monetization catalogs are empty.
- No operational or monetized V1 exists.

## 10. Next work in order

1. Reconcile source README, vault dashboard, knowledge map and API contracts against exact source truth.
2. Finalize profile lease fencing, per-user queue, receipt fingerprints, reward outbox/tombstone horizon and shutdown coordinator design.
3. Finalize MatchBackend/MatchRecordRepository single-writer ownership, attempt history and launch ambiguity recovery.
4. Finalize MatchPlace event order, pre-start roster loss, profile readiness, immutable result and return-to-hub contracts.
5. Finalize provisional RewardPolicy, DisconnectPolicy and SurvivorVictoryPolicy for owner review.
6. Complete exact API tuples and trusted interaction boundaries for Inventory/Resource/Crafting/Shelter/Combat/Threat/Escape.
7. Complete map manifests/objective graph design, client UI/input/accessibility and monetization/operations/analytics.
8. Deepen competitor evidence with store captures, update timelines and creator samples.

No testing, implementation, Studio/runtime execution, playtesting, publishing or deployment occurred.

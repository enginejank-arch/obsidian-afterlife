# 50 — AFTERLIFE MatchPlace Composition, Reward Lifecycle and 2026 Discovery Design

**Research date:** 2026-12-26  
**Source repository:** `enginejank-arch/Afterlife`  
**Vault:** `enginejank-arch/obsidian-afterlife`  
**Branch:** `main`  
**Source commit reviewed:** `2cd70cd2c68debe2332c4e600618c37ca0ffa973`  
**Method:** Git tree inventory, static reading of current Lua modules and contracts, and official Roblox documentation review.  
**Status:** Design/research only. No implementation, testing, playtesting, Studio execution, publishing or deployment.

---

## 1. Executive status

The current game source tree contains 89 entries and 21 tracked Lua files (19 service modules and two server bootstraps). The project has a meaningful server-side foundation, but not an integrated or operational V1.

The highest-priority issue remains MatchPlace composition. The existing MatchPlace bootstrap constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. It does not construct or start MatchRuntimeService, MatchService, RoleService, RoleHistoryStore, MapLoader, ObjectiveService or RewardService.

Two required MatchService constructor dependencies are also absent from tracked source: RewardPolicy and DisconnectPolicy.

A second important issue was identified in the lifecycle boundary: a departing player’s profile can be released while MatchService is resolving the match and RewardService is attempting to grant rewards to the entire roster. PlayerDataService's grant path requires the player to remain loaded in the current server session. This creates a design-level recovery gap for disconnected participants.

## 2. Static source inventory refresh

### 2.1 Current source

- Waiting-room: LobbyPolicy, LobbyService, MapVoteService, MatchCoordinator, MatchBackend, WaitingRoomServer.
- MatchPlace: MatchArrivalService, MatchRuntimeService, MatchService, MapLoader, ObjectiveService, RoleService, RoleHistoryStore.
- Persistence/economy: PlayerDataService, PlayerProfileSessionService, RewardService, MonetizationService, MonetizationCatalog.
- Entrypoints: WaitingRoomBootstrap and MatchPlaceBootstrap.

### 2.2 Not present as source modules/content

- InventoryService, ResourceService, CraftingService, ShelterService, ThreatService.
- RewardPolicy and DisconnectPolicy.
- MatchResultsService, ReturnToHubCoordinator, MatchRecordRepository.
- Trusted objective/world-interaction adapter.
- Map templates, resource nodes, shelter zones, objective definitions and marker content.
- Client UI/HUD/input/camera/audio/animation source.
- Real product/gamepass IDs and a populated catalog.
- Published PlaceIds.

## 3. MatchPlace composition findings

The current MatchPlace bootstrap starts arrival admission without first starting MatchRuntimeService because that runtime is not constructed. The required service graph and event ordering are documented in the vault's **MatchPlace Composition, Lifecycle and Reward Ownership Design**.

The essential ordering principle is consumer-before-producer:
- PlayerProfileSessionService must subscribe to PlayerAdmitted.
- MatchRuntimeService must subscribe to RosterCompleted and ProfileLoaded.
- MatchArrivalService starts last and emits those events.
- MatchRuntimeService must independently confirm that every roster member has a loaded profile before initializing MatchService.

This matters because RosterCompleted can be fired during the final player's arrival handler before PlayerAdmitted for that same player is emitted.

## 4. Reward/session lifecycle conflict

Static source call chain:

1. PlayerProfileSessionService listens to Players.PlayerRemoving and calls ReleaseProfile.
2. MatchRuntimeService also listens to PlayerRemoving and calls MatchService.HandlePlayerRemoving.
3. MatchService may resolve the match due to threat disconnect or survivor elimination.
4. MatchService calls RewardService for the complete assignment set.
5. RewardService calls PlayerDataService.GrantRewardTransaction per user.
6. PlayerDataService._updateOwnedSession rejects a user whose current Player/session is no longer present in its in-memory maps.

This is not a runtime observation; it is a source-level dependency conflict. Listener execution order is not an acceptable correctness mechanism.

Required design alternatives:
- A durable, idempotent grant path that safely works after a player leaves while respecting profile fencing.
- A separate durable pending-reward obligation reconciled by a future valid profile session.
- An owner-approved bounded result/reward finalization and profile handoff policy with shutdown recovery.

No alternative is selected in this research note. The owner must approve the durability and retention model before source changes.

## 5. Durable match-record ownership mismatch

The vault MatchRecordRepository contract describes a sole persistence owner with MatchBackend as orchestration. Current source MatchBackend directly owns DataStore name/key and UpdateAsync transitions. No MatchRecordRepository source module exists.

Exactly one record owner must be chosen. Do not let MatchBackend and MatchRecordRepository both mutate the same records. If MatchRecordRepository is introduced, it should become a private persistence dependency behind MatchBackend, preserving MatchBackend's orchestration surface. Alternatively, the contract can be narrowed to the current MatchBackend ownership. Result and return records need a defined versioned relationship to the transfer record.

## 6. Map content/runtime schema alignment

Current MapLoader expects a ServerStorage/AfterlifeMaps map Model with SurvivorSpawns, ThreatSpawn, ObjectiveDefinitions, ResourceSpawns and ShelterZones. ObjectiveService reads ObjectiveDefinitions child Folder/Configuration instances and their attributes.

ObjectiveService already validates objective IDs, dependency references and dependency cycles. A future manifest format should compile to or map deterministically onto this existing runtime contract, rather than create a second incompatible definition system.

No actual map templates or marker content are in the source repository. Exact asset IDs, coordinates and object references must come from the real Roblox place.

## 7. Official Roblox Discovery evidence

Roblox Creator Hub's current Discovery FAQ and Discovery documentation describe a system optimized for long-term retention and long-term monetization. Important signals include:
- Play-through rate.
- First-play bounce rate.
- Play days per user.
- Playtime per user.
- Intentional co-play days per user.
- Qualified play sessions per user.
- Spend days and Robux spent per user.

The published windows include Day 1, Days 2–7 and Days 8–28. Roblox states the metrics are averages per user rather than total player counts. It also says engagement from users first acquired through ads is excluded from organic Recommended for You ranking signals.

Implications for AFTERLIFE:
- First-session role clarity and the first meaningful objective action are core product design, not polish.
- The game should make it easy to play intentionally with friends and return together.
- The Waiting Room should communicate party and match state without creating unnecessary queue friction.
- Product quality and long-term value come before monetization optimization.
- Accurate metadata, custom thumbnails and gameplay previews matter; misleading giveaways and mismatched content can limit discovery.
- Do not design coercive attendance streaks or paid competitive advantages as substitutes for a satisfying core loop.

Sources:
- https://create.roblox.com/docs/discovery
- https://create.roblox.com/docs/discovery-faq
- https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox

## 8. Official Roblox Replay 2026 evidence

Roblox's December 15, 2026 Replay reports:
- More than 130 million daily active users.
- More than 90 billion hours spent on Roblox.
- Horror was the seventh-most-searched query in 2026 and was up 24% year over year.
- Players try about 18 new games per month on average.
- Social, survival, RPG, action and shooter experiences all appear among strong platform trends.

This is platform-level evidence, not a promise of demand for AFTERLIFE. The opportunity is to make the asymmetric horror-survival promise immediately legible and distinct: one player controls a map-specific threat, while survivors cooperate through objectives, resource choices and shelter/escape systems.

Source:
- https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next

## 9. Monetization design implications

The current MonetizationCatalog intentionally contains empty DeveloperProducts and GamePasses tables. This is correct until real published product identifiers and approved grants exist.

The product architecture still needs:
- V1 product catalog and catalog versioning.
- Approved product IDs, prices and exact grant payloads.
- Purchase-place ownership and one ProcessReceipt callback owner per server process.
- PurchaseId idempotency and durable grant-before-acknowledgement.
- Product kill switch and catalog rollback.
- Refund/support process and operator audit record.
- Explicit separation between paid receipts and match-earned rewards.

Roblox's current monetization documentation lists developer products, passes, subscriptions and creator rewards as distinct earning mechanisms. These are options to evaluate, not a mandate to ship all of them. Product selection, price, subscription scope and paid benefits remain owner decisions.

Sources:
- https://create.roblox.com/docs/get-started/monetization
- https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- https://create.roblox.com/docs/reference/engine/classes/MarketplaceService

## 10. Next work queue

### P0
1. Reconcile MatchPlaceBootstrap contract to actual constructors and event order.
2. Define RewardPolicy and DisconnectPolicy with owner-approved behavior.
3. Resolve departed-player reward durability and profile release ordering.
4. Resolve MatchBackend versus MatchRecordRepository ownership.
5. Align immutable result, reward and per-player return records.
6. Define shutdown/drain behavior for receipt, reward, profile and transfer operations.

### P1
1. Align map manifests with MapLoader/ObjectiveService runtime schema.
2. Author both maps' objective graph data and trusted interaction marker IDs.
3. Reconcile atomic inventory transaction design with resource collection, crafting and shelter placement.
4. Define threat ability kits, telegraphs, counterplay and server-authoritative actions.
5. Author a shared trusted interaction adapter contract.

### P2
1. Complete client UI/HUD/input/camera/audio/animation/accessibility design.
2. Define analytics, privacy classes, retention and operational runbooks.
3. Complete product catalog governance and monetization support/recovery policy.
4. Continue dated Top 50 shop/update/creator evidence capture; do not infer private retention or revenue from public activity.

## 11. Future ideas

- Match incident timeline with per-player state and safe recovery reason codes.
- Contract-generated service dependency/readiness matrix.
- Map manifest compiler and content catalog authoring tools.
- Sanitized operator console for MatchId, OperationId and PurchaseId.
- Reward-definition simulator before numeric balance approval.
- Privacy-safe creator highlights from aggregate match events.
- Accessibility-aligned threat telegraphs across visual/audio channels.
- First-session role-comprehension and first-objective journey design.
- Cosmetic identity collection with earnable and premium paths.

## 12. Truth boundary

This is static source and public-document research only. No source implementation was changed. No tests, playtests, Studio/runtime execution, publishing or deployment occurred. Nothing is described as integrated, tested, operational or monetized merely because its design or source exists.

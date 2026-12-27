# AFTERLIFE — Cross-Repository Static Readiness, V1 Design and Platform Research

**Research cut-off:** 2026-12-26  
**Repository:** `enginejank-arch/Afterlife`  
**Vault:** `enginejank-arch/obsidian-afterlife`  
**Source branch:** `main`  
**Latest source commit observed:** `d8a0e177bc54890bbeb5e92f9f7dc16f40626100` — `docs: complete service inventory and MatchPlace event-order design`  
**Mode:** Deep static research, architecture reconciliation and design only.  
**Execution boundary:** No tests, no playtests, no Studio session, no runtime execution, no publishing, and no production operations.

---

## 1. Executive status

AFTERLIFE is a Roblox asymmetric multiplayer survival-horror experience with two map fantasies sharing one multiplayer foundation:

- **The Forgotten Valley:** one player controls a catastrophic environmental threat.
- **The Hollow Forest:** one player directly controls the Warden monster.

The canonical multiplayer target remains 8–12 players, one player-controlled threat and 7–11 survivors. The connected game repository contains **21 tracked Lua files**, including **19 service modules**. The project is therefore beyond a blank design-only repository: substantial server-side source has been authored.

That does **not** mean V1 is integrated or operational. The README, V1 completion architecture and direct source inspection agree that important dependencies and gameplay/content layers remain absent. Treat the current state as **authored server foundation with incomplete MatchPlace composition and missing V1 gameplay systems**, not as a playable or production-ready game.

### Status vocabulary

| Status | Meaning |
|---|---|
| Designed | Requirement or architecture documented |
| Authored | Source file exists in Git |
| Integrated | Required dependencies are constructed, connected and lifecycle-managed |
| Static-reviewed | Source/contracts have been read for consistency; not executed |
| Tested | Explicit test evidence exists |
| Production-verified | Published environment behavior and operations have been confirmed |

Never promote Authored to Integrated, Tested or Production-verified without evidence.

## 2. Repository and source inventory

### 2.1 Confirmed repository layout

The game repository contains:
- `src/server/Services/` — lobby, transfer, profile, role, map, objective, reward and monetization primitives.
- `src/server/WaitingRoomBootstrap.server.lua` — waiting-room composition root.
- `src/match/MatchPlaceBootstrap.server.lua` — destination admission bootstrap.
- `default.project.json` and `match.project.json` — separate Rojo mappings.
- `Research/` — market research, source audits, V1 architecture and production references.

The Obsidian vault is a separate repository. An earlier continuation note described the absence of a Source Code folder inside the vault repository; that is not evidence that the separate game repository lacks Lua source. Future reviews must inspect both repositories together.

### 2.2 Authored service areas

Existing source includes:
- LobbyPolicy, LobbyService, MapVoteService and WaitingRoomServer.
- MatchBackend, MatchCoordinator and MatchArrivalService.
- RoleHistoryStore and RoleService.
- MapLoader, ObjectiveService, MatchService and MatchRuntimeService.
- PlayerDataService and PlayerProfileSessionService.
- RewardService and MonetizationService.
- MultiplayerConfig and MonetizationCatalog.
- WaitingRoomBootstrap and MatchPlaceBootstrap.

The source tree does not contain the complete service/content set described by the design contracts. In particular, the current tracked source inventory does not include InventoryService, ResourceService, ThreatService, ShelterService, CraftingService, MatchRecordRepository, a dedicated ReturnToHubCoordinator, RewardPolicy, trusted objective world adapters, client UI/input/camera/audio/animation controllers, or actual map templates.

## 3. Critical integration findings

### P0 — MatchPlace composition is incomplete

The current `MatchPlaceBootstrap.server.lua` constructs:
1. MatchBackend.
2. PlayerDataService.
3. MatchArrivalService.
4. PlayerProfileSessionService.
5. MonetizationService.
6. It starts profile sessions, monetization and arrival admission.

It does **not** construct or start the rest of the match runtime graph. The existing MatchRuntimeService requires MatchArrivalService, ProfileSessionService and MatchService, but it is not composed by this bootstrap. MatchService itself requires RoleService, MapLoader, ObjectiveService, RewardService and an approved DisconnectPolicy. RewardService requires an injected RewardPolicy. The map and trusted interaction adapters are also absent.

**Design consequence:** admission can exist without a complete playable match. A complete composition root must explicitly define dependency construction order, event subscription order, readiness gates, startup failure behavior, and reverse-order cleanup. MatchRuntimeService and ProfileSessionService must subscribe before MatchArrivalService can emit the events they consume.

### P0 — Content and gameplay systems are missing

- MapLoader expects server-owned templates under ServerStorage/AfterlifeMaps, including SurvivorSpawns, ThreatSpawn, ObjectiveDefinitions, ResourceSpawns and ShelterZones.
- The tracked source tree does not provide the map templates or final content manifests.
- ObjectiveService owns objective graph/progress state but intentionally does not replace trusted server-owned interaction adapters.
- Inventory/resource/crafting/shelter and threat ability source modules are absent.
- No client source currently provides input, lobby UI, match HUD, camera, audio or animation presentation.

**Design consequence:** the two map names and their service contracts do not yet constitute two complete gameplay experiences. Each map needs an authored manifest, objective graph, resource/shelter regions, threat ability registry, spawn definitions, accessibility cues, audio/lighting profile and explicit win/escape logic.

### P0 — Economy architecture is not launch-ready

- MonetizationService exists and owns a ProcessReceipt callback within its server process.
- MonetizationCatalog is intentionally empty: no invented product IDs or benefit definitions.
- PlayerDataService contains profile and purchase/reward ledger primitives.
- EconomyService/ReceiptHandler contracts describe a broader ownership model, but the corresponding dedicated runtime modules are not in the current source tree.
- RewardService requires RewardPolicy, which is absent from source.
- The V1 catalog, Robux pricing, cosmetic benefits, receipt support/recovery and private-server scope remain owner decisions.

**Design consequence:** a receipt callback primitive is not a monetized V1. Monetization needs a complete approved catalog, durable grant semantics, one callback owner per server process, cross-server idempotency, purchase support handling and policy-compliant player-facing presentation.

### P0 — Persistence and transaction coherence

The vault's ownership reconciliation identifies a missing match-inventory atomic transaction boundary. Crafting, resource collection and shelter placement cannot safely be built from independent AddItem/RemoveItem calls if a multi-item operation must be all-or-nothing.

The design must settle:
- One owner for permanent player profiles and durable profile writes.
- Separate match-local inventory from permanent cosmetics/entitlements.
- Separate PurchaseId receipt idempotency from match reward idempotency.
- Stable operation IDs and expected revisions.
- Applied, AlreadyApplied, Rejected, Pending, Conflict, Unavailable and UnsupportedSchema outcomes.
- A single owner for compensation and reconciliation after uncertain cross-service operations.

Do not create source modules against conflicting or owner-unapproved transaction contracts.

## 4. Owner decisions that remain open

Do not invent values for:
- Empty Open lobby closure confirmation.
- Closed-lobby retention.
- Notification queue shutdown/drain policy.
- Partial initial roster wait, reduced-roster eligibility, failed-player recovery and source-lobby release.
- Partial return fallback and private-party continuity.
- Durable match/transfer/result retention and archival.
- Actual published LobbyPlaceId and MatchPlaceId, and secure place-access settings.
- AllReady readiness-policy approval.
- Final phase timing and match duration.
- Reward formulas, progression/level rules and disconnect/rejoin policy.
- AI threat fallback in V1.
- Forgotten Valley and Hollow Forest objective graphs, extraction conditions and numeric balance.
- Product catalog, IDs, pricing, refund/support and private-server scope.
- Persistent personal homes versus match-local shelters.
- Analytics retention, privacy class and operator access.

## 5. Current Roblox platform evidence and design implications

### 5.1 Discovery now values long-term player value

Roblox's current Discovery documentation describes a personalized two-stage retrieval/ranking system. The key Recommended for You signals include play-through rate, first-play bounce, play days, playtime, intentional co-play, qualified sessions, spend days and Robux spent. The June 2026 update expanded the view from a 7-day proxy to a 28-day horizon for long-term retention.

**AFTERLIFE implications:**
- The first 60–180 seconds need a clear promise, onboarding and first meaningful action. A cinematic intro that delays play can increase first-play bounce.
- The 8-player minimum creates a queue-friction risk. Design queue state, estimated wait presentation and party continuity carefully; do not lower the player minimum or add AI fill without owner approval.
- The first match must teach the role and objective without requiring a long external tutorial.
- Repeat play should come from distinct threat roles, map-specific mastery, social coordination and evolving but fair scenarios, not grind walls.
- Co-play should be intentional: easy party formation, rejoin/return continuity and clear friend invitations matter.
- Monetization should add player value after the core loop earns trust. Do not design purchases that undermine threat/survivor fairness.

### 5.2 2026 Roblox Replay reinforces the horror opportunity, not a guaranteed hit

Roblox's December 15, 2026 Replay reports more than 130 million daily active users and 90 billion hours on platform, says the average player tries about 18 new games monthly, and reports horror as the seventh-most-searched query, up 24% year over year. It also identifies 99 Nights in the Forest among the year's top five games by total hours.

**AFTERLIFE implications:**
- Horror demand is a real platform signal, but it does not validate AFTERLIFE's specific loop, art or monetization.
- The average player samples many experiences. The game needs an immediate, unmistakable premise and a strong first-session payoff.
- Do not imitate the current viral horror surface. AFTERLIFE's differentiation is player-controlled danger, coordinated survivor counterplay and two distinct threat fantasies.
- Creator coverage should emphasize readable, shareable moments: disaster telegraphs, last-second extraction, Warden pursuit, rescue decisions and role reversals. Never leak hidden survivor information in spectator or recap systems.

### 5.3 Reserved server routing

Current Creator Hub guidance recommends TeleportAsync with TeleportOptions.ReservedServerId, using a server-generated GUID. Legacy ReserveServer/ReservedServerAccessCode patterns are deprecated for new work. TeleportData is untrusted correlation metadata, not authorization. Destination admission must independently validate durable match/roster state and reserved-server identity.

The existing MatchBackend's ReservedServerId + TeleportAsync direction is aligned with this current guidance. Preserve the separation between correlation data and authorization.

### 5.4 Persistence

DataStoreService is the durable cross-session store; MemoryStoreService is for temporary, high-throughput coordination. UpdateAsync is the safer multi-server mutation primitive when concurrent writers are possible; its callback must not yield. BindToClose and session-lock recovery need explicit design. Keep durable match records separate from player profile records.

### 5.5 Monetization

Roblox documents ProcessReceipt as the developer-product grant authority and says it should be assigned only once in a server-side script per server process. PurchaseId is the unique receipt identifier. A receipt must not be acknowledged until the durable benefit is actually granted. The callback primitive is not a complete product catalog, support workflow or economy.

### 5.6 Streaming and client readiness

Instance streaming can improve join time, memory efficiency and performance, but clients may not have all Workspace descendants when they first join. Client interactions must tolerate streamed-out objects; server validation must use authoritative world state. Keep ReplicatedStorage lean and server-only map templates in ServerStorage.

## 6. V1 design sequence

The order below is a dependency sequence, not authorization to implement or test:

1. **Decision closure:** record owner answers for lobby/transfer, readiness, match duration, reward policy, disconnect policy, AI fallback, map victory conditions and monetization scope.
2. **Contract reconciliation:** finalize InventoryService atomic transactions; reconcile PlayerDataService/EconomyService/ReceiptHandler/RewardService ownership; align MatchRecordRepository, MatchBackend, MatchArrivalService and ReturnToHub.
3. **MatchPlace composition design:** define the complete dependency graph, event order, one-instance ownership, readiness, shutdown and recovery.
4. **World/gameplay content design:** finalize map manifests, objective graphs, threat kits, survivor interaction adapters, resources, recipes and shelters.
5. **Client experience design:** define first-session onboarding, role reveal, queue UX, HUD, input abstraction, safe-area layout, camera, accessibility and state-driven audio/animation.
6. **Economy/product design:** approve a small coherent cosmetic catalog, price research, product grant contracts, purchase support and rollback.
7. **Operations design:** structured logs, correlation IDs, match/transfer incident timeline, analytics events, privacy/retention, kill switches and operator runbooks.
8. **V1 source authoring:** only after the owner-approved contracts and policy decisions are stable. Keep source changes separate from runtime execution and verification.

## 7. Future ideas register

These remain proposals for later evaluation:
- **Queue experience:** a non-match training/briefing layer that teaches controls while players wait, without changing match eligibility or granting hidden advantages.
- **Role-specific onboarding cards:** concise, interactive role primers for DisasterController, Warden and survivors.
- **Threat telegraph language:** each threat ability has a distinct silhouette, sound signature, warning window and counterplay rule.
- **Cinematic event grammar:** map events escalate through a small number of legible states rather than random unreadable chaos.
- **Creator moment markers:** privacy-safe match highlights for extraction saves, near misses and coordinated plays.
- **Map manifest registry:** versioned objective, resource, shelter, lighting, audio and accessibility data tied to one content revision.
- **Match incident timeline:** lobby → transfer → admission → role assignment → phases → result → reward → return, with per-player recovery state.
- **Economy kill switches:** independently disable a product, grant path, matchmaking queue or content revision without corrupting unrelated systems.
- **First-session telemetry map:** measure time-to-role-understanding, time-to-first-objective-action and time-to-first-social-interaction using privacy-safe events.
- **Accessibility presets:** reduced camera motion, threat cue captions, adjustable audio intensity, high-contrast objective markers and simplified touch layouts.
- **Persistent personal homes as a later system:** keep separate from match shelters unless V1 scope explicitly funds the storage/content/permission pipeline.
- **Creator asset registry:** real animation/audio IDs, owner permissions, rig compatibility, duration, version and review state; never fabricate asset IDs.

## 8. Evidence and confidence rules

- Platform-reported numbers are platform facts for the stated period and methodology.
- Public CCU, visits, likes, favorites and views are demand/attention proxies, not private D1/D7/D28 retention.
- Creator views do not prove game joins or retention.
- Forecasts and design implications must be labeled as hypotheses.
- Record exact capture date, geography, platform and source when collecting competitor snapshots.
- Preserve unknown/unavailable fields rather than filling them with estimates.
- Do not convert competitor public metrics into fabricated private analytics.

## 9. Sources

Official Roblox sources reviewed on 2026-12-26:
- Discovery: https://create.roblox.com/docs/discovery
- Discovery FAQ: https://create.roblox.com/docs/discovery-faq
- June 2026 discovery update: https://about.roblox.com/en-nz/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- 2026 Roblox Replay: https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
- Teleport between places: https://create.roblox.com/docs/projects/teleport
- Private servers: https://create.roblox.com/docs/projects/teleport-private-servers
- TeleportService API: https://create.roblox.com/docs/reference/engine/classes/TeleportService
- Data stores: https://create.roblox.com/docs/cloud-services/data-stores
- MarketplaceService / ProcessReceipt: https://create.roblox.com/docs/reference/engine/classes/MarketplaceService
- Analytics: https://create.roblox.com/docs/production/analytics
- Retention: https://create.roblox.com/docs/production/analytics/retention
- Instance streaming: https://create.roblox.com/docs/workspace/streaming

## 10. Work log and truth boundary

- Connected to both private GitHub repositories and inspected their current main branches.
- Reviewed the latest source commit, source tree, project README, V1 completion architecture, source audit, relevant Luau modules and Obsidian reconciliation documents.
- Counted tracked Lua files from the Git tree; this is a repository inventory, not an execution result.
- Confirmed the MatchPlace runtime composition gap, absent gameplay source modules, absent map templates, empty monetization catalog and unresolved owner decisions from source/document inspection.
- Added current Roblox Discovery, Replay, TeleportService, DataStore, ProcessReceipt, Analytics and Streaming evidence.
- **No Lua source modules were changed.** The current owner directive prohibits implementation, and the missing modules depend on unresolved policy and contract decisions.
- **No tests, playtests, Studio sessions, runtime execution, publishing or deployment occurred.**
- Nothing is represented as functional, tested, monetized or production-ready solely because a source file or contract exists.


---

## 11. Latest source-head and lifecycle reconciliation — 2026-12-26

Latest source branch head after the research index commit: `2cd70cd2c68debe2332c4e600618c37ca0ffa973` (`docs: index cross-repository V1 readiness research`). The prior source-head value in the opening metadata is superseded by this section.

New companion design: [Research/50 — MatchPlace Composition, Reward Lifecycle and Discovery Design](https://github.com/enginejank-arch/Afterlife/blob/main/Research/50%20-%20AFTERLIFE%20MatchPlace%20Composition%20Reward%20Lifecycle%20and%20Discovery%20Design.md).

Critical newly documented P0 issue: profile release on PlayerRemoving can race with MatchRuntimeService match-disconnect handling and full-roster RewardService grants. PlayerDataService's reward mutation requires an active loaded profile session. A departed participant can therefore leave reward resolution pending. Define an idempotent durable grant recovery model before wiring the runtime.

Also reconcile MatchRecordRepository's documented sole storage ownership with MatchBackend's current direct DataStore ownership. The map manifest design must compile to the existing MapLoader and ObjectiveService folder/attribute schema.

No Lua source was modified. No tests, playtests, Studio/runtime execution, publishing or deployment occurred.


---

## 12. Current GitHub checkpoint and deeper lifecycle findings — 2026-12-26

Current source head: `591ec2adbf6d1880f5cb1466d41c02112cfcf832`. The compare from the prior checkpoint `2cd70cd2c68debe2332c4e600618c37ca0ffa973` contains only README and Research/49/50 documentation changes; no Lua source changed. Current vault head at review start: `a63a003e1936d4e73518df0e2fce41d36b28e19c`.

New static findings:
- MatchRuntimeService has no explicit pre-start roster-loss state when a player leaves after RosterCompleted but before all profiles load.
- MatchService currently passes a mutable snapshot to RewardService, while MatchResults/ReturnToHub requires RewardService to consume a finalized immutable result.
- PlayerDataService duplicate reward transaction handling checks transaction type but not the canonical payload fingerprint; a reused ID with a changed grant must be Conflict, not success.
- PlayerDataService has no explicit per-user serialized mutation queue across concurrent callers. Current Roblox player-data guidance recommends ordered per-key request processing and jittered retry discipline.
- The current source has a real durable reward/profile ownership conflict for disconnected participants. See [Research/51](Research/51%20-%20AFTERLIFE%20Durable%20Reward%20Outbox%20and%20MatchPlace%20Lifecycle%20Reconciliation.md) for the proposed outbox protocol.

Recommended design for owner approval: RewardService writes immutable per-user grant obligations to a separate durable outbox; PlayerDataService remains the only profile writer and applies each grant only under its current profile lease; the dispatcher acknowledges the outbox only after profile persistence is confirmed. This is a two-key replay protocol, not a cross-key atomic transaction. MatchBackend remains the orchestration facade while MatchRecordRepository is proposed as its single private persistence owner; no dual writers are allowed.

Official current documentation and public competitor snapshots are linked in Research/51. Public page activity/visits are not private retention or revenue. No source implementation, tests, playtests, Studio/runtime execution, publishing or deployment occurred.

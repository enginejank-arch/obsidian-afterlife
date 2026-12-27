# Ruined Season — Cross-Repository Current State and V1 Design Handoff

**Date:** 2026-12-26  
**Status:** Historical static source snapshot; use the canonical vault Source Code folder, Import Manifest and current Static Source and Contract Reconciliation for implementation facts, plus the Architecture Canonical Authority and Conflict Register for proposed target architecture  
**Historical import repository:** [enginejank-arch/Afterlife](https://github.com/enginejank-arch/Afterlife)  
**Vault repository:** [enginejank-arch/obsidian-afterlife](https://github.com/enginejank-arch/obsidian-afterlife)  
**Game commit captured by this historical snapshot:** `d8a0e177bc54890bbeb5e92f9f7dc16f40626100`  
**Execution boundary:** No tests, playtests, Studio/runtime execution, implementation runs, publishing or deployment.

## 1. Historical source-boundary correction

This handoff preserves the source layout observed before the owner clarified that the Obsidian vault is the single source of truth, including canonical executable code. The historical external game repository was the initial import source. Its source files were imported into the vault's canonical Ruined Season Source Code folder and are now maintained there. The external repository is provenance / derived-export material only; it must not override the vault.

The **21 tracked Lua files**, including **19 service modules**, describe the historical imported source inventory captured by this handoff. The corresponding code is preserved under the vault Source Code folder. It is authored source, not a complete V1. Do not equate source presence with integration or runtime readiness.

## 2. Existing authored code

The imported source snapshot contains lobby policy/state, map voting, waiting-room remotes, transfer backend/coordinator, destination admission, role history/assignment, map loader, objective graph, match state machine/runtime primitive, player profiles/session management, reward orchestration, monetization receipt primitive, configuration and two bootstraps.

## 3. Confirmed V1 blockers

1. MatchPlaceBootstrap starts admission/profile/monetization but does not construct or start MatchRuntimeService, MatchService, RoleService, MapLoader, ObjectiveService or RewardService.
2. MatchService requires an approved DisconnectPolicy and RewardService requires RewardPolicy; the latter is absent from source.
3. InventoryService, ResourceService, ThreatService, ShelterService and CraftingService are contracts only; no corresponding source modules are tracked.
4. MatchRecordRepository and a dedicated return coordinator are not present in the canonical vault source snapshot; durable match/transfer ownership needs reconciliation against MatchBackend.
5. No authored map templates, objective world adapters, resource/shelter/recipe content manifests or finalized ability kits are in source.
6. No client UI/input/camera/audio/animation source is present.
7. MonetizationCatalog is intentionally empty. Product IDs, benefits and pricing are not approved.
8. PlaceIds are zero sentinels; AllReady and multiple timings/rate limits remain provisional.
9. Partial transfer/return, persistence retention, reward policy, threat disconnect/rejoin and AI fallback require owner decisions.

## 4. Current platform research implications

Roblox's current discovery system values a 28-day view of long-term engagement and monetization, with play-through, first-play bounce, play days, playtime, intentional co-play, qualified sessions and spending signals. Roblox Replay 2026 reports horror search interest up 24% year over year and identifies 99 Nights in the Forest among top experiences by total hours. These are market signals, not a promise of success.

Ruined Season should prioritize immediate role clarity, a low-friction first match, readable threat telegraphs, meaningful team cooperation, party continuity, map-specific mastery and cosmetic-first monetization that does not sell competitive power. The 8-player minimum creates a queue-friction design risk; no AI fill or player-count change is approved.

Current Creator Hub routing guidance supports TeleportAsync + ReservedServerId, durable DataStore records for long-lived state, ProcessReceipt as developer-product grant authority, and streaming-aware client design. The current MatchBackend direction is aligned with the routing guidance.

## 5. Highest-priority design sequence

- Resolve owner-only lobby/transfer and retention decisions.
- Finalize inventory atomic transactions and persistent economy ownership.
- Reconcile MatchBackend, MatchRecordRepository, MatchArrivalService and ReturnToHub.
- Design complete MatchPlace composition and event subscription order.
- Author both map manifests/objective graphs, threat kits, resource/shelter/recipe catalogs and trusted interaction adapters.
- Complete client UI/input/HUD/accessibility/audio/animation architecture.
- Approve monetization catalog, product IDs, price policy, receipt recovery and support procedures.
- Author source only against stable, approved contracts. Keep code authoring separate from runtime execution and testing.

## 6. Future ideas to preserve

- A queue-time briefing/training space that does not alter eligibility.
- Role-specific onboarding cards.
- Distinct visual/audio telegraph signatures and counterplay for each threat ability.
- Privacy-safe creator highlights for clutch saves and escapes.
- A per-player match incident timeline.
- Versioned map manifests linking objectives, resources, shelters, recipes, audio, lighting and accessibility.
- Economy/product kill switches and rollback manifests.
- First-session telemetry for time-to-role-understanding and time-to-first-objective-action.
- Persistent personal homes as a separate, later system from match shelters.
- An asset registry with verified IDs and ownership metadata.

## 7. Research sources

- https://create.roblox.com/docs/discovery
- https://create.roblox.com/docs/discovery-faq
- https://about.roblox.com/en-nz/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox
- https://about.roblox.com/newsroom/2026/12/the-2026-roblox-replay-what-players-searched-wore-and-watched-and-what-comes-next
- https://create.roblox.com/docs/projects/teleport
- https://create.roblox.com/docs/projects/teleport-private-servers
- https://create.roblox.com/docs/cloud-services/data-stores
- https://create.roblox.com/docs/reference/engine/classes/MarketplaceService
- https://create.roblox.com/docs/production/analytics
- https://create.roblox.com/docs/workspace/streaming

## 8. Work performed

Both repositories were inspected. This handoff and the companion game-repository research note record the current code inventory, integration blockers, platform evidence, design sequence and future ideas. No Lua source module was modified because the explicit no-implementation boundary remains in force and the missing systems depend on unresolved owner decisions. No tests or runtime actions were performed.


---

## 9. Latest MatchPlace lifecycle review — 2026-12-26

The historical external source head captured by this handoff is `2cd70cd2c68debe2332c4e600618c37ca0ffa973`; use the vault's current source files and import manifest for current authority. See [[MatchPlace Composition and Lifecycle Design]] for the complete dependency graph, event order and reward ownership analysis.

New P0 source-level conflict: PlayerProfileSessionService releases a departing player's profile from PlayerRemoving, while MatchRuntimeService also routes PlayerRemoving into MatchService. MatchService may resolve a match and RewardService grants the full roster; PlayerDataService:_updateOwnedSession rejects a user whose session was released. The owner must approve durable departed-player grant recovery before implementation.

A second ownership mismatch remains: MatchRecordRepository contract says it owns durable match records, while source MatchBackend currently owns the DataStore/key/update implementation. Exactly one canonical owner must be established.

MapLoader's required folders and ObjectiveService's objective attributes/cycle validation are now recorded as the runtime target schema for future versioned map manifests. No map assets are currently present.

No source modules were changed. No tests, Studio execution, playtests, publishing or deployment occurred.


---

## Latest handoff addendum — 2026-12-26

Current heads: vault `559aa5695d1552f090550990693df0684f912731`; game source `dd271be9c7de115bcbe3b589541a00ece764b47d`.

The current source review identified three additional lifecycle gaps: (1) pre-start roster departure can strand MatchRuntimeService while waiting for profile readiness; (2) MatchService currently calls RewardService with a mutable snapshot rather than a finalized immutable result; (3) PlayerDataService duplicate reward transaction handling does not compare the original payload fingerprint. Per-user concurrent profile writes also lack an explicit serialized queue.

The proposed durable reward outbox design is in [[Disconnected Reward Outbox and Profile Reconciliation Design]]. PlayerDataService remains the sole profile writer; a separate outbox stores obligations for departed players; the dispatcher applies under the valid profile lease and acknowledges only after the profile delta and idempotency tombstone are durable. No cross-key atomicity is assumed.

See source Research/51 for full current platform evidence, competitor snapshot and P0/P1 queue. No Lua source was modified; no implementation, tests, playtests, Studio/runtime execution, publishing or deployment occurred.


## Current vault source inventory clarification — 26 December 2026

The historical 21-file runtime snapshot described above is not the total current source-folder inventory. The current canonical Obsidian Source Code folder contains **57 Lua/Luau files**: the 21 runtime modules (19 services plus two bootstraps) and 36 separate prototype modules. The 36 prototypes are catalogued but not runtime-integrated. Three JSON files and nine supporting Markdown records are also present.

All 57 code files and 3 JSON files match their recorded original-import and current canonical blob hashes. See [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]] and [[Games/Project 001 - Ruined Season/Source Code/Import Manifest]] for the current file inventory and integrity evidence. This clarification does not change the historical source head or claim runtime readiness.

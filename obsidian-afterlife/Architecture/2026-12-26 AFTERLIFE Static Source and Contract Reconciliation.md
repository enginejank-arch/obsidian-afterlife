# AFTERLIFE — Static Source and Contract Reconciliation

**Review date:** 2026-12-26  
**Vault:** `enginejank-arch/obsidian-afterlife`, branch `main`  
**Source:** `enginejank-arch/Afterlife`, branch `main`  
**Source baseline at time of review:** `d8a0e177bc54890bbeb5e92f9f7dc16f40626100`  
**Status:** Historical read-only static review and design reconciliation; not the current source checkpoint. Use [[Architecture/2026-12-26 AFTERLIFE Cross-Repository Source of Truth Register]] for current source evidence and [[Architecture/AFTERLIFE Architecture Canonical Authority and Conflict Register]] for current proposed architecture.  
**Execution boundary:** No tests, playtests, Studio execution, implementation, deployment or production operations.

## 1. Purpose and review method

This pass compared the current source repository tree, README, both server bootstraps and selected service modules against the vault's current API contracts, the Match Gameplay Integration and Readiness Contract, the Inventory/Economy Ownership Reconciliation, the Map Manifest design and the V1 Completion Architecture.

This is source inspection only. It does not establish runtime behavior, correctness under concurrency, published configuration or production readiness.

## 2. Current source inventory

### Present in tracked source

- Waiting-room lobby, voting, remote adapter, transfer coordinator and transfer backend.
- Destination admission and profile-session coordination.
- Role history and role assignment.
- MapLoader, ObjectiveService, MatchService and MatchRuntimeService primitives.
- PlayerDataService, MonetizationService and RewardService primitives.
- Two Rojo mappings and two server bootstraps.

### Not present in tracked source

- `src/client` and `src/shared`.
- InventoryService, ResourceService, ThreatService, ShelterService and CraftingService modules.
- RewardPolicy and DisconnectPolicy modules.
- Trusted world/action adapters.
- Authored Forgotten Valley or Hollow Forest map templates and objective/resource/shelter content.
- Client UI, input, camera, animation, audio and accessibility implementation.
- A dedicated MatchRecordRepository source module or a ReturnToHubCoordinator source module.

The matching vault contracts are design artifacts only. The absence of source modules is not a reason to invent implementations during the current design-only phase.

## 3. Critical integration state

### 3.1 MatchPlace composition root remains incomplete

`src/match/MatchPlaceBootstrap.server.lua` currently constructs MatchBackend, PlayerDataService, MatchArrivalService, PlayerProfileSessionService and MonetizationService. It starts profile sessions, monetization and arrival admission.

It does not construct or start MatchRuntimeService, MatchService, MapLoader, RoleHistoryStore, RoleService, ObjectiveService or RewardService. The existing MatchRuntimeService is only an orchestration primitive and cannot start a match until the complete dependency graph is injected.

The V1 Completion Architecture's event order remains essential:
1. Start profile-session listeners.
2. Construct and start MatchRuntimeService listeners.
3. Start MatchArrivalService last, so roster/profile events cannot be missed.
4. Tear down in reverse dependency order.

No bootstrap code was changed.

### 3.2 Readiness is not yet a complete match-readiness protocol

MatchRuntimeService currently waits for the completed roster and loaded profiles before calling MatchService initialization/start. The wider contract additionally requires a validated map manifest, role assignment, objective graph, inventory/resource/shelter registries, threat system and approved configuration to be ready for the same immutable match-context revision.

The MatchRuntimeService gate must not be treated as proof that those domain systems are ready. The composition root and service readiness acknowledgements remain design work.

### 3.3 Objective progress needs a narrow trusted caller

ObjectiveService exposes a progress mutation that accepts an amount and interaction ID. Its source comments explicitly assign world-interaction validation to trusted server-side adapters. No such adapter exists in the tracked tree.

The future adapter contract must accept narrow action identifiers and derive progress, costs and effects from server-owned versioned definitions. Clients must never supply authoritative progress amounts, inventory results, damage or completion claims. ObjectiveService must not be wired directly to a client remote.

### 3.4 Reward idempotency contract needs source alignment

RewardService currently constructs a transaction identifier from `MatchId:UserId` and delegates to PlayerDataService. The proposed design uses a richer immutable-result identity including reward definition version/category. RewardService also requires an injected RewardPolicy that is not present in the tracked tree.

Before implementation is authorized, reconcile:
- Canonical immutable result ID and schema version.
- Reward definition/policy version and category.
- Stable idempotency key and duplicate outcome behavior.
- Partial participant grant recovery.
- Separation between match reward and purchase receipt ledgers.

Do not invent reward amounts or silently broaden the current source contract.

### 3.5 Durable match-record ownership differs between design and source

The source README and MatchBackend implementation place durable lobby-to-match transfer records in MatchBackend's DataStore-backed store. The vault architecture contracts describe MatchRecordRepository as the sole durable match/transfer/result/return record owner, but no such module exists in source.

This is an explicit source-to-contract ownership mismatch. Decide whether MatchBackend remains the repository implementation behind a public repository interface, or whether a dedicated MatchRecordRepository is introduced later. Do not create two independent stores or allow services to write each other's private records.

### 3.6 Monetization callback scope

Both place bootstraps construct MonetizationService. These are separate server processes, so the rule is one receipt callback owner per running server process, not one global callback across all places. The empty catalog remains intentional.

Roblox documents that ProcessReceipt can run concurrently on two servers for the same purchase and that NotProcessedYet does not have a time-based retry. PurchaseId idempotency, session ownership, durable grant confirmation and an operational recovery/support path must therefore be designed before catalog activation.

## 4. Confirmed product/configuration blockers

- LobbyPlaceId and MatchPlaceId remain zero sentinels.
- AllReady is enforced by configuration while its approval status remains provisional.
- MonetizationCatalog is intentionally empty.
- Map templates and content are absent.
- RewardPolicy and DisconnectPolicy are absent.
- No client/shared implementation exists.
- The match runtime is not composed or integrated.

These are known blockers, not test failures.

## 5. Next design sequence

### P0 — contract and lifecycle coherence
1. Resolve MatchBackend versus MatchRecordRepository ownership and define one public durable-record API.
2. Complete the MatchPlace composition-root dependency and event-order design.
3. Define readiness tuples/context revision and failure recovery for every required match service.
4. Reconcile immutable match result, RewardService idempotency, RewardPolicy and per-player return outcomes.
5. Define the trusted objective/action adapter and dependency-failure semantics.

### P1 — complete content and economy definitions
1. Finalize versioned map manifest schema and both map objective graphs.
2. Author item/resource/buildable/recipe/threat ability catalogs as versioned data designs.
3. Reconcile InventoryService atomic transaction addendum with ResourceService, CraftingService and ShelterService.
4. Map EconomyService mutations to PlayerDataService's durable transaction envelope.
5. Define receipt concurrency and unresolved-purchase recovery.
6. Preserve all owner decisions about partial roster, retention, pricing, product scope and PlaceIds.

### P2 — client and operations design
1. Freeze server/client remote contracts and safe snapshot schemas.
2. Complete client architecture for role reveal, lobby, HUD, interaction, input, camera, audio, animation and accessibility.
3. Define privacy-safe analytics events, incident taxonomy, retention matrix, operator recovery and rollback records.
4. Continue dated competitor/shop/update/creator evidence collection without treating public activity as private retention.

## 6. Future ideas register

These are proposals for later evaluation, not V1 commitments:
- A generated service dependency/readiness matrix from the API contracts.
- A single transaction-sequence diagram for resource collection, crafting, shelter placement, match rewards and purchase receipts.
- A canonical match event ledger linking admission, map readiness, role commit, objective changes, result, reward and per-player return.
- A source-to-contract traceability table with one row per public API and owner.
- A receipt operations console/runbook keyed by PurchaseId, without exposing private player data.
- A map content lint specification that checks IDs, graph references, markers, streaming classifications and localization keys without executing gameplay.
- A launch evidence dossier that distinguishes official platform signals, public competitor proxies and private AFTERLIFE cohort analytics.

## 7. Review outcome

The project has a substantial server-side foundation, but the critical path is still design integration rather than adding more isolated service contracts. The immediate bottlenecks are MatchPlace composition, durable record ownership, reward idempotency, trusted world actions and complete map/content definitions.

No source code was modified. No tests, playtests, Studio execution, deployment or production operations were performed. Human playtesting remains gated until a complete, operational and monetized V1 exists.


---

## 8. Latest continuation findings — 2026-12-26

See [[MatchPlace Composition and Lifecycle Design]] and the game repository's Research/50 for the current MatchPlace dependency graph and lifecycle proposal.

Additional P0 findings from direct source review:
1. MatchPlaceBootstrap currently starts arrival admission without constructing MatchRuntimeService or the MatchService/RoleService/MapLoader/ObjectiveService/RewardService graph.
2. MatchService constructor requires RewardPolicy and DisconnectPolicy; neither source module exists.
3. Profile release and match disconnect handling share PlayerRemoving. RewardService then grants all assigned participants, but PlayerDataService grants require a loaded live session. Departed-player reward recovery must be designed before source integration.
4. MatchRecordRepository contract and MatchBackend source disagree on durable record ownership. Current source MatchBackend owns the transfer DataStore and UpdateAsync mutations.
5. MapLoader expects ServerStorage/AfterlifeMaps/{ForgottenValley|HollowForest} models with SurvivorSpawns, ThreatSpawn, ObjectiveDefinitions, ResourceSpawns and ShelterZones. ObjectiveService reads objective definition attributes and already rejects missing dependencies and cycles. The proposed manifest must compile to this runtime schema.

Official Discovery and Replay sources were refreshed. Long-term per-user return and value signals reinforce the need for first-session role clarity and intentional co-play; horror search interest is a platform-level trend only.

No implementation, tests, Studio execution, playtests or deployment occurred.


## 9. Gameplay transaction ownership follow-up — 2026-12-26

[[Gameplay Transaction Ownership and Idempotency Design]] adds a cross-domain operation model covering node claims, atomic inventory changes, recipe crafting, shelter placement/repair, objective event ingestion and persistent reward/receipt separation. This is a design reconciliation layer; the individual contracts still need exact tuple/state alignment. No source implementation or verification occurred.

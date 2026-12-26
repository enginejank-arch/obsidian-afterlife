# AFTERLIFE — Match Gameplay Integration and Readiness Contract

**Version:** 1.0  
**Status:** Proposed design contract — owner review required; implementation pending  
**Scope:** MatchPlace service ownership, initialization, readiness, phase gates, recovery and cleanup  
**Execution boundary:** Design only. No source modules, Studio execution, tests, playtests or deployment.


> **Supersession note (2026-12-26):** This is an earlier broad integration proposal. For current result/reward/return ownership, use P0-D, P0-E, P0-K and the current API contracts. Any older wording below that assigns reward calculation to RewardService or assigns durable result/reward/return state to MatchService is superseded. Current target: MatchService determines terminal outcome; MatchResultsService finalizes immutable Result and invokes pure versioned RewardPolicy; MatchResultsRepository persists Result, RewardPlan, GrantDeliveryLedger and ReturnLedger; RewardService delivers persisted grant obligations through PlayerDataService; ReturnToHubCoordinator orchestrates return through the durable ledger and transfer backend. This is a design boundary, not an implementation claim.

## 1. Purpose

This contract closes the integration gap between MatchService, MapLoader, RoleService, ObjectiveService and InventoryService. MatchService remains the sole owner of match phases and terminal outcomes. Each domain service owns its own state and exposes documented public APIs. This document does not create a second match state machine.

## 2. Repository evidence

The reviewed main-branch tree contains contracts for MatchService, MatchArrivalService, MatchPlaceBootstrap, MapLoader, RoleService, ObjectiveService, InventoryService and MatchRecordRepository.

The following contracts have since been authored as proposed design artifacts: ResourceService, ThreatService, RewardService, ShelterService, CraftingService, MatchResults/ReturnToHub and EconomyService/ReceiptHandler. PlayerDataService is now also specified. None of these documents proves a source module exists or is operational.

## 3. Single-owner responsibility map

| System | Sole owner | Owns | Must not own |
|---|---|---|---|
| MatchService | MatchService | Match phase, phase gates, win/loss resolution, orchestration | Domain inventory, resource or threat state |
| MatchArrivalService | MatchArrivalService | Destination admission and arrival records | Gameplay phase |
| MapLoader | MapLoader | Map package, manifest, map context, unload | Objectives, roles, resources or threat abilities |
| RoleService | RoleService | Role selection and finalized assignments | Match phase or rewards |
| ObjectiveService | ObjectiveService | Objective graph, progress, completion and escape eligibility | Final match winner |
| InventoryService | InventoryService | Player-owned match inventory and item mutations | World resource spawning or recipes |
| ResourceService (missing) | ResourceService | Resource nodes, spawn lifecycle and collection claims | Inventory internals or victory |
| ShelterService (missing) | ShelterService | Placement, structure state and protection calculations | Resource ownership or match phase |
| CraftingService (missing) | CraftingService | Recipe validation and crafting orchestration | Inventory internals or node spawning |
| ThreatService (missing) | ThreatService | Map-specific threat abilities, cooldowns and effects | Role selection or match winner |
| MatchResultsService (missing) | MatchResultsService | Immutable result finalization and RewardPlan creation | Match phase, profile writes or transport |
| RewardPolicy (missing) | RewardPolicy | Pure, versioned calculation of RewardPlan during MatchResultsService finalization | Profile writes, mutable match snapshots or delivery state |
| MatchResultsRepository (missing) | MatchResultsRepository | Durable Result, RewardPlan, GrantDeliveryLedger and ReturnLedger per MatchId | Live gameplay state or player profile |
| RewardService (missing) | RewardService | Delivery of persisted GrantDeliveryLedger obligations through PlayerDataService under a valid profile lease | Reward calculation, purchase receipt handling |
| ReturnToHubCoordinator (missing) | ReturnToHubCoordinator | Return orchestration through ReturnLedger and ReturnTransferBackend | Durable ledger ownership or transport implementation |
| MatchRecordRepository | MatchRecordRepository | Durable initial Lobby-to-Match transfer records and recovery, accessed only through MatchBackend | Results/reward/return aggregate, live combat or transient objective state |

## 4. Dependency direction

Use constructor injection and one-way dependencies. Avoid circular require relationships.

1. MatchPlaceBootstrap constructs shared infrastructure and domain services in dependency order.
2. MatchArrivalService validates each player through the MatchBackend facade, which reads/writes MatchRecordRepository.
3. MapLoader supplies the validated map context.
4. RoleService finalizes roles from the admitted roster and selected map.
5. InventoryService creates match inventories for admitted participants.
6. ResourceService, ShelterService, CraftingService, ObjectiveService and ThreatService receive the same validated match context and only their required dependencies.
7. MatchService orchestrates readiness and lifecycle through public APIs.
8. MatchResultsService finalizes the immutable Result and invokes RewardPolicy to calculate the versioned RewardPlan; MatchResultsRepository persists the result aggregate and participant GrantDeliveryLedger obligations; RewardService delivers those persisted obligations through PlayerDataService.
9. Return-to-hub coordination runs only after result/reward state is durably recorded or explicitly marked recoverable.

Domain services must never mutate another service's private tables.

## 5. Immutable match context

After admission is finalized, MatchService establishes one server-only logical context containing MatchId, TransferId, MapId, MapVersion, MatchConfigVersion, RosterRevision, admitted UserIds, finalized role reference, server start timestamp and CorrelationId.

The context must not contain StartToken, purchase secrets, reserved-server credentials or client-controlled authority claims. It is immutable after initialization. Roster changes require explicit lifecycle events and revised snapshots.

## 6. Readiness protocol

A successful map clone does not prove match readiness. Every required subsystem must acknowledge initialization for the same MatchId and context revision.

Each required service must conceptually expose:
- Initialize(matchContext, mapContext): idempotently initialize its domain state.
- GetReadiness(matchId): return Ready, Pending or Failed, a stable reason code and acknowledged context revision.
- DestroyMatch(matchId, reason): idempotently release match-owned state.
- Destroy(): release service-wide connections and resources.

Exact Lua signatures and tuple shapes must be finalized in each service contract before implementation.

Readiness invariants:
- Ready is valid only for the current MatchId and context revision.
- A stale acknowledgement cannot satisfy a newer initialization.
- Pending never permits a phase transition.
- Failed blocks progression and enters abort/recovery.
- Required services cannot be silently downgraded to optional.
- Client acknowledgements never count as server readiness.
- Snapshots expose stable reason codes, not internal exceptions or mutable tables.

Required before Preparation:
- Destination admission and roster finalization.
- Match size within approved bounds.
- Exactly one map-appropriate threat and remaining survivors.
- MapLoader manifest and required markers validated.
- Threat service initialized for the selected archetype.
- Objective graph validated and initialized.
- Inventory initialized for every admitted player.
- Resource registry initialized.
- Shelter/build registry initialized where required by the map.
- Match clock and phase configuration validated.
- Safe server-derived role/objective briefing data available.

Optional systems must be explicitly marked optional in the map manifest. No fallback may bypass a failed required dependency.

## 7. Match lifecycle gates

MatchService remains the only state-machine owner.

### Lobby / Admission
MatchArrivalService confirms arrivals through MatchBackend; MatchBackend derives transfer and roster state from MatchRecordRepository. No active gameplay before admission finalization.

### LoadingMap
MapLoader loads the exact approved MapId and MapVersion. Validate required assets, spawn markers, objectives, resource regions, shelter regions, hazards and extraction markers. Never silently substitute another map.

### Preparation
All required services acknowledge readiness for the same context revision. Roles and briefings are server-owned. Preparation timer is authoritative. Threat abilities cannot bypass preparation rules.

### Active
Survivor actions pass server validation. Threat actions pass ThreatService validation. Objective, resource, inventory, shelter and crafting mutations are authoritative and retry-safe. MatchService evaluates transitions from domain results, not client claims.

### Escalation
MatchService activates the configured escalation schedule. Threat and map hazard systems receive server-owned phase changes. Difficulty modifiers are versioned. Escalation cannot rewrite completed objectives or rewards.

### FinalObjective
MatchService opens the final objective gate only after prerequisites. ObjectiveService validates escape conditions. ThreatService enforces archetype constraints. Escape registration is per-player and idempotent.

### Results
MatchService determines the authoritative terminal outcome. MatchResultsService freezes the canonical immutable Result; RewardPolicy calculates the versioned RewardPlan; MatchResultsRepository persists the aggregate and participant grant obligations. RewardService only delivers persisted grant obligations through PlayerDataService. Duplicate processing cannot duplicate grants.

### Returning
Result and reward state are durably recorded or marked recoverable. Bootstrap coordinates return routing. MapLoader and domain services clean only resources owned by this MatchId. Failed return teleports are recoverable per player and cannot rewrite the result.

## 8. Domain operation invariants

**Resource collection**
- ResourceService owns node availability and collection claims; InventoryService owns item quantity/capacity.
- Concurrent or repeated requests cannot consume one node twice.
- Define a recoverable boundary between node claim and inventory grant. A definitive inventory failure must not permanently destroy the node.
- Range, line-of-sight and cooldown checks are server-derived.

**Crafting and shelter**
- CraftingService validates recipe version, items, eligibility, proximity and phase.
- InventoryService owns ingredient removal and output grant.
- ShelterService owns placement, structure health and protection.
- Placement is validated against map-owned build regions and collision rules.
- Resource consumption and placement need atomic or compensating semantics; definitive failure cannot lose materials.

**Threat actions**
- ThreatService verifies finalized threat role, match, archetype, ability, cooldown, target and phase.
- Client requests never supply authoritative damage, cooldown completion, hit confirmation or objective failure.
- Archetypes share lifecycle interfaces but keep distinct ability definitions.

**Objectives and escape**
- ObjectiveService owns objective progress and completion.
- Required-item checks query InventoryService through its public API.
- Resource, shelter and threat events request progress through validated server APIs.
- MatchService alone resolves the winner.
- Escape cannot be inferred from client teleport or UI state.

## 9. Failure and recovery

Every service operation classifies outcomes as Succeeded, Rejected, Pending, Failed or AlreadyApplied. Pending is not Rejected. A timeout after a possibly committed operation requires reconciliation by its idempotency key.

Match abort must freeze gameplay mutations, preserve incident context, resolve or mark pending durable operations, issue idempotent cleanup to initialized services, unload only the owned map, preserve transfer/reward records and return eligible players through the approved recovery route.

No timeout, reduced-roster threshold or retention period is selected here; those remain owner decisions.

## 10. Map manifest additions

Each versioned map manifest declares MapId, MapVersion, required/optional service sets, required asset and marker identifiers, objective graph version, resource node definitions and respawn policy, shelter regions, threat archetype and ability configuration, escalation schedule, final objective/escape conditions, audio/lighting profiles, mobile performance budgets and localization keys.

Unknown service identifiers, unsupported schemas, missing required assets or invalid dependency references fail closed.

## 11. Future verification requirements — not authorized now

When later authorized: stale readiness acknowledgements; partial initialization and cleanup; duplicate initialization/destruction; duplicate resource collection; inventory failure after node claim; crafting transaction failure; shelter placement races; threat ability replay/cooldown bypass; objective dependency cycles; player departure in every phase; shutdown during rewards; duplicate reward delivery; partial return teleport; cross-match map isolation.

No verification was performed.

## 12. Future ideas register

Proposals, not approved requirements:
- Match event journal with stable sequence numbers for support/replay.
- Per-map tuning profiles versioned independently from assets.
- Threat ability telegraph language shared across audio, VFX and HUD.
- Survivor specializations that improve team utility without paid power.
- Objective graph authoring tool with dependency validation.
- Match incident timeline for support and automated recovery.
- Resource/shelter economy simulation before numeric balancing.
- Spectator-safe summaries that omit hidden survivor positions.
- Accessibility presets for motion intensity, directional audio, contrast and subtitles.

## 13. Status

- [x] Existing contract inventory reviewed.
- [x] Ownership and dependency direction documented.
- [x] Shared match context specified.
- [x] Readiness protocol and phase gates specified.
- [x] Domain operation invariants and recovery boundaries specified.
- [ ] ResourceService, ThreatService, RewardService, ShelterService and CraftingService contracts authored.
- [ ] Match result and return-to-hub contract authored.
- [ ] Map manifests and objective graphs authored.
- [ ] Owner decisions resolved.
- [ ] Implementation and verification authorized.
- [ ] Production approval.

AFTERLIFE — One match state machine. Explicit service ownership. No hidden readiness assumptions.


---

## 14. Continuation update — new domain contracts and platform research (2026-12-26)

New proposed contracts now present in the repository:
- [[ShelterService - API Contract]] — placement reservation, structure lifecycle, damage, repair, protection snapshots and match cleanup.
- [[CraftingService - API Contract]] — versioned recipe definitions, operation states, inventory atomicity and recovery.
- [[PlayerDataService - API Contract]] — profile schema, single-session ownership, stale-session fencing, profile transactions, migration and shutdown.
- [[MatchResults and ReturnToHub - API Contract]] — immutable result envelope, reward ordering and per-player partial-return reconciliation.

Research synthesis added:
- [[2026-12-26 AFTERLIFE Platform Product and Systems Research]] records official Roblox platform evidence and AFTERLIFE design implications for discovery, horror category interest, server authority, persistent player data, reserved-server routing, developer products, analytics and instance streaming.

### Integration gaps exposed by authoring

1. **Inventory atomic transaction API:** InventoryService currently exposes AddItem/RemoveItem-style operations. Crafting and shelter placement need a single idempotent multi-input/multi-output transaction or an explicitly designed compensation protocol. Sequential remove-then-add calls are not an acceptable atomicity guarantee.
2. **Profile owner integration:** PlayerDataService, EconomyService, ReceiptHandler, RewardService, RoleService and Bootstrap need one consistent profile readiness, transaction, session release and receipt callback lifecycle.
3. **Durable result/return records:** MatchResults/ReturnToHub use the separate MatchResultsRepository aggregate for immutable Result, RewardPlan, GrantDeliveryLedger and ReturnLedger. MatchRecordRepository remains limited to initial Lobby-to-Match transfer; no helper service may write either repository's private records directly.
4. **Map content manifests:** Both maps still need exact versioned objective graphs, resource node definitions, shelter regions, recipes, threat ability catalogs, required assets, streaming classifications, audio/lighting profiles and mobile budgets.
5. **Owner decisions:** partial initial arrival, partial return, private party continuity, closed lobby retention, notification shutdown, durable record retention, PlaceIds and V1 catalog/pricing remain open.

### Updated next design sequence

P0:
- Reconcile LobbyService/MatchBackend/MatchRecordRepository identity and transfer recovery tuple semantics.
- Reconcile MatchResults/ReturnToHub with MatchResultsRepository, ReturnTransferBackend, ReturnArrivalService and LobbyService.
- Define owner decision brief for partial roster and return policies; do not decide on the owner's behalf.
- Add InventoryService atomic transaction contract and reconcile it with CraftingService/ShelterService.
- Reconcile PlayerDataService with Bootstrap, EconomyService, ReceiptHandler and RewardService.

P1:
- Author exact map manifests and objective graphs for Forgotten Valley and Hollow Forest.
- Author resource node, shelter/buildable, recipe, threat ability and item catalogs.
- Define analytics event dictionary, operational incident taxonomy and privacy/retention matrix.

P2:
- Complete mobile-first UI/HUD, onboarding, accessibility, art/animation/audio state libraries and creator-safe post-match summary design.
- Continue dated Top 50 shop/update/creator audit with exact URLs, dates and evidence confidence.

**No source code was authored. No tests, playtests, Studio execution or deployment were performed.**


---

## 15. Integration continuation — atomic inventory, map manifests and profile ownership (2026-12-26)

New supporting design artifacts:
- [[InventoryService Atomic Transactions - Contract Addendum]] defines the all-or-nothing multi-item operation required by ResourceService, CraftingService and ShelterService. The main InventoryService contract remains to be reconciled to this addendum.
- [[Map Manifest and Objective Graph Design]] proposes versioned map manifests, distinct objective chains, shared Blackout/day-night configuration and streaming/mobile content classifications.
- [[Design Reconciliation and Owner Decisions]] identifies older GDD conflicts and owner-only decisions.

Important new boundary:
- ShelterService covers temporary match shelters only. The GDD separately calls for persistent personal homes. If personal homes remain in V1, a separate HousingService design is required for plot ownership, saved layouts, asset allowlists, permissions, migration and optional decoration purchases. Do not mix permanent housing state into match-local ShelterService.

Updated dependency work:
1. Reconcile InventoryService public API to the atomic transaction addendum and align ResourceService, CraftingService and ShelterService operation IDs.
2. Reconcile PlayerDataService, EconomyService, ReceiptHandler, RewardService and RoleService with both place bootstraps.
3. Reconcile MatchResults/ReturnToHub with MatchResultsRepository, ReturnTransferBackend, ReturnArrivalService and LobbyService.
4. Author exact map asset/marker manifests and versioned objective graphs.
5. Decide whether persistent personal housing and AI threat fallback are V1 requirements or later scope.

No implementation, tests, playtests, Studio execution or deployment were performed.

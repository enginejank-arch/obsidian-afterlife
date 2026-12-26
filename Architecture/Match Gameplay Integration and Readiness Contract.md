# AFTERLIFE — Match Gameplay Integration and Readiness Contract

**Version:** 1.0  
**Status:** Proposed design contract — owner review required; implementation pending  
**Scope:** MatchPlace service ownership, initialization, readiness, phase gates, recovery and cleanup  
**Execution boundary:** Design only. No source modules, Studio execution, tests, playtests or deployment.

## 1. Purpose

This contract closes the integration gap between MatchService, MapLoader, RoleService, ObjectiveService and InventoryService. MatchService remains the sole owner of match phases and terminal outcomes. Each domain service owns its own state and exposes documented public APIs. This document does not create a second match state machine.

## 2. Repository evidence

The reviewed main-branch tree contains contracts for MatchService, MatchArrivalService, MatchPlaceBootstrap, MapLoader, RoleService, ObjectiveService, InventoryService and MatchRecordRepository.

The following required contracts were absent from that tree and remain missing artifacts: ResourceService, ThreatService, RewardService, ShelterService, CraftingService, MatchResults/return-to-hub integration, EconomyService and ReceiptHandler. References to these names elsewhere do not prove that their contracts or modules exist.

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
| RewardService (missing) | RewardService | Match reward calculation and idempotent grant requests | Purchase receipt handling |
| MatchRecordRepository | MatchRecordRepository | Durable match/transfer records and recovery | Live combat or transient objective state |

## 4. Dependency direction

Use constructor injection and one-way dependencies. Avoid circular require relationships.

1. MatchPlaceBootstrap constructs shared infrastructure and domain services in dependency order.
2. MatchArrivalService validates each player against MatchRecordRepository before gameplay admission.
3. MapLoader supplies the validated map context.
4. RoleService finalizes roles from the admitted roster and selected map.
5. InventoryService creates match inventories for admitted participants.
6. ResourceService, ShelterService, CraftingService, ObjectiveService and ThreatService receive the same validated match context and only their required dependencies.
7. MatchService orchestrates readiness and lifecycle through public APIs.
8. RewardService receives the immutable result from MatchService and requests durable, idempotent grants through the player progression boundary.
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
MatchArrivalService confirms arrivals; MatchRecordRepository confirms transfer and roster state. No active gameplay before admission finalization.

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
MatchService freezes one terminal result containing MatchId, MapId, result reason, winning side, participation, escape outcomes, finalized roles and objective summary. RewardService calculates grants from this immutable result. Duplicate processing cannot duplicate grants.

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

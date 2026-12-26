# AFTERLIFE — Shared Survivor Systems and Map-Specific Threat Capability Architecture

Date: 2026-12-26  
Review mode: GitHub-only design synthesis  
Game source: `enginejank-arch/Afterlife`, `main` at `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`  
Reference: game README blob `e78af69e82a8ab760246ffa5a4b4bc7d7cc80345`; DisconnectPolicy contract blob `0952c3f32442b365d2119eb78448d3ffd8c4cff7`  
Status: Proposed system architecture; no source implementation, balance approval, or runtime evidence.

## 1. Purpose and scope boundary

The current game repository describes a multiplayer foundation and identifies inventory, resources, crafting, shelters, day/night, map-specific threat gameplay, progression, and return-to-lobby as missing V1 work. MatchPlace still does not compose the gameplay runtime. This document defines the shared domain boundaries and their dependencies so those systems do not become disconnected scripts or leak match state into persistent profiles.

The design separates:
- shared Survivor systems that should behave consistently across both maps;
- map-specific Threat capabilities and environment rules;
- match-scoped state from durable player progression;
- trusted server actions from client intent and presentation.

This is a design artifact only. No module, UI, map asset, ability, recipe, item, damage value, or balance setting is being implemented or approved here.

## 2. Product architecture principles

1. **One shared survivor grammar:** inventory, resource pickup, crafting, shelter use, injury, rescue, and objective interaction should be learnable across both maps.
2. **Map-specific danger:** Forgotten Valley's Disaster Controller and Hollow Forest's Warden should create different pressure patterns, not merely different skins over the same ability list.
3. **Server-owned outcomes:** resource quantities, inventory contents, crafting results, shelter integrity, health, objective progress, and role abilities are authoritative server state.
4. **Match-scoped economy:** carried resources, crafted tools, shelter materials, and temporary effects are ephemeral match state. They must not be written into the persistent currency/profile ledger.
5. **Explicit transaction boundaries:** every resource spend/grant and craft operation is idempotent and atomic from the player's perspective.
6. **No hidden power monetization:** persistent cosmetics/identity may carry forward; paid items must not grant combat, escape, shelter, resource, or objective advantage.
7. **Bounded content:** item catalogs, recipes, nodes, structures, effects, and per-player state require explicit caps and schemas before implementation.
8. **No module implies readiness:** a source-authored system is not integrated until MatchPlace constructs it and owns its lifecycle.

## 3. Proposed domain boundaries

These are conceptual responsibilities. They may become separate modules or remain cohesive parts of fewer services after design review; no service split is mandated merely to create more files.

| Domain | Owns | Must not own |
|---|---|---|
| MatchContext / Roster | MatchId, map/content version, phase, roster generation, role assignment snapshot | Persistent profile data |
| PlayerCondition | Match health, injury/incapacitation, rescue/elimination state | Currency, permanent progression |
| Inventory | Match item counts, slots/weight, equipped match tools, version | Robux products, persistent currency |
| ResourceNodes | Map node stock, availability, depletion/refresh, claim identity | Player profile save |
| Crafting | Versioned recipes, input reservation, output grant, cancellation | Arbitrary client-authored recipes |
| Shelter | Zone state, construction placement, integrity, repairs, protection | Objective authority unless explicit completion event |
| Environment | Server match clock, day/night, weather/Blackout phase, map hazard schedule | Client clock |
| ThreatController | Map-specific Threat ability state, cooldowns, targeting, hazard/monster effects | Survivor inventory authority |
| Objective adapters | Trusted bridge from world interaction to ObjectiveService | Direct client progress authority |
| Reward settlement | Frozen outcome and per-user grants | Live match inventory mutation after terminal outcome |

A cohesive implementation may combine domains, but ownership boundaries and APIs must remain explicit.

## 4. Match lifecycle dependency graph

Proposed composition order, after owner policies and contracts are approved:

1. Verify MatchPlace identity, durable transfer record, reserved-server identity, and complete roster.
2. Load/hold profile sessions and capture exact Player instances/session generations.
3. Create immutable MatchContext: MatchId, MapId, ContentVersion, roster generation, map ruleset, and start timestamp.
4. Load and validate the server-owned map package and spawn allocation.
5. Initialize RoleHistoryStore/RoleService and commit role assignment.
6. Initialize PlayerCondition, Inventory, ResourceNodes, Crafting, Shelter, and Environment from the same MatchContext/content version.
7. Initialize ObjectiveService and register trusted interaction adapters.
8. Initialize the map-specific ThreatController and bind it to Environment, PlayerCondition, and map hazard/world adapters.
9. Bind roster/quorum and objective phase gates.
10. Start MatchService phases only after every required dependency reports an owned initialization result.
11. On terminal outcome, freeze match state and reward manifest before cleanup.
12. Settle rewards through durable per-user reconciliation; then tear down ephemeral match systems and release profile sessions under exact lease fencing.

Any required initialization failure must fail the whole match before players enter active gameplay. Partial initialization must unwind in reverse dependency order without discarding durable settlement/recovery evidence.

## 5. Shared Survivor domain contracts

### 5.1 PlayerCondition

Proposed state model:
- Active;
- Injured (optional severity bands only if approved);
- Incapacitated;
- BeingRescued;
- Rescued;
- Eliminated;
- Disconnected / RejoinEligible (policy-bound).

Transitions are server-authoritative and monotonic within a match generation. A stale Player instance or old roster generation cannot change the current participant state. Health and condition are not directly writable from client requests.

The contract must decide:
- whether health is numeric or discrete;
- damage-source categories and mitigation;
- whether incapacitation is available on both maps;
- rescue duration/interruption rules;
- whether rescued players can re-enter objectives;
- bleed-out or terminal elimination policy;
- disconnect treatment during each state;
- how Threat victory and Survivor escape interact with condition states.

No health values, damage rates, revive times, or defeat thresholds are approved.

### 5.2 Inventory

Inventory is match-scoped and server-owned. It requires:
- versioned item definitions with stable ItemId, stackability, maximum stack, category, role restrictions, and use contract;
- explicit per-player capacity (slot, weight, or hybrid) chosen by design;
- authoritative add/remove/equip/use methods;
- immutable item definition revision pinned to MatchContext;
- bounded item counts and safe handling of unknown item IDs;
- transaction identity for grants/spends and exact duplicate disposition;
- no direct remote write of quantity, slot, or equipped state.

Persistent cosmetics may affect appearance only. Persistent profile unlocks may unlock non-power identity choices if approved, but must not seed match resources or bypass map progression.

### 5.3 ResourceNodes

Every node is registered by MapId + ContentVersion + ResourceNodeId. It declares ResourceTypeId, stock/capacity, eligible roles, phase gate, interaction adapter, and refresh/consumption policy.

A collection action is one logical transaction:
1. validate current player/match/roster generation;
2. validate node identity and server-observed range/line-of-sight rules;
3. validate role, phase, tool, cooldown, node availability, and inventory capacity;
4. reserve the node/action under a unique server transaction identity;
5. atomically debit node stock and grant the inventory resource, or record a recoverable pending transaction;
6. return the stable prior result on duplicate retry.

Do not decrement a node and grant inventory in unrelated untracked writes. A resource transaction must not be duplicated by client retries or reconnects.

### 5.4 Crafting

Recipes are server-owned and versioned. Each recipe declares:
- RecipeId and revision;
- exact input ItemIds and quantities;
- output ItemIds and quantities;
- permitted phase, role, and crafting station/zone;
- duration/interruption policy if applicable;
- capacity requirements;
- cancellation and refund disposition.

Crafting validates and reserves inputs before producing outputs. A completed craft is idempotent by transaction identity; duplicate requests return the same disposition. If an operation is interrupted, the contract defines whether reserved inputs are restored, consumed, or moved to a pending-reconciliation state. No client-supplied recipe payload or output quantity is trusted.

### 5.5 Shelter

Shelter is a match-scoped structure/zone system, not merely a folder of markers. It needs:
- stable ShelterZoneId and server-authored bounds;
- permitted construction classes and snap/placement rules;
- material cost and inventory reservation;
- per-zone and per-player structure/part budgets;
- integrity/damage/repair state;
- protection rules by map threat source;
- access/occupancy rules;
- destruction and obstruction behavior;
- interaction with objectives, escape routes, and spawn safety.

Placement validation is server-side: active match generation, bounds, overlap, collision, allowed surface/slope, ownership/contribution policy, budget, cost, and target integrity. A client preview is cosmetic only. Structure creation and material debit must be one idempotent logical transaction.

The shelter design must avoid creating an unbounded physics/replication burden. Exact part counts and performance budgets require later platform-specific design approval; they are not guessed here.

## 6. Environment and map-specific Threat contracts

### Shared Environment domain

Environment owns the authoritative match clock and scheduled phase transitions. Clients render the current phase but never decide it. It provides stable phase snapshots and transition events to ObjectiveService, ThreatController, Shelter, and UI.

The product must decide whether day/night exists on both maps, whether Blackout is a phase or hazard overlay, whether time pauses during disconnect grace, and how scheduled hazards interact with objective windows. Those decisions remain unresolved.

### Forgotten Valley — Disaster Controller

The Threat capability should operate through server-owned hazard controllers, not client-authoritative physics. The role's identity is environmental pressure: forecastable hazard escalation, route/shelter tradeoffs, resource disruption, and objective interference.

Required design interfaces:
- hazard schedule and phase gates;
- affected region/volume and safe-region rules;
- warning/telegraph contract with readable time to respond;
- server-authoritative damage/force application;
- shelter interaction and integrity modifiers;
- objective interruption/failure hooks;
- bounded hazard count and update cadence;
- anti-grief constraints and disconnect fallback.

No named disaster abilities, damage, cooldown, or map-specific event values are approved by this document.

### Hollow Forest — Warden

The Threat capability is a player-controlled physical adversary. It requires:
- server-authoritative ability activation and cooldown;
- movement/physics ownership policy;
- target eligibility and server-side hit validation;
- range/line-of-sight and obstruction rules;
- anti-teleport/speed/position sanity boundaries;
- animation/VFX/audio feedback separated from authority;
- interaction with shelter access, rescue, and objective interruption;
- bounded active effects and cleanup on phase/end.

Client hit claims, target identity, damage amount, cooldown completion, and movement authority are never trusted. Exact movement, damage, and ability values remain unapproved.

### Shared role contract, distinct controllers

Both Threat implementations should expose a narrow lifecycle contract: Initialize(MatchContext), StartPhase(phase), HandlePlayerAction(player, action intent), GetOutcomeInputs(), Stop(), Destroy(). This is a proposed interface, not existing source API. Map-specific logic remains behind separate controllers so one map's balance or failure rules cannot accidentally alter the other.

## 7. Objective integration rules

ObjectiveService remains the server-owned objective graph and progress ledger. It does not become a generic inventory or world-physics service.

Trusted adapters may ask domain services to perform a validated action, then advance objective progress only after the domain transaction commits. Examples:
- collect a required resource → ResourceNodes/Inventory transaction succeeds → objective contribution is recorded;
- craft a required item → Crafting transaction succeeds → objective contribution is recorded;
- repair a shelter component → Shelter transaction succeeds → objective contribution is recorded;
- activate escape → all objective and condition gates pass → escape transition commits.

Objective progress must not be awarded before the corresponding domain action succeeds. If the domain action succeeds but the objective update fails, the system needs an idempotent completion event/reconciliation record so the player is not charged twice or forced to repeat a consumed resource action.

## 8. Persistent profile boundary

Persistent profile storage is reserved for approved long-term progression, currency, cosmetics, entitlements, settings, and durable reward/purchase ledgers. Match inventory, node stock, shelter structures, health, objective progress, and temporary ability state are not persistent profile fields by default.

Reward settlement is a separate immutable transaction after outcome commitment. It must not recompute or serialize mutable match inventory during retry. Any future persistent home/base feature is a separate product system with its own schema and anti-dupe rules, not an extension of match shelter state.

## 9. Security, privacy, and abuse boundaries

- Client remotes carry intent, never authoritative results.
- Validate Player instance, MatchId, roster generation, role, phase, target registration, range, line of sight, tool/item state, cooldown, and rate limits on the server.
- Bind all action IDs to match/user/target/content generation; never use a global client ID as the only idempotency key.
- Bound all ledgers and active world entities; define explicit full-capacity behavior.
- Keep private anti-abuse diagnostics server-side and minimize retained personal data.
- Do not expose hidden Threat cooldowns, private player health/session metadata, or server validation details unless gameplay design explicitly makes them public.
- Monetization must not sell power, resource advantage, escape access, shelter protection, or competitive role odds.

## 10. Decisions required before implementation

1. Exact health/incapacitation/rescue/elimination model.
2. Inventory capacity and item taxonomy.
3. Resource types, node stock/refresh, and collection cadence.
4. Recipe catalog and crafting stations.
5. Shelter construction/integrity/protection rules and part budgets.
6. Day/night and Blackout semantics for each map.
7. Disaster Controller hazard family and Warden ability family.
8. Threat disconnect/rejoin policy and survivor disconnect/quorum behavior.
9. Match phase vocabulary and objective progression relationship.
10. V1 progression and reward policy, including what persists.
11. Mobile/controller interaction grammar and accessibility.
12. Moderation and exploit response for player-controlled Threat behavior.

Do not create implementation placeholders or arbitrary tuning values to conceal these unresolved decisions.

## 11. Deferred future ideas

- Shared survivor interaction grammar with map-specific tutorial callouts.
- Match-scoped inventory snapshot and resource transaction ledger.
- Recipe authoring format with explicit input reservation and cancellation semantics.
- Shelter construction budget and integrity state machine.
- PlayerCondition state diagram shared by rescue and outcome systems.
- Environment phase calendar with map-specific hazard adapters.
- Disaster forecast/telegraph language and Warden hit-validation contract.
- Objective-domain transaction reconciliation bridge.
- Match recap vocabulary that describes contribution without exposing private state.
- Persistent identity/cosmetics separated from all gameplay power.

## 12. Status

The README confirms these shared gameplay systems are missing from the tracked codebase and that MatchPlace gameplay composition is incomplete. This architecture is Designed only. No source modules, map assets, UI, item/recipe catalog, or abilities were implemented. No testing, Studio, runtime simulation, human playtesting, publishing, or deployment occurred. V1 remains incomplete, operationally unverified, and not monetized.

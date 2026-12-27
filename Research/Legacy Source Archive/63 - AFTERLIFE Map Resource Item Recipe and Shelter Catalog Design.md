# 63 - AFTERLIFE Map Resource Item Recipe and Shelter Catalog Design

**Date:** 2026-12-26  
**Status:** Candidate V1 content catalogs; numeric balance and final content owner approval pending.  
**Boundary:** Design only. No map assets, Lua source, tests, Studio/runtime execution, publishing or deployment.

## 1. Purpose

Translate the two map concepts and objective graphs into concrete, stable content identifiers that ResourceService, InventoryService, CraftingService and ShelterService can share. This document proposes IDs and dependency relationships, not spawn coordinates, asset IDs, numeric yields or approved costs.

## 2. Shared item catalog candidates

| ItemId | Category | Role |
|---|---|---|
| ITEM_WOOD | Material | Basic construction and repair |
| ITEM_SCRAP | Material | General repair/building |
| ITEM_METAL | Material | Reinforced structures and equipment |
| ITEM_CLOTH | Material | Medical and utility crafting |
| ITEM_FOOD | Supply | Survival/evacuation supply objective |
| ITEM_MEDICAL_SUPPLY | Supply | Rescue/medical actions |
| ITEM_ELECTRICAL_COMPONENT | Material | Power, comms and battery systems |
| ITEM_FUEL_CELL | Supply | Emergency generator/backup power |
| ITEM_REPAIR_KIT | Tool | Repair interaction input |
| ITEM_FIELD_MEDKIT | Consumable | Survivor recovery, subject to health contract |
| ITEM_BACKUP_BATTERY | Utility | Power recovery and emergency lighting |
| ITEM_FLOOD_BARRIER_KIT | BuildableKit | Forgotten Valley flood defense |
| ITEM_SIGNAL_BEACON_KIT | BuildableKit | Route marking and evacuation support |
| ITEM_NOISE_DECOY | Utility | Hollow Forest Warden counterplay |
| ITEM_NOISE_DAMPENER_KIT | BuildableKit | Hollow Forest shelter trade-off |
| ITEM_FACILITY_COMPONENT | Material | Hollow Forest facility restoration |
| ITEM_RESEARCH_SAMPLE | Optional collectible | Hollow Forest optional research objective |

Definitions must include version, stack limit, weight, tags, use policy, map allowlist, icon/localization keys and metadata schema. Exact values remain unapproved. Persistent profile ownership and match-local inventory remain separate.

## 3. Resource node catalog candidates

### Shared node families
- `NODE_WOOD_PILE` → ITEM_WOOD
- `NODE_SCRAP_CACHE` → ITEM_SCRAP
- `NODE_METAL_RACK` → ITEM_METAL
- `NODE_CLOTH_BUNDLE` → ITEM_CLOTH
- `NODE_MEDICAL_CRATE` → ITEM_MEDICAL_SUPPLY
- `NODE_FOOD_STASH` → ITEM_FOOD
- `NODE_ELECTRICAL_CACHE` → ITEM_ELECTRICAL_COMPONENT

### Forgotten Valley map regions
- `FV_RESIDENTIAL_DISTRICT`: low-risk wood/cloth/food and basic salvage.
- `FV_CIVIC_EMERGENCY_DISTRICT`: medical supplies, food and communications salvage.
- `FV_UTILITY_DISTRICT`: electrical components, metal and repair materials; hazard exposure is higher.
- `FV_FLOOD_CORRIDOR`: scattered salvage and flood-defense materials; access changes under disaster pressure.
- `FV_MOUNTAIN_EVAC_ROUTE`: limited route-clearance supplies; avoid a single mandatory spawn.
- `FV_UNDERGROUND_SHELTER`: regroup location, not invulnerable; limited repair/lighting materials.

Map-specific node candidates:
- `FV_GENERATOR_FUEL_CACHE` → ITEM_FUEL_CELL
- `FV_COMMS_PARTS_CACHE` → ITEM_ELECTRICAL_COMPONENT + ITEM_SCRAP
- `FV_FLOOD_TIMBER_STACK` → ITEM_WOOD
- `FV_EVAC_SUPPLY_CRATE` → ITEM_FOOD + ITEM_MEDICAL_SUPPLY

### Hollow Forest map regions
- `HF_FOREST_EDGE`: basic wood, cloth and food.
- `HF_DEEP_WOODLAND`: higher-risk salvage, metal and optional research.
- `HF_RESEARCH_FACILITY`: facility components, electrical parts and medical supplies.
- `HF_UNDERGROUND_FACILITY`: high-risk facility components and research samples.
- `HF_SHELTER_CLEARINGS`: limited construction materials and noise-counterplay utilities.
- `HF_EXTRACTION_ROUTE`: sparse route-preparation supplies.

Map-specific node candidates:
- `HF_FACILITY_COMPONENT_CACHE` → ITEM_FACILITY_COMPONENT
- `HF_RESEARCH_SAMPLE_LOCKER` → ITEM_RESEARCH_SAMPLE
- `HF_BATTERY_RACK` → ITEM_ELECTRICAL_COMPONENT + ITEM_BACKUP_BATTERY
- `HF_DECOY_MATERIAL_STASH` → ITEM_SCRAP + ITEM_CLOTH

Every NodeInstanceId is unique within MatchId + MapVersion. Respawn increments CollectionGeneration. Numeric node count, yield, respawn and risk values are balance data, not fabricated here.

## 4. Recipe catalog candidates

| RecipeId | Inputs (conceptual) | Output | Map use |
|---|---|---|---|
| RECIPE_FIELD_MEDKIT | ITEM_CLOTH + ITEM_MEDICAL_SUPPLY | ITEM_FIELD_MEDKIT | Shared |
| RECIPE_REPAIR_KIT | ITEM_SCRAP + ITEM_METAL | ITEM_REPAIR_KIT | Shared |
| RECIPE_BACKUP_BATTERY | ITEM_ELECTRICAL_COMPONENT + ITEM_SCRAP | ITEM_BACKUP_BATTERY | Shared |
| RECIPE_FLOOD_BARRIER_KIT | ITEM_WOOD + ITEM_SCRAP | ITEM_FLOOD_BARRIER_KIT | Forgotten Valley |
| RECIPE_SIGNAL_BEACON_KIT | ITEM_ELECTRICAL_COMPONENT + ITEM_METAL | ITEM_SIGNAL_BEACON_KIT | Forgotten Valley |
| RECIPE_NOISE_DECOY | ITEM_SCRAP + ITEM_CLOTH | ITEM_NOISE_DECOY | Hollow Forest |
| RECIPE_NOISE_DAMPENER_KIT | ITEM_WOOD + ITEM_CLOTH + ITEM_SCRAP | ITEM_NOISE_DAMPENER_KIT | Hollow Forest |
| RECIPE_FACILITY_POWER_PACK | ITEM_FACILITY_COMPONENT + ITEM_ELECTRICAL_COMPONENT | ITEM_BACKUP_BATTERY | Hollow Forest |

All recipe quantities, craft time, station requirements, role/phase gates and team limits remain TBD. V1 default should keep crafting atomic and immediate at the service boundary; any craft animation is presentation after commit. Timed crafting requires explicit inventory reservation design.

## 5. Buildable catalog candidates

### Forgotten Valley
- `BUILDABLE_FLOOD_BARRIER` — redirect/slow localized flood pressure; never make a required route permanently impassable.
- `BUILDABLE_REINFORCED_SHELTER` — bounded cover and regrouping, not invulnerability.
- `BUILDABLE_SIGNAL_BEACON` — improves route readability and evacuation coordination.
- `BUILDABLE_EMERGENCY_LIGHT` — supports navigation during blackout without permanently restoring the entire grid.

### Hollow Forest
- `BUILDABLE_CONCEALED_SHELTER` — temporary concealment with trade-offs; not undetectable or invulnerable.
- `BUILDABLE_NOISE_DAMPENING_SCREEN` — reduces one approved noise source/region cue; no permanent silence.
- `BUILDABLE_DECOY_EMITTER` — creates a bounded misleading noise cue; Warden receives a discoverable tell.
- `BUILDABLE_ROUTE_MARKER` — voice-independent route coordination; cannot reveal hidden Warden state.

All structures require map region allowlists, footprint/clearance, objective/spawn/extraction exclusion, max count, health, repair recipe, effect tags, cleanup ownership and a readable damage state. No numeric protection coefficients or durability values are approved.

## 6. Objective/resource dependency map

Forgotten Valley:
- FV_RESTORE_POWER consumes electrical components and may use fuel/repair kits.
- FV_RESTORE_COMMS uses electrical components and/or a repair kit.
- FV_CLEAR_EVAC_ROUTE uses repair tools and may use flood barriers.
- FV_STAGE_EVACUATION requires food/medical supply delivery and signal beacon activation.
- FV_FINAL_EVAC uses the server-owned extraction interaction.
- Optional FV_RESCUE_SURVIVORS may consume a medkit or rescue tool.
- Optional FV_RESTORE_BEACONS uses signal beacon kits.

Hollow Forest:
- HF_DISCOVER_ACCESS is information/access discovery, not a paid/key-gated step.
- HF_RESTORE_FACILITY uses facility components and electrical parts.
- HF_PREPARE_EXTRACTION uses the approved facility power/utility kit.
- HF_ACTIVATE_EXTRACTION uses a server-owned extraction interaction.
- HF_FINAL_ESCAPE is a dedicated escape action.
- Optional HF_RECOVER_RESEARCH uses research sample collection.
- Optional HF_ESTABLISH_SAFE_ROUTE may use route markers or noise decoys.

No objective may require a paid product, a single rare random drop, or an item that only one player can obtain. Every required resource has at least one alternate route or recovery path.

## 7. Economy and fairness rules

- No paid item grants any listed survival resource, buildable, repair kit, medkit, objective key or threat ability in V1.
- Paid cosmetics cannot change hitboxes, silhouettes, warning colors or audio cues.
- Free players can complete both map graphs and all required roles.
- Optional collectible rewards are cosmetic or informational, never mandatory progression gates.
- Resource scarcity is a match design lever, not a monetization lever.
- Team stash must show deposits, withdrawals, reservations and committed costs.

## 8. Remaining content authoring gates

1. Approve item definitions and metadata schemas.
2. Define map resource region manifests and stable NodeInstanceIds.
3. Approve recipe catalog, quantities, station/phase/role rules.
4. Approve buildable footprints, map region restrictions and protection tags.
5. Define all required objective item checks and recovery paths.
6. Set stack limits, weights, inventory capacity, node yields, respawn rules and structure durability through balance work.
7. Bind catalog versions into MatchContext and immutable MatchResults.

## 9. Later ideas

- Resource scarcity heat map for map authoring.
- Dynamic salvage events that offer optional risk/reward rather than required progress.
- Team stash reservation and contribution board.
- Recipe discovery notes that teach optional crafting.
- Cosmetic-only structure themes.
- Accessibility labels for every item effect and buildable warning.
- Map-specific resource spawn variants with fixed fairness bounds.
- Post-match resource/crafting/shelter contribution recap.

## 10. Status

These are candidate catalogs and dependency proposals. No map assets, source modules or numeric balance values were created. No tests, Studio/runtime execution, publishing, deployment or human playtesting occurred.

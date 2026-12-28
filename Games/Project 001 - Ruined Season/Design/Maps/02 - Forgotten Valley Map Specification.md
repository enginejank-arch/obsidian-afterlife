# Map Specification — The Forgotten Valley

**MapId:** ForgottenValley  
**Project:** Ruined Season · V1  
**Pillar:** Disaster survival  
**Controller:** The Tempest (player-controlled Disaster Controller)  
**Status:** Existing graph retained; expanded map spec proposed; not runtime-ready  
**Sources:** Existing Research/91 map manifest draft, Research/98 encounter beat sheet, ThreatService/MapHazardService contracts and source MapLoader/ObjectiveService contracts.

## 1. Player promise

A mountain valley town is being overwhelmed by a player-directed storm and flood system. The Survivor must restore essential services, clear a viable route and stage evacuation while the controller creates localized pressure and changes which routes are safest.

This is not a Warden reskin. The threat is distributed across weather, water, power and structural conditions. The Survivor wins through forecasting, repair, shelter, high ground and route choice rather than hiding from a creature.

## 2. Controller fantasy and role boundary

The Tempest/Disaster Controller operates a server-authoritative environmental command interface. The controller selects bounded hazard opportunities and pressure timing. It is not a conventional melee monster and should not be given a combat avatar by accident.

The existing MapLoader requires a ThreatSpawn BasePart. This is a known architectural mismatch. The future map compiler/runtime must provide a validated ControllerAnchor/command context and a compatibility projection or a new map-context contract. The presence of a ThreatSpawn marker in a draft does not settle that product decision.

## 3. Region plan

| RegionId | Purpose | Risk profile | Key content |
|---|---|---|---|
| FV_RESIDENTIAL_DISTRICT | Arrival and basic salvage | Lower | Wood, cloth, food, clear landmarks |
| FV_CIVIC_EMERGENCY_DISTRICT | Communications/rescue | Medium | Medical supplies, civic service interfaces |
| FV_UTILITY_DISTRICT | Power restoration | High | Electrical components, generator, repair interactions |
| FV_FLOOD_CORRIDOR | Main hazard-pressure region | High/variable | Waterline changes, flood-defense materials, bypass |
| FV_MOUNTAIN_EVAC_ROUTE | Main evacuation corridor | Variable | Route-clearance work, beacon opportunity, extraction approach |
| FV_HIGH_GROUND_SHELTER_ZONES | Safe regroup and shelter | Lower/variable | Legal shelter zones above flood exposure |
| FV_UNDERGROUND_SHELTER | Optional/restricted refuge | High under flood | Temporary cover; never the only safe location |

All required regions must remain reachable through the encounter. Flooding can temporarily make a low route unattractive or unavailable only when an alternate route stays valid and the warning allows a meaningful response.

## 4. Spawn and orientation plan

- Survivor spawn candidates sit in a readable town-edge/safe arrival zone with at least one visible landmark and access to the first objective.
- The Disaster Controller begins in a command-only control state anchored to a server-owned ControllerAnchor. The controller is not required to walk to a physical location to activate hazards.
- The opening forecast is informational and non-damaging. The first damaging pressure event cannot target the arrival pocket.
- Protect the first route and first interaction volume from flood, collapse, blackout and controller spawn interference.
- Suggested markers: FV_SURVIVOR_SPAWN_TOWN_A, FV_SURVIVOR_SPAWN_TOWN_B, FV_CONTROLLER_ANCHOR, FV_EXTRACTION_MARKER_01.

## 5. Required objective graph

| ObjectiveId | Objective | Dependencies | Solo requirement | Design notes |
|---|---|---|---|---|
| FV_RESTORE_POWER | Restore emergency power | None | One Survivor | Required utility branch; alternate repair/fuel route |
| FV_RESTORE_COMMS | Restore emergency communications | FV_RESTORE_POWER | One Survivor | Unlocks evacuation coordination |
| FV_CLEAR_EVAC_ROUTE | Clear/repair evacuation route | None | One Survivor | Independent branch; can be done before or after power |
| FV_STAGE_EVACUATION | Stage evacuation | FV_RESTORE_COMMS and FV_CLEAR_EVAC_ROUTE | One Survivor | Deliver supplies/activate staging |
| FV_FINAL_EVAC | Extraction readiness | FV_STAGE_EVACUATION | Individual escape handled separately | Makes extraction marker available |

Optional nodes:
- FV_RESCUE_SURVIVORS — optional rescue/contribution.
- FV_RESTORE_BEACONS — optional navigation/early-warning network, after power.

The two early required branches are sequentially completable by one Survivor; they do not require simultaneous teamwork. RequiredPlayers=1 for every required objective in the design-only manifest. All progress, costs and timings remain TBD.

## 6. Disaster Controller kit

| AbilityId | Function | Warning | Survivor counterplay | Hard limit |
|---|---|---|---|---|
| FV_PRESSURE_FRONT | Bounded storm-pressure region | Forecast band, wind direction and environmental audio/visual cue | Relocate, use cover, choose alternate route, secure exposed supplies | Cannot apply unavoidable global damage or erase every route |
| FV_FLASH_FLOOD | Temporary low-route hazard | Visible waterline/flow direction and rising-water cue | Reach high ground, use an approved barrier, reroute | Never flood every critical route or all shelter zones |
| FV_GRID_BLACKOUT | Temporary electrical interruption | Transformer hum/flicker and clear power-state UI | Backup battery, emergency lighting, alternate circuit | Does not hide essential objective/hazard information |
| FV_STRUCTURAL_SHOCK | Localized debris/collapse threat | Creak, dust, marked danger zone and countdown cue | Evacuate, reinforce or route around | Cannot destroy every shelter or objective interaction |

All environment state belongs to the future MapHazardService. Character effects, shelter damage, objective progress and match outcomes remain owned by their respective services. The controller does not directly mutate them.

## 7. Resource and buildable plan

Existing candidate resources: wood, scrap, metal, cloth, food, medical supplies, electrical components, fuel, repair kit, medkit and backup battery.

Regions:
- Residential: wood/cloth/food and low-risk salvage.
- Civic emergency: medical supplies and communication salvage.
- Utility: electrical parts, metal, fuel and repair materials.
- Flood corridor: risk/reward salvage and flood-defense materials.
- Mountain route: limited route-clearance supplies with alternate sources.
- High ground: approved shelter placement.

Candidate structures: BUILDABLE_FLOOD_BARRIER, BUILDABLE_REINFORCED_SHELTER, BUILDABLE_SIGNAL_BEACON and BUILDABLE_EMERGENCY_LIGHT. Each needs a distinct KitItemId and RecipeId. Flood barriers redirect/slow a local pressure effect; they must not become mandatory paid route keys.

## 8. Extraction and individual escape

FV_FINAL_EVAC means the map has reached extraction readiness. Each Survivor separately interacts with FV_EXTRACTION_MARKER_01 and is recorded as Escaped by the server-authoritative escape owner. A Survivor who has not escaped remains in their individual state; a teammate's escape must not rewrite their state.

## 9. Solo 1v1 acceptance tests

- One Survivor can restore power, restore communications, clear route, stage evacuation and escape sequentially.
- The Disaster Controller has enough independent, meaningful decisions without requiring a second controller or a large Survivor crowd.
- Pressure Front, Flash Flood, Grid Blackout and Structural Shock each provide a warning, response window and recovery/expiry.
- At least one safe shelter zone and one complete extraction approach always remain viable.
- If a flood/blackout removes a resource node, an alternate deterministic supply/repair path remains.
- The Survivor can read critical danger with audio muted; captions/visual equivalents preserve hazard direction, timing and affected region.
- No event can be chained into a permanent global lockout.

## 10. Greybox and validation criteria

Measure route choice before/after forecasts, response time to waterline and collapse cues, time spent repairing versus moving, controller action opportunity, shelter value, mandatory resource access, objective time and extraction route integrity. Test the Disaster Controller through the proposed command interface on desktop, touch and gamepad. Do not infer fairness from a monster-avatar controller prototype.

## 11. Unresolved content values

Flood/wind thresholds, hazard durations, forecast lead windows, map coordinates, shelter footprints, resource yields, objective progress, repair costs, generator/comms fiction, extraction fiction, controller energy/cooldowns, MapVersion, models and audio/VFX IDs remain TBD.

**Implementation status (updated 2026-12-28):** canonical five-map manifest catalog/compiler and MapLoader template contract are now authored in draft Afterlife PRs #70/#72. This remains design-only and prototype-only: no approved production map template, imported production asset pack, Studio inspection or RuntimeReady status exists.

## Owning environmental Threat art bible
[[Art/Threat Bibles/Tempest — Environmental Threat and Art Bible]] — storm-front, flood, blackout and structural-pressure visual grammar. Tempest is an environmental controller, not a monster/avatar.


## Implementation evidence — canonical world references (2026-12-28)

- MapId: ForgottenValley.
- Controller mode: EnvironmentController; authored start/anchor identity: FV_CONTROLLER_ANCHOR.
- Survivor spawn identities: ForgottenValley_SURVIVOR_SPAWN_01 through ForgottenValley_SURVIVOR_SPAWN_11 (exact eleven-name set).
- ProtectedVolumes identities: FV_SPAWN_PROTECTION_VOLUME, FV_FIRST_OBJECTIVE_PROTECTION_VOLUME.
- Objective interaction identities: INT_FV_POWER_PANEL, INT_FV_COMMS_CONSOLE, INT_FV_ROUTE_DEBRIS, INT_FV_EVAC_STAGING, INT_FV_RESCUE, INT_FV_BEACON.
- Extraction marker identity: FV_EXTRACTION_MARKER_01.
- Resource node identities: FV_NODE_WOOD_01, FV_NODE_SCRAP_01, FV_NODE_METAL_01, FV_NODE_CLOTH_01, FV_NODE_FOOD_01, FV_NODE_MEDICAL_01, FV_NODE_ELECTRICAL_01, FV_NODE_FUEL_01.
- Shelter zone identities: FV_SHELTER_RESIDENTIAL, FV_SHELTER_HIGH_GROUND, FV_SHELTER_UNDERGROUND.
- Hazard identities: FV_FLOOD_CORRIDOR, FV_CIVIC_STORM_FRONT, FV_UTILITY_GRID_ZONE.
- Threat ability identities: FV_PRESSURE_FRONT, FV_FLASH_FLOOD, FV_GRID_BLACKOUT, FV_STRUCTURAL_SHOCK.
- MapVersion remains TBD and must match MapCatalog; no production version is approved.

The interaction compiler projection is source-authored, but RequiredProgress, ProgressAmount, MaxDistance and CooldownSeconds remain unset until owner approval. Resource/Crafting/Shelter bindings remain subject to shared catalog reconciliation. The generated ProtectedVolumes are prototype-only and do not implement safe-zone effects. No physical model, collision/traversal, streaming, accessibility, playtest or Studio evidence is claimed. RuntimeReady remains false.

# Map Specification — Cinderline Ridge

**MapId:** CinderlineRidge  
**Project:** Ruined Season · V1  
**Pillar:** Disaster survival  
**Controller:** The Wildfire (human-controlled Disaster Controller)  
**Status:** New V1 map design proposal; scope roster accepted, details untested

## 1. Player promise

The Survivor is caught on a forested mountain ridge as a player-controlled wildfire system shifts wind, ignites localized spot fires and pushes smoke through valleys. The Survivor must restore water infrastructure, establish a firebreak, clear a ridge evacuation route and signal extraction.

The controller is a wildfire/weather strategist, not a fire monster. The Survivor reads wind direction, ember fall, smoke density and fire perimeter; uses water, cleared ground, shelter and alternate routes to survive.

This is distinct from Forgotten Valley: Forgotten Valley is storm, flood, electrical and structural disruption in a town; Cinderline Ridge is fireline management, wind direction, smoke and vegetation fuel.

## 2. Region plan

| RegionId | Purpose | Design function |
|---|---|---|
| CR_RANGER_STATION | Arrival and first objective | Safe orientation and map board |
| CR_WATER_TANK_CREEK | Water source/pump restoration | Critical supply and deterministic refill path |
| CR_NORTH_FIREBREAK | Required firebreak construction/clearing | Strategic route control |
| CR_QUARRY | Resource and alternate traversal | Low-fuel route and salvage |
| CR_RIDGE_ROAD | Main evacuation path | Road clearance with alternate bypass |
| CR_LOOKOUT | Landmark and optional beacon | Long-range orientation, not mandatory information |
| CR_CAMPGROUND_SHELTER | Survivor shelter/rescue | Optional rescue and recovery |
| CR_EVAC_STAGING | Final route staging | Extraction readiness and marker |

At least two full evacuation paths must exist after route clearance: the main ridge road and a quarry/creek bypass. A fire perimeter may temporarily make one route unsafe, but may not close both simultaneously. Smoke must not remove all visual/hud navigation information.

## 3. Spawn and opening plan

- Survivor candidate starts at Ranger Station or the adjacent cleared arrival pocket with a visible exit route and water/firebreak landmarks.
- Disaster Controller starts in a command-only controller state at a server-owned ControllerAnchor; no melee threat spawn is implied.
- Opening forecast shows prevailing wind and current perimeter; first damaging spot-fire event is excluded from the protected spawn and first interaction corridor.
- Fire/wind events cannot pre-ignite the only water source or remove access to required firebreak work before the Survivor has a counterplay path.
- Suggested markers: CR_SURVIVOR_SPAWN_RANGER_A, CR_SURVIVOR_SPAWN_RANGER_B, CR_CONTROLLER_ANCHOR, CR_EXTRACTION_MARKER_01.

## 4. Required objective graph

| ObjectiveId | Objective | Dependencies | Solo requirement | Design notes |
|---|---|---|---|---|
| CR_RESTORE_WATER_PUMP | Restore the water/suppression system | None | One Survivor | One basic repair route plus deterministic backup source |
| CR_ESTABLISH_FIREBREAK | Establish the required firebreak | CR_RESTORE_WATER_PUMP | One Survivor | Uses cleared ground/water/approved tools |
| CR_CLEAR_RIDGE_ROUTE | Clear the evacuation route | CR_RESTORE_WATER_PUMP | One Survivor | Independent after pump; can be completed sequentially |
| CR_SIGNAL_EVACUATION | Signal evacuation and stage route | CR_ESTABLISH_FIREBREAK and CR_CLEAR_RIDGE_ROUTE | One Survivor | Required staging action |
| CR_EXTRACTION_READY | Extraction readiness | CR_SIGNAL_EVACUATION | Individual escape handled separately | Activates final escape marker |

Optional:
- CR_RESCUE_CAMPERS — optional rescue contribution.
- CR_ACTIVATE_LOOKOUT_BEACON — optional navigation support.

Both branches after the pump are individually completable. No two-person fireline action, simultaneous switch or voice coordination is required. RequiredPlayers=1.

## 5. Wildfire controller kit

| AbilityId | Function | Warning | Survivor counterplay | Hard limit |
|---|---|---|---|---|
| CR_WIND_SHIFT | Changes direction of a bounded active fire/smoke region | Windsock/flag direction, forecast arrow and audio/visual cue | Re-route, use firebreak, move to cleared/low-fuel ground | Cannot shift fire onto every safe route |
| CR_SPOT_FIRE | Starts a localized ignition in an eligible fuel region | Ember fall, marked ignition patch and countdown | Use water/suppression, leave the marked zone or use a firebreak | Cannot ignite spawn, required interaction or extraction marker volume |
| CR_SMOKE_SURGE | Creates bounded smoke/visibility pressure | Smoke-front edge, direction cue and caption | Move to clear air, follow persistent landmarks and route cues | Must preserve objective UI, hazard-edge cues and navigation contrast |
| CR_FALLING_TIMBER | Causes a marked tree/limb fall in an eligible zone | Cracking/creaking and projected fall direction | Exit the marked fall zone | Never destroys a unique mandatory route or blocks both routes |

Fire spread is bounded and deterministic enough for counterplay. Do not use unconstrained procedural propagation that can soft-lock the required objective graph. Environmental effect ownership belongs to the future MapHazardService; the controller cannot directly edit map geometry or choose arbitrary client-supplied coordinates.

## 6. Resource and structure plan

Candidate resources: wood, scrap, metal, cloth, food, medical supplies, electrical components, fuel, repair kit, medkit and water/suppression items once approved.

Region allocation:
- Ranger Station: basic tools, food and map instructions.
- Water Tank/Creek: deterministic water/suppression source and pump components.
- Quarry: metal/scrap and low-fuel alternate traversal.
- Firebreak: limited fuel-management materials and tools.
- Ridge Road: route-clearance materials, with bypass fallback.
- Campground: medical/food and optional rescue resources.
- Lookout: optional beacon parts.

Candidate structures: BUILDABLE_FIREBREAK_BARRIER, BUILDABLE_WATER_CACHE, BUILDABLE_EMERGENCY_SHELTER and BUILDABLE_ROUTE_BEACON. Buildable footprints must not block the firebreak's functional width, pump interaction, spawn, rescue marker or either extraction route. Structures mitigate pressure but are not mandatory paid protection.

## 7. Extraction and escape

CR_EXTRACTION_READY activates CR_EXTRACTION_MARKER_01. Each Survivor independently validates at the marker and transitions to Escaped through the server-authoritative individual escape owner. The controller cannot keep the match alive forever by repeatedly igniting a harmless zone after extraction readiness.

## 8. Solo 1v1 tests

- One Survivor can restore the pump, establish the firebreak, clear the route, signal evacuation and escape sequentially.
- One Wildfire controller can create meaningful pressure without requiring team-scale fire suppression.
- The wind direction and spot-fire warning communicate where danger will move before it becomes active.
- Smoke does not conceal objective state, all landmarks, the route boundary and extraction cues at once.
- At least one full route remains viable throughout all active hazard states.
- Losing access to one optional water/supply node cannot make the required graph impossible.
- Audio-muted play preserves critical warnings through visual/caption equivalents.

## 9. Validation and unresolved values

Greybox testing must measure fireline route integrity, response to wind/spot-fire cues, smoke navigation success, water-source redundancy, hazard/route overlap, controller action choice and individual escape completion. Exact spread rules, wind strength, smoke density, suppression quantities, objective progress, firebreak width, hazard durations, coordinates, spawn counts, models, VFX/audio timing, MapVersion and catalog values remain TBD.

**Status:** design-only; no model assets, manifest compiler or runtime map template exists. Current MapLoader does not recognize CinderlineRidge and current runtime has no complete disaster-controller context.

## Owning environmental Threat art bible
[[Art/Threat Bibles/Wildfire — Environmental Threat and Art Bible]] — wind, fireline, spot-fire, smoke, firebreak and falling-timber visual grammar. Wildfire is an environmental controller, not a monster/avatar.

## Codex gameplay implementation handoff

The complete map-specific gameplay loops, mechanics, controller counterplay, HUD/accessibility requirements, shared runtime rules and phased Codex execution prompts are maintained in [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]]. This handoff supplements this map's region/objective/ability specification; it does not mark the map runtime-ready.


## Complete gameplay blueprint and interaction registry

- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/05 - Cinderline Ridge Complete Gameplay Blueprint]] — complete gameplay, area layout, objective steps, controller counterplay, resources, HUD/audio direction, greybox and map-specific QA.
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Interaction and World-State Registry]] — stable InteractionIds, world-state commit rules and placement-zone definitions.
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Gameplay Cohesion and Codex Build Standard]] — shared objective, inventory, routing, streaming and acceptance contracts.


**Shared production inventory:** [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Environment, Prop, Audio and VFX Asset Inventory]].


**Current platform research:** [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]] — streaming-aware interaction, server physics ownership, network reliability and accessibility requirements apply to this map.


## Eleven-marker Survivor spawn contract — research update

The supported V1 roster is one human controller plus up to eleven Survivors. Each production map therefore requires **exactly eleven unique Survivor spawn markers**; two opening candidates are not a complete production spawn set.

**Proposed code-branch marker namespace:** `CR_SURVIVOR_SPAWN_01` through `CR_SURVIVOR_SPAWN_11`.

**Legacy design candidate IDs:** `CR_SURVIVOR_SPAWN_RANGER_A` and `CR_SURVIVOR_SPAWN_RANGER_B`. A versioned migration may map these to `CR_SURVIVOR_SPAWN_01` and `CR_SURVIVOR_SPAWN_02` respectively, but this alias mapping is provisional until the manifest/authoring contract is approved. Do not silently delete or rename stable IDs.

The current Studio prototype places all eleven spawn markers within the first region using a shared offset ring. This is an authoring placeholder, not approved final geometry. Validate every spawn's floor support, collision clearance, pairwise separation, camera/orientation, opening protection and egress route in Studio. Test all eleven positions in 1v1, then all eleven simultaneously at maximum roster.

The current MapLoader branch sorts markers by name and assigns the first Survivor to `_01`; the other ten positions are not exercised by minimum-roster runtime selection. Production spawn selection must use a server-generated, reproducible per-match spawn plan: choose one of eleven for a single Survivor and N unique positions for N Survivors. Never trust a client-selected marker. Record the plan so a failed spawn can be reproduced.

Research authority: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].


**Disaster Controller player experience:** [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Disaster Controller Command Deck UI and Network Contract]] — bounded strategic camera, region/ability console, client/server protocol, snapshot recovery, accessibility and fairness tests.

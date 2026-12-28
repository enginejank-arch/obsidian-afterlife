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


## Audio implementation cross-reference

Use [[Production/Ruined Season Audio Production/Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]] for CR region beds, objective cues, wind/fire/smoke/falling-timber events and fire-spread handling. WILDFIRE_EMBERFALL is not a verified substitute for CR_FALLING_TIMBER. Distinguish controller ignition from deterministic neighbor spread; the current source event schema does not expose CauseType/OriginEffectId/SpreadGeneration for audio routing.


## Manifest point-integrity audit dependency

See [[Production/Ruined Season Audio Production/PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]]. The inspected PR #21 draft manifest currently maps all six Cinderline ObjectivePoints to CR_RESTORE_WATER_PUMP / CR_WATER_TANK_CREEK. Firebreak, ridge route, evacuation signal and optional rescue/beacon points must bind to their own ObjectiveIds and authored regions. Do not use the draft point table for runtime interaction/audio wiring until it passes exact objective/interaction/region compiler checks.


---

## Runtime implementation crosswalk — fireline systems (27 December 2026)

**This is an implementation reconciliation note, not a change to the approved design intent or an approval of proposed catalog entries.**

The required `CR_ESTABLISH_FIREBREAK` objective, candidate `BUILDABLE_FIREBREAK_BARRIER`, and proposed `ITEM_WATER_CANISTER` / `ITEM_FIRE_SUPPRESSION_KIT` must remain distinguishable until their ownership and interaction contracts are approved. The current YAML gives the required objective Wood + RepairKit costs and a Quarry fallback; the proposed barrier uses a separate BarrierKit/recipe; the current resource node outputs do not list either proposed water/suppression item. The dossier describes the Water Tank/Creek as a deterministic water/suppression source/refill path, but the manifest does not yet specify its output or interaction.

The source audit also found `FirebreakActive` read by ignition/spread validation but no writer in the inspected runtime modules. Do not set it from generic objective progress. Define an authoritative clearance operation and FirebreakRegionState, with explicit region coverage, and have ignition/spread query that owner. If the barrier remains a separate buildable, give it its own atomic placement/kit transaction and approved footprint/mitigation contract. Add a deterministic water/suppression acquisition/refill action and fallback before relying on it as SpotFire counterplay.

Cross-reference: [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]]. Exact numeric tuning, material quantities, firebreak width and suppression values remain TBD.


### PR #21 draft point-table warning

The open PR #21 draft Cinderline manifest currently assigns all six ObjectivePoints to `CR_RESTORE_WATER_PUMP` at `CR_WATER_TANK_CREEK`, including firebreak, ridge route, evacuation signal, rescue and lookout points. This conflicts with this dossier's objective regions and the PR's own generator mapping. The PR validator only checks that referenced IDs/regions exist, so this is not caught by its current semantic checks. Do not use those draft point records for runtime interaction or audio routing until every point's exact ObjectiveId and RegionId are validated against the canonical interaction table.

See [[Development Intelligence/Deep Research - PR21 Five-Map Manifest Draft and Controller Proposal Reconciliation]].

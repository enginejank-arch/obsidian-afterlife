# The Forgotten Valley — Complete Gameplay and Greybox Blueprint

**MapId:** `ForgottenValley` · **Controller:** Tempest · **Pillar:** Disaster survival  
**Status:** Full design handoff proposal; greybox, numeric tuning and runtime verification outstanding  
**Stable objective IDs:** `FV_RESTORE_POWER`, `FV_RESTORE_COMMS`, `FV_CLEAR_EVAC_ROUTE`, `FV_STAGE_EVACUATION`, `FV_FINAL_EVAC`

## 1. Experience definition

Forgotten Valley is a mountain town where a storm system threatens infrastructure and changes which routes are safe. The Tempest controller directs bounded environmental pressure; it is not a monster. The Survivor wins through forecasting, repair, high ground, service restoration and route planning.

**Player promise:** “The valley is changing around me. I can read the warning, protect what matters and choose a way out.”

**Core verbs**
- Survivor: forecast, inspect, salvage, repair, drain, reinforce, climb to high ground, clear, stage, evacuate.
- Tempest: forecast pressure, select region, choose hazard, telegraph, resolve, let the system recover, choose the next opportunity.

## 2. Spatial composition

The town sits in a valley bowl with a high-ground spine and several drainage channels. Use topography to communicate danger; do not make navigation depend on reading a complex contour map.

```mermaid
flowchart TD
  A[Residential District] --> B[Utility District]
  A --> C[Civic Emergency District]
  B --> C
  B --> D[Flood Corridor]
  C --> E[Mountain Evac Route]
  D --> E
  A --> F[High Ground Shelter]
  F --> E
  D -. optional .-> G[Underground Shelter]
  G -. recovery route .-> A
```

| Region | Landmark and layout | Gameplay purpose | Required authoring |
|---|---|---|---|
| `FV_RESIDENTIAL_DISTRICT` | Town square, elevated water tower, houses and visible ridge | Arrival, basic supplies, high-ground orientation | 2+ safe spawn candidates; map board; protected opening route |
| Residential — Town Square | Emergency notice board, bus shelter, supply storefront | Onboarding and supply fallback | Objective map and deterministic basic resources |
| `FV_UTILITY_DISTRICT` | Generator yard, substation, service lane | Required power repair | Two approaches, electrical/fuel cache and protected panel |
| `FV_CIVIC_EMERGENCY_DISTRICT` | Dispatch office, radio mast and clinic | Required communications repair and optional rescue | Clear view toward evacuation ridge |
| `FV_FLOOD_CORRIDOR` | Creek culvert, low bridge, drainage gate and channel | Main flood hazard area | Authored water zones, current direction and high-ground bypass |
| `FV_MOUNTAIN_EVAC_ROUTE` | Switchback road, retaining wall and rescue staging apron | Required route clearance and extraction approach | Road route plus residential/high-ground bypass |
| `FV_HIGH_GROUND_SHELTER_ZONES` | School terrace and ridge overlook | Safe shelter and optional beacon | Above flood envelope; more than one legal position |
| `FV_UNDERGROUND_SHELTER` | Lower civic refuge / storm cellar | Optional refuge, can be temporarily unsafe | Never the only shelter; visible exits and flood state |

**Route rules**
- At least one complete high-ground route from Residential/Civic to Evacuation remains available in every legal hazard state.
- Flood may close or penalize one low route only after a readable warning and only while a complete bypass remains.
- A blackout may affect world lighting and registered service props but cannot remove HUD, objective text or hazard boundaries.
- Structural events may affect one eligible structure/route segment, never the only exit.
- Route state is a server-owned enum projected into UI and geometry; it is not inferred by client visual effects.

## 3. Objective experience

The two early branches are independent and can be completed in either order, but each branch is sequential by itself.

| ObjectiveId | Task | Interaction sequence | Inputs/fallback | Completion feedback |
|---|---|---|---|---|
| `FV_RESTORE_POWER` | Restore emergency power | Inspect generator fault → collect/install electrical component and fuel cell → prime/start generator → confirm stable output | Candidate `ITEM_ELECTRICAL_COMPONENT` + `ITEM_FUEL_CELL`. Main utility cache plus deterministic residential service-locker fallback | Grid state Powered; selected utility lights and comms panel become operational |
| `FV_RESTORE_COMMS` | Restore emergency communications | Inspect dispatch radio → replace damaged relay module → connect backup battery/repair kit → send system test | Candidate `ITEM_ELECTRICAL_COMPONENT` + `ITEM_REPAIR_KIT`; medical/civic district locker or fallback | Comms state Restored; evacuation staging becomes available after route branch also completes |
| `FV_CLEAR_EVAC_ROUTE` | Clear evacuation route | Inspect marked obstruction → collect repair tools → use registered clearance interaction → confirm route open | Candidate `ITEM_REPAIR_KIT`; primary mountain route cache and deterministic high-ground maintenance locker fallback | Route state changes Blocked → Clearing → Open; bypass stays usable during work |
| `FV_STAGE_EVACUATION` | Stage the town evacuation | Deliver food/medical supplies → inspect manifest board → activate beacon and dispatch signal | Candidate `ITEM_FOOD` + `ITEM_MEDICAL_SUPPLY`; two independent supply sources; optional rescue does not substitute required task | Staging Complete; extraction marker lights and route HUD updates |
| `FV_FINAL_EVAC` | Extraction readiness | Activates `FV_EXTRACTION_MARKER_01`; each Survivor individually validates and escapes | Personal escape is a separate user-state transition | Server commits per-user Escaped state |

**Repair interaction design:** use an inspect → fit/repair → test sequence. Do not use timed button-mashing, random wire order, hidden color matching or simultaneous switches. Each stage gives feedback and is safely retryable. A player interrupted mid-stage returns to the last committed stage; no duplicate item consumption.

## 4. Tempest environmental state machine

All hazards use a region graph and bounded state machine. The controller selects a registered region and action; the server calculates eligible effects. No free-aim coordinates or arbitrary terrain destruction.

| Environmental layer | States | World projection | Survivor response |
|---|---|---|---|
| Storm pressure | Calm → Forecast → Warning → Active → Receding → Calm | Cloud band, wind direction, rain density in bounded region | Relocate, use cover, secure exposed work area |
| Flood channel | Dry/Normal → Rising Warning → Active Flow → Receding → Passable | Waterline, current direction, debris and route marker | Reach high ground, use barrier/drainage interaction, take bypass |
| Grid | Powered → Flicker Warning → Interrupted → Backup → Restored | Registered lights, generator output and service UI | Emergency light, backup battery, alternate circuit |
| Structure | Stable → Stress Warning → Hazard Zone → Debris/Restricted → Cleared | Creak/dust, marked footprint and route-state indicator | Evacuate, reinforce, use alternate path |

Do not create full-map flood, global blackout or unpredictable structural destruction. Hazard state must be bounded, recoverable and deterministic enough for counterplay and testing.

## 5. Tempest controller kit and decision loop

| AbilityId | Controller action | Eligibility and warning | Survivor counterplay | Hard limit |
|---|---|---|---|---|
| `FV_PRESSURE_FRONT` | Apply storm pressure to an eligible region | Forecast band and wind direction before active rain/wind envelope | Move to cover, leave exposed area or select alternate path | No global damage, objective interruption that cannot be escaped or map-wide visibility denial |
| `FV_FLASH_FLOOD` | Raise water in one eligible low channel | Waterline/flow direction warning and route-state update | High ground, barrier/drain control or bypass | Cannot flood all critical routes/shelters; only registered low-ground regions |
| `FV_GRID_BLACKOUT` | Interrupt one registered grid segment | Transformer hum/flicker and UI status | Backup battery, emergency light or alternate circuit | Essential UI, hazard warnings and objective readability remain |
| `FV_STRUCTURAL_SHOCK` | Apply stress to one eligible structure footprint | Creak, dust, marked zone and countdown | Exit, reinforce or route around | Cannot destroy unique objective, extraction marker or all safe shelters |

**Controller loop:** select a region → select one eligible action → confirm action preview → issue warning → effect activates → maintain state within budget/duration → effect recedes → region cooldown → new choice. An action that cannot meaningfully affect an eligible region should be disabled with a reason, not presented as a fake button.

Do not stack a flood and structural shock on the same route if their combined effect leaves no response. The runtime should enforce a route/shelter invariant across legal combinations.

## 6. Survivor mitigation and utility

- **Drainage control:** optional registered interaction that lowers local flood severity or shortens recovery. It creates a safer route but does not permanently suppress Tempest.
- **Flood barrier:** placeable/registered structure that protects a bounded crossing. It cannot be a compulsory route key or block the alternate route.
- **Backup battery:** powers emergency light or comms fallback; consumption is atomic.
- **Emergency lighting:** restores local navigation cues during a grid event.
- **High-ground shelter:** safe from flood state but can still be affected by exposed wind pressure within approved bounds.
- **Route repair:** clears only the authored obstruction; no freeform physics dragging or client-owned debris simulation.

## 7. Resources and buildables

| Region | Resources | Fallback guarantee |
|---|---|---|
| Residential | `ITEM_WOOD`, `ITEM_CLOTH`, `ITEM_FOOD`, basic salvage | Town-square supply locker |
| Civic Emergency | `ITEM_MEDICAL_SUPPLY`, electrical/repair components | Dispatch maintenance cabinet |
| Utility | `ITEM_ELECTRICAL_COMPONENT`, `ITEM_METAL`, `ITEM_FUEL_CELL` | Residential service locker |
| Flood Corridor | `ITEM_WOOD`, `ITEM_SCRAP` and flood-defense supply | High-ground maintenance cache |
| Mountain Evac | `ITEM_REPAIR_KIT`, route materials | Ridge maintenance locker |
| High Ground | Buildable placement only | Always a legal high-ground refuge |
| Underground | Optional medical/salvage | Never mandatory |

Candidate structures: `BUILDABLE_FLOOD_BARRIER`, `BUILDABLE_REINFORCED_SHELTER`, `BUILDABLE_SIGNAL_BEACON`, `BUILDABLE_EMERGENCY_LIGHT`. Respect KitItemId/BuildableId/RecipeId separation and map-specific eligibility.

## 8. Encounter pacing

1. **Arrival/forecast:** show current storm phase, wind direction and nearest high-ground landmark. Opening forecast is non-damaging.
2. **First decision:** Survivor chooses utility-first or route-first objective branch.
3. **First pressure:** Tempest applies one bounded pressure action after the Survivor has reached the playable map.
4. **Service repair:** power and comms introduce a deliberate exposure window, but the Survivor can stop and reposition.
5. **Route clearance:** controller pressures low ground while the Survivor can use ridge bypass.
6. **Evac staging:** second wave changes the route state; no global hazard spike.
7. **Escape:** one route remains viable and individual escapes resolve independently.

Avoid fixed scripting that always floods at the same beat. The map has authored event windows and legal action constraints; the controller decides the actual eligible action.

## 9. Visual, audio and UI grammar

- Skyline: valley cloud shelf and visible ridge/high-ground spine.
- Mid-distance: rain curtains, wind-driven trees/flags, utility poles and water channels.
- Gameplay range: forecast band, water edge, marked structural footprint and route-state sign.
- Sound: coherent wind direction, rain intensity, water flow, transformer hum and structural stress. Captions identify cue and region without requiring headphones.
- HUD: storm phase, wind direction, affected region, route status, grid status, objective tracker, inventory and personal escape state.
- Disaster Controller interface: region cards with current state, eligible actions, warning/active/cooldown and disabled reason. Do not display unimplemented exact forecast probabilities or fake precision.
- Reduced-effects mode retains hazard boundaries and flow direction. Blackout cannot darken the objective tracker.

## 10. Greybox and validation

Greybox order: Residential arrival → Utility yard → Civic block → Flood Corridor → ridge evacuation spine → high-ground shelters → optional underground.

Measure route choice before/after forecasts; elevation clarity; time to reach high ground; objective time; service repair readability; flood warning response; controller action usefulness; route/shelter availability; water and blackout state parity; extraction completion.

**Adversarial tests**
- Flood every eligible low route in turn; one full route and one shelter remain.
- Trigger blackout during every objective; essential cues stay readable.
- Apply structural shock at every eligible structure; no required interaction/extraction becomes impossible.
- Remove each cache in turn; deterministic fallback remains.
- Attempt controller action from wrong phase/map/region; server rejects.
- Attempt stale or duplicate repair request; no duplicated items or progress.
- Try extraction before readiness and by an ineligible participant; reject.

**Definition of design-complete:** region and route graph, objective interactions, deterministic fallback, all four hazard state machines, controller interface states, Survivor mitigation, HUD/accessibility, asset inventory and acceptance tests are specified. Geometry/timing must still be measured in the greybox and verified in Studio.

## 11. Codex build order

Build the command-only Controller context before hazard UI; create the region/flood graph and route invariant before VFX; wire state transitions before decorative water/rain/lightning. Keep the physical map template separate from controller command authority. Validate one Survivor plus one Tempest controller first.

**Stop conditions:** missing environment-controller API, no authoritative route-state owner, inability to preserve one full evacuation path, uncertain flood collision semantics, missing version pinning or no Studio evidence. Report, do not improvise.

**Related authority:** [[Games/Project 001 - Ruined Season/Design/Maps/02 - Forgotten Valley Map Specification]] · [[Art/Threat Bibles/Tempest — Environmental Threat and Art Bible]] · [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]]


## Shared asset production inventory

See [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Environment, Prop, Audio and VFX Asset Inventory]] for the full environment modular kit, landmark, objective prop, world-state variant, audio, VFX, HUD icon, LOD/streaming and provenance checklist for this map.


## Optional activities and lore

The complete non-blocking optional task steps, risk/reward, failure behavior and InteractionIds are defined in [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Optional Activities, Lore and Risk-Reward Registry]]. Every optional task remains outside the extraction dependency graph.


## 12. Platform research integration — environment state and streaming

- Waterline, flow, flood passability and route state must come from one server-owned region state. The water visual is a projection, not the collision/route authority.
- Grid, comms and structural state changes use reliable revisions/snapshots. Decorative rain, cloud movement, lightning and particle variation may use ephemeral presentation channels.
- Controller commands reference registered RegionIds/AbilityIds and bounded target envelopes. They never accept arbitrary client world coordinates or object references.
- Drainage gate, barriers and structural debris use anchored/discrete server state transitions unless server-controlled physics is specifically required and validated.
- Ensure the high-ground route/shelter invariant is evaluated against server state, not client raycasts or streamed geometry.
- Test flood/blackout/structure state after stream-out/revisit, and under audio-muted/reduced-motion/preferred-text-size settings.

Research authority: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]].


## Eleven-marker Survivor spawn contract — research update

The supported V1 roster is one human controller plus up to eleven Survivors. Each production map therefore requires **exactly eleven unique Survivor spawn markers**; two opening candidates are not a complete production spawn set.

**Proposed code-branch marker namespace:** `FV_SURVIVOR_SPAWN_01` through `FV_SURVIVOR_SPAWN_11`.

**Legacy design candidate IDs:** `FV_SURVIVOR_SPAWN_TOWN_A` and `FV_SURVIVOR_SPAWN_TOWN_B`. A versioned migration may map these to `FV_SURVIVOR_SPAWN_01` and `FV_SURVIVOR_SPAWN_02` respectively, but this alias mapping is provisional until the manifest/authoring contract is approved. Do not silently delete or rename stable IDs.

The current Studio prototype places all eleven spawn markers within the first region using a shared offset ring. This is an authoring placeholder, not approved final geometry. Validate every spawn's floor support, collision clearance, pairwise separation, camera/orientation, opening protection and egress route in Studio. Test all eleven positions in 1v1, then all eleven simultaneously at maximum roster.

The current MapLoader branch sorts markers by name and assigns the first Survivor to `_01`; the other ten positions are not exercised by minimum-roster runtime selection. Production spawn selection must use a server-generated, reproducible per-match spawn plan: choose one of eleven for a single Survivor and N unique positions for N Survivors. Never trust a client-selected marker. Record the plan so a failed spawn can be reproduced.

Research authority: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].


**Disaster Controller player experience:** [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Disaster Controller Command Deck UI and Network Contract]] — bounded strategic camera, region/ability console, client/server protocol, snapshot recovery, accessibility and fairness tests.


## 14. Current greybox generator defect — extraction marker placement

The current generator moves the ExtractionPoints child to the last region in the `regions` array. For Forgotten Valley that is `FV_UNDERGROUND_SHELTER`, while the final objective and approved evacuation approach are in `FV_MOUNTAIN_EVAC_ROUTE`. This is a confirmed source-level placement defect. The generator must use an explicit `extractionRegionId = FV_MOUNTAIN_EVAC_ROUTE` and validate it against the `FV_FINAL_EVAC` objective region. Do not review or publish the generated marker in the underground shelter as intended extraction. The flat region tiles and straight route strips also do not yet validate the valley's elevation/high-ground topology, flood channel, drainage or alternate evacuation. See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]].


## Threat ability runtime parity research

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Threat Ability Phase, Effect Routing and Counterplay Parity Research Delta]]. Bellman lure/ride/showtime effects need explicit server target, private information boundaries and recovery. SHOWTIME is localized activity-sector pressure, not exact reveal or committed rush. Verify its stage-power silence counterplay has a registered point; do not assume the generic Threat catalog route executes anything yet.

# Cinderline Ridge — Complete Gameplay and Greybox Blueprint

**MapId:** `CinderlineRidge` · **Controller:** Wildfire · **Pillar:** Disaster survival  
**Status:** Full design handoff proposal; greybox, numeric tuning and runtime verification outstanding  
**Stable objective IDs:** `CR_RESTORE_WATER_PUMP`, `CR_ESTABLISH_FIREBREAK`, `CR_CLEAR_RIDGE_ROUTE`, `CR_SIGNAL_EVACUATION`, `CR_EXTRACTION_READY`

## 1. Experience definition

Cinderline Ridge is a dry, forested ridgeline under a player-directed wildfire threat. The Wildfire controller manipulates a bounded fuel-region graph through wind shifts, localized ignition, smoke and falling timber. The Survivor restores water, establishes a firebreak, clears an evacuation route and signals rescue.

**Player promise:** “I can read the wind and the fuel before the fire reaches the way out.”

**Core verbs**
- Survivor: forecast, inspect, repair pump, refill, clear, suppress, establish firebreak, reroute, signal and escape.
- Wildfire controller: inspect perimeter, choose eligible fuel region, shift wind, warn ignition, move smoke pressure, select timber hazard and allow recovery.

Wildfire is not a fire monster and cannot freely edit geometry or spread fire without bounds.

## 2. Spatial composition

Build a ridgeline with two complete approaches to evacuation staging: the ridge road and the quarry/creek low-fuel bypass.

```mermaid
flowchart TD
  A[Ranger Station] --> B[Water Tank and Creek]
  B --> C[North Firebreak]
  A --> D[Quarry]
  D --> C
  C --> E[Ridge Road]
  D --> F[Evac Staging]
  E --> F
  E --> G[Lookout]
  D --> H[Campground Shelter]
  H --> F
```

| Region | Landmark/layout | Gameplay purpose | Required authoring |
|---|---|---|---|
| `CR_RANGER_STATION` | Ranger board, radio mast, equipment shed and windsock | Arrival and forecast | 2+ safe spawn candidates; protected initial supply/interaction route |
| Ranger — Briefing Porch | Fire weather board, current perimeter map and water plan | Teach fuel/wind grammar | Map board with region and route states |
| `CR_WATER_TANK_CREEK` | Pump station, tank, creek intake and refill point | Required water restoration | Two repair-component paths; refill access protected from ignition |
| `CR_NORTH_FIREBREAK` | Cleared strip between fuel stands, marked endpoints and work stations | Required firebreak | Server-defined width/segment IDs; persistent cleared-ground geometry |
| `CR_QUARRY` | Bare rock, service road, salvage racks and low vegetation | Alternate route and resource fallback | Low-fuel route unaffected by ordinary spread edges |
| `CR_RIDGE_ROAD` | Switchback, timber guardrail, lookout turnoff and clearing | Main evacuation route | Route obstruction, alternate quarry/creek bypass |
| `CR_LOOKOUT` | Fire tower / ridge silhouette and beacon | Optional information objective | Always visible landmark; optional beacon only |
| `CR_CAMPGROUND_SHELTER` | Campground hardstand, water point and shelter pad | Optional rescue/recovery | Legal shelter zone, not a required route |
| `CR_EVAC_STAGING` | Wide cleared staging apron, road marker and beacon | Required final staging | Protected extraction marker and more than one approach |

**Spatial rules**
- Quarry/creek bypass is intentionally low-fuel and should remain a complete route to staging.
- Ridge Road is shorter/more exposed and can be pressured, but cannot be the only route.
- Firebreak has stable endpoints and visible width; do not ask players to freeform dig.
- Lookout gives orientation but never contains unique required information.
- Smoke affects selected sightlines, not all routes, objective labels and hazard boundaries at once.

## 3. Bounded fuel and fire-state model

No unconstrained procedural spread. Author a graph of fuel regions and eligible adjacency edges. Each region has an authoritative state:

`Unburned → Forecast → IgnitionWarned → Burning → Smoldering → Suppressed` or `BurnedOut`.

A region can recover to a future eligible state only through the approved reset/match lifecycle; do not silently regrow fuel during one match. Wind selects which registered outgoing edge is eligible, but cannot bypass a firebreak or jump into protected volumes.

**State meanings**
- Unburned: eligible fuel; not currently hazardous.
- Forecast: controller has selected the region; world wind/ember cue communicates impending risk.
- IgnitionWarned: exact patch marked with countdown and clear response.
- Burning: active bounded hazard with collision/damage footprint and route state.
- Smoldering: reduced pressure; still unsafe only where state says so.
- Suppressed: hazard is neutralized by a successful server-side interaction.
- BurnedOut: no active flame; low-fuel ground may become a route option but visual char alone does not define safety.

Every visible flame, smoke curtain, ember and heat effect must be driven by authoritative region state. Keep fire collision and damage area smaller/equal to the marked hazard boundary.

## 4. Objective experience

| ObjectiveId | Task | Interaction sequence | Inputs/fallback | Completion feedback |
|---|---|---|---|---|
| `CR_RESTORE_WATER_PUMP` | Restore suppression water | Inspect pump fault → install electrical part → repair intake/control → prime pump → test flow/refill point | `ITEM_ELECTRICAL_COMPONENT` + `ITEM_REPAIR_KIT`; main water station cache plus deterministic quarry service locker fallback | Pump state Restored; refill points become active |
| `CR_ESTABLISH_FIREBREAK` | Establish north firebreak | Read endpoints → clear marked fuel segment A → clear segment B → wet/confirm line → register full connected barrier | Use `ITEM_REPAIR_KIT` as a reusable tool requirement; do not consume `ITEM_WOOD` to clear fuel. Water/suppression supplies are used for the final wet/verify step or optional active-fire suppression. Deterministic quarry tool fallback is required. Existing cleared geometry is authored as state overlays, not arbitrary terrain cutting | Firebreak graph edges become blocked/mitigated; visible cleared line and status markers |
| `CR_CLEAR_RIDGE_ROUTE` | Clear evacuation route | Inspect obstruction → stabilize area → use tool/registered clearance action → confirm road passable | `ITEM_REPAIR_KIT` + `ITEM_METAL`; main road maintenance cache and quarry bypass fallback | Ridge route state Blocked → Clearing → Open; quarry path remains available |
| `CR_SIGNAL_EVACUATION` | Signal evacuation | Reach staging board → check route and firebreak state → activate ranger radio beacon → confirm rescue response | No new random material; uses restored pump/firebreak/route state | Evacuation signal is active; extraction marker unlocks |
| `CR_EXTRACTION_READY` | Extraction ready | Activates `CR_EXTRACTION_MARKER_01`; each Survivor enters and commits escape | Personal escape separate | Per-user Escaped state |

**Firebreak completion rule:** required work is a set of server-authored segments, not arbitrary placement. Codex must define segment IDs as content data and ensure all segments are individually reachable and completable by one Survivor. If the shared objective system has no substage support, add a versioned adapter rather than encoding multiple unrelated objectives under one ID.

## 5. Wildfire controller action grammar

| AbilityId | Controller action | Warning / eligibility | Survivor response | Hard limit |
|---|---|---|---|---|
| `CR_WIND_SHIFT` | Change wind for eligible active front/smoke region | Windsock, flags, grass and HUD arrow agree before state changes | Choose windward/leeward route, use firebreak and low-fuel ground | Cannot send active fire onto every viable route |
| `CR_SPOT_FIRE` | Warn and ignite one fuel patch | Ember fall, exact ground patch, countdown and caption | Use restored water/suppression, leave patch or cross established firebreak | No spawn, objective, extraction, pump intake or protected marker target |
| `CR_SMOKE_SURGE` | Move bounded smoke front across an eligible sightline | Visible leading edge and wind direction | Move to clear air, use persistent landmarks and HUD route | Never obscures all route/objective/hazard cues; opacity is capped |
| `CR_FALLING_TIMBER` | Cause one eligible tree/limb fall | Cracking sound, projected fall direction and marked landing zone | Leave area or use alternate route | Cannot destroy a unique route, objective or both evacuation approaches |

The controller sees current perimeter and legal action opportunities, not arbitrary terrain painting. Each action has an eligible region, warning phase, active phase, cooldown and cleanup. A repeated harmless action cannot delay extraction indefinitely.

## 6. Survivor suppression and fireline tools

- **Water refill:** pump restoration activates registered refill points. Refill is a server-owned inventory transaction.
- **Suppression kit:** consumes an approved limited amount to suppress or reduce one eligible ignition region.
- **Firebreak:** blocks or reduces eligible spread edges; it does not extinguish a region already burning on the Survivor's side.
- **Route clearance:** resolves a fixed obstruction, never freeform physics.
- **Shelter:** provides a bounded recovery value and must not be treated as fireproof unless the authored fire-state contract says so.
- **Wind reading:** flags, smoke and HUD arrows must never contradict each other.

An action that suppresses a fire should visibly change the authoritative region state and award no hidden extra objective progress. The controller retains other eligible regions/actions; Survivor mitigation buys time and choices, not total cancellation of the opposing role.

## 7. Resources and buildables

| Region | Resource role | Fallback |
|---|---|---|
| Ranger Station | Food, cloth, repair kit and first instructions | Primary safe cache |
| Water Tank/Creek | Electrical component and metal | Quarry service locker |
| North Firebreak | Wood/tool materials | Quarry salvage racks |
| Quarry | Wood, scrap, metal, repair kit, water/suppression reserve | Deterministic fallback for all required inputs |
| Ridge Road | Route-clear materials | Quarry bypass cache |
| Lookout | Optional beacon parts | Never mandatory |
| Campground | Medical/food and shelter utility | Optional recovery |

Use existing candidate item IDs: `ITEM_WATER_CANISTER`, `ITEM_FIRE_SUPPRESSION_KIT`, `ITEM_ELECTRICAL_COMPONENT`, `ITEM_REPAIR_KIT`, `ITEM_WOOD`, `ITEM_METAL`. Confirm these have valid ItemId definitions and recipe/kit mappings before runtime compile. Do not use an undefined item because it appears in this blueprint.

Candidate structures: `BUILDABLE_FIREBREAK_BARRIER`, `BUILDABLE_WATER_CACHE`, `BUILDABLE_EMERGENCY_SHELTER`, `BUILDABLE_ROUTE_BEACON`. The required firebreak itself is a fixed objective-defined corridor; the optional buildable barrier is a local mitigation structure and cannot replace the required corridor.

## 8. Encounter pacing

1. **Ranger briefing:** Survivor reads wind/perimeter, obtains first supplies; controller actions cannot target spawn/first interaction.
2. **Water restoration:** player moves to creek/pump; controller sees a meaningful eligible fuel region but must telegraph before ignition.
3. **Firebreak work:** player commits to marked segments; controller may shift wind or threaten an adjacent eligible patch.
4. **Route clearance:** Survivor clears Ridge Road while quarry remains low-fuel bypass.
5. **Pressure choice:** survivor decides whether to suppress a spot fire or reroute through the quarry; controller cannot burn both.
6. **Evac signal:** beacon activation changes match phase; all ongoing hazard actions respect extraction invariant.
7. **Escape:** at least one complete route stays open; escape result commits per user.

## 9. Visual, audio and UI requirements

- Palette: dry earth, grey stone, charred/weathered timber, oxidized metal and restrained ember orange.
- Landmark silhouettes: ranger tower, water tank, quarry cut, ridge line, smoke column and firebreak endpoints.
- Fire state only: active flame/ember VFX indicate burning or ignition-warned states; ordinary sunset and warm lamps must not look like active fire.
- Smoke direction follows wind. Do not use opaque full-screen haze.
- Sound: dry grass wind, distant fire crackle, ember fall, pump motor, water flow, timber strain and radio signal. Critical cues have captions.
- HUD: wind direction, current perimeter, region state, water reserve, objective stage, route status, inventory and personal escape.
- Controller UI: fuel-region graph, eligible ignition/pressure points, forecast, cooldown and action resolution.
- Reduced-effects mode keeps fire boundary, fall zone, smoke edge and route marker.

## 10. Greybox and validation

Greybox order: Ranger Station → Water Tank/Creek → Quarry bypass → North Firebreak → Ridge Road → Evac Staging → Lookout/Campground.

Measure fuel graph clarity, firebreak width comprehension, route viability, response time to ignition warning, wind-direction understanding, smoke navigation, water-source reliability, controller action opportunity and individual escape rate in controlled tests.

**Adversarial tests**
- Ignite every eligible region in turn; no spawn, mandatory interaction, pump, extraction or protected volume can be targeted.
- Exhaust each water cache; deterministic alternate refill/suppression path remains.
- Shift wind through every state; visual flags, smoke and HUD agree.
- Activate smoke during objective interaction; required cues stay readable.
- Trigger timber fall near each road segment; one complete route stays open.
- Burn one side of the firebreak graph; it prevents only the registered edges.
- Repeated controller actions cannot create an endless non-terminating match after readiness.
- Stale region state and match cleanup remove all residual fire/smoke/physics effects.

**Definition of design-complete:** fuel-region graph and states, all objective stages, deterministic resource paths, route/shelter invariant, controller action grammar, water/suppression behavior, UI/accessibility, asset inventory and acceptance tests are specified.

## 11. Codex build order

Create fuel/route graph and invariant tests before fire VFX. Implement region states and authoritative route status before smoke or flame polish. Implement water refill and suppression transactions before allowing the controller to ignite. Build the full Survivor bypass before authoring controller pressure.

**Related authority:** [[Games/Project 001 - Ruined Season/Design/Maps/05 - Cinderline Ridge Map Specification]] · [[Art/Threat Bibles/Wildfire — Environmental Threat and Art Bible]] · [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]]


## Shared asset production inventory

See [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Environment, Prop, Audio and VFX Asset Inventory]] for the full environment modular kit, landmark, objective prop, world-state variant, audio, VFX, HUD icon, LOD/streaming and provenance checklist for this map.


## Optional activities and lore

The complete non-blocking optional task steps, risk/reward, failure behavior and InteractionIds are defined in [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Optional Activities, Lore and Risk-Reward Registry]]. Every optional task remains outside the extraction dependency graph.


## 12. Platform research integration — fuel-state authority and hazard replication

- Fuel-region state, firebreak edges, water reserve and route availability are server-owned discrete data. Flame/smoke/ember VFX are projections of the current state.
- Falling Timber must use a registered eligible target, warning and landing footprint; avoid client-owned unanchored tree physics as the source of damage or route blocking.
- Wind Shift and Spot Fire commands use a registered RegionId/AbilityId and effect envelope, not a client-supplied coordinate or Instance.
- Reliable state revisions/snapshots carry region state and route changes. Embers, smoke particles and cosmetic wind interpolation may be unreliable and recoverable.
- The server validates water refill and suppression item transactions. A client animation or local visual extinguish does not mean the region state changed.
- Test each fireline and smoke state after stream-out/revisit, plus reduced motion, low effects, preferred transparency, captions and mobile performance.

Research authority: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]].


## Eleven-marker Survivor spawn contract — research update

The supported V1 roster is one human controller plus up to eleven Survivors. Each production map therefore requires **exactly eleven unique Survivor spawn markers**; two opening candidates are not a complete production spawn set.

**Proposed code-branch marker namespace:** `CR_SURVIVOR_SPAWN_01` through `CR_SURVIVOR_SPAWN_11`.

**Legacy design candidate IDs:** `CR_SURVIVOR_SPAWN_RANGER_A` and `CR_SURVIVOR_SPAWN_RANGER_B`. A versioned migration may map these to `CR_SURVIVOR_SPAWN_01` and `CR_SURVIVOR_SPAWN_02` respectively, but this alias mapping is provisional until the manifest/authoring contract is approved. Do not silently delete or rename stable IDs.

The current Studio prototype places all eleven spawn markers within the first region using a shared offset ring. This is an authoring placeholder, not approved final geometry. Validate every spawn's floor support, collision clearance, pairwise separation, camera/orientation, opening protection and egress route in Studio. Test all eleven positions in 1v1, then all eleven simultaneously at maximum roster.

The current MapLoader branch sorts markers by name and assigns the first Survivor to `_01`; the other ten positions are not exercised by minimum-roster runtime selection. Production spawn selection must use a server-generated, reproducible per-match spawn plan: choose one of eleven for a single Survivor and N unique positions for N Survivors. Never trust a client-selected marker. Record the plan so a failed spawn can be reproduced.

Research authority: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].


**Disaster Controller player experience:** [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Disaster Controller Command Deck UI and Network Contract]] — bounded strategic camera, region/ability console, client/server protocol, snapshot recovery, accessibility and fairness tests.


## 14. Current greybox generator geometry — review boundary

The current prototype uses flat region tiles and straight center-to-center strips. It does not yet prove the ridge's elevation, switchback grade, creek crossings, quarry bypass, firebreak continuity, lookout access or dual approach to Evac Staging. Replace the flat prototype with physical elevation and fuel/low-fuel corridor geometry before fireline or route fairness review. All eleven spawn ring positions currently sit inside the Ranger Station region and are prototype offsets, not a final distribution. Validate the ControllerAnchor opening view, route from each spawn to water pump, and quarry/ridge approaches. The current opening-protection marker has `GameplayProtectionImplemented=false` and does not exclude hazards. See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]].


## Environmental Threat runtime parity research

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Threat Ability Phase, Effect Routing and Counterplay Parity Research Delta]]. Wildfire Spot Fire must respect firebreak/fuel eligibility and resource fallback; Smoke Surge preserves navigation; Falling Timber's Shelter effect route needs clarification with MapHazard route/debris state. The ability runtime and fire-region cleanup remain design/runtime gates.

# The Hollow Forest — Complete Gameplay and Greybox Blueprint

**MapId:** `HollowForest` · **Controller:** Warden · **Pillar:** Monster survival  
**Status:** Full design handoff proposal; greybox, tuning and runtime verification outstanding  
**Stable objective IDs:** `HF_DISCOVER_ACCESS`, `HF_RESTORE_FACILITY`, `HF_PREPARE_EXTRACTION`, `HF_ACTIVATE_EXTRACTION`, `HF_FINAL_ESCAPE`

## 1. Experience definition

The Hollow Forest is the V1 reference for embodied-hunter survival. The Survivor is not trying to defeat the Warden in a damage race. They are trying to read the woods, manage the traces they leave, complete a sequence of exposed repair tasks and reach a rescue point. The Warden wins space through observation, inference, traps and committed pursuit.

**Player promise:** “The forest remembers where I have been, but the hunter still has to interpret the evidence.”

**Core verbs**
- Survivor: orient, observe, choose trail, scavenge, conceal evidence, inspect, repair, reroute, disarm, signal, escape.
- Warden: patrol, inspect trace, infer sector, set a trap, force a route choice, commit to a pounce, recover and reposition.

Keep the Warden physical, patient and fallible. No wallhack, teleport, permanent outline, automatic hit, AI takeover or exact scent tracker.

## 2. Spatial composition

Build a looping forest research site, not a straight hallway hidden in trees. The facility is a strong mid-distance landmark and the extraction corridor has two approaches.

```mermaid
flowchart TD
  A[Forest Edge] --> B[Old Logging Trail]
  A --> C[Creek Cut]
  B --> D[Deep Woodland]
  C --> D
  D --> E[Facility Exterior]
  E --> F[Service Wing]
  E --> G[Loading Court]
  F --> H[Facility Interior]
  H --> I[Extraction Corridor]
  G --> I
  D -. optional .-> J[Underground Access]
  J -. optional .-> H
  A -. recovery loop .-> K[Shelter Clearings]
  K --> D
```

| Sub-area / stable region | Landmark and layout | Gameplay purpose | Required authoring |
|---|---|---|---|
| `HF_FOREST_EDGE` | Abandoned ranger board, split trail sign, broken utility line | Safe arrival and first clue | 2+ safe spawn candidates; first supplies; map board; spawn protection |
| Edge — Ranger Spur | Ranger shed, parked forestry equipment, clear sightline to facility roof | Basic salvage and access clue | Reliable low-risk wood/cloth and one guaranteed component fallback |
| `HF_DEEP_WOODLAND` | Dense stands broken by a creek, logging scars and distinct rock outcrops | Warden hunt space and route decisions | Looping trail graph, distinguishable intersections, limited concealed approach lanes |
| Deep Woodland — Creek Cut | Shallow stony creek with two crossings and exposed banks | Trace counterplay and route choice | Crossing changes trace confidence only; no forced slow movement or drowning |
| Deep Woodland — Fallen Survey Line | Downed cable, survey flags and snapped branches | Narrative clue and optional salvage | Visible trail evidence; optional resource, never mandatory |
| `HF_FACILITY_EXTERIOR` | Abandoned research building, service annex, loading court | Mid-map orientation and entry choice | At least two approach routes; exterior service fallback |
| `HF_FACILITY_INTERIOR` | Power room, radio room, records hall, maintenance loop | Required repair and extraction prep | Looped corridors; no single-room dead-end objective trap |
| Facility — Power Room | Auxiliary generator, breaker cabinet, wall schematic | Required facility restoration | Staged, readable repair interactions and state-bound lights |
| Facility — Radio Room | Field relay, antenna controls, cable route | Required extraction preparation and signal | Independent interaction stages; rescue state visible at exterior beacon |
| `HF_UNDERGROUND_FACILITY` | Flooded archive/service level beneath facility | Optional risk/reward | Research collectible, optional salvage, alternate component fallback; never mandatory |
| `HF_SHELTER_CLEARINGS` | Two natural clearings with distinct tree silhouettes | Temporary staging and recovery | Legal build zones; not permanent safe zones |
| `HF_EXTRACTION_CORRIDOR` | Cable clearing / forestry access road to beacon marker | Final approach | Main forest trail plus loading-court bypass; protected marker and clear approach |

**Traversal rules**
- Every required region has two viable approaches or a documented server-authored alternate route.
- The woods contain loops and cross-connections; do not create long dead-end corridors where the Survivor can be trapped by one ability.
- Use landmarks, not repeated identical tree walls, to communicate route position.
- Elevation is a route-choice signal, not a precision-platforming skill test.
- The facility must be recognizable through exterior silhouette, roofline and utility lighting from at least two regions.
- The underground level is optional and must have an above-ground return route.

## 3. Required objective experience

All tasks are sequentially completable by one Survivor. Each repair stage is an individual interaction with a clear cancel/retry policy; no simultaneous switch or teammate hold is permitted.

| Existing ObjectiveId | Player-facing task | Interaction sequence | Inputs and deterministic fallback | Completion feedback |
|---|---|---|---|---|
| `HF_DISCOVER_ACCESS` | Find a usable facility entrance | Read ranger board → follow survey markers → inspect exterior service panel → reveal service hatch | No item gate. If a clue prop is missing, server registers the second signed trail as the fallback discovery | Map board marks facility; hatch state changes to available |
| `HF_RESTORE_FACILITY` | Restore auxiliary facility power | Diagnose breaker → install facility component → connect electrical component → reset and confirm generator | Candidate inputs: `ITEM_FACILITY_COMPONENT`, `ITEM_ELECTRICAL_COMPONENT`. Main cache at service annex; deterministic fallback at exterior maintenance locker. Do not consume twice on retry | Generator state changes Off → Repairing → Powered; service lights and radio UI update |
| `HF_PREPARE_EXTRACTION` | Prepare the field rescue relay | Uncoil cable → attach relay to powered circuit → raise/calibrate antenna → confirm signal alignment | Candidate `ITEM_REPAIR_KIT` as a repair tool. If inventory is unavailable, use a fixed, server-authored tool station with a recoverable interaction | Antenna and relay visibly enter Ready state; extraction control unlocks |
| `HF_ACTIVATE_EXTRACTION` | Send the rescue transmission | Inspect signal strength → select the fixed rescue channel → hold activation through the authored commit stage | No random channel puzzle; correct channel is taught by radio-room schematic | Exterior beacon begins a distinct, non-damaging signal; final escape readiness is announced |
| `HF_FINAL_ESCAPE` | Extraction ready | Enables `HF_EXTRACTION_MARKER_01`; each Survivor separately enters and confirms escape | No objective progress amount represents personal escape | Per-user EscapeCoordinator commits Escaped; other users remain in their own states |

**Objective persistence:** completed stages remain completed if the Survivor is hit, leaves the room or disconnects and rejoins under the approved session policy. An interrupted uncommitted stage returns to its last committed stage. Consumed items and objective progress must be one atomic server transaction.

## 4. Survivor trace and stealth system

Implement a simple, teachable evidence model; do not simulate scent chemistry.

**Trace evidence sources**
- Sprinting or repeated fast direction changes: stronger short-lived footprint/branch disturbance.
- Ordinary movement: weak trace, shorter persistence.
- Interacting with loose machinery or noisy salvage: localized sound evidence.
- Crossing the creek or bare stone: reduces confidence in trail continuity; it does not erase all evidence.
- Using a decoy: creates a registered alternate evidence source with bounded lifetime.

**Warden information levels**
1. No evidence: no cue.
2. Weak evidence: general disturbance on a route segment.
3. Strong recent evidence: coarse sector and direction.
4. Decoy evidence: separate signature that can be investigated but is never indistinguishable from a real Survivor.

Never expose a replicated exact Survivor coordinate to the Warden through client-only UI or reveal the Warden's hidden evidence state to the Survivor. All evidence is server-generated, expires and is rate-limited. The Survivor receives feedback only that an action was noisy or trace-producing.

**Survivor counterplay**
- Choose creek/stone routes to reduce trail confidence.
- Pause or vary route to avoid predictable repetition.
- Place a noise decoy at a registered valid surface.
- Use facility doors and cover to break line of sight.
- Disarm or route around a visible Root Snare.
Counterplay buys uncertainty or time; it must not permanently disable Warden tracking.

## 5. Warden ability grammar

| AbilityId | Use case | Warning / active state | Counterplay | Recovery and hard limits |
|---|---|---|---|---|
| `HF_SCENT_TRACE` | Read recent trail sector | Warden tracking pose; brief directional sector cue on controller UI | Change surface, vary route or decoy | Short information window; never exact live position or persistent wall tracking |
| `HF_POUNCE` | Punish a predictable open crossing | Body load, facing direction and marked lane; committed launch | Sidestep, hard cover, bait the lane | Miss creates visible recovery; bounded turn and collision rules |
| `HF_ROOT_SNARE` | Shape one route choice | Ground disturbance and discoverable root structure | Spot, disarm or use alternate trail | Cannot be placed in protected volumes, interaction range or extraction approach |
| `HF_ECHO_HOWL` | Infer recent activity in a broad sector | Directional wind-up and visual pulse with caption | Quiet reposition, cover or decoy | Coarse region only; no exact position or voice-chat requirement |
| `HF_SHADOW_STEP` | Reposition across a short gap in sightlines | Entry/exit cue, foliage disturbance and visible transition | Watch exit, relocate or punish recovery | Not teleportation; no attack while concealed; no objective/extraction camping |

A Warden loadout may have one information action, one control action and one committed attack available in a cycle. Codex must map this to the actual approved ability-budget contract; do not invent a new energy economy. Do not chain Pounce into an immediate second disabling action.

## 6. Resources and buildables

| Region | Resource role | Minimum design guarantee |
|---|---|---|
| Forest Edge / Ranger Spur | Basic material and food | One safe basic-supply route and one route clue |
| Deep Woodland | Scrap/decoy material | Two possible spawn points or one deterministic reserve source |
| Facility Exterior | Facility component | One main cache and an exterior fallback |
| Facility Interior | Electrical component, repair tool, medical supply | At least one required-item path plus a server-controlled fallback |
| Underground | Research sample and optional salvage | Optional rewards only; never the only mandatory source |
| Shelter Clearings | Buildable placement | Placement footprints exclude routes, objectives and Warden traps |
| Extraction Corridor | No mandatory resource | No buildable, trap or resource prompt obstructs the exit |

Candidate buildables retain their existing IDs: `BUILDABLE_CONCEALED_SHELTER`, `BUILDABLE_NOISE_DAMPENING_SCREEN`, `BUILDABLE_DECOY_EMITTER`, `BUILDABLE_ROUTE_MARKER`. Keep consumable decoys distinct from a placeable emitter kit. Structures provide short tactical value, not invisibility, invulnerability or objective keys.

## 7. Encounter pacing and adaptive pressure

| Beat | Survivor task | Warden decision | Map response |
|---|---|---|---|
| Arrival | Read board and find first trail | Observe from den/woodland; no spawn attack | Calm forest bed, readable first trail |
| Search | Choose logging trail or creek cut | Inspect evidence or take a patrol route | Wind/branch/audio cues teach trace language |
| Facility approach | Reveal access | Trap an optional route or pressure a crossing | Facility silhouette and exterior light orient player |
| Repair | Commit to generator task | Choose a single pressure type | Power states update only after authoritative completion |
| Relay prep | Enter radio room and prepare antenna | Predict exit route, not objective progress through walls | Antenna, map and extraction state become legible |
| Final run | Choose main or loading-court path | Commit to one pursuit attempt | Marker remains protected; one viable approach always open |

Pressure should rise because the Survivor performs more exposed actions and the Warden learns from evidence, not because the map applies hidden global difficulty multipliers. If Survivor is repeatedly unable to reach any objective interaction, the controller's pressure loop is too strong.

## 8. Visual, sound and UI requirements

- Night readability uses moonlit clearings, facility practical lights and controlled fog. Fog cannot conceal traps, hands, the Warden attack lane or objective panels.
- Forest sound layers: canopy wind, distant timber creak, creek flow, boot/surface interaction and restrained facility electrical hum.
- A real Warden sound, decoy sound and environmental sound have distinct audio identities. Captions name direction/type without revealing hidden positions.
- Map HUD: current objective, named region, simple compass/landmark orientation, trace feedback, inventory and personal extraction state.
- Warden UI: evidence sector, age/confidence and valid ability state only. Never provide false precision.
- Interact prompts use consistent action verbs and keyboard/gamepad/touch labels.
- Low-effects mode retains trap boundary, attack lane, trace cue and extraction marker.

## 9. Greybox construction and validation

Build this order: Forest Edge → two woodland routes → Facility Exterior → power/radio interior loop → extraction corridor → optional underground → shelter clearings. First greybox uses simple geometry and region labels, not final foliage.

**Measure:** spawn-to-first-clue time; route choice by region; objective interaction time; distance from Warden start to first legal threat contact; trap discoverability; pounce warning comprehension; line-of-sight break frequency; mandatory-item reachability; extraction bypass availability.

**Map-specific adversarial tests**
- Remove each resource node in turn; mandatory objectives still complete through fallback.
- Place every legal trap/buildable request against each protected volume; server rejects invalid placement.
- Attempt to pounce through the facility wall, across an invalid vertical edge or into a protected volume; server rejects or resolves by the validated collision contract.
- Leave/re-enter each objective room; completed stages and item consumption remain consistent.
- Use decoy repeatedly; Warden evidence remains bounded and expiry works.
- Try extraction with objective incomplete, wrong role, wrong phase and stale MapVersion; every request is rejected.

**Definition of design-complete:** this blueprint plus the stable manifest IDs, interaction registry, objective graph, complete route graph, trace/ability state rules, fallback audit and acceptance tests are represented. It is not runtime-ready until actual geometry, measured values, approved assets and Studio evidence exist.

## 10. Codex build order and hard stops

1. Verify current repository branch and current MapCatalog/MapLoader/Objective/Threat/Combat/Inventory/Escape APIs.
2. Build a labelled greybox for the graph above before final art.
3. Author server-owned markers and objective/trace/ability regions.
4. Implement objective interactions through the trusted interaction adapter; never trust client progress.
5. Implement Warden trace records and action states under the existing Threat service contract.
6. Wire HUD/audio/visual/caption events to authoritative state.
7. Run 1v1 scripted tests before larger-roster tests.
8. Stop on missing API, unresolved item definition, route graph mismatch, unknown asset provenance or missing Studio access. Report the blocker; do not fake completion.

**Related authority:** [[Games/Project 001 - Ruined Season/Design/Maps/01 - Hollow Forest Map Specification]] · [[Art/Threat Bibles/Warden — Threat and Character Art Bible]] · [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]]


## Shared asset production inventory

See [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Environment, Prop, Audio and VFX Asset Inventory]] for the full environment modular kit, landmark, objective prop, world-state variant, audio, VFX, HUD icon, LOD/streaming and provenance checklist for this map.


## Optional activities and lore

The complete non-blocking optional task steps, risk/reward, failure behavior and InteractionIds are defined in [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Optional Activities, Lore and Risk-Reward Registry]]. Every optional task remains outside the extraction dependency graph.


## 12. Platform research integration — streaming, interactions and private trace state

- The forest must be streamable. Do not make the entire woodland/facility persistent to preserve one prompt or sound emitter. Use stable server-side marker IDs and client prompt projection only while the corresponding target is streamed.
- Root Snare is an anchored/server-authored state object. Armed, triggered, disarmed and expired are durable states; stream-out/in must not re-arm or duplicate it.
- Scent Trace/Echo Howl evidence remains server-owned. Replicate only the coarse, authorized controller-facing sector/inference; do not expose exact trace positions or evidence records to Survivor clients.
- Facility doors, generator state and extraction readiness are discrete server transitions. Do not rely on client-owned door physics or Touched for objective completion.
- Test each required interaction after leaving the region, allowing stream-out, then returning; current state must be reconstructed without replaying effects or resetting work.

Research authority: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]].


## Eleven-marker Survivor spawn contract — research update

The supported V1 roster is one human controller plus up to eleven Survivors. Each production map therefore requires **exactly eleven unique Survivor spawn markers**; two opening candidates are not a complete production spawn set.

**Proposed code-branch marker namespace:** `HF_SURVIVOR_SPAWN_01` through `HF_SURVIVOR_SPAWN_11`.

**Legacy design candidate IDs:** `HF_SURVIVOR_SPAWN_EDGE_A` and `HF_SURVIVOR_SPAWN_EDGE_B`. A versioned migration may map these to `HF_SURVIVOR_SPAWN_01` and `HF_SURVIVOR_SPAWN_02` respectively, but this alias mapping is provisional until the manifest/authoring contract is approved. Do not silently delete or rename stable IDs.

The current Studio prototype places all eleven spawn markers within the first region using a shared offset ring. This is an authoring placeholder, not approved final geometry. Validate every spawn's floor support, collision clearance, pairwise separation, camera/orientation, opening protection and egress route in Studio. Test all eleven positions in 1v1, then all eleven simultaneously at maximum roster.

The current MapLoader branch sorts markers by name and assigns the first Survivor to `_01`; the other ten positions are not exercised by minimum-roster runtime selection. Production spawn selection must use a server-generated, reproducible per-match spawn plan: choose one of eleven for a single Survivor and N unique positions for N Survivors. Never trust a client-selected marker. Record the plan so a failed spawn can be reproduced.

Research authority: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].


## 14. Current greybox generator geometry — review boundary

The current Studio generator provides one flat shared ground plane, 78×68 region tiles and straight center-to-center route strips. Its eleven numbered Survivor markers are a provisional ring inside the Forest Edge tile. This does not yet model the forest's intended looping trails, creek crossings, facility floorplan, underground stairs, cover breaks or distinct extraction approaches. Replace/refine the prototype route strips with a physical trail/facility topology before navigation or fairness review. Validate every spawn against Warden start, forest edge, first access clue and pounce/trap exclusion. The generator's opening-protection parts are review markers only, not functional Threat ability exclusions. See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]].


## Threat ability runtime parity research

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Threat Ability Phase, Effect Routing and Counterplay Parity Research Delta]]. Keep Warden's trace, pounce, snare, howl and shadow-step tells separate and counterable. Do not treat catalog EffectRoute or AbilityId as implemented behavior. Confirm the canonical controller pipeline and phase allowlist before tuning; every ability needs telegraph, server effect, counterplay, recovery and cleanup evidence.

# Ashglass Foundry — Complete Gameplay and Greybox Blueprint

**MapId:** `AshglassFoundry` · **Controller:** Breaker · **Pillar:** Monster survival  
**Status:** Full design handoff proposal; greybox, numeric tuning and runtime verification outstanding  
**Stable objective IDs:** `AF_LOCATE_CONTROL_STATION`, `AF_STABILIZE_FURNACE`, `AF_CLEAR_SHIPPING_ROUTE`, `AF_RELEASE_SHIPPING_GATE`, `AF_EXTRACTION_READY`

## 1. Experience definition

Ashglass Foundry is an abandoned glass-and-metal industrial complex. The Breaker controls space through weight, anticipation and committed impact. The Survivor reads heavy attack lanes, uses real hard cover, restores the furnace controls and opens the shipping route.

**Player promise:** “The foundry is dangerous because heavy things move with purpose. I can read the machine and the hunter before I commit.”

**Core verbs**
- Survivor: inspect, reroute, repair, cool, operate, use cover, clear obstruction, release gate and escape.
- Breaker: plant, wind up, charge, impact, lock one route segment, brace, recover and reposition.

This is a monster-survival map, not a second environmental disaster mode. Ambient heat/steam is authored and predictable; Breaker does not control the furnace or arbitrary map hazards.

## 2. Spatial composition

Use layered industrial height with safe ramps, railings and ground routes. Scale comes from overhead structure and sightlines, not huge empty walking distances.

```mermaid
flowchart TD
  A[Receiving Yard] --> B[Furnace Hall]
  A --> C[Maintenance Tunnel]
  B --> D[Casting Floor]
  C --> E[Pump and Cooling Plant]
  E --> B
  B --> F[Control Loft]
  D --> G[Shipping Bay]
  F --> G
  E --> G
  H[Break Room Shelter] --- E
```

| Region | Landmark and layout | Gameplay purpose | Required authoring |
|---|---|---|---|
| `AF_RECEIVING_YARD` | Rail spur, forklift bay and glass cullet stacks | Arrival and basic salvage | 2+ spawn candidates; first map board and protected action area |
| Receiving — Scale Office | Industrial scale, shift board and control schematic | Locate control station | First clue and fixed salvage |
| `AF_FURNACE_HALL` | Primary furnace stack, insulated catwalks and glass feed line | Required furnace restoration | Safe lower route and accessible ramp/catwalk loop |
| Furnace — Control Alcove | Panel, pressure gauges and cooling schematic | Repair interactions | Protected panel volume and state-bound indicators |
| `AF_CASTING_FLOOR` | Casting beds, conveyor islands and crane track | Main Breaker encounter arena | Hard-cover volumes, marked charge lanes and multiple exits |
| `AF_PUMP_COOLING_PLANT` | Pumps, water lines, cooling manifold | Repair fallback and optional utility | Deterministic alternate component cache |
| `AF_MAINTENANCE_TUNNEL` | Service passage below machinery | Alternate route | Ground-level bypass; no precision crouch/jump |
| `AF_CONTROL_LOFT` | Elevated supervisory room overlooking furnace | Optional safety lights / overview | Ramp or lift accessible to all Survivors; never a mandatory vertical skill gate |
| `AF_SHIPPING_BAY` | Loading doors, roller track and freight apron | Route clearance, gate and extraction | Main path and maintenance bypass; protected marker |
| `AF_BREAK_ROOM_SHELTER` | Staff break room and utility alcove | Optional shelter/recovery | Placement volume away from objective and traffic lanes |

**Traversal rules**
- All mandatory objectives have a ground-level accessible path.
- At least one alternate route connects each critical region pair.
- Machinery cover must have real collision volumes matching its visual shape; decorative mesh does not count as reliable cover.
- Conveyors remain static or use controlled visual motion; no mandatory moving-belt traversal.
- Heat zones have fixed boundaries and predictable state cues.
- No falling hazard or Breaker action can permanently block both Shipping Bay approaches.

## 3. Objective experience

| ObjectiveId | Task | Interaction sequence | Inputs/fallback | Completion feedback |
|---|---|---|---|---|
| `AF_LOCATE_CONTROL_STATION` | Locate the furnace control station | Read scale-office shift board → follow control-cable marking → inspect control alcove | No item gate; secondary route sign is fallback | Control station and furnace system added to objective map |
| `AF_STABILIZE_FURNACE` | Stabilize the furnace | Inspect fault gauge → isolate feed control → install electrical component / repair bypass → operate cooling manifold → confirm stable gauge | Candidate `ITEM_ELECTRICAL_COMPONENT` + `ITEM_REPAIR_KIT`; main furnace cache and deterministic Pump/Cooling Plant fallback | Furnace state Normal/Stable; ambient heat boundary remains authored and safe |
| `AF_CLEAR_SHIPPING_ROUTE` | Clear the outbound shipping lane | Inspect jammed freight obstruction → access chain-hoist console → release mechanical lock → move obstruction to marked safe bay | Candidate `ITEM_REPAIR_KIT` + `ITEM_METAL`; main shipping maintenance cache and tunnel fallback | Route state Blocked → Clearing → Open; obstruction is server-authored state, not client physics |
| `AF_RELEASE_SHIPPING_GATE` | Release the outbound gate | Access powered gate console → disengage safety latch → operate gate motor → confirm open limit | Requires furnace stabilization and route clearance; use a clearly marked manual release fallback if power state changes | Gate Open; extraction marker activates |
| `AF_EXTRACTION_READY` | Extraction ready | Enables `AF_EXTRACTION_MARKER_01`; individual Survivor escape is separate | No group hold, no second-person lever | Per-user escape committed by the dedicated owner |

The two branches after control-station discovery are sequentially completable in either order. Do not force the Survivor to remain on a conveyor or at a machine during an uninterrupted long interaction. Each stage is a short, cancellable action with a durable committed result.

## 4. Industrial state and ambient hazards

- **Furnace:** Inspection → Isolated → Repairing → Stable. The furnace is a map system, not a player-controlled hazard.
- **Cooling loop:** Offline → Primed → Flowing → Stable. A restored loop provides visual proof and may reduce a registered ambient hot-zone state.
- **Steam vents:** Idle → Warning → Venting → Cooldown. Warning uses valve shake, pipe hiss, pressure stripe and caption; no silent damage.
- **Conveyor / freight jam:** Operational/Stopped/Jammed/Cleared. No free physics stack can block the route.
- **Gate:** Locked/Powered/Opening/Open. Its collision and visual state must match the server state.

Ambient steam/hot-floor hazard footprints are fixed and learnable. Do not overlap the center of an objective station with an unavoidable vent. Breaker attack cues must visually differ from steam cues.

## 5. Breaker ability grammar

| AbilityId | Purpose | Warning / response | Hard limit |
|---|---|---|---|
| `AF_GROUNDING_BLOW` | Bounded impact around a planted stance | Foot plant, torso load and impact boundary; step out or use validated hard cover | No repeated stun chain; miss has recovery |
| `AF_RIPPER_CHARGE` | Commit through a straight/limited-turn lane | Shoulder set, facing axis and lane marker; step aside, break sight or use machinery | Cannot steer instantly through a sharp turn, pass through hard cover or hit through wall |
| `AF_FORGE_LOCK` | Temporarily jam one eligible door/route segment | Warning light and mechanical sequence; use alternate route or emergency release after expiry | One segment only; no simultaneous lock of all mandatory paths |
| `AF_TEMPERED_HIDE` | Defensive armor state trading speed for resilience | Visible heat shimmer/stance; disengage or wait out state | Explicit expiry and mobility trade; never hidden invulnerability |

The Breaker is not a robot/furnace. Character movement must sell weight, foot planting and turn commitment. The controller chooses between one space-control action, one committed attack opportunity or defensive recovery—not an uncounterable chain.

## 6. Survivor counterplay and cover logic

- Hard cover is authored as a server-known tagged volume or validated geometry group.
- Breaker attacks specify which cover class blocks them; small props, glass panels and open railings do not count.
- The Survivor should see cover feedback only when their character is actually behind valid cover.
- Grounding Blow affects a bounded surface region and has a visible boundary.
- Ripper Charge respects corridor width, collision and turn rate; do not let it snap around corners.
- Route lock has a clear expiry and cannot trap the Survivor on the wrong side of the only route.
- Interactions can be interrupted by attack under the approved combat state contract; the last committed repair stage remains durable.

## 7. Resources and buildables

| Region | Resource role | Guarantee |
|---|---|---|
| Receiving Yard | `ITEM_SCRAP`, `ITEM_METAL`, basic supplies | Safe initial salvage |
| Furnace Hall | `ITEM_ELECTRICAL_COMPONENT`, repair supplies | Main required input path |
| Pump/Cooling Plant | Electrical/repair fallback | Deterministic backup for furnace repair |
| Maintenance Tunnel | `ITEM_REPAIR_KIT`, `ITEM_METAL` | Alternate route and route-clear fallback |
| Control Loft | Optional light-control part | Not required |
| Break Room | Shelter placement / optional medical | Legal zone clear of mandatory lanes |
| Shipping Bay | No unique mandatory part | No structure or pickup blocks route/marker |

Candidate buildables: `BUILDABLE_HEAT_SHIELD_BARRIER`, `BUILDABLE_REINFORCED_COVER`, `BUILDABLE_PORTABLE_WORKLIGHT`. Each KitItemId maps to one BuildableId and RecipeId. Heat shield reduces only eligible ambient heat; reinforced cover has a defined combat tag; worklight improves visibility only. None changes objective requirements.

## 8. Encounter pacing

1. **Receiving Yard:** teach the scale-office clue; Breaker stays outside immediate spawn line.
2. **Furnace approach:** Survivor chooses direct hall or maintenance tunnel; Breaker can threaten a crossing.
3. **Furnace repair:** interaction is broken into stages; Survivor can disengage between stages.
4. **Casting Floor:** Breaker has room to commit to Grounding Blow or Charge; cover and exit lanes are readable.
5. **Shipping route:** Survivor clears freight obstruction; Forge Lock may temporarily alter one route segment.
6. **Gate release:** both objective branches complete; gate state and safe opening visible.
7. **Exit run:** Survivor chooses the shipping apron or maintenance bypass; Breaker gets a final committed opportunity.

## 9. Visual, audio and UI requirements

- Visual grammar: soot charcoal, dark iron, heat-worn steel, concrete, ash and restrained amber emissives.
- Landmarks: furnace stack, crane rail, casting bed, cooling tower, control loft and shipping door.
- Sound: heavy foot contact, chain-hoist ratchet, furnace hum, pressure hiss, metal strain and gate motor. Distinguish attacks from industrial ambience.
- HUD: objective stage, machine state, ambient hazard warning, inventory, extraction readiness and personal escape.
- Breaker UI: ability phase, cooldown/action budget, target lane eligibility and recovery.
- Hazard cue: shape + motion + caption; do not rely on orange color, screen shake or loud sound only.
- Avoid excessive sparks, smoke or bloom that conceal collision edges, cover boundaries or hit telegraphs.

## 10. Greybox and validation

Greybox order: Receiving Yard → Furnace Hall → Casting Floor → Cooling Plant → Shipping Bay → Control Loft → tunnel → shelter.

Measure attack lane visibility, cover consistency, time to exit Grounding Blow, Charge turn/stop behavior, objective-region travel, interaction interruption, vertical-route accessibility and extraction-route integrity.

**Adversarial tests**
- Every attack through each cover class; observed collision matches authored tag.
- Charge tests around all corners, doors and vertical transitions.
- Forge Lock at every eligible segment; never disconnects required graph.
- Steam hazard during every attack state; no unavoidable stacking.
- Remove each resource node; deterministic repair/route-clear fallback.
- Interruption/retry on every repair stage; no duplicated item consumption.
- Extraction blocked until ready; individual escapes resolve independently.

**Definition of design-complete:** complete region graph, industrial state model, objective interactions, resource/recipe fallbacks, ability/counterplay, cover classifications, audio/visual/UI rules, asset inventory and test matrix are specified.

## 11. Codex build order

Build collision-authored greybox and region graph first, then interaction/objective panels, then cover tagging and Breaker attack geometry, then static ambient hazard cycles, then animation/VFX. Do not polish smoke/fire before verifying the hitboxes and route graph.

**Related authority:** [[Games/Project 001 - Ruined Season/Design/Maps/04 - Ashglass Foundry Map Specification]] · [[Art/Threat Bibles/Breaker — Threat and Character Art Bible]] · [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]]


## Shared asset production inventory

See [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Environment, Prop, Audio and VFX Asset Inventory]] for the full environment modular kit, landmark, objective prop, world-state variant, audio, VFX, HUD icon, LOD/streaming and provenance checklist for this map.


## Optional activities and lore

The complete non-blocking optional task steps, risk/reward, failure behavior and InteractionIds are defined in [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Optional Activities, Lore and Risk-Reward Registry]]. Every optional task remains outside the extraction dependency graph.


## 12. Platform research integration — collision authority and network ownership

- Freight clearance, chain hoist and shipping gate are discrete server-owned objective states. Do not use a free physics pile, client-owned parts or Touched as the proof that the route is cleared.
- Every hard-cover surface must have a server-known collision/cover classification. Decorative mesh, client raycast or a streamed-out prop cannot independently grant cover.
- Steam vents have a server-owned state and fixed/registered hazard footprint. Their visual/audio event can be transient, but the active boundary and expiry are reliable state.
- If a freight or gate assembly genuinely requires dynamic physics, document its PhysicsOwnershipPolicy and assign/validate ownership intentionally; profile latency/jitter before use.
- Test Grounding Blow, Ripper Charge and Forge Lock against authoritative collision proxies in every region; client-local geometry must not change combat/route resolution.

Research authority: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]].


## Eleven-marker Survivor spawn contract — research update

The supported V1 roster is one human controller plus up to eleven Survivors. Each production map therefore requires **exactly eleven unique Survivor spawn markers**; two opening candidates are not a complete production spawn set.

**Proposed code-branch marker namespace:** `AF_SURVIVOR_SPAWN_01` through `AF_SURVIVOR_SPAWN_11`.

**Legacy design candidate IDs:** `AF_SURVIVOR_SPAWN_RECEIVING_A` and `AF_SURVIVOR_SPAWN_RECEIVING_B`. A versioned migration may map these to `AF_SURVIVOR_SPAWN_01` and `AF_SURVIVOR_SPAWN_02` respectively, but this alias mapping is provisional until the manifest/authoring contract is approved. Do not silently delete or rename stable IDs.

The current Studio prototype places all eleven spawn markers within the first region using a shared offset ring. This is an authoring placeholder, not approved final geometry. Validate every spawn's floor support, collision clearance, pairwise separation, camera/orientation, opening protection and egress route in Studio. Test all eleven positions in 1v1, then all eleven simultaneously at maximum roster.

The current MapLoader branch sorts markers by name and assigns the first Survivor to `_01`; the other ten positions are not exercised by minimum-roster runtime selection. Production spawn selection must use a server-generated, reproducible per-match spawn plan: choose one of eleven for a single Survivor and N unique positions for N Survivors. Never trust a client-selected marker. Record the plan so a failed spawn can be reproduced.

Research authority: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].


## 14. Current greybox generator defect — extraction marker placement

The current generator moves the ExtractionPoints child to the last region in the `regions` array. For Ashglass Foundry that is `AF_BREAK_ROOM_SHELTER`, while `AF_EXTRACTION_READY` and the authored exit are in `AF_SHIPPING_BAY`. This is a confirmed source-level placement defect. The generator must use an explicit `extractionRegionId = AF_SHIPPING_BAY` and validate it against the final objective's region. Do not review a marker in the break room as intended extraction. The straight center-to-center strips do not yet test furnace/casting/cooling/maintenance loops, control loft ramps, heavy cover or shipping gate clearance. See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]].


## Environmental Threat runtime parity research

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Threat Ability Phase, Effect Routing and Counterplay Parity Research Delta]]. Tempest actions need region-state transitions owned by MapHazardService and an explicit resolution for Structural Shock's Shelter route; structural state and route/debris state may need coordinated owners. Per-ability phase eligibility must align with Active/Escalation/FinalObjective; keep a high-ground route and shelter invariant.

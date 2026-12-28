# Map Specification — Ashglass Foundry

**MapId:** AshglassFoundry  
**Project:** Ruined Season · V1  
**Pillar:** Monster survival  
**Controller:** The Breaker (human-controlled hunter)  
**Status:** New V1 map design proposal; scope roster accepted, details untested

## 1. Player promise

The Survivor crosses an abandoned glass-and-metal foundry where heat, machinery and heavy structures create dangerous spaces. The Breaker is a physically imposing hunter who commits to high-impact actions and punishes predictable routes. The Survivor survives by reading attack lanes, using industrial cover, restoring control systems and selecting a safe shipping route.

This map is about **commitment, timing and spatial discipline**. It must not become an environmental-disaster mode; ambient machinery hazards remain static or locally authored map hazards rather than a second player-controlled disaster system.

## 2. Region plan

| RegionId | Purpose | Design function |
|---|---|---|
| AF_RECEIVING_YARD | Arrival and salvage | Wide landmarked opening area |
| AF_FURNACE_HALL | Required industrial system | High exposure; readable heat boundaries |
| AF_CASTING_FLOOR | Threat encounter arena | Cover islands, marked attack lanes |
| AF_PUMP_COOLING_PLANT | Utility and alternate route | Restoration controls and cooling route |
| AF_MAINTENANCE_TUNNEL | Protected bypass | Narrow alternate route with clear exits |
| AF_CONTROL_LOFT | Required control access | Elevated route; no mandatory vertical skill gate |
| AF_SHIPPING_BAY | Exit route and staging | Main gate mechanism and extraction approach |
| AF_BREAK_ROOM_SHELTER | Regroup | Temporary shelter location outside mandatory lanes |

Every required objective region is reachable without a precision jump or a specific Survivor character ability. Heavy machinery provides cover but cannot be used to seal every route.

## 3. Spawn plan

- Survivor candidate starts in the Receiving Yard near a simple visual orientation marker.
- Breaker start is inside a separate furnace-side staging pocket with no straight-line spawn charge.
- All moving machinery/steam/heat hazards are inactive or safely telegraphed during opening orientation.
- Spawn and first-objective volumes are protected from Grounding Blow/Forge Lock and from buildable obstruction.
- Suggested markers: AF_SURVIVOR_SPAWN_RECEIVING_A, AF_SURVIVOR_SPAWN_RECEIVING_B, AF_BREAKER_START_FURNACE, AF_EXTRACTION_MARKER_01.

## 4. Required objective graph

| ObjectiveId | Objective | Dependencies | Solo requirement | Design notes |
|---|---|---|---|---|
| AF_LOCATE_CONTROL_STATION | Locate the control station and safe access | None | One Survivor | Landmark-based discovery; no random key |
| AF_STABILIZE_FURNACE | Stabilize the primary furnace controls | AF_LOCATE_CONTROL_STATION | One Survivor | Can be completed by one Survivor with deterministic parts |
| AF_CLEAR_SHIPPING_ROUTE | Clear/open the shipping route | AF_LOCATE_CONTROL_STATION | One Survivor | A second independent task; can be done sequentially |
| AF_RELEASE_SHIPPING_GATE | Release the outbound gate | AF_STABILIZE_FURNACE and AF_CLEAR_SHIPPING_ROUTE | One Survivor | Required gate unlock |
| AF_EXTRACTION_READY | Extraction readiness | AF_RELEASE_SHIPPING_GATE | Individual escape handled separately | Activates final exit marker |

Optional:
- AF_RESTORE_SAFETY_LIGHTS — improves navigation and reduces ambient uncertainty.
- AF_RECOVER_SHIFT_RECORDS — optional story/contribution content.

The two independent tasks are not concurrent requirements. A one-Survivor match can complete them in either order. RequiredPlayers=1 for every required objective.

## 5. The Breaker: proposed threat kit

| AbilityId | Function | Warning | Survivor counterplay | Hard limit |
|---|---|---|---|---|
| AF_GROUNDING_BLOW | Heavy ground impact in a bounded nearby area | Foot plant, raised arms and marked impact cue | Leave the marked radius or use hard cover | Strong recovery after miss; no repeated stun chain |
| AF_RIPPER_CHARGE | Committed line-of-sight rush | Shoulder set, audible rev and visible lane | Step off the lane, break sight or use machinery cover | Cannot steer instantly through sharp turns; recovery after collision/miss |
| AF_FORGE_LOCK | Temporarily jams one registered door/route segment | Warning light and mechanical locking sequence | Use the alternate route or interact with emergency release after the lock expires | Cannot close all mandatory paths or extraction |
| AF_TEMPERED_HIDE | Brief defensive tempering/armor state trading speed for resilience | Glow/heat shimmer and clear state cue | Disengage, route around or wait out the state | No hidden invulnerability; reduced mobility and explicit expiry |

The Breaker kit must be distinct from Warden stealth/sensory play and Bellman misdirection. Its strength is readable, high-commitment pressure.

## 6. Resources and structures

Resource allocation:
- Receiving Yard: scrap/metal and basic salvage.
- Furnace Hall: electrical/fuel components behind high-risk but counter-readable access.
- Pump/Cooling Plant: repair components and deterministic alternate power materials.
- Maintenance Tunnel: secondary supplies, never a single required drop.
- Control Loft: optional safety-light controls.
- Break Room: shelter placement.

Candidate structures: BUILDABLE_HEAT_SHIELD_BARRIER and BUILDABLE_REINFORCED_COVER. BUILDABLE_PORTABLE_WORKLIGHT is reserved for Rookery Fairgrounds in the shared catalog. Separate KitItemId, BuildableId and RecipeId definitions are required. No structure may block objective or extraction path volumes.

Ambient hazards such as steam release or hot-floor segments should have a distinct, predictable warning grammar and should not stack into unavoidable damage with Breaker abilities. The Breaker does not directly trigger instant environmental damage on arbitrary client-provided coordinates.

## 7. Extraction

AF_EXTRACTION_READY enables AF_EXTRACTION_MARKER_01. Each Survivor's escape is independently committed by the server. Completing the gate objective is not equivalent to an individual escape.

## 8. Solo 1v1 tests

- One Survivor can locate the control station, stabilize the furnace, clear the route, release the gate and escape sequentially.
- One Breaker creates pressure without requiring a second threat or group-only combo.
- Grounding Blow and Ripper Charge are clearly telegraphed and avoidable.
- Forge Lock leaves a viable alternate path at every point.
- Ambient heat/steam never compounds with attacks into unavoidable spawn deaths.
- The required-resource route has a deterministic fallback if one cache is missing/unreachable.

## 9. Validation and unresolved values

Greybox tests must measure attack-lane readability, heavy-attack response windows, cover effectiveness, vertical-route accessibility, objective-region path times, shelter value and whether the Breaker can camp without risk. Exact dimensions, elevation, geometry, spawn coordinates, machine model list, item/recipe quantities, attack cooldowns/ranges/damage, heat exposure, extraction presentation, audio/VFX timing and MapVersion remain TBD.

**Status:** design-only; no map assets or runtime template exist. Existing MapLoader does not recognize AshglassFoundry.

## Owning Threat art bible
[[Art/Threat Bibles/Breaker — Threat and Character Art Bible]] — heavy silhouette, committed attack poses, impact/charge telegraphs, materials, animation, VFX/audio and Roblox production requirements.

## Codex gameplay implementation handoff

The complete map-specific gameplay loops, mechanics, controller counterplay, HUD/accessibility requirements, shared runtime rules and phased Codex execution prompts are maintained in [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]]. This handoff supplements this map's region/objective/ability specification; it does not mark the map runtime-ready.


## Complete gameplay blueprint and interaction registry

- [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints/04 - Ashglass Foundry Complete Gameplay Blueprint]] — complete gameplay, area layout, objective steps, controller counterplay, resources, HUD/audio direction, greybox and map-specific QA.
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Interaction and World-State Registry]] — stable InteractionIds, world-state commit rules and placement-zone definitions.
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Gameplay Cohesion and Codex Build Standard]] — shared objective, inventory, routing, streaming and acceptance contracts.


**Shared production inventory:** [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Environment, Prop, Audio and VFX Asset Inventory]].


**Current platform research:** [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]] — streaming-aware interaction, server physics ownership, network reliability and accessibility requirements apply to this map.


## Eleven-marker Survivor spawn contract — research update

The supported V1 roster is one human controller plus up to eleven Survivors. Each production map therefore requires **exactly eleven unique Survivor spawn markers**; two opening candidates are not a complete production spawn set.

**Proposed code-branch marker namespace:** `AF_SURVIVOR_SPAWN_01` through `AF_SURVIVOR_SPAWN_11`.

**Legacy design candidate IDs:** `AF_SURVIVOR_SPAWN_RECEIVING_A` and `AF_SURVIVOR_SPAWN_RECEIVING_B`. A versioned migration may map these to `AF_SURVIVOR_SPAWN_01` and `AF_SURVIVOR_SPAWN_02` respectively, but this alias mapping is provisional until the manifest/authoring contract is approved. Do not silently delete or rename stable IDs.

The current Studio prototype places all eleven spawn markers within the first region using a shared offset ring. This is an authoring placeholder, not approved final geometry. Validate every spawn's floor support, collision clearance, pairwise separation, camera/orientation, opening protection and egress route in Studio. Test all eleven positions in 1v1, then all eleven simultaneously at maximum roster.

The current MapLoader branch sorts markers by name and assigns the first Survivor to `_01`; the other ten positions are not exercised by minimum-roster runtime selection. Production spawn selection must use a server-generated, reproducible per-match spawn plan: choose one of eleven for a single Survivor and N unique positions for N Survivors. Never trust a client-selected marker. Record the plan so a failed spawn can be reproduced.

Research authority: [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].

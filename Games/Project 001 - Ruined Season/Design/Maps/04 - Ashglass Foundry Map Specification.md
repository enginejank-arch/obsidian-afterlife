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

Candidate structures: BUILDABLE_HEAT_SHIELD_BARRIER, BUILDABLE_REINFORCED_COVER and BUILDABLE_PORTABLE_WORKLIGHT. Separate KitItemId, BuildableId and RecipeId definitions are required. No structure may block objective or extraction path volumes.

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

**Implementation status (updated 2026-12-28):** canonical five-map manifest catalog/compiler and MapLoader template contract are now authored in draft Afterlife PRs #70/#72. This remains design-only and prototype-only: no approved production map template, imported production asset pack, Studio inspection or RuntimeReady status exists.

## Owning Threat art bible
[[Art/Threat Bibles/Breaker — Threat and Character Art Bible]] — heavy silhouette, committed attack poses, impact/charge telegraphs, materials, animation, VFX/audio and Roblox production requirements.


## Implementation evidence — canonical world references (2026-12-28)

- MapId: CinderlineRidge.
- Controller mode: EmbodiedHunter; authored start/anchor identity: AF_BREAKER_START_FURNACE.
- Survivor spawn identities: AshglassFoundry_SURVIVOR_SPAWN_01 through AshglassFoundry_SURVIVOR_SPAWN_11 (exact eleven-name set).
- ProtectedVolumes identities: AF_SPAWN_PROTECTION_VOLUME, AF_FIRST_OBJECTIVE_PROTECTION_VOLUME.
- Objective interaction identities: INT_AF_CONTROL_STATION, INT_AF_FURNACE_STABILIZE, INT_AF_CLEAR_SHIPPING, INT_AF_SHIPPING_GATE, INT_AF_SAFETY_LIGHTS, INT_AF_SHIFT_RECORDS.
- Extraction marker identity: AF_EXTRACTION_MARKER_01.
- Resource node identities: AF_NODE_WOOD_01, AF_NODE_SCRAP_01, AF_NODE_METAL_01, AF_NODE_CLOTH_01, AF_NODE_MEDICAL_01, AF_NODE_ELECTRICAL_01, AF_NODE_FUEL_01.
- Shelter zone identities: AF_SHELTER_BREAKROOM, AF_SHELTER_CONTROL.
- Hazard identities: AF_FURNACE_PERIMETER, AF_SHIPPING_BREACH_FIELD.
- Threat ability identities: AF_GROUNDING_BLOW, AF_RIPPER_CHARGE, AF_FORGE_LOCK, AF_TEMPERED_HIDE.
- MapVersion remains TBD and must match MapCatalog; no production version is approved.

The interaction compiler projection is source-authored, but RequiredProgress, ProgressAmount, MaxDistance and CooldownSeconds remain unset until owner approval. Resource/Crafting/Shelter bindings remain subject to shared catalog reconciliation. The generated ProtectedVolumes are prototype-only and do not implement safe-zone effects. No physical model, collision/traversal, streaming, accessibility, playtest or Studio evidence is claimed. RuntimeReady remains false.

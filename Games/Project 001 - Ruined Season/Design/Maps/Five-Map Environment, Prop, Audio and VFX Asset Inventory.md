# Ruined Season — Five-Map Environment, Prop, Audio and VFX Asset Inventory

**Scope:** V1 map environments and gameplay presentation only  
**Status:** Production inventory / Codex asset-authoring handoff; assets not yet created or approved  
**Source:** Five Complete Gameplay Blueprints, five Threat Art Bibles, Ruined Season Art Direction Bible and Material Palette/Damage-State Mapping.

## 1. Asset production rules

Every asset must have:
- stable internal asset key and owning MapId;
- source project path and version;
- author/source, license/permission and provenance record;
- intended gameplay state(s) and whether it is visual-only or gameplay-relevant;
- collision/interaction classification;
- LOD/streaming treatment and mobile budget;
- texture/material/mesh dependencies;
- thumbnail and in-engine preview;
- approval state and real Roblox asset ID only after an actual upload.

Do not invent Roblox asset IDs. Do not use unreviewed Toolbox models, copied recognizable IP, licensed music or unknown external assets. Build a cohesive authored modular kit. Any free model/source asset must be checked for embedded scripts, licensing and provenance before use.

**Gameplay/visual separation:** decorative geometry never grants cover, blocks a route, triggers damage, changes objective state or indicates hazard state unless its server-owned collision/marker/state contract explicitly says so. Use simple collision proxies and authored gameplay volumes where needed.

**Naming convention proposal:** `RS_<MapId>_<Category>_<AssetName>_V001`. Keep asset keys stable; version a revised asset instead of silently replacing a production reference.

## 2. Shared V1 asset families

Every map needs:
- terrain/ground material kit and edge/cliff/transition pieces;
- modular wall, door, window, roof, floor and trim pieces;
- 6–8 region landmarks with silhouette distinction at distance;
- sign/map-board kit with readable text/icons;
- objective station prop kits and separate interaction markers;
- resource cache/pickup props with active/empty state;
- buildable preview/placed/damaged states;
- extraction marker and its ready/inactive/active presentation;
- threat/controller tell effects, active effects and recovery states;
- surface footsteps and ambience loops;
- map HUD icon family and region-map art;
- distant landmark LODs and simplified collision geometry;
- reduced-effects and audio-caption alternatives for critical cues.

## 3. The Hollow Forest asset inventory

**Environment kit**
- forest ground, leaf litter, damp soil, moss, stones, roots, fallen logs and creek-bed pieces;
- modular mixed woodland tree set with silhouette variation and controlled branch density;
- ranger spur, trail markers, survey stakes, snapped utility poles/cables and forestry equipment;
- research facility exterior kit: service annex, loading door, roofline, utility duct, windows and emergency lights;
- interior kit: corridor, power room, radio room, records hall, maintenance loop and underground service/archive pieces;
- shelter clearing dressing and extraction-road/cable-clearing pieces.

**Gameplay props**
- ranger map board and clue placards;
- survey marker set and service hatch;
- auxiliary generator, breaker cabinet and electrical/facility component sockets;
- relay cable spool, antenna mast, calibration panel and exterior beacon;
- Root Snare model with inactive/armed/triggered/disarmed states;
- noise decoy pickup and emitter placement preview/active/expired states;
- optional research sample and archive ledger.

**State variants**
- facility lights Off / Flicker / Powered;
- generator Unrepaired / Repairing / Powered;
- radio relay Unprepared / Connected / Calibrating / Ready / Signal Active;
- service hatch Sealed / Discovered / Open;
- trap Hidden-Readable / Armed / Triggered / Disarmed / Expired.

**VFX/audio**
- trace evidence: brief footprints/branch disturbance/surface evidence with expiry;
- forest wind, canopy movement, creek, leaf/stone/wood footsteps, branch snap, distant wildlife ambience;
- facility electrical hum, generator startup, relay confirmation, antenna movement;
- Warden Scent Trace/Howl/Pounce/Snare/Shadow Step tells and recoveries;
- decoy sound signature must be distinct from real player audio.

**Optional narrative art:** ranger shift notes, survey photographs, damaged research signage and a nonessential archive record. Lore props never contain mandatory item paths.

## 4. Rookery Fairgrounds asset inventory

**Environment kit**
- ticket arch, box-office modules, queue rails, midway stall kit, bunting, paper litter, light strings and faded signage;
- carousel platform/spokes/horse silhouettes and grandstand seating;
- mirror pavilion frame and modular mirror panels with controlled reflection treatment;
- service yard generator shed, maintenance tunnel, gatehouse and vehicle perimeter gate;
- first-aid pavilion and operator/staff spaces.

**Gameplay props**
- fairground map board, staff board, maintenance hatch;
- generator, breaker panel, electrical component socket and power-state lamps;
- counterweight lock, winch, emergency release and gate-open limit marker;
- rescue signal post and powered beacon/siren;
- registered lure sockets with active/inactive marker;
- optional public-light control, sound board and incident ledger.

**State variants**
- generator Off / Repairing / Powered;
- attraction route Normal / Warning / Reversed-or-Stalled / Recovered;
- lure Inactive / Preparing / Active / Expired;
- gate Locked / Releasing / Open;
- rescue beacon Off / Testing / Active.

**VFX/audio**
- restrained fairground ambience: wind through canvas, paper, distant motor, carousel chain, generator hum and gate machinery;
- Bellman signature tolling instrument sound;
- lure audio signature paired with a consistent light/reflection cue;
- Mirror Pavilion visual distortions must not fabricate a real player silhouette or obscure collision;
- Showtime lane/spotlight warning; Ride Reversal mechanical warning and recovery.

**Optional narrative art:** incident ledger, staff notices, ride maintenance tags and faded event posters. Do not introduce a new clown/jester iconography or copy a recognizable carnival horror franchise.

## 5. Ashglass Foundry asset inventory

**Environment kit**
- receiving yard rails, scale office, freight stacks, concrete pads and cullet piles;
- furnace stack, insulated walls, catwalks, guardrails, pipe banks, glass feed lines and pressure gauges;
- casting beds, conveyor islands, crane rails and hard-cover machinery blocks;
- pump/cooling plant, maintenance tunnel, control loft, shipping bay, loading doors and break room.

**Gameplay props**
- shift board/control schematic;
- furnace control panel, isolation lever, electrical component socket, cooling bypass and stable-state gauge;
- chain-hoist console, freight lock, obstruction proxy and marked safe bay;
- shipping gate motor, safety latch, manual release and open-limit sensor;
- steam vent model with separate warning/active/recovery state;
- hard-cover tags/volumes for validated cover classes.

**State variants**
- furnace Offline / Diagnosed / Isolated / Repairing / Stable;
- cooling loop Offline / Priming / Flowing / Stable;
- freight route Blocked / Hoist Ready / Clearing / Open;
- gate Locked / Powered / Opening / Open;
- steam vent Idle / Warning / Venting / Cooldown;
- Breaker Tempered Hide visible state and recovery.

**VFX/audio**
- furnace glow only when tied to its actual state; no decorative glow that implies a damaging heat boundary;
- metal strain, chain ratchet, furnace hum, cooling pump, pressure hiss, glass/cullet impacts and freight movement;
- Grounding Blow load/impact/recovery, Ripper Charge lane and movement, Forge Lock route marker and Tempered Hide cue;
- avoid excessive sparks, bloom and camera shake that hide hitboxes or cover edges.

**Optional narrative art:** shift logs, maintenance annotations, safety notices and damaged production records. These can reveal industrial history but do not create mandatory key items.

## 6. The Forgotten Valley asset inventory

**Environment kit**
- residential street modules, town square, storefronts, water tower, bus shelter and civic signs;
- utility yard, transformer/substation, generator, service poles and cables;
- dispatch office, clinic/first-aid rooms, radio mast and emergency supply shelving;
- creek culvert, low bridge, drainage gate, flood corridor and retaining walls;
- switchback mountain road, ridge trail, high-ground school/terrace shelters and underground storm refuge.

**Gameplay props**
- town emergency board and route signage;
- generator fault panel, electrical/fuel sockets, start control and grid-state indicator;
- dispatch radio, relay module, battery/repair socket and test control;
- route obstruction proxy, registered clearance interaction and route-open signage;
- local drainage gate, flood barrier placement marker and shelter pads;
- evacuation supply manifest, beacon and extraction marker.

**State variants**
- storm phase Calm / Forecast / Warning / Active / Receding / Recovered;
- flood Normal / Rising Warning / Active Flow / Receding / Passable;
- grid Powered / Flicker Warning / Interrupted / Backup / Restored;
- structure Stable / Stress Warning / Hazard Zone / Restricted / Cleared;
- route Open / Warned / Hazardous / Temporarily Closed / Recovered;
- evacuation staging Not Ready / Supplies Staged / Beacon Active.

**VFX/audio**
- cloud-front bands, directional rain, flags/foliage wind vectors and bounded mist;
- visible waterline/current edge/debris flow matched to actual collision/passability;
- restrained localized blackout and emergency lighting;
- structural creak/dust/footprint warning with no deceptive collapse animation;
- coherent storm/water/transformer/structure audio and captions;
- reduced-effects versions retain affected region, direction and boundary.

**Optional narrative art:** flood gauge marks, evacuation notices, dispatch records, resident route markings and optional rescue contribution props. No NPC rescue is a mandatory dependency.

## 7. Cinderline Ridge asset inventory

**Environment kit**
- ranger station, briefing porch, fire-weather board, windsocks and radio mast;
- water tank, creek intake, pump station, refill points and service locker;
- authored vegetation/fuel families with clear fuel class bands;
- firebreak endpoints, fixed cleared-ground segments and boundary markers;
- quarry rock shelves, low-vegetation path, salvage rack and service road;
- ridge road switchbacks, timber guardrail, lookout tower, campground shelter and evacuation staging apron.

**Gameplay props**
- ranger board and fire perimeter map;
- pump fault panel, electrical socket, repair point, prime control and water flow indicator;
- registered firebreak segment stations A/B and completed-line confirmation marker;
- ridge obstruction proxy, repair/clear interaction and route-open sign;
- water canister refill and fire suppression kit station;
- eligible fuel-region markers, spot-fire target marker and protected-volume markers;
- lookout beacon and evacuation radio.

**State variants**
- fuel region Unburned / Forecast / Ignition Warned / Burning / Smoldering / Suppressed / Burned Out;
- pump Offline / Repairing / Priming / Restored;
- firebreak Incomplete / Segment A / Segment B / Connected and Verified;
- route Open / Warned / Hazardous / Temporarily Closed / Recovered;
- smoke None / Approaching / Active / Receding;
- extraction Not Ready / Signaled / Active.

**VFX/audio**
- authored fireline segments, ember drift, low-cost flame cards/meshes and smoke-front bands tied to region state;
- wind indicators (flags, grass, windsock, smoke) all agree on direction;
- spot-fire warning patch and countdown, falling-timber projected direction/landing zone;
- water spray/suppression state and fire reduction;
- dry grass/wind, creek, pump motor, ember fall, fire crackle, timber strain, radio signal and captions;
- charred material alone does not indicate active fire or safe ground.

**Optional narrative art:** ranger log, dry-fuel notices, lookout notes, trail closures and campground evacuation board.

## 8. Map HUD, icon and audio asset checklist

Per map create:
- map thumbnail/loading-card art with the correct controller and pillar;
- compact region-map silhouette and 6–8 readable landmark icons;
- objective icons for inspect/repair/clear/activate/escape;
- map-specific controller warnings and ability-state icons;
- item icons for every referenced ItemId and KitItemId;
- resource empty/available feedback;
- route and shelter state icons;
- accessibility captions for every critical cue;
- audio mixer categories and priority rules so warnings are not masked by ambience.

The UI must not need a unique widget implementation per map. Use shared components with map-specific data, icons, labels and controller panels.

## 9. Asset state and implementation handoff

Codex should produce a per-map asset manifest with columns:
`AssetKey`, `MapId`, `Category`, `SourcePath`, `StateVariants`, `CollisionClass`, `CollisionAuthority`, `PhysicsOwnershipPolicy`, `StateAuthority`, `InteractionAnchorKey`, `StreamingPolicy`, `ReplicationClass`, `RevisitBehavior`, `GameplayOwner`, `StreamingGroup`, `LODPolicy`, `Provenance`, `ApprovalState`, `RobloxAssetId`.

**Required values and meanings**
- `CollisionAuthority`: `ServerGameplayProxy`, `ServerWorldCollision`, `ClientPresentationOnly` or `None`.
- `PhysicsOwnershipPolicy`: `AnchoredServer`, `ServerNetworkOwned`, `AutomaticNonCritical` or `ClientCosmeticOnly`.
- `StateAuthority`: owning service plus stable state ID.
- `InteractionAnchorKey`: server marker key associated with the interaction; omit only for purely decorative assets.
- `StreamingPolicy`: Roblox model streaming mode and rationale. Persistent/PersistentPerPlayer requires explicit justification; never use as a map-wide interaction workaround.
- `ReplicationClass`: `CriticalState`, `NearbyPresentation`, `EphemeralEffect` or `ServerOnly`.
- `RevisitBehavior`: current snapshot restore, no replay, or respawn only on match reset.

The collision/physics/replication fields are required for gameplay-relevant moving props and hazard proxies, not just decorative set dressing. Reference [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]].


Before any asset enters a gameplay template:
1. Scan for embedded scripts and unexpected descendants.
2. Verify collision and touch behavior.
3. Verify scale/readability against block-proportioned Survivor and Threat rigs.
4. Verify route and interaction visibility on mobile.
5. Verify state art matches actual server state.
6. Verify memory/draw/instance cost on a representative low-end device.
7. Record source, approval and version.

## 10. Acceptance criteria

- Every gameplay prop can be matched to one stable marker/InteractionId or is clearly decorative.
- Every stateful prop has one authoritative owner and explicit states.
- No decorative visual implies false danger, cover, power, objective completion or safe ground.
- No asset hides a critical telegraph, route landmark, interaction prompt or extraction marker.
- Distant landmarks remain recognizable when detailed regions stream out.
- All critical audio cues have captions/visual alternatives.
- All assets have provenance and no fake Roblox asset IDs.
- Final asset count and performance budgets are measured, not guessed.

**Related authority:** [[Art/Ruined Season Art Direction Bible]] · [[Art/Ruined Season Material Palette and Damage-State Mapping]] · five individual Threat Art Bibles · five Complete Gameplay Blueprints.


## 11. Gameplay asset collision and network ownership metadata

The asset manifest must add the following fields before any gameplay-relevant assembly enters a map template:
- `CollisionAuthority`: ServerGameplayProxy / ServerWorldCollision / ClientPresentationOnly / None.
- `PhysicsOwnershipPolicy`: AnchoredServer / ServerNetworkOwned / AutomaticNonCritical / ClientCosmeticOnly.
- `StateAuthority`: owning service and stable state ID.
- `InteractionAnchorKey`: stable server marker key where a prompt/action applies.
- `StreamingPolicy`: Default / Atomic / Persistent / PersistentPerPlayer, with a written reason for any Persistent choice.
- `ReplicationClass`: CriticalState / NearbyPresentation / EphemeralEffect / ServerOnly.
- `RevisitBehavior`: restore current snapshot / no replay / respawn only on match reset.

No gameplay-critical objective, pickup, damage, route, trap, extraction or hazard result may depend solely on client-owned unanchored physics or Touched. Prefer anchored collision proxies and discrete server-owned transitions. If a dynamic assembly is required, declare the policy and validate its physics/latency behavior. Roblox warns that SetNetworkOwner(nil) may make motion jittery, so do not apply it indiscriminately.


## 11. Spawn-plan fields and physical topology metadata

The production asset/marker manifest should explicitly declare:
- `SpawnMarkerId`, `MapId`, `MapVersion`, `SpawnRole`;
- `SpawnGroup` (e.g. SurvivorOpening or EmbodiedThreatStart);
- `SelectionEligibility` and exclusions/compatibility tags;
- `SpawnPlanRevision` and server-owned deterministic selection policy reference;
- `OpeningProtectionVolumeId` and allowed first-action region;
- `PhysicalClearanceClass`, `GroundingRequirement`, character-footprint clearance and camera/egress review status;
- provenance/approval and test evidence.

The IDs for each map are `HF_SURVIVOR_SPAWN_01..11`, `FV_SURVIVOR_SPAWN_01..11`, `RF_SURVIVOR_SPAWN_01..11`, `AF_SURVIVOR_SPAWN_01..11`, `CR_SURVIVOR_SPAWN_01..11`. The older named A/B IDs remain migration aliases until a versioned approval maps them.

Do not generate spawn positions from one universal ring and call them validated. Prototype offsets are only blockout starting points. Place and review spawn markers individually in actual final topology.

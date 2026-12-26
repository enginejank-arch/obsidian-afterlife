# AFTERLIFE — 3D Interior Modular Prop & Hardware Model Generation Batch 010

**Date:** 26 December 2026  
**Status:** Vault-only model specification; proposed and pending owner review.  
**Destination:** Obsidian vault → Products / Generated Asset Packs  
**Selection basis:** The queued next work in [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]], the approved Art Direction Bible, [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]], Wave 1 Map Kits and Character Performance, and existing map/objective model batches 004–009.  
**Execution boundary:** Documentation only. No mesh files, textures, Roblox instances, scripts, runtime behavior, Studio work, tests, imports or production approval created.

## 1. Selection rationale

The existing catalog already covers exterior landmarks, shelters, resource/pickup silhouettes, objective props, threat presentation, environmental story clusters, route framing and interaction affordances. The next useful model gap is the interior language that makes the Forgotten Valley ranger station and Hollow Forest research outpost feel coherent, plus a shared hardware kit that makes doors, panels, sockets, lights and repair surfaces feel like one authored world.

This batch follows the material library's explicit queue:
1. Modular attachment and pivot convention for doors, panels, sockets, handles, lights and interaction anchors.
2. Map-specific ranger-station and research-outpost interior prop kits.
3. A shared hardware micro-kit.
4. A model-to-state surface/damage matrix for the relevant existing model families.

It does not invent additional objectives, item catalogs, mechanics, interactables, extraction fiction, named survivors or functional station behavior.

## 2. Shared model construction rules

- Primary silhouette and object purpose must remain legible without surface detail.
- Separate visible geometry, optional dressing, collision proxy, attachment points and state presentation.
- All attachment and pivot names in this document are proposed design conventions, not registered production identifiers. Adopt only after owner/technical-art review.
- Decorative furniture and hardware are non-interactive by default. A functional control, pickup, objective or station requires a separately approved catalog record and authoritative service binding.
- Keep interaction surfaces visually distinct from ordinary dressing. Do not add prompt-shaped decals, emissive controls or UI-like markings to inactive props.
- Do not let props obstruct doorway clearance, route width, camera movement, player silhouettes or objective indicators.
- Use the shared material families: weathered timber, painted/bare metal, stained concrete, wet stone, worn fabric, glass, salvaged polymer, organic material and paper.
- Use shape, value and icon/text together for gameplay state. Surface color, rust, water stains and moss are not state indicators.
- Exact dimensions, stud positions, pivot offsets, mesh/part counts, texture resolutions, LOD thresholds and performance budgets remain TBD pending approved scale and technical-art standards.

## 3. Proposed modular attachment and pivot convention

This section establishes a consistent authoring vocabulary for future review. It does not prescribe Roblox implementation details or create runtime attachments.

### 3.1 Proposed common model layers

| Logical group | Purpose | Rule |
|---|---|---|
| Geometry | Primary visible shell and secondary forms | Group by stable material/variant where practical |
| Dressing | Optional nonfunctional detail | Removable without changing gameplay readability |
| Collision | Simple approved collision proxy | Never inferred from decorative geometry |
| Attachments | Named semantic connection points | Neutral anchors only; no gameplay authority |
| Presentation | Optional light/decal/outline mount | State-bound presentation only |
| Metadata | Eventual design ID/schema/version record | Values resolved through approved catalog/manifest |

### 3.2 Proposed semantic anchor vocabulary

| Anchor concept | Intended use | Orientation rule |
|---|---|---|
| Door hinge side | Door leaf assembly reference | Local axis follows approved hinge convention |
| Door handle side | Handle/interaction presentation reference | Faces the intended approach side |
| Panel face | Control/repair panel presentation | Normal faces the service approach |
| Socket face | Cable/power connector dressing | Normal faces the mating component |
| Cable entry | Cable routing start/end reference | Avoid visible cable crossing walkable clearance |
| Light mount | Fixture and optional illumination attachment | Light direction follows approved room-lighting plan |
| Interaction prompt | Shared UI attachment only | Position remains readable and outside occlusion |
| State badge | Shared status icon attachment | Consistent facing and safe space |
| Pivot root | Stable assembly transform reference | Root chosen for predictable placement/rotation |
| Ground contact | Stable placement reference | Contact plane aligns with approved surface |

### 3.3 Assembly rules

- Doors, panels, lids and hinged covers use a stable assembly root separate from the moving leaf/panel pivot.
- Reusable sockets and fittings keep their visual mating faces consistent across variants.
- Cable and conduit dressing must not be treated as functional wiring or power connectivity.
- A model may expose a neutral attachment point, but only the approved gameplay/UI layer may bind a prompt or state indicator.
- Repaired/damaged variants preserve anchor locations unless an approved gameplay contract explicitly requires a different interaction location.
- No numerical pivot offsets or axis conventions are frozen by this proposal.

## 4. Forgotten Valley interior kit

### INT_VAL_RangerStation_CoreInterior

**Role:** Reusable interior shell dressing for the existing ranger-station landmark.  
**Primary read:** A practical public-service interior that has been abandoned during severe weather.  
**Components:** Broad wall/ceiling trim modules, simple floor transition pieces, doorway casing, window trim, a central open circulation area and optional corner dressing.  
**Material language:** Faded timber, stained plaster/concrete, dull painted metal and damp glass.  
**Placement:** Keep the entrance-to-exit route visually obvious and leave the main room center uncluttered.  
**Avoid:** Creating new rooms, secret passages, vault routes or functional safe-zone claims.

### INT_VAL_RangerDesk

**Role:** Large furniture silhouette and story anchor.  
**Components:** Desk shell, broad work surface, one or two drawer masses, optional chair and restrained paper stack.  
**Material language:** Worn timber, faded laminate and dull metal pulls.  
**Avoid:** Tiny legible text, inventory-like arrangements, collectible glow or an implied active interaction.

### INT_VAL_RangerMapBoard

**Role:** Environmental storytelling and map identity.  
**Components:** Broad board, large abstract map shapes, a few paper layers and simple clips.  
**Rule:** Markings are atmospheric placeholders, not live objective routes, player locations, extraction instructions or navigational authority.  
**Avoid:** Exact coordinates, real map data or tiny text as required information.

### INT_VAL_RangerRadioShelf

**Role:** Interior prop cluster that reinforces emergency-response history.  
**Components:** Shelf, one large radio silhouette, handset shape and a few cable loops.  
**Rule:** Decorative by default. Must not resemble the approved emergency communications objective console.  
**Avoid:** Emissive active screens, live signal effects, prompt mounts or an implied repair interaction.

### INT_VAL_RangerStorageWall

**Role:** Organized background storage.  
**Components:** Open/closed cabinet shells, broad labeled bins, coat hooks and optional folded fabric.  
**Rule:** Labels are nonfunctional graphic dressing. Keep contents visually distinct from resource nodes and medical pickups.  
**Avoid:** Resource-like piles, medical emblems or collectible staging.

### INT_VAL_RangerWindowAndStormFrame

**Role:** Exterior weather context visible from inside.  
**Components:** Window frame, optional shutter panel, broad glass plane and optional water-stain treatment.  
**Rule:** Glass/shutter appearance cannot imply breakability, visibility advantage or a route unless separately authored in map collision and gameplay design.

## 5. Hollow Forest research-outpost interior kit

### INT_HFR_ResearchInterior_Core

**Role:** Modular interior dressing for the existing research-outpost landmark.  
**Primary read:** A compact, utilitarian research facility with restrained institutional order disrupted by damp and abandonment.  
**Components:** Wall/ceiling trim modules, floor transition pieces, doorway casing, window trim and optional service alcove dressing.  
**Material language:** Damp painted metal, stained concrete, dark glass, salvaged polymer and restrained warning markings.  
**Avoid:** Adding unapproved underground levels, locked-room progression or new extraction geometry.

### INT_HFR_LabBench

**Role:** Distinct research work-surface silhouette.  
**Components:** Broad bench top, two support masses, optional under-bench storage and neutral equipment silhouettes.  
**Rule:** Decorative equipment does not create a crafting station or imply a recipe catalog.  
**Avoid:** Active UI screens, sample pickup glows or implied player buffs.

### INT_HFR_SampleStorageCabinet

**Role:** Facility story prop and visual organization.  
**Components:** Tall cabinet shell, broad shelf divisions, a few sealed neutral containers and optional glass door.  
**Rule:** Must remain visually distinct from OBJ_HFR_ResearchSampleCase and any approved objective item.  
**Avoid:** Specific specimen contents, biological claims, live hazard cues or interactive handles/prompt framing.

### INT_HFR_EvidenceWall

**Role:** Narrative context for the existing research-evidence cluster.  
**Components:** Broad backing board, a few large paper/photo placeholders, clips and a small shelf.  
**Rule:** No essential objective clue or gameplay instruction depends on small text. Any future clue functionality requires a separate approved record.  
**Avoid:** Live map markers, exact player-location diagrams or glowing targets.

### INT_HFR_InstrumentCart

**Role:** Movable-looking but static dressing silhouette.  
**Components:** Compact cart frame, broad tray, two large instrument housings and simple wheel forms.  
**Rule:** Wheels are visual only unless movement is separately approved. Keep it out of route clearance.  
**Avoid:** Functional medical equipment implications, interactive UI faces or rolling physics assumptions.

### INT_HFR_ServicePanelWall

**Role:** Background facility systems dressing.  
**Components:** Wall-mounted panel shells, cable conduit, large inactive face plates and simple fasteners.  
**Rule:** Decorative panels remain dark/inactive and clearly distinct from approved objective interaction panels.  
**Avoid:** Active status lights, live electrical arcs, prompt-shaped icons or implying that any arbitrary panel can restore facility systems.

### INT_HFR_ObservationWindowFrame

**Role:** Interior/exterior composition and research-facility identity.  
**Components:** Broad frame, restrained mullions and dark glass.  
**Rule:** Do not imply one-way visibility, special vision, breakability or an unapproved passage.

## 6. Shared hardware micro-kit

All hardware pieces are reusable visual details. They do not provide interaction or physics by themselves.

| Model family | Primary silhouette | Material | Constraints |
|---|---|---|---|
| HW_Universal_HingeSet | Two broad hinge leaves and pin | Painted/oxidized metal | No door function implied |
| HW_Universal_HandleSet | Large lever, pull or grip | Dull metal/polymer | Keep readable at mobile scale |
| HW_Universal_BracketSet | L-shaped and flat support plates | Painted/bare metal | No structural strength claim |
| HW_Universal_BoltPlate | Broad plate with sparse fasteners | Metal | Avoid tiny fastener over-detail |
| HW_Universal_CableClamp | Simple loop/strap clamp | Metal/polymer | Cable remains decorative |
| HW_Universal_ConduitElbow | Broad curved conduit segment | Painted metal/polymer | No electrical connectivity implied |
| HW_Universal_PowerSocketShell | Large socket face and outer housing | Polymer/metal | Decorative unless separately registered |
| HW_Universal_ServiceLatch | Broad latch silhouette | Metal | No lock/access rule implied |
| HW_Universal_LampBracket | Fixture support and mounting plate | Metal | Illumination owned by separate presentation setup |
| HW_Universal_PatchPlate | Flat repair patch with broad edge | Metal | Repaired appearance only when state-bound |
| HW_Universal_FabricTie | Wide strap/tie form | Fabric | No restraint or gameplay effect |
| HW_Universal_WeatherSeal | Broad gasket/seal strip | Rubber/polymer | No waterproofing statistic implied |

### Hardware variation rules

- Reuse a small family of sizes and finishes after scale approval; do not create a unique mesh for every door or panel.
- Keep hardware subordinate to the host object's primary silhouette.
- Prefer broad readable shapes over dense bolts, teeth, threads or tiny labels.
- Weathering belongs to the shared material library, not unique per-instance gameplay state.
- Hardware cannot imply structural durability, lock status, electrical connectivity or interaction validity.

## 7. Model-to-state and damage presentation matrix

This matrix limits which visual states are appropriate for the model families already proposed. It does not assert that every system supports every state.

| Model family | Baseline | Worn | Damaged | Critical | Repaired | Disabled | Destroyed dressing |
|---|---|---|---|---|---|---|---|
| Ranger-station interior dressing | Yes | Yes | Selective | No by default | Selective patch detail | Static only | Optional nonblocking set |
| Ranger desk/map/radio props | Yes | Yes | Selective | No by default | Optional | Static/non-emissive | Optional dressing |
| Research interior shell | Yes | Yes | Selective | Only if system supports | Selective | State-bound only for functional object | Optional nonblocking set |
| Lab bench/storage/evidence props | Yes | Yes | Selective | No by default | Optional | Static only | Optional dressing |
| Service panel wall dressing | Yes | Yes | Selective | Only for registered functional panel | State-bound | State-bound if functional | Optional nonfunctional dressing |
| Shared hardware kit | Yes | Yes | Selective | No standalone critical state | Patch/replace variant | N/A | No standalone wreckage |
| Doors and window frames | Yes | Yes | Selective | Only if supported by object contract | State-bound | State-bound if functional | Map-approved only |
| Existing objective props | Per source contract | Per source contract | Per source contract | Only if supported | Only if supported | Per source contract | Never infer from dressing |

**State semantics**
- Baseline/worn/damaged/critical/repaired/disabled/destroyed follow the shared material library's definitions.
- Damaged surfaces preserve identity and approved interaction locations.
- Repaired appearance is shown only when authoritative state confirms repair.
- Disabled is not equivalent to completed.
- Destroyed dressing is non-interactive, map-cleared and not a universal runtime destruction promise.
- Weathering never communicates availability, hazard, objective progress or player ownership.

## 8. Mobile, streaming and performance handoff

- Interior kits should be assembled from a small number of large forms with optional secondary dressing.
- Low-quality variants preserve room identity, doorway read, large furniture silhouette and key route clearance.
- Omit small paper scraps, tiny fasteners, minor instrument detail and optional clutter first.
- Use broad, restrained glass surfaces; avoid layered transparency and dense reflections.
- Keep distant/interior props from creating new streaming-critical gameplay references.
- Any real interaction target must resolve through approved server-owned identity/state and remain valid independently of decorative prop streaming.
- No numerical memory, draw-call, triangle, texture or LOD budgets are assigned here.

## 9. Future prototype acceptance checklist

- [ ] Ranger-station interior reads as Forgotten Valley and remains distinct from objective communications/power stations.
- [ ] Research interior reads as Hollow Forest and remains distinct from objective sample cases and active control panels.
- [ ] Doorways, circulation and objective approach space remain unobstructed.
- [ ] Decorative props do not resemble pickups, resource nodes, shelter stations or live objectives.
- [ ] Shared hardware remains subordinate and readable at phone scale.
- [ ] Proposed anchors/pivots are validated against the approved model hierarchy and rig/assembly conventions.
- [ ] Damage/repaired/disabled visuals map only to states supported by the relevant authoritative contract.
- [ ] Grayscale, low-brightness, reduced-motion and low-graphics variants preserve meaning.
- [ ] Streaming and performance are measured on an approved device matrix.
- [ ] Asset provenance, naming, registry and owner approval are recorded.

These are future gates, not tests performed by this batch.

## 10. Source alignment and unresolved decisions

**Sources**
- [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]]
- [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]]
- [[Art/AFTERLIFE Wave A Individual Model Design Sheets]]
- [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]]
- [[Research/AFTERLIFE Wave 1 Generated Asset Pack 03 - Map Kits and Character Performance]]
- [[Architecture/Map Manifest and Objective Graph Design]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Environment Landmark Model Generation Batch 005]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Shelter and Objective Prop Model Generation Batch 006]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Resource Crafting and Survivor Equipment Model Generation Batch 007]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Environmental Hazard and Threat Effect Model Generation Batch 008]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Environmental Storytelling Route Framing and Interaction Affordance Model Generation Batch 009]]

**Unresolved**
- Final interior floorplans, map dimensions, coordinates and doorway clearances.
- Approved model hierarchy, pivot axes, attachment naming and asset registry.
- Which interior panels/props, if any, become functional V1 interactables.
- Final lighting values, glass treatment and device-specific budgets.
- Owner review, asset provenance and production authorization.

## 11. Status

- [x] Interior prop families proposed for the existing ranger station and research outpost.
- [x] Shared hardware micro-kit specified.
- [x] Modular attachment/pivot vocabulary documented as a proposal.
- [x] Damage-state applicability matrix added.
- [x] Mobile, streaming and non-interactive dressing safeguards recorded.
- [ ] Owner approval of the model families and conventions.
- [ ] Final floorplans, scale and collision standards approved.
- [ ] Asset registry and technical-art budgets approved.
- [ ] Mesh/texture creation separately authorized.
- [ ] Roblox import and prototype validation separately authorized.

**AFTERLIFE — Every room remembers. Every fitting belongs. No prop tells a gameplay lie.**

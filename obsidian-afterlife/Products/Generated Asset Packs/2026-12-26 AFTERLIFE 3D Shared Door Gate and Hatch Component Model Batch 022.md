# AFTERLIFE — 3D Shared Door, Gate and Hatch Component Model Batch 022

**Date:** 26 December 2026  
**Status:** Vault-only model specification; proposed and pending owner review.  
**Destination:** Obsidian vault → Products / Generated Asset Packs  
**Selection basis:** Explicit queued model family in [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]], coordinated with shared hardware and attachment conventions in Batch 010.  
**Execution boundary:** Written specifications only. No mesh files, textures, Roblox instances, scripts, runtime behavior, Studio work, tests, imports or production approval created.

## 1. Selection rationale and scope

This batch defines a reusable visual family for ordinary doors, perimeter gates and service hatches. Its purpose is to make access geometry legible and visually consistent across Forgotten Valley and Hollow Forest without inventing routes, locks, interactions, destructibility, access rules or gameplay states.

Shared principles:
- Distinguish fixed frame, moving leaf/panel, hardware and optional dressing.
- Provide consistent closed, open and selectively partially-open silhouettes only where an approved map/object contract uses them.
- Reuse dimensions and hardware variants after scale standards are approved.
- Preserve readability at player-camera distance and on mobile screens.
- A visually open aperture is not proof of traversal; a closed-looking object is not proof of a gameplay barrier.

**Out of scope:** new map routes, vaulting/climbing, lockpicking, keys, door health, breach mechanics, powered access, sound propagation, physics simulation, network ownership, animation implementation, interaction prompts and collision/navigation authoring.

## 2. Shared construction and naming proposal

Proposed IDs are design labels, not registered production identifiers.

| Layer | Responsibility | Authoring rule |
|---|---|---|
| Frame | Fixed jambs, lintel, sill or mounting rim | Stable across leaf variants |
| Leaf/panel | Main moving visual mass | Own silhouette and pivot reference |
| Hardware | Hinges, handles, latch plates, braces | Reuse Batch 010 hardware where suitable |
| Dressing | Weathering, warning plate, trim | Optional; never gameplay-authoritative |
| Collision proxy | Future simplified collision representation | Separate approval and implementation |
| State presentation | Approved open/closed/damaged/repaired variant | Bound only to an authoritative object contract |
| Anchors | Neutral pivot, ground and presentation references | Proposed names only; validate before adoption |

### 2.1 Proposed semantic anchors

| Anchor | Purpose |
|---|---|
| Root | Stable assembly placement reference |
| GroundContact | Frame placement reference |
| LeafPivot | Moving leaf or panel pivot |
| HingeSide | Hinge alignment reference |
| HandleSide | Handle-side orientation reference |
| LatchSide | Latch alignment reference |
| ApproachFront | Neutral approach-side reference |
| ApproachRear | Opposite-side reference |
| StatePresentation | Optional mount for separately-owned state graphics |

These labels do not freeze axis direction, numeric offsets, attachment APIs or runtime behavior. Technical-art review must reconcile them with the approved asset hierarchy.

## 3. Shared door component families

### DOOR_UNI_SolidUtilitySingle
**Role:** General-purpose solid utility door for service rooms and ordinary building interiors.  
**Silhouette:** One broad rectangular leaf, simple frame, one large handle and restrained hinge forms.  
**Variants:** Plain painted metal, weathered timber-faced metal and neutral institutional finish.  
**State presentation:** Closed and open leaf variants; optional damaged/repaired appearance only where supported.  
**Avoid:** Unique keyholes, readable room names, implied access permissions, glowing controls or decorative bars that resemble a security mechanic.

### DOOR_UNI_DoubleService
**Role:** Wide service opening with two visually distinct leaves.  
**Silhouette:** Paired broad leaves with a strong center seam and consistent frame.  
**Variants:** Symmetric pair and asymmetric pair, subject to map-scale approval.  
**State presentation:** Both closed, one leaf open, both open, and approved damaged dressing.  
**Avoid:** Treating one open leaf as a guaranteed route width; route clearance belongs to map collision/navigation data.

### DOOR_VAL_WeatheredResidential
**Map scope:** Forgotten Valley.  
**Role:** Domestic and small commercial building door.  
**Silhouette:** Timber or painted composite leaf, simple inset panels and broad weathering bands.  
**Variants:** Faded paint, water-marked lower edge, plain timber and replacement-board appearance.  
**State presentation:** Closed/open silhouettes; damage is dressing only unless a separate contract defines a functional state.  
**Avoid:** Suggesting every home is enterable, creating new interior access, or using damage to imply breachability.

### DOOR_VAL_CivicUtility
**Map scope:** Forgotten Valley.  
**Role:** Public-service, storage and utility-room door.  
**Silhouette:** Sturdy plain leaf, broad push plate or handle, simple frame and limited institutional trim.  
**Variants:** Painted metal, painted timber and flood-stained lower panel.  
**Avoid:** Unapproved emergency-service insignia or implied safe-room status.

### DOOR_HFR_ResearchFacility
**Map scope:** Hollow Forest.  
**Role:** Research-outpost interior and service door.  
**Silhouette:** Flat institutional leaf, strong perimeter frame and restrained inspection-window option.  
**Variants:** Solid panel, narrow dark-glass vision slot and service-grade reinforced face.  
**Avoid:** Access-control screens, keycard mechanics, laboratory hazard claims or one-way visibility advantages.

## 4. Shared gate component families

### GATE_UNI_PerimeterSwing
**Role:** Ordinary perimeter fence gate.  
**Silhouette:** One framed leaf with broad vertical or horizontal bars and clear hinge/closing edges.  
**Variants:** Painted metal, oxidized metal and timber-infill.  
**State presentation:** Closed/open variants; optional bent dressing only where approved.  
**Avoid:** Defining a fence boundary, collision barrier, climbable surface or access rule by appearance alone.

### GATE_UNI_DoubleVehicle
**Role:** Wide paired gate for an existing service or vehicle opening.  
**Silhouette:** Two large leaves, obvious center meeting line and robust side posts.  
**Variants:** Barred metal, mesh-infill and solid lower-panel forms.  
**State presentation:** Both closed, one leaf open and both open.  
**Avoid:** Assuming vehicle passage, vehicle physics or a route exists at any placement.

### GATE_VAL_FloodBarrier
**Map scope:** Forgotten Valley.  
**Role:** Visual gate language for existing flood-control or drainage infrastructure.  
**Silhouette:** Heavy framed gate with broad cross-members and a simple industrial outline.  
**Variants:** Painted metal, sediment-stained metal and restrained corrosion.  
**Avoid:** Claiming water-tightness, flood-control functionality, water-level control or a live hazard state.

### GATE_HFR_ResearchFence
**Map scope:** Hollow Forest.  
**Role:** Research-outpost perimeter dressing at already-authored boundaries.  
**Silhouette:** Modular post-and-panel fence with an identifiable gate leaf.  
**Variants:** Plain mesh, opaque lower panel and weathered institutional finish.  
**Avoid:** Creating a new restricted zone, invisible boundary, security system or route choke point.

## 5. Shared hatch and access-panel component families

### HATCH_UNI_FloorService
**Role:** Floor-mounted service hatch for existing authored floor surfaces.  
**Silhouette:** Broad rectangular or square rim with a clearly separate central lid.  
**Variants:** Flush plate, raised-rim plate and paired-lid form.  
**Avoid:** Suggesting a ladder, crawlspace, drop, hidden room, fall hazard or traversable opening.

### HATCH_UNI_WallInspection
**Role:** Small wall-mounted inspection hatch.  
**Silhouette:** Simple rectangular door with broad frame, visible hinge edge and plain latch.  
**Variants:** Small utility plate, medium service hatch and double-panel form.  
**Avoid:** Implied repair interaction, live wiring, functional access or hidden loot.

### HATCH_UNI_CeilingAccess
**Role:** Ceiling-mounted access panel for existing interior architecture.  
**Silhouette:** Flush or slightly recessed panel with a strong perimeter seam.  
**Variants:** Plain panel, framed panel and reinforced service panel.  
**Avoid:** Implied climb, drop-through, ladder or overhead traversal mechanic.

### HATCH_VAL_DrainageCover
**Map scope:** Forgotten Valley.  
**Role:** Surface dressing for existing drainage infrastructure.  
**Silhouette:** Heavy rectangular or circular cover with large, readable slots or ribs.  
**Variants:** Cast metal, sediment-coated metal and displaced-cover dressing.  
**Avoid:** Functional drainage claims, fall-through gaps, water-flow simulation or collectible-like underglow.

### HATCH_HFR_EquipmentBay
**Map scope:** Hollow Forest.  
**Role:** Exterior or interior equipment-bay access panel.  
**Silhouette:** Broad reinforced rectangular cover with restrained institutional edge details.  
**Variants:** Plain reinforced face, narrow inspection seam and weathered service panel.  
**Avoid:** Active power, containment, specimen storage, hazard or system-control implications.

## 6. State and silhouette rules

These are visual authoring options, not a promise that every object supports every state.

| Visual condition | Door | Gate | Hatch |
|---|---|---|---|
| Closed | Leaf aligned in frame | Leaf aligned with posts | Lid aligned with rim |
| Open | Leaf visibly rotated away from aperture | Leaf visibly rotated away from opening | Lid visibly raised/rotated |
| Partially open | Only where approved and readable | Only where approved and readable | Only where approved and readable |
| Worn | Surface treatment only | Surface treatment only | Surface treatment only |
| Damaged | Separate variant; no assumed function | Separate variant; no assumed function | Separate variant; no assumed function |
| Repaired | Only after authoritative repair state | Only after authoritative repair state | Only after authoritative repair state |
| Destroyed | Not a default family state | Not a default family state | Not a default family state |

Rules:
- State must be recognizable from silhouette first, then supported by value, icon or text where needed.
- Do not rely on color alone to distinguish open and closed.
- A static open model is not proof of valid passage.
- A static closed model is not proof of a server-authoritative block.
- Do not animate, flicker or change state autonomously.
- Damaged, repaired, disabled and destroyed meanings follow the shared state library and owning object contract.
- No generic lock, alarm, access-denied, power or hazard indicator is included in these meshes.

## 7. Material and weathering handoff

Use shared material families and the separate surface library rather than baking every weather condition into unique geometry.

| Surface family | Suitable treatment | Restraint |
|---|---|---|
| Painted metal | Edge wear, broad scratches, faded paint | Avoid dense micro-scratches |
| Oxidized metal | Restrained rust blooms and streaks | Rust does not communicate damage severity |
| Timber | Grain direction, damp lower edge, worn finish | Avoid tiny splinter detail |
| Concrete/masonry | Broad water staining and sediment band | No color-only hazard band |
| Rubber/polymer seals | Matte finish, mild grime | No waterproofing statistic |
| Glass/vision slot | Dark, simple reflection treatment | No one-way vision or dense transparency |

Surface treatment should be reusable and non-gameplay, and may later reference the shared weathering/decal atlas. Do not duplicate a full decal atlas in this batch.

## 8. Scale, modularity and mobile readability

- Exact dimensions, grid increments, pivot offsets, panel thickness, frame widths, collision sizes, LOD thresholds and performance budgets remain TBD.
- Establish standard widths/heights only after map-scale and player-camera conventions are approved.
- Keep frame and leaf separable so the same leaf language can be reused with map-specific frames.
- Prefer broad construction forms over dense bolts, slats, mesh wires or tiny labels.
- Preserve a clear negative-space opening in open variants.
- Keep handles and hinges subordinate at normal camera distance.
- Low-detail variants preserve frame outline, leaf angle and open/closed read first.
- Remove optional labels, fasteners, glass reflections and minor trim before primary silhouette detail.
- Geometry, collision and navigation are independently authored and reviewed.

## 9. Placement and integration safeguards

1. Place only in openings, boundaries and service surfaces already present in approved map layouts.
2. Keep door and gate swings outside critical routes, objective approach space and camera corridors unless the map contract explicitly requires otherwise.
3. Never let a decorative hatch create a false opening or imply a new vertical route.
4. Keep closed/open presentation consistent from both approach directions.
5. Ensure frames do not obscure survivor or Warden silhouettes, objective indicators or threat telegraphs.
6. Reuse approved shared hardware forms from Batch 010; do not create competing hinge/handle conventions.
7. Any functional door, gate or hatch needs a separate catalog entry, authoritative state contract, interaction eligibility and collision/navigation review.
8. Sound, animation, physics or destructibility work is a separate system and approval.

## 10. Prototype acceptance checklist

- [ ] Door, gate and hatch categories are immediately distinguishable at player-camera distance.
- [ ] Closed and open silhouettes remain clear in grayscale and low-brightness conditions.
- [ ] Open variants preserve visible negative space without promising traversal.
- [ ] Shared frame, leaf and hardware proportions remain coherent across map themes.
- [ ] Forgotten Valley variants use restrained flood/weather wear without implying water-control mechanics.
- [ ] Hollow Forest variants feel institutional without implying access-control or containment mechanics.
- [ ] No model introduces a new route, boundary, vault point, ladder, drop or crawlspace.
- [ ] No decorative state is mistaken for authoritative availability, repair, damage or completion.
- [ ] Low-graphics and mobile variants preserve primary silhouette.
- [ ] Collision, navigation, interaction and state ownership are documented separately.
- [ ] Asset IDs, provenance, scale, pivot conventions and owner approval are recorded before production.

These are future review gates; no prototype test has been performed.

## 11. Dependencies and unresolved decisions

**Dependencies**
- [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]]
- [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]]
- [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Interior Modular Prop and Hardware Model Generation Batch 010]]
- [[Architecture/Map Manifest and Objective Graph Design]]

**Unresolved**
- Approved standard door, gate and hatch dimensions.
- Final pivot axes, assembly hierarchy and attachment naming.
- Which, if any, instances are functional V1 objects.
- Map-specific opening locations, swing clearances and collision/navigation behavior.
- Approved material variants, LOD and device budgets.
- Final registry IDs, owner review and production authorization.

## 12. Status

- [x] Shared door component families specified.
- [x] Shared gate component families specified.
- [x] Shared hatch component families specified.
- [x] Open/closed silhouette and state safeguards documented.
- [x] Reuse and integration relationship with Batch 010 recorded.
- [ ] Owner approval and catalog registration.
- [ ] Map scale, dimensions, pivots and collision standards approved.
- [ ] Functional object contracts approved, if applicable.
- [ ] Mesh/texture creation separately authorized.
- [ ] Roblox import and prototype validation separately authorized.

**AFTERLIFE — An opening is a silhouette, not a promise.**

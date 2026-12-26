# AFTERLIFE — 3D Environmental Storytelling, Route-Framing & Interaction-Affordance Model Generation Batch 009

**Date:** 26 December 2026  
**Status:** Design-only model specification and asset-family assembly brief; pending owner review.  
**Destination:** Obsidian vault → Products / Generated Asset Packs  
**Selection basis:** Art/AFTERLIFE Wave B Supporting Model Design Sheets (MOD-007, MOD-008, MOD-009), Wave A Individual Model Design Sheets, Map Manifest and Objective Graph Design, model batches 003–008.  
**Execution boundary:** Vault documentation only. No meshes, textures, Roblox instances, scripts, runtime behavior, Studio work, tests, imports, or production approval created.

## 1. Why this batch

Batches 004–008 establish characters, landmarks, shelters, objective props, resource/crafting families and threat/hazard presentation. The next high-value gap is the layer that makes the maps feel authored and navigable without adding new gameplay: environmental story clusters, route-framing geometry, and consistent interaction-presentation attachment standards.

This batch turns the existing MOD-007/008/009 design sheets into a coordinated model-family handoff. It does not introduce new narrative canon, route geometry, interactables, objective definitions, or server behavior. Existing source model names are retained; no new gameplay IDs are assigned.

## 2. Global art and technical rules

- Preserve the source sheets' primary-form-first, mobile-readable, grayscale-readable construction.
- Dressing is non-interactive by default. A prop becomes gameplay content only through a separate approved asset identity, manifest entry, interaction definition and authoritative service contract.
- Keep decorative geometry, collision proxies, interaction attachments, and state presentation separate.
- Route framing must decorate an already-authored opening. It cannot create, close, narrow, or imply a traversable route.
- Story clusters must not resemble resource nodes, objective props, shelter stations, medical pickups, threat tells or live interaction targets.
- Any availability, progress, interruption or completion cue is driven by authoritative interaction/objective state. Static art never grants eligibility.
- No dimensions, part counts, texture resolutions, triangle budgets, LOD thresholds, streaming radii or collision budgets are invented. Record these only after the project scale, rig, target-device profile and technical-art budget are approved.
- Low-effects and mobile variants retain the same essential shape/value information. No color-only meaning, flashing, high-density particles or continuous pulsing.
- Do not embed scripts, ProximityPrompts, remote calls, server attributes, item quantities, objective state or gameplay logic in model files.

## 3. Asset family register

| Family | Existing source scope | Priority | Handoff focus |
|---|---|---:|---|
| Environmental story clusters | MOD-007 | P0 | Reusable map-specific clusters with explicit dressing-only identity |
| Route-framing and traversal dressing | MOD-008 | P0 | Frames for authored openings; no traversal or collision changes |
| Interaction-affordance presentation | MOD-009 | P0 | Neutral attachment and outline proxies for shared UI |
| Shared dressing scatter | MOD-007 | P1 | Low-profile perimeter-only connectors between larger clusters |

## 4. MOD-007 — Environmental story cluster model families

All clusters below are dressing-only and non-interactive by default. Their purpose is to communicate prior human activity through a few large, legible forms. No prop carries required gameplay instructions or hidden objective state.

### Forgotten Valley

**STORY_VAL_EvacuationBagCluster**
- Build as a compact family of abandoned travel bags, with one upright handle as the dominant silhouette.
- Components: two or three bag forms, folded blanket and optional paper tag.
- Materials: weathered canvas, faded straps, damp fabric and restrained dirt.
- Place near sheltered edges or evacuation-route context, outside the center of required paths.
- Keep medical markings, loot-like glow and collectible-style framing absent.

**STORY_VAL_WaterDamagedNoticeCluster**
- One broad notice board or wall notice with large water-damaged paper forms.
- Components: board/backing, a small number of large sheets and optional torn corner.
- Text is atmospheric only; tiny copy must never be the only way to understand a gameplay instruction.
- Avoid prompt-shaped icons or live-objective wording.

**STORY_VAL_OverturnedFurnitureCluster**
- One unmistakably overturned furniture silhouette supported by a detached, nonblocking drawer/cushion and sparse debris.
- Wet timber, worn upholstery and mud staining.
- Place in alcoves or interior corners outside navigation-critical clearance.
- No crawl gap, cover advantage, camera snag or unapproved collision pocket.

**STORY_VAL_StormDebrisCluster**
- Low wind-swept arrangement anchored by one larger broken beam or panel.
- Add only a few fragments and optional leaves.
- Splintered timber, dull metal and wet grit.
- Keep against walls, fences or landscape edges; never scatter across walkable lanes or resemble pickups.

### Hollow Forest

**STORY_HFR_BrokenFieldEquipmentCluster**
- One recognizable abandoned field-equipment housing with a visibly broken outer profile.
- Components: main housing, disconnected cable and one detached cover panel.
- Damp painted metal, scuffed polymer and restrained corrosion.
- Place beside outpost walls or field-work areas, away from active objective surfaces.
- No emissive screens, live status lights, electrical arcs or prompt-like control faces.

**STORY_HFR_ResearchCrateCluster**
- Small stack of sealed, clearly non-interactive transport crates.
- Components: two crate sizes, broad label plates and optional packing material.
- Stained polymer, dark timber and dull metal corners.
- Keep distinct from OBJ_HFR_ResearchSampleCase through silhouette, label treatment and interaction framing.

**STORY_HFR_EvidenceBoardCluster**
- One broad framed board with a few large pinned placeholders, clips and a small shelf.
- Matte board, damp paper and oxidized fasteners.
- Place in interior dressing zones with camera clearance.
- No essential small-text instructions, live map markers or glowing targets.

**STORY_HFR_AbandonedCampCluster**
- Compact abandoned field-camp grouping, explicitly not a usable shelter.
- Components: folded tarp, empty container, extinguished camp fixture and one bedroll.
- Wet canvas, darkened metal and muddy ground dressing.
- Place off the primary route. No shelter-like entrance, active warm light, station affordance or implied protection boundary.

### Shared dressing

**STORY_Universal_DressingScatter**
- A restrained family of leaves, paper scraps, small fragments and non-distinct rubble.
- Inherit local map palette and surface treatment.
- Perimeter placement by default; exclude objective zones, pickups, spawn points, exits and interaction approaches.
- Avoid repeated high-frequency noise and any silhouette that reads as a resource node.

### Cluster assembly and review

- Keep each cluster as a named assembly with a clear root/pivot convention to be finalized with project standards.
- Separate the primary silhouette from small optional scatter so low-end variants can omit secondary pieces without damaging recognition.
- Use the smallest practical number of large meshes; avoid a cloud of tiny physics parts.
- Camera-review each cluster from approach directions and ordinary player height.
- If a prop is later promoted to gameplay, create a separate gameplay model and authoritative state mapping rather than reusing the dressing instance.

## 5. MOD-008 — Route-framing and traversal dressing

These assets frame existing map-authored openings. They do not define navigation, traversability, vaulting, jumping, climbing, collision or route access.

### Shared route frames

**ROUTE_Universal_BrokenWallEnd**
- Left/right broken wall edges, exposed inner material and restrained base rubble.
- Frame an existing opening only; no hidden collision across the opening and no false doorway.

**ROUTE_Universal_LightShaftFrame**
- Frame geometry around a naturally brighter opening; lighting remains a separate optional layer.
- Do not use light as the sole indicator of safety, objective status or route validity.
- Avoid bloom, flicker and high-intensity emission.

**ROUTE_Universal_GroundMaterialTransition**
- Broad, low-contrast boundary between two ground materials, using edge blend and broad surface patches.
- Must not imply unimplemented traction, slope, ledge or physics behavior.

### Hollow Forest route frames

**ROUTE_HFR_FallenTreeFrame**
- Strong horizontal/diagonal trunk, large broken end and sparse branch forms.
- Frame an existing route from outside its clearance.
- No crawl, jump or vault affordance.

**ROUTE_HFR_RootArchFrame**
- Curved root silhouette with a clearly open center, supported by one or two secondary roots.
- Use only around an existing opening.
- No strands across the playable opening, camera snag geometry or false doorway.

### Forgotten Valley route frames

**ROUTE_VAL_LeveeShoulderFrame**
- Two sloped earth/stone shoulders, sparse grass and sediment bands.
- Preserve the authored width and sightline of the existing levee gap/path.
- Do not make flood-height bands resemble a live hazard boundary.

**ROUTE_VAL_RoadCutFrame**
- Asymmetric cut-bank meshes with visible rock strata and sparse vegetation.
- Frame an existing road-cut corridor without narrowing it.
- Do not hide approaching threats or add loose-rock collision hazards.

### Route acceptance gates

- Opening reads as open from both approach directions.
- Visual frame agrees with approved collision, navigation and map-boundary data.
- No frame hides a threat silhouette, objective indicator or critical warning from expected camera angles.
- Shape and value distinguish opening from blocked wall; hue is never the only cue.
- Decorative lighting/foliage can be removed at low quality without changing route meaning.

## 6. MOD-009 — Interaction-affordance presentation models

These are neutral presentation anchors and geometry proxies for the shared interaction UI. They do not create interactables or decide whether an action is valid.

**UI3D_InteractionAnchor**
- Invisible in normal play; optional editor-only marker remains outside shipped presentation.
- Position is authored only for an approved interactable.
- Server validates target identity and action eligibility.

**UI3D_AvailabilityFrame**
- Restrained contour/frame following approved target bounds.
- Available/unavailable may differ in line/icon treatment, but must preserve shape and text/icon equivalents.
- Visibility and state come from authoritative interaction eligibility.

**UI3D_ProgressAttachment**
- Neutral attachment location for the shared progress indicator.
- No self-animating ring, timer or percentage embedded in the model.
- Progress comes from authoritative action state.

**UI3D_StateBadgeHolder**
- Small plate or attachment mount with negative space for common locked, active, interrupted and completed icons.
- Badge must match the legal objective/interaction state; no static completion badge on reusable inactive props.

**UI3D_HighContrastOutlineProxy**
- Alternate outline proxy sized to approved target bounds.
- Must not expand collision, reveal hidden entities or disclose information unavailable under standard interaction rules.

**UI3D_ReducedMotionPulseProxy**
- Static emphasis or low-motion equivalent to a standard availability cue.
- No continuous pulse required; preserve the same availability information without rapid scale, opacity or brightness cycling.

**UI3D_InteractionIconMount**
- Neutral plate/anchor with consistent orientation and safe-space allowance.
- Icon, text, input glyph and action label come from the shared UI layer and adapt to device/input mode and localization.

### Affordance state presentation matrix

| Authoritative condition | Presentation intent | Non-color cue |
|---|---|---|
| Not a valid target | No actionable prompt | No action label or active frame |
| Valid and available | Show context action | Action icon and readable label |
| Temporarily unavailable | Explain unavailable state where appropriate | Disabled/blocked symbol and text |
| In progress | Show current action progress | Progress shape and value/text where needed |
| Interrupted | Preserve interruption state | Pause/interruption symbol and label |
| Completed | Show completion only where relevant | Completion symbol and text |

The matrix is a presentation contract only. InteractionService and ObjectiveService remain authoritative for eligibility and state transitions.

## 7. Material, geometry and presentation kit

- Use shared material families for weathered wood, damp canvas/paper, painted metal, oxidized metal, stained concrete, wet stone, soil and restrained foliage.
- Keep a consistent material-slot naming convention once the project pipeline is approved; do not invent production asset IDs or final slot strings here.
- Use large-form geometry for identity and secondary geometry only where it improves recognition.
- Decorative fragments should be non-colliding unless a separate map collision design explicitly approves them.
- Attachment points must be neutral, stable and documented separately from visual meshes.
- Avoid excessive transparency, thin alpha planes, high-frequency decals and unnecessary unique textures.
- Exact polygon, material, texture-memory and draw-call budgets remain TBD pending technical-art approval.

## 8. Streaming, LOD and mobile handoff

- Classify large story clusters and route frames as local-region dressing, with distant silhouettes simplified or omitted.
- Keep interaction anchors and live affordance state bound to the approved interactable's streaming-safe identity, not a client-held Instance reference.
- Do not let streaming out a decorative model alter server interaction state or objective progress.
- Low-quality variants retain the primary silhouette and route opening; omit small papers, tiny debris, secondary branches and optional material noise first.
- Keep high-contrast and reduced-motion equivalents available through the shared presentation layer rather than duplicated gameplay objects.
- Do not set numerical LOD distances, streaming radii or device budgets until project measurements and owner approval exist.

## 9. Validation checklist for a future authorized prototype

- [ ] Each dressing cluster reads as non-interactive and distinct from gameplay pickups/objectives.
- [ ] Story props do not obscure survivor/Warden silhouettes, route openings or objective indicators.
- [ ] Every route frame agrees with authored navigation and collision from both directions.
- [ ] Decorative geometry does not create cover, hiding, climbing, vaulting or collision advantages.
- [ ] Interaction anchors align with the approved target and remain correct through streaming.
- [ ] Available, unavailable, in-progress, interrupted and completed cues use the authoritative state source.
- [ ] Grayscale, low-brightness, reduced-motion and mobile/low-graphics checks pass.
- [ ] Asset memory, draw calls, collision count and streaming behavior are measured against an approved budget.
- [ ] No visual state falsely claims objective completion, pickup availability, safe shelter or route access.

These are future acceptance gates, not tests performed by this batch.

## 10. Source alignment and unresolved decisions

**Sources used**
- [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]]
- [[Art/AFTERLIFE Wave A Individual Model Design Sheets]]
- [[Architecture/Map Manifest and Objective Graph Design]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Character Model Generation Batch 004]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Environment Landmark Model Generation Batch 005]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Shelter and Objective Prop Model Generation Batch 006]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Resource Crafting and Survivor Equipment Model Generation Batch 007]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Environmental Hazard and Threat Effect Model Generation Batch 008]]

**Still unresolved**
- Final map scale, player rig, collision conventions and exact route clearances.
- Approved asset hierarchy, naming/ID registry and material-slot conventions.
- Technical-art budgets for geometry, textures, materials, draw calls and streaming.
- Final interaction target catalog and authoritative interaction-state API.
- Owner review and approval of the model families for prototype production.

## 11. Status

- [x] Existing MOD-007 environmental story clusters consolidated into model-family handoff.
- [x] Existing MOD-008 route frames expanded with collision/navigation safeguards.
- [x] Existing MOD-009 affordance anchors and state presentation mapped to authoritative state.
- [x] Mobile, grayscale, reduced-motion and streaming requirements recorded.
- [ ] Owner review.
- [ ] Asset registry and naming conventions approved.
- [ ] Technical-art budgets and map-scale constraints approved.
- [ ] Mesh/texture production separately authorized.
- [ ] Roblox import and prototype validation separately authorized.
- [ ] Production approval.

**AFTERLIFE — The world tells its story. The route tells the truth. The interface never lies.**

# Ruined Season — 3D Model Asset Catalog and Build Specifications

**Date:** 2026-12-26  
**Status:** Vault-only concept package; proposed assets, not approved production requirements.  
**Scope:** Roblox 3D model briefs for the highest-value visual directions and the existing V1 gameplay catalog.  
**Execution boundary:** Design records only. No binary meshes, textures, Roblox instances, Studio work, source-repository changes, tests, uploads to Roblox, or publishing.

## Selection logic

This first model wave translates the strongest existing visual directions into reusable, gameplay-legible 3D asset families. Priority follows the current visual curation: map skyline/landmark identity (V01/V08), three-value composition (V02), Warden silhouette language (V04), route framing (V07), environmental story clusters (V11), shelter decompression (V12), Hollow Forest depth layers (V14), research-outpost grammar (V15), and interaction affordances (V18).

The existing candidate catalog supplies the functional prop families: wood, scrap, metal, cloth, food, medical supplies, electrical components, fuel cells, repair kits, field medkits, backup batteries, flood barriers, signal beacons, reinforced/concealed shelters, emergency lights, facility components, research samples, noise decoys and noise dampeners. These are candidate concepts; no balance or final art approval is implied.

## Global model rules

- Author at Roblox scale with a consistent stud grid; keep primary silhouettes readable at phone-camera distance.
- Separate gameplay-critical geometry from decorative dressing. Decorative meshes must not cover collision, interactable prompts, objective markers, escape routes or threat tells.
- Use simple collision proxies; decorative detail should not create snag points or invisible walls.
- Keep materials restrained and map-consistent: weathered wood, damp timber, oxidized metal, stained concrete, wet stone, worn cloth, glass and restrained emissive elements.
- Use shape, value and icon/outline together. Never rely on hue alone to communicate state or interaction.
- Keep repeated props modular and reuse mesh/material variants where possible. Avoid excessive unique parts, transparent layers, particles and high-cost surface detail.
- All model IDs below are proposed stable design identifiers, not Roblox asset IDs. Numeric dimensions, budgets and exact part counts remain TBD pending owner approval and later performance review.
- Critical gameplay information remains free and universal; no paid cosmetic may change hitboxes, reach, visibility, interaction affordance, threat tells or tactical readability.

## Wave A — highest-value model families

### MOD-001 — Forgotten Valley skyline and landmark kit

**Priority:** A1 | **Visual anchors:** V01, V07, V08, V13  
**Purpose:** Make the Valley identifiable from multiple approach routes and provide shared player callouts.

**Model set**
- VAL_Landmark_WaterTower
- VAL_Landmark_FloodGate
- VAL_Landmark_RangerStation
- VAL_Landmark_BrokenBridge
- VAL_Landmark_SignalMast
- VAL_RouteFrame_RoadCut
- VAL_RouteFrame_LeveeOpening

**Silhouette brief:** Large, distinct profiles with one dominant shape and one secondary cue. The water tower uses a narrow stem and broad tank; the flood gate uses a strong horizontal span; the ranger station uses a pitched roof and porch; the broken bridge reads as a missing span rather than a traversable bridge.

**Material language:** Flood-stained timber, oxidized steel, faded municipal paint, wet concrete and sediment lines. Flood-height marks are narrative detail only; hazard state must use a separate explicit indicator.

**Assembly:** Landmark shell, optional dressing folder, collision proxy, and named navigation anchor. Keep landmark geometry outside playable route clearance unless explicitly designated as traversable.

**Acceptance criteria:** Each silhouette remains distinguishable in grayscale and at thumbnail scale; players can use short consistent names; no decorative element resembles an objective prompt or hazard marker.

### MOD-002 — Hollow Forest canopy and outpost silhouette kit

**Priority:** A1 | **Visual anchors:** V01, V08, V14, V15  
**Purpose:** Establish the Forest's layered depth and make the research outpost a reliable navigational anchor.

**Model set**
- HFR_Landmark_ResearchOutpost
- HFR_Landmark_RelayAntenna
- HFR_Landmark_StoneRing
- HFR_Canopy_Cluster_Sparse
- HFR_Canopy_Cluster_Dense
- HFR_RouteFrame_FallenTree
- HFR_RouteFrame_RootArch

**Silhouette brief:** The outpost is a compact rectilinear shape with a clear roofline and antenna; forest clusters use irregular vertical trunks and controlled canopy masses. Route frames should frame openings rather than create false paths.

**Assembly:** Separate foreground, playable midground and distant silhouette layers. Distant layers use low-detail forms and never occlude threats or route choices. Dense canopy is a visual boundary only where collision/navigation data separately confirms it.

**Acceptance criteria:** The Warden and survivors remain legible against both bright and dark backgrounds; major paths are visible at low graphics settings; no tree cluster creates accidental hiding geometry or camera obstruction.

### MOD-003 — Warden silhouette and presentation rig

**Priority:** A1 | **Visual anchors:** V04, V02, V10  
**Purpose:** Create a recognizable threat identity without changing perceived reach, attack timing or competitive information.

**Model set**
- CHR_Warden_BaseSilhouette
- CHR_Warden_HeadVariant
- CHR_Warden_BackProfile
- CHR_Warden_AbilityTelegraph_Visual
- CHR_Warden_RecoveryPose

**Silhouette brief:** One unmistakable outer contour, controlled negative-space feature and readable head/torso separation. The base rig owns all gameplay geometry. Optional presentation variants may alter surface treatment only.

**Rig and geometry rules:** Keep animation pivots and hitbox references independent of cosmetic meshes. Telegraph presentation must be driven by authoritative ability state and retain the same timing/shape language for every player. Recovery must read clearly without implying vulnerability beyond the actual state.

**Acceptance criteria:** Base silhouette is recognizable in grayscale and at small size; cosmetic variants do not alter apparent reach, body width, speed, hitbox, attack tell or occlusion.

### MOD-004 — Shelter kit family

**Priority:** A1 | **Visual anchors:** V03, V12, V18  
**Purpose:** Support strategic shelter choices with strong readability, clear entrances and a warm-safe/cold-danger visual grammar without implying invulnerability.

**Model set**
- BLD_ReinforcedShelter
- BLD_ConcealedShelter
- BLD_ShelterDoor
- BLD_ShelterRepairPanel
- BLD_ShelterStorageStation
- BLD_ShelterCraftStation
- BLD_ShelterEmergencyLight

**Shape language:** Reinforced shelter is visibly sturdy and exposed; concealed shelter is lower-profile and visually integrated but must not disappear into terrain. Both have obvious entrance/exit geometry and consistent station silhouettes.

**Modularity:** Shell, roof, door, support, station, light and damage-state presentation are separate named components. Placement bounds and collision remain server-defined; this art brief does not set placement dimensions or protection values.

**Acceptance criteria:** Entrance, exit and stations are obvious; shelter reads as safer but not guaranteed safe; warm lighting does not hide threats or objective cues; repair/damage states are communicated by shape and text/icon as well as color.

### MOD-005 — Shared resource node and pickup kit

**Priority:** A1 | **Visual anchors:** V11, V18, V22  
**Purpose:** Give every resource family a consistent pickup grammar and quick recognition at mobile scale.

**Model set**
- RES_Node_WoodPile
- RES_Node_ScrapHeap
- RES_Node_MetalStack
- RES_Node_ClothBundle
- RES_Node_FoodCrate
- RES_Node_MedicalCase
- RES_Node_ElectricalParts
- RES_Node_FuelCell
- RES_Pickup_RepairKit
- RES_Pickup_FieldMedkit
- RES_Pickup_BackupBattery

**Shape language:** Each node has a unique outer silhouette and one large identifying feature. Pickups use a shared base footprint and distinct top profile. Avoid small-only differentiators.

**State variants:** Available, depleted/empty and temporarily unavailable are distinct model/presentation states. Do not visually promise a resource when the server node is unavailable.

**Acceptance criteria:** Resource family can be identified without reading tiny labels; prompt and outline match the common interaction system; no node is mistaken for a required objective unless it is one.

### MOD-006 — Objective and map-specific buildable prop kit

**Priority:** A1 | **Visual anchors:** V06, V15, V18  
**Purpose:** Make the main map tasks and crafted buildables readable, tactile and consistent with the objective graph.

**Forgotten Valley models**
- OBJ_VAL_FloodBarrierSegment
- OBJ_VAL_SignalBeacon
- OBJ_VAL_EmergencyLight
- OBJ_VAL_FloodGateControl

**Hollow Forest models**
- OBJ_HFR_FacilityPowerPack
- OBJ_HFR_ResearchSampleCase
- OBJ_HFR_NoiseDecoy
- OBJ_HFR_NoiseDampener

**Shared objective modules**
- OBJ_InteractionConsole
- OBJ_PowerSocket
- OBJ_RepairPanel
- OBJ_ProgressIndicator

**Shape language:** Locked, active, interrupted and completed states use consistent geometry/icon changes. A control panel, socket and pickup case must have clearly different silhouettes. Buildable kits in inventory are compact icons/models; placed structures are separate world models.

**Acceptance criteria:** Objective state is understandable without color or lengthy text; decorative research equipment cannot be confused with a live interaction; completed props remain visually distinct from active props.

## Wave B — supporting model families

### MOD-007 — Environmental story cluster library

**Priority:** B1 | **Visual anchors:** V11, V13, V15  
Create small, reusable clusters: abandoned evacuation bags, water-damaged notices, overturned furniture, broken field equipment, research crates, evidence boards and storm debris. Each cluster is dressing-only, has a placement exclusion around routes/interactions, and must not resemble a pickup, objective, hazard or threat tell.

### MOD-008 — Route-framing and traversal dressing kit

**Priority:** B1 | **Visual anchors:** V07, V14  
Create broken-wall ends, light shafts, ground-material transitions, fallen-tree arches, fence gaps and rock framing. These assets guide attention without forcing a route, narrowing collision unexpectedly or masking a threat. Actual traversability remains owned by map geometry and navigation design.

### MOD-009 — Interaction affordance presentation kit

**Priority:** B1 | **Visual anchors:** V18, V06  
Create a common outline anchor, world-space icon holder, availability pulse and state badge holder. These are presentation attachments to server-approved interactables, not independent interactable objects. Reduced-motion and high-contrast variants must convey equivalent information.

## Shared Roblox model hierarchy convention

Use this logical hierarchy for each authored model; exact instances are implementation-stage decisions:

- Model
  - Geometry — visible mesh/parts, grouped by material or state.
  - Collision — simple invisible collision proxies where needed.
  - Attachments — named attachment points for prompts/effects/rigging.
  - Presentation — optional lights, decals and noncritical effects.
  - Metadata — stable design ID and schema/version attributes at the eventual data boundary.

Do not add scripts, remote events, gameplay authority, costs, placement permissions or client-supplied asset paths to these models. Server systems own interaction validity, objective state, resource state, buildable placement and threat state.

## Naming and catalog record schema

Each eventual catalog record should include:
- ModelId — stable ID from this document.
- SchemaVersion — explicit version.
- MapScope — Shared, ForgottenValley or HollowForest.
- GameplayRole — Landmark, Dressing, ThreatPresentation, Shelter, ResourceNode, Pickup, ObjectiveProp or Buildable.
- PresentationKey — server-owned key resolved by the client; never an arbitrary client-provided asset path.
- CollisionProfile — named profile or None; detailed geometry remains separate.
- LODGroup — approved detail grouping.
- StateVariants — only valid presentation states.
- AccessibilityNotes — contrast, icon and motion equivalents.
- ApprovalStatus — Proposed, Reviewed or Approved.

## Explicitly unresolved

- Exact dimensions, part/triangle budgets, texture resolution and LOD thresholds.
- Final Warden character anatomy, rig proportions and animation constraints.
- Exact map coordinates, collision volumes, navigation blockers and placement bounds.
- Final material/lighting values and device-specific performance budgets.
- Which proposed assets enter V1 versus later content.
- Asset ownership, original-work provenance, moderation and final approval.

These values must not be silently guessed or treated as approved. Align future asset records with the map manifests, objective graph, resource/buildable catalog and ShelterService/CraftingService contracts before any runtime integration.

## Next authoring sequence

1. Refine MOD-001 and MOD-002 landmark kits against the two map objective graphs.
2. Refine MOD-004 shelter modules against approved buildable IDs and placement rules.
3. Refine MOD-005 resource/pickup family against the resource catalog.
4. Refine MOD-006 objective props against the objective graph and trusted interaction adapter.
5. Produce per-model dimensional sheets only after scale, collision and performance budgets are owner-approved.

## Related vault documents

- [[Research/2026-12-26 Ruined Season Visual and Audio Top-Candidate Curation]]
- [[Architecture/Map Manifest and Objective Graph Design]]
- [[Architecture/Ruined Season Map Resource Item Recipe and Shelter Catalog Handoff]]
- [[Architecture/Ruined Season Objective Interaction Adapter and Map Graph Design Handoff]]
- [[Architecture/Design Reconciliation and Owner Decisions]]

## Roblox import, rights and runtime-permission gate — 27 December 2026

This catalog remains a design specification; the following requirements apply before any model is imported or promoted toward production:

1. Every candidate model ID (MOD-xxx/OBJ_*/RES_*/BLD_*) remains a design key, never a Roblox asset ID.
2. Register the exact mesh asset and every image/texture/SurfaceAppearance/decal dependency, with asset type, Roblox ID, owner/group, source creator, license/provenance, moderation status, privacy/access mode and target UniverseId permission.
3. Asset Privacy opt-in only changes defaults for newly created Images, Decals and Meshes; it does not manage Audio, Animation, Model, MeshPart, Package or Video access. Verify each actual asset through its relevant permission workflow.
4. Restricted assets require explicit experience permission before runtime use. Collaborator insertion permission alone is not enough. Production UniverseId grants are permanent; do not test permission changes in a valuable production experience. Validate in an isolated development universe first.
5. Inspect all Creator Store model scripts and child dependencies. Disable unreviewed scripts; reject composite assets with unauthorized Restricted dependencies or unclear provenance.
6. Every asset has separate render geometry, collision proxy and interaction attachments. Record CollisionFidelity/CollisionPrecision and RenderFidelity, inspect collision visualization, and validate physical traversal at the real player scale.
7. PreciseConvexDecomposition is not exact visual collision and incurs the highest mesh collision cost. Prefer simple proxy geometry for decoration and custom invisible helpers for large complex critical geometry when profiling supports it.
8. Never generate Luau that assigns MeshPart.MeshId; it is not script-writable. Use imported MeshPart instances or a documented AssetService creation workflow with failure handling.
9. Confirm far-distance LOD does not erase a landmark, Threat silhouette, objective affordance or hazard boundary.
10. Runtime load evidence must include the target experience, client/server context, Output errors, missing-asset fallback, device and streaming state.

Detailed primary references and failure tests: [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19.

## Asset identity and runtime-permission fields — registry extension

Extend the model schema above with:
- RobloxAssetId (separate from ModelId), exact AssetType and source URI scheme.
- AssetOwnerType/OwnerId, source creator/distributor and license/rights evidence.
- ModerationState, AssetPrivacyMode where applicable, PermissionMode and AllowedUniverseIds.
- DependencyAssetIds for geometry, image/texture, SurfaceAppearance maps, decals, package/model children and animation rig attachments.
- SourceFilePath/hash/revision, import/version status, actual runtime load result and Output evidence.
- CollisionProxyId, CollisionFidelity, CollisionPrecision, RenderFidelity, CanCollide/CanTouch/CanQuery policy and traversal/collision review capture.
- Fallback presentation and failure test evidence.
- Owner approval, integration approval and release approval as separate gates.

Do not promote a MOD design key to a RobloxAssetId. Keep unverified values null/TBD. The permission closure must pass for the exact target UniverseId before runtime integration.

## Platform mesh export and character rig constraints — 27 December 2026

Separate Roblox platform ceilings from AFTERLIFE's still-unapproved performance budgets:

- For a general individual mesh, Roblox's generic modeling specification sets a 20,000-triangle limit. Avatar body parts and accessory types have separate budgets. Codex must first classify the object as game-only MeshPart/Model, in-game accessory, or Marketplace avatar body/accessory before applying the relevant spec. Do not design to the 20,000 maximum by default; the AFTERLIFE visual/performance budget remains TBD until tested.
- General geometry must be watertight, with no exposed holes/backfaces, no zero-thickness geometry, and N-gons avoided where possible.
- A rigged/skinned export must use frozen bone/joint transforms (scale 1,1,1; rotation 0,0,0), root joint at 0,0,0, no more than four bone/joint influences per vertex, and no influence on the Root joint.
- One FBX mesh/model export carries only one animation track. Export each additional animation as a separate asset; do not expect multiple clips to survive one export.
- A character/outfit mesh with skin weights must be validated against the specific avatar/R15/rig class. A generic MeshPart import does not prove correct character deformation or animation.
- Use separate source/asset ledger rows for geometry, textures, rigged mesh and animation clips, even when authored/exported from one modeling project.

The 20,000-triangle value is a generic mesh import ceiling, not a per-character/avatar marketplace approval budget and not an AFTERLIFE optimization target. See [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §21 and [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]].

## Studio AI model generation and safe publication workflow — 27 December 2026

Roblox Assistant and Studio MCP can accelerate prop/model generation. This is an authoring aid, not production asset approval.

### Candidate generation controls
- Assistant /generate_mesh accepts either a text prompt or a reference/hint image in one request, not both.
- Selecting a Part first uses its size and location as a generation bounding box. Use this as a preview constraint; confirm actual pivot, dimensions and collision in Studio.
- The optional triangle count defaults to 10,000. This is a generation default, not the AFTERLIFE performance budget or general Mesh import ceiling.
- Generated segmentation supports up to eight independent parts in one generation workflow. Use segments for meaningful subassemblies and separate material control; do not let segment boundaries become gameplay collision, hitbox, interaction or occlusion changes.
- Assistant procedural-model generation supports editable parametric models and places output in a dedicated GeneratedFolder. Capture generator source/module, attributes/parameters, output hierarchy and revision separately. The 50-model-per-rolling-24-hour quota is for procedural model generation, not an asset upload quota.
- Imported mesh segmentation is early preview and topology dependent. It accepts up to five part names per pass; repeated segmentation requires another pass. Do not apply it to approved production meshes without keeping a recoverable original.

### AFTERLIFE workflow
1. Generate one representative landmark/prop only in an isolated development place.
2. Validate proportion, block-scale, pivot, material and palette against the exact model brief.
3. Confirm the mesh is watertight and has no backface/zero-thickness defect.
4. Separate render mesh from collision proxy; verify CollisionFidelity, route clearance, CanCollide/CanTouch/CanQuery and actual player traversal.
5. Compare LOD and streaming with real map views. No Threat silhouette, landmark, objective affordance or hazard boundary may become ambiguous.
6. Save editable source and generated output separately; rejected previews are not catalogued as assets.
7. Publish through the approved creator-tool route only after review and permission checks.

### Publishing caution
For Model trees, AssetService:CreatePlatformContentAsync publishes nested EditableMesh/EditableImage content and derived data, but works on a copy and returns only root Content. The original model does not automatically switch away from local editable objects. Child uploads can remain when root publishing fails; retries can duplicate them. Follow [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] §9 before publishing.

The AI default triangle count, segmentation or procedural generator does not satisfy production collision, device-budget, map-readiness or owner-approval gates.

Sources: [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12; [Assistant for Studio](https://create.roblox.com/docs/assistant/guide); [AssetService](https://create.roblox.com/docs/reference/engine/classes/AssetService).

## Studio avatar and material generation tools — additional classification

Studio MCP currently exposes:
- generate_avatar: generates a rigged, animatable R15 body/head/clothing candidate.
- generate_material: generates a MaterialVariant and returns its base material and variant name.
- generate_procedural_model: constructs models from primitive parts with configurable attributes/parameters.
- generate_mesh: generates a textured mesh candidate.

For AFTERLIFE:
- A generated avatar is not automatically the canonical Survivor or embodied Threat rig. Verify the exact skeleton, body proportions, part names, joints, attachments, scaling, animation behavior, collision proxy and block-proportioned art direction before integration.
- Do not treat an R15 avatar generation as an avatar Marketplace asset, a clothing bundle, a published asset ID or a complete runtime character package without verifying the specific output.
- Tempest and Wildfire remain environmental Threats; never generate a humanoid avatar to represent them.
- A generated MaterialVariant is not a Roblox uploaded asset ID by itself. Record the base material, MaterialVariant name/instance, properties, source, usage and runtime place reference. Verify appearance on representative map materials and low-end device settings.
- A ProceduralModel is an editable parameterized model, not an automatically approved map asset. Preserve its generator/module, parameter schema, GeneratedFolder location and output revision separately.
- Studio AI generation operates at edit-time. Do not treat material creation, model insertion or an Assistant property change as runtime gameplay behavior.

Use the generation provenance fields in [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] §10 and the controlled single-proof workflow in [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12.

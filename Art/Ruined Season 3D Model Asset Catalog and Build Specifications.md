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
- VAL_Landmark_CivicBeacon
- VAL_Landmark_PumpStation
- VAL_RouteFrame_HighGroundMarker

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
- HFR_Landmark_ContainmentArch
- HFR_RouteFrame_ForestEdgeWatch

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

## Wave C — additional V1 map and Threat presentation families (Agent 06 proposal, 28 December 2026)

**Status:** Proposed catalog extensions only. These records formalize the visual families explored in the Agent 06 Studio greybox studies; they are not owner-approved production requirements or final model briefs.

### MOD-010 — Rookery Fairgrounds landmark and attraction kit

**Priority:** A1 | **MapScope:** RookeryFairgrounds  
**Purpose:** Give the abandoned midway a recognizable skyline and a consistent attraction/maintenance visual grammar.

**Model set**
- RF_Landmark_LastShowGate — paired gate piers, marquee beam and ticket crown.
- RF_Landmark_MirrorPavilion — broken mirror facade, timber frame and torn canopy.
- RF_Landmark_CarouselCrown — central mast, upper crown and outer rim.
- RF_Dressing_TicketBooth — modular ticket booth shell and canopy.
- RF_Dressing_QueueRail — modular queue/ride perimeter framing.
- RF_Dressing_RideControlCabinet — weathered local control housing.

**Materials and shape language:** faded burgundy timber, stained canvas, dull brass, cloudy mirror glass and corroded steel. Large, quiet masses; sparse bulbs; no neon carnival saturation or noisy blinking. Keep the Bellman silhouette distinct from marquee posts, ride poles and canvas.

**Boundary:** Attraction machinery is dressing unless a separate gameplay contract defines an interaction. No ride movement, collision, objective, hazard or interaction behavior is implied.

### MOD-011 — Ashglass Foundry industrial landmark and machinery kit

**Priority:** A1 | **MapScope:** AshglassFoundry  
**Purpose:** Establish a coherent foundry skyline through furnace, casting and cooling infrastructure.

**Model set**
- AF_Landmark_FurnaceStack — furnace body, hot-face mass, exhaust stack and cap.
- AF_Landmark_CastingGantry — paired gantry supports, crossbeam and hoist block.
- AF_Landmark_CoolingTower — cooling mass, collar and pipe rack.
- AF_Dressing_RefractoryPanel — modular heat-resistant wall/furnace dressing.
- AF_Dressing_ValveHousing — weathered valve and pipe support family.
- AF_Dressing_SlagBin — foundry debris/handling prop.

**Materials and shape language:** soot-dark steel, refractory brick, heat-stained concrete and restrained furnace amber. Keep hot-face cues localized. The Breaker remains a heavy physical silhouette and must not become a walking furnace or merge with gantry supports.

**Boundary:** Furnace openings and machinery dressing do not define damage, heat, hazard radius, active timing or safe zones. Gameplay systems own all such states.

### MOD-012 — Cinderline Ridge ranger and fire-response landmark kit

**Priority:** A1 | **MapScope:** CinderlineRidge  
**Purpose:** Make ranger infrastructure, water supply, lookout and firebreak identity readable across the ridgeline.

**Model set**
- CR_Landmark_RangerStation — ranger station mass, roof plate and radio mast.
- CR_Landmark_WaterTank — elevated water-storage mass, roof and feed pipe.
- CR_Landmark_FireLookout — four-leg tower, cabin and roof cap.
- CR_Landmark_Firebreak — spaced posts and crossbeam.
- CR_Dressing_HoseReel — hose storage and coupling presentation.
- CR_Dressing_EvacuationBoard — large, legible evacuation notice.
- CR_Dressing_ScorchedVegetation — modular burn-state vegetation cluster.

**Materials and shape language:** charred wood, ash-grey rock, weathered ranger timber, galvanized water infrastructure and restrained safety-orange accents. Burn gradients follow plausible exposure/wind direction; avoid uniform orange wash.

**Boundary:** Firebreak posts, evacuation boards and water infrastructure are visual landmarks, not safe-zone, route-blocking or suppression mechanics. The Wildfire Controller remains an environmental system.

### MOD-013 — Bellman, Breaker and environmental Controller presentation kit

**Priority:** A1 | **MapScope:** RookeryFairgrounds, AshglassFoundry, ForgottenValley, CinderlineRidge  
**Purpose:** Extend the existing MOD-003 Warden presentation model into the complete five-Threat roster without conflating embodied hunters and environmental Controllers.

**Model set**
- CHR_Bellman_BaseSilhouette — narrow upright embodied-hunter base study.
- CHR_Bellman_UpperProfileVariant — upper-body/prop silhouette study.
- CHR_Bellman_TollingPropPresentation — nonfunctional side-prop visual study.
- CHR_Breaker_BaseSilhouette — broad, top-heavy embodied-hunter base study.
- CHR_Breaker_LoadedPose — committed weight-shift presentation study.
- CHR_Breaker_RecoveryPose — recovery silhouette study.
- ENV_Tempest_FieldPresentation — layered storm-front environmental study.
- ENV_Tempest_WindVector — direction cue presentation.
- ENV_Tempest_Waterline — persistent water-state visual.
- ENV_Tempest_RainCurtain — bounded rain-density presentation.
- ENV_Wildfire_FieldPresentation — advancing environmental-front study.
- ENV_Wildfire_FrontEdge — directional spread cue.
- ENV_Wildfire_SmokeLayer — layered smoke/visibility presentation.
- ENV_Wildfire_WindVector — direction cue presentation.

**Identity boundary:** Warden, Bellman and Breaker are embodied hunters. Tempest and Wildfire are environmental Controllers and must never receive humanoid creature rigs. No model in this package defines hitboxes, reach, movement speed, detection, attack timing, vulnerability, damage, hazard radius, wind force, safe areas or counterplay.

**Fairness/accessibility:** Every critical tell requires shape/motion/value communication, grayscale readability, reduced-effects support and audio/caption equivalence where applicable. Agent 05 owns gameplay state and telegraph timing; Agent 07 owns semantic audio/caption identity; Agent 06 owns visual representation only.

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
- MapScope — Shared, HollowForest, RookeryFairgrounds, AshglassFoundry, ForgottenValley or CinderlineRidge.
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

1. Refine MOD-001, MOD-002, MOD-010, MOD-011 and MOD-012 landmark kits against all five map briefs and objective graphs.
2. Refine MOD-003 and MOD-013 Threat presentation against Agent 05's approved gameplay states and telegraph semantics; preserve environmental Controller identity for Tempest/Wildfire.
3. Refine MOD-004 shelter modules against approved buildable IDs and placement rules.
4. Refine MOD-005 resource/pickup family against the resource catalog.
5. Refine MOD-006 objective props against the objective graph and trusted interaction adapter.
6. Produce per-model dimensional sheets only after scale, collision and performance budgets are owner-approved.

## Related vault documents

- [[Research/2026-12-26 Ruined Season Visual and Audio Top-Candidate Curation]]
- [[Architecture/Map Manifest and Objective Graph Design]]
- [[Architecture/Ruined Season Map Resource Item Recipe and Shelter Catalog Handoff]]
- [[Architecture/Ruined Season Objective Interaction Adapter and Map Graph Design Handoff]]
- [[Architecture/Design Reconciliation and Owner Decisions]]
- [[Art/Production/2026-12-28 Agent06 Landmark and Threat Prototype to Model Catalog Crosswalk]]

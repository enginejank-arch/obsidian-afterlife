# Ruined Season — Complete Model Build Matrix and Codex Asset Handoff

**Document ID:** RS-PROD-MODEL-MATRIX-001  
**Date:** 2026-12-27  
**Status:** Detailed production handoff for Codex reconnaissance and authoring; no binary assets or Roblox instances created  
**Branch:** `production/ruined-season-model-animation-codex-pack`  
**Authority:** [[Art/Ruined Season Art Direction Bible]], [[Art/Ruined Season 3D Model Asset Catalog and Build Specifications]], [[Art/Ruined Season Wave A Individual Model Design Sheets]], [[Art/Ruined Season Wave B Supporting Model Design Sheets]], five canonical map manifests, and the approved gameplay contracts.

## 1. Purpose and authority

This is the integration-level asset map for every V1 model family Codex must inspect, reconcile, author or report blocked. It consolidates—not replaces—the existing detailed sheets, map manifests, cosmetic production briefs, material standards and gameplay contracts.

**V1 identity is fixed:**
1. The Hollow Forest — Warden.
2. Rookery Fairgrounds — Bellman.
3. Ashglass Foundry — Breaker.
4. The Forgotten Valley — Tempest.
5. Cinderline Ridge — Wildfire.

Tempest and Wildfire are environmental Threat systems, not humanoid character models. Do not create a conventional monster body, skeleton or character skin for either.

The current Art Direction Bible is governing. All asset specifications remain subject to actual project scale, rigs, map graph, approved gameplay and device budgets. Do not infer dimensions, coordinates, part counts, texture resolutions, polygon limits, LOD thresholds, asset IDs or runtime readiness from prose.

## 2. Asset lifecycle and deliverable types

Every asset must have one stable AssetKey and exactly one current lifecycle state:

`SPECIFIED → BLOCKED_FOR_RECON → APPROVED_FOR_AUTHORING → AUTHORING → REVIEW → APPROVED_FOR_INTEGRATION → INTEGRATED → VERIFIED`

A state may also be `REJECTED` or `RETIRED`. A markdown brief, SVG storyboard, Studio prototype, imported mesh, production model and verified runtime asset are different deliverables. Never report one as another.

For each AssetKey, Codex records:
- canonical name, stable key, domain, map/role and source brief;
- type: structural geometry, character, prop, interactable presentation, set dressing, cosmetic, animation rig, UI/world-space affordance;
- silhouette purpose and gameplay information conveyed;
- source of truth for state and interaction;
- model hierarchy, pivots, attachments, collision owner and streaming/LOD class;
- material/texture source, reuse family and provenance;
- dependencies, exact source path and current branch/commit;
- supported rig/device tiers once measured;
- status, blockers, owner approval, test evidence and Roblox asset ID only after verified upload.

Never create a second key because a filename or display name differs. Preserve legacy IDs and SVG source paths. New identifiers must first be checked against the vault registry.

## 3. Shared model construction contract

### 3.1 Model hierarchy

Use a consistent, inspectable hierarchy. The exact naming must be reconciled with existing source conventions before implementation; this is the target logical structure, not permission to rename live instances blindly:

```text
<ModelKey>
  Geometry
    Primary
    Secondary
    Detail
  Materials
  Attachments
  Collision
  StateVariants
  LOD
  Metadata
```

- Primary geometry defines silhouette and authored shape.
- Secondary geometry supports construction and material breakup.
- Detail geometry is optional and removable at low device tiers.
- Attachments contain only named, documented presentation anchors.
- Collision is explicit and independently reviewed; decorative geometry is not allowed to create accidental blockers.
- StateVariants are selected from authoritative server state, not self-animated guesses.
- LOD groups preserve the same gameplay read and must not create false openings, cover, visibility or threat tells.
- Metadata records AssetKey, revision, source brief, provenance and status.

Use the actual existing project hierarchy if it differs; record the mapping instead of mass-renaming.

### 3.2 Geometry, collision and pivots

- Confirm the actual stud scale, character bounding envelope, camera framing, map collision and pivot conventions from the live Studio place.
- Separate visual mesh, collision proxy, interaction attachment and server-only gameplay volume.
- Critical collision, navigation, objective, spawn, escape and hazard bounds are owned by their gameplay/map contracts. Do not infer them from a rendered model.
- Decorative models use non-blocking collision unless the map contract explicitly says otherwise.
- Door/gate pivots, hinged panels, wheels and moving mechanisms need a documented local axis, closed pose, open pose and obstruction-safe envelope.
- No moving part may independently grant passage or change an objective.
- Avoid invisible walls, snag points, thin collision slivers, false climb/vault affordances and camera traps.

### 3.3 Materials and textures

Use [[Art/Ruined Season Material Palette and Damage-State Mapping]] and [[Shared Systems/Material Surface and Damage-State Standards]]. Reuse shared materials where visual identity permits. Value separation outranks hue. Keep emissive materials rare and bounded. Do not use material color alone for hazard, objective, damage, ownership or availability states. Do not invent texture budgets before profiling the actual target devices.

### 3.4 State variants

For every stateful model, list the legal states from the owning contract. Examples may include dormant, damaged, available, reserved, active, interrupted, completed, destroyed, recovered or aftermath—but only implement states that exist in the source contract. State changes are driven by versioned server snapshots. Never play a looping animation or swap a completion model because a local timer elapsed.

## 4. Shared V1 character model families

### 4.1 Survivor base rig and body

**Deliverables**
- canonical Survivor rig reference and neutral calibration pose;
- body-part proportions and attachment map;
- head/face visibility and hand silhouette standards;
- shared collision/hitbox reference separate from visual geometry;
- standard clothing attachment slots;
- neutral, front/back/side/three-quarter rig turntable;
- compatibility scene for the full shipped animation set.

Codex must inspect whether the live project uses R6, R15 or a custom rig. Do not choose a rig from assumptions. Record joint names, Motor6D/Bone structure, scale, hip height, collision group, network ownership and animation controller. If no production rig exists, stop final clothing fit and create a clearly marked non-production rig prototype only after recording the gap.

### 4.2 Survivor outfit models — 30 selected concepts

Canonical source: [[Production/Ruined Season Shop Catalog Expansion/Survivor Outfit 3D Modeling Production Pack - 30 Concepts]] and [[Production/Ruined Season Shop Catalog Expansion/Survivor Outfit Revision Design Brief - 30 Concepts]].

Build all 30 as modular cosmetic sets, but do not infer they are all launch SKUs. Preserve the canonical RS-SURV IDs and names. Each outfit must include:
- torso/outerwear layer;
- lower-body treatment where distinct;
- sleeves/cuffs and collar/hood treatment;
- approved optional accessory modules;
- texture/material assignments;
- rig-specific attachment and deformation checks;
- front/back/left/right/three-quarter previews;
- five-map readability and low-graphics review.

Outfit concepts: Reclaimed Field Uniform; Evacuation Crew Jacket; Weatherproof Salvage Kit; Junction Night Shift; Surveyor's Layer; Foundry Shift Gear; Fairground Groundskeeper; Forest Ranger Remnant; Valley Relay Technician; Ridge Firewatch Coat; Floodline Wader Set; Salvage Depot Coveralls; Dispatch Officer's Coat; Cold Front Insulation; Last Watch Outfit; Rainline Courier; County Search Team; Abandoned Camp Outfit; Night-Route Hoodie; Utility Lineworker; Emergency Shelter Volunteer; Quarry Hauler; Backcountry Medic; Signal Hill Operator; Boardwalk Custodian; Ashfall Drifter; River Survey Crew; Timber Crew Flannel; Winter Road Warden; Junction Archive Clerk.

No outfit may alter collision, hitbox, movement, stamina, visibility, stealth, detection, sound, role recognition, or any gameplay state. No dangling straps or geometry that clips through the full shipped animation set.

### 4.3 Threat character models — three embodied Threats

**Warden:** canonical body/rig and signature silhouette; head and back profile variants; presentation-only telegraph accents; listening/alert stillness; readable recovery pose. Physical trace-reading predator. No teleportation, omniscience, supernatural antlers, or borrowed monster IP.

**Bellman:** deliberate fairground misdirector; restrained host silhouette and one signature tolling prop; prop attachment must be stable and not obscure hand/arm tells. Not a clown, jester or ringmaster. No arbitrary teleporting.

**Breaker:** heavy, grounded physical hunter; clear mass distribution, joint clearance and readable attack limbs; industrial wear without becoming a walking furnace or robot. Avoid oversized appendages that distort apparent reach.

For each Threat build: base rig, canonical body, head/face treatment, back silhouette, hand/foot contact geometry, approved prop attachments, neutral pose, locomotion pose set, ability presentation variants, recovery/defeat presentation if contract exists, collision/hitbox separation and five-map contrast tests.

### 4.4 Environmental Threat model systems

**Tempest — The Forgotten Valley**
- storm-front volume and horizon/cloud-shelf silhouette;
- coherent wind-direction presentation;
- rain and bounded water/flood surface system;
- shoreline, flow and waterline transition meshes;
- localized electrical/grid interruption presentation;
- structural-stress/debris dressing where map contracts authorize;
- high-ground and evacuation route landmarks remain visible.
- Never create a humanoid Tempest model or uncontrolled water volume. Hazard boundaries and timing are server-owned.

**Wildfire — Cinderline Ridge**
- wind-direction and wind-shift presentation;
- bounded fuel-region and ignition-boundary presentation;
- warned ignition markers and readable flame-front perimeter;
- smoke shelf and directional smoke layers;
- firebreak and evacuation route geometry;
- charred/aftermath surface-state variants.
- Never create a humanoid Wildfire model or unbounded spreading fire. Ignition schedule, affected regions, damage and safe routes are server-owned.

## 5. Map-by-map model build kits

All map geometry must bind to the five canonical map manifests and objective graphs. The lists below define model families and authored visual deliverables; they do not add mechanics, routes, objective count, resource yield or coordinates.

### 5.1 The Hollow Forest — Warden

**Landmarks and macro geometry**
- research outpost shell, roof, service wing, antenna and exterior utility annex;
- relay antenna silhouette;
- stone-ring landmark;
- sparse/dense canopy clusters and distant canopy LODs;
- fallen-tree and root-arch route frames;
- forest-edge threshold, path edge and authored rock/root masses.

**Facility and interior kit**
- stairwell/ramp descent modules;
- structural ribs, utility conduit bundles, maintenance panels and emergency wall lights;
- door frames and threshold variants tied to actual route/access state;
- modular interior walls, floors, ceiling supports, windows, boarded/cracked/darkened window variants;
- generator/service bay and exterior cable runs;
- research evidence artifact cluster and sample presentation case;
- extraction preparation equipment only as defined by the approved extraction contract.

**Gameplay prop kit**
- approved facility power/objective panels;
- research sample case;
- noise decoy and noise dampener props only if present in the active item catalog;
- resource nodes and pickup models from the shared resource catalog;
- shared interaction anchor, availability frame, progress attachment and state badge.

**Threat readability**
- Warden base silhouette and ability poses must read against dark trunks, root masses, wet stone and facility interiors.
- No dense foliage, fog, branches or hanging props may mask a committed attack tell or a playable route.

### 5.2 Rookery Fairgrounds — Bellman

**Landmarks and macro geometry**
- midway gateway and ticket booth;
- ride-frame skyline silhouettes and attraction support structures;
- tent/canopy families;
- midway loop landmarks and attraction entrances;
- fairground perimeter fencing and authored openings;
- faded signage frames and large readable directional boards.

**Attraction and dressing kit**
- static ride structure variants with safe, non-interactive silhouettes unless an approved mechanic explicitly enables motion;
- ticket windows, queue rails, booth counters, canvas awnings and weathered timber stalls;
- abandoned prize/display shelves with no loot-like glow or false pickups;
- string-light/fixture geometry with low-effects static fallback;
- paper tickets, torn posters and fairground detritus as dressing only.

**Gameplay prop kit**
- only objective/resource/interactable models found in the Rookery manifest and shared catalog;
- Bellman's single signature tolling prop and attachment;
- interaction anchors and state badges remain shared components.

**Threat readability**
- Bellman's stillness, movement and prop use must remain distinct from animated dressing and ride silhouettes.
- No decorative bell, sign, light pulse or ride movement may impersonate a Threat cue.

### 5.3 Ashglass Foundry — Breaker

**Landmarks and macro geometry**
- furnace stacks and roofline silhouettes;
- main foundry hall shell and yard volumes;
- hard-cover islands already present in the map graph;
- overhead gantries, service platforms and pipe bridges where the manifest defines them;
- glass/slag storage silhouettes and loading-bay frames;
- foundry perimeter and route framing.

**Industrial kit**
- modular wall/roof/floor panels, support columns, catwalk modules and non-traversable distant machinery;
- refractory-lined furnace exterior, exhaust stacks and cooling housings;
- conveyors and rollers as static dressing unless a gameplay contract authorizes motion;
- pipe, valve and cable bundles;
- industrial workbenches, tool racks, scrap containers and ash deposits.

**Gameplay prop kit**
- only manifest-approved foundry objectives, resources and interactables;
- common repair panels, power sockets, objective consoles and state presentation;
- Breaker body/hand/foot geometry and attack tell presentation.

**Threat readability**
- Breaker limb paths and anticipation poses must remain readable against machinery, smoke, furnace lighting and high-contrast metal edges.
- No broad emissive glow or moving machinery may imitate an active attack.

### 5.4 The Forgotten Valley — Tempest

**Landmarks and macro geometry**
- water tower, flood gate, ranger station, broken bridge and signal mast;
- road-cut and levee-opening route frames;
- valley ridge and evacuation vista;
- flooded residential shells and domestic salvage;
- emergency infrastructure and evacuation-route structures.

**Flood/environment kit**
- floodwater surface, shorelines and transition strips;
- culvert mouths, drain grates and visible flow channels;
- flood barrier segments and waterline residue;
- debris caught on railings and fence corners;
- high-ground route landmarks and evacuation signage;
- wet/dry material variants that never replace explicit hazard UI.

**Infrastructure kit**
- emergency power yard, transformer enclosure, service panel and cable runs;
- emergency communications station, radio/console/map board and antenna;
- evacuation route repair props, barriers, guardrails, staging pallets and sealed cases;
- objective and resource models only from the map manifest/catalog.

**Tempest presentation**
- cloud shelf, pressure front, directional rain, wind-bent foliage, bounded current and local grid interruption.
- No water geometry may conceal a boundary or create false walkability. Water rendering and physical hazard volumes are separate.

### 5.5 Cinderline Ridge — Wildfire

**Landmarks and macro geometry**
- ridge skyline and terrain transition silhouettes;
- ranger/firewatch or utility structures only where the manifest specifies them;
- quarry/creek corridor forms only where the manifest specifies them;
- firebreak and evacuation route landmarks;
- lookout and distant horizon silhouette layers.

**Fuel and aftermath kit**
- dry grass/shrub clusters with authored fuel-region metadata kept separate from decorative vegetation;
- charred tree, burned timber, ash deposit, heat-worn rock and oxidized utility fixtures;
- ignition perimeter markers and firebreak transition meshes;
- smoke shelf and wind-direction presentation layers;
- evacuation signs, route frames and shelter landmarks.

**Wildfire presentation**
- warned ignition presentation, bounded flame fronts, directional smoke, ember particles at controlled density and clear safe/unsafe perimeter.
- Decorative fire must not spread or damage. Only the server-authoritative hazard system changes fuel region, damage, or safe route state.

## 6. Shared world prop and gameplay presentation library

Use the canonical model catalog and map/shared catalogs to build reusable families:
- resource nodes: wood, scrap, metal, cloth, food, medical, electrical parts, fuel cells;
- pickups: repair kit, field medkit, backup battery and only other catalog-approved items;
- objective modules: interaction console, power socket, repair panel, progress indicator, map-specific objective assembly;
- shelter family: reinforced shelter, concealed shelter, door, repair panel, storage station, craft station, emergency light;
- construction/placement preview: blueprint ghost, valid/invalid placement presentation, built/damaged/repaired states only if ShelterService supports them;
- doors/gates/hatches: frame, leaf, hinge/pivot, latch, handle, open/closed visual states and collision envelope;
- environmental story clusters, route framing, distant silhouettes and interior modular hardware;
- universal interaction affordances: target anchor, availability frame, progress attachment, state badge, high-contrast outline and reduced-motion emphasis.

No model family creates a new gameplay mechanic by itself. Any proposed prop absent from the current map manifest/shared catalog is a design gap, not permission to add it.

## 7. Cosmetic asset model families

### 7.1 Threat cosmetics — 25 selected concepts

Use [[Production/Ruined Season Shop Catalog Expansion/Threat Cosmetic Revision Design Brief - 25 Concepts]] and [[Production/Ruined Season Shop Catalog Expansion/Threat Cosmetic Production Workstream]]. The 25 concepts remain design candidates, not automatically accepted production assets or launch listings.

- Warden RS-THRT-001–005: five surface/silhouette-safe character presentations.
- Bellman RS-THRT-006–010: five character/prop presentations; preserve the signature prop and hand readability.
- Breaker RS-THRT-011–015: five heavy-body material/presentation variants; preserve readable limb paths and mass.
- Tempest RS-THRT-016–020: five environmental presentation variants, never character skins.
- Wildfire RS-THRT-021–025: five environmental presentation variants, never character skins.

Every cosmetic variant must preserve the same canonical rig, gameplay collision, hitboxes, action timing, telegraph shape/read, detection, visibility, counterplay and hazard boundary. If a visual changes apparent reach or obscures the attack region, reject or revise it.

### 7.2 Emotes — 25 selected concepts

Use [[Production/Ruined Season Shop Catalog Expansion/Emote Revision and Animation Design Brief - 25 Concepts]] and [[Production/Ruined Season Shop Catalog Expansion/Codex Production Prompts - 25 Emotes]]. Build each as a separate animation/prop presentation asset with stable RS-EMOTE ID. Preserve the authored concepts and do not merge distinct clips without review.

### 7.3 Profile banners — 25 selected concepts

Use [[Production/Ruined Season Shop Catalog Expansion/Profile Banner Visual Design and Asset Production Brief - 25 Concepts]] and [[Production/Ruined Season Shop Catalog Expansion/Codex Production Prompts - 25 Profile Banners]]. These are 2D graphic assets, not 3D models. Create source artwork and UI-ready exports with safe-area/crop variants; do not make a 3D prop unless the specific brief explicitly requires it.

### 7.4 Outfit cosmetics — 30 selected concepts

Use the Survivor outfit production pack above. All outfit copies use the same model/asset definition; inventory copy quantity does not create a new mesh. Cosmetic consumption on death is an inventory/economy rule and must not destroy shared asset definitions.

## 8. Model deliverables per asset

A model is not complete when a Part or MeshPart exists. The per-asset handoff must include:
1. editable source or reproducible build procedure;
2. Roblox Model/Folder with stable hierarchy and pivot;
3. collision proxy and collision ownership declaration;
4. attachments and exact names;
5. materials/textures with provenance;
6. state-variant map and authoritative owner;
7. LOD/streaming classification after measurement;
8. mobile/reduced-effects/low-graphics captures;
9. performance measurements on actual target device tiers;
10. five-map/role readability review where applicable;
11. defect list and independent reviewer sign-off;
12. registry update with exact asset version and Roblox asset ID only after verified import/upload.

## 9. Codex preflight and stop conditions

Before creating any asset:
- inspect repository branch, clean/dirty status, current head, open PRs and source manifests;
- inspect active Studio instance, universe/place identity, services, live DataModel and MCP tool capability;
- inspect current rig, animation controller, collision, map scale, camera and device target matrix;
- read each source manifest and resolve every referenced AssetKey;
- compare all existing vault specifications with current game repo and Studio assets;
- create an AssetGapRegister with PRESENT, PARTIAL, MISSING, CONFLICT, BLOCKED and VERIFIED states;
- do not overwrite owner work or create duplicate assets;
- do not edit the live place or publish without explicit environment confirmation and a reversible checkpoint.

**Stop and report** if the active Studio place cannot be identified, rig type is unknown, map manifest conflicts with the runtime graph, a gameplay-critical asset has no source contract, or MCP cannot create/import the required asset format. Never substitute decorative geometry for missing gameplay geometry.

## 10. Acceptance criteria

- [ ] All five maps have complete, manifest-matched model inventories.
- [ ] Every critical model has clear silhouette and explicit collision/state ownership.
- [ ] Three embodied Threat rigs and two environmental Threat presentation systems are distinct.
- [ ] Survivor rig and all 30 outfit variants pass full-animation deformation review.
- [ ] Shared resources, objectives, shelters and interaction affordances map to canonical catalogs.
- [ ] All 25 Threat cosmetics, 25 emotes and 25 banners have stable records and source files; no candidate silently becomes approved.
- [ ] LOD/performance values are measured, not invented.
- [ ] Every model has provenance, preview evidence and independent review.
- [ ] No asset changes gameplay, fairness, accessibility or monetization boundaries.
- [ ] Runtime import and release state are recorded truthfully.

## 11. Related authority

- [[Art/Ruined Season Art Direction Bible]]
- [[Art/Ruined Season 3D Model Asset Catalog and Build Specifications]]
- [[Art/Ruined Season Wave A Individual Model Design Sheets]]
- [[Art/Ruined Season Wave B Supporting Model Design Sheets]]
- [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]]
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]]
- [[Production/Ruined Season Shop Catalog Expansion/Survivor Outfit 3D Modeling Production Pack - 30 Concepts]]
- [[Production/Ruined Season Shop Catalog Expansion/Threat Cosmetic Production Workstream]]
- [[Production/Ruined Season Shop Catalog Expansion/Cosmetic Expansion Master Tracker - 105 Candidates]]


## Research and implementation reliability addendum
Before authoring or importing assets, apply [[Production/Ruined Season Model and Animation Production/Research Addendum - Roblox Studio MCP, Codex Reliability and Asset Verification]]. The addendum defines the Studio MCP tool surface, source-repository reality, AssetGapRegister schema, mesh/rig/replication/performance gates, Codex execution protocol and stop conditions. Treat generated output as CandidateGenerated until integrated and playtested.

## Five-map runtime and streaming research
- [[Production/Ruined Season Model and Animation Production/Research Addendum - Five Map Runtime Contracts Streaming and Navigation]] — reconciles the five approved MapIds against actual source allowlists; defines shared MapManifest, streaming, pathfinding, collision, interaction and five-map acceptance requirements. Read before map authoring or loader integration.

## Branch reconciliation and runtime readiness

Before model batches or map template authoring, apply [[Production/Ruined Season Model and Animation Production/Research Addendum - Five Map Branch Reconciliation Objective Transactions and Runtime Readiness]]. It distinguishes main from divergent five-map implementation branches and records the confirmed manifest/interaction, spawn-marker, Threat runtime and MatchPlace composition blockers. Model generation must not be used to imply a map is RuntimeReady.

## MatchPlace composition prerequisite

Before map-template folders and interaction targets are authored, read [[Production/Ruined Season Model and Animation Production/Research Addendum - MatchPlace Composition Event Ordering Canonical State and Service Ownership]]. Its objective compiler/runtime parity findings mean a model folder hierarchy is not sufficient: every objective, resource, shelter, hazard and extraction target must bind to the selected compiled-manifest/runtime schema and one trusted server interaction gateway.
# Agent 06 — Prototype Asset Provenance Register

**Date:** 2026-12-28  
**Owner:** Agent 06 — Art Direction & Visual Development  
**Status:** Proposed / PrototypeOnly. No owner-approved production assets are created by this register.  
**Authority:** Canonical vault asset lifecycle; related [[Art/Ruined Season 3D Model Asset Catalog and Build Specifications]] and [[Art/Production/2026-12-28 Agent06 Landmark and Threat Prototype to Model Catalog Crosswalk]].

## 1. Batch record

| Field | Record |
|---|---|
| Batch ID | A06-VIS-PROTOTYPE-2026-12-28 |
| Source author | Agent 06 (ChatGPT-authored Luau source) |
| Creation date | 2026-12-28 |
| Source tool | Luau / Roblox Studio Command Bar authoring utility |
| Model family | Five-map landmarks and five-Threat presentation |
| Source files | BuildFiveMapLandmarkPrototype.lua; BuildFiveThreatPresentationPrototype.lua |
| Source version | Landmark-0.1; ThreatPresentation-0.1 |
| Editable source | Canonical vault Source Code/studio; mirrored to derived Afterlife branch |
| Binary deliverables | None. No mesh, texture, animation, audio or image binaries created. |
| External source material | None embedded or linked by these scripts. |
| Rights/provenance | Code-generated Part geometry only; no third-party asset rights asserted. Final asset rights remain open for any future commissioned/generated meshes or textures. |
| Technical metadata | Static anchored Roblox Parts; no custom mesh, texture, rig, animation, sound, prompt or script instances. |
| Dimensions/materials | Visual-study placeholders in source; not approved dimensions, palette values or PBR settings. |
| Dependencies | Agent 03 five-map greybox hierarchy: Workspace.AfterlifeGreyboxMaps (legacy Studio compatibility root), MapId, GreyboxRegions and RegionVolume. Do not rename without coordinated compatibility migration. |
| Runtime consumer | None. Studio-only visual review. |
| Roblox asset IDs | None. No uploads performed. |
| Approval status | Proposed / PrototypeOnly |
| Integration status | Not runtime-integrated; not copied into ServerStorage templates. |
| Verification status | Source-level checks only; no Roblox Studio execution or visual playtest. |

## 2. Landmark assemblies — 17 ModelIds / 72 static Parts

| Map | ModelId | Prototype family | Status |
|---|---|---|---|
| Hollow Forest | HFR_RouteFrame_ForestEdgeWatch | Forest-edge timber marker/canopy silhouette | Proposed |
| Hollow Forest | HFR_Landmark_ResearchOutpost | Research facility exterior spine | Proposed |
| Hollow Forest | HFR_Landmark_ContainmentArch | Underground facility containment arch | Proposed |
| Rookery Fairgrounds | RF_Landmark_LastShowGate | Main gate and marquee crown | Proposed |
| Rookery Fairgrounds | RF_Landmark_MirrorPavilion | Mirror pavilion facade/canopy | Proposed |
| Rookery Fairgrounds | RF_Landmark_CarouselCrown | Carousel mast/crown/outer rim | Proposed |
| Ashglass Foundry | AF_Landmark_FurnaceStack | Furnace body and exhaust stack | Proposed |
| Ashglass Foundry | AF_Landmark_CastingGantry | Casting gantry and hoist block | Proposed |
| Ashglass Foundry | AF_Landmark_CoolingTower | Cooling tower and pipe rack | Proposed |
| Forgotten Valley | VAL_Landmark_CivicBeacon | Civic emergency beacon | Proposed |
| Forgotten Valley | VAL_Landmark_FloodGate | Floodgate control-house landmark; brief ENV3D-FV-001 | Proposed |
| Forgotten Valley | VAL_Landmark_PumpStation | Utility pump station | Proposed |
| Forgotten Valley | VAL_RouteFrame_HighGroundMarker | High-ground route marker | Proposed |
| Cinderline Ridge | CR_Landmark_RangerStation | Ranger station and radio mast | Proposed |
| Cinderline Ridge | CR_Landmark_WaterTank | Water tank and feed pipe | Proposed |
| Cinderline Ridge | CR_Landmark_FireLookout | Fire lookout tower | Proposed |
| Cinderline Ridge | CR_Landmark_Firebreak | Firebreak post/beam identity marker | Proposed |

The 72 Part count is source-authored geometry count, not an optimized part budget or Studio-observed instance count. All parts are anchored, non-collidable, non-touchable and non-queryable. The models carry ModelId, LandmarkId, PrototypeOnly=true and RuntimeReady=false.

## 3. Threat presentation assemblies — 5 ModelIds / 42 static Parts

| Map | Threat | ModelId | Presentation type | Status |
|---|---|---|---|---|
| Hollow Forest | Warden | CHR_Warden_BaseSilhouette | Embodied hunter silhouette | Proposed |
| Rookery Fairgrounds | Bellman | CHR_Bellman_BaseSilhouette | Embodied hunter silhouette | Proposed |
| Ashglass Foundry | Breaker | CHR_Breaker_BaseSilhouette | Embodied hunter silhouette | Proposed |
| Forgotten Valley | Tempest | ENV_Tempest_FieldPresentation | Environmental storm-front study | Proposed |
| Cinderline Ridge | Wildfire | ENV_Wildfire_FieldPresentation | Environmental fire-front/smoke study | Proposed |

The 42 Part count is source-authored geometry count: 8 Warden, 10 Bellman, 10 Breaker, 7 Tempest and 7 Wildfire. No Humanoid, Animator, animation controller, hitbox, ability, damage volume, hazard boundary, sound, prompt or gameplay state is created. Tempest and Wildfire remain environmental Controllers, not creatures.

## 4. Validation and acceptance

Static source checks confirmed:
- all 17 landmark region IDs and five Threat presentation anchors exist in Agent 03's current greybox generator;
- all three Agent 06 scripts have Studio-only guards;
- all builder geometry is anchored, non-collidable, non-touchable and non-queryable;
- all output folders/models/parts are marked PrototypeOnly and RuntimeReady remains false;
- all 22 ModelId values are present in the canonical 3D Model Asset Catalog;
- the validator covers all three prototype folders and includes classifier self-tests;
- 132 unique extracted part-name tokens produce no gameplay-marker false positives, including the permitted CampgroundShelterSign descriptive sign.

Still required before production promotion:
1. Owner/catalog-owner review of all proposed ModelIds and final concepts.
2. Per-asset provenance and rights records for any future non-code deliverable.
3. Studio execution and visual inspection in all five greyboxes.
4. Grayscale, low-light, phone-scale, reduced-effects and accessibility review.
5. Traversal/collision review by Agent 03; gameplay-state and telegraph review by Agent 05; semantic audio/caption review by Agent 07.
6. QA evidence under Agent 08's authorization and acceptance process.
7. Optimized production mesh/material/LOD creation, approved budgets, upload/import records and runtime integration.

No asset may advance from PrototypeOnly based on source creation or static checks alone.

## 5. Source blob provenance

The following Git blob SHAs were fetched from both repositories and confirmed identical at the time of this audit:

| File | Git blob SHA |
|---|---|
| BuildFiveMapLandmarkPrototype.lua | 21ae1a1c1a8bd8ddd21a2e88ff344b9fb94d2752 |
| BuildFiveThreatPresentationPrototype.lua | 0c848a63e14180f44f6b33149a26d5d8f6b918d2 |
| ValidateFiveMapVisualPass.lua | e9f11572d72694f76973dce0c8bb99d1032b3cf3 |
| Agent06VisualPassValidationContract.md | 19c9a0fac3924d0a491d4bc0c8e6f25d9a11fe96 |

Vault branch: agent06/visual-asset-reconciliation-rebased-2026-12-28. Derived Afterlife branch: agent06/five-map-visual-safety-rebased-2026-12-28. These hashes identify source versions; they do not establish execution or production approval.

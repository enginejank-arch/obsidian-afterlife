# Agent 06 — Landmark and Threat Prototype to Model Catalog Crosswalk

**Date:** 2026-12-28  
**Status:** Design crosswalk; proposed IDs are not owner-approved asset records  
**Authority:** [[Art/Ruined Season 3D Model Asset Catalog and Build Specifications]] and the five map/Threat art bibles  
**Implementation:** Agent 06 Studio prototype utilities, kept separate from production/runtime geometry

## 1. Purpose

The 3D Model Asset Catalog currently specifies the Forgotten Valley landmark family, Hollow Forest outpost/canopy family, Warden presentation rig, shelter/resource/objective families, and shared route/interaction kits. Agent 06's first Studio prototype pass also introduces landmark families for Rookery Fairgrounds, Ashglass Foundry and Cinderline Ridge. This crosswalk connects the new prototypes to existing catalog IDs where an exact match exists and proposes stable design IDs where the catalog has a gap.

A prototype assembly is not proof of an authored final mesh, approved asset, licensed deliverable, Roblox upload or runtime integration. The proposed RF/AF/CR/VAL/HFR and non-Warden Threat IDs have now been recorded in the Wave C additions to the canonical 3D Model Asset Catalog; they remain Proposed, not Approved. The Studio builders store the stable design ID in each prototype Model's ModelId attribute.

## 2. Existing catalog mappings

| Prototype assembly | Existing catalog ID / brief | Relationship |
|---|---|---|
| Hollow Forest research spine | HFR_Landmark_ResearchOutpost | Direct silhouette-family match; antenna is a visible subcomponent, not a separate gameplay object. |
| Hollow Forest containment arch | Proposed HFR_Landmark_ContainmentArch | New extension to MOD-002; does not replace ResearchOutpost or RelayAntenna. |
| Forgotten Valley floodgate control house | VAL_Landmark_FloodGate; generated brief ENV3D-FV-001 | Direct landmark match. OBJ_VAL_FloodGateControl remains a separate objective interaction prop, not the same asset. |
| Warden static silhouette | CHR_Warden_BaseSilhouette | Concept-only proxy for the existing Warden base-silhouette brief. No rig or hitbox is created. |

The prototype does not yet instantiate every asset listed in MOD-001 or MOD-002. Water tower, broken bridge, signal mast, levee/road frames, stone ring and some canopy clusters remain separate catalog candidates.

## 3. Proposed map landmark IDs

These identifiers are design proposals only. They are not Roblox asset IDs and do not imply owner approval.

### Rookery Fairgrounds
- RF_Landmark_LastShowGate — main gate / marquee and ticket crown.
- RF_Landmark_MirrorPavilion — reflective facade and torn canopy.
- RF_Landmark_CarouselCrown — carousel mast, crown and outer rim.

### Ashglass Foundry
- AF_Landmark_FurnaceStack — furnace body, hot-face block and exhaust stack.
- AF_Landmark_CastingGantry — gantry supports, crossbeam and hoist block.
- AF_Landmark_CoolingTower — cooling mass, collar and pipe rack.

### Cinderline Ridge
- CR_Landmark_RangerStation — ranger station mass, roof plate and radio mast.
- CR_Landmark_WaterTank — elevated water-storage mass and feed pipe.
- CR_Landmark_FireLookout — lookout tower, cabin and roof.
- CR_Landmark_Firebreak — firebreak post/beam identity marker.

### Forgotten Valley supporting proposals
- VAL_Landmark_CivicBeacon — civic response beacon.
- VAL_Landmark_PumpStation — utility pump house and pipe rise.
- VAL_RouteFrame_HighGroundMarker — high-ground route marker.

### Hollow Forest supporting proposal
- HFR_RouteFrame_ForestEdgeWatch — split timber pylon/crossbar at the forest edge.

## 4. Threat presentation IDs

| Threat | Existing/proposed presentation ID | Type |
|---|---|---|
| Warden | CHR_Warden_BaseSilhouette | Existing catalog concept proxy |
| Bellman | Proposed CHR_Bellman_BaseSilhouette | New embodied hunter silhouette study |
| Breaker | Proposed CHR_Breaker_BaseSilhouette | New embodied hunter silhouette study |
| Tempest | Proposed ENV_Tempest_FieldPresentation | Environmental Controller field study; no creature body |
| Wildfire | Proposed ENV_Wildfire_FieldPresentation | Environmental Controller field study; no creature body |

Tempest and Wildfire are environmental systems. Their IDs must not be placed in a character/creature catalog or used to create humanoid rigs.

## 5. Naming and lifecycle rules

- Preserve existing IDs when the visual family is genuinely the same.
- Use proposed IDs only as design identifiers until the catalog owner reviews them.
- Keep model brief IDs, design IDs, source filenames, Roblox asset IDs and runtime keys as distinct fields.
- A model ID never authorizes gameplay behavior, collision, placement, damage, interaction, telegraph timing or hazard bounds.
- Decorative and gameplay-authoritative components remain separate.
- Record per-asset creator, source, date, tool/model, rights, editable source, binary output, review and integration evidence before promotion.

## 6. Next catalog reconciliation

1. Review the proposed RF/AF/CR/VAL/HFR IDs with the model-catalog owner.
2. Confirm whether any should extend MOD-001/MOD-002 or become separate map modules.
3. Preserve the distinction between VAL_Landmark_FloodGate and OBJ_VAL_FloodGateControl.
4. Add approved IDs to the canonical catalog only after owner review.
5. Update the prototype's LandmarkId attributes to match the accepted catalog record.
6. Do not mark any proposed ID Approved or Integrated from the existence of the greybox assembly.

## Static mapping verification

The current Studio builders assign 22 unique ModelId values across the 17 landmark assemblies and five Threat presentation assemblies. All 22 identifiers were checked against the canonical 3D Model Asset Catalog and found present. This confirms identifier consistency only; all Wave C IDs remain Proposed and no final asset, upload or runtime integration is implied.

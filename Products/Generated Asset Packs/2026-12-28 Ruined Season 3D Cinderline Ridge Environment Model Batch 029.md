# Ruined Season — 3D Cinderline Ridge Environment Model Batch 029

**Date:** 28 December 2026  
**Status:** Written model specification for owner/map review; not production-approved.  
**Source authority:** Cinderline Ridge V1 map specification, approved eight-region route graph, Ruined Season Art Direction Bible, shared material/damage-state standards.  
**Execution boundary:** Written specification only. No meshes, textures, Roblox instances, scripts, imports, tests or published assets created.

## 1. Purpose

Define the missing map-specific ridge, wildfire-response and evacuation environment model families for Cinderline Ridge. The kit supports Ranger Station, Water Tank/Creek, North Firebreak, Quarry, Ridge Road, Lookout, Campground Shelter and Evacuation Staging. It must preserve the approved route graph and existing Wildfire/EnvironmentController role.

## 2. Shared authoring constraints

- Preserve the approved ridge route graph, evacuation access and alternative traversal choices. Do not turn scenic overlooks, firebreaks or quarry cuts into unapproved dead ends.
- Separate visual models from collision, navigation, hazard volumes, controller anchors, objective markers, resource nodes and shelter-zone markers.
- Smoke, ember, ash, heat shimmer, flame and falling timber visuals are not gameplay hazards unless bound to approved EnvironmentController definitions.
- Do not create an active fire spread system, damage volumes, wind simulation, water suppression logic, evacuation AI or destructible trees in the asset layer.
- No vehicle, helicopter, boat or other extraction mechanism is implied by evacuation staging.
- Keep the Wildfire warning cues, Survivor silhouettes, ridge-edge boundaries, route openings and objective markers readable in grayscale and mobile presentation.
- Dimensions, terrain elevations, pivots, collision, LOD, texture resolution, part budgets, streaming bounds and device budgets remain TBD pending Studio review.

## 3. Proposed asset register

| Proposed family ID | Model family | Target region | Role |
|---|---|---|---|
| CR029-RANGER | Ranger station exterior, porch and radio mast kit | Ranger Station | Primary human landmark |
| CR029-WATER | Water tank, pump house, hose and creek-edge kit | Water Tank/Creek | Existing water-system objective context |
| CR029-FIREBREAK | Cleared firebreak edge, marker posts and fireline dressing | North Firebreak | Existing firebreak objective context |
| CR029-QUARRY | Quarry cut, rock benches and static equipment silhouettes | Quarry | Industrial/natural terrain identity |
| CR029-RIDGE | Ridge road, guardrail, retaining wall and switchback kit | Ridge Road | Traversal framing; route width remains reviewable |
| CR029-LOOKOUT | Lookout tower, platform and beacon shell | Lookout | Existing beacon objective context |
| CR029-CAMPGROUND | Cabin, tent, picnic and campground fixture kit | Campground Shelter | Existing shelter landmark |
| CR029-EVAC | Evacuation staging pad, signpost and route-board shell | Evacuation Staging | Existing evacuation objective context; no vehicle/extraction mechanism |
| CR029-CHAR | Charred timber, ash deposits and fire-scarred vegetation kit | Shared | Static aftermath dressing |

All IDs are proposed asset-family labels, not Roblox asset IDs or registered runtime IDs.

## 4. Material and damage direction

- Weathered timber, stone, gravel, oxidized metal, concrete, canvas, ash and restrained heat-scorch transitions.
- Reuse shared material palette, weather-phase and damage-state standards.
- Burnt vegetation is static dressing and must not imply collision, damage, concealment or resource behavior.
- Smoke and ember VFX must not obscure fire warnings, map edges, objectives or controller-readable states.

## 5. Gameplay and technical boundaries

- Models do not implement water-pump progress, firebreak establishment, ridge-route clearance, evacuation signaling, rescue, lookout beacon logic or Wildfire ability execution.
- Water and fuel props are not resource nodes unless separately registered with approved item/resource identities and server behavior.
- Shelter structures are not shelter placement zones; the approved ShelterService/placement adapter owns buildability and placement.
- No asset may remove the ability to counterplay the EnvironmentController or block an evacuation route without an approved map-design change.
- Every proposed asset requires stable source files, provenance/license record, approved import, collision review, LOD/streaming review and map-version binding before production use.

## 6. Approval and production checklist

- [ ] Map owner confirms each proposed family belongs in the approved Cinderline blockout.
- [ ] Technical art approves terrain dimensions, pivots, part/triangle budgets, collision and LOD.
- [ ] Wildfire warning/readability review passes in grayscale, low brightness and mobile settings.
- [ ] Evacuation and alternate routes remain traversable and counterplay remains possible.
- [ ] Models are generated, reviewed, source-controlled, licensed and imported into Studio.
- [ ] Studio traversal, collision, streaming and performance evidence is attached.

**Launch status:** This brief does not satisfy production asset delivery. Cinderline Ridge remains fail-closed and RuntimeReady=false.

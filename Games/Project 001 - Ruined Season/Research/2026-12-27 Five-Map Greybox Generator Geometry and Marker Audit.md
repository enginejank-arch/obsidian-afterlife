# Five-Map Greybox Generator — Geometry and Marker Audit

**Date:** 27 December 2026  
**Project:** Project 001 — Ruined Season  
**Scope:** Static source inspection of five-map Studio greybox generator and validator; map-specific geometry/marker correctness  
**Status:** Static audit only. The generator has not been executed or inspected in Roblox Studio in this audit.  
**Game repo:** `enginejank-arch/Afterlife`  
**Branch:** `codex/rs-three-map-manifest-authoring` (PR #21 child of #16)  
**Source file:** `studio/BuildFiveMapGreyboxes.lua`  
**Blob SHA:** `ffd30907961262d7527cb0c406903f21bba7350b`

## 1. Executive findings

The current Studio generator creates a useful prototype scaffold for checking map IDs, region labels, coarse link topology and marker folders. It is not a playable greybox and several generated markers are incorrectly positioned relative to the map content definitions.

**Two extraction-marker region defects are confirmed from source:**
- Forgotten Valley's final objective belongs to `FV_MOUNTAIN_EVAC_ROUTE`, but the generated extraction marker is positioned at the final region in the array, `FV_UNDERGROUND_SHELTER`.
- Ashglass Foundry's final objective belongs to `AF_SHIPPING_BAY`, but the generated extraction marker is positioned at the final region in the array, `AF_BREAK_ROOM_SHELTER`.

**One shelter-marker placement defect is confirmed:**
- Rookery Fairgrounds has `RF_FIRST_AID_PAVILION` as its intended optional recovery/shelter utility region, but the generator detects shelter zones by searching for the word "SHELTER" in RegionId. No Rookery region ID contains that token, so the fallback shelter marker is placed at the first region, `RF_MAIN_GATE`, rather than the First Aid Pavilion.

**One opening-protection implementation gap is explicit:**
- The generator creates `OpeningProtectionZones`, but each marker is tagged `GameplayProtectionImplemented=false`. These parts do not implement a safe zone, invulnerability, threat action exclusion or interaction protection. They are review markers only.

The generator should be corrected before a first meaningful Studio geometry review. Do not mark any map RuntimeReady based on generation or structural validator output.

## 2. Prototype geometry construction

The inspected generator creates:
- one shared flat ground plane sized 470 × 360 studs;
- boundary walls around the rectangular play area;
- seven or eight region floor tiles per map, each 78 × 68 studs;
- one landmark blockout kit per region;
- one flat asphalt route part per abstract map link, 18 studs wide and approximately the center-to-center distance between region tiles;
- region volumes and hazard-region folders;
- eleven Survivor spawn markers, all located in the first region on one common offset ring;
- one embodied ThreatSpawn or one environment ControllerAnchor in the second region;
- ObjectiveDefinitions, ObjectivePoints, ExtractionPoints, resource placeholder markers, shelter placeholder markers, ThreatAbilityDefinitions and opening-protection markers.

The generator creates all model attributes with:
- `GeometryStatus = "ProvisionalReviewRequired"`;
- `RuntimeReady = false`;
- `ManifestStatus = "DesignOnly"`;
- `PrototypeOnly = true`;
- MapVersion and content/catalog revisions as TBD;
- `NumericTuningApproved = false`.

This is appropriate for a prototype. The physical layout is still a simple, flat blockout. It does not implement authored final terrain, multi-level paths, collision tuning, sightline blockers, validated cover, real hazard boundaries, interactions, objective transactions or extraction logic.

## 3. Region and route geometry construction

Region definitions store region center X/Z coordinates and a landmark kind. All region centers use Y=0. Floors are centered at those coordinates. For each map.links entry, the generator creates a straight, flat road part from one region center to another.

This is a route visualization and basic collision walkway, not the final level path:
- no route bends around obstacles or landmark footprints;
- no elevation/slope or stair/ramp/vertical connector is authored by the route-link generator;
- no alternate corridor widths, cover islands, doors, chokepoints or hazard-affected surfaces are authored by route link;
- no route edge has a server-tested open/closed collision state;
- the route geometry and graph metadata are related, but there is no proof that the path matches the intended tactical route in the blueprint.

The generator's comments correctly say final paths require in-Studio traversal review. Retain that gate.

## 4. Eleven spawn markers — prototype implementation

The generator creates eleven numbered IDs per map:
- HF_SURVIVOR_SPAWN_01..11
- FV_SURVIVOR_SPAWN_01..11
- RF_SURVIVOR_SPAWN_01..11
- AF_SURVIVOR_SPAWN_01..11
- CR_SURVIVOR_SPAWN_01..11

All eleven are placed relative to `map.regions[1]` using one shared ring of offsets:
- X/Z offsets range approximately ±32/±30 studs;
- each marker is 5 × 1 × 5 studs;
- the first region floor is 78 × 68 studs.

The positions fit inside the nominal floor tile with a narrow perimeter margin. However, this does not prove that:
- all eleven avatar bounding boxes and camera viewpoints fit safely;
- all markers have correct floor contact after geometry changes;
- the group can leave the opening through one exit without congestion;
- every marker has a distinct orientation/landmark view;
- each marker is fair against the actual controller start or ControllerAnchor;
- the opening protection footprint covers all relevant approach lanes.

The fixed offset ring should be treated as a seed layout. Final spawn positions require individual review, pairwise clearance tests, server-seeded selection and 1v1/1v11 validation.

## 5. Extraction marker placement — confirmed correction required

The generator creates the FinalEscape marker and later moves all ExtractionPoints children to:
`centers[map.regions[#map.regions][1]] + Vector3.new(0, 2, 0)`.

This uses the last item in the regions array rather than an explicit extraction region.

| Map | Declared final objective region | Current generator extraction position | Result |
|---|---|---|---|
| Hollow Forest | HF_EXTRACTION_CORRIDOR | Last region HF_EXTRACTION_CORRIDOR | Correct by coincidence |
| Forgotten Valley | FV_MOUNTAIN_EVAC_ROUTE | Last region FV_UNDERGROUND_SHELTER | **Wrong** |
| Rookery Fairgrounds | RF_PERIMETER_GATE | Last region RF_PERIMETER_GATE | Correct by coincidence |
| Ashglass Foundry | AF_SHIPPING_BAY | Last region AF_BREAK_ROOM_SHELTER | **Wrong** |
| Cinderline Ridge | CR_EVAC_STAGING | Last region CR_EVAC_STAGING | Correct by coincidence |

**Required generator change:** define an explicit `extractionRegionId` for every map and validate it against the final objective's authored region. Place ExtractionPoints at the server-authored marker coordinate for that region. Do not infer it from region array order. Add a generator test that compares:
- final objective ID;
- objectiveRegions[FinalEscapeObjectiveId];
- extractionRegionId;
- actual generated ExtractionMarker part region/position metadata.

The compiler should require one explicit extraction marker ID and region reference and reject mismatches.

## 6. Rookery shelter marker — confirmed correction required

The current generator checks whether the RegionId contains the string "SHELTER". That heuristic works for several current map IDs but not all:
- Hollow Forest: `HF_SHELTER_CLEARINGS` matches;
- Forgotten Valley: `FV_HIGH_GROUND_SHELTER_ZONES` and `FV_UNDERGROUND_SHELTER` match;
- Ashglass Foundry: `AF_BREAK_ROOM_SHELTER` matches;
- Cinderline Ridge: `CR_CAMPGROUND_SHELTER` matches;
- Rookery Fairgrounds: `RF_FIRST_AID_PAVILION` does not match, so the fallback ShelterCandidate is placed at `RF_MAIN_GATE`.

**Required generator change:** declare an explicit `shelterRegionIds` array per map. For Rookery, it should identify `RF_FIRST_AID_PAVILION` as the intended candidate shelter/utility region. Validate each shelter marker's RegionId against the explicit manifest instead of using string matching. A lack of a matching region should fail or produce a visible review warning rather than silently place it in the opening region.

## 7. Opening-protection markers are not functional protection

The generator creates:
- `SurvivorOpeningPocket` at the first region center;
- `FirstObjectiveInteraction` at the first objective's declared region center.

Both are transparent forcefield parts with CanCollide/CanTouch/CanQuery false and `GameplayProtectionImplemented=false`.

These markers do not prevent:
- Threat ability activation or target selection;
- Root Snare placement;
- environmental hazard targeting;
- damage/effects;
- route denial or objective interruption.

This is a useful annotation for level-design review only. The runtime protection policy needs a server-owned ProtectedVolume/ThreatActionExclusion definition and tests. A volume marker alone is not a gameplay rule.

## 8. Objective/resource/shelter placeholders

### Objective points
The generator creates one marker per non-FinalEscape objective and then moves each to the region specified by `map.objectiveRegions`. This region assignment is useful. However:
- all ProximityPrompts are disabled;
- objective descriptions explicitly say "PROTOTYPE ONLY";
- the actual interaction sequences, required tools/items, progress stages and fallback paths are not encoded;
- the extraction prompt is also disabled.

Do not treat them as functional prompts or objective logic.

### Resource points
The generator creates one `ResourceNodeCandidate` per region with `ResourceKind="TBD"` and `Yield="TBD"`. These are generic placement placeholders; no ResourceId, ItemId, claim/respawn rules or fallback graph is encoded.

### Shelter points
Markers use `ShelterProfile="TBD"`, with no footprint, protection, owner, placement, health or structural behavior.

### Threat ability definitions
Each map gets Configuration entries with AbilityId and `AuthoringStatus="NeedsApprovedEffectAndNumericTuning"`. These are catalog markers, not implemented effects.

## 9. Required fixes before first Studio review

1. Replace array-order extraction placement with explicit extractionRegionId and validate it.
2. Replace string-based shelter detection with explicit shelterRegionIds; put Rookery candidate at First Aid Pavilion.
3. Define spawn marker orientations and placement evidence; evaluate full group clearance, not just marker count.
4. Reconcile all 11 numbered spawn IDs with Luau manifest projection and template marker set.
5. Keep OpeningProtectionZones labeled as review-only until a server-owned protection contract exists; do not call them safe zones.
6. Keep resource/shelter/ability/objective marker folders as prototype-only with explicit review status.
7. Add region-specific route profiles; the current flat center-to-center links cannot prove tactical route identity.
8. Use navmesh preflight, physical traversal and actual 1v1/1v11 tests after generation.
9. Capture exact generator revision, map revision, Studio version and screenshots/recording for each run.
10. Do not copy Workspace prototypes to production ServerStorage maps until owner review and a versioned template-authoring pass.

## 10. Cross-reference

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Map Design Completion and Codex Execution Tracker]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Interaction and World-State Registry]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Disaster Controller Command Deck UI and Network Contract]]
- [[Architecture/2026-12-27 Five-Map Code PR Stack and Source Reconciliation]]

**Limitations:** this audit reads code and map data only. The generator was not run; positions, geometry, navmesh, collision, camera, device layout, physical traversal and all Studio behavior remain unverified.


## 11. Validator audit — checks that are present and gaps that remain

The companion script `studio/ValidateFiveMapGreyboxes.lua` was inspected at blob SHA `335854727b3ecfc088a672126d94dd1ae99b1587`. It correctly declares in its header that it checks structure/stable IDs only and does not validate geometry, traversal, balance, accessibility, performance, runtime or production readiness.

### Checks that are actually implemented
- Exactly five named map models are expected under Workspace.AfterlifeGreyboxMaps.
- Model attributes must remain PrototypeOnly=true and RuntimeReady=false; MapVersion and catalog versions must remain TBD; NumericTuningApproved=false.
- ControllerMode and expected controller marker presence are checked.
- Required prototype folders include geometry, regions, boundaries, opening protection, hazard zones, objective definitions/points, extraction points, SurvivorSpawns and ability definitions.
- Each expected region must have a region folder, floor tile, landmark base and hazard RegionVolume.
- Abstract route attributes FromRegionId/ToRegionId are used to build undirected adjacency and BFS checks that all region IDs are connected.
- Exactly four map boundary parts are required.
- Opening protection marker kinds and region IDs are checked, and the validator explicitly requires GameplayProtectionImplemented=false for prototype volumes.
- Exactly eleven Survivor spawn children are checked by count, each must be a BasePart with SpawnRole=Survivor and PrototypeOnly=true, names must be unique.
- Objective definitions, RequiredPlayers=1, dependency strings and exactly one FinalEscape definition are checked.
- Objective DAG cycles/unknown edges are checked.
- ObjectivePoints must have unique ObjectiveId, valid ObjectiveRegionId, a known objective, and a ProximityPrompt child.
- FinalEscape must not use a generic ObjectivePoint marker.
- Exactly one ExtractionPoints BasePart is checked.
- Required AbilityIds must be present; missing cooldown/warning/active/effect/allowed-region attributes are reported as blockers.
- Geometry/traversal human review and version/readiness are always reported as blockers.

### Important gaps that the current validator does not check
1. **Extraction region identity:** it checks one extraction part exists, but does not compare the marker's RegionId or position against the final objective's declared extraction region. This is why the Forgotten Valley/Ashglass placement bug can pass structural validation.
2. **Exact spawn-ID set:** it checks 11 unique BaseParts, but not exact membership in the compiled/YAML eleven-ID candidate list. An arbitrary set of 11 unique names can pass. It does not test 1v1 spawn selection fairness.
3. **Objective prompt usability:** it checks that a ProximityPrompt child exists, but does not check Enabled, correct action text, input mode, hold semantics or that a server interaction handler exists. The generator disables every prototype prompt, so a structurally present prompt is not a usable objective.
4. **Resource folder:** the required semantic folder check does not include `ResourceSpawns`; the current generic placeholder resource nodes are not checked for count, region, ResourceId, ItemId, fallback, enabled/disabled state or transaction behavior.
5. **Shelter folder:** the required semantic folder check does not include `ShelterZones`; the generic shelter placeholder markers are not checked for count, region, BuildableId, placement footprint or protected-volume overlap.
6. **Route physical geometry:** BFS uses only the route part's FromRegionId/ToRegionId attributes. It does not verify corridor overlap with region floors, actual touching/connection, width, floor continuity, slopes, collision, headroom or physical character traversal.
7. **Spawn placement quality:** it does not check spawn floor grounding, avatar bounding-box separation, camera/egress clearance, protected zone coverage, controller line of sight or route-to-first-objective from each marker.
8. **Opening protection implementation:** it confirms markers are explicitly not implemented; it does not and cannot certify runtime ability/hazard exclusion.
9. **Hazard bounds:** it checks presence of a RegionVolume but not hazard footprint, overlaps with objective/spawn/extraction zones, route invariant or safe shelter invariant.
10. **Extraction readiness:** it checks the marker count only, not final objective/marker linkage, marker placement, protected approach or per-user escape behavior.
11. **Ability profile completeness:** it only records missing attributes as blockers; it does not validate positive/finite ranges, warning/active/cooldown values, counterplay, region eligibility parity or implemented effects.
12. **Streaming/device/accessibility:** no stream-out/revisit, mobile, gamepad, PreferredTextSize, ReducedMotion, low-graphics or real-device performance checks exist.

### Required validator revision before claiming a useful greybox pass
- Add `expectedSpawnMarkerIds` and require exact set equality between eleven expected IDs, manifest IDs and actual template children.
- Add `extractionRegionId`; require the final objective's objectiveRegions entry and extraction marker RegionId to match exactly.
- Add explicit `shelterRegionIds` per map; require at least the intended shelter markers in those named regions, no heuristic string matching.
- Require `ResourceSpawns` and `ShelterZones` folders and validate all placeholder/resource/placement markers are accounted for and explicitly prototype-only.
- Report disabled prompts as "interaction not implemented"; do not count them as usable objectives. On production templates, validate the stable InteractionId and trusted server interaction binding instead of prompt properties alone.
- Validate route geometry AABB/overlap and floor continuity as a static preflight, then require Studio navmesh and actual Survivor traversal.
- Add spawn floor/clearance/egress and spawn-pair line-of-sight checks.
- Validate protected volume, hazard, objective, resource, shelter, route and extraction overlaps.
- Keep the existing unconditional blocker output for geometry/traversal, versions and runtime approval until human evidence is attached.

**Conclusion:** the existing validator is a useful structural smoke check, not a map topology or gameplay validator. It can pass while extraction/shelter placements are wrong and objective prompts remain disabled.

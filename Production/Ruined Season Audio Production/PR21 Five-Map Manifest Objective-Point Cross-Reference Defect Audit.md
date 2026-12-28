# Ruined Season — PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit

**Version:** 1.0  
**Review date:** 27 December 2026  
**Status:** Static draft-branch audit; defects identified; no PR changes made  
**Repository:** enginejank-arch/Afterlife  
**Source branch:** codex/rs-three-map-manifest-authoring  
**Source PR:** [PR #21 — align and author all five V1 map manifests](https://github.com/enginejank-arch/Afterlife/pull/21)

## 1. Executive finding

The PR #21 description states that each objective point is bound to the exact region selected by the greybox generator's objectiveRegions map, and that objective IDs/dependencies resolve between the manifests and generator.

A source comparison found a more serious integrity defect: in the Rookery Fairgrounds, Ashglass Foundry and Cinderline Ridge YAML manifests, multiple ObjectivePoints currently reuse the first required ObjectiveId and the first objective's RegionId instead of the objective and region that the point represents.

This is not a cosmetic issue. If the manifest compiler or an ObjectiveInteractionAdapter consumes those records, progress may be credited to the wrong ObjectiveId and the wrong sound/caption/UI milestone may fire. It can also hide an incomplete objective because every physical prompt may advance the first node.

The findings below are from a static fetch of PR #21 head branch source. They are not a claim that the PR is merged, the map has been loaded, or the issue has been reproduced in Studio.

## 2. Evidence and branch provenance

- PR #21 head branch: codex/rs-three-map-manifest-authoring
- PR #21 head SHA: 92efc7b42a6d92a02b9b9416400ab1e131758505
- PR #21 base branch: implementation/five-map-greybox-authoring
- PR #21 is open and draft.
- The branch was compared with PR #40's codex/rs-threat-service branch: the refs are divergent (176 commits ahead / 76 behind in the inspected compare). Therefore do not assume PR #21 manifest content is already consumed by PR #35 or PR #40.
- The PR body reports static source-level validation; no Luau/Studio execution or physical map traversal is claimed.

Relevant source paths:
- Design/Maps/RookeryFairgrounds.manifest.yaml
- Design/Maps/AshglassFoundry.manifest.yaml
- Design/Maps/CinderlineRidge.manifest.yaml
- Design/Maps/ForgottenValley.manifest.yaml
- Design/Maps/HollowForest.manifest.yaml
- studio/BuildFiveMapGreyboxes.lua
- Design/MapTemplateAuthoringContract.md

## 3. Defect detail

### 3.1 Rookery Fairgrounds / Bellman

Source file: Design/Maps/RookeryFairgrounds.manifest.yaml

The objectivePoints list currently gives all six of these point records:
- INT_RF_MAINTENANCE_ACCESS
- INT_RF_POWER_CONTROL
- INT_RF_PERIMETER_RELEASE
- INT_RF_RESCUE_SIGNAL
- INT_RF_INCIDENT_LEDGER
- INT_RF_PUBLIC_LIGHTS

the same fields:
- objectiveId: RF_FIND_MAINTENANCE_ACCESS
- regionId: RF_MAINTENANCE_TUNNEL

But their associated interaction/objective identities are distinct:
- INT_RF_MAINTENANCE_ACCESS → RF_FIND_MAINTENANCE_ACCESS
- INT_RF_POWER_CONTROL → RF_RESTORE_FAIR_POWER
- INT_RF_PERIMETER_RELEASE → RF_RELEASE_PERIMETER_GATE
- INT_RF_RESCUE_SIGNAL → RF_ACTIVATE_RESCUE_SIGNAL
- INT_RF_INCIDENT_LEDGER → RF_RECOVER_INCIDENT_LEDGER (optional)
- INT_RF_PUBLIC_LIGHTS → RF_RESTORE_PUBLIC_LIGHTS (optional)

The generator's objectiveRegions table sets:
- RF_FIND_MAINTENANCE_ACCESS → RF_MAINTENANCE_TUNNEL
- RF_RESTORE_FAIR_POWER → RF_SERVICE_YARD
- RF_RELEASE_PERIMETER_GATE → RF_PERIMETER_GATE
- RF_ACTIVATE_RESCUE_SIGNAL → RF_PERIMETER_GATE
- RF_EXTRACTION_READY → RF_PERIMETER_GATE

The four required point mappings after the first therefore disagree with the generator region table. Optional point regions must be authored and checked against their own intended region; do not assume the first required region is correct for optional content.

**Required correction:** bind each point's objectiveId to its corresponding interaction/ObjectiveId. Set the four required point regions to the generator's exact objectiveRegions. Define and validate a deliberate region for each optional point. Do not silently move objective interactions into the Maintenance Tunnel.

### 3.2 Ashglass Foundry / Breaker

Source file: Design/Maps/AshglassFoundry.manifest.yaml

The objectivePoints list currently gives all six point records:
- INT_AF_CONTROL_STATION
- INT_AF_FURNACE_STABILIZE
- INT_AF_CLEAR_SHIPPING
- INT_AF_SHIPPING_GATE
- INT_AF_SAFETY_LIGHTS
- INT_AF_SHIFT_RECORDS

the same fields:
- objectiveId: AF_LOCATE_CONTROL_STATION
- regionId: AF_CONTROL_LOFT

Their intended objective identities are:
- INT_AF_CONTROL_STATION → AF_LOCATE_CONTROL_STATION
- INT_AF_FURNACE_STABILIZE → AF_STABILIZE_FURNACE
- INT_AF_CLEAR_SHIPPING → AF_CLEAR_SHIPPING_ROUTE
- INT_AF_SHIPPING_GATE → AF_RELEASE_SHIPPING_GATE
- INT_AF_SAFETY_LIGHTS → AF_RESTORE_SAFETY_LIGHTS (optional)
- INT_AF_SHIFT_RECORDS → AF_RECOVER_SHIFT_RECORDS (optional)

The generator's objectiveRegions table sets:
- AF_LOCATE_CONTROL_STATION → AF_CONTROL_LOFT
- AF_STABILIZE_FURNACE → AF_FURNACE_HALL
- AF_CLEAR_SHIPPING_ROUTE → AF_SHIPPING_BAY
- AF_RELEASE_SHIPPING_GATE → AF_SHIPPING_BAY
- AF_EXTRACTION_READY → AF_SHIPPING_BAY

The required points after the first are incorrectly mapped to Control Loft. Optional point regions require explicit authored mapping as well.

The PR21 manifest also places AF_EXTRACTION_MARKER_01 in AF_BREAK_ROOM_SHELTER, while the map specification and generator's final extraction/route graph place the extraction approach in AF_SHIPPING_BAY.

**Required correction:** bind all point records to their matching objective IDs, set required point regions to the generator mapping, explicitly place optional points in approved regions, and reconcile the extraction marker to the approved map graph. Current evidence points to AF_SHIPPING_BAY; keep this blocked until the exact branch's canonical MapSpec/generator contract agrees.

### 3.3 Cinderline Ridge / Wildfire

Source file: Design/Maps/CinderlineRidge.manifest.yaml

The objectivePoints list currently gives all six point records:
- INT_CR_WATER_PUMP
- INT_CR_FIREBREAK
- INT_CR_RIDGE_ROUTE
- INT_CR_EVAC_SIGNAL
- INT_CR_RESCUE_CAMPERS
- INT_CR_LOOKOUT_BEACON

the same fields:
- objectiveId: CR_RESTORE_WATER_PUMP
- regionId: CR_WATER_TANK_CREEK

Their intended objective identities are:
- INT_CR_WATER_PUMP → CR_RESTORE_WATER_PUMP
- INT_CR_FIREBREAK → CR_ESTABLISH_FIREBREAK
- INT_CR_RIDGE_ROUTE → CR_CLEAR_RIDGE_ROUTE
- INT_CR_EVAC_SIGNAL → CR_SIGNAL_EVACUATION
- INT_CR_RESCUE_CAMPERS → CR_RESCUE_CAMPERS (optional)
- INT_CR_LOOKOUT_BEACON → CR_ACTIVATE_LOOKOUT_BEACON (optional)

The generator's objectiveRegions table sets:
- CR_RESTORE_WATER_PUMP → CR_WATER_TANK_CREEK
- CR_ESTABLISH_FIREBREAK → CR_NORTH_FIREBREAK
- CR_CLEAR_RIDGE_ROUTE → CR_RIDGE_ROAD
- CR_SIGNAL_EVACUATION → CR_EVAC_STAGING
- CR_EXTRACTION_READY → CR_EVAC_STAGING

The required firebreak, route-clear and evacuation-signal point regions are therefore inconsistent with their actual objective region assignments. The two optional point regions should be set to their actual authored content region: likely CR_CAMPGROUND_SHELTER for rescue and CR_LOOKOUT for beacon, matching the map's region plan, but confirm against the final objective/route graph before accepting.

**Required correction:** bind all point records to their intended ObjectiveIds, required regions to the exact generator map, and optional regions to deliberate authored locations. Verify optional objective regions are included in manifest region arrays and in the compiled objective-point graph.

### 3.4 Forgotten Valley / Tempest

The reviewed objectivePoints sample is consistent:
- INT_FV_POWER_PANEL → FV_RESTORE_POWER in FV_UTILITY_DISTRICT
- INT_FV_COMMS_CONSOLE → FV_RESTORE_COMMS in FV_CIVIC_EMERGENCY_DISTRICT
- INT_FV_ROUTE_DEBRIS → FV_CLEAR_EVAC_ROUTE in FV_MOUNTAIN_EVAC_ROUTE
- INT_FV_EVAC_STAGING → FV_STAGE_EVACUATION in FV_MOUNTAIN_EVAC_ROUTE
- INT_FV_RESCUE → FV_RESCUE_SURVIVORS in FV_RESIDENTIAL_DISTRICT
- INT_FV_BEACON → FV_RESTORE_BEACONS in FV_CIVIC_EMERGENCY_DISTRICT

No corresponding point-to-objective or point-to-region mismatch was identified in the inspected sample. This does not imply a full schema or Studio audit passed.

### 3.5 Hollow Forest / Warden

The reviewed objectivePoints sample is consistent:
- INT_HF_FACILITY_ACCESS → HF_DISCOVER_ACCESS in HF_FOREST_EDGE
- INT_HF_FACILITY_SYSTEM → HF_RESTORE_FACILITY in HF_FACILITY_INTERIOR
- INT_HF_EXTRACTION_PREP → HF_PREPARE_EXTRACTION in HF_FACILITY_EXTERIOR
- INT_HF_EXTRACTION_ACTIVATE → HF_ACTIVATE_EXTRACTION in HF_EXTRACTION_CORRIDOR
- INT_HF_RESEARCH_CACHE → HF_RECOVER_RESEARCH in HF_UNDERGROUND_FACILITY
- INT_HF_SAFE_ROUTE → HF_ESTABLISH_SAFE_ROUTE in HF_SHELTER_CLEARINGS

No corresponding point-to-objective or point-to-region mismatch was identified in the inspected sample. This does not imply a full schema or Studio audit passed.

## 4. Why the defects matter to audio and gameplay integrity

The point's ObjectiveId is the key that connects:
- trusted world interaction;
- ObjectiveService progress;
- objective-specific milestone counters;
- objective completion and dependency unlock;
- HUD objective state and caption;
- audio cue selection.

If a required point is accidentally mapped to another ObjectiveId, the wrong node can receive progress. The audio system must not compensate with local marker-specific sounds because that would hide the underlying gameplay data error.

The compiler and source validation must enforce:
1. Every ObjectivePoint has one unique PointId and exactly one valid ObjectiveId.
2. The ObjectiveId exists in the same map's objective catalog.
3. The point's interaction ID resolves to the matching InteractionDefinition.
4. The point's regionId equals the canonical ObjectiveRegionId for that objective.
5. Optional objectives resolve as optional nodes and never become required extraction prerequisites.
6. Required objective points cannot all be aliased to one first objective.
7. Every required objective has exactly the expected number/type of server-authorized interaction points.
8. Extraction marker region matches the approved map extraction region.
9. Compiled manifest produces a deterministic cross-reference report including source row, expected ID/region and actual ID/region.
10. Any mismatch fails compilation and blocks the map, not silently repaired through name inference.

## 5. Audio-specific acceptance tests

- Triggering the Rookery Power Control point only changes RF_RESTORE_FAIR_POWER; it cannot advance RF_FIND_MAINTENANCE_ACCESS.
- Triggering Rookery perimeter release only completes RF_RELEASE_PERIMETER_GATE.
- Rookery incident ledger/public-light points cannot advance the required chain.
- Triggering Ashglass furnace stabilization only advances AF_STABILIZE_FURNACE; it cannot complete AF_LOCATE_CONTROL_STATION.
- Ashglass route clear/gate points advance only their matching nodes.
- Triggering Cinderline firebreak/route/signal points advances only their matching ObjectiveIds.
- Cinderline optional rescue/beacon progress is never broadcast as a required-objective completion.
- Each ObjectiveId drives its own milestone counter and AudioKey; progress on one node cannot suppress another node's milestone.
- No sound is selected from point names, UI labels, or string-substring heuristics.
- A failed compiler validation emits no world success cue and prevents map readiness.
- Audio event bridge only consumes the corrected compiled manifest's stable ObjectiveId and committed ObjectiveService outcome.

## 6. Repair checklist for PR #21 / follow-on manifest stack

- [ ] Correct RF objective point ObjectiveId values and regions.
- [ ] Correct AF objective point ObjectiveId values and regions.
- [ ] Correct CR objective point ObjectiveId values and regions.
- [ ] Resolve all optional objective point regions with explicit canonical objective-region assignments.
- [ ] Reconcile AF extraction marker region against AF map spec and generator.
- [ ] Add a manifest-to-generator validator for every point, not just an objective ID list or region list.
- [ ] Add a runtime MapManifestCompiler validation for ObjectivePoint-to-InteractionDefinition parity.
- [ ] Add positive and negative tests for wrong ObjectiveId, wrong regionId, required-to-optional mixup, duplicate point mapping and extraction-region mismatch.
- [ ] Re-run source checks after the correction commit; then inspect in Studio.
- [ ] Keep RuntimeReady=false until the full manifest, templates, gameplay, content versions and physical tests are approved.

## 7. Sources and cross-references

Internal:
- [PR #21 — manifest authoring](https://github.com/enginejank-arch/Afterlife/pull/21)
- [PR #35 — manifest compiler integration](https://github.com/enginejank-arch/Afterlife/pull/35)
- [MapTemplateAuthoringContract.md on PR #21 head](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-three-map-manifest-authoring/Design/MapTemplateAuthoringContract.md)
- [Five-map greybox generator on PR #21 head](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-three-map-manifest-authoring/studio/BuildFiveMapGreyboxes.lua)
- [Rookery Fairgrounds manifest on PR #21 head](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-three-map-manifest-authoring/Design/Maps/RookeryFairgrounds.manifest.yaml)
- [Ashglass Foundry manifest on PR #21 head](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-three-map-manifest-authoring/Design/Maps/AshglassFoundry.manifest.yaml)
- [Cinderline Ridge manifest on PR #21 head](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-three-map-manifest-authoring/Design/Maps/CinderlineRidge.manifest.yaml)
- [[Five-Map Audio Cue Ledgers and Runtime Source Reconciliation]]
- [[Threat Runtime Audio Integration and Ability Profile Audit]]

**Boundary:** This is a source-level draft branch review. The PR was not edited, no PR comments or review request were submitted, no manifest was changed in the game repository, and no Studio/compiler tests were executed.


## 3.6 Compiler integration gap — the point graph is not in the compiled contract

A second, separate gap means fixing the YAML alone is not enough.

The inspected PR #40 source branch's MapManifestCatalog.lua is explicitly a code projection of design-only manifests. Its map definitions contain Regions, RequiredObjectives, OptionalObjectives, ThreatAbilities, HazardZones, Resources and ShelterZones. The inspected projection does not include the PR #21 YAML's Interactions or ObjectivePoints arrays.

The same branch's MapManifestCompiler.lua compiles Regions, Objectives, HazardZones, Resources, ShelterZones, ThreatAbilities, ProtectedVolumes, SurvivorSpawnCandidates and extraction marker identifiers. Its compiled result has Objectives but no ObjectivePoints, InteractionDefinitions or an objective-point-to-region crosswalk.

Consequences:
- PR #21 YAML contains point/interaction relationships that are not represented in the PR #40 runtime code projection.
- The production compiler cannot validate data that is absent from its input schema.
- PR #21's static assertions over YAML/generator do not prove PR #35/40 compiler parity.
- Even after the ObjectivePoint rows are corrected, runtime code can still load an independent catalog projection that lacks the relationships.
- A prompt may be placed and carry a copied ObjectiveId, but no compiled-manifest guarantee currently proves it matches a canonical interaction definition and its objective region.

**Required architectural correction:**
1. Establish one canonical, versioned manifest source and one documented projection pipeline. If YAML remains the authoring source, the generator/importer must deterministically project the YAML into the runtime MapManifestCatalog without lossy field omission.
2. Add structured Interactions and ObjectivePoints to the typed manifest schema and immutable compiled output. Include PointId, InteractionId, ObjectiveId, RegionId, world marker reference, action type, phase/role policy reference and server-owned progress/requirements profile reference. Do not trust client-supplied progress.
3. Compile/validate one-to-one links between each ObjectivePoint and its InteractionDefinition; require the InteractionDefinition's ObjectiveId to equal the point ObjectiveId.
4. Validate each point's RegionId against the canonical ObjectiveRegionId for that objective and validate that the region exists in the same manifest.
5. Require optional objective point definitions to resolve to optional nodes and prevent optional points from changing required graph dependencies.
6. Keep final extraction readiness separate from individual escape markers and validate the extraction marker region against the map's canonical extraction approach.
7. Include a deterministic compiled crosswalk/hash in the MatchContext so every runtime adapter and audio event resolves the exact same MapVersion/ObjectiveGraphVersion.
8. Add tests proving a wrong ObjectiveId, wrong RegionId, missing interaction, duplicate point, optional/required mismatch or extraction-region mismatch makes compilation fail closed.

**Audio dependency:** The audio adapter must consume the committed ObjectiveService outcome for the exact compiled ObjectiveId, and the source marker/interaction should be traceable to that same compiled record. Never infer the ObjectiveId from marker name, display text or local prompt. A wrong point mapping must block map readiness; do not compensate with marker-specific sound code.

This compiler schema omission was verified by static source inspection of the PR #40 head. It is a cross-branch integration gap, not proof that PR #21 or PR #35 source has been merged or runtime-executed.


## 3.7 Greybox validator coverage gap — a green prototype check does not validate YAML

The PR #21 Studio validator was also inspected. It starts from Workspace.AfterlifeGreyboxMaps, uses its own hard-coded expected map regions/objectives/dependencies/abilities, and validates the generated prototype's ObjectivePoints children and their ObjectiveId/ObjectiveRegionId attributes. It does not load or parse the five PR21 YAML manifest files, nor compare YAML ObjectivePoints to YAML Interactions.

Therefore, a passing ValidateFiveMapGreyboxes.lua run would only establish that the generated prototype matches the validator's own expected table. It would not detect the repeated wrong ObjectiveIds/regions in the YAML ObjectivePoints tables described above.

A second parity example: the validator's hard-coded Rookery expectation for RF_RESTORE_PUBLIC_LIGHTS has no dependency, while the PR21 Rookery YAML declares dependencies: [RF_RESTORE_FAIR_POWER]. The validator and YAML therefore do not describe the same objective graph. Resolve this mismatch against the canonical map spec/owner intent and make both inputs compile from one canonical objective graph.

**Required validation architecture:**
- One canonical objective/interaction/region source feeds both Studio generation and production manifest compilation.
- The Studio validator validates generated geometry against that compiled manifest, not an independent duplicated expected table.
- A separate static YAML/schema validator loads all five actual YAML manifests and checks all point/objective/interaction/region/dependency links.
- The test suite includes a deliberately corrupted manifest and proves compilation/validation fails when a point's ObjectiveId or RegionId is changed while the greybox remains unchanged.
- CI must report YAML schema validation, compiler validation, generated prototype structure validation and physical Studio review as separate evidence classes.

A green greybox validation must not be used as evidence that the YAML files or runtime compiled manifest are correct.


## 8. Latest optional-dependency cross-check — snapshot delta

A refresh of the current PR #21 head YAML showed that the earlier Ashglass optional dependency finding in [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]] is stale for the latest fetched snapshot: AF_RESTORE_SAFETY_LIGHTS now has an empty dependency list, matching the current generator/validator expectation. Do not carry that older mismatch forward as a current defect.

The current confirmed optional dependency mismatch is Rookery Fairgrounds:
- PR #21 YAML: RF_RESTORE_PUBLIC_LIGHTS depends on RF_RESTORE_FAIR_POWER.
- Current generator and validator expected tables: no dependency.
Resolve the canonical design choice and make the YAML, generated prototype and compiler share one source of truth.

This update does not change the three map ObjectivePoint defects or the manifest-compiler omission documented above.


## 9. Correction and expansion — generator extraction placement, 27 December 2026

A fresh source-level inspection of PR #21 BuildFiveMapGreyboxes.lua changes the explanation in the earlier Ashglass extraction note. The map specification's intended extraction region is AF_SHIPPING_BAY, but the generator does **not** select that region through its objectiveRegions table. It assigns every generated extraction marker to the last element of the map's ordered regions array. Because AF_BREAK_ROOM_SHELTER is last in Ashglass, the generated marker is placed there. The earlier wording that attributed the AF_SHIPPING_BAY placement to the generator is inaccurate; the canonical Ashglass map specification, not the current generator placement, is the basis for AF_SHIPPING_BAY.

The same last-region behavior reveals an additional Forgotten Valley defect:
- YAML extraction marker: FV_MOUNTAIN_EVAC_ROUTE (correct).
- Generator's last region: FV_UNDERGROUND_SHELTER (incorrect generated placement).
- Validator: counts one extraction BasePart only; does not validate its marker ID or region.

Current generator last-region comparison:
- Hollow Forest: HF_EXTRACTION_CORRIDOR — coincides with intended extraction region.
- Forgotten Valley: FV_UNDERGROUND_SHELTER — should be FV_MOUNTAIN_EVAC_ROUTE.
- Rookery Fairgrounds: RF_PERIMETER_GATE — coincides with intended extraction region.
- Ashglass Foundry: AF_BREAK_ROOM_SHELTER — should be AF_SHIPPING_BAY.
- Cinderline Ridge: CR_EVAC_STAGING — coincides with intended extraction region.

This means Ashglass has both a YAML extraction-region error and a generator placement error, while Forgotten Valley has a generator-only region mismatch in this snapshot. The prototype validator cannot detect either because it checks only extraction marker count.

The PR #21 generator/validator root cause and the PR #35 compiler projection gap are documented in [[Development Intelligence/Deep Research - Five-Map Canonical Manifest Pipeline and Interaction Crosswalk Audit 2026-12-27]]. That audit supersedes the earlier assumption about the generator's extraction-region selection. Add an explicit ExtractionRegionId to the canonical typed manifest; drive generation and compile-time/template validation from that ID. Do not use ordered-array position as a semantic region selector.

# Deep Research — PR #21 Five-Map Manifest Draft and Controller Proposal Reconciliation

**Review date:** 2026-12-27  
**Status:** Static review of an open draft PR and its source branch. No PR merged, Studio execution or tests run.  
**PR:** [enginejank-arch/Afterlife #21 — feat(maps): align and author all five V1 map manifests](https://github.com/enginejank-arch/Afterlife/pull/21)  
**Base:** `implementation/five-map-greybox-authoring` @ `01930339c25ceb065c74e8f9c4bc3eceb51b83c3`  
**Head:** `codex/rs-three-map-manifest-authoring` @ `92efc7b42a6d92a02b9b9416400ab1e131758505`  
**GitHub state:** open, draft, unmerged. GitHub's returned updated_at was `2026-12-28T01:56:36Z`, later than this review/session date; preserve this chronology anomaly and re-check metadata before using the date as evidence.

## 1. Executive finding

PR #21 is a useful **draft design/authoring direction**, not an integrated runtime implementation. It contains:
- a proposed Disaster Controller Strategic Command Deck;
- newer typed design-draft manifests for all five maps;
- a new alternate SharedCatalog manifest;
- changes to the authoring contract, greybox generator/validator and map catalog;
- a visual-only greybox dressing pass;
- a small MapCatalog identity/readiness test.

The new draft improves several areas: it normalizes Tempest/Wildfire to `EnvironmentController`, describes a bounded strategic camera using ControllerAnchor, provides 11 Survivor spawn identifiers in each map manifest, and declares objective/interaction IDs separately.

However, the PR has a critical **Cinderline ObjectivePoint cross-reference defect**: all six objective-point records point at `CR_RESTORE_WATER_PUMP` and `CR_WATER_TANK_CREEK`, including records for the firebreak, ridge route, evacuation signal, camper rescue and lookout beacon. The same manifest defines distinct objective IDs and interaction IDs for those points. This is a demonstrable internal mismatch.

The changed validator only confirms that an ObjectivePoint's region is one of the map's known regions and that its objective ID resolves to a definition. It does not compare the exact expected ObjectiveId/RegionId pair for each point against the canonical interaction/manifest record. The greybox generator separately has the correct Cinderline objective-to-region map, so a generator/validator run can look correct while the PR manifest remains semantically wrong.

**Do not merge PR #21 or port its manifest point records into the vault/source until this defect and the cross-catalog differences are reconciled.**

## 2. PR contents and boundaries

PR #21 changed these 16 files:
- `Design/DisasterControllerStrategicCommandDeckProposal.md`
- `Design/MapTemplateAuthoringContract.md`
- five map manifests under `Design/Maps/`
- `Design/Maps/SharedCatalog.manifest.yaml`
- `Design/Maps/ThreeMapExperienceDossiers.md`
- `src/server/Services/MapCatalog.lua`
- `studio/BuildFiveMapGreyboxes.lua`
- `studio/BuildFiveMapVisualPass.lua`
- `studio/README.md`
- `studio/ValidateFiveMapGreyboxes.lua`
- `test.project.json`
- `tests/FiveMapIdentityContractTest.server.lua`

It does **not** change or add a running Disaster Controller client panel/camera implementation. The command deck is a design proposal document. The identity test verifies MapCatalog's five identity/controller-mode values and that every map remains not runtime-ready; it does not exercise ObjectivePoints, item consumption, effect assets, wildfire spread, controller camera, or match runtime.

The PR is based on `implementation/five-map-greybox-authoring`, not `main` or the active matchmaking/shop head. Treat it as a candidate branch in the existing three-way reconciliation, not an automatic integration target.

## 3. Five-map ObjectivePoint cross-reference defects

### 3.1 What the Cinderline draft declares correctly

Its objective graph and interaction list use distinct identities:
- `INT_CR_WATER_PUMP` → `CR_RESTORE_WATER_PUMP`
- `INT_CR_FIREBREAK` → `CR_ESTABLISH_FIREBREAK`
- `INT_CR_RIDGE_ROUTE` → `CR_CLEAR_RIDGE_ROUTE`
- `INT_CR_EVAC_SIGNAL` → `CR_SIGNAL_EVACUATION`
- `INT_CR_RESCUE_CAMPERS` → `CR_RESCUE_CAMPERS` (optional)
- `INT_CR_LOOKOUT_BEACON` → `CR_ACTIVATE_LOOKOUT_BEACON` (optional)

### 3.2 What the Cinderline ObjectivePoints actually say

All six ObjectivePoint records use:
- `objectiveId: CR_RESTORE_WATER_PUMP`;
- `regionId: CR_WATER_TANK_CREEK`.

This is wrong for five of the six records. Intended bindings from the map dossier and PR #21 builder's own `objectiveRegions` table are:

| Point ID | Expected objective | Expected region | PR #21 manifest actual |
|---|---|---|---|
| INT_CR_WATER_PUMP | CR_RESTORE_WATER_PUMP | CR_WATER_TANK_CREEK | Correct |
| INT_CR_FIREBREAK | CR_ESTABLISH_FIREBREAK | CR_NORTH_FIREBREAK | Wrong: pump / water tank |
| INT_CR_RIDGE_ROUTE | CR_CLEAR_RIDGE_ROUTE | CR_RIDGE_ROAD | Wrong: pump / water tank |
| INT_CR_EVAC_SIGNAL | CR_SIGNAL_EVACUATION | CR_EVAC_STAGING | Wrong: pump / water tank |
| INT_CR_RESCUE_CAMPERS | CR_RESCUE_CAMPERS | CR_CAMPGROUND_SHELTER | Wrong: pump / water tank |
| INT_CR_LOOKOUT_BEACON | CR_ACTIVATE_LOOKOUT_BEACON | CR_LOOKOUT | Wrong: pump / water tank |

### 3.3 Why the validator can miss it

The PR #21 `ValidateFiveMapGreyboxes.lua`:
- maps each ObjectivePoint's ObjectiveId to an existing definition;
- checks its ObjectiveRegionId/region ID belongs to the map's known Regions;
- checks duplicate/missing marker IDs;
- checks the objective dependency DAG.

It does not validate that `INT_CR_FIREBREAK` binds to `CR_ESTABLISH_FIREBREAK` at `CR_NORTH_FIREBREAK`, etc. A point incorrectly bound to a different but valid objective and valid region can pass these checks.

The PR #21 greybox generator's Cinderline table separately sets the expected regions correctly:
- pump → Water Tank/Creek;
- firebreak → North Firebreak;
- ridge route → Ridge Road;
- evacuation signal/final readiness → Evac Staging;
- camper rescue → Campground Shelter;
- lookout beacon → Lookout.

This proves the error is between the draft manifest and the separately embedded generator data. It also proves the validator does not compare the generated geometry and point table to the manifest's exact field-level bindings.

**Required fix:** correct all six manifest ObjectivePoint records and remove the duplicate hard-coded objective-to-region map from the generator/validator by generating both from one typed manifest compilation output. Add a negative fixture that deliberately changes one valid ObjectivePoint to another valid ObjectiveId/RegionId pair; compilation/validation must fail.

## 4. PR #21's alternate item/catalog namespace

The PR adds `Design/Maps/SharedCatalog.manifest.yaml`, which uses a different identifier namespace from the vault's current `SharedCatalog.v1.yaml`.

Examples in PR #21:
- shared materials: `MAT_WOOD`, `MAT_SCRAP`, `MAT_METAL`, `MAT_CLOTH`;
- tools/supplies: `TOOL_REPAIR_KIT`, `SUPPLY_FOOD`, `SUPPLY_MEDICAL`;
- Cinderline map-specific kit IDs: `KIT_SMOKE_FILTER`, `KIT_WATER_HOSE`, `KIT_EMERGENCY_BEACON`, `KIT_FIREBREAK_TOOL`;
- recipes: `RECIPE_CR_WATER_HOSE`, `RECIPE_CR_FIREBREAK_TOOL`, etc.

The vault's current `SharedCatalog.v1.yaml` instead uses identifiers such as `ITEM_WOOD`, `ITEM_REPAIR_KIT`, `ITEM_WATER_CANISTER`, `ITEM_FIRE_SUPPRESSION_KIT`, `BUILDABLE_FIREBREAK_BARRIER`, `ITEM_FIREBREAK_BARRIER_KIT` and `RECIPE_FIREBREAK_BARRIER_KIT`.

These two catalog schemas may each be internally intentional, but they are not interchangeable. The PR must include an explicit migration/crosswalk and decision about which catalog is canonical before files are copied or merged. Never apply string substitutions or assume the categories/semantics are identical.

### Cinderline supply implication

PR #21's Cinderline resource nodes output materials/supplies such as wood, scrap, metal, cloth, food, medical, fuel and electrical components. It does not currently define a resource node that emits `KIT_WATER_HOSE` or a water/suppression consumable. Those appear as map-specific kit concepts and recipes with unresolved inputs/outputs. Thus the map dossier's deterministic Water Tank/Creek water/suppression source is still not a fully specified acquisition/refill path.

The alternate catalog must also reconcile:
- the required `CR_ESTABLISH_FIREBREAK` operation and its actual `requiredItems`;
- `KIT_FIREBREAK_TOOL` (tool/kit, not automatically a barrier);
- the older vault candidate `BUILDABLE_FIREBREAK_BARRIER` and its BarrierKit;
- water/suppression tools and their recipe/resource acquisition;
- the state read by `FirebreakActive`.

No costs, yields, item statuses or owner decisions are inferred by this audit.

## 5. Disaster Controller Strategic Command Deck proposal

The new PR document proposes a coherent Remote Strategy Console / Map Overview Operator:
- ControllerAnchor is a strategic camera anchor, not a character spawn point.
- Controller camera begins at the anchor and has bounded pan/zoom within authored map bounds.
- Controller avatar is not visible to Survivors and is not a target, collision object or objective dependency.
- HUD has top status, objective rail, region board, ability console and event feed.
- Client sends only AbilityId, RegionId and RequestId; server validates match, role, phase, ability, region, cooldown, cost, idempotency and counterplay.
- Reduced-motion support disables camera easing/shake; cues include visual/text/captions.

This proposal resolves a major design ambiguity at the *proposal* level. It does not prove the player presentation is owner-approved or implemented. The PR itself labels it proposed and its changed-file list does not add the client/controller camera. The existing source branch still needs the actual payload, camera, input, bounded map navigation, rejoin/reset/cleanup and device accessibility implementation. Codex must not report the player-facing disaster controller complete because the proposal exists.

The vault's current controller staging status should therefore be restated as:
- **Candidate default available:** Remote Strategic Command Deck proposal exists in open draft PR #21.
- **Approval:** not established by PR status alone.
- **Runtime implementation:** not present in PR #21's changed client code; not Studio-verified.

## 6. Other useful PR #21 improvements and limits

- The authoring contract uses the canonical `EnvironmentController` enum for Tempest/Wildfire and requires ControllerAnchor while forbidding ThreatSpawn.
- Each draft map manifest specifies 11 Survivor spawn marker IDs, matching the 1 Threat + up to 11 Survivor roster envelope; the validator now expects exactly 11 prototype markers.
- `BuildFiveMapVisualPass.lua` adds asset-free, non-colliding prototype dressing in its own folder, leaving gameplay markers/readiness flags untouched. It remains a prototype pass, not final art.
- `FiveMapIdentityContractTest.server.lua` asserts five MapCatalog identities, controller modes and RuntimeReady=false/version bundle TBD. It does not check map manifest cross references.
- The PR manifests still mark objective progress/RequiredPlayers, resource yields, respawn, recipe fields, cooldowns, asset IDs and map versions unresolved. RequiredPlayers is expressed as TBD positive integer, so the 1v1 value is not yet encoded in those draft records.
- The PR does not add the full host-side manifest compiler, strict schema, deterministic IR, generated artifact lock or full version-bundle comparison previously specified in the vault.
- The new Cinderline draft has no Wildfire FuelLoad/SpreadDelaySeconds/ConnectedRegions values required by the current WildfireSpreadService.
- The six point defect is particularly dangerous because the builder and validator use their own hard-coded expected data.

## 7. Codex/merge instructions

1. Treat PR #21 as an unmerged draft feature line. Do not cherry-pick its manifests as authoritative.
2. Reconcile its new SharedCatalog schema with the vault's existing SharedCatalog.v1; choose a single canonical ItemId/KitItemId/BuildableId/RecipeId vocabulary and publish a migration table.
3. Correct the six Cinderline ObjectivePoint ObjectiveId/RegionId pairs.
4. Add a semantic validator that compares every ObjectivePoint's point ID, ObjectiveId, interaction ID and RegionId to one canonical manifest-derived table. The table cannot be separately hand-maintained.
5. Add equivalent exact cross-reference checks to all five manifests, not only Cinderline.
6. Encode `RequiredPlayers=1` for every required objective in the V1 production semantics; leave unresolved progress/other tuning blocked.
7. Add the proposed strategic command deck to the controller design only after owner approval, then implement client payload/camera/UI and test it in Studio.
8. Add Cinderline's distinct WildfireRegionSet and effect asset contract. Do not use ordinary Routes for wildfire spread.
9. Validate deterministic resource acquisition/refill for the water/suppression path and the committed FirebreakClearance operation.
10. Keep all maps RuntimeReady=false.

## 8. Cross-references

- [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]]
- [[Development Intelligence/Deep Research - Deterministic Five-Map Manifest Compiler and Build Gate Contract]]
- [[Development Intelligence/Deep Research - Five-Map Ability Effect Coverage and Controller Experience Audit]]
- [[Development Intelligence/Codex Start Prompt - Five-Map Runtime Conformance and Implementation]]
- [[Games/Project 001 - Ruined Season/Design/Maps/05 - Cinderline Ridge Map Specification]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/CinderlineRidge.manifest]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Manifests/SharedCatalog.v1]]

## 9. Evidence boundary

Verified from current GitHub PR #21 metadata, complete changed-file list, changed-file patch, and direct fetches of its Cinderline manifest, SharedCatalog, generator, validator, template contract and command deck proposal.

Not verified:
- PR review/approval or merge;
- Luau/YAML compilation;
- generator/visual pass/validator/test execution;
- objective interaction behavior;
- item/resource acquisition;
- controller camera/command UI runtime behavior;
- Studio, multiplayer, touch/gamepad or physical map traversal.

PR #21 remains an authoring proposal with at least one critical semantic manifest defect. No map is RuntimeReady.


### 3.4 Full five-map point-binding comparison

The five current PR #21 manifest drafts were compared against their own Interaction records and the PR #21 generator's `objectiveRegions` table. Each manifest has six ObjectivePoints and six Interaction records.

| Map | Correct points | Incorrect points | Result |
|---|---:|---:|---|
| HollowForest | 6 | 0 | All point/objective/region tuples match |
| ForgottenValley | 6 | 0 | All point/objective/region tuples match |
| RookeryFairgrounds | 1 | 5 | Five points reuse RF_FIND_MAINTENANCE_ACCESS / RF_MAINTENANCE_TUNNEL |
| AshglassFoundry | 1 | 5 | Five points reuse AF_LOCATE_CONTROL_STATION / AF_CONTROL_LOFT |
| CinderlineRidge | 1 | 5 | Five points reuse CR_RESTORE_WATER_PUMP / CR_WATER_TANK_CREEK |
| **Total** | **15** | **15** | **Half of all points are misbound** |

The expected point-to-objective-to-region assignments for the affected maps are:

**Rookery Fairgrounds**
- INT_RF_MAINTENANCE_ACCESS → RF_FIND_MAINTENANCE_ACCESS → RF_MAINTENANCE_TUNNEL (correct).
- INT_RF_POWER_CONTROL → RF_RESTORE_FAIR_POWER → RF_SERVICE_YARD.
- INT_RF_PERIMETER_RELEASE → RF_RELEASE_PERIMETER_GATE → RF_PERIMETER_GATE.
- INT_RF_RESCUE_SIGNAL → RF_ACTIVATE_RESCUE_SIGNAL → RF_PERIMETER_GATE.
- INT_RF_INCIDENT_LEDGER → RF_RECOVER_INCIDENT_LEDGER → RF_FIRST_AID_PAVILION.
- INT_RF_PUBLIC_LIGHTS → RF_RESTORE_PUBLIC_LIGHTS → RF_MIDWAY.

**Ashglass Foundry**
- INT_AF_CONTROL_STATION → AF_LOCATE_CONTROL_STATION → AF_CONTROL_LOFT (correct).
- INT_AF_FURNACE_STABILIZE → AF_STABILIZE_FURNACE → AF_FURNACE_HALL.
- INT_AF_CLEAR_SHIPPING → AF_CLEAR_SHIPPING_ROUTE → AF_SHIPPING_BAY.
- INT_AF_SHIPPING_GATE → AF_RELEASE_SHIPPING_GATE → AF_SHIPPING_BAY.
- INT_AF_SAFETY_LIGHTS → AF_RESTORE_SAFETY_LIGHTS → AF_CASTING_FLOOR.
- INT_AF_SHIFT_RECORDS → AF_RECOVER_SHIFT_RECORDS → AF_BREAK_ROOM_SHELTER.

**Cinderline Ridge**
- INT_CR_WATER_PUMP → CR_RESTORE_WATER_PUMP → CR_WATER_TANK_CREEK (correct).
- INT_CR_FIREBREAK → CR_ESTABLISH_FIREBREAK → CR_NORTH_FIREBREAK.
- INT_CR_RIDGE_ROUTE → CR_CLEAR_RIDGE_ROUTE → CR_RIDGE_ROAD.
- INT_CR_EVAC_SIGNAL → CR_SIGNAL_EVACUATION → CR_EVAC_STAGING.
- INT_CR_RESCUE_CAMPERS → CR_RESCUE_CAMPERS → CR_CAMPGROUND_SHELTER.
- INT_CR_LOOKOUT_BEACON → CR_ACTIVATE_LOOKOUT_BEACON → CR_LOOKOUT.

Hollow Forest and Forgotten Valley act as positive comparisons: their PR #21 ObjectivePoints match the manifest Interaction records and the builder's expected region mapping. Keep those mappings as evidence, not as a reason to trust the current validator's weaker checks.

### 3.5 Validator blind spot is common to all three affected maps

The current PR #21 validator checks that:
- each point has a unique ObjectiveId;
- that ObjectiveId has an ObjectiveDefinition;
- the point RegionId belongs to the map's region list;
- the ProximityPrompt exists;
- non-final objectives have a marker and final escape does not.

It does not join the point's PointId to the Interaction record with the same ID, then compare that interaction's ObjectiveId and the builder's expected RegionId. It therefore allows valid-but-wrong ObjectiveIds/regions. The same logic lets all 15 misbound points pass the current static existence checks.

**Required fix for all five maps:** compiler output must contain one canonical tuple per point:
`PointId/InteractionId + ObjectiveId + RegionId + WorldInstanceId + PromptContract`.
The validator must compare the exact tuple against the generated model. A point moved to another valid objective or valid region must fail even if the IDs individually exist.


## 10. PR #21 objective dependency and 1v1 field reconciliation

### 10.1 Objective dependency comparison

A three-way comparison was performed between the vault-canonical five YAML manifests, PR #21's five new manifests, and PR #21's embedded generator/validator dependency tables.

| Objective | Vault YAML | PR #21 YAML | PR #21 generator + validator | Result |
|---|---|---|---|---|
| RF_RESTORE_PUBLIC_LIGHTS | depends on RF_RESTORE_FAIR_POWER | depends on RF_RESTORE_FAIR_POWER | empty dependencies | Generator and validator both drift from both manifests |
| AF_RESTORE_SAFETY_LIGHTS | depends on AF_LOCATE_CONTROL_STATION | empty dependencies | empty dependencies | PR #21 has removed the vault-canonical dependency; generator/validator match PR #21 but the design authority has diverged |
| All other parsed objectives | same | same | same | No other dependency difference found in this comparison |

The current PR #21 has **one internal generator/validator mismatch**: Rookery Public Lights keeps its dependency in YAML but drops it in both hard-coded tables. Ashglass is different: PR #21 YAML, generator and validator all use an empty dependency, while the vault-canonical manifest retains the dependency on AF_LOCATE_CONTROL_STATION. Resolve both against the canonical map dossier/owner intent. Do not describe Ashglass as a PR #21 generator-versus-YAML mismatch in this snapshot.

### 10.2 RequiredPlayers remains unresolved in PR #21

Every PR #21 manifest expresses `requiredPlayers: TBD_POSITIVE_INTEGER` for objective records, including all required objectives. The approved V1 minimum match is one Survivor against one human controller, and the vault-canonical required objective definitions use RequiredPlayers=1. PR #21 therefore has not yet encoded the approved solo semantic in its own manifest data.

**Required correction:** every required objective must compile with `RequiredPlayers=1` for V1. Optional objectives should also have an explicit approved contributor rule; do not leave a required objective's player threshold as a positive-integer placeholder. Keep RequiredProgress and other unapproved numeric tuning TBD.


### 10.3 Latest-source correction

The current source snapshots are PR #21 head `92efc7b42a6d92a02b9b9416400ab1e131758505` and the vault-canonical YAML blobs fetched on 27 December. The Ashglass status above supersedes earlier pass notes that said PR #21 YAML itself retained the AF_LOCATE_CONTROL_STATION prerequisite. The current PR #21 row is empty; the vault canonical row still carries the prerequisite. This is a cross-authority design change that requires an owner decision, not a self-inconsistent PR #21 generated dependency.


## 11. Extraction marker region is derived from ordered-array position

The current PR #21 `BuildFiveMapGreyboxes.lua` assigns every extraction point to:

`centers[map.regions[#map.regions][1]]`

It does not read the map manifest's `extraction.regionId`. This makes the ordered region array an accidental gameplay selector. The current PR #21 `ValidateFiveMapGreyboxes.lua` only counts that exactly one extraction BasePart exists; it does not compare its marker ID or actual RegionId to the map manifest.

Direct comparison of the five PR #21 YAML extraction regions with the builder's last-region placement:

| Map | Manifest extraction RegionId | Builder placement region | Result |
|---|---|---|---|
| HollowForest | HF_EXTRACTION_CORRIDOR | HF_EXTRACTION_CORRIDOR | Matches by coincidence |
| ForgottenValley | FV_MOUNTAIN_EVAC_ROUTE | FV_UNDERGROUND_SHELTER | Wrong |
| RookeryFairgrounds | RF_PERIMETER_GATE | RF_PERIMETER_GATE | Matches by coincidence |
| AshglassFoundry | AF_BREAK_ROOM_SHELTER | AF_BREAK_ROOM_SHELTER | Internally matches PR #21, but conflicts with canonical map dossier |
| CinderlineRidge | CR_EVAC_STAGING | CR_EVAC_STAGING | Matches by coincidence |

The Ashglass dossier assigns AF_SHIPPING_BAY as the exit route and extraction approach; AF_BREAK_ROOM_SHELTER is a regroup/shelter region outside mandatory lanes. The vault-canonical Ashglass manifest also declares AF_SHIPPING_BAY for extraction. Therefore the current PR #21 Ashglass manifest and generator agree with each other but disagree with the canonical map design.

**Required correction:** add a canonical `ExtractionRegionId` to the typed manifest, validate it against approved extraction-route semantics, and place the generated marker using that exact ID. Add negative tests that change the marker region to another valid map region and assert rejection. Do not use the last region in a list as semantic meaning. The extraction marker identity and readiness objective remain separate from each player's individual escape outcome.

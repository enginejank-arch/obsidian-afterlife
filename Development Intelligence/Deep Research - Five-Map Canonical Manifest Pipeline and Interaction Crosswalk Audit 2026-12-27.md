# Ruined Season — Five-Map Canonical Manifest Pipeline and Interaction Crosswalk Audit

**Review date:** 27 December 2026  
**Scope:** Current PR #21 map-manifest authoring branch, PR #35 MatchPlace compiler branch, the five canonical map specifications, and Codex / Roblox Studio implementation requirements.  
**Status:** Blocking source-of-truth and conformance defects confirmed. No production branch, YAML manifest, runtime code or Studio place was changed by this audit.

## Executive finding

The five-map implementation currently has three independently maintained representations of map content:

1. The five YAML manifests in PR #21, including objective definitions, Interactions, ObjectivePoints and extraction marker regions.
2. The Studio greybox generator and validator in PR #21, each containing its own hard-coded map/objective/region tables. Neither reads the YAML manifests.
3. The hand-authored Luau MapManifestCatalog and MapManifestCompiler in PR #35. The compiler reads the Luau projection, not the YAML files; its input and output schemas omit Interactions and ObjectivePoints.

These sources are not proven equivalent. Current live PR #21 YAML inspection confirms that all five ObjectivePoint collections exist, but 15 of the 18 points in Rookery, Ashglass and Cinderline still carry the first objective's ObjectiveId and RegionId. Meanwhile, generated greyboxes are populated from independent tables, which allows a generated prototype and its validator to appear internally consistent while the YAML remains wrong.

There is also an extraction-placement defect in the generator. It positions the extraction marker in the last region in each map's ordered region list, not in a named extraction region. This misplaces Forgotten Valley's generated marker into the Underground Shelter. Ashglass's generated marker is likewise placed in the Break Room Shelter rather than the Shipping Bay. The current validator checks only that exactly one extraction BasePart exists; it does not validate its ID, region or correspondence to the manifest.

**Stop line:** Do not use the current generated greybox validation as evidence of YAML conformance. Do not promote any map to RuntimeReady. The next implementation must establish one canonical manifest pipeline and validate each generated template against the exact normalized compiled manifest.

## 1. Source snapshots and branch boundaries

All source references below were fetched from the current open draft PR heads on 27 December 2026. PR metadata timestamps on GitHub are shown in UTC and fall on 28 December.

| Source | Branch / PR | Head SHA | Status |
|---|---|---|---|
| Map manifests, generator, validator | PR #21 — codex/rs-three-map-manifest-authoring | 92efc7b42a6d92a02b9b9416400ab1e131758505 | Open, draft, unmerged |
| MatchPlace compiler integration | PR #35 — codex/rs-matchplace-manifest-compiler-integration | 90940915911d9ef73f5a4f4962f2d5cecd6c2d26 | Open, draft, unmerged |
| Threat catalog / orchestration | PR #40 — codex/rs-threat-service | 0574d9019cc7b221884a9c832127b9ee1dfd9abf | Open, draft, unmerged |

PR #21 is based on implementation/five-map-greybox-authoring. PR #35 is based on codex/rs-party-continuity-snapshot. PR #40 is based on codex/rs-combat-service. Do not assume the three branches form one tested implementation stack. PR #21's description claims source-level point/region alignment with the generator, but the actual branch contains independently authored source tables. That claim must not be interpreted as proof that YAML was parsed or cross-validated.

Key PR #21 source files:

| File | SHA |
|---|---|
| Design/Maps/HollowForest.manifest.yaml | 4637d5b50fbdc68fea0b4aa31ceb8344eacbe976 |
| Design/Maps/ForgottenValley.manifest.yaml | c926dd04f4d158d76759472cffb00779fa3cc9fa |
| Design/Maps/RookeryFairgrounds.manifest.yaml | d7af2057ce51806471eeae09ebcd7d38a6c790dc |
| Design/Maps/AshglassFoundry.manifest.yaml | 35f84329f654219ccff58e4a75f9be9ae90100be |
| Design/Maps/CinderlineRidge.manifest.yaml | 1cffdec0dd696dbd1220bb552592686bc3ebf5a4 |
| studio/BuildFiveMapGreyboxes.lua | ffd30907961262d7527cb0c406903f21bba7350b |
| studio/ValidateFiveMapGreyboxes.lua | 335854727b3ecfc088a672126d94dd1ae99b1587 |
| Design/MapTemplateAuthoringContract.md | 8a19ad7f5f88b2471d17fd8081db13fb79385e73 |

Key PR #35 compiler files:

| File | SHA |
|---|---|
| src/server/Services/MapManifestCatalog.lua | 1aeadc51c8e4835172742bb4f892d1775c455471 |
| src/server/Services/MapManifestCompiler.lua | a800942d928b5d2eefe6496093cd48a417788b8b |
| tests/MapManifestCompilerTest.server.lua | 621ad39d5f735fe90efd04beda8618d92952c428 |
| src/server/Services/MapLoader.lua | 0b4ac16ac72a91d754ddeaf736ebd08722a1c472 |

Sources:
- [PR #21](https://github.com/enginejank-arch/Afterlife/pull/21)
- [PR #35](https://github.com/enginejank-arch/Afterlife/pull/35)
- [PR #40](https://github.com/enginejank-arch/Afterlife/pull/40)
- [PR #21 map manifest directory](https://github.com/enginejank-arch/Afterlife/tree/codex/rs-three-map-manifest-authoring/Design/Maps)
- [PR #21 greybox generator](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-three-map-manifest-authoring/studio/BuildFiveMapGreyboxes.lua)
- [PR #21 greybox validator](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-three-map-manifest-authoring/studio/ValidateFiveMapGreyboxes.lua)
- [PR #35 compiler](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-matchplace-manifest-compiler-integration/src/server/Services/MapManifestCompiler.lua)
- [PR #35 Luau manifest catalog](https://github.com/enginejank-arch/Afterlife/blob/codex/rs-matchplace-manifest-compiler-integration/src/server/Services/MapManifestCatalog.lua)

## 2. Confirmed ObjectivePoint to Interaction mismatches

The five YAML manifests each currently contain six ObjectivePoints and six Interactions. Hollow Forest and Forgotten Valley have consistent mappings in the inspected current head. In Rookery, Ashglass and Cinderline, the first point is correct and the other five are mapped to the first objective and its first region.

### Rookery Fairgrounds / Bellman

| Point / InteractionId | InteractionDefinition ObjectiveId | Current Point ObjectiveId | Expected Region | Current Point Region |
|---|---|---|---|---|
| INT_RF_MAINTENANCE_ACCESS | RF_FIND_MAINTENANCE_ACCESS | RF_FIND_MAINTENANCE_ACCESS | RF_MAINTENANCE_TUNNEL | RF_MAINTENANCE_TUNNEL |
| INT_RF_POWER_CONTROL | RF_RESTORE_FAIR_POWER | RF_FIND_MAINTENANCE_ACCESS | RF_SERVICE_YARD | RF_MAINTENANCE_TUNNEL |
| INT_RF_PERIMETER_RELEASE | RF_RELEASE_PERIMETER_GATE | RF_FIND_MAINTENANCE_ACCESS | RF_PERIMETER_GATE | RF_MAINTENANCE_TUNNEL |
| INT_RF_RESCUE_SIGNAL | RF_ACTIVATE_RESCUE_SIGNAL | RF_FIND_MAINTENANCE_ACCESS | RF_PERIMETER_GATE | RF_MAINTENANCE_TUNNEL |
| INT_RF_INCIDENT_LEDGER | RF_RECOVER_INCIDENT_LEDGER | RF_FIND_MAINTENANCE_ACCESS | RF_FIRST_AID_PAVILION | RF_MAINTENANCE_TUNNEL |
| INT_RF_PUBLIC_LIGHTS | RF_RESTORE_PUBLIC_LIGHTS | RF_FIND_MAINTENANCE_ACCESS | RF_MIDWAY | RF_MAINTENANCE_TUNNEL |

The intended regions agree with the generator objectiveRegions table and Rookery map specification: the Service Yard owns essential power, the Perimeter Gate owns release/signal work, the First Aid Pavilion owns the incident ledger, and the Midway owns public lights.

### Ashglass Foundry / Breaker

| Point / InteractionId | InteractionDefinition ObjectiveId | Current Point ObjectiveId | Expected Region | Current Point Region |
|---|---|---|---|---|
| INT_AF_CONTROL_STATION | AF_LOCATE_CONTROL_STATION | AF_LOCATE_CONTROL_STATION | AF_CONTROL_LOFT | AF_CONTROL_LOFT |
| INT_AF_FURNACE_STABILIZE | AF_STABILIZE_FURNACE | AF_LOCATE_CONTROL_STATION | AF_FURNACE_HALL | AF_CONTROL_LOFT |
| INT_AF_CLEAR_SHIPPING | AF_CLEAR_SHIPPING_ROUTE | AF_LOCATE_CONTROL_STATION | AF_SHIPPING_BAY | AF_CONTROL_LOFT |
| INT_AF_SHIPPING_GATE | AF_RELEASE_SHIPPING_GATE | AF_LOCATE_CONTROL_STATION | AF_SHIPPING_BAY | AF_CONTROL_LOFT |
| INT_AF_SAFETY_LIGHTS | AF_RESTORE_SAFETY_LIGHTS | AF_LOCATE_CONTROL_STATION | AF_CASTING_FLOOR | AF_CONTROL_LOFT |
| INT_AF_SHIFT_RECORDS | AF_RECOVER_SHIFT_RECORDS | AF_LOCATE_CONTROL_STATION | AF_BREAK_ROOM_SHELTER | AF_CONTROL_LOFT |

The map specification identifies AF_SHIPPING_BAY as the main gate mechanism and extraction approach, while AF_BREAK_ROOM_SHELTER is a regroup area outside mandatory lanes.

### Cinderline Ridge / Wildfire

| Point / InteractionId | InteractionDefinition ObjectiveId | Current Point ObjectiveId | Expected Region | Current Point Region |
|---|---|---|---|---|
| INT_CR_WATER_PUMP | CR_RESTORE_WATER_PUMP | CR_RESTORE_WATER_PUMP | CR_WATER_TANK_CREEK | CR_WATER_TANK_CREEK |
| INT_CR_FIREBREAK | CR_ESTABLISH_FIREBREAK | CR_RESTORE_WATER_PUMP | CR_NORTH_FIREBREAK | CR_WATER_TANK_CREEK |
| INT_CR_RIDGE_ROUTE | CR_CLEAR_RIDGE_ROUTE | CR_RESTORE_WATER_PUMP | CR_RIDGE_ROAD | CR_WATER_TANK_CREEK |
| INT_CR_EVAC_SIGNAL | CR_SIGNAL_EVACUATION | CR_RESTORE_WATER_PUMP | CR_EVAC_STAGING | CR_WATER_TANK_CREEK |
| INT_CR_RESCUE_CAMPERS | CR_RESCUE_CAMPERS | CR_RESTORE_WATER_PUMP | CR_CAMPGROUND_SHELTER | CR_WATER_TANK_CREEK |
| INT_CR_LOOKOUT_BEACON | CR_ACTIVATE_LOOKOUT_BEACON | CR_RESTORE_WATER_PUMP | CR_LOOKOUT | CR_WATER_TANK_CREEK |

**Quantified result:** 15/18 point records across these three manifests have the wrong ObjectiveId and RegionId. The separate InteractionDefinition rows are correctly mapped to their respective ObjectiveIds, making the mismatch machine-detectable. Hollow Forest and Forgotten Valley each pass the six-row source cross-check performed for this audit.

## 3. Why the current Studio validation cannot catch YAML defects

The PR #21 generator contains its own five-map data table: map region arrays, objective rows, dependencies, objectiveRegions and abilities. The marker builder iterates this table to create Workspace instances. It does not load any YAML manifest file.

The validator contains a second hard-coded expected table. It validates the generated Workspace prototypes against those expected values: map/region/objective/ability identity, objective dependency edges, objective marker ObjectiveId and ObjectiveRegionId attributes, prompts, and a count of one extraction marker. It does not parse YAML, load ObjectivePoints or Interactions from YAML, or compare the two YAML collections.

Generated ObjectivePoint prototypes are not full projections of the YAML model:
- They are named from the objective ID, not from the YAML pointId.
- They carry ObjectiveId and a generator-derived ObjectiveRegionId.
- They do not carry a manifest-sourced InteractionId.
- The generator does not create a separate InteractionDefinitions representation from the YAML Interactions collection.

This creates a false-confidence path: generator and validator can agree because both use their own internal data, even while the YAML point table is wrong. A successful run proves only that the generated prototype matches the generator/validator tables; it does not prove that YAML is correct, that a compiler consumed YAML, or that server templates match a compiled manifest.

## 4. Extraction marker region defect in the Studio generator

The current generator sets each extraction point's CFrame using the last entry in the map's ordered region array. It does not use a named ExtractionRegionId from the map specification or YAML. The relevant assignment is the CFrame lookup through map.regions[#map.regions][1].

The validator checks only that exactly one extraction BasePart exists. It does not assert ExtractionMarkerId, ExtractionRegionId, or membership in a canonical extraction region. It therefore cannot detect this placement error.

| Map | Intended extraction region from design/YAML | Last generator region / generated extraction placement | Outcome |
|---|---|---|---|
| Hollow Forest | HF_EXTRACTION_CORRIDOR | HF_EXTRACTION_CORRIDOR | Coincides |
| Forgotten Valley | FV_MOUNTAIN_EVAC_ROUTE | FV_UNDERGROUND_SHELTER | **Mismatch** |
| Rookery Fairgrounds | RF_PERIMETER_GATE | RF_PERIMETER_GATE | Coincides |
| Ashglass Foundry | AF_SHIPPING_BAY | AF_BREAK_ROOM_SHELTER | **Mismatch** |
| Cinderline Ridge | CR_EVAC_STAGING | CR_EVAC_STAGING | Coincides |

The Ashglass YAML extraction row currently also assigns AF_EXTRACTION_MARKER_01 to AF_BREAK_ROOM_SHELTER, which conflicts with the Ashglass specification's explicit role for AF_SHIPPING_BAY as the main gate mechanism and extraction approach. The generator independently lands in the same wrong region because AF_BREAK_ROOM_SHELTER is the final region in its array. These are two representations sharing an incorrect outcome, not evidence that the generator correctly targets the design route.

Forgotten Valley is the strongest example of why the validator is insufficient: the current YAML correctly assigns FV_EXTRACTION_MARKER_01 to FV_MOUNTAIN_EVAC_ROUTE, but the generated Studio prototype is placed in FV_UNDERGROUND_SHELTER. The manifest and generated model disagree, and the validator has no check for that difference.

**Required generator correction:** introduce an explicit, required ExtractionRegionId in the canonical map manifest and compiled projection. Position the prototype and production marker by looking up this exact region ID. Fail generation if the ID is missing or does not resolve. Add ExtractionMarkerId and ExtractionRegionId attributes to the generated object; validate both against the compiled manifest and the actual containing RegionId.

## 5. PR #35 compiler projection is a separate source and drops the crosswalk

The PR #35 MapManifestCatalog is a hand-authored Luau representation of the five maps. The MapManifestCompiler reads this table through MapManifestCatalog.Get(mapId). It does not parse PR #21 YAML or establish a source hash/provenance relationship to it.

The compiler currently validates:
- Required and optional objective arrays.
- Objective IDs, types, RequiredPlayers and RequiredProgress.
- Final escape semantics and dependency edges.
- Region membership for HazardZones, Resources and ShelterZones.
- Threat ability, protected-volume and survivor-spawn arrays.
- Map/controller identity, extraction marker ID, and version-bundle gates.

It does not accept, compile or return:
- Interactions;
- ObjectivePoints;
- point-to-interaction identity;
- point-to-objective identity;
- point-to-region assignment;
- ExtractionRegionId.

The compiled result contains objective and region data but no lossless point/interaction crosswalk. MapLoader stores the compiled manifest in MapData while separately validating and retaining marker folders from the ServerStorage template. The inspected MapLoader does not reconcile every template point/interaction marker against the compiler's objective IDs and region assignments. This allows compiled objective metadata and server-owned world markers to be independently maintained.

The hand-authored Luau catalog also contains fields that are not a direct representation of the YAML snapshot. For example, it uses MapVersion GREYBOX-1 while YAML currently declares mapVersion TBD, and its helper constructs objective progress/player placeholders independently of the YAML values. Treat these as separate projection values, not as YAML-derived proof.

The current MapManifestCompilerTest covers objective arrays, graph cycles, required/optional dependencies, solo-player requirements, map identity, and hazard-region membership. It has no ObjectivePoint/Interaction tests because those data types do not exist in the compiler schema. PR #35's verification description says tests were authored/registered, not executed in Roblox Studio.

## 6. Additional current source discrepancy: Rookery optional dependency

The PR #21 YAML currently declares RF_RESTORE_PUBLIC_LIGHTS as depending on RF_RESTORE_FAIR_POWER. The generator objective table and validator expected table show no dependency. The current PR #21 Ashglass YAML has an empty dependency list for AF_RESTORE_SAFETY_LIGHTS, matching its generator/validator expectation. The vault-canonical Ashglass manifest still declares AF_LOCATE_CONTROL_STATION as its prerequisite. This is a design-authority migration discrepancy, not an internal PR #21 generator/validator mismatch. Earlier notes that placed the AF prerequisite in the PR #21 YAML are stale.

Resolve Rookery from the canonical map design. If public lights are intended to be an independent optional task, remove the YAML edge through an approved source correction. If power restoration is an intended prerequisite, update the generator/validator projection and tests to use that edge. Do not silently pick one table as authoritative.

## 7. Required canonical data contract

The vault's design YAML should remain the authored design source unless an explicit decision replaces it. The compiler should consume a normalized, schema-validated representation generated from those files. Do not maintain hand-edited parallel Luau manifests as a second authoritative source.

Required map-level fields include MapId, MapVersion, ContentRevision and ObjectiveGraphVersion; Regions and region graph; ObjectiveDefinitions with required/optional classification and dependencies; Interactions and ObjectivePoints; ExtractionMarkerId and ExtractionRegionId; resources, shelter zones, hazard zones and ability allowlists; and the full version bundle plus approval/readiness state.

Define the objective marker contract explicitly. Existing field names may be preserved for compatibility, but their semantics must be unambiguous.

**ObjectivePoint**
- PointId: unique, stable point identity.
- ObjectiveId: existing objective node this world point advances.
- InteractionId: exact InteractionDefinition authorized at this point. If the design intentionally reuses the same string as PointId, formalize that equality rule in schema and tests rather than inferring it.
- RegionId: canonical map region containing the point.
- WorldInstanceId: authored server-owned instance binding.
- ProgressAmount: approved positive server value; unresolved until approved.
- InteractionCooldownSeconds: approved server value; unresolved until approved.
- Prompt policy and server ownership/anchoring requirements.

**InteractionDefinition**
- InteractionId: unique stable ID.
- ObjectiveId: existing node advanced by this action.
- ActionType, AllowedRoles, AllowedPhases, RequiredItems and any fallback policy.
- Range, line-of-sight policy, cooldown and progress rules.
- Server-side operation identity/idempotency rules for any inventory consumption plus progress mutation.

**Extraction**
- ExtractionMarkerId is distinct from the final readiness ObjectiveId.
- ExtractionRegionId is an explicit region ID, not a region-array index or map traversal guess.
- A marker resolves to one active-map template instance and carries the exact runtime-required marker attribute names.
- The final readiness objective enables the marker; individual escape remains the separate server-authoritative per-player transition.

## 8. Compiler and template acceptance assertions

The canonical validator/compiler must fail closed on all of the following:

1. Duplicate, missing, malformed or cross-map PointId, InteractionId, ObjectiveId and RegionId values.
2. An ObjectivePoint referencing a missing ObjectiveId or InteractionId.
3. Point.ObjectiveId not equal to InteractionDefinition.ObjectiveId.
4. A point RegionId outside the map's region set or unequal to the canonical ObjectiveRegionId for that objective.
5. A non-final objective without its expected server-owned point/interaction binding.
6. An optional point bound to a required node or an optional objective becoming a required extraction dependency.
7. A generic ObjectivePoint bound to the final escape node. Final escape uses the dedicated ExtractionPoint path.
8. An interaction definition that no point references, unless a versioned design explicitly permits a non-world interaction.
9. A missing or mismatched ExtractionMarkerId / ExtractionRegionId.
10. A template marker whose ID, ObjectiveId, InteractionId, RegionId, ProgressAmount or InteractionCooldownSeconds differs from the compiled contract.
11. A marker that is not server-owned/anchored or has no valid ProximityPrompt.
12. Any mismatch between compiled MapVersion/ObjectiveGraphVersion and the loaded ServerStorage template version.

The compiler output must preserve these fields in immutable arrays/maps. Produce a deterministic normalized manifest hash and a machine-readable cross-reference report. The report should include expected versus actual IDs/regions and a stable source location (map, section, row/index). The same normalized representation must drive Studio generation, template acceptance, runtime composition and test expectations.

## 9. Recommended canonical pipeline and test gates

Use a build-time pipeline rather than assuming Roblox runtime code should parse YAML:

1. Parse the five authored YAML files and SharedCatalog in CI/build tooling with a strict schema.
2. Validate all references and build one normalized, typed intermediate manifest.
3. Generate the Luau manifest projection and Studio authoring inputs from that same normalized representation. Include source revision, normalized content hash and schema version in generated outputs.
4. Compile the same input through MapManifestCompiler; preserve Interactions, ObjectivePoints and ExtractionRegionId in the frozen output.
5. Generate greyboxes/templates from the compiled representation or a generated lossless authoring projection of it.
6. Run a validator that compares actual generated instances against the compiled manifest, not against an independently duplicated expected map table.
7. Require negative fixtures: corrupt a point ObjectiveId, point RegionId, InteractionId and ExtractionRegionId while leaving other data unchanged; each must fail.
8. Add template-vs-compiler parity tests in MapLoader/manifest tests. A map cannot load if any server template marker is missing, duplicated, extra without policy, or differs from the compiled manifest.
9. Separate static CI success from Studio execution. Run Roblox TestService tests in Studio Play/Run or Team Test, not Edit mode. Use StudioTestService for scripted multi-client scenarios where applicable. Record test mode, place identity, source commit, map version and output.
10. Perform physical Studio traversal, collision, performance, accessibility and 1v1 counterplay validation after static conformance. Neither a compiler test nor a greybox semantic validator certifies these properties.

Roblox Creator Hub documentation states that TestService automation is enabled during Studio playtesting (Play, Play Here or Run) and Team Test, and disabled in Edit mode and live servers. StudioTestService supports plugin-driven Test/Run automation and multi-client simulation. This distinction must be reflected in CI and Studio MCP evidence labels.

The Rojo v7 project format maps file-system paths into Roblox Instances through explicit $path declarations in .project.json. The current test/project definitions must deliberately map intended runtime Luau projection and test sources; Studio-only authoring scripts and YAML source files should be mapped or transformed intentionally, not assumed to be present in a Studio DataModel merely because they exist in Git.

ProximityPrompt is an input affordance, not an authority boundary. Roblox security guidance says exploiters can fire prompt events at arbitrary distance and may ignore client-visible Enabled/MaxActivationDistance/RequiresLineOfSight properties; server scripts must independently verify player state, action permission, proximity/range, cooldown and rate limit. The production adapter must also validate marker identity, active MapId/MapVersion, anchored/server-owned marker state, action phase and resource transaction. Never trust a local prompt callback as completed objective state.

Official platform references:
- [Roblox — Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Roblox — TestService](https://create.roblox.com/docs/reference/engine/classes/TestService)
- [Roblox — StudioTestService](https://create.roblox.com/docs/reference/engine/classes/StudioTestService)
- [Roblox — Studio testing modes](https://create.roblox.com/docs/studio/testing-modes)
- [Rojo — Project Format v7](https://rojo.space/docs/v7/project-format/)

## 10. Codex implementation order

1. Reconcile PR branch ownership and choose one integration branch; do not merge divergent drafts by trusting GitHub's mergeable flag.
2. Repair the YAML ObjectivePoint rows in Rookery, Ashglass and Cinderline from canonical objective/interaction/region design.
3. Add explicit ExtractionRegionId to the schema. Correct Forgotten Valley's generator placement and Ashglass's YAML plus generator placement. The intended regions are FV_MOUNTAIN_EVAC_ROUTE and AF_SHIPPING_BAY.
4. Resolve the RF_RESTORE_PUBLIC_LIGHTS dependency difference through approved map design.
5. Make one normalized manifest the sole source for both generated Luau and Studio authoring. Remove parallel hand-maintained map tables or enforce generated-file provenance and CI drift failure.
6. Extend MapManifestCompiler to validate and emit Interactions, ObjectivePoints and extraction-region data.
7. Add exact template-to-compiled-output crosswalk validation in MapLoader/bootstrap.
8. Add automated negative tests and Studio runtime tests, then complete physical traversal and gameplay verification.
9. Keep all five maps DesignOnly / RuntimeReady=false until the full production gate is satisfied.

## 11. Current conclusion

This audit confirms a systemic source-of-truth defect, not a one-file typo. The YAML point tables contain 15 mapping defects, the generator has two extraction placement mismatches, the validator does not validate either the YAML or extraction region, and the production compiler projection cannot represent the point/interaction crosswalk it needs to check.

Do not connect objective audio, prompts, HUD progress, progression rewards or Threat effects to these incorrect rows. Each should consume the same validated server-owned IDs and committed state derived from the canonical manifest. Keep generated map models prototype-only and all five maps RuntimeReady=false.

Related vault documents:
- [[Production/Ruined Season Audio Production/PR21 Five-Map Manifest Objective-Point Cross-Reference Defect Audit]]
- [[Development Intelligence/Deep Research - Five-Map Manifest to Runtime Conformance Audit]]
- [[Development Intelligence/Codex Start Prompt - Five-Map Runtime Conformance and Implementation]]
- [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]]
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]


## 12. Runtime adapter cross-reference — server-owned marker contract

A separate fetch of the runtime-registration branch (implementation/five-map-runtime-registration) confirms that the world marker requirements are not the same as the current YAML or Studio generator contract.

Source snapshots:
- ObjectiveInteractionAdapter.lua — SHA f0f1616e4bcdbf9642706bf63173d886c9df991e
- EscapeCoordinator.lua — SHA 7ab7b4fd24ffffd80f7ad99dc4f0c60312ca0d1b
- ObjectiveService.lua — SHA 57073a284a4096d1ab1ef8a12649620e03801ebb

The current ObjectiveInteractionAdapter:
- Requires every non-final ObjectivePoint to be a BasePart with ObjectiveId, finite positive ProgressAmount, non-negative InteractionCooldownSeconds and a ProximityPrompt.
- Rejects FinalEscape markers in ObjectivePoints and requires every non-final objective definition to have at least one bound point.
- On Prompt.Triggered, checks match phase, Survivor role, live character/humanoid, server-side distance to the marker, line of sight by server raycast and a server-side cooldown before calling ObjectiveService.UpdateProgress.
- Does not read InteractionId or RegionId from the marker, does not validate the point against a compiled InteractionDefinition, does not validate the marker's anchored/server-owned state, and does not check the prompt's server Enabled property as an explicit condition.
- It does not establish exact equality between the loaded map version and each point's versioned manifest record.

This has an important implication: the adapter can reject a template if a non-final objective has no point, but it cannot prove that a particular physical point is the correct authored interaction in the correct region. Its minimum adapter schema is not a replacement for the richer compiler crosswalk.

The current EscapeCoordinator:
- Requires each extraction BasePart to carry ExtractionMarkerId, non-negative InteractionCooldownSeconds and a ProximityPrompt; marker IDs must be unique.
- On AttemptEscape, checks that the player is in the target match and Survivor role, the match phase permits escape, extraction readiness is committed, the marker exists, the character is alive, distance and server raycast LOS are valid, and the server cooldown has expired.
- Does not validate the marker's RegionId/ExtractionRegionId against the map definition or compiled manifest. The generated PR #21 extraction marker currently uses the attribute name ExtractionId rather than ExtractionMarkerId and omits InteractionCooldownSeconds, so it does not satisfy this adapter's initialization contract.

Roblox's prompt-security guidance is stronger than merely reading Prompt.Enabled: an exploiter may fire ProximityPrompt events even when Enabled is false on the server, and client-visible prompt properties can be manipulated. Keep the adapter's server-side phase, role, distance, raycast, cooldown and state checks, then add exact map/marker/version authorization and rate limiting. A server Enabled-state check may be a useful additional consistency check, but it is not an authorization substitute.

Relevant source:
- [ObjectiveInteractionAdapter on runtime-registration branch](https://github.com/enginejank-arch/Afterlife/blob/implementation/five-map-runtime-registration/src/server/Services/ObjectiveInteractionAdapter.lua)
- [EscapeCoordinator on runtime-registration branch](https://github.com/enginejank-arch/Afterlife/blob/implementation/five-map-runtime-registration/src/server/Services/EscapeCoordinator.lua)
- [ObjectiveService on runtime-registration branch](https://github.com/enginejank-arch/Afterlife/blob/implementation/five-map-runtime-registration/src/server/Services/ObjectiveService.lua)
- [Roblox — Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)

**Codex instruction:** treat the adapter-required attributes as a runtime compatibility floor, not the complete map contract. The canonical compiler must also enforce InteractionId, RegionId, MapId/MapVersion and ExtractionRegionId parity. Do not add guessed ProgressAmount or cooldown values to make a template pass; keep them unresolved until approved.


## 13. PR #35 / PR #40 implementation snapshot

See [[Development Intelligence/Deep Research - PR35-PR40 Manifest Compiler and Threat Runtime Integration Audit]]. This follow-on audit distinguishes the real PR #35 improvements (mode-aware loader, full nine-field version bundle and positive template fixtures) from the remaining gaps: the compiler reads hand-maintained Luau rather than YAML, omits Interactions/ObjectivePoints/ExtractionRegionId, TrustedInteractionAdapter is not injected into MatchService, and PR #40 ThreatService is not wired to MatchService/bootstrap or a concrete AbilityRuntime. It also records the Cinderline WildfireRegionSet initialization contract and test evidence boundary.

The earlier section 5's MapVersion-only concern applies to the older greybox-authoring/runtime-registration branches, not the PR #35/40 MapLoader. Do not generalize that old defect to the newer source line: PR #35/40 compares all nine version-bundle attributes.


## 14. Extraction marker placement must use an explicit ExtractionRegionId

The current PR #21 generator places every extraction marker at the last region in `map.regions` (`map.regions[#map.regions][1]`) instead of reading `extraction.regionId`. The current validator checks only that one ExtractionPoint BasePart exists; it does not compare marker identity or actual region to the manifest.

Latest PR #21 point-region comparison:
- HollowForest: HF_EXTRACTION_CORRIDOR — builder coincides.
- ForgottenValley: YAML declares FV_MOUNTAIN_EVAC_ROUTE; builder places at FV_UNDERGROUND_SHELTER — mismatch.
- RookeryFairgrounds: RF_PERIMETER_GATE — builder coincides.
- AshglassFoundry: PR #21 YAML declares AF_BREAK_ROOM_SHELTER and builder places there, but the canonical Ashglass dossier and vault YAML identify AF_SHIPPING_BAY as the extraction approach — cross-authority mismatch.
- CinderlineRidge: CR_EVAC_STAGING — builder coincides.

This confirms two actual design/placement problems: Forgotten Valley's generated marker is placed in the wrong region relative to its own manifest; Ashglass's PR #21 manifest is not aligned with its canonical map dossier. Coincidence in the other three maps does not make last-array-element placement a safe contract.

**Required fix:** compile explicit `ExtractionRegionId` and validate the ExtractionMarkerId/RegionId/world instance tuple against the approved map design. Generator must place the marker from that field. Add wrong-but-valid-region fixtures for each map; existence/count checks are insufficient.

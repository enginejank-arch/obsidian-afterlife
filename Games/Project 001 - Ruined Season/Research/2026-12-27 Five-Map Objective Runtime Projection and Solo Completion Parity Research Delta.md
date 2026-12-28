# Five-Map Objective Runtime Projection and Solo Completion Parity Research Delta

**Date:** 27 December 2026  
**Project:** Project 001 — Ruined Season  
**Scope:** MapManifestCompiler, MapManifestCatalog, MapLoader, ObjectiveService, objective template attributes, 1v1 RequiredPlayers and test coverage  
**Status:** Static source reconciliation on a draft code branch; no code migration, tests, Studio execution or runtime session performed  
**Game repo:** `enginejank-arch/Afterlife` · branch `codex/rs-matchplace-manifest-compiler-integration`  
**Vault branch:** `production/ruined-season-map-gameplay-expansion`

## 1. Executive findings

The draft code branch has a strong **compile-time solo-completion rule**:
- `MapManifestCatalog.node()` emits `RequiredPlayers = 1`;
- `MapManifestCompiler` rejects any compiled objective where `RequiredPlayers ~= 1`;
- compiler tests explicitly mutate an objective to RequiredPlayers=2 and expect failure.

However, this does **not yet prove that the objective values used in a running match are the same values validated by the compiler**.

The inspected pipeline currently has two separate objective representations:
1. `MapManifestCompiler` validates objective nodes from the in-code typed Luau `MapManifestCatalog` projection and places those compiled nodes in `MapData.Manifest`.
2. `ObjectiveService:InitializeObjectives` independently reads Folder/Configuration children and attributes from the map template's `ObjectiveDefinitions` folder. It does not consume `MapData.Manifest.Objectives` in the inspected code.

The loader requires an ObjectiveDefinitions folder but does not compare its IDs, RequiredPlayers, RequiredProgress, dependencies, optional/final classification or names to the compiled manifest. The ObjectiveService obtains the template via `GetTemplate(mapId)`, not the already-loaded per-match MapData/compiled manifest. Thus, if those two sources differ, compile-time checks can pass while ObjectiveService executes different template values.

**This is a critical source-of-truth gap for the approved 1v1 requirement.** The compiler's RequiredPlayers=1 check is necessary but not sufficient until the runtime objective graph is derived from the compiled manifest or exact template/manifest parity is enforced before admission.

## 2. Exact source snapshot

| File | Branch | Blob SHA | Relevant observation |
|---|---|---|---|
| `src/server/Services/MapManifestCatalog.lua` | `codex/rs-matchplace-manifest-compiler-integration` | `1aeadc51c8e4835172742bb4f892d1775c455471` | Helper `node()` sets RequiredProgress=1 and RequiredPlayers=1 as greybox placeholders |
| `src/server/Services/MapManifestCompiler.lua` | same | `a800942d928b5d2eefe6496093cd48a417788b8b` | Rejects RequiredPlayers other than 1; requires positive integer RequiredProgress |
| `src/server/Services/MapLoader.lua` | same | `0b4ac16ac72a91d754ddeaf736ebd08722a1c472` | Compiles manifest before map load and retains compiled Manifest in MapData; also stores raw ObjectiveDefinitions template folder |
| `src/server/Services/ObjectiveService.lua` | same | `57073a284a4096d1ab1ef8a12649620e03801ebb` | Reads template ObjectiveDefinitions attributes independently; RequiredPlayers defaults to 1 only when attribute absent and otherwise accepts any positive integer |
| `tests/MapManifestCompilerTest.server.lua` | same | `621ad39d5f735fe90efd04beda8618d92952c428` | Tests compiler rejects RequiredPlayers=2 in a cloned manifest object |
| `tests/MapLoaderRuntimeReadinessTest.server.lua` | same | `7efcb728d2fa866a401df445c47429eb430c8e98` | Tests unready map rejected and ready map progresses to missing-template gate; no real template is loaded |
| `src/match/MatchPlaceBootstrap.server.lua` | same | `2bd1900fbaa771309c9845f87a38e5b60bd0e843` | Applies fail-closed MatchPlaceReadinessGate but does not instantiate the full gameplay service graph |

## 3. Compiler enforcement details

The inspected `MapManifestCompiler` objective compiler validates each node:
- ObjectiveId exists and is unique;
- Dependencies is a dense/valid string array;
- `RequiredPlayers == 1`;
- `RequiredProgress` is a positive integer;
- ObjectiveType is RequiredObjective, OptionalObjective or FinalEscape;
- FinalEscape cannot be optional;
- exactly one FinalEscape exists;
- the extraction readiness ID matches the terminal required objective;
- dependency graph is valid/acyclic;
- required objectives cannot depend on optional objectives.

The production compile gate additionally requires:
- ManifestStatus=Approved;
- RuntimeReady=true;
- NumericTuningApproved=true;
- MapVersion to match MapCatalog;
- complete version bundle ready.

This is correct as a manifest compile contract. It is not a runtime parity check unless the compiled result actually becomes the source of objective instances/progress.

## 4. Luau projection versus game YAML RequiredPlayers/RequiredProgress

The PR #21 game-repository YAML currently writes `requiredPlayers: TBD_POSITIVE_INTEGER` and `requiredProgress: TBD_POSITIVE_INTEGER` for objective definitions. The vault's map manifests set RequiredPlayers=1, while numeric RequiredProgress remains unresolved.

The PR #35 Luau `MapManifestCatalog.node()` helper currently sets:
- RequiredPlayers=1;
- RequiredProgress=1;
- a placeholder Name/Description and ObjectiveType.

This creates a content drift:
- RequiredPlayers=1 is an approved V1 constraint and should be represented as 1 in every canonical authored map manifest, not TBD.
- RequiredProgress=1 is a greybox placeholder, not approved production tuning. It must remain explicitly non-production while that placeholder exists.
- A source-generation/parity pipeline must preserve the different approval status of the fixed solo rule and unresolved progress tuning.

The compiler currently gates production with top-level NumericTuningApproved=false, so the present placeholder data cannot be treated as production-ready. The remaining risk is future gate misconfiguration or using the compiled graph and template graph separately.

## 5. MapLoader and ObjectiveService do not share one objective source

### 5.1 MapLoader

In the inspected PR #35 MapLoader:
- calls `MapManifestCompiler.Compile(mapId, {Purpose="Production"})` before loading;
- validates map template folders/classes, 11 spawn BaseParts and ThreatSpawn/ControllerAnchor mode;
- retains `Manifest = compiledManifest` in server MapData;
- retains `ObjectiveDefinitions = objectiveDefinitions`, the original template folder;
- keeps the template marker folder server-only and removes its clone from the replicated map.

There is no inspected comparison between:
- `compiledManifest.RequiredObjectives` + `OptionalObjectives`;
- template ObjectiveDefinitions children/attributes;
- ObjectivePoints / InteractionIds and their objective ownership.

### 5.2 ObjectiveService

The inspected `ObjectiveService:InitializeObjectives(mapId, matchId)`:
1. checks the map is supported and match ID valid;
2. checks that the map is loaded for the match;
3. calls `MapLoader:GetTemplate(mapId)`;
4. reads the template's `ObjectiveDefinitions` folder;
5. for each Folder/Configuration reads ObjectiveId, Name, Description, ObjectiveType, RequiredProgress, RequiredPlayers, Dependencies and IsFinalEscape attributes;
6. validates them locally and constructs the active ObjectiveService graph.

The service does not call `GetLoadedMapData(matchId)` and does not read `MapData.Manifest.Objectives` in the inspected implementation. It therefore does not prove the runtime graph equals the compiled graph.

### 5.3 Why this matters for 1v1

If the template has a RequiredPlayers attribute of 2:
- MapManifestCompiler's typed graph can still say 1;
- production compile can validate its own value;
- ObjectiveService reads 2 from the template and will require two distinct contributors;
- the match can soft-lock for one Survivor despite the compiler passing.

If the template has RequiredProgress=1 while the approved manifest intended a larger staged task, one interaction may complete it. If it has another dependency string/optional type than the compiler, the runtime graph and the validated graph diverge. Conversely, if template RequiredPlayers is absent, ObjectiveService silently defaults it to 1, masking a missing authoring field.

## 6. Test coverage gap

### Existing MapManifestCompiler test

The test clones the typed MapManifestCatalog entry, sets one required objective's RequiredPlayers=2 and confirms compiler rejects it. This proves the compiler's own validation logic. It does not construct a real map template or call ObjectiveService against the same manifest.

### Existing MapLoader readiness test

The inspected test verifies:
- an unready map is rejected before storage access;
- a ready map with no template progresses to the MapTemplatesMissing gate.

It does not load a real template, compare the objective definition folder against the compiled manifest or call ObjectiveService.

### Required new integration tests

1. **RequiredPlayers parity:** mutate a template objective to RequiredPlayers=2 while manifest projection remains 1; MapLoader must reject before spawning/admission.
2. **Progress parity:** mutate template RequiredProgress/dependencies/type/name while compiled graph stays unchanged; reject with a deterministic parity error.
3. **Missing attributes:** remove RequiredPlayers from a template; reject rather than silently default to 1 when manifest says the field is required.
4. **Extra/missing objective:** add/remove a template objective; reject exact ID-set mismatch.
5. **Optional isolation:** change an optional objective's type/dependency/gatesExtraction; reject mismatch.
6. **Extraction readiness parity:** template FinalEscape/IsFinalEscape/terminal node must equal compiled ExtractionReadinessObjectiveId.
7. **Runtime source assertion:** ObjectiveService is initialized from the already-loaded MatchId-specific compiled MapData (or from a versioned projection created from it), not a fresh, unpinned template lookup.
8. **Single Survivor completion:** a full required graph is completable by one Survivor using the compiled objective graph and approved interaction stages.
9. **Multi-map parity:** run the above against all five maps, not only Hollow Forest.
10. **Rejoin/restart consistency:** reinitialization cannot silently change objective graph/version for an active MatchId.

## 7. Recommended architecture resolution

Preferred option:
- MapLoader compiles and pins one immutable Manifest to MatchId MapData.
- ObjectiveService receives that exact compiled manifest (or `GetLoadedMapData(matchId).Manifest`) when it initializes.
- It constructs the runtime objective state directly from compiled `Objectives`, not from a second independent folder/attribute source.
- Server-only template folders are used only for physical marker/target resolution, and their marker IDs are exact-set parity checked against compiled manifest interaction/point definitions.
- MatchContext pins MapVersion, ObjectiveGraphVersion, ContentRevision and all catalog versions.
- Interaction adapter resolves stable interaction/point IDs and calls ObjectiveService with server-derived progress policy, not client amount.

Alternative if template attributes must remain the runtime projection:
- add a deterministic MapLoader parity validator comparing every objective definition attribute and ID set to the compiled Manifest before load;
- fail closed on missing/extra/mismatched fields;
- ObjectiveService reads the same version-pinned loaded MapData/template snapshot, not a new template lookup;
- tests prove the projection matches for all five maps.

Do not maintain compiled and template objective graphs as independent authorities.

## 8. Required data-authoring policy

- Set `RequiredPlayers: 1` in canonical YAML for all required and optional nodes where one participant is sufficient; the 1v1 product rule is fixed.
- Keep `RequiredProgress` unresolved/TBD in design YAML until greybox interaction-stage count and measured gameplay are approved.
- Never use the Luau `RequiredProgress=1` placeholder as production tuning.
- Add per-objective `ProgressRuleId` or an explicit list of ordered interaction stages, so the server computes progress from committed stage completion rather than trusting arbitrary client deltas.
- Keep all map manifests DesignOnly and RuntimeReady=false until the objective source parity and production tuning gates pass.

## 9. Related authorities

- [[Architecture/2026-12-27 Five-Map Code PR Stack and Source Reconciliation]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Catalog and Manifest Projection Parity Research Delta]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Objective Interaction Point and Stage Registry]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Completion and Codex Execution Tracker]]
- [[API Contracts/MapManifestCompiler and Catalog Registry - API Contract]]
- [[API Contracts/ObjectiveService - API Contract]]
- [[API Contracts/TrustedObjectiveInteractionAdapter - API Contract]]

**Limitations:** this is a static source audit against open draft PR source. No Luau test was executed, no actual template loaded in Studio, and no 1v1 match was run. The branch is not a merged production source.

# Ruined Season — Five-Map Map Design Completion and Codex Execution Tracker

**Date:** 27 December 2026  
**Project:** 001 — Ruined Season  
**Status:** Detailed map design handoff assembled; implementation/runtime gates remain open  
**Vault branch:** `production/ruined-season-map-gameplay-expansion`  
**Code-repository candidate:** `enginejank-arch/Afterlife`, `feature/ruined-season-five-map-runtime-foundation`

## 1. What this tracker means

“Design complete” means Codex has a coherent map-specific definition to build from: spatial graph, required/optional objective flow, interaction IDs, controller mechanics, counterplay, resource semantics, fallback, buildable placement, world-state rules, visual/audio assets, UI, accessibility and acceptance tests.

It does **not** mean the Roblox templates, assets, systems or live matches exist. Runtime-ready and playable remain separate verification gates.

## 2. Map-by-map content completion

| Map | Core gameplay identity | Required graph and optional play | Controller/world-state design | Greybox and acceptance | Design handoff |
|---|---|---|---|---|---|
| The Hollow Forest / Warden | Trace-reading, route discipline, facility repair | Required access → power → relay prep → rescue signal → individual escape; research archive and safe-route relay optional | 5 Warden abilities; coarse trace evidence, decoy, trap, committed pounce and recovery | Forest loop, facility interior loop, two extraction approaches, trap/pounce/fallback tests | Documented |
| Rookery Fairgrounds / Bellman | Cue verification, sound and controlled misdirection | Staff access → fair power → perimeter gate → rescue signal → individual escape; ledger and public lights optional | 4 Bellman abilities; verified lure signature, bounded attraction route change, committed rush | Midway loop and service bypass, mirror cue tests, gate recovery, no fake authoritative UI | Documented |
| Ashglass Foundry / Breaker | Heavy-attack timing, hard cover and industrial controls | Control station → furnace stabilization + route clearance → gate → individual escape; safety lights and shift records optional | 4 Breaker abilities; validated hard-cover classes, steam states, route lock and attack recovery | Layered but accessible industrial graph, collision/cover tests, attack-lane and hazard-combination tests | Documented |
| The Forgotten Valley / Tempest | Forecasting, high ground and service restoration | Power → comms plus independent route clearance → evacuation staging → individual escape; civic shelter and beacons optional | 4 bounded storm/flood/grid/structure actions; discrete recoverable state machines | Valley bowl/high-ground route, flood bypass, blackout readability, route/shelter invariant | Documented |
| Cinderline Ridge / Wildfire | Fuel graph, wind, water, firebreak and route planning | Pump → firebreak + route clearance → evacuation signal → individual escape; campground and lookout optional | 4 bounded wind/fire/smoke/timber actions; deterministic fuel-region graph and suppression | Ridge road + low-fuel quarry bypass, firebreak graph, smoke and route invariant tests | Documented |

## 3. Shared design package

- [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]] — master Codex instruction and phased execution.
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Gameplay Cohesion and Codex Build Standard]] — shared match, 1v1, resource, transaction, route, shelter, HUD, streaming and acceptance rules.
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Interaction and World-State Registry]] — stable InteractionIds, commit states and buildable placement zones.
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Optional Activities, Lore and Risk-Reward Registry]] — all non-blocking content and story beats.
- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Environment, Prop, Audio and VFX Asset Inventory]] — per-map environment kits, objective props, state variants, audio, VFX, UI assets, LOD and provenance.
- Five standalone blueprints are under [[Games/Project 001 - Ruined Season/Design/Maps/Complete Gameplay Blueprints]].

## 4. Known design-to-manifest migration work

The five existing YAML map manifests remain `design-only` and `runtimeReady: false`. The following additions are required before deterministic production compilation:

1. **Versioned interaction registry:** add all required and optional InteractionIds with owning ObjectiveId, target marker, interaction stage, commit rule, role/phase, tool/input semantics and idempotency.
2. **Buildable placement zones:** add the `buildablePlacementZones` schema with region, allowed BuildableIds, footprint, slope/ground constraints, collision class, cap and protected-volume exclusions.
3. **Item semantics:** separate reusable tool requirements from consumed input quantities and optional materials. The shared design proposal treats Repair Kit as a reusable tool and installed/delivered components as consumed inputs.
4. **State-machine catalogs:** encode Tempest storm/flood/grid/structure states and Wildfire fuel/wind/smoke states as server-owned, versioned data.
5. **Optional nodes:** ensure every optional ObjectiveId is explicitly `gatesExtraction=false`.
6. **Placement and resource crosswalk:** validate that each BuildableId is allowed on the map and each required ItemId has a primary and deterministic fallback source.
7. **Version pinning:** populate MapVersion and all required catalog/graph revisions only after the schema and source contract are agreed.

Do not add unrecognized fields to a runtime template and assume they are compiled. The manifest/compiler contract itself must be migrated and tested.

## 5. Known code-repository integration blockers

Inspection of the found code branch `feature/ruined-season-five-map-runtime-foundation` established:

| Area | Observed branch state | Required Codex work |
|---|---|---|
| MapCatalog | Registers all five V1 MapIds, each RuntimeReady=false | Preserve the five map/controller entries and compare latest branch tip |
| MapLoader | Uses MapCatalog but requires physical ThreatSpawn BasePart and template folders | Add explicit controller-only context/anchor support for Tempest/Wildfire; build actual templates and server markers |
| ObjectiveService | Hardcodes ForgottenValley and HollowForest only | Move validation to versioned registry/compiler and support all five maps |
| Trusted interactions | Progress requires a trusted adapter upstream | Implement server-resolved target/range/role/phase/item/nonce validation |
| Inventory/resources/crafting/shelters | Not complete as end-to-end map gameplay | Implement atomic transactions and map-specific catalog consumption |
| Threat abilities | No complete set of map controllers proven | Implement Warden/Bellman/Breaker effect ownership and bounded controller/hazard actions |
| Individual escape | Match-wide final-complete flag exists in inspected ObjectiveService | Add per-user escape state and immutable result integration |
| MatchPlace bootstrap | Does not build the complete gameplay service graph | Compose match/runtime/role/map/objective/escape/effect services and cleanup |
| Map templates/assets | README reports actual map assets absent | Create map models, geometry, markers and assets with provenance |

These are snapshots from the branch above. Codex must re-fetch current files and verify branch tip before implementation. A branch existing in GitHub does not prove it is open in the user's local Codex workspace or connected to Roblox Studio MCP.

## 6. Ordered Codex production gates

### Gate A — source and contract reconciliation
- Confirm the intended writable game repository/branch and Studio MCP session.
- Inspect live source, Rojo projects, packages, API contracts, tests and current catalog.
- Produce source-to-requirement mapping and identify incompatible signatures.

### Gate B — shared runtime foundation
- Versioned manifest compiler and immutable MatchContext.
- Explicit embodied-hunter vs environment-controller role context.
- Trusted interactions and objective DAG.
- Atomic inventory/resource/crafting/buildable transactions.
- Threat/effect owners and environmental MapHazardService.
- Survivor state, individual escape and result ownership.
- Shared map HUD and accessibility telegraphs.
- MatchPlace composition and match cleanup.

### Gate C — representative vertical slices
1. Hollow Forest + Warden.
2. Forgotten Valley + Tempest.
3. Rookery Fairgrounds + Bellman.
4. Ashglass Foundry + Breaker.
5. Cinderline Ridge + Wildfire.

For every slice: greybox, server markers, objective DAG, resources/fallbacks, controller state machine, HUD/audio, automated tests, Studio tests, 1v1 walkthrough and versioned evidence.

### Gate D — full five-map evidence
- All maps support one Survivor against one human controller.
- Required resources have deterministic alternate acquisition.
- Route and shelter invariants hold for every legal controller state.
- Optional content does not gate extraction.
- Individual escape, results and disconnect handling work.
- Mobile/gamepad/keyboard, streaming, reduced effects and audio-muted comprehension pass.
- Performance and memory are profiled on a representative low-end mobile device.
- Every shipped asset has provenance, approval and an actual asset ID.

## 7. Completion checklist

### Design/documentation
- [x] Five unique map fantasies and mechanic pillars documented.
- [x] Region and route graphs authored for each map.
- [x] Required objective steps and dependency logic documented.
- [x] Optional activities and environmental storytelling documented.
- [x] Controller ability/hazard telegraphs, counterplay and hard limits documented.
- [x] Stable interaction ID registry created.
- [x] Shared item/tool semantics and deterministic fallback rules documented.
- [x] Buildable placement zones specified.
- [x] Map-specific prop/audio/VFX/UI asset inventory created.
- [x] 1v1 adversarial test and greybox measurement plans documented.
- [x] Codex master prompt and map-specific blueprints linked.

### Implementation and proof — not yet complete
- [ ] Manifest/compiler schema migration and reference validation.
- [ ] Actual map templates, greybox geometry and protected volumes.
- [ ] Objective/interaction/resource/buildable runtime.
- [ ] Warden, Bellman and Breaker controller runtime.
- [ ] Tempest and Wildfire controller-only runtime and MapHazardService.
- [ ] Shared HUD, map boards, prompts, captions and input support.
- [ ] Per-user escape/results and complete MatchPlace lifecycle.
- [ ] Automated tests and Roblox Studio evidence.
- [ ] Device/performance validation.
- [ ] Owner acceptance of runtime evidence and asset provenance.

**Current conclusion:** the five maps now have a complete design handoff package for Codex to start implementation without inventing their core gameplay. They are not yet complete Roblox maps or playable V1 content. The remaining work is manifest migration, source implementation, geometry/assets and measured runtime proof.


## 8. Roblox streaming, security and accessibility test extension — 27 December research delta

Append this to the existing minimum-roster validation matrix. It does not replace the original map-specific scenarios.

| Scenario | Setup | Pass condition |
|---|---|---|
| Streaming interaction lifecycle | Set StreamingTargetRadius to 64; walk into each required interaction, leave region, return | Prompt appears only when target is streamed; authoritative objective state persists; no missed/duplicated commit |
| Streamed target remote | Send a request while the client target is absent or the prompt has just streamed out | Stable InteractionId resolves safely; no nil/Instance-reference dependency |
| Prompt spoof | Locally change Enabled, MaxActivationDistance, RequiresLineOfSight and HoldDuration; fire trigger/hold events out of range | Server rejects and leaves progress/items/route unchanged |
| Spatial query mismatch | Client query omits a streamed-out obstacle/part | Server raycast/overlap is authoritative |
| Physics ownership | Attempt to reposition unanchored freight, timber, gate, trap, pickup or hazard assembly from a client | No critical route/objective/hazard state is altered |
| Touched spoof | Fire or suppress Touched on player-owned assemblies | No critical pickup/damage/clearance/extraction depends only on Touched |
| Event loss/order | Suppress transient effects and force a missed UnreliableRemoteEvent | State snapshot/revision reconstructs current warning/route/objective state |
| Private threat data | Inspect replicas from Survivor and controller clients | Exact private trace/evidence/target state is not replicated to unauthorized users |
| Preference test | PreferredTextSize Largest, PreferredTransparency low, ReducedMotionEnabled true | No clipping/hidden text; cues remain legible; UI motion is reduced without removing warning timing |
| Audio group test | Independently mute/adjust ambience, music, effects and speech | Critical meaning remains accessible through approved visual/text alternative |
| Revisit after stream-out | Complete an interaction then leave and revisit its region | World shows current authoritative state and does not replay completion or reset the objective |
| Peak performance | Run largest hazard/effect state on low-end mobile and desktop baseline | Record frame-time distribution, client memory, server time, replication and streaming behavior; no unsupported pass claim |

A test must record exact device/profile, streaming properties, MapVersion/content revision and evidence. This extension is proposed and unexecuted.


## 8. Latest platform research cross-reference — 27 December 2026

[[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Roblox Streaming, Interaction Security, Physics and Accessibility Research Delta]] has been cross-linked into the Codex prompt, shared build standard, interaction registry, asset inventory, per-map blueprints/specifications, greybox test plan, API compiler contract and runtime integration backlog.

New requirements now explicitly include:
- streaming-aware local prompt lifecycle with stable server InteractionIds;
- ProximityPrompt and remote server validation beyond UI properties;
- collision/physics ownership for gameplay-relevant props;
- reliable authoritative state revisions/snapshots and recoverable transient effects;
- Roblox preferred text/transparency/reduced motion integration and independent audio groups;
- minimum-radius streaming traversal, stream-out/revisit, spoofing and physics ownership tests;
- MicroProfiler and low-end device evidence;
- 1v1 route/sightline/chokepoint/reprieve/spawn-pair evidence.

These are design and QA requirements only. No map templates, code implementation, Studio session, performance profile or playtest is newly claimed by this research update.


## 9. Latest topology and source-stack research — 27 December 2026

New evidence-backed work has been linked in [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta]].

**New map design requirement:** every map needs exactly eleven distinct Survivor spawn markers, not only two or more candidates. All eleven need 1v1 spawn-pair validation; full-roster tests must place all eleven simultaneously. The current source branch assignment always gives the lone Survivor the lowest marker ID, so the production spawn selector needs a reproducible server-owned rotation/seed.

**New geometry requirement:** abstract route-edge BFS is not physical traversal. Every critical route requires Studio navmesh review plus actual character traversal, slope/clearance/collision/streaming and hazard-state testing. Record route travel time, objective exposure, choke-point campability and reprieve opportunities without inventing thresholds.

**New branch state:** draft PR #16/#21/#33/#34 cover greybox and manifest authoring; PR #17/#24 cover loader contract; PR #35/#36/#37/#40 form a separate compiler/participant/combat/Threat chain; PR #50 is a composition contract; PR #51 is admission departure handling. None has merged into one verified production chain. The exact branch stack and source hashes must be inspected before Codex edits.

**Still not proven:** Studio generator run, final geometry, physical traversal, UI/controller deck, Luau test execution, full MatchPlace composition, runtime readiness or published assets.

- [[Architecture/2026-12-27 Five-Map Code PR Stack and Source Reconciliation]] — current draft PR lineage, loader/compiler/ObjectiveService source corrections, controller modes and remaining integration gaps.


## Disaster Controller client experience handoff

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Disaster Controller Command Deck UI and Network Contract]] — shared command-deck UX and server contract for Tempest/Wildfire, including current source gap and acceptance tests.


## 10. Current catalog parity blocker

[[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Catalog and Manifest Projection Parity Research Delta]] documents a newly verified content/source mismatch:
- game YAML has 11 numbered spawn markers per map, while PR #35 Luau MapManifestCatalog still has two A/B candidates;
- compiler only validates the candidate array is non-empty/unique; no count-eleven check was found;
- MapLoader checks eleven template BaseParts, but exact marker-name-set equality with the compiled manifest was not found;
- code YAML SharedCatalog uses MAT/SUPPLY/TOOL/KIT IDs, whereas Luau projection and vault catalog use other IDs and type boundaries;
- some Rookery/Ashglass/Cinderline map-specific items/recipes are not defined in the game SharedCatalog, and several KIT_ identifiers have no exact vault counterpart.

Do not resolve by automatic rename. Require a versioned field-level parity generator and owner-reviewed typed crosswalk. This is a release blocker before map manifest production compilation.

## 11. Greybox generator blockers added by static audit

Read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]]. Confirmed source defects: Forgotten Valley extraction marker is placed in Underground Shelter instead of Mountain Evac Route; Ashglass extraction marker is placed in Break Room Shelter instead of Shipping Bay; Rookery's shelter fallback is placed at Main Gate rather than First Aid Pavilion; opening-protection volumes do not implement gameplay protection. The current flat geometry/straight route strips are a topology prototype only. These must be corrected and then inspected in Studio before any geometry gate advances.


## 12. Greybox validator coverage gate

[[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Greybox Generator Geometry and Marker Audit]] now records the current validator's actual coverage and gaps.

Required validator updates:
- compare the exact eleven spawn ID set to the compiled manifest candidate set and the actual template marker set;
- validate explicit extractionRegionId against the final objective's ObjectiveRegionId;
- validate explicit per-map shelterRegionIds (including Rookery First Aid Pavilion);
- require ResourceSpawns and ShelterZones folders and validate region/type/marker references;
- report disabled placeholder ProximityPrompts as "not implemented", not usable objectives;
- validate hazard/protected/objective/spawn/extraction marker overlaps and route geometry connections as static preflight;
- retain mandatory navmesh and actual-character traversal review.

A structural validator PASS must never be represented as a physical geometry, gameplay, accessibility, performance or runtime PASS.


# 22. Objective point mapping and interaction-stage source parity — mandatory

Before implementing map interactions, read [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]].

The PR #21 YAML's Rookery, Ashglass and Cinderline `objectivePoints` arrays currently assign every point to the first objective and the first region:
- Rookery: all six point rows are RF_FIND_MAINTENANCE_ACCESS / RF_MAINTENANCE_TUNNEL.
- Ashglass: all six are AF_LOCATE_CONTROL_STATION / AF_CONTROL_LOFT.
- Cinderline: all six are CR_RESTORE_WATER_PUMP / CR_WATER_TANK_CREEK.

Hollow Forest and Forgotten Valley mappings are mostly correct. HF_PREPARE_EXTRACTION requires a decision on Radio Room vs external antenna target.

Codex must fix the map YAML and create a parity test against:
1. objective definitions;
2. interaction registry;
3. point/target marker data;
4. RegionId ownership;
5. code-side MapManifestCatalog projection;
6. generated prototype marker attributes.

Add separate `InteractionPointId`, `InteractionId`, `ObjectiveId`, `RegionId`, and stage/commit identity. A physical station may host multiple validated interactions. Never let a client choose a stage or submit progress delta.

Stop production compile while any point maps to an incorrect ObjectiveId/RegionId or any required/optional interaction remains unresolved.


## 20. Resource/shelter/point data parity — pre-compile gate

The catalog and objective-point audits now show:
- Luau MapManifestCatalog resource groups differ from the individual resource nodes in the YAML manifests;
- shelter-zone counts differ for Forgotten Valley, Rookery, Ashglass and Cinderline;
- map-specific ItemIds/Kit/Buildable allowlists are not equivalent;
- objective point ObjectiveId/RegionId rows are malformed in Rookery, Ashglass and Cinderline;
- the Studio generator's hard-coded objectiveRegions mapping differs from those YAML rows.

Before production compile, establish one canonical source and prove full field-level parity for ResourceIds/ItemIds/fallback paths, Shelter/Placement ZoneIds/Buildable allowlists, ObjectivePointId/ObjectiveId/RegionId, interactions/stages and extraction RegionIds. Read the linked parity research docs; do not hand-map by name similarity.


## 21. Objective point/stage authoring authority

Read [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Objective Interaction Point and Stage Registry]]. The registry separates a physical InteractionPointId from its discrete InteractionIds and ordered stages. This prevents client-selected stage progression and supports multiple interactions at one panel/console/gate.

The current game YAML objectivePoints rows for Rookery/Ashglass/Cinderline are wrong; do not treat the prototype generator's separate hard-coded `objectiveRegions` table as authoritative. The vault-approved point/stage registry must generate YAML, Luau projection and prototype marker attributes, with full-field parity tests.


## 22. Objective runtime source-of-truth blocker

[[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Runtime Projection and Solo Completion Parity Research Delta]] records a critical code-path gap:
- MapManifestCompiler validates a Luau graph with RequiredPlayers=1.
- MapLoader stores that compiled manifest in MapData but also retains ObjectiveDefinitions template folder.
- ObjectiveService independently reads template ObjectiveDefinitions attributes from GetTemplate(mapId); no full graph parity check or compiled-manifest consumption is present in the inspected source.

Before any runtime-ready gate:
1. objective service consumes the per-match compiled graph, or MapLoader proves exact template/manifest parity;
2. RequiredPlayers, RequiredProgress, dependencies, objective types and terminal extraction flags match exactly;
3. RequiredPlayers=1 is set in canonical YAML and compiler projection;
4. RequiredProgress=1 stays a placeholder until authored/tested progress rules are approved;
5. a real 1-Survivor integration test completes all required graphs for all five maps.


## 24. Objective interaction architecture and multi-stage state — new blocker

The current code has two adapters but only the prompt-bound ObjectiveInteractionAdapter is wired into MatchService. TrustedInteractionAdapter is not wired; its manifest.Interactions compiler field and injected AllowRequest/GetMatchContext policies are absent/unproven. See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Interaction Adapter Integration and Stage Enforcement Research Delta]].

The current ObjectiveService is a scalar progress counter with no ordered stage owner. See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Multi-Stage Objective Progress and Runtime State Research Delta]]. Implement one canonical interaction gateway and server-owned StageState before enabling any multi-stage prompts.


## 25. Interaction adapter integration remains a production gate

See [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Interaction Adapter Integration and Stage Enforcement Research Delta]].

The current game repository has two adapter modules; MatchService still wires the legacy prompt-based ObjectiveInteractionAdapter. TrustedInteractionAdapter is present, but its manifest.Interactions field and injected AllowRequest/GetMatchContext dependencies are not yet integrated. The compiler branch omits Interactions. ReadinessGate checks ModuleScript presence, not runtime wiring. Do not enable prompts until one canonical server interaction path, policy and stage enforcement are active and tested.


## 27. Threat runtime architecture and ability phase parity — blocker

[[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Threat Ability Phase, Effect Routing and Counterplay Parity Research Delta]] finds overlapping generic ThreatService and specialized controller services, an ability catalog phase default that needs alignment with match lifecycle, ambiguous Shelter-vs-MapHazard routing for structural shock/timber, and a missing injected AbilityRuntime. All abilities remain DesignOnly/NumericTuningApproved=false. Codex must choose one canonical controller/ability owner and validate telegraph → effect → recovery → cleanup and counterplay per map before advancing runtime status.

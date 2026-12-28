# Five-Map Spawn Distribution, Topology and Encounter Fairness Research Delta

**Date:** 27 December 2026  
**Project:** Project 001 — Ruined Season  
**Scope:** V1 map topology, 1v1 spawn fairness, 11-Survivor roster support, route validation, objective exposure, controller access, and map implementation branch reconciliation  
**Status:** Evidence-backed design and source reconciliation; no Roblox Studio execution, physical traversal, playtest or runtime promotion performed  
**Vault branch:** `production/ruined-season-map-gameplay-expansion`

---

## 1. Executive findings

This research identifies six concrete changes required before the five map designs can be treated as implementation-ready:

1. **Eleven spawn markers are required per map.** The approved maximum is one human controller plus up to eleven Survivors. PR #21 adds eleven distinct Survivor spawn IDs to each manifest and the greybox generator. The vault's earlier two-candidate wording is no longer sufficient.
2. **The current greybox spawn assignment does not exercise all eleven positions in 1v1.** The generator places all eleven marker parts in the first region using a fixed offset ring. The current branch's MapLoader sorts Survivor players by UserId and spawn markers by Name, then pairs by index. With one Survivor, marker `01` is therefore always selected. A server-seeded, reproducible spawn selection/rotation policy is needed for minimum-roster coverage.
3. **Spawn marker count and names are not the same as safe spawn coverage.** The generator proves eleven named parts exist. It does not prove adequate separation, ground contact, camera safety, collision, readable orientation, safe opening, no controller line of sight, or a viable exit route.
4. **The validator's route check is abstract.** It performs graph-connectivity checks over authored region-route metadata, but explicitly does not validate physical geometry or traversal. Roblox Studio's navigation mesh and PathfindingService tools can help identify unwalkable regions, but actual player-character traversal remains mandatory.
5. **Controller-anchor work exists in a later loader-contract branch.** PR #24's loader branch and the compiler-integrated PR #35 branch both have a mode-aware loader that requires `ThreatSpawn` for embodied hunters and `ControllerAnchor` (with no `ThreatSpawn`) for Environmental Controllers. That fixes the older MapLoader mismatch in those branches, but the branches remain draft and their ancestry differs.
6. **The current development work is split across draft PR stacks.** Greybox/manifest authoring, loader/runtime readiness, compiler integration, participant state, combat, threat orchestration and MatchPlace composition do not yet form one merged, tested production branch. Codex must reconcile the intended stack before implementation or merge.

## 2. Current GitHub source evidence — 27 December 2026

The separate Roblox game repository is `enginejank-arch/Afterlife`. The following draft PRs were reviewed. All were open and marked draft at the time of inspection; no PR was merged or executed in Roblox Studio during this research pass.

| PR | Branch / purpose | Base relationship | What the source/draft adds | What it does not prove |
|---|---|---|---|---|
| [#16 — five-map greybox authoring](https://github.com/enginejank-arch/Afterlife/pull/16) | `implementation/five-map-greybox-authoring` | Based on `codex/rs-od065-queue-shop-integration-v3` | Studio-only five-map greybox generator, structural validator, template contract, review checklist, fail-closed loader/test scaffolding | No Studio generation, traversal, final geometry, physical validation or runtime assets |
| [#21 — five-map manifests](https://github.com/enginejank-arch/Afterlife/pull/21) | `codex/rs-three-map-manifest-authoring` | Child of #16 | Five design-only manifests, eleven Survivor spawn IDs per map, map/region/objective/ability crosswalk, asset-free themed visual dressing, strategic controller deck proposal, identity test | No YAML compiler in production, final map assets, approved tuning, Studio validation or map readiness |
| [#33 — manifest identity parity](https://github.com/enginejank-arch/Afterlife/pull/33) | `codex/rs-map-manifest-identity-parity` | Child of #21 | Normalizes code projection identity fields to MapCatalog; adds parity test | Test authored/registered only; no Studio run |
| [#34 — manifest compiler](https://github.com/enginejank-arch/Afterlife/pull/34) | `codex/rs-map-manifest-compiler` | Child of #33 | Deterministic typed compiler over MapManifestCatalog data; validates identity, IDs, arrays, objective DAG, optional/required dependencies, region references, controller marker mode, production version/readiness gates | Does not parse YAML directly; no production manifest approval or runtime readiness |
| [#17 — MatchPlace readiness gate](https://github.com/enginejank-arch/Afterlife/pull/17) | `codex/rs-matchplace-runtime-composition` | Separate MatchPlace stack | Structural startup/readiness gate and fail-closed map admission | Does not provide full gameplay runtime composition; tests not run in Studio |
| [#24 — five-map loader contract](https://github.com/enginejank-arch/Afterlife/pull/24) | `codex/rs-matchplace-five-map-loader-contract` | Child of #17 | Mode-aware loader, 11-spawn validation, full version-bundle checks, ControllerAnchor/ThreatSpawn exclusivity, source tests | Still a draft separate stack; tests authored/registered, not executed |
| [#35 — compiler into MatchPlace](https://github.com/enginejank-arch/Afterlife/pull/35) | `codex/rs-matchplace-manifest-compiler-integration` | Based on `codex/rs-party-continuity-snapshot` | Ports compiler into MatchPlace branch; loader calls production compile before map clone; stores compiled immutable manifest; readiness gate includes compiler | All maps remain DesignOnly/RuntimeReady=false; source integration review only; no Studio map load |
| [#36 — Survivor state](https://github.com/enginejank-arch/Afterlife/pull/36) | `codex/rs-survivor-state-service` | Child of #35 | Canonical 1–11 Survivor roster state and per-user Active/Downed/Revived/Escaped/Eliminated/Disconnected/ReconnectPending states | No full MatchPlace composition, down/revive tuning or runtime execution |
| [#37 — combat service](https://github.com/enginejank-arch/Afterlife/pull/37) | `codex/rs-combat-service` | Child of #36 | Server-authoritative damage/status/revive contract with idempotent effects | No balance tuning or live combat proof |
| [#40 — Threat service](https://github.com/enginejank-arch/Afterlife/pull/40) | `codex/rs-threat-service` | Child of #37 | 21-map-ability catalog and server-authoritative orchestration | All abilities remain DesignOnly/NumericTuningApproved=false; injected AbilityRuntime still outstanding |
| [#50 — MatchPlace composition contract](https://github.com/enginejank-arch/Afterlife/pull/50) | `codex/rs-matchplace-composition-contract` | Separate later policy/results stack | Source-grounded composition lifecycle contract | Documentation only; no composition root or runtime behavior |
| [#51 — admission departure race](https://github.com/enginejank-arch/Afterlife/pull/51) | `codex/rs-match-runtime-admission-race` | Child of #50 | Reconciles departures during admission and bounded startup retry adapter | No Studio/TestEZ/Luau runtime test |

### 2.1 The two relevant implementation lineages

**Map/content lineage:** #16 → #21 → #33 → #34.

**MatchPlace/loader lineage A:** #17 → #24 → #25 → #26.

**MatchPlace/compiler/gameplay lineage B:** #32 → #35 → #36 → #37 → #40.

These are not one merged branch. Similar loader, catalog and compiler work appears across separate lineages. Before implementing or merging, Codex must compare file-level heads and choose one integration path; do not blindly merge both variants of MapLoader, MapCatalog, ObjectiveService, MatchPlaceReadinessGate or bootstrap.

PR #35's current branch includes the mode-aware ControllerAnchor logic and manifest compiler port. PR #24 contains a separate loader-contract fix. Both are drafts; verify the intended parent/base and diff before choosing which changes to port.

### 2.2 Corrected source-level facts

- The current five-map MapCatalog identity matrix includes all five maps. Its controller modes are `EmbodiedHunter` for Warden/Bellman/Breaker and `EnvironmentController` for Tempest/Wildfire.
- The older MapLoader snapshot requiring ThreatSpawn for every map is not the only current branch. The newer PR #24 and PR #35 source branches are mode-aware and require exactly eleven distinct direct Survivor spawn BaseParts.
- PR #35 MapLoader validates the full map version bundle and calls `MapManifestCompiler.Compile(mapId, {Purpose="Production"})` before cloning/loading.
- The compiler imports `MapManifestCatalog.lua`, a typed Luau table projection. It does not read/parse the checked-in YAML files directly. A source-generation/parity pipeline is still needed to prevent YAML and Lua catalog drift.
- The current code MapCatalog values and all five map manifests remain fail-closed: RuntimeReady=false, DesignOnly, and/or unresolved version bundle.
- MatchPlaceBootstrap on the inspected integration branch runs a readiness gate and constructs admission/profile/monetization/shutdown services, but it does not yet instantiate the complete gameplay graph. PR #50 explicitly says its composition contract is documentation-only and does not satisfy the missing composition root.
- The current MatchPlace readiness gate is structurally closed while modules/policies and at least one RuntimeReady map are missing. PR #40 reports its draft branch still has eight required modules absent; all ability definitions remain design-only.
- Studio greybox generator, visual dressing and semantic validator are Studio-only scripts. No output from those scripts was inspected in this research pass.

## 3. Eleven-spawn requirement and current implementation behavior

### 3.1 Required roster shape

The approved standard maximum is twelve total participants:
- 1 human Threat Controller;
- 1–11 Survivors.

Therefore each production map template must contain **exactly eleven unique Survivor spawn markers**. Two starter markers are not enough for the approved standard roster. The minimum 1v1 match still uses one of those eleven positions.

### 3.2 Source branch findings

PR #21 defines these eleven IDs per map:

| Map | Spawn ID pattern |
|---|---|
| Hollow Forest | `HF_SURVIVOR_SPAWN_01` … `HF_SURVIVOR_SPAWN_11` |
| Forgotten Valley | `FV_SURVIVOR_SPAWN_01` … `FV_SURVIVOR_SPAWN_11` |
| Rookery Fairgrounds | `RF_SURVIVOR_SPAWN_01` … `RF_SURVIVOR_SPAWN_11` |
| Ashglass Foundry | `AF_SURVIVOR_SPAWN_01` … `AF_SURVIVOR_SPAWN_11` |
| Cinderline Ridge | `CR_SURVIVOR_SPAWN_01` … `CR_SURVIVOR_SPAWN_11` |

The Studio generator uses a shared eleven-offset pattern for all five maps. It places all eleven marker parts relative to the centre of the first region, not at eleven separately distributed map locations. The generated offsets form a ring-like opening cluster inside the provisional first-region tile. The coordinates, floor size and marker placements are provisional prototype values, not approved geometry.

The PR #21 manifest generator also sets a single physical ThreatSpawn for Warden/Bellman/Breaker and a ControllerAnchor for Tempest/Wildfire.

### 3.3 Minimum-roster assignment defect to resolve

The PR #35 MapLoader:
1. sorts Survivors by UserId;
2. sorts spawn BaseParts by Name;
3. assigns the first Survivor to the first spawn, the second to the second, and so on.

This is deterministic and prevents duplicate assignment, but in a 1-Survivor match it always uses `*_SURVIVOR_SPAWN_01`. The other ten positions are not exercised by normal 1v1 spawn selection unless the test harness explicitly selects them.

**Required design correction:** production spawn assignment should use a server-generated, reproducible per-match spawn plan. For a 1-Survivor match, choose one of the eleven valid spawn markers using a server-owned seed bound to the MatchId/MapVersion. For an N-Survivor match, choose N unique markers without replacement. Record the selection in match diagnostics so a defect can be reproduced. Clients must not choose their spawn or submit an arbitrary index. A rejoin must follow the approved participant-recovery policy; do not silently reroll the spawn.

For full 11-Survivor roster, all eleven distinct spawn markers are used once. Test that the simultaneous formation is physically separated, safe and capable of exiting the opening region without collision congestion.

### 3.4 Spawn ID migration conflict

The vault's original map specifications and the code repository's `MapTemplateAuthoringContract.md` still describe named candidate pairs such as `HF_SURVIVOR_SPAWN_EDGE_A/B`, `FV_SURVIVOR_SPAWN_TOWN_A/B`, `RF_SURVIVOR_SPAWN_GATE_A/B`, `AF_SURVIVOR_SPAWN_RECEIVING_A/B`, and `CR_SURVIVOR_SPAWN_RANGER_A/B`.

The newer PR #21 generator/manifests use numbered IDs `*_SURVIVOR_SPAWN_01..11`. This is a source/document identity mismatch. Do not silently discard existing IDs. The next manifest/authoring revision must explicitly map legacy A/B candidate names to numbered slots or preserve them under a documented alias/migration. Keep MapVersion and content revision unchanged until an approved versioned migration exists.

## 4. Physical topology validation — three distinct graphs

A map must pass three different graph checks. None substitutes for the others.

### A. Objective dependency DAG

Validates order, prerequisite edges, exactly one terminal extraction-readiness node, absence of cycles and required-to-optional dependencies. This graph proves logical task order only.

### B. Region / route adjacency graph

Validates that regions have authored route links and that at least one abstract graph path exists between spawn, objective regions, mandatory resource sources, shelters and extraction. The current greybox validator performs graph checks over route-link metadata. It does not prove the corridor geometry physically connects.

### C. Physical traversal graph

Validates actual character movement through geometry:
- grounded walkable navmesh and continuous floors;
- stairs, ramps, doorways and vertical connectors;
- slope, headroom, collision and avatar clearances;
- water/swim or hazard modifiers where used;
- no gaps hidden by decorative geometry;
- no disconnected route caused by overlapping or mismatched region volumes;
- route viability after hazard state and collision transitions.

Use Roblox Studio's Navigation Mesh visualization and Pathfinding modifiers as a diagnostic. Roblox Pathfinding can identify logical walkable/swimmable areas and path costs, and `Path.Blocked` supports recomputation for dynamic obstructions. However, pathfinding success is not a substitute for walking every route with the actual Survivor rig, controller rig where present, collision state and input devices.

Streaming can change whether a path is blocked or unblocked. Re-test physical routes after stream-in/out and region revisit. Server-side path queries have full world visibility; client queries may only see streamed geometry.

## 5. Map topology and encounter-fairness measurement protocol

Codex/level design must maintain a map measurement sheet. Numeric pass/fail thresholds remain TBD until greybox test data and owner review exist.

| Metric | Measurement method | Why it matters |
|---|---|---|
| Spawn-to-first-action time | Repeated actual Survivor runs from each of 11 marker candidates; record median and p90 per spawn | Detects spawn positions that delay onboarding or expose an immediate attack |
| Spawn footprint clearance | Character bounding-box/overlap test at spawn and after character load; verify no spawn-marker collision, floor penetration or pair overlap | Prevents spawn stacking and unsafe character placement |
| Opening sightline | Server/Studio ray checks plus visual review from each monster start to every Survivor spawn and first interaction volume | Catches immediate line-of-sight pressure and spawn camping |
| First-objective reachability | Physical walk and navmesh review from all spawn candidates | Confirms orientation and required progression begins |
| Objective travel time | Measure each physical route between required node regions, with Survivor rig and device input | Exposes overly long or inaccessible branches |
| Route choice | Observe route chosen across repeated controlled runs, no pressure and under controller pressure | Confirms alternatives are meaningful rather than decorative |
| Route cost difference | Record traversal time, exposure, cover, hazard susceptibility and resource access for each option | Ensures route trade-offs are real |
| Interaction exposure | Record proportion of each objective's interaction time visible/reachable from legal controller positions; repeat across map phases | Detects panels that become unavoidable kill zones |
| Chokepoint control | Test whether one controller position can simultaneously deny every route into a required task or extraction | Prevents permanent camping/soft-lock |
| Reprieve opportunity | Record safe reorientation windows and routes after each counterable action | Maintains meaningful counterplay without permanent safety |
| Hazard route invariant | Recalculate/physically re-walk required path after every legal hazard/ability combination | Ensures one full route and required fallback remain |
| Full-roster congestion | Run all eleven Survivors from the eleven spawn markers and move them through shared exits, task areas and shelter approaches | Detects crowding and blocked circulation at max roster |
| Sightline landmark recognition | Ask test players to orient from each spawn/region using the landmarks without relying on color alone | Ensures readable navigation |
| Counterplay success | Record warning noticed, response chosen, actual avoidance/mitigation and recovery opportunity for every ability | Tests real counterplay instead of mere telegraph existence |
| Escape route selection | Measure selected approach and individual escape results after readiness | Detects dominant route and exit congestion |
| Stream-out/revisit | Repeat route and interaction after streaming region out and back in | Confirms visual/interaction state reconstructs correctly |

**Do not invent universal time/visibility thresholds.** Establish baseline distributions, inspect outliers and agree thresholds through repeated 1v1 and full-roster playtests. Keep each run's MapVersion, geometry revision, spawn marker, controller start, platform, input type and test condition.

## 6. Map-specific topology measurements

### The Hollow Forest / Warden
- Test all 11 forest-edge spawn positions against the Warden's single start marker and first access objective.
- Measure pounce-lane visibility and whether every opening marker has a meaningful forest/creek route decision.
- Check that Root Snare can never cover the only route out of a spawn or first interaction zone.
- Measure whether facility loops break pursuit without creating permanent safe loops.
- Check above-ground fallback paths if the optional underground level is not visited.

### The Forgotten Valley / Tempest
- Test every town spawn against the controller anchor and first utility/route tasks.
- Check that flood-state changes preserve a physical high-ground route from all required regions to evacuation.
- Confirm the controller's region command targets are meaningful from the Strategic Command Deck proposal without requiring a physical Threat avatar.
- Test simultaneous eleven-player circulation around utility panels, route clearance and high-ground shelters.

### Rookery Fairgrounds / Bellman
- Test all gate spawn positions against Bellman's service-side start and first cue.
- Verify both Midway and Maintenance Tunnel routes are physically connected and have different tactical costs.
- Test moving attraction geometry and route collision before/after reversal; a graph edge must not remain marked open while its physical path is blocked.
- Check that mirror visuals do not hide door frames, collision edges, exit markers or a real Bellman.

### Ashglass Foundry / Breaker
- Test all receiving-yard spawn positions against the Breaker's furnace-side start and first objective.
- Validate floor/navmesh continuity between furnace, casting, cooling and shipping regions, including all ramp/loft accesses.
- Measure hard-cover exposure and the ability to leave Grounding Blow/Charge lanes from each mandatory interaction.
- Test that Forge Lock cannot physically block both required branches or the only remaining shipping path.

### Cinderline Ridge / Wildfire
- Test every ranger-station spawn against the controller anchor, pump route and first hazard opportunity.
- Physically verify both Ridge Road and Quarry/Creek bypass to Evac Staging; do not rely on route-edge metadata.
- Verify each fuel edge respects firebreak geometry, low-fuel zones and safe routes in all legal wind directions.
- Check smoke visibility and mobile landmark recognition from every route junction.

## 7. Disaster Controller Strategic Command Deck — discovered proposal

PR #21 adds `Design/DisasterControllerStrategicCommandDeckProposal.md` in the game repository. It proposes:
- command-only role with no embodied monster body;
- a server-authorized payload with MapId, match phase, ControllerAnchor transform, region/objective summaries and server-authored ability definitions;
- bounded pan/zoom within authored map bounds rather than unrestricted free-fly scouting;
- region board and ability console using only server-provided RegionIds/AbilityIds;
- client submits AbilityId, RegionId and RequestId only; server validates and commits all effects;
- reduced-motion camera behavior and no disruption of Survivor controls/UI.

This is a design proposal, not implemented UI. The current mode-aware MapLoader keeps ControllerAnchor in server MapData and does not teleport a disaster controller to it. The client strategic camera/command deck is still a separate implementation and acceptance gate. A physical anchor must not be sent as an unrestricted client Instance or permit arbitrary camera scouting beyond approved bounds.

## 8. Manifest and catalog parity issue

PR #21's YAML manifests use a different item namespace from the canonical vault SharedCatalog proposal. Examples:
- Code manifests/catalog use `MAT_WOOD`, `MAT_SCRAP`, `MAT_METAL`, `MAT_CLOTH`, `MAT_ELECTRICAL`, `MAT_FUEL`, `TOOL_REPAIR_KIT`, `SUPPLY_FOOD`, `SUPPLY_MEDICAL`.
- Vault map manifests/catalog use `ITEM_WOOD`, `ITEM_SCRAP`, `ITEM_METAL`, `ITEM_ELECTRICAL_COMPONENT`, `ITEM_REPAIR_KIT`, etc.
- Code map-specific kit candidates use names such as `KIT_FLOOD_BARRIER`, `KIT_NOISE_DAMPENER`, `KIT_FIREBREAK_TOOL`, while the vault uses separate `KitItemId`, `BuildableId` and `RecipeId` fields.

The code PR's compiler consumes a Luau `MapManifestCatalog` projection, not the Obsidian YAML directly. A parity layer must explicitly crosswalk ItemId, KitItemId, BuildableId and RecipeId, preserve the distinction between inventory kit and placed world object, and prove the YAML-to-Luau projection is synchronized. Do not rename or alias catalog IDs casually; use a versioned catalog migration and test.

## 9. Ordered Codex follow-up work

1. Select the intended Git branch stack and reconcile MapLoader, MapCatalog, MapManifestCatalog/Compiler, ObjectiveService, MatchPlaceReadinessGate and bootstrap before editing.
2. Implement or confirm source-generated parity between the canonical Obsidian YAML and code-side MapManifestCatalog. Avoid maintaining independent copies by hand.
3. Resolve the spawn ID migration from named A/B candidates to numbered eleven-slot IDs.
4. Change minimum-roster spawn selection so one Survivor is assigned a server-seeded/reproducible marker among all eleven candidates; preserve unique selection for larger rosters and exact eleven usage at max roster.
5. Confirm the generator's eleven offsets are adequate for eleven simultaneous avatar rigs. Geometry remains provisional; no pass claimed.
6. Add spawn assignment tests for 1, 2, 6 and 11 Survivors, repeated MatchIds/seeds, duplicate marker rejection and rejoin policy.
7. Add per-spawn physical traversal and spawn-to-first-objective reviews; do not rely on abstract BFS only.
8. Implement the Disaster Controller Strategic Command Deck, camera bounds and private controller-only presentation payload; the current proposal is not source.
9. Run Studio greybox generator + visual pass + validator manually, then physically inspect and traverse all maps.
10. Profile one Survivor and eleven Survivors on low-end mobile and desktop; record streaming, memory, frame-time, input and network conditions.
11. Keep all map/compiler/readiness gates false until reviewed geometry, tuning, asset provenance, version bundles and complete runtime integration are accepted.

## 10. Evidence and source register

### Official Roblox platform guidance
- Roblox Creator Hub — [Pathfinding](https://create.roblox.com/docs/characters/pathfinding): Navigation Mesh and Pathfinding Modifier visualizations; path costs; Path.Blocked handling; recompute when dynamic geometry blocks a forward waypoint; streaming can block/unblock routes; client path queries may fail for streamed-out targets.
- Roblox Creator Hub — [PathfindingService](https://create.roblox.com/docs/reference/engine/classes/PathfindingService): path creation, agent dimensions and modifier costs.
- Roblox Creator Hub — [Test on hardware](https://create.roblox.com/docs/performance-optimization/test-on-hardware): Studio emulation cannot fully reproduce real-device frame rate, memory pressure, thermal throttling or input latency.
- Roblox Creator Hub — [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler): frame-level diagnostics and 16.67 ms/60 FPS, 33.33 ms/30 FPS reference frame budgets.
- Roblox Creator Hub — [Accessibility guidelines](https://create.roblox.com/docs/production/publishing/accessibility): text size, transparency, reduced motion and alternatives to color/audio-only signals.

### Qualitative asymmetric map-design evidence
- Gun Interactive — [A New Take on Asymmetry](https://www.guninteractive.com/news/tcsm-new-asymmetry): developer discussion of how open spaces, hiding cover, choke points and reprieve locations shaped a 3v4 game. Use as qualitative design evidence only; do not copy its roster or dimensions.
- Game Developer — [Crafting an asymmetric multiplayer horror experience in Dead by Daylight](https://www.gamedeveloper.com/design/crafting-an-asymmetric-multiplayer-horror-experience-in-i-dead-by-daylight-i-): developer account of designing asymmetrical roles and iterative balance in a different player-count/economy model. Treat as qualitative, not quantitative Ruined Season balance data.
- Shacknews — [Embrace Chaos: The Origin of Dead by Daylight](https://www.shacknews.com/article/150907/embrace-chaos-the-origin-of-dead-by-daylight?page=7): design discussion of map touchstones, landmark identity, chase routes, vault/sightline density and authored narrative within maps. Qualitative evidence only.

### Game-repository evidence
- [PR #16 — greybox authoring](https://github.com/enginejank-arch/Afterlife/pull/16)
- [PR #21 — five-map manifests](https://github.com/enginejank-arch/Afterlife/pull/21)
- [PR #24 — loader/controller/spawn contract](https://github.com/enginejank-arch/Afterlife/pull/24)
- [PR #33 — manifest identity parity](https://github.com/enginejank-arch/Afterlife/pull/33)
- [PR #34 — manifest compiler](https://github.com/enginejank-arch/Afterlife/pull/34)
- [PR #35 — production manifest compile gate](https://github.com/enginejank-arch/Afterlife/pull/35)
- [PR #36 — Survivor state](https://github.com/enginejank-arch/Afterlife/pull/36)
- [PR #37 — CombatService](https://github.com/enginejank-arch/Afterlife/pull/37)
- [PR #40 — ThreatService/21 ability catalog](https://github.com/enginejank-arch/Afterlife/pull/40)
- [PR #50 — MatchPlace composition contract](https://github.com/enginejank-arch/Afterlife/pull/50)

**Limitations:** no Studio-generated map was inspected, no Luau tests were run, no live multiplayer or physical map traversal was performed, and no performance profile was collected. The code branch/PR descriptions and source files demonstrate draft implementation work only. Map sizes, route-time targets, safe-distance thresholds, cooldowns, objective duration and ability power remain unapproved.


## 11. Current Roblox pathfinding and hardware-testing guidance — additional verification

**Accessed:** 27 December 2026. Official Creator Hub sources were rechecked for this update.

### 11.1 Studio Navigation Mesh is a preflight visualization, not proof of player traversal

Roblox Studio can render Navigation Mesh and Pathfinding Modifier labels from the Visualization Options widget. The colored navmesh indicates areas where a character may walk or swim; arrows show areas where the engine may attempt jumps. This is useful for spotting disconnected floors, unwalkable gaps, bad slopes, missing connectors and unexpected jump links.

Pathfinding remains an agent calculation, not a universal statement that all player rigs, sizes, movement abilities and device inputs can traverse the space. Codex must set the test agent radius/height/jump capability to match the relevant actual rig and compare the navmesh with live character movement.

Official source: [Roblox Creator Hub — Pathfinding](https://create.roblox.com/docs/characters/pathfinding).

### 11.2 Dynamic routes need blocked-path recovery tests

Roblox notes that dynamic parts moving/falling and floors collapsing can block a previously computed path. `Path.Blocked` can be connected to recompute around a blocked waypoint. A blockage behind the agent should not automatically stop forward movement; only a blockage ahead should trigger a recompute.

**Ruined Season consequence:** test route availability before, during and after:
- Rookery ride/route reversal and perimeter gate state;
- Ashglass freight clearing, gate travel and any falling/shifted industrial prop;
- Forgotten Valley flood channel and structural debris state;
- Cinderline falling timber, fireline and smoke/route state;
- Hollow Forest doors, traps and any server-authored barrier or fallen-tree prop.

A graph edge cannot remain marked Open while its physical route is blocked. A dynamic prop cannot silently close both mandatory routes. If any AI movement or automated NPC/Threat movement is later introduced, route recovery and blocked-path recomputation are additional requirements; it is not a substitute for player traversal validation.

Official source: [Roblox Creator Hub — Pathfinding](https://create.roblox.com/docs/characters/pathfinding).

### 11.3 Streaming can change route availability

Roblox states that StreamingEnabled can block or unblock a client-computed path as geometry streams in and out. A tree streaming in ahead of a character, for example, may obstruct a previously calculated path. Server-side scripts see the full world; client path queries can fail if the target is not streamed in.

**Ruined Season consequence:**
- Server-owned region/route state must be authoritative.
- Client-side path preview or a local raycast must never be the source of objective reachability or hazard safety truth.
- Re-test routes after stream-out/revisit and recompute client navigation paths when streaming changes a path.
- Avoid persistent models as a workaround for all map geometry; use streaming-safe scripts and stable world IDs.

Official source: [Roblox Creator Hub — Pathfinding](https://create.roblox.com/docs/characters/pathfinding).

### 11.4 PathfindingModifier can encode traversal cost, but does not replace design measurement

Roblox PathfindingModifier labels can annotate areas and PathfindingService's CreatePath parameters can assign traversal costs. PathfindingService calculates shortest path by default; modifiers can encourage smarter route selection across materials/regions/obstacles.

**Ruined Season consequence:** if a future NPC/AI navigation system is authored, use explicit costs for hazardous/slow regions and keep those costs separate from the Survivor's authored route UI. For map design, use modifiers to inspect whether an AI agent considers a flooded corridor, fireline or industrial hazard expensive, but do not treat the AI's chosen path as proof of player-facing fairness. Human route trade-offs still require timed runs and exposure observations.

Official sources:
- [Roblox Creator Hub — PathfindingService](https://create.roblox.com/docs/reference/engine/classes/PathfindingService).
- [Roblox Creator Hub — PathfindingModifier](https://create.roblox.com/docs/reference/engine/classes/PathfindingModifier).

### 11.5 Studio device emulation is not real hardware validation

Roblox explains that Studio emulation cannot reproduce physical device memory pressure, thermal throttling, actual frame rates and input latency. It recommends real device testing, including long enough mobile sessions to expose thermal performance degradation. MicroProfiler and Developer Console are available on physical clients.

**Ruined Season consequence:**
- Retain Studio viewport/device emulation for layout and safe-area preflight.
- Before performance sign-off, run each map with peak hazard/effect state on a real low-end baseline phone/tablet and a desktop baseline.
- Capture client frame-time distribution, memory, load time, network latency and input responsiveness; include a sustained 10–15 minute mobile encounter/profile to expose thermal throttling.
- Test real touch target size, gestures, readability, device speaker output and input switching; desktop emulation alone is insufficient.

Official sources:
- [Roblox Creator Hub — Test on hardware](https://create.roblox.com/docs/performance-optimization/test-on-hardware).
- [Roblox Creator Hub — MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler).

### 11.6 Cross-reference update

The above platform details now refine the existing test protocol:
- abstract objective DAG pass;
- abstract region adjacency pass;
- Studio Navigation Mesh/pathfinding modifier preflight;
- dynamic Path.Blocked/recompute tests where AI navigation exists;
- actual Survivor/Threat physical traversal;
- stream-out/revisit traversal;
- 1v1 and 1v11 roster spawn validation;
- real device performance/input/accessibility evidence.

Pathfinding is an engineering diagnostic only. Ruined Season's route selection, hazard response and encounter fairness must remain readable to human players, and production gameplay state remains server-authoritative.

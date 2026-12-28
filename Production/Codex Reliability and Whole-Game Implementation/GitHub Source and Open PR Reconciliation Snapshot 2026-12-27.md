# AFTERLIFE GitHub Source and Open PR Reconciliation Snapshot

**Audit date:** 2026-12-27  
**Repository:** `enginejank-arch/Afterlife`  
**Inspected main SHA:** `e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708`  
**Main recursive tree:** 222 entries; no `src/client` or `src/shared` tree in main.  
**Open PR search:** 36 open pull requests returned; every returned PR was marked Draft.  
**Method:** GitHub repository tree, branch search, open PR search, selected PR metadata and bodies. This is a snapshot, not a semantic audit of every diff and not an approval.

## 1. Open PR inventory

| PR | Title | Scope / primary dependency warning |
|---:|---|---|
| #53 | fix(matchplace): require all five maps to be runtime-ready | Draft readiness gate; do not assume any-map readiness is acceptable. |
| #52 | fix(match): preserve threat disconnect retries after policy failure | Draft idempotency-ordering fix in MatchService. |
| #51 | fix(match): reconcile participant departures during match admission | Draft MatchRuntimeService admission race and retry handling. |
| #50 | docs(matchplace): define P0 composition and lifecycle contract | Draft source-grounded composition contract; prerequisite for runtime integration. |
| #46 | feat(launch): complete MatchPlace policy and recovery module gate | Large draft consolidation; claims structural presence of required modules, not proof of runtime correctness. |
| #40 | feat(threat): add five-map ability catalog and orchestration | Draft ThreatAbilityCatalog and ThreatService; overlaps with match runtime and map manifest work. |
| #37 | feat(combat): add server-authoritative effects and revive lifecycle | Draft CombatService; depends on SurvivorStateService and approved effect/revive policies. |
| #36 | feat(gameplay): add canonical Survivor participant state service | Draft participant state and role coverage; must reconcile disconnect/reconnect and result policy. |
| #35 | feat(matchplace): gate map loading on production manifest compilation | Draft compiler integration; depends on canonical map identity and runtime readiness. |
| #34 | feat(maps): compile design manifests into validated prototype runtime data | Draft deterministic manifest compiler; authoring compile is not production runtime readiness. |
| #33 | fix(maps): align all five manifest identity fields with runtime catalog | Draft identity parity fix; verify exact enum contract across all consumers. |
| #32 | feat(parties): persist atomic group identity through match and requeue | Draft party continuity; must be integrated with queue and match records. |
| #31 | feat(returns): add deterministic allowlisted lobby destination policy | Draft return destination policy; depends on real PlaceIds/config. |
| #30 | feat(results): add immutable result candidate builder and validator | Draft result builder/validator; not itself the full result lifecycle. |
| #29 | fix(profile): preserve unresolved lease and mutation shutdown work | Draft persistence/shutdown fix; inspect before any economy schema or mutation work. |
| #28 | refactor(bootstrap): centralize BindToClose ownership in both places | Draft single shutdown owner; coordinate with #27/#29 and both bootstraps. |
| #27 | feat(matchplace): add single-owner bounded shutdown coordinator | Draft shutdown coordinator; must not create multiple BindToClose owners. |
| #26 | feat(matchplace): port durable results rewards and player return services | Large draft port; overlaps result/reward/return and repository ownership. |
| #25 | feat(matchplace): port gameplay transaction service foundations | Draft Inventory/Resource/Crafting/Shelter/TrustedInteractionAdapter; requires catalogs and adapters. |
| #24 | fix(matchplace): enforce canonical five-map controller and spawn contracts | Draft map runtime catalog/MapLoader parity. |
| #23 | fix(shop): require safe placement for generated Junction storefront | Draft storefront anchor/placement safety; don't assume Studio world anchor exists. |
| #22 | fix(lobby): sync finalized map vote into lobby selection state | Draft lobby/client snapshot synchronization. |
| #21 | feat(maps): align and author all five V1 map manifests | Large draft manifest and Studio visual prototype tranche; do not confuse prototypes with final map assets. |
| #20 | fix(maps): align lobby catalog with five-map runtime contract | Draft lobby catalog parity; stacks on #13/#14 per description. |
| #19 | feat(results): wire durable results, rewards, and gated player returns | Draft result lifecycle integration; policy and repository dependencies must be verified. |
| #18 | feat(results): add immutable result and per-player obligation repository | Draft durable result/reward/return ledger aggregate. |
| #17 | fix(matchplace): fail closed on incomplete runtime readiness | Draft readiness gate; dependency on matchmaking/MatchPlace runtime branches. |
| #16 | [Draft] Add five-map greybox authoring workflow | Draft tooling; description says stacked on matchmaking/shop branch #10, not main. |
| #14 | [Draft] Integrate five-map match runtime and threat effects | Large draft runtime and greybox integration; inspect all overlapping map/Threat PRs before adoption. |
| #13 | feat(lobby): implement production client composition and shop bridge | Draft client lobby composition and shop bridge; source main has no client tree. |
| #12 | docs(lobby): define production client state and navigation architecture | Draft client architecture prerequisite. |
| #10 | feat(matchmaking): OD-065 durable queue foundation (latest shop-compatible) | Large draft matchmaking/queue foundation; description says based on shop branch. |
| #7 | Integrate Junction Outfitter, local previews and Codex-ready shop foundation | Draft shop/physical greybox/purchase integrity; inspect SKU contract before merging. |
| #6 | WIP: Establish five-map V1 runtime registry | Draft map registry; verify identity parity against #20/#24/#33 and manifests. |
| #5 | Implement first Ruined Season Junction shop increment | Draft 18-item shop and purchase integrity foundation; reconcile against current 114-SKU owner upload and repeatable-copy economy. |
| #1 | Add first AFTERLIFE client lobby UI slice | Draft first client UI; likely superseded/overlapped by #12/#13; compare before adoption. |

## 2. Main branch observed baseline

Server source paths present:
- `src/server/Services/EscapeCoordinator.lua`
- `LobbyPolicy.lua`, `LobbyService.lua`, `MapVoteService.lua`
- `MatchBackend.lua`, `MatchCoordinator.lua`, `MatchArrivalService.lua`, `MatchRuntimeService.lua`, `MatchService.lua`
- `MapLoader.lua`, `ObjectiveService.lua`
- `PlayerDataService.lua`, `PlayerProfileSessionService.lua`
- `RoleHistoryStore.lua`, `RoleService.lua`
- `RewardService.lua`, `MonetizationService.lua`, empty `MonetizationCatalog.lua`
- `WaitingRoomServer.lua`, `MultiplayerConfig.lua`
- WaitingRoom and MatchPlace bootstraps.

Other paths:
- `prototypes/client/ui` has prototype UI components/router/screens.
- `prototypes/audio` has audio prototypes and policies.
- `prototypes/catalog.json` and prototype README.
- Two test files in `tests/`: ReturnArrivalService and ReturnToHubCoordinator.
- Design docs under `Design/Client`, `Design/Maps`, `Design/Operations`.

Main README states: not production-ready V1; full MatchPlace runtime is not integrated; actual map assets absent; Warden/Disaster Controller abilities, inventory/resources/crafting/shelters, objective interaction adapters and progression/level rules remain incomplete. It also notes zero PlaceId sentinels and unapproved policies. Verify current source rather than treating this snapshot as permanent.

## 3. Integration hazard clusters

1. **Map identity and readiness:** #6/#20/#21/#24/#33/#34/#35/#53 overlap. Canonical five-map IDs and controller modes must be identical across every registry, manifest compiler, MapLoader, MatchService and lobby catalog. Release gate requires all five maps.
2. **MatchPlace composition:** #14/#17/#25/#26/#27/#28/#29/#30/#31/#46/#50/#51 overlap. Choose one composition contract and one implementation lineage. Startup, reverse cleanup, shutdown, result/reward/return and profile lifecycle must be integrated together.
3. **Combat/Threat/survivor state:** #36/#37/#40/#46/#52 overlap. Survivor state, effect catalogs, Threat abilities, disconnect policy and match outcomes must have one authoritative owner.
4. **Lobby/client/shop:** #1/#5/#7/#12/#13/#22/#23 overlap. Inspect existing Studio UI and source tree before adding duplicate screen trees, physical shop areas or remotes.
5. **Queue/party/transfer:** #10/#15/#16/#32 overlap. Party atomicity, queue lease, durable match records and transfer recovery must be composed.
6. **Results/rewards/returns:** #18/#19/#26/#30/#31/#46 overlap. One immutable result, one per-player reward ledger and one return ledger; no parallel reward writers.

## 4. Mandatory Codex branch procedure

For each PR:
1. Fetch metadata and head/base SHA.
2. Fetch complete changed filenames and patch.
3. Inspect PR body, review threads, comments, checks and parent/stack dependencies.
4. Compare the branch to main and to its declared parent.
5. Run static/type/test checks only in an isolated branch/worktree.
6. Identify overlapping paths with every other candidate PR.
7. Mark: Canonical Candidate / Required Dependency / Superseded / Conflicting / Not Ready.
8. Obtain owner approval before merging draft work.
9. Merge/stack in topological dependency order, not numerical PR order.
10. After integration, rerun the entire affected contract and inspect the resulting DataModel/Studio instances.

Do not infer that a PR is safe because GitHub says mergeable. Mergeable only describes Git merge conflict status; it does not prove architectural compatibility, runtime readiness or owner approval.

## 5. Explicit limits of this snapshot

- The PR metadata/body inventory was reviewed; not every PR's full diff and every review thread has been audited here.
- No Roblox Studio MCP session was connected.
- No Studio DataModel was inspected.
- No tests or live server were run.
- No branch was merged.
- No source code in `enginejank-arch/Afterlife` was modified by this snapshot.
- No live catalog, PlaceId, map asset or product configuration was changed.

## 6. Related authority

- [[Production/Codex Reliability and Whole-Game Implementation/Codex Repository-Wide Misinterpretation Audit and Execution Standard]]
- [[Production/Codex Reliability and Whole-Game Implementation/Codex Start Prompt — AFTERLIFE Whole-Game Source Reconciliation and Implementation]]
- [[Production/Codex Reliability and Whole-Game Implementation/Implementation Blueprint - Copy Economy Trading and UI]]

## 7. Asset and client-presentation source baseline — 27 December 2026

A fresh read-only inspection of the actual private game repository main branch confirmed:
- Repository: enginejank-arch/Afterlife
- Main HEAD inspected: e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708
- Recursive Git tree entries returned: 222
- No `assets/` production asset library or imported mesh/texture/audio/animation file catalog appears in this inspected tree.
- `Design/Client/AssetRequirements.md` is explicitly a design draft; it lists desired image/audio/animation UI assets and says no assets/source were created.
- `prototypes/audio/README.md` states audio policies, cue catalogs, soundscape manifests, scheduling and directors remain prototypes and are not mapped into Roblox runtime services. The prototype source has placeholders and requires review.
- `prototypes/client/animation/README.md` says the folder is reserved for presentation-side animation controllers/state adapters; it is not evidence of a production client animation controller.
- `Research/36 - AFTERLIFE Animation Audio and Visual Effects Production Bible.md` remains an asset specification; no animation IDs, sound IDs or VFX assets are approved.
- The main project mapping still does not establish a production client source tree or a Studio-authored/imported asset library.

This is a Git repository tree observation only. It does not inspect any unpublished Studio DataModel, Creator Hub inventory, private uploaded assets or other branches. Codex must not turn this into the stronger claim that no such asset exists anywhere. Before asset work, refresh main/branch refs, enumerate Studio instances and inspect the actual target place's DataModel/Asset Manager.

Current vault authority and required production sequence:
1. Candidate/design key and source files.
2. Rights/provenance and owner/group verification.
3. Import/upload and moderation.
4. Permission closure for exact target UniverseId(s).
5. Studio runtime load and Output evidence.
6. Visual/collision/LOD/rig/audio QA.
7. Owner approval, integration, verification and release — separate states.

See [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19, [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]], [[Art/Ruined Season 3D Model Asset Catalog and Build Specifications]] and [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]].

## 8. Rojo mappings and source-of-truth delivery recommendation — 27 December 2026

Fresh direct inspection of the current game main files:
- enginejank-arch/Afterlife main SHA: e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708.
- default.project.json blob SHA: a16712a860af11e6c1ce07522fde215b3c22935b. It maps src/server into ServerScriptService.Afterlife.
- match.project.json blob SHA: 7cd88310c7c29165c2269447cad3e75013c8bb50. It maps src/server/Services into ServerScriptService.AfterlifeServices and src/match/MatchPlaceBootstrap.server.lua into ServerScriptService.MatchPlaceBootstrap.
- Neither mapping includes client UI, client animation/audio presentation, map Workspace, Terrain or actual 3D asset libraries.
- README states the project is an initial server-side foundation, not production-ready V1; map assets are not yet present in this inspected repository snapshot.

### Recommended starting ownership model — proposal, not owner approval

Use a partially managed file workflow unless the owner explicitly chooses full Git-managed place/asset delivery:
- GitHub Afterlife repository owns Luau, Rojo project mappings, build/toolchain config and source contracts.
- GitHub-backed Afterlife vault owns design/architecture/Codex specifications and production ledgers.
- Roblox Studio place/Team Create owns authored map geometry, terrain, authored UI and Studio-native package instances while they remain Studio-managed.
- Roblox asset records own uploaded mesh/image/audio/animation/model binaries and actual numeric IDs; Git/vault stores their registry metadata and version/permission links.
- Packages are used for intentional reusable authored groups across places; package version/PackageLink/AutoUpdate must be tracked.
- Version History tracks saved/published place versions independently of Git commits.

Roblox's workflow comparison describes partially managed as a good fit for multi-programmer, multi-place teams and notes fully managed Rojo adds significant complexity for most teams. This is an informed starting recommendation based on the actual current project structure, not a confirmed owner decision.

### Migration and synchronization boundary

- Do not broaden default.project.json or match.project.json to map all of Workspace, Terrain, UI and asset binaries by guess.
- Inspect live Studio DataModels and identify one canonical authoring owner for each domain before adding a Rojo path.
- Pin Rojo and companion CLI versions. Add exact verified PlaceIds to servePlaceIds once published place IDs are known; this is a guard against syncing to the wrong target.
- Rojo Syncback is a one-time snapshot import, not continuous two-way sync. It can rewrite/delete files and stale snapshots can overwrite newer source. Use a clean disposable branch, narrow mapped subtree, dry-run/list, full review, rebuilt place and second round-trip check.
- Keep Terrain and unsupported binary data outside Syncback scope unless the pinned tool's current coverage explicitly verifies round-trip support.
- Review binary RBXM content in Studio; do not treat a clean Git diff as a meaningful review of every model instance.
- Record Git SHA + Studio Version History version + MapId/MapVersion + asset/package versions for every release candidate.

Detailed workflow and MCP behavior: [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] and [[Production/Codex Reliability and Whole-Game Implementation/Studio MCP Session Preflight, Asset Import and Release Checklist]].

This is a static repository mapping observation and a recommended workflow. No live Studio DataModel was opened, no PlaceId/UniverseId was verified, no Rojo syncback was run, and no project mapping was changed.

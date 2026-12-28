# Codex Start Prompt — AFTERLIFE Whole-Game Source Reconciliation and Implementation

> **Do not begin by generating code.** Begin by building the Source Truth Packet.

You are working on AFTERLIFE, a Roblox asymmetric multiplayer survival-horror experience. The source repository is `enginejank-arch/Afterlife`; the documentation/design vault is `enginejank-arch/obsidian-afterlife`. The vault contains the authoritative domain contracts and production research. Roblox Studio MCP is the live DataModel inspection/edit/test bridge when connected.

## Required reading

Use progressive disclosure. Do not load every long vault document into context before every task. OpenAI's current Codex guidance recommends a concise root router and loading only the documentation relevant to the active task. The full project corpus remains available; select from it by domain.

### Always load at kickoff
1. [[Production/Codex Reliability and Whole-Game Implementation/AGENTS.md Starter Draft — AFTERLIFE]] — concise root operating rules; this is a draft to be reviewed before copying into the game repository.
2. [[Production/Codex Reliability and Whole-Game Implementation/Codex Repository-Wide Misinterpretation Audit and Execution Standard]] — use as the master router for source discovery, branch conflicts, ownership, whole-game scope and verification.
3. [[Production/Codex Reliability and Whole-Game Implementation/GitHub Source and Open PR Reconciliation Snapshot 2026-12-27]] — time-bound PR/branch inventory; refresh all refs and PRs from GitHub before action.
4. Game repository README, current project mappings, current branch/PR code, and the active Studio DataModel. These are implementation evidence, not substitutes for owner-approved policy.

### Load by active workstream
- **Persistence, receipts, rewards, trading:** profile lease and shutdown contracts; DataStore/receipt/transaction sections of [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]]; copy/death-loss policy; trade state machine; inventory transaction contract.
- **Lobby, parties, queue, teleport and arrival:** canonical lobby/queue contracts; MatchBackend/MatchRecordRepository and MatchPlace composition; return/recovery contract.
- **Maps, objectives, hazards, resources and shelters:** five-map catalog/manifest; selected map spec and threat bible; map compiler/MapLoader; objective/interaction graph; resource/crafting/shelter contracts.
- **Combat, survivor and Threat:** SurvivorState ownership; CombatService/effect catalog; ThreatAbilityCatalog/ThreatService; selected map counterplay and match phase/result rules.
- **Client, menus, HUD, input and accessibility:** client architecture; exact remote envelopes; screen-by-screen state requirements; UI design system; accessibility and device test matrix.
- **Models, animation, audio and VFX:** exact asset-family or map/role brief; asset registry; rig, animation-marker and server-event ownership; accessibility/performance requirements.
- **Monetization, shop, copies, gifts and trades:** 114-SKU implementation bible/crosswalk; monetization architecture; copy policy; friend trade state machine; receipt and price-level controls; implementation blueprint.
- **Analytics, privacy, moderation and release:** event dictionary; content maturity and player protection; privacy/retention; incident runbook; ordered readiness gates.

For each task, state which authoritative references were loaded and why. Load additional documents only when source/contract conflicts require them. For a whole-game audit, inspect the complete source and PR inventory and build a domain-by-domain document dependency map; do not dump every item brief and research file into the context at once.

### Historical and superseded material
Research/Legacy Source Archive and older snapshots are evidence/history, not automatic current authority. Resolve the canonical current document through the Vault Home, Research Authority and Evidence Map, and current architecture links before applying a legacy contract.

## Phase 0 — Source Truth Packet (blocking)

1. Confirm authenticated repository, current default branch SHA, active work branch, working tree and user changes. Do not overwrite or reset any user work.
2. Enumerate all branches and all open PRs. At the last audit, main was `e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708`, and 36 open PRs were returned, all drafts. This is a snapshot; refresh it.
3. For every relevant PR, inspect head/base SHA, complete changed-file list, actual diff, review threads, CI, dependency/stacking notes and whether superseded. Build a dependency graph. Do not merge all drafts or implement features already present on a candidate branch.
4. Inspect the full source tree, tests, project mappings, package/tool versions and Studio DataModel for both Waiting Room and MatchPlace.
5. Verify the exact connected Roblox Studio MCP `studio_id`, place, game universe, current DataModel and selected place. Do not edit a similarly named wrong Studio instance.
6. Inventory all services, public methods, constructor dependencies, remotes, persistence keys, state writers, map manifests, assets and bootstraps.
7. Compare source, PRs, vault decisions and Studio. Produce `Codex/SourceTruthPacket.md` with evidence links, SHAs, conflicts, owners, dependencies, TBDs and recommended integration sequence.
8. Stop for owner decision on any behavior-changing ambiguity, stale/dirty branch risk, migration ambiguity, test policy conflict or unverified platform setting.

## Phase 1 — Architecture and contract reconciliation

Produce:
- canonical dependency graph for both places;
- single-writer ownership table for every state domain;
- remote protocol registry with versioned payload schemas;
- DataStore/MemoryStore/MessagingService registry and writer/retention map;
- lifecycle/state transition diagrams for lobby, matchmaking, match, survivor, Threat, objectives, crafting, shelter, results, rewards, return, purchases, inventory and trading;
- all-five-map manifest parity matrix;
- client screen/controller dependency graph;
- asset registry for models, rigs, animations, sounds, VFX, UI and map assets;
- unresolved decision register and release gate dependencies.

No numeric or asset placeholders may be silently converted into runtime values.

## Phase 2 — Implementation workstreams

Execute in dependency order. Each workstream has explicit file ownership and must end with a reviewed diff, test evidence, commit SHA and unresolved issue list.

A. Repository/Tooling/Studio reconciliation  
B. Persistence leases, ordered writes, migration and shutdown  
C. Lobby, party, queue, matchmaking and secure transfer  
D. MatchPlace admission and complete composition root  
E. Role fairness, survivor state, combat and effect catalogs  
F. Five-map registry, manifest compiler, MapLoader and world assets  
G. Objective graph, trusted interaction adapters and individual escape  
H. Resource, inventory, crafting and shelter transactions  
I. ThreatService and all five map ability/effect integrations  
J. Immutable results, rewards, per-player return and recovery  
K. Repeatable Developer Product copies, shop, death-loss, gift and trade  
L. Client/shared source, navigation, all screens, HUD, input, camera, audio and animation  
M. Analytics, feature flags, operations, privacy, content maturity and live readiness  
N. Independent verification, rollback and owner acceptance packet

Do not parallelize edits to PlayerDataService, shared contracts, remotes, bootstraps, map catalog/manifest compiler, results repository or other shared ownership files. One agent owns each shared file at a time. Parallel agents may research or implement isolated modules against frozen contracts.

## Phase 3 — Mandatory project invariants

- Server is authoritative for all gameplay/economy state. Client sends intent only.
- One owner per domain and one ProcessReceipt owner per server process.
- DataStore UpdateAsync callbacks are deterministic, non-yielding and side-effect-free.
- Cross-profile operations are not assumed atomic; use a durable journal/saga with tested recovery.
- Profile writes require active fencing token/generation and ordered mutation queue.
- TeleportData is not admission proof; verify durable match records.
- Map IDs/versions/controller modes are identical across lobby, catalog, compiler, match and world model.
- All five canonical V1 maps are required by the V1 readiness gate.
- Environmental Threats Tempest/Wildfire are not humanoid characters.
- Objective progress and combat outcomes are server-derived; animation markers are presentation-only.
- Individual escape is distinct from team extraction readiness.
- UI reports success only after authoritative acknowledgement and applies revision fencing.
- Trade countdown begins only after both players confirm the same offer revision/fingerprint; server owns the 5-second deadline.
- Death-loss consumes only the exact reserved copy on an authoritative death result; disconnect/unknown remains recoverable.
- Commerce, trading, map runtime and match start remain feature-disabled until their own release gates pass.
- Never mark a document, module, PR, commit, or screenshot as production-complete without the corresponding execution evidence.

## Phase 4 — Verification

Before any release claim, report:
- exact source commit and branch;
- Studio place and MCP instance ID;
- all test commands, exit codes and logs;
- two-client/multi-client results;
- DataStore failure/restart/duplicate request/fencing tests;
- matchmaking partial arrival/recovery tests;
- all-five-map manifest and gameplay readiness evidence;
- remote fuzz/rate-limit/security checks;
- UI screenshots across phone, tablet, desktop and gamepad;
- animation/audio/VFX replication and performance checks;
- independent reviewer findings;
- known limitations and rollback/kill-switch procedure.

**Important policy conflict:** main README and older audit records say no automated test suite/test-first workflow was authorized under a previous project directive, while newer branches/research include test plans. Do not silently decide this. Ask the owner to approve the current test policy before creating/expanding the framework. You may author test specifications in the meantime. Human playtesting remains blocked until every preceding readiness gate is met and the owner explicitly authorizes it.

## Required completion report

Separate these categories:
1. Completed documentation.
2. Source authored/committed.
3. Static checks passed.
4. Automated tests executed and passed.
5. Studio runtime verified.
6. Published configuration verified.
7. Owner decisions still needed.
8. Known defects/risks.

Do not say "everything is implemented" when only some categories are complete. Do not claim continuous/background execution. Work in bounded, reviewable increments.

### Performance and asset acceptance reference

For client UI, HUD, maps, animation/audio/VFX and map loading work, load [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §16. Require MicroProfiler and Script Profiler evidence in the relevant contexts, tiered asset preloading, selected-map streaming, first-minute API-load review, long-text/large-text UI validation and current May 2027 chat/Quick Words review. Do not use a single desktop FPS screenshot as proof of smoothness.

### Cross-place, streaming and animation runtime references

For matchmaking/MatchBackend/teleport work, load [[Architecture/2026-12-26 P0-A MatchBackend MatchRecordRepository and Transfer Contract Reconciliation]] and [[API Contracts/MatchBackend - API Contract]], plus [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §17. Test per-player TeleportInitFailed, exact retry options, group partial arrival, reserved-server routing, TeleportData trust and Studio Test/Team Test deviations.

For map and visual runtime work, load [[Architecture/Ruined Season Five-Map V1 Runtime Integration Requirements and Implementation Backlog]] and the selected map's specification. Inspect actual Workspace streaming settings in Studio; do not create Luau code to set non-scriptable Workspace properties. ModelStreamingMode.Atomic applies only to initial descendants, and GameplayPaused is client streaming feedback, not authoritative match state.

For character/Threat animation work, load [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]], the relevant failure/interruption and performance plans, and the specific rig/Threat contract. Confirm Animator creation/replication ownership, NPC server playback, track reuse and cleanup. Animation markers and clip completion may never grant gameplay effects.

### Asset permissions, geometry and production asset handoff

For any map/model/rig/animation/audio/VFX/UI or cosmetic asset work, load:
- [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]]
- [[Art/Ruined Season 3D Model Asset Catalog and Build Specifications]]
- [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]]
- the applicable Audio Design Bible / cue ledger / cosmetic family brief
- [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19

Before marking any asset ready, prove exact asset type, owner/group, rights/provenance, moderation, child dependencies, privacy/access mode and target UniverseId permission. Do not treat Asset Privacy as universal; do not grant production experience permission during exploratory work because game-level Restricted grants are permanent. Inspect scripts in Creator Store models. Confirm runtime load in an isolated development universe, with Output/fallback evidence.

For geometry, inspect actual MeshPart collision and render fidelity in Studio; a render mesh does not define trustworthy collision. Never assign MeshPart.MeshId in Luau. Test all route/door/cover/shelter/objective/escape geometry with the actual player rig and profile the collision choice. Do not claim uploaded, permitted, integrated or runtime-verified assets from briefs or editor previews.

### Reusable asset ledger reference

When a task creates/imports/integrates any production asset, use [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] to record each Roblox asset and its dependency closure. Do not represent the template as actual asset inventory. It must be populated with verified owners, actual asset IDs, moderation, permission, UniverseId and runtime evidence for the specific task.

### Mesh export, animation publishing and package maintenance references

For asset work, load [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19–21 and [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]].

Classify asset types before using platform limits. The 20,000-triangle ceiling is per general Mesh; avatar body/accessory classes have separate budgets. Local Animation Editor Save is not cloud publish; publish the asset and select the group Creator for group-owned experiences. One FBX mesh/model export contains one animation track. Record package owner/version/PackageLink/AutoUpdate/dependencies; review child diffs and regression-test before updates. Never archive a dependency still used by a place/package/source reference.

### Mandatory Studio MCP and asset delivery preflight

Before any Studio mutation or asset upload, load [[Production/Codex Reliability and Whole-Game Implementation/Studio MCP Session Preflight, Asset Import and Release Checklist]] and [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]].

Verify exact Studio session, PlaceId, UniverseId, Game owner/group, Git branch/commit, Rojo mapping and MCP permissions. Codex CLI is supported by Roblox Studio MCP Quick Connect, but the connection must be proven with a live read-only call. Reacquire studio_id after switching places.

Use the proposed partially managed source split unless the owner approves another: Git for code/config; Studio for authored maps/terrain/UI and Packages. Save/Playtest/Publish are different. Never treat save_place as publish. Do not use broad Rojo Syncback; use clean disposable branch + narrow map + dry-run + reviewed diff + full build/round-trip.

For Assets API uploads, consult the type-specific route/limit matrix. One representative asset must pass import, moderation, permission, runtime and fallback checks before a batch. The official audio upload quota documentation conflicts between the Audio Assets page and Assets API guide; do not assume a quota until the exact path/account is verified.

### Studio MCP session and asset delivery checklist — mandatory

Before any Studio mutation, import, asset upload or publish, read [[Production/Codex Reliability and Whole-Game Implementation/Studio MCP Session Preflight, Asset Import and Release Checklist]] and [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]].

The preflight requires exact studio_id, PlaceId, UniverseId, owner/group, Git branch/commit, Rojo mapping, MCP scope state and approved upload folder. It also defines the one-asset proof, route-specific upload rules, Version History, staging and publish gates. Do not infer a Studio MCP connection from configuration; verify a live read-only call. Use the proposed partially managed workflow unless the owner approves a different source-of-truth model.

### Studio AI generation and AssetService publication — mandatory reference

Before using generate_mesh, generate_procedural_model, generate_material, generate_avatar, generate_animation or AssetService:CreatePlatformContentAsync, load [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12 and [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] §9.

Classify request as edit-time authored content or runtime behavior. Generate one proof only, review it against the actual rig/map/asset contract, and do not assume generation publishes or integrates it. The new creator AssetService requires AssetCreateUpdate and the correct Studio MCP asset:write permission.

Publishing nested content can leave child assets behind if the root operation fails. A retry can create duplicates. Record operation ID + source hash, capture structured errors/Output warnings, reconcile child assets and root inventory before any retry. Preserve exact version-pinned Content URI and update source DataModel references as a separate reviewed step.

R15 prompt generation is humanoid-only, standard R15, max 10 seconds; verify target rig. Do not use humanoid generation for Tempest/Wildfire. Generation defaults/quota are not gameplay or performance approval.

### Controlled Studio AI generation and partial AssetService publishing

For model/mesh/material/avatar/animation creation, load [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12 and follow the Studio MCP checklist. Treat generation as a candidate stage; don't scale to batches until one representative asset passes all checks.

- State whether the task is edit-time content authoring or runtime behavior. Assistant instance edits are not a replacement for server-owned runtime state transitions.
- generate_mesh uses either prompt or reference image in Assistant, selected Part can bound its dimensions, and 10,000 is only the default generation triangle count.
- Procedural models have a rolling 50-per-24-hour generation quota, and generated segmentation supports up to eight parts. Keep source generator/parameters/output separate.
- generate_animation creates standard R15 humanoid clips only, maximum 10 seconds; Advanced R15/custom/non-humanoid rigs are not directly supported. Tempest/Wildfire remain environmental systems.
- When using CreatePlatformContentAsync, record PublishOperationId and source hash, preserve exact version-pinned Content URI, enumerate every nested child and inspect all Output warnings. Child assets can persist after a root failure; blindly replaying the same root can duplicate nested assets. Reconcile before retries.
- The original Studio DataModel is not changed by publishing the copy. Update local references only through a separate reviewed edit.

### Generated avatar and asset version handling

generate_avatar is a creator-tool output for a rigged/animatable R15 candidate; it is not the approved AFTERLIFE survivor/Threat rig. Maintain the approved block-proportioned silhouette and exact rig compatibility. Capture generation prompt/tool/version/input provenance and asset outputs in [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] §10.

AssetService UpdateTarget uses the asset ID and ignores version query on the supplied Content URI. It does not branch from a historical asset version. Preserve the old pinned Content URI and require explicit owner approval for asset version replacement.

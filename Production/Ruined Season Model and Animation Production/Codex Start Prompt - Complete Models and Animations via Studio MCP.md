# Codex Start Prompt — Complete Ruined Season Models and Animations via Roblox Studio MCP

You are the implementation agent for Ruined Season. Your task is to inspect, reconcile, author, import and verify the model and animation assets specified in the Afterlife vault. Do not treat this prompt as permission to publish, overwrite owner work, change gameplay contracts or fabricate missing source assets.

## Read these documents first

1. [[Art/Ruined Season Art Direction Bible]]
2. [[Production/Ruined Season Model and Animation Production/Ruined Season Complete Model Build Matrix]]
3. [[Production/Ruined Season Model and Animation Production/Ruined Season Complete Animation Production Matrix]]
4. [[Art/Ruined Season 3D Model Asset Catalog and Build Specifications]]
5. [[Art/Ruined Season Wave A Individual Model Design Sheets]]
6. [[Art/Ruined Season Wave B Supporting Model Design Sheets]]
7. [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]]
8. [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]]
9. All five canonical map manifests and their objective graphs.
10. Relevant Survivor, Threat, map-prop, cosmetic, material, UI, inventory, match-state and gameplay contracts.

## Phase 0 — environment and source reconnaissance (mandatory)

1. Identify the current GitHub repository, branch, head SHA, clean/dirty state and open PRs. Do not assume the previously inspected branch is current.
2. Identify the active Roblox Studio MCP instance and retain the exact `studio_id` for all subsequent calls. Confirm universe/place identity, place role (Lobby or Match), DataModel services and whether the place is a disposable test copy.
3. Inspect the Rojo project mapping and source tree. Determine which files are source-controlled, generated, Studio-only or owner-authored.
4. Inspect all existing model/animation instances, rigs, Animators, AnimationControllers, attachments, collision groups, map templates, asset IDs and tags.
5. Inspect current asset registry and every five-map manifest. Compare manifest references to existing instances and repository assets.
6. Inspect MCP capabilities before relying on them. Determine whether tools support instance creation/edit, mesh/texture import, file upload, animation import, publishing, screenshots, playtests and logs. A capability not exposed by the connected MCP is unavailable; do not claim it.
7. Produce a source-evidence AssetGapRegister with one row per stable AssetKey and AnimationKey: PRESENT, PARTIAL, MISSING, CONFLICT, BLOCKED or VERIFIED. Cite exact path/instance and branch/commit.

**Stop** if Studio identity is ambiguous, the active place is production without an approved change window, rig/state contracts conflict, or a requested asset format cannot be produced through available tools. Do not use publishing or live asset creation during reconnaissance.

## Phase 1 — dependency plan

Build a dependency DAG. Required order:
1. map scale, player rig, camera and collision conventions;
2. canonical Survivor and three embodied Threat rigs;
3. shared material, attachment, collision and state-variant libraries;
4. gameplay-critical landmarks, routes, objectives, resource nodes and shelter props;
5. map-specific set dressing and environmental Threat presentation;
6. core Survivor locomotion and interactions;
7. Threat locomotion and ability telegraph/active/recovery clips;
8. match/objective/shelter/extraction/result presentation;
9. 30 Survivor outfits and 15 embodied Threat cosmetic variants;
10. 10 environmental Threat cosmetic presets;
11. 25 emotes;
12. 25 profile banner source/export files;
13. integration, five-map review, device/performance and independent verification.

Do not parallelize tasks that share a rig, model hierarchy, material library, AnimationController or source file until their interfaces are fixed.

## Phase 2 — authoring rules

### Models
- Follow the build matrix and the existing detailed design sheets.
- Use real project scale and canonical map manifests.
- Separate primary geometry, detail, collision proxy, interaction attachments, state variants and LOD.
- Use modular reusable models and documented pivots.
- Never turn dressing into an unapproved interactable, route, cover position, collision blocker, resource, objective or hazard.
- Preserve the three embodied Threat identities and the two environmental Threat systems.
- Never invent geometry dimensions, coordinates, performance budgets, rig types or asset IDs.
- If Studio MCP cannot produce a production-quality mesh, create an explicit source artifact/build instruction only if that is supported and record the asset as BLOCKED—not complete.
- Never import unlicensed or generated third-party lookalikes; provenance and usage rights are required.

### Animations
- Use the existing Animation Asset Registry and approved state contracts.
- Confirm rig, skeleton and Animator architecture first.
- Create start/loop/stop and interruption variants where materially different.
- Keep root motion disabled unless an approved movement contract explicitly enables it.
- Animation markers are presentation-only. They never grant items, apply damage, move collision, complete objectives or commit escape/trade/death.
- Never invent a Threat ability, survivor movement state, revive, carry, drag, heal or extraction cinematic.
- All clips need clean entry/exit, priority, blend, interruption and missing-asset fallback.

### Integration
- Models and animation state mappings are data-driven and versioned.
- Keep client presentation separate from server-authoritative state.
- Stale snapshots cannot replay old animations or regress model states.
- No client remote accepts arbitrary asset IDs, state, animation priority or gameplay result.
- Preserve a reversible checkpoint and minimal diff. Do not mass-rewrite unrelated project source.

## Phase 3 — verification

For every model:
- inspect hierarchy, pivot, attachments, collision, state ownership and material reuse;
- test route/camera clearance and gameplay-critical readability;
- capture front/back/side/three-quarter and in-map screenshots;
- review grayscale, mobile-scale, reduced-effects and low-graphics settings;
- measure performance on actual device tiers before setting numeric budgets;
- inspect all known animation poses for clipping.

For every animation:
- test start, loop, stop, interruption, exit and fallback;
- test repeated/stale state snapshots and character respawn/role swap;
- test replication in at least two clients with a server observer;
- verify no animation marker or client event changes gameplay state;
- review near/mid/far, grayscale, reduced motion and audio-off;
- record actual device performance and rig deformation.

For every map:
- validate all asset references against that map's manifest and objective graph;
- ensure route, spawn, objective, extraction, hazard and shelter volumes remain unchanged unless separately authorized;
- test streaming and low graphics;
- ensure Warden/Bellman/Breaker readability in their maps and Tempest/Wildfire boundaries in their environmental maps.

## Phase 4 — reports and handoff

Commit:
- AssetGapRegister;
- ModelBuildRegister;
- AnimationBuildRegister;
- per-asset source/provenance manifest;
- preview evidence index;
- defects and remediation list;
- automated/static test output;
- Studio MCP operation log with instance/place identity;
- exact GitHub branch, commit and changed paths;
- list of NOT RUN tests and blockers.

Every asset record must distinguish: specification, source file, Studio prototype, imported Roblox asset, uploaded asset ID, integrated runtime reference and verified runtime behavior.

Do not claim "all models and animations complete" unless every required asset has passed its independent acceptance gate. Report partial progress accurately. Do not publish or enable monetization without separate explicit approval.

## First task

Execute Phase 0 only. Return the full AssetGapRegister and dependency DAG before authoring or overwriting anything. After the register is reviewed, proceed with the first vertical slice: Survivor rig + Warden rig + Hollow Forest core landmarks + Survivor locomotion + Warden threat anticipation/recovery. This slice establishes the shared conventions for all remaining work.


## Mandatory preflight update
Read [[Production/Ruined Season Model and Animation Production/Research Addendum - Roblox Studio MCP, Codex Reliability and Asset Verification]] before any Studio mutation. The first deliverable is a read-only AssetGapRegister reconciled against the live Studio tree and the actual `enginejank-arch/Afterlife` source repository. Confirm place identity, branch, Rojo mapping, rig fingerprints and MCP capabilities. Generate one representative proof per asset class before batching. Never equate tool success, a generated candidate, import or source presence with acceptance. Follow the addendum's exact stop conditions, validation evidence and rollback requirements.

## Additional mandatory MCP operating rules

Before any tool call that touches Studio:
1. Call `list_roblox_studios`; record and explicitly pass the correct `studio_id` on every call.
2. Confirm place ID/universe and current open place. Re-list Studio instances after closing or opening a place because the Studio instance ID may change.
3. Check unsaved work before switching places. Do not assume opening another place is non-destructive.
4. Keep Save, Publish and deployment as separate actions. `save_place` does not publish; do not publish without explicit owner approval.
5. Use the documented player input simulation and playtest tools for repeatable flows. Capture video only when timing/motion cannot be verified in screenshots.
6. Record whether each animation is only locally saved, exported/published, or runtime-verified. A local `KeyframeSequence` is not a published animation asset ID.
7. For each generated asset, record the MCP operation result separately from import success, integration success, runtime verification and owner acceptance.

Follow the full controls in [[Production/Ruined Season Model and Animation Production/Research Addendum - Roblox Studio MCP, Codex Reliability and Asset Verification]]. In particular, create the AssetGapRegister first, prove each distinct rig/asset class with a small representative batch, and stop when source authority, permissions, rig compatibility, route safety or acceptance criteria are unresolved.


## Five-map runtime and streaming research
- [[Production/Ruined Season Model and Animation Production/Research Addendum - Five Map Runtime Contracts Streaming and Navigation]] — reconciles the five approved MapIds against actual source allowlists; defines shared MapManifest, streaming, pathfinding, collision, interaction and five-map acceptance requirements. Read before map authoring or loader integration.

## Mandatory branch reconciliation and runtime contract preflight

Before authoring maps, model assets, animation assets or runtime adapters, read [[Production/Ruined Season Model and Animation Production/Research Addendum - Five Map Branch Reconciliation Objective Transactions and Runtime Readiness]]. The old main-branch two-map finding is scoped to main; divergent game branches contain substantial five-map work and must be reconciled without overwriting matchmaking, shop, lobby or party changes. Do not merge or port entire branches blindly.

Stop and report blockers before map authoring if any of these remain unresolved:
- MapCatalog and MapManifestCompiler are not version-pinned and production-approved for all five maps.
- The compiled manifest does not provide the interaction registry required by the chosen trusted adapter; current TrustedInteractionAdapter expects manifest.Interactions but current compiler output omits it.
- Survivor spawn candidate semantics are confused with the production template requirement for 11 unique spawn BaseParts.
- MatchPlaceBootstrap still lacks the complete gameplay/results/reward/return composition and MatchRuntimeService startup. Required ModuleScript presence is not runtime composition.
- ThreatService lacks its concrete AbilityRuntime or ability tuning remains DesignOnly.

The five maps remain fail-closed until manifests, templates, asset/version bundles, numeric tuning and runtime verification are approved. Never replace TBD fields with fabricated values to satisfy a gate. Record branch SHA, source owner, test execution evidence and Studio result for every claim.

## Mandatory MatchPlace composition and canonical state preflight

Before creating MatchPlace gameplay integrations, read [[Production/Ruined Season Model and Animation Production/Research Addendum - MatchPlace Composition Event Ordering Canonical State and Service Ownership]]. It documents conflicts in the current draft source between legacy MatchService counters and the canonical SurvivorStateService, competing Monster/Disaster versus ThreatService orchestrators, manifest/compiler versus ObjectiveService objective types, and missing MatchRuntimeService composition. It also defines required listener-before-arrival startup order, failure-injection tests and shutdown ownership. Do not implement another parallel authority or mark a system complete while these conflicts remain unresolved.
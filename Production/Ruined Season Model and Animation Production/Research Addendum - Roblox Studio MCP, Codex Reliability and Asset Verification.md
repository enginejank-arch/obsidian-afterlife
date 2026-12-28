# Research Addendum — Roblox Studio MCP, Codex Reliability and Asset Verification

**Document ID:** RS-RESEARCH-MCP-ASSET-002  
**Review date:** 2026-12-27  
**Status:** Research and implementation-control specification; no Studio session was connected, no assets were generated, no source was changed in the Roblox game repository, and no playtest was run.  
**Applies to:** Ruined Season model, animation, map, UI, gameplay presentation and Studio-MCP workstreams.  
**Primary authority:** Ruined Season owner decisions, canonical map/Threat specifications, gameplay contracts, art direction and the model/animation production matrices.

## 1. Executive findings

The Roblox Studio MCP server is not merely a script-edit bridge. Current Creator Hub documentation lists data-model exploration, script search/read/edit, Luau execution, mesh/material/procedural-model/avatar/animation generation, Creator Store search/insertion, subagents, playtesting, player input simulation, screenshots and video capture. This materially changes the Codex handoff: Codex can inspect and test a live Studio session and can request generated content, but generated output still requires deterministic acceptance checks and asset provenance.

The biggest implementation risk is not that Codex cannot write a plausible script or generate a plausible model. It is that it can produce an internally plausible artifact that does not match the live rig, map contract, source architecture, multiplayer authority boundary, performance envelope or owner-approved visual language. The production workflow must therefore be **inspect → specify → generate/author → validate → integrate → playtest → record evidence**, with explicit stop conditions.

The actual game source repository remains the implementation authority. Its current README says the source is not a complete or production-ready V1; the full MatchPlace runtime is not integrated; actual map assets are absent; and core gameplay systems remain outstanding. Its `prototypes/` tree is intentionally excluded from Rojo runtime mappings and is an intake/review library, not proof of integration. Do not treat the presence of prototypes or vault briefs as shipped features.

## 2. Verified Roblox Studio MCP capabilities and boundaries

Official Creator Hub documentation currently lists the following Studio MCP capability groups:

| Capability | Listed tools | Production use |
|---|---|---|
| Script inspection/edit | `script_read`, `multi_edit`, `script_search`, `script_grep` | Inspect exact live source and apply bounded edits. |
| Content generation | `generate_animation`, `generate_mesh`, `generate_material`, `generate_procedural_model`, `wait_job_finished`, `generate_avatar` | Produce candidate assets from a constrained brief. |
| Asset discovery/import | `search_asset`, `insert_asset`, `upload_image`, `store_image` | Find, stage and insert content with provenance checks. |
| Data-model inspection | `search_game_tree`, `inspect_instance` | Verify actual instance hierarchy, properties, attributes and descendants. |
| Luau execution | `execute_luau` | Run narrowly scoped inspection/validation code in Edit, Client or Server context. |
| Playtest and evidence | `get_studio_state`, `start_stop_play`, `get_console_output`, `screen_capture` | Verify runtime state, logs, visual results and capture motion when necessary. |
| Input simulation | Studio MCP documentation also lists player-input simulation tools | Exercise UI and gameplay flows rather than relying only on static inspection. |
| Delegation | `subagent` with explore and playtest types | Delegate bounded reconnaissance or test scenarios, not conflicting writes to the same source. |

**Important limitations and controls:**
- The MCP server is a local process connected to the user's Studio session. A tool being documented does not mean Codex is connected, authorized, or currently operating on the correct place.
- The documented `generate_animation` path generates R15 animations from text prompts or converts R6 to R15 by asset ID, with a maximum duration of 10 seconds. This is not a universal rig-conversion or animation-authoring guarantee. Inspect the real rig first; confirm target skeleton, joint/bone names, root behavior, ownership and animation permissions.
- `generate_mesh` and `generate_procedural_model` create candidates, not automatically accepted production assets. Check dimensions, topology/appearance, material assignment, collision, pivot, scale, silhouette, visual style, device cost and map fit.
- `insert_asset` can insert multiple asset classes by numeric asset ID. Never insert a result solely because its name appears relevant. Verify creator/ownership, permission, moderation state, licensing/usage constraints, content type and dependencies.
- `execute_luau` is powerful and must be scoped. Use read-only inspection first; write operations require a task-specific change plan, known target paths, backups/diffs and verification.
- `screen_capture` is the visual evidence path; use video only where timing, animation stutter, flicker or sequencing cannot be judged from still captures.
- The user's current Studio place, MCP tool availability and published asset permissions remain unverified until a live preflight is completed.

Official source: https://create.roblox.com/docs/studio/mcp

## 3. Cross-repository source reconciliation

The Roblox game source repository `enginejank-arch/Afterlife` was inspected on its `main` branch on 2026-12-27. This is a static GitHub review, not a live Studio inspection.

### Confirmed repository facts
1. The source README explicitly says the project is not a complete or production-ready V1.
2. The committed server foundation includes lobby, transfer, role-history, profile, receipt, objective and match service modules; however, README explicitly says the full MatchPlace runtime is not integrated.
3. The README states actual map assets are not yet present.
4. The README lists outstanding V1 systems including map gameplay/assets, Warden and Disaster Controller abilities, inventory/resources/crafting/shelters, MatchService bootstrap integration, objective interaction adapters, progression/level rules and approved reward/catalog policy.
5. The repository has no committed `src/client` tree in the inspected snapshot. Existing client/UI/animation material is represented by design documents and `prototypes/client/`, not a committed runtime client.
6. The prototype README explicitly says prototypes are excluded from Rojo mappings until reviewed and promoted into `src/`; they are not runtime-integrated by default.
7. `Design/Client/MatchRemoteProtocol.md` is a design draft. It defines a versioned intent/snapshot protocol and forbids client authority over role, health, damage, inventory, objective progress, resource yield, placement transform, escape, winner, reward, profile and lease state.
8. `Research/36` provides an existing animation/audio/VFX production bible; `Research/38` records code-audit risks; `Research/60` defines the client architecture and accessibility model; `Research/95` defines screen-level state and asset requirements; `Research/100` records a static audit of later vault additions. These must be read and reconciled before duplicating work.

### Consequence for Ruined Season
The model/animation production matrix is an asset authoring handoff, not a declaration that the source runtime is ready to consume those assets. Codex must create an **AssetGapRegister** that maps each asset family to:
- canonical vault specification and owner decision;
- live Studio instance path (if present);
- source-repository path or explicit absence;
- stable logical asset key;
- target rig/map/interaction contract;
- intended runtime consumer;
- dependencies and import/publish requirements;
- validation method and evidence;
- status: ExistingVerified, ExistingNeedsReview, Missing, Blocked, CandidateGenerated, IntegratedUnverified or IntegratedVerified.

No item moves to IntegratedVerified without both source/instance evidence and a successful runtime test.

## 4. Codex failure modes to actively prevent

These are practical risk patterns derived from the project architecture and official tooling/API constraints; they are not claims that every model will fail in every case.

### 4.1 Context drift and false completion
**Failure:** Codex reads a summary, assumes a design is implemented, and starts creating a second implementation or reports a written brief as a finished asset.

**Control:** Start each work packet by reading the canonical index, subject spec, current source file, related contract and relevant tests. Record exact file paths and live instance paths. Maintain a task ledger with explicit artifact state. Require a final diff and evidence table.

### 4.2 Wrong rig, root or joint assumptions
**Failure:** Animation generated for a generic R15 rig is applied to a custom or altered rig; the root moves unexpectedly; attachments or joint names mismatch; accessory geometry clips or deforms.

**Control:** Before generating any animation, inspect the actual rig hierarchy, rig type, Motor6D/Bone tree, root/AssemblyRootPart, scale, attachment names, Humanoid/Animator setup and avatar compatibility. Build a rig compatibility fixture and one representative clip. Do not bulk-generate clips until the fixture passes. Roblox's Animation Editor documentation specifically distinguishes AssemblyRootPart from PrimaryPart; setting PrimaryPart does not set the assembly root.

### 4.3 Animation used as gameplay authority
**Failure:** An animation marker, client event, hit frame or visual effect is treated as proof of damage, repair, pickup, escape, death or item consumption.

**Control:** Server-authoritative state transitions decide gameplay. Animation and markers may trigger presentation-only effects, sounds, captions or camera accents. Server validation owns action timing, range, line of sight, cooldown, costs, hit checks, objective progress and results. Client animation state follows a revisioned safe snapshot and reconciles on interruption.

### 4.4 State explosion and transition gaps
**Failure:** Individual clips look acceptable but break when sprinting is interrupted by hit reaction, a player dies during an emote, a Threat is stunned during recovery, the character respawns, or the match phase changes.

**Control:** Author an explicit state-transition table for every rig: source state, destination state, trigger owner, priority, allowed interruption, blend/fade, cleanup, fallback and replication. Test every critical edge, not just every clip. Include respawn, death, stun, network delay, low frame rate, missing asset and rig replacement.

### 4.5 Generated asset plausibility without functional correctness
**Failure:** A generated mesh looks attractive but has an unusable pivot, incorrect scale, dense collision, broken UV/materials, poor silhouette, invalid collision bounds, or obstructs a route/interactable.

**Control:** Separate render mesh from collision proxy. Require origin/pivot convention, dimensions, bounds, collision fidelity, CanCollide/CanTouch/CanQuery policy, anchoring, tags/attributes, LOD/streaming policy, material count, texture budget and map placement contract. Use Creator Hub's Importer validation and then inspect the imported instance in Studio.

### 4.6 Replication and authority errors
**Failure:** Client sends arbitrary instance references, transforms, progress values, role data or item counts; visual state is replicated every frame; large instance trees are cloned at runtime; client-owned physics is trusted for critical hits or interactions.

**Control:** Validate every remote payload server-side (type, finite numbers, range, rate, roster, role, phase, map version, distance, LOS, cooldown). Send small state deltas/revisioned snapshots. Keep local-only VFX local. Chunk large map insertion and avoid server-side per-frame visual tweens. Treat unanchored client-owned physics as untrusted; use server validation or server ownership for gameplay-critical assemblies where appropriate.

### 4.7 Parallel agent write collisions
**Failure:** Multiple agents modify the same script, map manifest, registry or Studio tree concurrently, causing lost edits or inconsistent assumptions.

**Control:** Parallelize read-only research and independent asset families. Assign a single write owner per file and per Studio target. Serialize edits to shared registries, bootstrap, remotes, map loaders and central controllers. Require integration review before merging independent work.

### 4.8 Tool success mistaken for product success
**Failure:** A generation job returns success, a script edit succeeds, or an asset imports, and Codex marks the feature complete without testing the actual game behavior.

**Control:** Separate ToolSucceeded, CandidateCreated, Imported, Integrated, Playtested and Accepted. Require logs, instance paths, asset IDs, before/after screenshots, test scenario, observed result and known issues. A successful MCP call is only evidence that the tool operation completed.

## 5. Animation authoring and verification requirements

Roblox Animation Editor uses rigs and pose tracks. Its documented timeline default is 30 frames per second; easing options include Linear, Constant, CubicV2, Elastic and Bounce. Do not apply one easing style to every movement. Use motion intent:
- weighty Threat anticipation/recovery: controlled ease-in/ease-out and readable holds;
- locomotion: repeatable stride cycles with stable foot contact and root behavior;
- interaction: clear reach/contact/withdrawal with gameplay commit independent of the clip;
- UI transitions: restrained short easing, with reduced-motion alternative;
- environmental cycles: coherent direction and phase continuity, not random independent oscillation.

For every clip, register:
- stable logical name and version;
- exact rig fingerprint/version;
- target role and state;
- priority and loop policy;
- intended duration and playback speed range;
- entry/exit pose and blend contract;
- interruption and cancellation behavior;
- markers, each explicitly presentation-only;
- required audio/VFX/caption dependencies;
- owner/creator, permission and actual published asset ID;
- preview, runtime test and approval evidence.

The animation matrix must include a **transition test pack** in addition to per-clip review. Representative minimum tests: idle→walk→sprint; sprint→hit reaction; interaction→damage interruption; emote→match start cancellation; Threat wind-up→cancel/stagger; attack→recovery; death during any action; respawn with old tracks stopped; asset load failure fallback; reduced-motion setting.

Official source: https://create.roblox.com/docs/animation/editor

## 6. Model and map asset technical gates

Every model family needs a repeatable manifest. Required fields:
- AssetKey, DisplayName, AssetType, MapId/Role, CandidateVersion;
- source prompt/brief and reference-image provenance;
- creator/owner and permission status;
- dimensions, pivot/origin and orientation;
- render geometry and separate collision representation;
- collision fidelity and CanCollide/CanTouch/CanQuery;
- anchoring/physics ownership expectations;
- materials/textures and texture dimensions;
- tags, attributes, attachment names and interaction points;
- streaming/LOD relevance and client/server placement;
- dependencies, source file and Roblox asset ID;
- visual, functional, performance and accessibility evidence;
- lifecycle status and reviewer.

**Map kit requirements:** preserve the approved map boundaries, objective route, escape route, shelter zones, sightline/readability constraints and Threat counterplay. Model generation must never silently change gameplay geometry. Gameplay-critical doors, gates, hatches, bridges, flood barriers and firebreaks require a collision proxy and server-owned state contract.

**Cosmetic requirements:** cosmetics must not change hitbox, collision, movement, health, resource yield, visibility/concealment or tactical readability. Survivor outfits and Threat cosmetics are subject to the owner's death-loss design decision, but the persistent ownership/grant/trade contract must be reconciled separately; cosmetic visuals must not create gameplay advantage.

## 7. Performance and replication implications

Roblox's current performance guidance highlights several direct risks for Ruined Season's dense maps and character assets:
- Luau runs synchronously unless parallelized; expensive table serialization, recursive cloning and high-frequency RunService work can block frame progress.
- Event connections and player-keyed tables must be cleaned up; long-lived servers can accumulate leaks.
- Physics cost grows with simulated assemblies and complex constraints. Anchor static scenery, reduce unnecessary joints/self-collision and avoid Precise collision for assets that do not need it.
- Mesh collision should use Box/Hull where adequate; large complex assets should use custom invisible collision proxies when appropriate.
- Replicating large model hierarchies and frequent remote payloads increases network cost. Send only necessary state changes; chunk large map trees; keep purely cosmetic VFX client-local where server authority is unnecessary.
- Instance streaming improves join time, memory use and frame rate for large worlds, but changes client availability of Workspace instances. Client systems must reacquire streamed instances by stable IDs/tags and handle missing/restored descendants.

Do not invent numerical budgets. Establish target mobile/desktop budgets from the actual target device matrix and measure using Studio MicroProfiler, Developer Console memory/network stats and repeatable map stress scenes. Record baseline, target and measured values before optimizing.

Official sources:
- https://create.roblox.com/docs/performance-optimization/improve
- https://create.roblox.com/docs/workspace/streaming
- https://create.roblox.com/docs/scripting/security/network-ownership
- https://create.roblox.com/docs/scripting/events/remote

## 8. Codex execution protocol — mandatory

For every Studio MCP work packet:

1. **Preflight:** confirm connected Studio state, place/universe identity, current branch/commit, active Rojo project mapping, datamodel type and current play state. Abort if the target place or branch is ambiguous.
2. **Read-only reconnaissance:** search the live tree; inspect candidate rigs, map models, remotes, services, attributes, tags and animation controllers. Fetch source contracts. Do not modify.
3. **Gap report:** create/update AssetGapRegister. Identify conflicts, missing dependencies and decisions that cannot be inferred.
4. **Plan:** list exact assets/files/instances to change, intended outputs, rollback, acceptance criteria and test scenarios.
5. **Small proof:** author one representative model and one representative animation per distinct asset class/rig. Test import, playback, interruption, replication and device performance before scaling.
6. **Batch authoring:** only after proof acceptance, produce bounded batches. Keep each task to one coherent asset family or source module. Parallel agents may work on independent outputs; one owner edits shared integration files.
7. **Validation:** inspect dimensions, pivots, rig, collision, tags, attributes, permissions, visual language, source diff, output logs and runtime behavior. Run both server and client contexts when relevant.
8. **Playtest:** run explicit scenarios with simulated player input. Capture screenshots for static layout/geometry and video only for timing/motion defects. Record exact result and failures.
9. **Integration:** update source registries/manifests and Rojo mappings only after approved acceptance. Do not promote prototype code by copying it wholesale.
10. **Report:** list completed assets, exact paths and IDs, source changes, checks performed, failures, unresolved risks and what remains. Never report a generated draft or a passing tool call as production acceptance.

### Stop conditions
Stop and report Blocked when:
- target place, branch, rig or map identity cannot be confirmed;
- a design decision changes gameplay or violates owner-approved scope;
- the tool cannot create/import the requested asset class;
- generated output fails silhouette, rig, collision, route or performance acceptance;
- source contracts conflict or are missing;
- permissions, creator ownership or moderation status are uncertain;
- a destructive change lacks a recoverable baseline;
- playtest evidence is unavailable for a claim that requires runtime verification.

## 9. Codex task packet template

Use one packet per bounded task:

**Goal:**  
**Canonical authority documents:**  
**Source repository and exact paths:**  
**Studio place and target instance paths:**  
**AssetKey / logical names:**  
**Dependencies:**  
**Current state and evidence:**  
**Allowed changes:**  
**Forbidden changes:**  
**Acceptance criteria:**  
**Test scenarios:**  
**Rollback:**  
**Required report:** exact diff, generated/imported asset paths, IDs, logs, screenshots/video if relevant, test results, unresolved issues.

The packet must state the expected output type. Do not mix a design brief, a generated image, a Roblox MeshPart, a rigged model, an animation asset and a runtime controller as if they were interchangeable deliverables.

## 10. Cross-reference and authority map

This addendum supplements, but does not replace:
- [[Production/Ruined Season Model and Animation Production/Ruined Season Complete Model Build Matrix]]
- [[Production/Ruined Season Model and Animation Production/Ruined Season Complete Animation Production Matrix]]
- [[Production/Ruined Season Model and Animation Production/Codex Start Prompt - Complete Models and Animations via Studio MCP]]
- [[Art/Ruined Season Art Direction Bible]]
- [[Art/Ruined Season 3D Model Asset Catalog and Build Specifications]]
- [[Games/Project 001 - Ruined Season/Design/Maps/README - V1 Map Portfolio]]
- [[Architecture/Ruined Season Runtime Source Static Audit 2026-12-27]]
- [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]]
- [[Games/Project 001 - Ruined Season/Production/Animation/README - Animation Production Index]]
- [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]]

Game-source cross references (separate repository):
- https://github.com/enginejank-arch/Afterlife/blob/main/README.md
- https://github.com/enginejank-arch/Afterlife/blob/main/Research/36%20-%20AFTERLIFE%20Animation%20Audio%20and%20Visual%20Effects%20Production%20Bible.md
- https://github.com/enginejank-arch/Afterlife/blob/main/Research/38%20-%20AFTERLIFE%20Code%20Audit%20Risk%20Register%20and%20Verification%20Plan.md
- https://github.com/enginejank-arch/Afterlife/blob/main/Research/60%20-%20AFTERLIFE%20Client%20Experience%20Architecture%20and%20Accessibility%20Design.md
- https://github.com/enginejank-arch/Afterlife/blob/main/Research/95%20-%20AFTERLIFE%20Screen-by-Screen%20Client%20UX%20State%20Dependencies%20and%20Asset%20Requirements.md
- https://github.com/enginejank-arch/Afterlife/blob/main/prototypes/README.md
- https://github.com/enginejank-arch/Afterlife/blob/main/Design/Client/MatchRemoteProtocol.md

## 11. Research references

- Roblox Studio MCP: https://create.roblox.com/docs/studio/mcp
- Roblox Animation Editor: https://create.roblox.com/docs/animation/editor
- Roblox performance optimization: https://create.roblox.com/docs/performance-optimization/improve
- Roblox instance streaming: https://create.roblox.com/docs/workspace/streaming
- Roblox remote events and callbacks: https://create.roblox.com/docs/scripting/events/remote
- Roblox network ownership and movement validation: https://create.roblox.com/docs/scripting/security/network-ownership
- Roblox 3D Importer: https://create.roblox.com/docs/studio/importer
- Codex best practices: https://learn.chatgpt.com/guides/best-practices
- Codex long-horizon task execution: https://developers.openai.com/blog/run-long-horizon-tasks-with-codex

## 12. Current disposition

- Research addendum: authored and cross-reference-ready.
- Live Studio MCP connection: not verified.
- AssetGapRegister: required first Codex deliverable; not yet populated from live Studio.
- Model/animation generation: not executed in this research pass.
- Roblox asset IDs: none created or approved by this document.
- Source runtime integration: not performed.
- Runtime/playtest verification: not performed.
- Owner acceptance: pending.


## 13. Additional verified Studio MCP operational details

A closer review of the current Studio MCP documentation adds operational constraints that must be in Codex's runbook:

- Every MCP tool call requires an explicit `studio_id`. Codex must call `list_roblox_studios`, identify the intended Studio instance by its place ID/name, and pass that ID explicitly. Do not rely on whichever Studio window happens to be focused.
- A Studio instance can receive a new ID after a place is closed. Re-list connected Studio instances after close/open transitions and bind subsequent calls to the new ID.
- Each Studio instance can have only one place open at a time. Opening a different place can require closing the currently open place first. Codex must verify and preserve unsaved work before switching.
- `save_place` saves a new place version (for Roblox-hosted places) or saves the local file. The documentation explicitly says it does **not** publish. Treat Save, Publish and Release as distinct approval-controlled operations.
- Studio MCP can list places, open Roblox places by PlaceId or local .rbxl/.rbxlx files, and operate with Team Create sessions. A listed place is not proof it is the intended production target; compare universe/place identity against owner-approved configuration.
- MCP playtesting can follow supported teleports between places in the same experience without publishing. This is useful for validating Lobby → MatchPlace transfer and return, but it does not replace live multi-client, network-condition and production-server verification.
- Player input simulation supports keyboard and mouse sequences and character navigation. Codex should use it for repeatable UI flows and interaction paths, while still testing touch/gamepad separately where the tool surface does not directly simulate them.
- Screenshots are the default visual evidence. Use recorded video only for motion/timing issues that a still frame cannot establish.

Source: https://create.roblox.com/docs/studio/mcp

## 14. Animation asset save/export distinction

Roblox's Animation Editor documentation distinguishes local work preservation from game-usable published assets:
- Saving an animation stores a `KeyframeSequence` in Studio's `ServerStorage` and adds a reference under the rig's `AnimSaves` folder.
- Local saved animation data is not the same as a published animation asset. Export the animation before the game references the published animation ID.
- Local `ServerStorage` data does not replicate to clients. If a workflow intentionally requires clients to read a local sequence, the sequence and descendants must be placed in a client-accessible location, but the normal runtime should reference the published animation asset.
- A looping animation does not interpolate from the final keyframe back to the first. Duplicate the first pose at the end when a seamless loop is required.
- Priority controls which tracks override others. Select priorities against the actual Animate/controller stack and interruption matrix, not by copying arbitrary values.
- Keyframe optimization is available, but always preview after optimization; do not optimize away contact, anticipation or silhouette-defining holds.

**Codex acceptance rule:** a locally saved clip is `AnimationDraftSaved`; an exported clip with a verified ID is `AnimationPublished`; a clip loaded and tested on the target rig is `AnimationRuntimeVerified`; owner acceptance remains a separate status.

Source: https://create.roblox.com/docs/animation/editor

## 15. Additional performance controls for character and map assets

Roblox's performance documentation gives more precise asset constraints:
- For large NPC populations, server-simulated NPC animation can add server work and replication. Consider client-side animation for non-authoritative presentation, with server-owned state/action decisions and a clear fallback when an NPC streams in or out.
- Static NPC-like display models may use an `AnimationController` rather than a `Humanoid` if they do not need Humanoid behavior. Moving actors may also use custom movement plus AnimationController when justified by complexity and tested against the chosen rig.
- Disable unused Humanoid states on NPCs. Avoid frequent avatar hierarchy mutation, scaling and attachment churn.
- For custom procedural animation, Roblox recommends using `Motor6D.Transform` rather than repeatedly changing `C0`/`C1`.
- Reuse identical mesh and texture assets when repeating props to benefit from instancing; importing one giant scene with unique duplicate mesh IDs can undermine draw-call reduction.
- Excessive decals, textures, particles, transparent overdraw, shadow casters and high RenderFidelity can dominate rendering costs. The map asset review must count repeated unique meshes/materials and evaluate dense vista frames, not only isolated props.
- Moving skinned MeshParts outside a Humanoid model can trigger spatial FastCluster rebuilds; do not add a Humanoid as a blanket optimization. Apply the documented workaround only to moving skinned models where measurements justify it.

**Ruined Season application:** each map kit must include at least one stress scene representing the densest intended vista, the most active environmental Threat state, and the maximum expected player/prop concentration. Record Render Stats and MicroProfiler captures on target devices before setting numeric budgets.

Source: https://create.roblox.com/docs/performance-optimization/improve

## 16. Revised preflight checklist

Before any Codex asset work begins, confirm all of the following:
- [ ] Connected Studio instance enumerated; exact `studio_id` and place ID recorded.
- [ ] Universe, place, environment and owner-approved target branch confirmed.
- [ ] Unsaved work checked before any place switch.
- [ ] Correct Rojo project mapping and source revision identified.
- [ ] Actual rig fingerprints captured; target animation class and duration constraints known.
- [ ] AssetGapRegister reconciled with both live Studio and source repo.
- [ ] Candidate model/animation proof approved against canonical art direction.
- [ ] Collision/render separation, streaming behavior and performance sampling plan defined.
- [ ] Save, publish and deployment approvals treated as separate gates.
- [ ] Runtime test plan includes interruption, network delay, respawn, streaming, device input and failure recovery.

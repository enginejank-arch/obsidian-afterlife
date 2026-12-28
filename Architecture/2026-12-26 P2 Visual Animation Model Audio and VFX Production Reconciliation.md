# Ruined Season — P2 Visual, Animation, Model, Audio and VFX Production Reconciliation

**Date:** 26 December 2026  
**Status:** Production-specification synthesis; proposed, owner approval pending  
**Execution boundary:** Vault documentation/design only. No Roblox assets, binary meshes, textures, rigs, imported animations, sound files, source implementation, tests, Studio/runtime execution or publishing.

## 1. Current production truth

The Vault already contains substantial written production material:
- canonical 1,000-entry visual and audio idea libraries and heuristic audits;
- Ruined Season-specific top-candidate curation and product specifications;
- Wave 1 generated asset packs 01–03;
- generated model batches for characters, shelters/props, landmarks and hazards;
- Art/3D model catalog, Wave A/B model design sheets and shared material/damage-state library;
- animation idea library, animation specification matrix, registry/naming standard, timing/transition guide, failure/interruption atlas and performance/LOD plan;
- three editable vector animation concept studies in Animation Prototype Pack 001;
- audio cue/ambience design and a vault-only AudioController prototype with static review.

These are different lifecycle states. A written brief is not a binary asset; an editable SVG motion study is not a Roblox rig animation; a Luau prototype in the Vault is not integrated game source. No asset IDs, uploads or production approvals are implied.

## 2. Asset lifecycle and source-of-truth rules

Use the Creative Production & Code Index lifecycle:
1. Idea.
2. Research.
3. Candidate.
4. Specification.
5. Prototype.
6. Owner-approved.
7. Integrated.
8. Verified.
9. Released.

Every asset record must include:
- stable existing ID (never invent a duplicate);
- domain and map/role/context;
- canonical source idea/spec and intended use;
- gameplay information communicated and authoritative event/state source;
- file format/dimensions/rig/LOD/performance constraints where relevant;
- accessibility and privacy/fairness requirements;
- dependencies and owner decision state;
- acceptance criteria and review evidence;
- explicit binary/asset-ID existence status.

Keep briefs, generated previews, editable source, imported Roblox assets and released assets separate.

## 3. Production priority — gameplay readability before optional cosmetics

### Wave 0 — cross-modal fairness system (highest priority)
- V-02 threat silhouette and role readability.
- V-03 threat telegraph visual grammar.
- A-01 critical threat warning/counterplay audio.
- HUD-04 threat and phase awareness.
- Corresponding animation wind-up/active/recovery states and caption/visual equivalents.

These are one coordinated gameplay communication system, not independent decorative deliverables. A warning is only correct when the visual, audio, animation, HUD and server-authoritative event describe the same state and timing. Every critical cue has a non-audio and reduced-motion equivalent.

### Wave 1 — map identity and objective clarity
- V-01 map identity and landmark kit.
- V-04 survivor objective and interaction HUD.
- Map-specific objective/resource/shelter affordance iconography.
- Forgotten Valley environmental hazard silhouettes and flood/blackout/structural state visuals.
- Hollow Forest Warden silhouette, noise/evidence language and facility/forest landmarks.

### Wave 2 — character, prop and shelter families
- survivor identity modules and silhouette-safe clothing families;
- Warden readable body/pose variants;
- objective props, resource nodes, buildable kits and shelter components;
- environment landmarks, route framing, interaction affordances and shared material/damage-state library.

### Wave 3 — animation state and transitions
- survivor locomotion and interaction states;
- Warden movement, wind-up, active, recovery and readable defeat/escape presentation;
- Disaster Controller ability presentation and environmental aftermath;
- role reveal, objective transitions, shelter preview/commit, extraction and result transitions.

### Wave 4 — ambience and optional presentation
- map-specific ambience beds and localized 3D spot ambiences;
- shelter/exterior/chase/phase mix transitions;
- optional lobby/result/emote audio cosmetics only after critical cues are universal;
- non-functional seasonal/hub decoration only after the core map assets are stable.

## 4. Model and environment production constraints

Use the existing Art model catalog and Wave A/B design sheets. Each model brief must specify:
- role in gameplay and whether it is critical geometry, interaction marker, prop, landmark or set dressing;
- silhouette and shape readability at mobile/low-graphics distance;
- dimensions and pivot/origin conventions when actual project data exists;
- collision and interaction ownership;
- LOD/streaming class and material/texture budget;
- damage/disabled/active state variants driven by server state;
- map-version and cleanup ownership.

Critical gameplay geometry, spawn markers, objective markers, extraction markers and hidden server-only volumes must not be replaced by decorative client guesses. Shelters must not obstruct spawns, objectives, resource access or extraction corridors. Cosmetic meshes must preserve role recognition and apparent reach/hitbox.

Exact polygon/triangle budgets, texture resolutions, PBR values, dimensions, coordinates and asset IDs remain TBD until the actual Roblox project and device budget are approved.

## 5. Animation production constraints

Use the canonical Animation Asset Registry and existing ANIM IDs. Each animation specification records:
- owning role/character and rig type;
- state entered/exited and authoritative source event;
- start, anticipation, active, recovery and interruption behavior;
- priority/blend and locomotion compatibility;
- replication ownership and local-only versus server-observed presentation;
- root motion/position authority boundaries;
- mobile cost/LOD and readability constraints;
- sound/VFX/caption/HUD cue IDs;
- fallback pose/state if the animation asset is unavailable.

Gameplay success, damage, escape, objective completion and shelter placement are never driven by animation markers. Server state wins over visual playback. Interruptions and stale events must not leave a false active or safe visual.

## 6. Audio production constraints

Use semantic AUD-CUE IDs and the existing audio idea/specification library. Each cue records:
- semantic event and authoritative source;
- priority class, duration envelope and concurrency policy;
- spatialization/proximity data source and privacy classification;
- mix bus/ducking behavior and transition;
- caption text key and visual equivalent;
- mute/mono/low-volume behavior;
- localization, loudness/fatigue and mobile-performance notes;
- original/licensed provenance and asset rights.

Static AudioController review blockers:
- all sound IDs are rbxassetid://0 placeholders;
- SoundGroup use needs reconciliation with current Roblox audio-object guidance;
- exact threat distance must not be derived from hidden client-side positions;
- one Sound instance replaying from TimePosition 0 does not provide true polyphony;
- Destroy currently leaves SoundGroups and active tweens/duck callbacks may outlive the controller;
- captions, visual equivalents, reduced-audio mode and settings persistence are external;
- no ClientBootstrap or client snapshot integration exists.

Before promotion, define one coherent cue/state model, deterministic overlapping critical ducking, cleanup/cancellation, missing-asset fallback and accessible alternatives. Do not upload or invent audio IDs.

## 7. VFX and material-state constraints

- VFX follows authoritative effect IDs and server-confirmed state; it never applies damage or objective progress.
- Critical telegraph VFX must preserve clear onset, active region and recovery.
- Avoid screen-wide flash, forced camera shake, strobing or high-frequency motion.
- Damage-state materials communicate actual structure state; they cannot imply a destroyed/disabled state before ShelterService confirms it.
- Reduced-effects mode preserves threat direction, danger and counterplay.
- Keep cosmetic VFX below critical gameplay warnings and avoid silhouette/route obstruction.

## 8. Optional monetized asset boundary

The existing cosmetic catalog remains proposal-only. Optional paid expression may include safe outfits, emotes, profile frames, non-functional decoration and lobby/result themes only after owner approval. Never monetize threat telegraphs, objective clarity, warning audio/captions, accessibility, hitbox/role readability, survival, resource yield or shelter protection. Paid cosmetics cannot obscure role or ability tells.

## 9. Research and production work packages

Parallel review lenses:
1. Silhouette and grayscale/mobile recognition.
2. Threat telegraph timing and cross-modal consistency.
3. Map landmark/route recognition and streaming.
4. Model collision, LOD and shelter/objective obstruction.
5. Animation interruption, replication and rig compatibility.
6. Audio spatial privacy, cue concurrency and fatigue.
7. Accessibility, captions and reduced-effects parity.
8. Cosmetic fairness and product rights/provenance.

Future ideas:
- Asset dependency graph generated from map manifests and gameplay event contracts.
- Cross-modal cue linter ensuring every critical threat event has visual/audio/caption/HUD mapping.
- Animation interruption preview with authoritative state overlay.
- Landmark recognition sheet for grayscale and phone-scale review.
- Automated model/LOD/texture budget register.
- Audio cue privacy audit and overlap/ducking timeline.
- Damage-state material atlas linked to ShelterService state revisions.
- Asset release manifest binding asset version to MapVersion, catalog version and rollback record.

## 10. Owner decisions still required

- Which asset families are approved for actual production.
- Final rig types, character roster and animation ownership.
- Final map geometry, coordinates, collision and asset hierarchy.
- Device/performance tiers and exact budgets.
- Audio rights, recording/composition scope and final mix policy.
- Exact critical cue set and localization/caption language scope.
- Cosmetic catalog scope and whether any optional presentation is monetized.
- Asset import/approval and release authority.

## 11. Status

- [x] Existing asset registries, packs and lifecycle rules consolidated.
- [x] Gameplay-readability priority established over optional cosmetics.
- [x] Model, animation, audio and VFX ownership constraints recorded.
- [x] AudioController static blockers preserved.
- [x] Fairness/accessibility/privacy gates included.
- [x] Future ideas recorded.
- [ ] Owner approval of production asset families.
- [ ] Binary assets, rigs, meshes, textures, sounds and Roblox IDs authored/approved.
- [ ] Client/source integration separately authorized.
- [ ] Verification separately authorized.

**No binary assets, Roblox instances, source code, tests or uploads were created.**

## Fourth-pass asset rights, permission and geometry production gates — 27 December 2026

The current asset lifecycle needs one additional separation between importing a file and having a production-usable runtime asset. Use the detailed [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19 as the platform authority.

### Permission and provenance gate

For every Mesh, Image, Decal, Texture, Animation, Audio, Model, Package, Video or other Roblox asset, record its exact asset ID/type, owner account or group, source creator, license/permission basis, moderation state, privacy/access mode, dependent asset IDs and target UniverseId permission evidence.

Do not treat Roblox Asset Privacy as a universal permission switch: it sets creation defaults only for new Images, Decals and Meshes. Audio, Animations, Models, MeshParts, Packages and Videos have separate permission defaults/workflows. Each restricted dependency must have its own access check. A collaborator's ability to insert an asset is not proof the game itself can load it.

**Production permissions are a release action:** a restricted-asset grant to a game is permanent and cannot be revoked. Verify first in an isolated development UniverseId; grant production UniverseId access only after a separate owner-approved asset release decision. Do not choose Open Use simply to bypass the correct permission process. Verify whether all deployed places share one UniverseId; any distinct universe requires an explicit independent grant.

### Model and collision gate

- Every model family specifies render geometry separately from collision proxy and interaction attachments.
- Inspect MeshPart CollisionFidelity in Studio's collision visualization. PreciseConvexDecomposition is not a 1:1 render match and has the highest computation cost. Prefer simple Box/Hull for small/noninteractive props and custom invisible collision helpers for large complex route-critical geometry when validated.
- Confirm doorways, cover, shelters, resource nodes, objective props, route openings, extraction paths and high-ground routes using the actual player rig and collision proxies.
- Choose RenderFidelity from device and distance tests. Preserve Warden/Bellman/Breaker silhouettes, map landmark recognition and Tempest/Wildfire warning boundaries at far distances and LOD transitions.
- Never attempt to assign MeshPart.MeshId from Luau; the property is not script-writable. Use an imported Studio MeshPart or a documented AssetService mesh creation workflow with error/fallback handling.
- A Creator Store asset may include scripts. Inspect them and disable unreviewed scripts before insertion/use. Verify every embedded dependency and rights basis.

### Animation and audio gate

- Animation assets require exact owner/permission/rig validation; an uploaded animation ID is not proof the target experience has access or the rig is compatible.
- Audio privacy is separate from Asset Privacy. Verify the target experience's audio permission, moderation and rights. Import requirements include supported audio format and file constraints; successful transcode is only one gate, not a runtime permission result.
- A missing/denied/removed asset must resolve to a safe fallback without blocking MatchPlace readiness or hiding critical threat cues.
- Use stable symbolic IDs in design/gameplay contracts; only the validated asset registry maps these to actual Roblox asset IDs.

Do not promote a written spec, generated preview, imported asset or editor preview to Integrated/Verified/Released without the appropriate permission and runtime evidence.

## Reusable asset ledger

Use [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] as the row-level record for each actual Roblox asset and every dependent asset. It separates design IDs from RobloxAssetIds, source files from uploads, moderation from game permission, and development verification from production release. It is a template only; no real assets or permissions are asserted by it.

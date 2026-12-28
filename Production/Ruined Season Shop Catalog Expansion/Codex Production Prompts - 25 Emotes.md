# RUINED SEASON — Codex Production Prompts: 25 Emotes

**Document ID:** RS-SHOP-EMOTE-CODEX-001  
**Date:** 2026-12-27  
**Status:** Full production handoff prompts — execution pending  
**Branch:** `production/ruined-season-shop-catalog-expansion`  
**Selection:** RS-EMOTE-001–025 — owner KEEP for final-shop curation  
**Companion worksheet:** [[Production/Ruined Season Shop Catalog Expansion/Emote Expansion - 25 Candidate Selection Pool]]  
**Companion design brief:** [[Production/Ruined Season Shop Catalog Expansion/Emote Revision and Animation Design Brief - 25 Concepts]]

## 1. Execution contract

Run the master prompt first in Codex with the actual RUINED SEASON development repository open. These prompts are intended to drive complete asset production—not merely concept art. Codex must inspect actual source, rig, animation, runtime, build and validation conventions before modifying anything. Do not assume Blender, Rojo, Roblox Studio automation, R6/R15, animation editor plugins, exporter names or file paths without repository evidence.

KEEP means retained for detailed design and final-shop curation. It is not final animation approval, production acceptance or sale approval. Emotes are lobby/social-only in this handoff. No commerce or inventory changes are authorized.

## 2. Master Codex prompt — build the complete emote pipeline

You are the lead Roblox technical animator, character technical artist, gameplay-safety engineer and build/release engineer for RUINED SEASON. Implement the 25 selected emote concepts as a complete, editable, reproducible asset family, using the real project repository and canonical avatar rig.

### Phase 0 — reconnaissance; no writes until complete
1. Identify repository root, branch, instructions, current worktree status and project structure.
2. Locate canonical player avatar rig(s), body proportions, animation controller, animator ownership, animation priority conventions, locomotion/idle/action clips, avatar scaling rules and supported avatar types.
3. Inspect the actual emote, lobby, loadout, inventory, UI and networking systems. Identify where an emote can safely be requested, validated, replicated, cancelled and interrupted.
4. Identify existing animation source format, authoring software, exporter, import process, asset naming, asset storage, automated validation and Roblox Studio test path.
5. Establish whether the project uses R6, R15, a custom rig or multiple officially supported rigs. Do not guess.
6. Inspect supported input devices, mobile UI safe areas, reduced-motion options, lobby boundaries and existing moderation/safety rules.
7. Record actual performance budgets and replication constraints from project evidence. If missing, propose measurement rather than inventing values.
8. Produce a reconnaissance report listing evidence paths, tool versions, discovered contracts, blockers and a minimal safe implementation plan.

If the actual animation authoring/export pipeline is unavailable, create editable source and deterministic generation scripts only if the installed tools are verified. Otherwise provide exact setup/run instructions and mark exports blocked. Never claim a Roblox animation asset exists unless it has actually been exported/imported and its resulting identifier is verified.

### Visual and animation direction
- Premium stylized Roblox; block-proportioned characters; clean pose silhouettes; authored, restrained motion.
- Acting is grounded, economical and human. Avoid meme dances, exaggerated cartoon squash, combat stances, superhero gestures or broad theatrical performance.
- Each emote must read at normal lobby camera distance and at mobile preview size.
- Respect canonical joint limits, limb proportions and avatar accessories. Do not rely on hidden facial micro-expression.
- Use anticipation, primary action, settle and clean return/exit. Avoid indefinite loops unless the specific emote needs a short loop.
- No root translation, root rotation, world-space displacement, camera motion, forced camera framing or physical seat/anchor creation.
- No new props, tools, particles, lights, sounds, decals or UI unless the candidate explicitly requires them; the candidate definitions in this pack intentionally use no spawned props or gameplay-like effects.

### Runtime and safety architecture
- Emote requests are cosmetic presentation requests, not gameplay commands.
- Server validates that the player is in a permitted lobby context and that the requested CosmeticId is in the approved/available emote set. Client cannot grant ownership or select arbitrary animation asset IDs.
- The server or established authoritative service owns eligibility and safe context. Do not create a parallel ownership authority.
- Emotes must not run during matches, objective interactions, attacks, damage reactions, incapacitation, traversal, menu focus, queue confirmation or any state that the real project marks as incompatible.
- Cancellation must be deterministic on movement, context exit, respawn, character replacement, disconnect, moderation action and higher-priority animation.
- No emote may delay movement, queue interaction, lobby navigation, match start, combat input or network-critical state.
- No root motion. No hitbox, collision, physics, movement speed, camera, detection, visibility, sound-radius, stamina, damage or objective changes.
- Never use animation replication as an authoritative gameplay signal. No emote communicates a required ping, objective state, teammate location or Threat information.
- Do not add purchase flows, SKUs, ProductIds, prices, grant logic, inventory writes or monetization flags.

### Asset production — required per emote
Create, where supported by the verified toolchain:
1. Editable animation source file(s) with named actions, keyframes and rig binding.
2. Exported Roblox animation asset(s) using the verified pipeline; record real IDs only after import confirms them.
3. Thumbnail/pose render and front, side, three-quarter and silhouette previews.
4. Timing sheet documenting anticipation, action, settle, loop/hold and exit/cancel windows.
5. Rig compatibility report and joint-rotation/root-motion audit.
6. Runtime manifest: stable CosmeticId, source files, export files, actual rig, animation priority, permitted context, interruption rules, author/tool version, provenance and validation status.
7. Automated/static checks where possible: root transform invariance, forbidden joint/track detection, duration bounds, missing keyframes, export naming and duplicate IDs.
8. Studio test scene or documented test harness using the real character controller; do not create a second production controller.
9. QA video captures where tooling permits; otherwise mark capture unverified and provide reproducible manual steps.
10. Source-to-export reproducibility instructions and rollback path.

### Animation implementation requirements
- Use the actual project rig and animation hierarchy.
- Preserve root transform exactly; verify position and orientation are unchanged throughout the clip.
- Keep the avatar's feet and body within the approved lobby pose envelope; no unintended sliding, floating, floor penetration or joint snapping.
- Check all supported avatar scaling/accessory configurations from the project. If support is undefined, report the gap.
- Use appropriate animation priority only after inspecting the existing priority stack. Never override locomotion or higher-priority gameplay reactions.
- Define whether each clip is one-shot or a short loop; add clean stop/exit behavior.
- Use deterministic duration and keyframe naming conventions established by the repository.
- Avoid animation events that trigger gameplay logic, audio, particles, rewards or state transitions.
- If a seated pose cannot be achieved safely without a physical seat or altered collision, implement it as a static lobby-only pose animation or mark it blocked; never add a physical seat as a shortcut.
- Respect reduced-motion preference: provide a static pose/shortened motion fallback or disable nonessential motion according to the existing accessibility architecture. Do not invent a new global settings framework.

### UI and player experience
- Integrate only if a real emote selection/equip UI exists. Otherwise deliver an isolated, documented UI implementation proposal and preview assets, not a duplicate storefront.
- UI must be usable on touch, gamepad and keyboard/mouse if those are project-supported.
- Provide preview, cancel/back, owned/equipped/unavailable state only through established inventory/catalog contracts.
- Do not expose emote selection during gameplay unless an existing approved design explicitly allows it.
- Include accessible labels; do not rely on animation thumbnail alone.
- No emote wheel that blocks lobby navigation or queue controls.

### Test matrix
- Every supported avatar rig and body scaling mode.
- Front, side, rear and three-quarter views.
- Idle entry, one-shot completion, loop stop, cancel, movement interrupt, context exit, respawn, character replacement and disconnect.
- Multiplayer replication and late join; no duplicate tracks or desynchronization.
- Touch, gamepad and keyboard/mouse navigation.
- Reduced motion, low graphics and crowded lobby readability.
- Accessories/hair/headwear and clothing clipping.
- Root motion, collision, physics, movement and state invariance.
- No animation event invokes gameplay, purchase or inventory grant code.

### Required report
For each candidate, report exact source/export paths, commit/revision, commands actually run, tool versions, tests and outcomes, preview evidence, known defects and blockers. Use statuses Pending, In Progress, Blocked, Pass — Awaiting Owner Review, Owner Approved, Production Accepted. Do not mark a prompt run as an asset completion.

## 3. Candidate-specific animation briefs and Codex prompts

For each candidate below, create the complete animation asset described. Use the master pipeline, actual rig and safety rules. Produce a source animation, runtime export if possible, preview renders, timing sheet, manifest and QA evidence.

### RS-EMOTE-001 — Quiet Acknowledgement
A small head nod followed by a brief, low hand lift. Keep the gesture neutral, readable from front and three-quarter views; no directional pointing.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-002 — Two-Finger Salute
A compact two-finger salute near the temple, with a controlled elbow path and clean return to idle. Avoid military rank or command implications.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-003 — The Long Exhale
Shoulders rise subtly and settle; head dips a few degrees. Convey fatigue through timing, not exaggerated body deformation or audible breath.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-004 — Check the Map
Mime opening and scanning a folded map using empty hands only. Do not spawn a map, UI, paper prop or readable route information.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-005 — Stay Close
A small inward beckoning gesture with one hand, then return to neutral. Must not resemble an authoritative ping or reveal a teammate location.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-006 — Noted
Briefly mime writing a note on the palm, glance down, then reset. No pen, paper, text, UI or inventory action.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-007 — Nervous Glance
A short head-and-eye glance to one side and back, with torso and feet planted. No look-at targeting or information reveal.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-008 — Hands Up
Raise both open hands to chest/shoulder height and lower them. Keep the silhouette distinct from surrender, stun or hit-reaction states.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-009 — Cold Hands
Rub hands together once or twice with elbows close to the torso. No breath fog, heat, particles or weather-state response.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-010 — Shoulder Roll
Perform one restrained shoulder roll with hands relaxed. No root movement, exaggerated torso twist or clipping.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-011 — Sit and Rest
Transition into a compact seated pose using a verified lobby-only pose implementation. Do not create a runtime seat, physical anchor or gameplay collision change.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-012 — Knees Up
A compact seated rest pose with knees drawn in within rig limits. Verify limb separation and avoid floor penetration.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-013 — Crossed Arms
Fold arms across chest and hold briefly. Keep hands visible enough to read and ensure the pose cannot be confused with a gameplay guard or defensive stance.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-014 — Pocket Check
Pat two jacket pockets with open hands, without retrieving or implying an item. No inventory access or equipment state.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-015 — Dust Off
Brush dust from one sleeve and then the other. No dust particles, material changes or status cleansing implication.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-016 — Small Wave
A small one-hand side-to-side wave with a short settle. Avoid large arm arcs that obscure nearby avatars or UI.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-017 — Back Again
A tired half-wave with a small head tilt. Keep it distinct from Small Wave through slower timing and lower arm height.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-018 — Thank You
Place one hand briefly over the chest, then lower it. No forced bow or interaction requirement.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-019 — After You
A small open-palm courteous gesture to the side. No directional navigation meaning; do not point toward exits, objectives or threats.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-020 — Fairground Bow
A short, restrained formal bow with a small hip hinge. No theatrical flourish, deep fold or long animation lock.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-021 — Foundry Wipe
Wipe the brow with the forearm in one compact motion. No tool, soot particles, heat shimmer or foundry-state effect.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-022 — Rain Shake
Briefly shake one sleeve and then the other. No droplets, splash particles, wetness change or weather coupling.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-023 — Listening
Cup one hand near the ear for a moment, then relax. Must not change hearing, audio mix, perception or teammate communication.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-024 — Resolve
Close one hand into a small fist near the chest, hold briefly, then relax. No buff, readiness state or combat activation.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

### RS-EMOTE-025 — Lights Out
A restrained head dip and still pause, then return to idle. No screen fade, light switch, blackout, sleep state or forced camera change.

**Build instruction:** Create one polished, lobby-only animation with clear anticipation/action/settle/exit; choose timing from the acting requirement rather than imposing a fixed duration. Verify root lock, joint limits, idle compatibility, clean cancellation and mobile silhouette. Do not add props, VFX, audio or gameplay state. Deliver editable source, verified Roblox export if available, four-angle preview, timing sheet, manifest and test report.

## 4. Shared QA acceptance checklist

- [ ] Canonical rig and animation controller confirmed from repository evidence.
- [ ] Editable animation source committed.
- [ ] Roblox export/import verified; actual asset ID recorded only if confirmed.
- [ ] Root position and rotation remain invariant.
- [ ] No gameplay-state, physics, collision, movement, camera or hitbox changes.
- [ ] Start, completion, cancellation and interruption tested.
- [ ] All supported avatar configurations checked.
- [ ] Multiplayer replication and late-join behavior checked.
- [ ] Mobile, gamepad, keyboard/mouse and reduced-motion behavior checked where supported.
- [ ] No clip, floor penetration, joint snap or accessory interference.
- [ ] No gameplay-like signal or misleading team communication.
- [ ] Provenance, version, manifest and previews present.
- [ ] Owner visual approval recorded separately from technical validation.

## 5. Release boundary

Do not add the emotes to a live paid catalog. Do not set prices, Product IDs, grant definitions or acquisition routes. Keep CommerceEnabled=false and MonetizationCatalog empty. Selection KEEP is not final animation approval, production acceptance or sale approval.

## Roblox asset rights, permission and runtime-acceptance gate — mandatory

Use [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19, [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]] and the exact asset-family registry before producing/importing any candidate.

For each candidate and all dependent assets, preserve:
- internal CandidateId / stable design key separately from RobloxAssetId;
- source file/path/hash/revision and editable source;
- exact Roblox AssetType, owner/group, creator, legal rights/provenance and moderation state;
- privacy/access mode and exact target UniverseId permission;
- dependent mesh/texture/SurfaceAppearance/decal/animation/audio/model/package IDs;
- import/version, runtime load, client/server execution context, Output result, fallback and device QA evidence.

Asset Privacy only changes default access for newly created Images, Decals and Meshes. Audio, animations, models, MeshParts, packages and video have separate permission workflows. A collaborator's ability to insert an asset is not enough; the actual game must have access. Restricted game-level permission is permanent and cannot be revoked. Validate in a development universe; never grant the production UniverseId during exploratory work.

Inspect every Creator Store model's embedded scripts and dependencies. Disable unreviewed scripts. Verify third-party rights and reject unauthorized Restricted dependencies. For meshes, keep render geometry separate from collision proxies, inspect CollisionFidelity in Studio, test with the actual rig, and profile before choosing PreciseConvexDecomposition. MeshPart.MeshId is not writable from scripts; use an imported Studio asset or documented AssetService path with error/fallback handling.

A file, generated preview, import, asset ID, moderated asset, permission grant, runtime integration and production acceptance are different states. Do not claim one from another. Missing/denied assets must fall back cleanly and never be presented as uploaded or ready.

## Animation Editor publishing and rig class gate

A local Animation Editor Save produces a KeyframeSequence in ServerStorage/AnimSaves; it is not the cloud animation asset used at runtime. Each emote clip must be Exported/Published to Roblox; record the returned asset ID, moderation state, owner/group and target UniverseId permission. For a group-owned game, select the group in the Creator field. If an FBX mesh/model export is used, only one animation track is included per export; publish each additional clip separately.

Verify the emote's actual rig class and supported avatar configuration rather than assuming one rig applies to every player. Do not use an unapproved Marketplace avatar asset path as a substitute for an in-experience animation. No local preview, saved keyframe sequence or generated clip may be described as published/usable without the actual asset record and runtime load evidence.

Use [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] and [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19–21.

## Studio generate_animation limits and emote acceptance

The Studio MCP generate_animation tool creates standard R15 humanoid animation from prompt or converts an R6 animation to R15, with duration up to 10 seconds. Animation Generation is currently Studio Beta and must be enabled. It does not directly support Advanced R15, arbitrary custom rigs or non-humanoid models. R6 conversion produces R15 output.

For every generated emote:
- Validate the actual target rig is the approved standard R15 rig. Do not infer that the user's block-proportioned avatar or a custom Threat rig is compatible.
- Inspect joint bending, knee/elbow direction, skinned-mesh stretching, accessory clipping, floor contact, root movement, loop seams and interruption.
- Describe body pose/motion, not interaction with external props. Use "in place" for non-traveling emotes and an explicit end pose.
- Save to Roblox only after preview/refinement; record actual cloud AnimationId, correct group Creator, rights, moderation and target UniverseId permission.
- No generated marker or clip completion can trigger gameplay, change collision, alter camera, affect movement or signal ability success.
- The generated clip is a candidate, not a final approved emote or sale-ready asset.

See [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12 and [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]].

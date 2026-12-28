# Ruined Season Animation Asset Registry, Naming Standard, and Handoff Contract

**Status:** Design proposal for the vault  
**Scope:** Documentation only. This file does not create Roblox assets, upload animations, assign asset IDs, or authorize implementation.

## 1. Purpose

Give every future animation a stable, searchable identity from brief through review and eventual integration. The registry is intended to prevent duplicate clips, ambiguous names, accidental gameplay authority, and handoff gaps between animation design, character rigging, UI/audio presentation, and engineering.

This standard is a proposal. Existing approved gameplay contracts and project architecture take precedence. Unknown rig names, ability identifiers, asset IDs, owners, and timing values remain explicit placeholders until confirmed in the vault.

## 2. Non-negotiable boundaries

- Animation is presentation, never gameplay authority.
- Server-authoritative state and action timing govern threat windows, hit results, damage, stun, objectives, rescue, extraction, and rewards.
- A clip must not alter reach, hitboxes, collision, movement speed, action windows, invulnerability, or other gameplay outcomes.
- Gameplay locomotion and combat use no root motion unless a separate movement contract explicitly approves it.
- Client presentation may react to validated, revisioned state and approved local locomotion. It must not infer a successful gameplay outcome from a pose or marker.
- Animation markers may synchronize presentation-only sounds, particles, and hand-contact effects. They must not trigger gameplay effects.
- Unapproved mechanics stay out of the registry. Rescue, carry, drag, revive, and healing clips are conditional on an approved mechanic contract.
- Mobile readability, reduced-motion settings, audio-off parity, grayscale/color-vision readability, and performance are review requirements.
- Do not invent asset IDs, claim uploads, or describe a clip as runtime-validated without evidence.

## 3. Naming convention

Use a stable semantic key, not a filename that describes only the pose.

**Proposed key pattern**

`RS_<ROLE>_<SUBJECT>_<ACTION>_<VARIANT>_<REV>`

Examples below are illustrative naming patterns, not approved ability names:

- `RS_WARDEN_THREAT_TELEGRAPH_PRIMARY_R01`
- `RS_SURVIVOR_MOVE_SPRINT_START_R01`
- `RS_SHARED_OBJECTIVE_INTERACT_LOOP_R01`

### Token rules

| Token | Meaning | Rule |
|---|---|---|
| `RS` | Project prefix | Fixed |
| `ROLE` | WARDEN, SURVIVOR, SHARED, ENV | Controlled vocabulary |
| `SUBJECT` | Threat, move, objective, escape, ambience, etc. | Short semantic noun |
| `ACTION` | Telegraph, recover, sprint, interact, idle, etc. | Verb or state |
| `VARIANT` | Primary, alternate, injured, left, right, etc. | Use only when behavior differs |
| `REV` | Revision | `R01`, `R02`; never overwrite review history |

Use uppercase ASCII and underscores. Avoid character names, dates, asset IDs, rig-version guesses, and subjective labels such as “cool” or “final” in the semantic key. A revision is not an approval status. The existing `AF_`-prefixed SVG animation prototypes are legacy concept-source filenames, not approved runtime animation keys; preserve those filenames as source provenance. New Ruined Season animation keys use the `RS_` prefix, and no automatic AF-to-RS key mapping is authorized.

## 4. Registry record template

Create one record per distinct authored clip. Variants that have different timing, silhouette, transitions, or gameplay-facing readability require separate records.

```yaml
animation_key: RS_<ROLE>_<SUBJECT>_<ACTION>_<VARIANT>_R01
display_name: "<human-readable name>"
status: proposed # proposed | approved_for_authoring | in_review | approved_for_integration | retired
purpose: "<what the player should understand or feel>"
role: "<WARDEN | SURVIVOR | SHARED | ENV>"
subject: "<semantic subject>"
action_state: "<state or action from an approved contract, or TBD>"
source_contract: "<vault path and section, or TBD>"
rig_target: "TBD"
clip_family: "<locomotion | threat | interaction | escape | ambient | UI-adjacent>"
start_condition: "<validated state or approved local movement condition>"
end_condition: "<validated state or approved local movement condition>"
interruptions:
  - "<higher-priority state or event>"
blend_in: "TBD"
blend_out: "TBD"
looping: false
root_motion: disabled
markers:
  - name: "<presentation-only marker>"
    purpose: "<sound, particle, or visual synchronization>"
    gameplay_authority: none
readability:
  near: "<required silhouette/read>"
  mid: "<required silhouette/read>"
  far: "<required silhouette/read>"
accessibility:
  reduced_motion: "<fallback>"
  audio_off: "<visual information retained>"
  grayscale: "<silhouette/value contrast check>"
performance:
  mobile: "<cost and fallback>"
  concurrency: "<expected simultaneous instances>"
review_evidence: []
known_risks: []
open_questions: []
asset_id: null # Roblox asset ID; never substitute animation_key
asset_owner_type: TBD # individual | group
asset_owner_id: null
source_creator: TBD
rights_provenance: TBD
moderation_state: not_uploaded
permission_mode: TBD # restricted | open_use | owner_game_access | other verified mode
allowed_universe_ids: []
permission_evidence: []
dependency_asset_ids: []
source_file_hash: null
source_revision: null
imported_asset_version: null
runtime_load_result: not_tested
fallback_test_evidence: []
upload_status: not_created
integration_status: not_integrated
```

Do not fill unknown fields with plausible guesses. Use `TBD` or `null` until the source contract or responsible owner supplies the value.

## 5. Controlled status lifecycle

1. **proposed**: A concept exists; no production commitment.
2. **approved_for_authoring**: The relevant design and gameplay contracts have been checked; animation authoring may begin.
3. **in_review**: A candidate clip exists and is being checked against the brief.
4. **approved_for_integration**: Review evidence is recorded and the clip is eligible for an engineering handoff. This does not claim that integration has occurred.
5. **retired**: Superseded or no longer required. Preserve its key and history; never silently recycle it.

Approval must identify the reviewer and evidence in the record. A status change alone is not proof of testing.

## 6. Clip-family requirements

### Warden threat and attack presentation
- Separate anticipation, active, resolution, and recovery readability.
- The anticipation must communicate the committed threat direction or area without exposing hidden information.
- The active pose must remain legible at practical camera distances and must not visually imply a hit before server confirmation.
- Recovery must not suggest a gameplay lockout longer or shorter than the authoritative contract.
- Do not use a marker to open, close, or resolve a hit window.

### Survivor locomotion and condition states
- Preserve recognizable direction and movement intent across idle, start, loop, stop, turn, and interruption.
- Injured or exhausted presentation must not silently change actual speed or control authority.
- Avoid abrupt pose pops when a state is interrupted by a validated higher-priority state.
- If a condition is not part of an approved gameplay contract, do not add a dedicated condition animation.

### Objective interactions
- Communicate approach, contact, sustained interaction, interruption, and confirmed completion as distinct presentation beats where appropriate.
- The client must not declare objective progress or completion from animation time or marker events.
- Hand placement and prop contact should be visually convincing without requiring gameplay-affecting root motion.

### Escape, rescue, and other conditional sequences
- Author only after the underlying mechanic and its participants/states are approved.
- Keep success presentation separate from the authoritative success event.
- Provide interruption and failure exits if the mechanic contract requires them.
- Do not imply that a teammate can be carried, revived, dragged, or healed unless that mechanic is explicitly approved.

### Ambient and lobby presentation
- Keep ambient motion non-blocking and non-interactive unless a separate contract says otherwise.
- Avoid high-frequency motion that competes with threat cues or causes unnecessary mobile cost.
- Provide reduced-motion alternatives and ensure ambient animation carries no required gameplay information.

## 7. Readability review matrix

Every candidate should be reviewed in representative gameplay framing, not only in the animation editor.

| Review distance/context | Questions |
|---|---|
| Close | Are contacts, limb paths, and transitions clean? Are there clipping or penetration artifacts? |
| Mid | Is the action/state immediately recognizable? Can the player distinguish anticipation from active motion? |
| Far | Does the silhouette still communicate direction and intent? Are critical cues lost against the environment? |
| Busy scene | Does the clip remain distinguishable amid effects, other characters, and map motion? |
| Mobile framing | Are key poses visible without relying on tiny details? |
| Reduced motion | Is essential information preserved without the full movement? |
| Audio disabled | Can the player still understand the required state from visuals? |
| Grayscale | Does value and silhouette separation survive without hue? |

A clip fails review if its essential cue is available only through sound, color, tiny detail, camera shake, or a long uninterruptible flourish.

## 8. Transition and interruption checklist

For each clip, document and review:

- Valid entry states and the exact contract that defines them.
- Valid exit states and fallback pose/clip.
- Higher-priority interruption cases.
- Whether interruption is immediate, blended, or deferred, with the governing contract identified.
- Loop entry and loop exit behavior, if applicable.
- No one-frame bind pose, limb snap, frozen root, or residual pose after interruption.
- No duplicate playback caused by repeated state snapshots.
- No stale animation continuing after a newer authoritative state revision.
- No success/failure conclusion inferred from clip completion.

The animation system should treat repeated or stale presentation events idempotently where the client architecture requires it.

## 9. Review evidence packet

A candidate review packet should contain:

1. Registry record and source-contract references.
2. Neutral preview of the complete clip.
3. Close, mid, and far gameplay-framing captures.
4. Entry, loop, interruption, and exit examples.
5. Grayscale and reduced-motion review.
6. Audio-off review for any cue that communicates important state.
7. Mobile/performance observations.
8. Known defects, unresolved questions, reviewer, and decision.
9. Revision history linking the prior record and explaining the change.

Do not label editor playback as in-game validation. Record the environment in which each observation was made.

## 10. Handoff gates

| Gate | Required before proceeding |
|---|---|
| Design | Purpose, intended read, and source contract are identified |
| Contract | State ownership, timing authority, and prohibited gameplay effects are clear |
| Authoring | Rig target and technical constraints are confirmed |
| Review | Transition, distance, accessibility, and performance checks have evidence |
| Integration handoff | Stable key, revision, approved status, and evidence packet are present |
| Runtime validation | Performed and documented by an authorized implementation/testing workflow |

This document does not authorize moving through any gate. It defines what information should be present when an authorized owner makes that decision.

## 11. Suggested first registry entries

These are candidate record subjects derived from the existing animation design direction. They are not approvals or final gameplay identifiers:

| Priority | Candidate subject | Why it earns a slot | Dependency |
|---|---|---|---|
| P0 | Warden threat anticipation and recovery | Critical fairness and threat comprehension | Approved Warden action timing |
| P0 | Survivor sprint start, loop, and stop | Core movement readability | Approved locomotion states |
| P0 | Survivor injury locomotion transition | Communicates condition without changing mechanics | Approved injury condition |
| P1 | Objective interaction loop and interruption | Makes sustained interaction understandable | Approved objective state contract |
| P1 | Warden listening/alert stillness | Strong character identity with low motion cost | Approved detection presentation rules |
| P2 | Match-phase ambient transition | Adds atmosphere without competing with gameplay | Approved phase presentation states |

## 12. Open decisions

Leave these unresolved until the relevant project owners or vault specifications provide answers:

- Which exact rig definitions and skeleton versions are authoritative?
- Which state and ability keys are approved for each role?
- What are the project-specific clip length, frame-rate, and blending conventions?
- Which animation review owner approves each clip family?
- What evidence format is required before integration?
- Which reduced-motion fallback behavior is supported by the client architecture?

## 13. Definition of done for this document

- [x] Naming convention and revision rules defined.
- [x] Reusable registry schema supplied.
- [x] Status lifecycle distinguished from implementation status.
- [x] Gameplay-authority boundaries made explicit.
- [x] Clip-family and readability review requirements included.
- [x] Handoff evidence and unresolved decisions documented.
- [ ] Project-specific rig, state keys, timing conventions, owners, and asset IDs supplied by authorized sources.


## Identity migration note — 2026-12-26

This canonical Project 001 production record uses the current game name and a proposed RS_ project prefix for animation keys. The former AL_ examples are historical naming only. The RS_ convention remains a proposal until explicitly approved in the project decision register. No asset IDs have been assigned, uploaded or integrated by this document.


## Legacy vector source filename boundary — 2026-12-26

The 38 existing editable SVG concept-source files retain the historical AF_V_ANIM_ filename prefix. Their filenames are not Roblox asset IDs or approved production animation keys. The RS_<ROLE>_<SUBJECT>_<ACTION>_<VARIANT>_<REV> convention in this document remains a proposal, not an owner-approved rename map. Preserve the existing source paths and nested historical mirror until a complete mapping, compatibility strategy and owner decision cover all 38 SVGs and their 13 pack-note references.


## Vector concept-source inventory and provenance — 26 December 2026

The tracked root contains **38 editable SVG concept-source files** under `Products/Generated Asset Packs/Animation Prototypes/`, plus **13 Markdown prototype-pack notes**. These are storyboards/pose/transition/telegraph/interaction concept sources, not imported Roblox animation assets, rigged models, runtime clips or approved gameplay state machines.

All 38 SVG root/nested pairs were text-compared:
- **35** are normalized-text-identical after BOM/line-ending normalization.
- **3** are exact raw-blob matches.
- No semantic SVG delta was detected.
- All 38 retain the historical `AF_V_ANIM_` filename prefix. The SVG visible titles also retain legacy AFTERLIFE branding. The current registry's proposed `RS_` convention is not owner-approved.

**Preservation rule:** do not rename these 38 paths or rewrite their visible labels until the owner approves one complete mapping that covers all 38 SVGs and all 13 pack-note references, with a backlink/compatibility plan. The historical prefix is provenance, not a production asset ID. No animation IDs, rigged animation assets or Studio imports are verified.

### SVG file inventory

| Root source file | Bytes | Root blob SHA prefix | Root/nested comparison |
|---|---:|---|---|
| `AF_V_ANIM_CosmeticIdle_BreathingVariations.svg` | 1397 B | c983c84734a3 | Normalized text match |
| `AF_V_ANIM_DisasterAftermath_EnvironmentRecovery.svg` | 1992 B | ef7e3ef1b60a | Normalized text match |
| `AF_V_ANIM_ForgottenValley_DisasterWarning.svg` | 2042 B | 94e50e8f5134 | Normalized text match |
| `AF_V_ANIM_HazardWarningCycle_Environmental.svg` | 2163 B | a7804777ce47 | Normalized text match |
| `AF_V_ANIM_HazardWarning_Clearance.svg` | 1754 B | 290f353154a3 | Normalized text match |
| `AF_V_ANIM_HollowForest_AmbientEntity_Behaviors.svg` | 2244 B | 3f7b98643bdb | Normalized text match |
| `AF_V_ANIM_IndividualEscape_Sequence.svg` | 1764 B | c4247c33f150 | Normalized text match |
| `AF_V_ANIM_Lobby_GroupReady_Pose.svg` | 2784 B | 64e66fc3c757 | Normalized text match |
| `AF_V_ANIM_MatchResult_ReturnPresentation.svg` | 1415 B | abd47c439581 | Normalized text match |
| `AF_V_ANIM_ObjectiveInteraction_States.svg` | 2163 B | 77c5ce9fa759 | Normalized text match |
| `AF_V_ANIM_Objective_Interaction_ContactEntry.svg` | 1417 B | bc6e8c6c65b8 | Exact raw match |
| `AF_V_ANIM_Objective_Interaction_InterruptExit.svg` | 1505 B | b8f1338b70a9 | Exact raw match |
| `AF_V_ANIM_Objective_Interaction_Loop.svg` | 1418 B | cf43b3badb4b | Exact raw match |
| `AF_V_ANIM_RescueAssist_PairedMotion.svg` | 2037 B | 14fc022342b7 | Normalized text match |
| `AF_V_ANIM_RescueAssist_PairedReachRise.svg` | 1941 B | ae32edf434b3 | Normalized text match |
| `AF_V_ANIM_ResourceCarry_HandoffLift.svg` | 1708 B | 61a8652bc0b6 | Normalized text match |
| `AF_V_ANIM_ResourceGathering_Inspect_Collect.svg` | 1921 B | 8a78ba7eebee | Normalized text match |
| `AF_V_ANIM_ResourcePickup_Carry_Drop.svg` | 1800 B | 2a5456a54fb5 | Normalized text match |
| `AF_V_ANIM_RoleReveal_MatchStart_Staging.svg` | 2006 B | 665554fbc081 | Normalized text match |
| `AF_V_ANIM_ShelterStress_RepairStates.svg` | 1868 B | 242e64d85af0 | Normalized text match |
| `AF_V_ANIM_Shelter_Stress_Repair_Failure.svg` | 1660 B | 92ad2b96f8bf | Normalized text match |
| `AF_V_ANIM_SocialEmote_GroupAcknowledgement.svg` | 1660 B | e31949e905b0 | Normalized text match |
| `AF_V_ANIM_SurvivorCondition_Locomotion.svg` | 2267 B | 6695129ca523 | Normalized text match |
| `AF_V_ANIM_SurvivorTraversal_ObstacleVault.svg` | 1521 B | 17504faa5d51 | Normalized text match |
| `AF_V_ANIM_SurvivorTraversal_Transitions.svg` | 3114 B | 808df97867d8 | Normalized text match |
| `AF_V_ANIM_Survivor_ControlledDrop_Landing.svg` | 1458 B | 76f56d1673b6 | Normalized text match |
| `AF_V_ANIM_Survivor_DirectionalTransition.svg` | 1272 B | 68e4519dd24e | Normalized text match |
| `AF_V_ANIM_Survivor_LobbyBreathing_Idle.svg` | 2136 B | 24866313a966 | Normalized text match |
| `AF_V_ANIM_Survivor_LobbyEmote_Wave.svg` | 2279 B | 67a2b98d565b | Normalized text match |
| `AF_V_ANIM_Survivor_ShortClimb_Transition.svg` | 1298 B | e1cb7d01ffdf | Normalized text match |
| `AF_V_ANIM_Survivor_SprintStart_Stop.svg` | 1509 B | 815645862b67 | Normalized text match |
| `AF_V_ANIM_Survivor_SqueezeThrough_Transition.svg` | 1565 B | 02ccf3aa8b1f | Normalized text match |
| `AF_V_ANIM_ThreatRecovery_Vulnerability.svg` | 3252 B | ad15422aed32 | Normalized text match |
| `AF_V_ANIM_WardenLunge_Telegraph.svg` | 2244 B | 87d31d2fa6ab | Normalized text match |
| `AF_V_ANIM_WardenSweep_AreaThreat_Telegraph.svg` | 3337 B | f9d9705009b4 | Normalized text match |
| `AF_V_ANIM_WardenThreatRecovery_Interrupted.svg` | 2358 B | d36b95f6fba2 | Normalized text match |
| `AF_V_ANIM_Warden_Listening_AlertStillness.svg` | 1761 B | 04615bd4336b | Normalized text match |
| `AF_V_ANIM_Warden_LocomotionIdentity.svg` | 3109 B | c52f279b3a75 | Normalized text match |

### Pack-note inventory

- `Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 001 - Gameplay Readability.md`
- `Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 002 - Interaction and Escape.md`
- `Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 003 - Cooperative and Shelter Motion.md`
- `Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 004 - Traversal and Warden.md`
- `Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 005 - Combat and Match Presentation.md`
- `Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 006 - Aftermath and Ambient World.md`
- `Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 007 - Cooperative and Traversal.md`
- `Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 007 - Lobby Idles and Social Poses.md`
- `Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 007 - Shelter Hazard and Threat Recovery.md`
- `Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 007 - Social Identity and Results.md`
- `Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 008 - Survivor Traversal Extensions.md`
- `Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 009 - Locomotion Continuity and Warden Alert.md`
- `Products/Generated Asset Packs/Animation Prototypes/2026-12-26 Animation Prototype Pack 010 - Objective Interaction Continuity.md`

### Tracked asset-format boundary

The complete tracked tree contains Markdown, Lua, Luau, JSON and SVG files only. No tracked PNG/JPG/WebP, WAV/OGG/MP3, FBX/BLEND/OBJ/GLB, RBXM/RBXMX, MP4/MOV or other binary production asset was found. Asset batches elsewhere in the vault are written specifications, not finished 3D/audio content. Local-only Obsidian attachments and untracked assets remain unverified.


### Pack-note reference integrity

The 13 Markdown pack notes collectively reference all 38 SVG filenames exactly once: 38 distinct references, zero missing source files, zero unreferenced SVGs, and zero duplicate references. This is a filename/path check, not semantic approval or production import. All 13 notes retain explicit design-only/non-runtime guardrails.

## Platform animation replication and track-lifecycle addendum — 27 December 2026

Before an animation asset is approved for integration, its runtime owner and replication route must be explicit.

### Animator ownership and replication

Roblox requires the Animator instance to be created on the server and replicated to clients. A locally-created Animator does not replicate AnimationTracks.

- Player character: when the Animator is under a Humanoid or AnimationController in the player's Player.Character, animations started by that player's client can replicate to the server and other clients. The local presentation system may own the local locomotion/interaction request, but gameplay state remains server-owned.
- Non-player character / Threat actor: if the Animator is not under a player's character, its tracks must be loaded and started on the server to replicate. Warden, Bellman, Breaker and any server-controlled NPC actor must not rely on a locally-created Animator or one client's local animation.
- Environmental Threats Tempest/Wildfire do not become humanoid rigs because this rule is added. Their authored wind, rain, debris, water, fire, smoke, lighting and structural state remains environment presentation driven by server-approved hazard phases.
- The Animator must be in Workspace before calling LoadAnimation; otherwise the AnimationClipProvider may be unavailable.
- LoadAnimation always creates a new AnimationTrack. It is not a track lookup API. Reuse/cache tracks or call GetTrackByAnimationId when a track has already been loaded; avoid repeated loading on every snapshot/state update.
- Clear track caches/connections when a rig is destroyed, respawned, reparented or replaced. Do not let stale tracks or marker handlers survive into a new character generation.

### Marker boundary

Roblox animation markers are timeline presentation events. Marker names and parameter strings are author-defined and are not a security or gameplay protocol.

Allowed marker uses: footstep or cloth sounds, particles, authored hand/prop contact visuals, camera-independent presentation accents and harmless local effect synchronization.

Disallowed marker uses: opening/closing hit windows, validating hits, applying damage/stun, moving collision/hitboxes, awarding objective progress, granting resources, confirming extraction/rescue, consuming an inventory copy, or ending a match action.

Server gameplay phases use authoritative server time/state and explicit phase transitions. A marker can be skipped, duplicated, delayed, observed after interruption or not observed due to asset/evaluation/LOD/client lifecycle. The gameplay outcome must remain identical in every case.

### New registry fields

Add to each record:
- animator_owner: Server | OwningPlayerClient | PresentationClientOnly | NotApplicable
- animator_creation: ServerRequired | NotApplicable
- track_load_context: Server | OwningPlayerClient | ClientPresentation | TBD
- rig_replication_class: PlayerCharacter | ServerNPC | EnvironmentModel | UIOnly
- track_reuse_policy: CacheByAssetAndRigGeneration | GetTrackByAnimationId | OneShotBounded | TBD
- markers_gameplay_authority: None
- workspace_residency_requirement: WorkspaceBeforeLoad | TBD
- lifecycle_cleanup: rig generation, track stop, connection cleanup and fallback behavior

Unknown values remain TBD; do not infer a rig type or permission from an animation filename.

Primary sources: [Animator API](https://create.roblox.com/docs/reference/engine/classes/Animator), [Animation API](https://create.roblox.com/docs/reference/engine/classes/Animation), [Animation events](https://create.roblox.com/docs/animation/events).

## Roblox asset permission and provenance gate — 27 December 2026

The Animator replication rules above do not imply asset permission. Before a clip is integrated:
- Verify the actual Roblox Animation asset ID, owner account/group, source file/revision, moderation status, rights/provenance and exact target experience permission.
- Asset Privacy's default toggle applies only to newly created Images, Decals and Meshes; Animation assets use their own permission workflow. Restricted animation assets must be granted to the game/universe before they can be used at runtime.
- Confirm the animator/rig owner and intended target experience. A clip uploaded under a different creator/group must not be assumed usable in the game's owner context.
- Confirm every required mesh/texture dependency of the animated rig is permitted as well.
- Record runtime load result and Output diagnostics in a development experience first. Missing or denied animation resolves to the approved fallback pose/state, not a stuck readiness barrier.
- Production game access to a Restricted asset is permanent; do not grant a production UniverseId during exploratory asset validation.

Add these fields to registry entries: asset_owner_type, asset_owner_id, source_creator, rights_provenance, moderation_state, permission_mode, allowed_universe_ids, permission_evidence, source_file_hash, source_revision, imported_asset_version, runtime_load_result and fallback_test_evidence.

See [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19.

## Animation Editor save versus cloud publish — implementation gate

For each clip, record both local authoring and cloud asset states:
- Saving in the Animation Editor creates a local KeyframeSequence in ServerStorage and a rig AnimSaves reference. It is authoring data, not the production Animation asset ID.
- Export/Publish to Roblox creates the cloud animation asset and actual asset ID. Only this published ID can progress to the runtime asset registry.
- When the target is a group-owned game, select that group in the Creator field during publication. Record the exact group owner and verify asset permission for the game.
- If animation is exported with an FBX mesh/model, only one animation track can be included per export. Additional clips require separate exports and individual registry IDs.
- The animation registry must distinguish editor_save_state from cloud_publish_state; do not label a saved local KeyframeSequence as uploaded, moderated, permitted or integrated.

This publishing lifecycle is separate from the Animator replication/track runtime rules already recorded above. See [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §21 and [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]].

## Studio Prompt-to-Animation generation constraints — 27 December 2026

Studio MCP currently exposes generate_animation to create R15 animation from text or convert an R6 clip to R15. Treat it as a prototype/authoring accelerator only.

- The feature is still described as Studio Beta and requires Animation Generation enabled under File > Beta Features.
- It generates standard R15 humanoid clips only, up to 10 seconds. It does not directly target R6, Advanced R15, arbitrary custom rigs or non-humanoid environmental models.
- R6 conversion returns a new R15 animation and leaves the source R6 animation unchanged. This does not prove compatibility with AFTERLIFE custom rigs or block-proportioned characters.
- Known limitations include knee/elbow direction errors, stretching on skinned characters and lower reliability for complex actions such as swimming or sports movement.
- The Clip Editor/key-pose refinement and Save to Roblox steps are required before a published animation asset ID exists. The generated preview or Studio rig state is not the runtime AnimationId.
- Prompt guidance: identify the moving actor and body feeling; use then for sequential actions and while for simultaneous movement; state the stop and ending pose; include in place when no travel is desired and loop for a repeating clip; describe body motion rather than prop contact.
- Do not let generated timing define gameplay action windows. Markers, clip end, keyframes and animation time remain presentation-only.

AFTERLIFE decisions:
1. Confirm the exact role rig is standard R15 before requesting generation.
2. Create one short sample matching the canonical brief, then inspect contact poses, torso/limb silhouette, foot slide, root drift, loop seam, interruption, avatar proportions and accessories.
3. Validate on the exact Warden/Bellman/Breaker or Survivor rig intended by the source spec. Do not substitute a mannequin preview for production rig validation.
4. Use manually authored or other suitable rigs/techniques for nonstandard rigs.
5. Tempest and Wildfire are environmental systems. Their wind/fire/water/storm/lighting/structure presentation must not be replaced by humanoid R15 clips.
6. Publish and permission the chosen clip separately, update the asset ledger and test server/client replication; owner acceptance and integration remain separate.

Sources: [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12, [Studio MCP](https://create.roblox.com/docs/studio/mcp), [Prompt-to-Animation beta announcement](https://devforum.roblox.com/t/studio-beta-generate-r15-animations-from-a-prompt-plus-optional-r6-motion-rebuilder/4977709).

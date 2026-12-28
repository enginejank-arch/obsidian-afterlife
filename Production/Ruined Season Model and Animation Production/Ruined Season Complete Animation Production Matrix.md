# Ruined Season — Complete Animation Production Matrix and Codex Handoff

**Document ID:** RS-PROD-ANIM-MATRIX-001  
**Date:** 2026-12-27  
**Status:** Detailed clip-level authoring plan; source contracts and actual rigs must be verified before authoring  
**Authority:** [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]], current gameplay state contracts, [[Art/Ruined Season Art Direction Bible]] and [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]].

## 1. Governing rule

Animations are presentation, never gameplay authority. Server state and server timing own damage, hit windows, movement authority, cooldowns, objective progress, item grants, death, escape, shelter placement and match results. Animation markers may synchronize presentation-only sounds, particles and contact effects; they never apply damage, open a hitbox, consume inventory, complete an objective or commit an escape.

Use the existing Animation Asset Registry and stable IDs. The proposed `RS_<ROLE>_<SUBJECT>_<ACTION>_<VARIANT>_R01` key format remains subject to that registry's approval status. Do not mint a conflicting key or rename legacy `AF_V_ANIM_*` SVG source files. Keep every animation's source storyboard, rig file, authored clip, Roblox asset ID and runtime status separately recorded.

## 2. Authoring preflight

Codex must inspect and record:
- actual Survivor, Warden, Bellman and Breaker rig types and skeleton/joint names;
- whether rigs use Motor6D, Bones, AnimationController or Humanoid;
- actual locomotion and gameplay state contracts;
- current AnimationIds, Animator ownership, replication and priority usage;
- camera framing and expected near/mid/far readability;
- server state revision/event protocol and interruption priorities;
- supported devices, reduced-motion option and low-effects mode.

No rig type, clip duration, frame rate, easing, blend time or action timing is to be guessed. If the actual rig or state contract is missing, produce a pose board/animatic and mark the clip BLOCKED_FOR_RIG or BLOCKED_FOR_CONTRACT; do not upload a fabricated runtime animation.

## 3. Animation families and complete V1 clip matrix

Each row is a separate required clip or clip family. Where start/loop/stop variants materially differ, author separate clips. Exact clip count and keys must be reconciled with the existing registry before assigning new IDs.

### 3.1 Shared Survivor locomotion

| Clip family | Required variants | Read / transition requirement |
|---|---|---|
| Idle | relaxed, alert, lobby idle | subtle breathing; no high-frequency idle; neutral fallback |
| Locomotion start | walk start, jog start, sprint start | anticipation communicates direction; no root motion |
| Locomotion loop | walk, jog, sprint | stable footfall, no sliding at project movement speeds |
| Locomotion stop | walk stop, sprint brake | blend to idle or turn without foot pop |
| Direction change | left/right turn, 180-degree turn | preserve input responsiveness; no forced turn lock |
| Lateral movement | strafe left/right, backpedal if supported | direction remains clear at mid/far distance |
| Jump/fall | jump start, airborne loop, landing | only if the live movement contract supports jump/fall |
| Crouch | enter, idle, move, exit | only if crouch exists in the approved state contract |
| Condition | injured/exhausted presentation only if approved | visual condition cannot secretly change speed/control |
| Hit/reaction | light reaction, heavy reaction, stagger | only states that exist in combat contract; interruptibility defined |
| Death | final fall/defeat presentation | triggered only by confirmed server terminal state; no false death on disconnect |
| Escape | approach/interaction/presentation/exit | only after extraction contract is approved; server confirms escape |
| Spawn/role reveal | Survivor reveal and ready stance | no input-blocking cinematic unless match flow explicitly owns it |

### 3.2 Shared Survivor interactions

| Interaction | Clips | Constraints |
|---|---|---|
| Generic interact | reach, contact, sustained loop, release | no progress completion marker |
| Repair | tool raise, work loop, stop/interrupted | only if approved resource/action contract |
| Carry/use item | pickup, stow, use, release | exact held prop and attachment verified |
| Resource pickup | reach, pickup contact, recover | inventory grant remains server-owned |
| Shelter | blueprint inspect, place preview pose, build loop, repair loop | server validates placement/commit; do not add construction actions absent ShelterService |
| Objective | approach, console contact, work loop, interruption, confirmed-result reaction | authoritative objective snapshot controls progress and completion |
| Door/gate | push, pull, turn handle where supported | collision and actual hinge state remain server-owned |
| Item handoff/trade | lobby-only presentation, offer inspect, accept/decline reaction | no trade animation in active match unless contract permits; transfer confirmation comes from coordinator |
| Emotes | 25 separate concepts | cancellable, non-root-motion, no collision/hitbox change, no gameplay interaction while locked unless design says otherwise |

### 3.3 Embodied Threat — Warden

| Family | Required clips | Readability and contract |
|---|---|---|
| Idle | patient stillness, subtle breathing, listening stillness | distinct silhouette; avoid constant twitching |
| Locomotion | walk, pursuit run if supported, stop, turn, pivot | grounded physical trace-reader; no teleport |
| Detection presentation | trace inspect, listen, attention shift, confirmed target response | must not reveal hidden survivor position beyond authorized information |
| Ability | anticipation, committed tell, active presentation, resolution, recovery, interruption | separate phases; server controls all action windows |
| Attack variants | one clip family per approved Warden action | only abilities in ThreatService/ability contract; no invented moves |
| Hit/stun | hit reaction and any approved stun state | no client-inferred stun or cooldown |
| Defeat | terminal defeat pose if role can be defeated | only on confirmed server state |
| Lobby | restrained idle/selection presentation | non-gameplay and reduced-motion fallback |

Warden animation must support the physical trace-reading identity, not zombie/werewolf/antlered-spirit tropes. The wind-up, active pose and recovery must remain recognizable against forest and facility environments. Attack limbs must not visually enlarge hit range.

### 3.4 Embodied Threat — Bellman

| Family | Required clips | Readability and contract |
|---|---|---|
| Idle | measured stillness, controlled posture shifts | misdirection through staging, not random twitching |
| Locomotion | walk, run if supported, stop, turn, pivot | deliberate and readable; no teleport |
| Signature prop | hold, raise, toll/activate presentation, lower, prop recovery | one signature tolling prop; no duplicate bell props or false sound cues |
| Misdirection | pose/attention presentation only for approved ability states | never fake a gameplay target or imply an unapproved teleport |
| Ability | anticipation, committed tell, active presentation, resolution, recovery, interruption | match approved server state/telegraph contract |
| Hit/stun | reaction and approved stagger | preserve prop attachment and limb clearance |
| Defeat | terminal pose if supported | confirmed terminal state only |
| Lobby | restrained host-like idle | avoid clown/jester/ringmaster tropes |

### 3.5 Embodied Threat — Breaker

| Family | Required clips | Readability and contract |
|---|---|---|
| Idle | heavy breathing/weight settle, ready stance | low-frequency weight shifts; stable silhouette |
| Locomotion | heavy walk, run if supported, stop, turn, pivot | grounded weight transfer; no excessive screen shake |
| Attack | each approved attack: anticipation, active presentation, recovery | limb path and committed direction readable; hit resolution server-owned |
| Object interaction | only approved break/destroy interactions | no prop destruction before server confirms structural state |
| Hit/stun | reaction/stagger if supported | preserve body mass and avoid clipping |
| Defeat | terminal pose if supported | confirmed server state only |
| Lobby | low-motion presentation | no looping sparks/flames unless approved |

### 3.6 Environmental Threat — Tempest

Tempest is not a humanoid rig. Author environment animation modules and state-bound VFX:
- pressure/cloud shelf: approach, escalation, peak, dissipation;
- wind direction: calm, warning shift, active directional gust, recovery;
- rain: onset, steady, intensified, taper;
- bounded flood: warning, rise, active flow, peak/hold, recede;
- grid interruption: localized power loss, confirmed restoration;
- structural stress: warning vibration/creak only if structure state contract supports it;
- aftermath: residual water/drips, settled debris and cloud break.

Every sequence is driven by the versioned environmental Threat state. No free-running animation may create an actual hazard, move a collision boundary, apply force, change visibility unfairly or imply safety before the server says so. Water and wind renderers are separate from physical hazard volumes.

### 3.7 Environmental Threat — Wildfire

Wildfire is not a humanoid rig. Author environment animation modules and state-bound VFX:
- wind: baseline, warning shift, active directional wind, recovery;
- fuel region: dormant, warning, ignition, bounded burn, exhausted/aftermath;
- flame front: warned perimeter, ignition onset, active boundary, recede/extinguish;
- smoke: directional rise, shelf formation, density change, clearing;
- ember: bounded low-density drift with reduced-effects fallback;
- aftermath: heat haze only if performance/accessibility permits, char settle and smoke dissipation.

No particle or looping animation independently spreads fire, damages players, changes fuel state or moves the hazard boundary. Every visual perimeter must match the authoritative hazard geometry and HUD indicators.

### 3.8 Shared world and match presentation

| Sequence | Required presentation | Authority |
|---|---|---|
| Lobby → match | role reveal, transition, spawn settle | match phase snapshot |
| Objective state | inactive/available, active, interrupted, completed | objective revision |
| Resource state | available/depleted/respawn if catalog supports | resource service |
| Shelter state | preview, built, damaged, repair/restore | ShelterService |
| Match phase | preparation, active danger, final phase, resolution | match state machine |
| Extraction | unavailable, prepared, active, individual success | authoritative extraction and participant state |
| Result | survivor result, Threat result, reward summary, return | immutable match result |
| Cosmetic equip | preview, equip acknowledgement, death-loss acknowledgement | inventory copy/reservation snapshot |
| Trade | invite pending, negotiation, both confirmed, 5-second countdown, cancellation, completed/recovery | trade coordinator; UI state not animation-driven |

Do not animate a completion/success state before the server snapshot confirms it.

## 4. Emote animation production — all 25 selected concepts

Use the exact 25 canonical IDs and source briefs. Each is a distinct clip with start, hold/loop where appropriate, and clean cancel/exit:
1. RS-EMOTE-001 Quiet Acknowledgement.
2. RS-EMOTE-002 Two-Finger Salute.
3. RS-EMOTE-003 The Long Exhale.
4. RS-EMOTE-004 Check the Map.
5. RS-EMOTE-005 Stay Close.
6. RS-EMOTE-006 Noted.
7. RS-EMOTE-007 Nervous Glance.
8. RS-EMOTE-008 Hands Up.
9. RS-EMOTE-009 Cold Hands.
10. RS-EMOTE-010 Shoulder Roll.
11. RS-EMOTE-011 Sit and Rest.
12. RS-EMOTE-012 Knees Up.
13. RS-EMOTE-013 Crossed Arms.
14. RS-EMOTE-014 Pocket Check.
15. RS-EMOTE-015 Dust Off.
16. RS-EMOTE-016 Small Wave.
17. RS-EMOTE-017 Back Again.
18. RS-EMOTE-018 Thank You.
19. RS-EMOTE-019 After You.
20. RS-EMOTE-020 Fairground Bow.
21. RS-EMOTE-021 Foundry Wipe.
22. RS-EMOTE-022 Rain Shake.
23. RS-EMOTE-023 Listening.
24. RS-EMOTE-024 Resolve.
25. RS-EMOTE-025 Lights Out.

For each emote specify body pose, hand/prop requirement, duration target only after rig test, loop policy, exit pose, cancel behavior, allowed context, reduced-motion fallback and camera-safe framing. Sit/kneel variants need collision clearance and must not change actual hitbox or let players hide in geometry. Do not allow an emote to suppress threat cues or bypass match input restrictions. No emote creates gameplay benefit.

## 5. Cosmetic model/animation integration

- 30 Survivor outfits use one canonical rig and must pass every shipped Survivor clip.
- 15 embodied Threat cosmetics must pass their owning Threat's complete animation set.
- 10 environmental Threat cosmetics are material/weather/VFX presentation presets, not character animations.
- 25 emotes are separate animation assets, not embedded in each outfit.
- 25 profile banners are 2D assets; no 3D animation requirement unless the UI brief explicitly authorizes a subtle, accessible motion variant.
- Inventory copies, trading and death-loss operate on CosmeticId/count/reservation records; they never duplicate, destroy or mutate the shared model/animation asset.

## 6. Animation controller implementation contract

- One state-to-animation mapping per rig/role; do not scatter Play/Stop calls across unrelated LocalScripts.
- Consume revisioned, validated state snapshots and ignore stale revisions.
- Define priority and interruption matrix before implementing transitions.
- Stop/replace old tracks deterministically; avoid duplicate tracks after repeated snapshots.
- Define fallback idle/locomotion if an asset is missing or fails to load.
- Handle character respawn, rig replacement, Animator recreation, streaming and player removal.
- Replicate only the required animation state; do not broadcast high-frequency pose values unnecessarily.
- No client remote accepts arbitrary AnimationId or priority from untrusted input.
- No client-owned marker calls can alter game state.
- Keep lobby/emote tracks separate from combat/action tracks with explicit priority and cancellation.
- Ensure animation state resets after death, respawn, role switch, match return and character teardown.

## 7. Required animation review packet

For every clip:
1. registry entry and source-contract link;
2. rig/skeleton version and authored source;
3. neutral, start, loop, interruption and exit preview;
4. near/mid/far gameplay captures;
5. grayscale and mobile-scale captures;
6. reduced-motion and audio-off review;
7. clipping/deformation and prop-attachment test;
8. priority/blend/interruption test;
9. server-state revision/replay test;
10. actual device/performance observation;
11. known defects and reviewer decision;
12. Roblox asset ID only after verified upload.

## 8. Stop conditions and acceptance

Stop clip authoring if the rig, approved action states, timing authority or interruption rules are missing. Do not invent abilities, movement modes, injury states, revive/carry/drag/heal, root motion or extraction cinematics.

Acceptance requires:
- all existing registry keys reconciled;
- all approved state families mapped to clips or explicit fallback;
- no animation controls gameplay;
- transitions/interruption/replication pass in live multiplayer;
- all 25 emotes individually reviewed;
- all character cosmetics pass their owning animation set;
- Tempest/Wildfire environmental sequences match hazard state and bounds;
- mobile, reduced-motion, grayscale and audio-off reviews pass;
- independent verifier evidence and owner approval are recorded.

**Current truth:** this is a detailed authoring plan, not evidence that any Roblox animation clip has been authored, uploaded, assigned an asset ID or integrated.


## Research and transition verification addendum
Apply [[Production/Ruined Season Model and Animation Production/Research Addendum - Roblox Studio MCP, Codex Reliability and Asset Verification]] before animation generation. Add state-transition tests—not just per-clip previews—for interruption, cancellation, respawn, death, asset load failure, replication and reduced-motion. Animation markers remain presentation-only.

## Map runtime, streaming and navigation constraints
Apply [[Production/Ruined Season Model and Animation Production/Research Addendum - Five Map Runtime Contracts Streaming and Navigation]] to all environmental Threat sequences and map-specific animation/VFX. Environmental state presentation must use stable MapId/MapVersion and authoritative hazard revisions; client effects must tolerate streaming and must never imply a hazard state that the server has not committed. Smoke, flood, fire, wind and storm visuals must preserve readable hazard boundaries, escape routes and counterplay.

## Objective, Threat and MatchPlace branch reconciliation

Apply [[Production/Ruined Season Model and Animation Production/Research Addendum - Five Map Branch Reconciliation Objective Transactions and Runtime Readiness]] before implementing map-specific clips or controller UI. ThreatService orchestration exists in draft source, but the concrete AbilityRuntime, numeric tuning and full MatchPlace composition remain unresolved. Animation markers remain presentation-only; authoritative ability phases, telegraph timing, effect commits and extraction outcomes belong to server services.

## MatchPlace authority prerequisite

Before animation event markers or map-specific Threat sequences are wired, read [[Production/Ruined Season Model and Animation Production/Research Addendum - MatchPlace Composition Event Ordering Canonical State and Service Ownership]]. Animation markers are presentation cues only; the canonical participant/combat state owner and selected Threat orchestration service determine the authoritative state transition, telegraph, effect commit and recovery.
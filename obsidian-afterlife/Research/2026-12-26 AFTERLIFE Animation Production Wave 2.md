# AFTERLIFE — Animation Production Wave 2

**Date:** 2026-12-26  
**Status:** New design proposals for owner review; not implementation authorization.  
**Scope:** Animation-only production briefs and validation contracts.  
**Authority:** Existing AFTERLIFE design, combat, threat, client, accessibility and visual/audio specifications remain authoritative. This document does not create mechanics, alter combat timing, authorize asset uploads or override server contracts.

## Production decision

Prioritize animations that improve threat comprehension, player-state readability and cooperative interaction before decorative motion. Every gameplay-critical animation must describe the same state as the server-authoritative action and its paired visual/audio cue. Animation is presentation, never gameplay authority.

## Wave 2 ranked animation briefs

### AN-01 — Warden Threat-State Performance
**Priority:** P0 | **Purpose:** Make the Warden's state and attack intent readable without revealing extra information or changing counterplay.

Create a coherent pose and motion family for:
- Neutral idle: restrained breathing, subtle weight shifts and a stable recognizable silhouette.
- Locomotion: distinct walk/run cadence while preserving silhouette readability.
- Anticipation: attack-specific body orientation and wind-up pose, aligned to the approved ability telegraph.
- Active action: clear committed movement matching the approved direction and real danger region.
- Resolution: separate hit, miss and counter outcome reactions, only when confirmed by authoritative state.
- Recovery: unmistakable return from the active action to an actionable locomotion/idle state.
- Stagger/interruption: only for already-approved interruption outcomes.

**Animation beats:** establish silhouette → communicate intent → commit to action → resolve → recover. Exact duration, root displacement, hit windows and cancel rules come exclusively from the approved ability contract. Do not invent or tune them in animation production.

**Acceptance:** attack family and direction remain understandable in motion at phone scale, grayscale, low graphics and muted audio; no cosmetic motion hides anticipation, changes apparent reach or contradicts the hit region.

### AN-02 — Survivor Locomotion and Condition Set
**Priority:** P0 | **Purpose:** Make movement and condition states readable while preserving control responsiveness.

Produce:
- Idle and look/turn transitions.
- Walk, jog and sprint with clean starts/stops.
- Directional locomotion transitions and turn-in-place.
- Exhaustion presentation, if the approved stamina model exposes that state.
- Injured locomotion, only if the approved survivor-state model defines it.
- Downed, crawl and recovery poses, only after downed-state mechanics are approved.
- Rescue/revive receive and assist reactions, only if the final combat contract includes those actions.

**Guardrails:** do not slow, accelerate, root-lock or otherwise change player control through an animation asset. Gameplay movement and state remain server-owned. Avoid exaggerated injury motion that obscures nearby hazards or teammate silhouettes.

**Acceptance:** transitions do not pop or trap input; all states have readable silhouette differences; reduced-motion mode has a suitable low-motion presentation where practical.

### AN-03 — Objective and World-Interaction Micro-Animations
**Priority:** P0 | **Purpose:** Confirm interaction progress without making client-side animation look like proof of success.

Create short, reusable interaction families:
- Approach and align.
- Begin interaction.
- Sustained work loop with restrained variation.
- Interrupted/cancelled return.
- Completion acknowledgement after server confirmation.
- Blocked/unavailable feedback through a neutral pose, not a false success flourish.

Apply to existing approved objective and interaction types only. Use shared animation primitives where possible, with prop-specific hand placement and contact points.

**Acceptance:** animation starts only from a valid interaction presentation state; completion is shown only after confirmed result; interruptions restore a neutral controllable pose; hand/prop contact remains plausible at supported avatar scales.

### AN-04 — Team Cooperation and Rescue Reactions
**Priority:** P1 | **Purpose:** Make cooperative actions legible without adding mechanics or requiring voice chat.

Conditional briefs, pending approval of corresponding mechanics:
- Helper approaches and establishes interaction pose.
- Helper sustained assistance loop.
- Recipient acknowledgement and return-to-control transition.
- Interrupted assistance reaction.
- Team regroup/ready idle for safe lobby/result contexts only.

Do not author a revive, carry, drag, heal or rescue animation as evidence that the mechanic exists. Each requires a matching approved server state and interaction contract first.

### AN-05 — Lobby and Result Presentation Idles
**Priority:** P1 | **Purpose:** Give characters a memorable identity in non-combat contexts without affecting combat readability.

Proposal:
- Two restrained Warden lobby idle variations.
- Survivor lobby idle variations with consistent shared rig constraints.
- Role-reveal entrance pose with bounded duration and a skip/reduced-motion-safe presentation.
- Result tableau poses that do not obscure outcome, contribution or reward status.

Cosmetic lobby animations must remain lobby-only. Never reuse a cosmetic pose to alter combat timing, silhouette, movement, reach or role recognition.

### AN-06 — Map-Atmosphere Character Motion
**Priority:** P2 | **Purpose:** Add low-cost environmental life without competing with threats or objectives.

Candidate ambient motion, subject to map and art-direction approval:
- Subtle cloth, hanging sign and loose-object motion.
- Sparse foliage response.
- Small environmental settling motions after an already-defined world event.
- Restrained distant silhouette motion only where it cannot be mistaken for a player or threat.

Do not add moving hazards, false threat silhouettes, new map geometry or misleading objective signals through this brief.

## Shared state and transition contract

The client AnimationStateController may present only states derived from validated, revisioned server snapshots and approved local locomotion signals. It must not infer authoritative damage, hit, counter, objective completion, extraction, rescue or reward outcomes from animation markers.

| Presentation state | Entry authority | Exit authority | Required visual rule |
|---|---|---|---|
| Idle / locomotion | Valid character and movement state | Updated movement or action state | Stable role silhouette |
| Anticipation | Approved threat action phase | Authoritative phase transition | Clear attack intent and direction |
| Active | Approved active action phase | Authoritative resolution | Motion matches real danger region |
| Recovery | Approved recovery phase | Authoritative return to actionable state | No false safety before recovery ends |
| Interaction | Validated interaction state | Confirmed completion, interruption or rejection | Progress is not success |
| Injured / downed / rescued | Only if state model defines it | Matching authoritative state transition | Never imply an unapproved mechanic |
| Lobby / result pose | Confirmed non-combat screen state | Screen/phase transition | No combat advantage or misleading reward cue |

Animation markers may synchronize presentation-only sounds, particles or hand-contact effects. They must never grant damage, movement, interaction completion, resource changes or rewards.

## Technical production rules

- Use the approved rig and avatar-scale constraints; record rig version and retargeting assumptions.
- Keep root motion disabled for gameplay locomotion and combat unless a separately approved movement contract explicitly requires it.
- Keep hitboxes, range, damage, stun, invulnerability, movement speed and action windows outside animation assets.
- Use named, versioned animation assets and a manifest with placeholder asset IDs until real IDs are approved.
- Define blend-in/out behavior, priority, loop behavior, interruption behavior and fallback pose for each clip.
- Avoid excessive per-frame procedural motion, dense secondary motion and expensive layered tracks on mobile.
- Reuse animation primitives where they preserve contact quality and distinct silhouettes; do not force reuse where it harms readability.
- All assets require provenance/licensing records and rollback/version history.
- Do not fabricate Roblox asset IDs, upload status, Studio validation or runtime performance results.

## Accessibility and fairness gates

- Critical threat intent must remain understandable with audio muted.
- Do not rely on hue alone; validate silhouette and pose in grayscale and common color-vision conditions.
- Reduced-motion and low-effects settings must preserve critical state information.
- Avoid required strobing, intense camera shake, rapid full-screen movement or prolonged forced camera control.
- Validate on small screens, low graphics, crowded scenes, occlusion, varied avatar scales and all supported input modes.
- Cosmetic motion must not hide threat tells, alter apparent reach, disguise role identity or expose concealed players.
- Lobby/result animation must not delay queue, result comprehension, reward confirmation or return flow.

## Production and validation sequence

1. **Contract freeze:** confirm approved rig, role states, ability phases, interaction states and ownership before animating.
2. **Greybox pass:** block timing and silhouette using placeholder rigs; compare against the approved state contract.
3. **Readability pass:** review at phone scale, grayscale, low graphics, audio-off and crowded-scene conditions.
4. **Integration review:** verify AnimationStateController transitions, authoritative snapshot binding, interruption and fallback behavior.
5. **Device review:** profile actual target devices; record frame time, memory and animation cost.
6. **Playtest gate:** use controlled clips and gameplay tests; record sample, build, device, method, results and limitations.
7. **Release gate:** owner approval, asset provenance, versioned manifest, rollback plan and acceptance evidence.

## Proposed manifest schema

| Field | Meaning |
|---|---|
| AnimationKey | Stable semantic key, e.g. Warden.Attack.Ability.Anticipation |
| CharacterRole | Warden / Survivor / Shared / Environment |
| State | Approved presentation state |
| RigVersion | Compatible rig identifier |
| AssetId | Blank until a real approved asset exists |
| Loop | Whether the clip loops |
| Priority | Animation track priority |
| BlendIn / BlendOut | Approved blend behavior |
| InterruptRules | Valid state-driven interruption conditions |
| MarkerNames | Presentation-only marker names |
| PairedCueId | Matching approved audio/visual cue identifier, if any |
| ReducedMotionFallback | Alternate presentation or static fallback |
| Provenance | Creator, license and source record |
| ValidationStatus | Not started / reviewed / passed / rejected |
| Evidence | Test build, device, sample and result references |

## Explicit non-goals

This document does not create animation files, Roblox asset IDs, scripts, combat mechanics, revive/carry mechanics, new abilities, new map events, monetized animation products or implementation authorization. It is a production blueprint only.

## Open owner decisions

- Confirm final Warden rig and approved ability catalog before AN-01 blocking.
- Confirm survivor condition-state model before AN-02 injury/downed/rescue clips.
- Confirm objective interaction list and animation ownership before AN-03.
- Approve or reject rescue/cooperation mechanics before AN-04.
- Approve lobby/result cosmetic scope before AN-05.
- Approve map-specific ambient motion before AN-06.

## Definition of done

A brief is ready for implementation only when its dependencies are approved, its state transitions match the authoritative contract, its readability/accessibility/performance checks pass, asset provenance is recorded and owner approval is explicit. Until then, all briefs remain proposals.

# AFTERLIFE Animation Timing, Rhythm, and Transition Design Guide

**Status:** Proposed production guidance  
**Scope:** Documentation only. No Roblox animation assets, asset IDs, scripts, uploads, runtime tests, or deployment.

## 1. Purpose

Define how future animation clips should use timing, pauses, anticipation, overlap, and transitions to communicate intent without changing gameplay. The guide establishes a shared review vocabulary while leaving exact frame counts, blend durations, and action windows to approved project contracts.

The central rule is simple: **animation timing communicates; it does not authorize.** The server and approved gameplay contracts remain authoritative for every gameplay outcome.

## 2. Timing vocabulary

| Term | Meaning | Review question |
|---|---|---|
| Hold | A deliberate period of relative pose stability | Does the hold create clarity or merely delay the action? |
| Anticipation | A preparatory pose that makes an upcoming motion readable | Is it consistent with the approved telegraph? |
| Commitment | The main authored movement beat | Is the direction and silhouette unambiguous? |
| Follow-through | Secondary motion after the primary action | Does it support the action without implying another one? |
| Recovery | The return toward a stable pose | Does it avoid implying a gameplay lockout? |
| Settle | Small residual movement resolving into a stable state | Does it finish cleanly and remain interruptible? |
| Loop | Repeating motion while a state remains active | Does it remain stable without visible restart? |
| Blend | Transition between pose contributions or clips | Does it preserve intent without a pop or unintended delay? |
| Interrupt | A newer valid state superseding current presentation | Does the old motion stop or exit safely? |

## 3. Rhythm principles

### 3.1 Contrast beats constant activity
Reserve the strongest movement for the moments that need emphasis. If every idle, turn, and transition contains large motion, important threat cues lose contrast.

### 3.2 Anticipation must be honest
A threat anticipation should correspond to the approved action and its authoritative timing. Do not lengthen, shorten, or decorate it in a way that misrepresents the real action window.

### 3.3 Follow-through must not look like a second action
Secondary movement should clarify weight and momentum. Remove extra arcs that could be mistaken for another attack, hit, interaction, or movement burst.

### 3.4 Recovery is visual, not mechanical
A recovery pose may communicate the end of a motion. It must not create a client-side cooldown, prevent a valid state transition, or imply a lockout not present in the approved contract.

### 3.5 Loops should be rhythmically stable
A loop should not visibly restart when the same state is repeated. Entry and exit should be designed so the character can leave the loop from more than one point without a conspicuous snap.

### 3.6 Interruptibility outranks flourish
No ornamental hold, secondary motion, or long settle may delay a newer valid state. If the clip is superseded, presentation follows the approved state hierarchy.

## 4. Role-specific rhythm

### Warden

**Observation:** Favor quiet, low-amplitude movement. The baseline should not resemble threat anticipation.

**Anticipation:** Use a clear change in silhouette and a focused directional idea. Exact duration and phase relationship come from the approved action contract.

**Committed action:** Make the main line of action easy to parse. Avoid overlapping decorative gestures.

**Resolution and recovery:** Resolve the primary movement first. Keep follow-through compact and avoid implying an additional hit or a mechanically enforced pause.

### Survivor

**Start:** Communicate the transition from stillness to movement with coordinated body mechanics. Do not use animation root motion to create movement.

**Sustain:** Maintain a stable repeating rhythm and direction read. Avoid large cycle variation that makes actual movement appear inconsistent.

**Turn and stop:** Make the change of intent legible without visually inventing steering or braking behavior.

**Condition presentation:** Use restrained rhythm or posture changes only for approved conditions. Do not imply an unapproved movement penalty.

### Objective interaction

**Approach:** Settle into the interaction presentation without snapping the character into place.

**Contact:** Make the contact pose readable and plausible.

**Sustain:** Avoid a loop that looks like repeated discrete progress events.

**Interruption:** Release contact cleanly. Do not wait for the loop to reach a preferred marker.

**Confirmation:** Present a separate response only after the authoritative result arrives.

### Ambient and results presentation

Use slower, lower-priority rhythm than character actions. Ambient motion must not compete with threat cues, objectives, or result information. Results presentation must not delay access to required UI.

## 5. Transition recipes

These are design patterns, not fixed engine settings.

### Recipe A: Stable idle to locomotion
- Start from a balanced pose.
- Coordinate torso and limb motion into the locomotion cycle.
- Avoid root displacement.
- Ensure a clean exit if the state changes during the transition.

### Recipe B: Locomotion loop to stop
- Choose a transition pose that can be reached from the loop without a large pose discontinuity.
- Do not use the animation to apply braking or alter movement.
- Clear residual stride and upper-body contributions.

### Recipe C: Locomotion loop to turn
- Keep facing and movement presentation coherent.
- Avoid a planted-foot pose that visually suggests the character is locked in place when the authoritative movement says otherwise.
- Test abrupt direction changes as well as smooth ones.

### Recipe D: Threat anticipation to committed action
- Match the approved phase contract.
- Make the anticipation and action silhouettes distinct.
- Do not use clip markers to define gameplay phase boundaries.
- Allow a newer valid state to supersede the presentation.

### Recipe E: Interaction loop to interruption
- Provide an exit from multiple points in the loop.
- Release hands and prop contact without a stuck pose.
- Do not play the completion response unless authoritative completion is confirmed.

### Recipe F: Any clip to safe fallback
- Clear stale pose contributions.
- Use a neutral, stable presentation.
- Do not invent an outcome or a substitute gameplay state.

## 6. Timing review without invented numbers

Until project-specific timing standards are approved, reviewers should assess timing comparatively and functionally rather than assigning unsupported frame counts.

Ask:
- Is the action readable at normal gameplay speed?
- Does the anticipation match the actual approved threat window?
- Does the clip spend too long in a pose that could be mistaken for a different state?
- Does follow-through add clarity or create a false second action?
- Can a newer state interrupt immediately according to the approved hierarchy?
- Does the loop remain stable over repeated cycles?
- Does the transition work when entered from different valid points?
- Does reduced motion preserve the essential read?

When timing values are eventually supplied, record their source contract and distinguish animation clip duration from authoritative gameplay timing.

## 7. Timing failure patterns

| Pattern | Symptom | Correction |
|---|---|---|
| Telegraph drift | Anticipation appears earlier or later than the approved action phase | Reconcile with the authoritative phase contract |
| False second beat | Follow-through resembles another attack or interaction | Simplify and separate the main action silhouette |
| Dead-air hold | A pose appears to delay response without a clear communication purpose | Shorten or remove only after checking the approved read |
| Loop hitch | Repeated cycles visibly pop or restart | Refine loop continuity and state-event handling |
| Exit trap | Clip can only exit cleanly at one point | Add interruption-safe exits |
| Recovery lock illusion | Character appears unable to act after recovery visually ends | Separate visual recovery from gameplay availability |
| Contact linger | Hand remains attached after interruption | Add a clear release path |
| Blend mush | Overlapping clips obscure the action | Reduce conflicting pose contributions |
| Flourish overload | Secondary motion hides the main cue | Prioritize the primary silhouette |

## 8. Review protocol

For each clip, record:
1. Clip key and revision.
2. Approved source state/action contract.
3. Intended rhythm in plain language.
4. Entry pose and valid entry conditions.
5. Main pose beats and their intended communication.
6. Normal exit and interruption exits.
7. Loop continuity, if applicable.
8. Close, mid, and far readability.
9. Grayscale, reduced-motion, and audio-off results.
10. Any timing mismatch against the authoritative contract.
11. Reviewer, evidence, and unresolved issues.

Review the clip at normal gameplay speed first. Slow-motion inspection is useful for diagnosing artifacts, but it must not be the only basis for judging whether a cue is readable in play.

## 9. Accessibility and fairness checks

- Critical information must not depend only on audio, hue, camera shake, or subtle secondary motion.
- Reduced-motion alternatives must preserve the meaning of the state.
- Grayscale/value review must preserve silhouette separation.
- Threat presentation must remain fair at common camera distances.
- Decorative motion must not hide objective landmarks or character intent.
- Avoid rapid, unnecessary motion and flashes.
- Animation must not mislead players about hit confirmation, objective completion, rescue, extraction, or rewards.

## 10. Suggested timing study set

These studies are intended to compare rhythm choices, not to establish fixed timing values.

| Study | Compare | Success criterion |
|---|---|---|
| Warden observation | Near-still hold vs. restrained secondary motion | Both remain distinct from threat anticipation |
| Warden anticipation | Compact vs. more gradual pose change | Both accurately represent the approved action contract |
| Warden follow-through | Minimal vs. expressive settling | Neither reads as a second action |
| Survivor start | Direct transition vs. staged acceleration presentation | Neither changes actual movement or delays control |
| Survivor stop | Compact settle vs. more articulated settle | Both exit cleanly into valid states |
| Objective sustain | Stable loop vs. subtle variation | Neither implies discrete progress or restarts visibly |
| Interaction release | Direct exit vs. blended release | Both release contact promptly and cleanly |
| Ambient transition | Single broad change vs. layered subtle changes | Neither competes with essential gameplay cues |

## 11. Open production inputs

Keep these values unresolved until authoritative sources provide them:
- Approved action phase timing and state identifiers.
- Project frame-rate and clip-duration conventions.
- Blend and pose-layer policies.
- Rig-specific transition constraints.
- Locomotion state transitions and movement presentation rules.
- Reduced-motion behavior supported by the client architecture.
- Mobile performance and concurrency budgets.
- Named reviewers and approval ownership.

## 12. Definition of done

- [x] Timing vocabulary and rhythm principles documented.
- [x] Role-specific rhythm guidance supplied.
- [x] Six reusable transition recipes described.
- [x] Timing failure patterns and review protocol included.
- [x] Accessibility and fairness checks included.
- [x] Comparative timing study set proposed without inventing numeric values.
- [ ] Exact values and engine conventions sourced from approved project documentation.
- [ ] Actual authoring and runtime validation performed only through an explicitly authorized workflow.

## 13. Explicit non-goals

This guide does not set gameplay windows, movement timing, cooldowns, hit timing, blend values, frame counts, or asset identifiers. It does not create animation files or implement a controller. It is a design guide for future authorized animation work.

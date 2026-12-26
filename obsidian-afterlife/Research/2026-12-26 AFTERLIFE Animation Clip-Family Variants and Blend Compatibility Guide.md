# AFTERLIFE Animation Clip-Family Variants and Blend Compatibility Guide

**Status:** Production-design guidance  
**Scope:** Reusable clip families, variant selection, and safe transition compatibility  
**Authority:** This guide organizes animation authoring and review. It does not approve new gameplay states, mechanics, movement behavior, or runtime implementation.

## 1. Why clip families matter

A single animation rarely covers every context cleanly. A locomotion loop may need start, sustain, stop, and direction-change companions. An interaction may need a clean entry, active hold, interruption exit, and confirmed completion response. If these clips are authored as unrelated pieces, transitions can pop, limbs can jump, and the character may appear to continue an action after its authoritative state has ended.

A clip family is a set of related presentation clips designed around shared poses, compatible body orientation, and explicit transition rules.

The family should make the approved state easier to present, not create new state or gameplay authority.

## 2. Family design principles

1. **One family, one presentation purpose.** Do not combine unrelated actions merely because they share a rig.
2. **Shared pose language.** Entry and exit poses should have compatible balance, facing, limb placement, and contact assumptions.
3. **Explicit variants.** A variant must state what context it serves and what it must not imply.
4. **Interruption first.** Every sustained or one-shot action needs a defined response when its state is canceled or superseded.
5. **No hidden mechanics.** A clip variant cannot change movement speed, reach, collision, hit regions, damage, stun, invulnerability, action windows, or objective outcomes.
6. **No inferred authority.** Clip completion never confirms an action. The authoritative state response controls the presentation.
7. **No root-motion drift.** Gameplay locomotion and combat remain in-place unless a separate approved movement contract explicitly says otherwise.

## 3. Standard family anatomy

| Family member | Purpose | Required design note |
|---|---|---|
| Entry | Establish the new pose from a compatible prior pose | Entry conditions and acceptable source poses |
| Sustain / loop | Present a continuing approved state | Loop seam, posture range, and interruption response |
| Exit | Return to a neutral or next approved presentation | Valid destination states; no assumed gameplay result |
| Interrupt exit | Stop or redirect the current presentation | Must not finish the canceled action |
| Confirmed response | Acknowledge an authoritative result | Trigger only after the result is confirmed |
| Context variant | Adapt pose detail for a permitted context | Explicitly state that mechanics remain unchanged |

Not every family needs every member. Mark unnecessary members as not applicable rather than inventing a clip to fill a checklist.

## 4. Proposed clip-family map

### CF-01: Survivor locomotion continuity

**Purpose:** Keep ordinary movement presentation coherent across approved locomotion states.

Candidate members:
- Start from rest
- Forward sustain
- Lateral or diagonal sustain, if supported by the movement design
- Direction-change transition
- Stop to neutral
- Turn-in-place presentation, only where the movement model permits it
- Recovery to locomotion after a one-shot action

Compatibility rules:
- Feet and pelvis should not visibly teleport at the blend boundary.
- Torso anticipation must not imply a different movement direction from the authoritative movement.
- Stop presentation must not delay or alter actual player control.
- A direction-change clip must not add root displacement or visually suggest a faster turn than the movement system supplies.
- If the movement model does not expose a distinct direction-change state, do not invent one for animation.

### CF-02: Survivor condition presentation

**Purpose:** Provide readable acting variants for already-authorized condition states.

Candidate members:
- Neutral locomotion
- Effort accent
- Approved injury presentation
- Approved exhaustion presentation
- Return toward neutral

Compatibility rules:
- Condition state must come from the approved state source.
- The animation cannot diagnose, infer, or create a condition.
- Variants must preserve the same underlying movement authority unless a separate gameplay contract explicitly defines otherwise.
- UI or accessible text/icon remains responsible for essential state communication.
- Do not blend two mutually exclusive condition poses into an ambiguous hybrid.

### CF-03: Warden threat presentation

**Purpose:** Organize the approved threat telegraph, active, resolution, and recovery phases into a coherent family.

Candidate members:
- Ready / neutral
- Anticipation
- Active presentation
- Resolution
- Recovery
- Interrupted or superseded exit, if supported by the action contract

Compatibility rules:
- Each phase follows the authoritative action state and revision.
- No clip marker may apply damage, decide a hit, or confirm a counter.
- The active presentation must not visually extend reach beyond the approved hit region.
- Recovery cannot be mistaken for a fresh anticipation.
- A stale state update must not restart an older phase.

### CF-04: Approved objective interaction

**Purpose:** Present a confirmed interaction state without allowing the animation to determine progress or completion.

Candidate members:
- Approach-neutral pose, only if already part of the approved interaction flow
- Interaction entry
- Active hold / loop
- Interrupted or blocked exit
- Confirmed response after authoritative completion
- Return to the valid prior presentation

Compatibility rules:
- Contact pose must align with the approved prop placement and interaction point.
- Loop duration and clip end do not determine progress.
- Loss of interaction validity ends the active presentation.
- Completion response plays only after authoritative confirmation.
- No hand marker or animation event writes objective state.

### CF-05: Shared match-presentation transitions

**Purpose:** Keep character presentation coherent when the existing match-state contract changes.

Candidate members:
- Neutral-to-approved-state transition
- Approved-state-to-neutral transition
- Results presentation entry
- Results idle, if the product design calls for one
- Results exit or return, only where the existing flow defines it

Compatibility rules:
- Do not invent new match phases.
- Do not imply a win, loss, escape, rescue, or reward before the authoritative result.
- A late or repeated state notification must not replay a one-shot unnecessarily.
- UI remains the source of essential result information.

## 5. Blend compatibility classes

Use these classes when reviewing transitions. They are descriptive review categories, not engine settings.

| Class | Meaning | Typical use |
|---|---|---|
| **A: Pose-compatible** | Source and destination share similar body orientation and balance | Neutral to a compatible locomotion loop |
| **B: Directional transition** | Facing or limb direction changes in a deliberate authored bridge | Locomotion direction change |
| **C: Contact-bound** | A hand, foot, or body is associated with a fixed prop or surface | Objective interaction entry and exit |
| **D: Phase-bound** | Transition is valid only when an authoritative phase changes | Warden threat phases |
| **E: Interrupt-only** | Transition exists to abandon an active presentation safely | Canceled interaction or superseded action |
| **F: Confirmed-result** | Transition may play only after a confirmed result | Objective acknowledgement or results entry |

A transition may belong to more than one class. Record all applicable classes and the state prerequisites.

## 6. Blend review checklist

For every proposed transition, inspect:

- **Facing:** Does the character maintain a coherent orientation?
- **Balance:** Does weight shift plausibly between source and destination?
- **Feet:** Is there visible sliding, snapping, or unexplained foot locking?
- **Hands:** Does contact remain plausible, especially around props?
- **Torso:** Does the spine twist or lean abruptly?
- **Silhouette:** Does the blend briefly create an unintended or unreadable shape?
- **Timing:** Does the transition feel responsive without delaying the authoritative state?
- **Interruption:** Can the clip be abandoned without playing through a canceled action?
- **Replication:** Can a late or repeated state update cause a pop or stale one-shot restart?
- **Accessibility:** Does the state remain clear without optional effects or facial acting?

## 7. Variant authoring rules

A variant is justified only when it solves a clear presentation problem, such as:
- A different approved rig proportion.
- A different approved prop placement.
- A clearly defined presentation context already present in the product design.
- A readability issue that cannot be solved cleanly in the shared base clip.

Avoid variants that exist only to make a character appear stronger, faster, safer, more accurate, or more capable. Avoid cosmetic variants that change perceived reach or role recognition.

Each variant should document:
- Parent family and base clip.
- Intended context.
- Start and end pose relationship.
- Rig or proportion assumptions.
- Compatible transitions.
- Forbidden implications.
- Accessibility and small-screen review status.
- Revision and review evidence.

## 8. Naming and registry relationship

Use the project's established animation asset registry and naming standard when an asset identifier is assigned. This guide does not create asset IDs or declare any clip produced.

Suggested descriptive family labels for planning:
- Survivor_Locomotion_Continuity
- Survivor_Condition_Presentation
- Warden_Threat_Phases
- Objective_Interaction
- Match_Presentation_Transitions

These are planning labels only. Convert them to the approved registry convention before production.

## 9. Review scenarios

### Scenario A: Direction changes during locomotion

The movement state changes while a locomotion clip is playing. Review that the new presentation follows the validated movement snapshot, preserves control, and does not add root displacement. The previous direction must not linger in the torso or foot pose long enough to misrepresent current travel.

### Scenario B: Interaction is canceled during its loop

The interaction becomes invalid while the active hold is presenting. Review that the interrupt exit abandons the interaction immediately, does not play a completion flourish, and returns to the correct valid presentation.

### Scenario C: Warden action is superseded

A newer authoritative action revision replaces the prior one. Review that stale phase presentation does not resume and that the new phase begins from a compatible pose without suggesting an extra attack.

### Scenario D: Confirmed response arrives after a delay

The character remains in a neutral or valid waiting presentation until the authoritative response arrives. The confirmation clip must not be predicted from the end of the interaction loop.

### Scenario E: Rig variant uses different proportions

Review the same family across supported proportions. Preserve silhouette intent and contact alignment without stretching poses into misleading reach or changing mechanics.

## 10. Production handoff template

For each family, record:

- Family label:
- Approved state source:
- Intended character / rig:
- Base clips:
- Required transition members:
- Optional context variants:
- Blend compatibility classes:
- Entry prerequisites:
- Exit prerequisites:
- Interrupt behavior:
- Confirmed-result behavior:
- Root-motion status:
- Forbidden gameplay implications:
- Mobile / grayscale / reduced-effects review:
- Supported proportion coverage:
- Open owner decisions:
- Reviewer and evidence location:

## 11. Acceptance gate

A family is ready for implementation planning when:
- Every member maps to an approved presentation state or transition.
- Entry, sustain, exit, and interruption behavior are explicit where applicable.
- Blends preserve orientation, balance, and contact plausibility.
- No clip completion or marker is treated as gameplay authority.
- Variants do not imply changed mechanics.
- Root-motion and movement-authority boundaries are respected.
- Accessibility and supported-rig review requirements are recorded.
- Unresolved state or rig assumptions are clearly marked as owner decisions.

**Vault note:** This is a written production-design guide only. It does not claim that any animation clip has been authored, imported, tested, or implemented.

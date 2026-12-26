# AFTERLIFE Character Locomotion Pose and Transition Library

**Status:** Written animation-design reference  
**Scope:** Presentation poses and transitions for already-approved locomotion states  
**Authority:** Movement authority remains outside animation. This library does not define speed, acceleration, turning authority, traversal, collision, or movement mechanics.

## 1. Purpose

This library gives animators a shared vocabulary for the moments between moving and not moving: the first weight shift, a clean stop, a lateral adjustment, a direction change, and the return to idle.

The goal is readable, grounded character motion that supports the approved movement model without quietly changing it. Every pose must fit the movement actually supplied by the authoritative movement system.

## 2. Non-negotiable boundaries

- Locomotion state and movement parameters come from approved authoritative sources.
- Animation must not determine movement speed, acceleration, friction, turning rate, collision, stamina, injury, or action availability.
- Keep gameplay locomotion in-place. Do not use root motion unless a separate movement contract explicitly approves it.
- Do not use pose exaggeration to imply greater travel distance, reach, agility, or control than the movement model provides.
- Do not infer hidden threats, objectives, detection, or player intent from a character's gaze or acting.
- State changes and interruption must resolve to the newest valid presentation state.
- A locomotion pose is never a gameplay signal by itself.

## 3. Shared pose vocabulary

| Pose family | Description | Key readability test |
|---|---|---|
| Neutral idle | Balanced stance with subtle living motion | Does it remain calm and noncommittal? |
| Ready shift | Small weight transfer before movement is visible in the approved state | Does it avoid predicting an unconfirmed action? |
| Start | First visible locomotion pose | Does it match actual movement onset? |
| Travel loop | Repeating gait appropriate to current movement state | Does cadence match supplied movement? |
| Brake | Controlled transition toward a stop | Does it avoid implying extra stopping power? |
| Settle | Residual body motion after travel ends | Does it finish without sliding? |
| Turn | Body reorientation during an approved direction change | Does it avoid changing turning authority? |
| Lateral travel | Side-oriented gait where supported by the movement model | Is the direction unmistakable? |
| Diagonal travel | Blended orientation and gait for diagonal movement | Does it avoid looking faster or longer-striding? |
| Recovery to idle | Return from travel to neutral stance | Does it preserve balance and continuity? |

## 4. Neutral idle

### Pose construction
- Establish a stable base of support.
- Keep shoulders, hands, and head relaxed without becoming limp.
- Use restrained breathing and small posture corrections.
- Keep gaze behavior neutral. Do not direct attention toward hidden or unconfirmed gameplay elements.
- Avoid repetitive large motions that compete with nearby action.

### Transition in
- Blend from the last valid locomotion pose.
- Resolve foot placement without a visible snap.
- Avoid a celebratory or relieved gesture unless a separate confirmed state explicitly calls for it.

### Transition out
- Do not play a preparatory lunge before movement is authoritative.
- A subtle anticipation may be used only when it does not suggest a committed action before the state change.

## 5. Start and travel

### Start pose
The start pose should communicate that locomotion has begun, not that the character has gained extra acceleration.

- Let the first weight shift lead the visible gait.
- Keep the planted foot visually coherent.
- Avoid stretching the torso forward to manufacture speed.
- Match the supplied movement direction and current state.

### Travel loop
- Preserve a stable silhouette through the cycle.
- Keep foot contact believable at the actual movement cadence.
- Avoid foot sliding caused by a gait cadence that disagrees with supplied movement.
- Use restrained secondary motion in hands, clothing, and torso.
- Ensure the loop remains readable at reduced camera size.

### Cadence mismatch handling
If the supplied movement rate cannot be represented cleanly by the authored loop:
1. Flag the mismatch for animation and movement-owner review.
2. Prefer a neutral or less conspicuous presentation fallback if one is approved.
3. Do not alter movement parameters to fit the animation.
4. Do not conceal the mismatch with root displacement.

## 6. Stop, brake, and settle

### Brake pose
- Show a plausible redistribution of weight.
- Avoid a dramatic skid unless the approved movement model explicitly supports it.
- Do not imply stronger braking or traction than the movement system provides.
- Keep the character's feet within the actual movement outcome.

### Settle pose
- Resolve residual torso and arm motion.
- Let the final stance match the actual character position.
- Avoid a final foot shuffle that visually changes position.
- Return to the appropriate idle or next valid state.

### Stop transition review
- Does the animation stop when the authoritative movement state stops?
- Does it avoid continuing travel in place in a way that suggests movement?
- Does it avoid sliding after the character has stopped?
- Can a new valid movement state interrupt the settle cleanly?

## 7. Direction changes

### Forward-to-side
- Rotate the torso and hips in a coherent order.
- Keep foot placement consistent with the actual direction change.
- Avoid a planted-foot twist that looks painful or physically impossible.
- Do not add a pivot step that changes actual position.

### Side-to-forward
- Reorient the body without a sudden shoulder snap.
- Let the gait settle into the forward-facing cycle.
- Keep the transition short enough to remain responsive, while preserving pose clarity.

### Forward-to-reverse or reverse-to-forward
- Use only if the movement model supports both directions.
- Make the change legible through body orientation and gait, not through exaggerated backward reach.
- Avoid a turnaround flourish that could imply a temporary loss of control or extra turning time.

### Direction-change guardrail
The animation depicts the supplied direction. It does not decide when a direction change is allowed, how quickly it occurs, or whether movement is blocked.

## 8. Lateral and diagonal travel

### Lateral travel
- Keep the chest and hips oriented according to the approved locomotion presentation.
- Use a side-step silhouette that remains distinct from forward travel.
- Avoid crossing the legs so deeply that the gait appears unstable.
- Ensure the feet do not slide sideways during contact.

### Diagonal travel
- Blend orientation and stride without simply reusing the full forward gait.
- Preserve a believable base of support.
- Keep apparent stride length consistent with the actual movement.
- Review both diagonal directions. Do not assume one side mirrors perfectly on every rig.

### Small-screen test
At the smallest supported presentation size, a reviewer should still distinguish:
- Stationary idle
- Forward travel
- Lateral travel
- Diagonal travel
- Stopping
- Turning

If two states become visually indistinguishable, revise the silhouette before adding detail.

## 9. Role-specific performance

### Survivor presentation
- Favor readable balance and economical movement.
- Keep alertness in posture subtle and non-directional unless an approved state provides a specific cue.
- Do not let an idle glance imply threat detection.
- Do not imply injury, exhaustion, or impairment without a corresponding authoritative state.

### Warden presentation
- Favor deliberate weight placement and a distinct, controlled silhouette.
- Do not use locomotion to imply attack commitment or attack readiness unless the approved state explicitly communicates it.
- Keep travel gait separate from threat telegraphs.
- Do not make a heavy pose imply additional collision, reach, or force.

These are performance directions, not new character abilities or movement rules.

## 10. Layering and interruption

Locomotion is the base presentation layer. Any approved upper-body or secondary layer must preserve its ownership boundaries.

- Base locomotion follows the newest valid locomotion state.
- Approved upper-body presentation must not distort foot contact or conceal direction.
- Secondary motion must not change the apparent movement path.
- On interruption, discard stale transition intent and resolve toward the newest valid state.
- Do not let a one-shot start, stop, or turn animation replay because of duplicate or stale state updates.
- If a higher-priority approved action temporarily masks locomotion, the underlying locomotion state must remain sourced from its approved owner.

This section describes presentation composition only. It does not prescribe an engine-specific animation track implementation.

## 11. Review scenarios

| Scenario | Expected result | Failure to watch for |
|---|---|---|
| Idle to forward travel | Clean start aligned with actual movement | Premature anticipation |
| Forward travel to stop | Brake and settle at actual position | Foot slide or skid claim |
| Forward to lateral | Readable reorientation | Unapproved pivot displacement |
| Lateral to diagonal | Stable blended gait | Crossed or skating feet |
| Rapid direction update | Newest valid direction wins | Stale turn animation |
| Movement interrupted by approved action | Clean transition with no false travel | Loop continues after state change |
| Reduced-motion setting | Reduced secondary motion without losing state clarity | Essential cue disappears |
| Audio disabled | Locomotion remains visually understandable | Reliance on footstep sound |

## 12. Defect labels

- **LOCO-START-ANTICIPATION:** Motion appears committed before valid movement begins.
- **LOCO-CADENCE:** Gait cadence disagrees with supplied movement.
- **LOCO-FOOT-SLIDE:** Foot contact visibly drifts.
- **LOCO-STOP-OVERSHOOT:** Pose implies travel beyond the actual stopping position.
- **LOCO-TURN-CLAIM:** Animation implies unsupported turning authority.
- **LOCO-DIRECTION-AMBIGUITY:** Travel direction is unclear.
- **LOCO-STATE-STALE:** An obsolete locomotion transition continues after a newer state.
- **LOCO-ROLE-READ:** Performance unintentionally communicates a threat, injury, or ability state.
- **LOCO-SMALL-SCREEN:** State distinctions collapse at supported mobile scale.

## 13. Acceptance checklist

- [ ] Every pose maps to an already-approved locomotion state.
- [ ] Movement authority remains outside animation.
- [ ] No root displacement is introduced without a separately approved movement contract.
- [ ] Gait cadence is compatible with supplied movement.
- [ ] Starts, stops, turns, lateral travel, and diagonal travel are distinguishable.
- [ ] Feet remain visually grounded where contact is expected.
- [ ] New valid states interrupt stale transitions.
- [ ] Survivor and Warden performance remain distinct without inventing abilities.
- [ ] No gaze or pose reveals hidden gameplay information.
- [ ] Reduced-motion, mobile, grayscale, and audio-off reviews preserve essential readability.
- [ ] Unknown movement or rig requirements are marked for owner review.

## 14. Reusable review record

**Role / rig:** [approved role and rig]  
**Locomotion state:** [approved state]  
**Movement source:** [authoritative source reference]  
**Pose or transition:** [name]  
**Direction:** [supported direction]  
**Cadence compatibility:** [review result]  
**Foot-contact review:** [result]  
**Interruption scenario:** [result]  
**Small-screen review:** [result]  
**Accessibility review:** [result]  
**Defects:** [labels and severity]  
**Decision:** [pass, revise, blocked, not applicable]  
**Open owner inputs:** [list]

---

**Vault note:** This document is a written animation design specification only. No animation files, scripts, runtime systems, movement mechanics, or game assets were created or changed.

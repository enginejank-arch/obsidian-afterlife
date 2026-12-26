# AFTERLIFE Animation Framing and Screen-Readability Review Standard

**Status:** Design guidance for review and future production  
**Scope:** Character-animation framing, silhouette visibility, and shot readability  
**Authority:** This document defines presentation review criteria only. It does not authorize a camera system, camera-control change, gameplay mechanic, or animation implementation.

## 1. Purpose

An animation can be well posed and still fail on screen. The character may be cropped, blend into a noisy background, hide the important hand contact, or become unreadable on a small display. This standard gives reviewers a repeatable way to judge whether an animation remains understandable in the actual play view.

The target is not cinematic beauty at the expense of play. The target is clear character performance that preserves player awareness, threat readability, and control.

## 2. Non-negotiable boundaries

- Existing camera behavior and player control remain authoritative. This document does not propose camera locks, forced zooms, shakes, cuts, pans, or camera-relative gameplay.
- Animation must not alter movement speed, turning response, collision, reach, hit regions, damage, stun, invulnerability, action windows, or objective outcomes.
- No animation may imply a threat, safe area, objective state, rescue, escape, or completion that the authoritative game state has not confirmed.
- Screen composition is a review lens, not a new source of gameplay information.
- Do not hide nearby hazards, teammates, interactables, exits, or the player's direction of travel to make a pose look more dramatic.
- Root motion remains disabled for gameplay locomotion and combat unless a separate movement contract explicitly approves an exception.

## 3. Five framing checks

### F1. Silhouette separation

**Question:** Can a viewer identify the character's overall pose against the current background?

Review:
- Head, shoulders, arms, torso, and legs should not collapse into one unreadable mass during key poses.
- Important limb shapes should remain distinguishable at the smallest supported gameplay presentation size.
- Avoid relying on a bright outline or a single color contrast that may fail in grayscale or for color-vision differences.
- Test against both visually quiet and visually busy map backgrounds.

**Failure examples:** A Warden's committed pose merges with dark foliage; a Survivor's crouched profile disappears against debris; an arm that communicates effort is hidden behind the torso.

### F2. Action-point visibility

**Question:** Is the important contact or gesture visible without implying a gameplay result?

Review:
- For an approved objective interaction, the hand-to-object relationship should be legible where the view naturally permits.
- For a threat telegraph, the body shape should communicate the authored pose without requiring a close-up.
- For a confirmed interaction acknowledgement, the pose may reinforce the response but must not replace UI or authoritative state.
- Do not exaggerate reach or contact distance to improve the composition.

**Failure examples:** The hand passes behind the prop; the body obscures the interaction point; a flourish makes a non-damaging action appear to connect.

### F3. Gameplay-space preservation

**Question:** Does the animation leave essential surrounding information visible?

Review:
- Head and upper-body motion should not repeatedly occupy the same screen region as critical UI.
- Large gestures should not obscure nearby characters or important environmental context for a sustained period.
- Particles, cloth, hair, and accessories must not create a false silhouette that resembles another character or threat.
- Avoid animation-driven camera obstruction. If the camera naturally produces a poor view, record the issue for the camera owner rather than solving it through unauthorized camera behavior.

### F4. Direction and orientation

**Question:** Can the viewer still understand the character's facing and travel direction?

Review:
- Torso, head, and foot orientation should remain coherent through starts, stops, and direction changes.
- Do not let secondary motion continue in a way that suggests the character is facing or moving in a different direction.
- A turn-in-place pose must not imply actual displacement.
- Animation must not visually suggest a faster turn, longer stride, or greater movement authority than the movement system provides.

### F5. Small-screen durability

**Question:** Does the key pose survive reduced screen size and mobile viewing conditions?

Review:
- Check a representative small-screen capture, not only a full-size editor viewport.
- Prioritize silhouette and broad pose changes over tiny facial or finger details.
- Essential state meaning must remain available through approved UI or other accessible channels; never rely on facial animation, hue, or subtle motion alone.
- Check reduced-motion and reduced-effects presentation. Removing optional effects must not make the character state ambiguous.

## 4. Role-specific framing notes

### Warden

- The threat silhouette should be readable without a forced close-up.
- Anticipation, active, resolution, and recovery must remain visually distinct in the natural gameplay view.
- A telegraph must not be concealed by an environmental effect, accessory swing, or camera composition.
- Do not use a camera shake or dramatic framing to compensate for a weak pose.
- The recovery pose should read as recovery, not as a new attack cue.

### Survivor

- Locomotion should preserve awareness of direction and nearby space.
- Effort, injury, or exhaustion acting must not imply a mechanical penalty or status that has not been confirmed by the game.
- Objective hand contact should be readable without hiding nearby hazards or teammates.
- Any approved rescue or team-interaction animation remains conditional on the relevant mechanic being explicitly established.

### Shared and environmental presentation

- Environmental motion must not cover a character's key silhouette at a critical moment.
- Lighting and particles must not become false state indicators.
- Background motion should remain subordinate to characters and approved gameplay cues.
- Facial acting is optional flavor. Essential gameplay meaning must never depend on it.

## 5. Review capture set

Capture each candidate animation in the following views where the existing camera and test setup naturally allow them. Do not add a new camera mode solely for this review.

| Capture | What it reveals | Pass condition |
|---|---|---|
| Normal gameplay view | Actual in-play readability | Main pose and action remain understandable |
| Busy background | Silhouette separation | Character does not merge with map detail |
| Quiet background | Over-reliance on effects | Pose reads without decorative support |
| Small-screen scale | Mobile durability | Main action remains identifiable |
| Grayscale | Contrast independence | Shape and timing carry the read |
| Effects-reduced view | Dependency on particles or secondary motion | Core pose remains clear |
| Interrupted state | Recovery and cancellation clarity | No misleading continuation or false completion |

A capture is evidence of presentation only. It does not establish server correctness, gameplay balance, or implementation approval.

## 6. Review sequence

1. **Thumbnail pass:** Reduce the capture until the character is small. Identify the pose from silhouette alone.
2. **Normal-speed pass:** Watch once at intended playback speed. State what action appears to occur.
3. **Contact pass:** Inspect the relevant hand, foot, prop, or body contact without assuming the clip's intended meaning.
4. **Context pass:** Check nearby characters, hazards, objectives, exits, and UI.
5. **Accessibility pass:** Repeat in grayscale, small-screen scale, and reduced-effects presentation.
6. **Interruption pass:** Confirm that a canceled or superseded animation does not visually claim that an action completed.
7. **Fairness pass:** Compare the visual impression with the approved state and movement contract. Flag any apparent extra reach, speed, safety, or action commitment.

## 7. Defect labels

Use these labels in review notes:

- **FRAME-SILHOUETTE:** Key pose merges with character or background.
- **FRAME-CONTACT:** Important contact point is hidden or misleading.
- **FRAME-CONTEXT:** Character motion obscures relevant gameplay space.
- **FRAME-DIRECTION:** Facing or travel direction becomes ambiguous.
- **FRAME-MOBILE:** Pose fails at small-screen scale.
- **FRAME-EFFECT-DEPENDENCY:** Readability collapses when optional effects are removed.
- **FRAME-STATE-MISMATCH:** Presentation implies an unconfirmed state or outcome.
- **FRAME-FAIRNESS:** Visual motion suggests extra reach, speed, protection, or commitment.

Each defect report should include the clip identifier if one exists, the affected moment or state, the capture condition, the observed ambiguity, and the smallest proposed presentation correction. Do not invent an asset ID when none has been assigned.

## 8. Acceptance gate

A candidate passes this review when:
- The primary pose reads in the normal gameplay view.
- The key silhouette survives a busy background and small-screen review.
- Important contact is visible without exaggerating gameplay reach.
- Nearby gameplay context remains legible.
- Direction and orientation remain coherent.
- Optional effects can be reduced without losing essential meaning.
- Interrupted or superseded presentation does not imply completion.
- No camera behavior or gameplay authority has been changed to obtain the result.

A failure should return to pose, timing, or secondary-motion review before any camera-system proposal is considered.

## 9. Open production inputs

The following must be supplied by the relevant project owner before this standard is converted into implementation requirements:
- Supported avatar proportions and rig variants.
- Target gameplay camera views and smallest supported display scale.
- Approved UI safe areas and platform-specific layout constraints.
- The authoritative list of character states and permitted transitions.
- Existing capture/test environments and the owner responsible for camera issues.

Until those inputs exist, this document remains a review standard, not an implementation ticket.

## 10. Reviewer worksheet

For each clip, record:

- Clip name or provisional description:
- Character role:
- Authored state and transition:
- Key pose or action point:
- Normal-view result:
- Busy-background result:
- Small-screen result:
- Grayscale / reduced-effects result:
- Context obstruction observed:
- State or fairness mismatch observed:
- Defect labels:
- Required revision:
- Reviewer and review date:

---

**Vault note:** Written animation-framing guidance only. No animation files, image assets, runtime code, camera changes, or gameplay behavior were created or approved.

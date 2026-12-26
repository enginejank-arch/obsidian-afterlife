# AFTERLIFE Animation Contact Choreography Atlas

**Status:** Written animation-design reference  
**Scope:** Character-to-prop and character-to-surface contact for already-approved interactions  
**Authority:** This atlas describes presentation choreography only. It does not create or approve interactions, props, traversal, rescue, combat, or other gameplay mechanics.

## 1. Purpose

Contact is where animation most easily gives away its seams. A hand that misses a panel, a foot that slides across a floor, or a body that appears to push an immovable object can make an otherwise polished sequence feel false.

This atlas establishes a consistent way to plan and review contact for interactions that already exist in the approved project design. Its central rule is simple: the animation may depict an authorized contact, but it cannot authorize the action or determine its result.

## 2. Hard boundaries

- Only choreograph interactions and props already approved by the project.
- The authoritative interaction state determines whether contact presentation may begin or continue.
- Animation does not determine progress, completion, damage, hit confirmation, counters, extraction, rescue, healing, or rewards.
- Contact markers may synchronize presentation-only sounds or effects. They must never write gameplay state.
- Do not move a character, prop, hit region, or interaction point to make an animation appear to connect.
- Do not imply extra reach, force, leverage, movement speed, protection, or capability.
- Gameplay locomotion and combat remain in-place unless a separate approved movement contract explicitly permits otherwise.
- If the exact prop geometry or interaction anchor is unknown, record the choreography as blocked pending owner input.

## 3. Contact vocabulary

| Term | Meaning | Review question |
|---|---|---|
| Contact target | Approved surface or prop area the character appears to touch | Is this target part of the existing interaction design? |
| Contact pose | The pose at the moment of apparent touch | Does the hand, foot, or body align plausibly? |
| Approach pose | Valid presentation immediately before contact | Does it preserve player control and space awareness? |
| Sustain pose | Repeated or held contact during an approved active state | Does contact remain stable without implying progress? |
| Release pose | Presentation after contact ends | Does the character separate cleanly? |
| Contact window | Authored presentation interval around apparent touch | Is it independent of gameplay success or timing authority? |
| Contact offset | Visual alignment adjustment for a supported rig or prop variant | Does it preserve the approved interaction point? |

These terms describe animation review, not new runtime systems.

## 4. Contact planning sheet

Before authoring a contact sequence, record:

- Existing approved interaction:
- Character role and rig:
- Approved prop or surface:
- Source of interaction validity:
- Contact target description:
- Expected body orientation:
- Hand / foot / body used:
- Approach pose:
- Contact pose:
- Sustain requirement:
- Release pose:
- Interruption behavior:
- Supported prop variants:
- Supported avatar proportions:
- Unknown geometry or owner decisions:

Do not fill unknown fields with invented dimensions or assumptions.

## 5. Hand contact studies

### H1. Flat-surface touch

**Use only when:** An approved interaction explicitly requires a hand to touch a flat surface.

Pose notes:
- Align the palm and fingers to the intended surface plane.
- Avoid wrist angles that visibly bend through the surface.
- Keep the elbow and shoulder relationship plausible for the character's proportions.
- Avoid sliding the hand along the surface unless that motion is part of the approved interaction.
- Keep the torso from leaning so far that the pose implies unapproved movement or reach.

Review:
- Does the palm appear to meet the intended surface?
- Does the wrist remain coherent across the supported rig?
- Does the hand remain stable during a sustained hold?
- Does interruption release the hand without a false completion gesture?

### H2. Button or small control contact

**Use only when:** The existing prop design contains an approved small control.

Pose notes:
- Make the intended fingertip or hand contact legible at normal gameplay scale.
- Do not exaggerate finger travel or control movement.
- Avoid implying that the control has activated before authoritative confirmation.
- If fine finger detail is not visible on mobile, the broader arm and body pose should still communicate interaction.

Review:
- Is the contact point visually aligned?
- Does the animation avoid suggesting an unapproved sequence of multiple inputs?
- Does a blocked interaction stop without a success flourish?

### H3. Two-hand contact

**Use only when:** The approved interaction requires both hands.

Pose notes:
- Establish a clear primary and secondary hand relationship.
- Avoid mirrored hands intersecting the prop or each other.
- Keep shoulder tension and torso balance consistent with the actual pose.
- Do not imply greater lifting, pushing, or pulling force than the interaction design establishes.

Review:
- Are both hands independently readable?
- Does one hand drift while the other remains planted?
- Does the pose remain plausible across supported avatar proportions?

## 6. Foot and body contact studies

### F1. Stable foot plant

- Keep the foot visually grounded during a stationary contact pose.
- Avoid toe or heel penetration through the floor.
- Do not let a planted foot slide during a held interaction.
- Do not add root displacement to compensate for a poor plant.

### F2. Kneeling or lowered contact

**Use only when:** The approved interaction already calls for a lowered body posture.

- Preserve a coherent path into and out of the lower pose.
- Avoid knee penetration or sudden pelvis height changes.
- Keep the head and upper body from hiding essential nearby context.
- Do not imply injury, exhaustion, or vulnerability unless the authoritative state supports that interpretation.

### B1. Body-to-surface proximity

**Use only when:** An existing approved animation includes a character leaning or bracing against a surface.

- Keep apparent contact consistent with the surface plane.
- Avoid body clipping and implausible shoulder or hip intersections.
- Do not make a decorative lean appear to block a passage or create cover.
- Do not imply the surface is an interactable or safe zone unless the game state says so.

## 7. Prop-specific choreography template

For each approved prop interaction, describe the sequence in neutral presentation terms:

| Beat | Choreography question | Guardrail |
|---|---|---|
| Ready | What valid pose precedes contact? | No assumed interaction permission |
| Align | How does the character orient toward the target? | No movement or reach change |
| Contact | Which body part appears to touch which area? | No gameplay effect from the contact |
| Sustain | Is contact held or repeated? | No progress inferred from loop duration |
| Release | How does the character separate? | Must respond to interruption |
| Acknowledge | Is a response appropriate after confirmation? | Only after authoritative confirmation |

Not every interaction needs all beats. Omit beats that do not exist in the approved design.

## 8. Interruption and state changes

Contact choreography must be designed around cancellation, not just successful completion.

### Interruption before contact
- Abandon the approach pose.
- Do not continue toward the prop after the interaction becomes invalid.
- Return to the current valid character presentation.

### Interruption during contact
- Release the contact pose cleanly.
- Do not play a completion gesture.
- Do not leave the hand or foot visually attached to the prop.
- Do not create an effect that implies activation.

### Interruption during release
- Resolve toward the newest valid presentation.
- Do not replay the contact or acknowledgement beat.
- Avoid a pose pop that suggests the interaction restarted.

### Confirmed completion
- An acknowledgement may play only after the authoritative result is received.
- The acknowledgement is presentation, not proof or source of completion.
- Repeated or stale notifications must not cause duplicate one-shots.

## 9. Rig and prop variation

Contact poses often fail when a character's proportions or a prop's approved variant changes.

Review:
- Arm length and shoulder width.
- Hand size and wrist orientation.
- Torso depth and hip placement.
- Leg length and foot size.
- Prop surface orientation and contact target location.
- Whether the supported variant changes the visible approach angle.

Use authored pose adjustments only where they preserve the same approved contact target and gameplay meaning. If a variant cannot be supported without changing apparent reach or capability, flag it for owner review rather than silently stretching the pose.

## 10. Contact failure catalogue

- **CONTACT-MISS:** Hand, foot, or body visibly fails to meet the intended target.
- **CONTACT-PENETRATION:** Character intersects the prop or surface.
- **CONTACT-SLIDE:** A held contact point drifts visibly.
- **CONTACT-REACH-CLAIM:** Pose implies more reach than the approved interaction.
- **CONTACT-FORCE-CLAIM:** Pose implies unapproved pushing, lifting, or pulling capability.
- **CONTACT-STATE-MISMATCH:** Contact continues after validity is lost.
- **CONTACT-FALSE-ACTIVATION:** Presentation implies a prop activated without authoritative confirmation.
- **CONTACT-RIG-VARIANT:** Contact fails on a supported proportion.
- **CONTACT-CONTEXT-BLOCK:** Body placement obscures nearby gameplay context.

Each report should identify the clip or provisional description, the affected beat, the target, the capture condition, and the observed issue.

## 11. Review and acceptance

A contact sequence is ready for production planning when:
- Its interaction is already approved.
- The contact target and prop geometry are known.
- Approach, contact, sustain, release, and interruption are specified where applicable.
- Contact remains plausible across supported rigs and prop variants.
- No pose implies extra reach, force, movement, or gameplay authority.
- Contact markers are presentation-only.
- The sequence does not obscure essential gameplay context.
- Small-screen and reduced-effects readability have been reviewed.
- Missing inputs are explicitly marked as blocked.

## 12. Example review record

**Interaction:** [approved interaction name]  
**Character / rig:** [role and rig]  
**Prop / surface:** [approved prop]  
**Contact target:** [known target description]  
**Contact body part:** [hand, foot, or body]  
**Approach pose:** [description]  
**Contact pose:** [description]  
**Sustain:** [description or not applicable]  
**Release:** [description]  
**Interruption:** [expected behavior]  
**Rig / prop variants:** [coverage]  
**Review captures:** [evidence references]  
**Defects:** [labels and severity]  
**Decision:** [pass, revise, blocked, not applicable]  
**Open owner inputs:** [list]

---

**Vault note:** This is a written contact-choreography reference only. No animation files, prop assets, scripts, interaction mechanics, or runtime behavior were created or changed.

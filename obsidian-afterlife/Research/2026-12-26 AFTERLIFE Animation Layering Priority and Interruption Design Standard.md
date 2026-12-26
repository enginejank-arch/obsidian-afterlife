# AFTERLIFE Animation Layering, Priority, and Interruption Design Standard

**Status:** Written animation-design reference  
**Scope:** Presentation-layer ownership and composition for already-approved character states  
**Authority:** This is an engine-agnostic design standard, not an implementation specification. It does not create gameplay states, actions, or mechanics.

## 1. Purpose

A character may need to locomote, perform an approved interaction, communicate a confirmed state, and carry subtle secondary motion at the same time. Without clear ownership, those layers compete: feet slide, hands drift, an obsolete one-shot continues, or decorative motion hides the action that matters.

This standard defines a predictable presentation hierarchy. Each layer has a narrow job, a clear owner, and explicit rules for what happens when a newer valid state arrives.

## 2. Authority before layering

Animation presentation consumes state. It does not create or validate gameplay state.

- The authoritative game state determines which gameplay actions and conditions are valid.
- Client presentation uses validated, revisioned state snapshots and approved local locomotion inputs.
- Animation does not determine damage, hit confirmation, counters, interaction progress, completion, extraction, rescue, rewards, or action availability.
- Presentation markers may synchronize cosmetic sound or effects only.
- No layer may modify hitboxes, reach, damage, stun, invulnerability, movement speed, or action windows.
- Root motion remains disabled for gameplay locomotion and combat unless separately approved by a movement contract.
- When inputs conflict or are stale, presentation resolves to the newest valid state rather than inventing a transition.

## 3. Layer ownership model

| Layer | Responsibility | Must not do |
|---|---|---|
| Base locomotion | Idle, travel, stop, and direction presentation from approved movement state | Change movement or collision |
| Approved action presentation | Show an already-authorized action or interaction | Start, validate, or complete gameplay |
| Condition presentation | Reflect an authoritative condition that has been approved for visual expression | Diagnose or infer a condition |
| Additive body detail | Subtle breathing, weight settling, and small pose refinement | Change the core silhouette or action meaning |
| Accessory and cloth motion | Secondary response of clothing and approved accessories | Obscure contact or imply a new ability |
| Facial presentation | Optional emotional nuance | Carry essential gameplay information |
| Environmental presentation | State-driven ambience and cosmetic response | Signal false hazards, routes, safe zones, or objectives |

This is a conceptual ownership model. It does not prescribe a particular engine track, controller, or runtime architecture.

## 4. Priority principles

Use these principles when approved presentation layers overlap:

1. **Validity outranks visual polish.** An invalid or obsolete action presentation must end even if its transition is less elegant.
2. **Current state outranks stale one-shots.** A newer valid state supersedes an older transition.
3. **Action clarity outranks decoration.** Secondary motion must not hide hands, feet, contact points, or essential silhouettes.
4. **Locomotion truth outranks pose preference.** The base presentation must remain consistent with actual movement.
5. **Accessibility outranks flourish.** Optional motion and effects may be reduced without removing essential state readability.
6. **No gameplay inference.** A visual layer cannot imply a result that has not been authoritatively confirmed.

Do not assign invented numeric priorities here. Exact implementation priority values require an approved client architecture and animation-controller design.

## 5. Composition rules

### Base locomotion plus upper-body presentation
- Preserve the actual locomotion direction and foot contact.
- Upper-body posing must not create a false reach or change apparent movement capability.
- Avoid torso twists that make the character appear to travel in a different direction from the supplied movement state.
- If the approved action requires a full-body pose, use the action's authored presentation while retaining the correct underlying state ownership.

### Action presentation plus condition presentation
- The action remains visible only while its authoritative validity persists.
- Condition overlays must not conceal the action's contact point or falsely suggest an interruption.
- If a condition changes the approved action's availability, the authoritative state decides the result. Animation only reflects that result.

### Additive detail plus any primary layer
- Keep additive amplitude restrained.
- Avoid additive motion at contact-critical joints when it creates visible prop penetration or hand drift.
- Disable or reduce nonessential additive detail under reduced-motion settings.
- Additive detail must not change the meaning of a threat telegraph or action pose.

### Accessories and cloth
- Keep accessory motion secondary to the character silhouette.
- Prevent clipping that looks like a gameplay hit or collision.
- Do not animate straps, tools, or carried objects in a way that suggests they can be used unless that use is approved.
- Avoid excessive motion that competes with small-screen readability.

### Facial presentation
- Facial animation is optional polish.
- No objective, threat, detection, injury, or action availability may be communicated exclusively through facial expression.
- Facial changes must not be treated as a replicated gameplay event.

## 6. Interruption contract

Every one-shot or layered presentation needs a defined exit path.

### New state arrives before a layer begins
- Do not start the obsolete layer.
- Resolve directly toward the newest valid presentation.

### New state arrives during a layer
- End or blend out the obsolete layer according to its authored safe exit.
- Do not preserve a dramatic pose at the expense of state correctness.
- Avoid replaying the old layer when the same stale update is received again.

### New state arrives during blend-out
- Re-evaluate against the newest valid state.
- Do not queue obsolete transitions merely to finish a visual sequence.
- Prefer a stable, readable transition over a chain of abandoned poses.

### Source data is stale or invalid
- Do not invent a gameplay state from the current animation pose.
- Use the architecture-approved presentation fallback.
- Mark missing fallback behavior as an owner decision, not an animator assumption.

## 7. Layer-specific failure modes

| Defect | Description | Review label |
|---|---|---|
| Locomotion masking | Upper-body layer obscures travel direction or foot placement | LAYER-LOCOMOTION-MASK |
| Contact drift | Additive motion moves a hand away from an approved contact target | LAYER-CONTACT-DRIFT |
| Stale one-shot | Obsolete action continues after a newer state | LAYER-STALE-ONESHOT |
| Priority inversion | Decorative motion dominates essential action presentation | LAYER-PRIORITY-INVERSION |
| False state cue | Layer implies an unconfirmed result or condition | LAYER-FALSE-CUE |
| Silhouette collision | Accessory or cloth motion obscures character readability | LAYER-SILHOUETTE |
| Facial dependency | Essential information exists only in facial presentation | LAYER-FACE-DEPENDENCY |
| Reduced-motion loss | Essential state distinction disappears when optional motion is reduced | LAYER-REDUCED-MOTION |
| Duplicate trigger | Repeated state notification replays a one-shot | LAYER-DUPLICATE-TRIGGER |

## 8. Recommended review combinations

Review each approved character family in combinations rather than inspecting clips only in isolation.

| Combination | What to inspect |
|---|---|
| Idle + additive breathing | Stable silhouette and restrained amplitude |
| Travel + upper-body turn | Direction and foot-contact consistency |
| Travel + accessory motion | No silhouette confusion or apparent collision |
| Approved interaction + contact detail | Contact point remains stable |
| Approved action + condition overlay | No false action validity or interruption |
| Action interruption + locomotion return | No stale pose or foot slide |
| Any primary layer + reduced motion | Essential state remains clear |
| Any primary layer + audio off | Visual meaning remains sufficient |

## 9. Authoring handoff record

**Character / rig:** [approved role and rig]  
**Primary state source:** [approved state reference]  
**Base locomotion family:** [clip or design reference]  
**Action layer:** [approved action or not applicable]  
**Condition layer:** [approved condition or not applicable]  
**Additive layers:** [list]  
**Accessory layers:** [list]  
**Facial layer:** [optional / not applicable]  
**Interruption exits:** [per layer]  
**Reduced-motion behavior:** [description]  
**Known conflicts:** [list]  
**Owner decisions required:** [list]

## 10. Acceptance checklist

- [ ] Each layer has one clearly defined presentation responsibility.
- [ ] Gameplay authority remains outside animation.
- [ ] Base locomotion remains consistent with approved movement.
- [ ] Approved action layers end when their validity ends.
- [ ] Newer valid state supersedes stale one-shots.
- [ ] Additive motion does not alter contact, reach, or silhouette meaning.
- [ ] Accessories do not imply unapproved abilities or collisions.
- [ ] Facial presentation is never essential for gameplay understanding.
- [ ] Reduced-motion settings preserve essential state readability.
- [ ] Duplicate or stale updates do not replay obsolete presentation.
- [ ] Missing architecture behavior is explicitly marked for owner review.

## 11. Open implementation inputs

The following require approved project-owner or engineering decisions before implementation:
- Exact animation controller and track architecture.
- Concrete priority values and blending behavior.
- State snapshot schema and revision semantics.
- Supported rig and avatar variation list.
- Approved action-layer inventory.
- Approved condition-layer inventory.
- Presentation fallback for missing or invalid state.
- Platform-specific performance budgets.

Until those inputs exist, this document remains a design reference and must not be treated as evidence of runtime implementation.

---

**Vault note:** Written animation architecture guidance only. No scripts, controller code, animation assets, gameplay mechanics, or runtime behavior were created or changed.

# AFTERLIFE Character Acting Library: Nonverbal Beats and Emotional Readability

**Date:** 2026-12-26  
**Status:** Creative animation briefs for future review  
**Scope:** Character performance, body language, and optional facial/upper-body acting  
**Implementation status:** Design only. No animation assets, rigs, scripts, or runtime behavior are created by this document.

---

## 1. Creative goal

Give AFTERLIFE characters memorable performance through a small number of deliberate, readable acting choices. The goal is not constant motion or exaggerated theatricality. It is controlled contrast: stillness, attention, commitment, strain, and release.

Character acting is a presentation layer. It must not invent character abilities, determine gameplay state, reveal hidden information, or imply a mechanical outcome that has not been validated by the game.

**Production principle:** If an acting beat does not improve character identity, emotional clarity, or pose readability, remove it.

## 2. Performance rules

1. **Gameplay state leads.** Acting responds to approved character state and context. It never decides that state.
2. **Silhouette before expression.** The body pose must communicate the important beat even when facial detail is unavailable.
3. **Subtlety is optional, clarity is not.** Eye, brow, mouth, and finger detail may enrich a close view but cannot carry essential gameplay information.
4. **No false vulnerability or invulnerability.** A facial or body reaction must not imply stun, damage, immunity, control loss, or recovery unless the corresponding state is validated.
5. **No hidden-information acting.** Characters must not look, flinch, or react toward off-screen threats or objectives unless that information is intentionally and fairly available.
6. **Interrupt cleanly.** When the source state changes, obsolete acting must yield to the latest valid state.
7. **Respect accessibility.** The performance must remain understandable without color, audio, subtle facial detail, or optional effects.
8. **Respect rig limits.** Facial controls, eye rigs, finger rigs, and accessory systems are unknown until confirmed. Use **TBD** rather than assuming them.

## 3. Acting vocabulary

| Term | Meaning | Use |
|---|---|---|
| Attention shift | Head or upper torso settles toward an already visible focus | Establish intent |
| Held stillness | Deliberate reduction of unnecessary movement | Build tension |
| Weight preparation | Small balance adjustment before an approved action | Support commitment |
| Effort accent | Brief, restrained tension through torso or shoulders | Add physical credibility |
| Release | Body tension eases after an action or state transition | Communicate resolution |
| Guarded posture | Compact silhouette with controlled movement | Character-specific stance |
| Open posture | Less guarded body shape | Neutral or approved social presentation |
| Micro-expression | Optional small facial change | Close-range character nuance |

These terms describe authored performance. They are not gameplay events or state identifiers.

## 4. Warden performance studies

### ACT-WD-01: The Listening Stillness

**Intent:** Make the Warden feel deliberate and observant without granting information or implying target detection.

**Performance**
- Begin from the approved idle pose.
- Reduce unnecessary secondary movement.
- Allow a small head or upper-torso adjustment only if it is part of an approved visible-facing behavior.
- Hold the pose briefly, then return through a natural settle.

**Read:** Calm, controlled, unsettling.

**Guardrails**
- Do not rotate toward hidden players or unseen objectives.
- Do not trigger from proximity, line-of-sight, or detection logic unless an independently approved design explicitly defines that presentation.
- Do not add a sound cue that implies a detection event.
- Keep the pose readable in silhouette without facial detail.

### ACT-WD-02: Committed Intent

**Intent:** Give approved threat actions a strong character performance while preserving the existing telegraph.

**Performance**
- Use the already approved anticipation pose as the foundation.
- Let torso and shoulder alignment establish the action direction.
- Keep the active silhouette stable and unmistakable.
- Release tension through the approved recovery pose.

**Guardrails**
- Do not extend or shorten the authoritative action window.
- Do not add a second feint, delayed strike, or follow-up attack.
- Do not let a facial expression substitute for the visible threat pose.
- On cancellation, do not complete the old action's flourish.

### ACT-WD-03: Quiet Recovery

**Intent:** Give the end of an approved action a composed, character-specific finish.

**Performance**
- Return from the action pose without a celebratory flourish.
- Let the upper body settle after the primary movement.
- Restore the approved neutral stance.

**Guardrails**
- Recovery animation must match the existing action-state contract.
- It must not imply the Warden is unable to act beyond the authoritative recovery state.
- It must not create a new stun, vulnerability, or invulnerability window.

## 5. Survivor performance studies

### ACT-SV-01: Alert Neutral

**Intent:** Make the Survivor feel present and responsive without suggesting that the character has detected a hidden threat.

**Performance**
- Keep the base silhouette relaxed but ready.
- Use small, irregular breathing or posture variation only if supported by the rig and approved animation style.
- Keep head orientation consistent with ordinary visible-facing behavior.
- Return to a stable neutral pose without a conspicuous loop seam.

**Guardrails**
- No automatic gaze toward hidden threats, exits, objectives, or teammates.
- No repeated startled reactions that create false threat warnings.
- Idle motion must not look like player movement from gameplay camera distance.

### ACT-SV-02: Effort Under Pressure

**Intent:** Add physical credibility to an already approved exertion or condition state.

**Performance**
- Let torso posture and shoulder tension carry the primary read.
- Use restrained secondary motion to support the approved locomotion or action.
- Keep the movement path and foot placement governed by the existing movement contract.
- Transition back to the currently valid locomotion or neutral state.

**Guardrails**
- Do not invent injury levels, stamina behavior, speed penalties, or control restrictions.
- Do not use exaggerated stumbling unless the corresponding condition and behavior are approved.
- Do not allow acting to change movement speed, acceleration, hit region, or action timing.

### ACT-SV-03: Regaining Composure

**Intent:** Create a readable emotional release after an approved stressful action or state.

**Performance**
- Ease shoulder and torso tension.
- Allow a brief settling breath if supported by the rig.
- Return to the approved neutral or locomotion presentation.

**Guardrails**
- This beat does not mean the character is healed, safe, rescued, or immune.
- It must not play after an interruption that invalidates its source action.
- Do not make it a required gameplay cue.

## 6. Shared nonverbal moments

These are optional character moments, not new interactions or mechanics.

### ACT-SH-01: Shared Attention

Two or more characters briefly orient toward a mutually visible, already established focal point.

- Only use when the focus is intentionally visible to all participating characters.
- Do not reveal hidden objectives or threats.
- Avoid synchronized robotic head snaps.
- If the focus is no longer valid, return to neutral without a completion flourish.

### ACT-SH-02: Brief Acknowledgment

A small head or upper-body acknowledgment may support an already approved social or lobby presentation.

- No new team command, ping, buff, or gameplay meaning.
- Must remain understandable without facial animation.
- Do not use in active gameplay if it could be mistaken for a combat or threat response.

### ACT-SH-03: Results Presence

A restrained post-match pose may support an already approved results presentation.

- Use only after the relevant match state is validated.
- Avoid assigning victory, defeat, rescue, or extraction meaning to a pose unless the results state explicitly supports it.
- Keep the pose readable and non-disruptive on mobile screens.
- Do not imply rewards or progression not confirmed by the UI.

## 7. Facial performance: optional layer

Facial animation is a bonus layer, not a dependency.

Potential controls, if the approved rig supports them:
- eye focus and blink;
- brow tension;
- mouth tension or neutral release;
- subtle jaw or cheek changes.

Rules:
- Avoid extreme expressions that undermine the established art direction.
- Avoid continuous eye darting or rapid blinking loops.
- Do not rely on facial expression to communicate damage, detection, danger, interaction completion, or match outcome.
- If facial controls are unavailable, the body performance must still read.
- Avoid adding new facial rig requirements without an owner decision.

**Rig status:** TBD. No facial control scheme is assumed.

## 8. Timing and variation principles

Exact durations are not specified here. They must be set during animation authoring against approved state timing and device readability.

Use these qualitative rules:
- **Stillness:** long enough to read, short enough not to resemble a frozen or disconnected character.
- **Attention shift:** deliberate and restrained, never a sudden hidden-information reveal.
- **Effort accent:** brief and subordinate to the main action.
- **Release:** smooth, but never allowed to delay a higher-priority state.
- **Idle variation:** sparse and non-repeating in obvious short cycles.

Variation must not create different gameplay outcomes or obscure replicated state. If deterministic presentation is required by the existing architecture, follow that architecture rather than introducing independent random behavior.

## 9. Transition and interruption matrix

| Incoming validated state | Acting response | Required behavior |
|---|---|---|
| Neutral/idle | Start approved idle performance | No visible loop pop |
| Locomotion | Replace incompatible idle acting | Preserve movement contract |
| Approved action | Use action-specific performance | Respect action timing and silhouette |
| Higher-priority state | Yield to new state | Obsolete acting stops |
| Character replacement/despawn | Clear transient acting | No orphaned pose |
| Missing/invalid state | Use approved fallback | Do not guess character intent |

The AnimationStateController may present states from validated revisioned server snapshots and approved local locomotion. Acting clips, facial poses, and animation markers do not determine damage, hits, counters, objectives, extraction, rescue, or rewards.

## 10. Accessibility and readability review

Review each study:
- at normal gameplay camera distance;
- as a silhouette with textures removed;
- in grayscale;
- at low brightness;
- with facial detail hidden;
- with optional effects disabled;
- with audio muted;
- on a small mobile display;
- with reduced motion settings.

Pass condition: the essential body/action read remains clear and no optional expression carries unique gameplay information.

## 11. Production review checklist

- [ ] Character identity is consistent with the approved art direction.
- [ ] The body pose reads before facial or finger detail.
- [ ] No hidden information is revealed through gaze or reaction.
- [ ] No unapproved mechanic is implied.
- [ ] Movement and action contracts remain unchanged.
- [ ] Transitions work from the expected valid states.
- [ ] Interruptions cancel obsolete acting cleanly.
- [ ] Facial performance is optional.
- [ ] Reduced-motion and low-detail presentation remain clear.
- [ ] Rig limitations and unresolved decisions are documented.

## 12. Open inputs

The following remain **TBD** pending approved project references:
- exact Warden and Survivor rig capabilities;
- whether facial animation is supported or desired;
- approved idle and social presentation contexts;
- existing character state names and priorities;
- any permitted gaze/facing behavior;
- character-specific art direction details not present in the source briefs.

## 13. Explicit non-goals

This document does not authorize:
- new detection, awareness, threat tracking, or target selection;
- new social, communication, lobby, rescue, or match mechanics;
- facial rig construction or character model changes;
- animation scripts, assets, IDs, or uploads;
- changes to movement, hitboxes, damage, stun, action timing, or server authority;
- Studio execution, runtime testing, or deployment.

---

**Deliverable type:** Written character acting and animation brief library.  
**Implementation status:** Not implemented, imported, runtime-tested, or approved for implementation by this document.

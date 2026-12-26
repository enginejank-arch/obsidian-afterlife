# AFTERLIFE Animation Failure-State and Interruption Atlas

**Status:** Design proposal  
**Scope:** Vault documentation only. No Roblox assets, scripts, uploads, runtime tests, or deployment are created by this document.

## 1. Design goal

A polished animation is not complete when its uninterrupted playback looks good. It is complete when it survives the messy moments of a real match: a state changes mid-gesture, a character turns sharply, a network snapshot arrives late, an interaction is cancelled, or several visual events compete for attention.

This atlas defines failure cases to design against and review scenarios for future animation authoring. It does not define new gameplay mechanics or replace authoritative state contracts.

## 2. Authority and safety rules

- Server-authoritative state remains the source of truth for attacks, hit results, damage, stun, objectives, extraction, rescue, and rewards.
- A client animation may present a validated state. It must never decide that the state occurred.
- Clip completion, animation markers, contact poses, and elapsed playback time cannot grant gameplay outcomes.
- Threat anticipation, active, resolution, and recovery presentation must remain aligned with the approved action contract without controlling its timing.
- Root motion remains disabled for gameplay locomotion and combat unless a separate movement contract explicitly approves it.
- Presentation must not alter hitboxes, reach, collision, speed, action windows, invulnerability, or control authority.
- Only mechanics already approved in vault specifications may receive dedicated animation states. Conditional mechanics remain conditional.
- Reduced motion, audio-off parity, grayscale readability, mobile framing, and performance remain required review dimensions.

## 3. Failure taxonomy

| ID | Failure class | Player-visible symptom | Design response |
|---|---|---|---|
| F01 | State interruption | Old pose continues after the character's state changes | Define explicit interruption and exit behavior |
| F02 | Stale snapshot | A previous animation reappears after a newer state | Respect revision ordering; reject stale presentation |
| F03 | Duplicate event | Same one-shot plays repeatedly | Make event presentation idempotent |
| F04 | Missing transition | Character snaps, freezes, or returns to bind pose | Supply safe fallback transitions |
| F05 | Loop escape defect | Loop never exits or exits with a pose pop | Test every documented exit path |
| F06 | Competing cues | Two animations obscure the important action | Establish presentation priority from approved state hierarchy |
| F07 | Distance collapse | Important gesture becomes unreadable at gameplay distance | Simplify silhouette and preserve major pose beats |
| F08 | Outcome implication | Pose appears to confirm a hit or objective before server confirmation | Separate anticipation/contact presentation from confirmed result |
| F09 | Accessibility loss | Essential cue disappears when motion, sound, or color is reduced | Preserve meaning through more than one visual channel |
| F10 | Performance degradation | Many simultaneous loops cause visible frame cost | Define concurrency assumptions and cheaper fallbacks |
| F11 | Rig mismatch | Limbs twist, clip, or fail to contact props | Validate against the actual approved rig and prop setup |
| F12 | Residual pose | Old upper-body or facial pose remains after state exit | Define pose cleanup and layer ownership |

## 4. Interruption contract template

Complete this for each authored clip. Unknown values remain TBD until the governing project contract supplies them.

| Field | Required description |
|---|---|
| Clip key and revision | Stable registry key |
| Source state | Approved state that permits entry |
| Entry condition | Validated condition that starts presentation |
| Normal exit | Expected end state or loop handoff |
| Interrupting states | Higher-priority states that can supersede this clip |
| Interruption behavior | Immediate stop, blend, or other approved presentation behavior |
| Fallback | Safe pose/clip if the target transition is unavailable |
| Layer cleanup | Which pose contributions must be cleared |
| Snapshot behavior | Handling of repeated, stale, or reordered state updates |
| Gameplay authority | Explicit statement that animation has none |
| Evidence | Captures or recordings for every reviewed path |

## 5. High-value scenario suite

### S01: Warden threat interrupted before active presentation
**Setup:** A Warden threat anticipation is playing. A newer validated state supersedes the action before the active phase.

**Expected presentation:**
- The old anticipation does not continue to imply an active threat.
- The client follows the approved newer state.
- No hit, damage, or other gameplay outcome is inferred from the animation.
- The transition does not leave a frozen weapon/limb pose.

**Reject if:** The clip completes as though the action remained valid, or the animation itself appears to resolve the action.

### S02: Warden threat reaches recovery
**Setup:** The approved action presentation advances through its phases.

**Expected presentation:**
- Anticipation, active, resolution, and recovery remain visually distinct.
- Recovery communicates the authored pose only; it does not invent or extend a gameplay lockout.
- A newer state can supersede recovery according to the approved state hierarchy.

**Reject if:** Recovery duration changes gameplay opportunity or the active pose visually promises a different hit region than the approved contract.

### S03: Survivor sprint changes direction
**Setup:** Survivor locomotion transitions from forward movement to a sharp direction change and then to a stop or another approved movement state.

**Expected presentation:**
- Facing and limb motion transition without a sudden full-body snap.
- No root-motion displacement is introduced.
- The animation does not change actual movement speed or direction authority.
- The correct exit is available from both loop and transition clips.

**Reject if:** A visual turn causes actual movement to drift, or the pose remains locked to the prior direction.

### S04: Survivor condition state is superseded
**Setup:** A condition-specific locomotion presentation is active and a newer approved state supersedes it.

**Expected presentation:**
- The prior condition pose is cleared or blended out using the approved transition policy.
- No residual limp, flinch, or upper-body pose leaks into an unrelated state.
- Visual condition presentation does not independently change movement capability.

**Reject if:** The animation makes the character appear mechanically slower or less controllable than the authoritative state.

### S05: Objective interaction is interrupted
**Setup:** A Survivor interaction loop is active, then the authoritative objective state or character state changes.

**Expected presentation:**
- The interaction pose exits cleanly.
- The clip does not show completion merely because its loop or marker reached a particular point.
- Hand/prop contact is released without a stuck hand or prop.
- A later confirmed completion presentation is distinct from the interrupted interaction.

**Reject if:** The animation completes the objective, displays a false success, or leaves the character attached to the prop.

### S06: Repeated and stale state updates
**Setup:** The client receives repeated presentation updates and then an older revision after a newer one.

**Expected presentation:**
- A one-shot does not restart on every repeated update.
- Older state presentation cannot replace a newer state.
- Loop playback remains stable rather than visibly restarting.
- No gameplay event is synthesized by the animation layer.

**Reject if:** The character jitters between states, repeats a one-shot, or replays a superseded threat.

### S07: Multiple characters and ambient motion
**Setup:** Several characters animate while ambient map motion is active.

**Expected presentation:**
- Critical threat and interaction silhouettes remain visually dominant.
- Ambient loops do not obscure player intent.
- Simultaneous instances remain within the project's approved performance budget.
- Lower-cost presentation remains understandable when needed.

**Reject if:** Decorative motion competes with an essential action cue or simultaneous playback causes visible degradation.

### S08: Reduced-motion and audio-off review
**Setup:** Review each critical animation with reduced motion enabled and with audio disabled.

**Expected presentation:**
- Essential gameplay information remains available through readable state and silhouette.
- Reduced motion removes flourish rather than removing the meaning of the action.
- Audio is supplementary; no essential state is communicated only through sound.
- Grayscale review preserves separation through value and shape.

**Reject if:** A player must hear a sound, distinguish a hue, or perceive a large camera movement to understand a critical state.

## 6. Presentation priority guidance

This is a review aid, not a replacement for the project's approved state hierarchy.

1. A newer validated state supersedes stale presentation.
2. A state with an approved interruption relationship may interrupt a lower-priority clip.
3. One-shot presentation should not restart because the same state is repeated.
4. Looping presentation should continue smoothly while its validated state remains current.
5. When no valid clip is available, use a neutral safe fallback rather than inventing a gameplay state.
6. Ambient and decorative motion must yield to critical character and objective readability.

The exact priority ordering and blend policy must be sourced from the approved client architecture and gameplay contracts.

## 7. Capture checklist for each scenario

Record:
- Clip key and revision.
- Rig and environment version actually used.
- State/revision sequence supplied to the presentation layer.
- Camera distance and framing.
- Expected transition and observed transition.
- Any pose pop, clipping, stuck contact, duplicate playback, or stale pose.
- Reduced-motion, grayscale, and audio-off result where relevant.
- Performance observations and concurrency conditions.
- Reviewer decision and unresolved defects.

A capture from an animation editor is an authoring review, not proof of in-game or network behavior. Label evidence accurately.

## 8. Severity guide

| Severity | Definition | Example |
|---|---|---|
| Blocker | Misleads players about authoritative gameplay or creates a false outcome | Animation appears to confirm a hit or objective completion |
| High | Breaks a critical state cue or leaves a persistent pose/state defect | Stale threat animation continues after superseding state |
| Medium | Noticeable transition or readability issue with a safe fallback | Sprint turn has a visible but brief pose pop |
| Low | Cosmetic polish issue that does not obscure meaning | Minor finger or cloth clipping in a close-up |

Any defect that creates false gameplay information is at least a blocker, even if the animation looks polished.

## 9. Suggested review order

1. Review threat anticipation/active/recovery interruption paths.
2. Review core Survivor locomotion entry, turn, stop, and interruption paths.
3. Review objective interaction interruption and confirmed-result separation.
4. Review stale/repeated state behavior at the presentation-contract level.
5. Review multi-character readability and mobile framing.
6. Review reduced-motion, grayscale, and audio-off alternatives.
7. Review ambient motion and performance under expected concurrency.

This order prioritizes fairness and essential comprehension before decorative polish.

## 10. Definition of done

- [x] Failure taxonomy documented.
- [x] Reusable interruption contract supplied.
- [x] Eight high-value scenario briefs written.
- [x] Presentation priority guidance bounded by approved architecture.
- [x] Evidence capture and severity rules supplied.
- [x] Accessibility and fairness failure conditions included.
- [ ] Exact state keys, revision semantics, blend values, rig versions, and performance budgets sourced from approved project specifications.
- [ ] Runtime/network validation performed only by an authorized implementation workflow.

## 11. Explicit non-goals

This atlas does not:
- Create or upload animation assets.
- Assign Roblox asset IDs.
- Define new attacks, survivor abilities, rescue mechanics, or objective rules.
- Set authoritative action windows or movement behavior.
- Implement client animation controllers.
- Claim Studio, multiplayer, mobile-device, or production validation.

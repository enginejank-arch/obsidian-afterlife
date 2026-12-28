# Pure Obsidian Vault Intelligence Memory Animation QA Capture Protocol and Scenario Matrix

**Status:** Written review protocol for future animation production  
**Scope:** Repeatable capture, scenario coverage, defect recording, and review evidence  
**Authority:** This document defines how animation candidates should be reviewed. It does not authorize implementation, gameplay changes, new mechanics, or runtime testing.

## 1. Goal

Animation review should answer a practical question: does the presentation remain clear, coherent, fair, and interruptible across the situations in which it may appear?

A single attractive preview is not enough. The same clip must be considered in its normal context, at small scale, during state changes, and when interrupted. This protocol turns those checks into a repeatable evidence packet.

## 2. Review boundaries

- Treat the authoritative game state and approved movement contract as the source of truth.
- Animation must not decide hits, damage, counters, objective progress, extraction, rescue, rewards, or match outcomes.
- Animation markers may coordinate presentation-only effects, never gameplay effects.
- Gameplay locomotion and combat remain in-place unless a separate movement contract explicitly approves root motion.
- Do not invent mechanics or state transitions to fill gaps in a test plan. Mark missing prerequisites as owner decisions.
- Camera behavior is outside this protocol. Capture using existing approved views.
- A successful visual review does not prove server correctness, network correctness, balance, or implementation readiness.

## 3. Evidence packet

Create one review packet per candidate clip or tightly related clip family.

| Field | Record |
|---|---|
| Candidate name | Approved asset name or provisional description |
| Character / rig | Role and supported rig variant |
| Family | Related clip family, if assigned |
| Intended state | Existing approved state or transition |
| State source | Authoritative owner or validated snapshot source |
| Revision context | How stale or superseded state is handled |
| Entry pose | Source pose and prerequisites |
| Exit pose | Destination pose and prerequisites |
| Interrupt path | Expected result when canceled or superseded |
| Root-motion status | In-place or separately approved exception |
| Capture conditions | View, background, scale, effects setting |
| Review result | Pass, revise, blocked, or not applicable |
| Defects | Labels, moments, and descriptions |
| Evidence location | Vault reference or approved capture location |
| Reviewer | Name or team role and review date |

Do not fabricate an asset identifier, state owner, test result, or evidence location.

## 4. Standard capture sequence

Use the existing approved test setup and camera. Capture the following where applicable:

1. **Resting pose:** Establish the neutral starting silhouette.
2. **Entry:** Show the transition from the valid prior state.
3. **Sustain:** Show enough of the loop to inspect rhythm and repetition.
4. **Exit:** Show the transition to the next valid state.
5. **Interruption:** Capture cancellation or supersession before the clip naturally completes.
6. **Small-screen view:** Review the key pose at the smallest supported presentation scale.
7. **Busy-background view:** Check silhouette separation against visually dense map content.
8. **Reduced-effects view:** Remove optional particles and decorative motion.
9. **Grayscale view:** Check shape and timing without relying on hue.
10. **Rig coverage:** Repeat the relevant checks for supported character proportions.

Not every clip requires all ten captures. Mark non-applicable captures and explain why.

## 5. Scenario matrix

### A. Survivor locomotion

| Scenario | Setup | Observe | Failure to record |
|---|---|---|---|
| Start from rest | Approved movement begins from neutral | Pose settles into motion without a visual jump | Foot snap, delayed visual response, false displacement |
| Sustained travel | Movement continues in one direction | Loop seam, balance, direction clarity | Sliding, obvious seam, torso facing mismatch |
| Direction change | Validated movement direction changes | Coherent reorientation | Old direction lingers misleadingly; apparent extra turning authority |
| Stop | Movement ceases | Visual settling without delaying control | Unwanted drift, planted pose after movement ends |
| Return from one-shot | Approved one-shot ends or is interrupted | Locomotion resumes from a compatible pose | Frozen pose, root drift, delayed control presentation |

Do not test or infer unsupported locomotion modes. If the movement contract does not define a case, mark it as blocked pending owner input.

### B. Survivor condition presentation

| Scenario | Setup | Observe | Failure to record |
|---|---|---|---|
| Neutral to approved condition | Authoritative condition state changes | Readable, controlled transition | Animation invents a condition |
| Condition sustained | Condition remains valid | Stable pose language | Excessive looping, ambiguous body shape |
| Condition clears | Authoritative state clears | Return toward neutral | Condition acting persists after state ends |
| UI unavailable or reduced | Use approved accessibility test configuration | Essential meaning remains available through accessible channels | Animation becomes the sole state indicator |

A visual condition variant must not imply movement penalties or other mechanics that are not part of the approved contract.

### C. Warden threat phases

| Scenario | Setup | Observe | Failure to record |
|---|---|---|---|
| Telegraph entry | Authoritative anticipation begins | Distinct readable pose | Telegraph hidden or ambiguous |
| Active phase | Authoritative active phase begins | Phase distinction and pose clarity | Apparent reach beyond approved hit region |
| Resolution | Action resolves | Clean transition without claiming outcome | Animation implies a hit or counter |
| Recovery | Authoritative recovery begins | Recovery is distinct from new anticipation | Recovery resembles another attack |
| Superseded action | Newer revision replaces current action | Old presentation does not resume | Stale phase restarts or completes misleadingly |

Review phase readability independently of sound and particles. Those elements may reinforce presentation but cannot be required for the core read.

### D. Objective interaction

| Scenario | Setup | Observe | Failure to record |
|---|---|---|---|
| Interaction begins | Approved interaction becomes valid | Contact and entry pose | Hand misses prop or implies extra reach |
| Active loop | Interaction remains valid | Stable contact and loop seam | Clip completion implies progress |
| Interaction blocked | Validity is lost or blocked | Prompt interruption | Completion flourish plays anyway |
| Interaction completes | Authoritative completion arrives | Confirmation follows the result | Clip end is treated as completion |
| Late or repeated update | State notification is delayed or repeated | No stale replay or duplicate one-shot | Repeated acknowledgement or incorrect state |

Do not create new objective interactions for the sake of coverage. Only use interactions already defined by the project.

### E. Shared match presentation

| Scenario | Setup | Observe | Failure to record |
|---|---|---|---|
| Approved state entry | Existing state transition occurs | Presentation begins at correct point | Premature result implication |
| Duplicate notification | Same state is reported again | One-shot remains stable | Replayed entry or pose pop |
| Superseding state | Newer valid state replaces prior | Correct presentation wins | Old presentation reappears |
| Results entry | Authoritative result is available | Acknowledgement follows result | Win/loss/reward implied early |

## 6. Interruption review protocol

For every sustained loop and interruptible one-shot:

1. Identify the valid state that starts the clip.
2. Identify the authoritative event that can cancel or supersede it.
3. Capture the clip while active.
4. Apply the approved interruption in the test setup.
5. Confirm the visual presentation stops or transitions as specified.
6. Confirm no completion flourish, contact marker, or follow-through falsely suggests success.
7. Confirm the next presentation comes from the newest valid state.
8. Repeat with a delayed or repeated state notification if the architecture supports that test.

If the test setup cannot produce a scenario, mark it **blocked**, not passed.

## 7. Defect severity

| Severity | Definition | Example |
|---|---|---|
| **Critical** | Presentation could materially mislead gameplay understanding or fairness | Telegraph hides or visually changes the apparent action reach |
| **High** | Core action or state is difficult to interpret | Interaction appears complete when it was interrupted |
| **Medium** | Noticeable quality or continuity defect | Foot sliding or a visible blend pop |
| **Low** | Minor polish issue without meaningful ambiguity | Small accessory overlap in a non-critical pose |

Severity is a review aid, not a substitute for project triage rules.

## 8. Defect labels

Use the established labels where applicable:

- FRAME-SILHOUETTE
- FRAME-CONTACT
- FRAME-CONTEXT
- FRAME-DIRECTION
- FRAME-MOBILE
- FRAME-EFFECT-DEPENDENCY
- FRAME-STATE-MISMATCH
- FRAME-FAIRNESS

Additional animation-specific labels:
- ANIM-ENTRY-POP: Abrupt or incompatible entry.
- ANIM-LOOP-SEAM: Visible sustain-loop discontinuity.
- ANIM-EXIT-POP: Abrupt or incompatible exit.
- ANIM-INTERRUPT: Canceled presentation continues or resolves incorrectly.
- ANIM-STALE-STATE: Older state presentation reappears after a newer state.
- ANIM-RIG-COVERAGE: Pose or contact fails on a supported rig.
- ANIM-ROOT-DRIFT: Unapproved root displacement or visual drift.
- ANIM-MARKER-AUTHORITY: Marker or clip event appears to control gameplay.

## 9. Review decision definitions

- **Pass:** All applicable scenarios meet the acceptance criteria, with evidence recorded.
- **Revise:** A correctable presentation defect exists.
- **Blocked:** A required state, rig, camera view, test setup, or owner decision is unavailable.
- **Not applicable:** The scenario does not apply to this clip family, with a short reason.

Never mark a blocked scenario as passed by assumption.

## 10. Acceptance criteria

A candidate is ready to leave animation review only when:
- Its intended state and prerequisites are explicit.
- Entry, sustain, exit, and interruption have been reviewed where applicable.
- The key pose remains readable in normal and small-screen views.
- Silhouette and contact survive relevant background and effects variations.
- No clip or marker implies unconfirmed gameplay outcomes.
- No movement, reach, collision, or action authority is visually exaggerated.
- Supported rig variants have been considered.
- Defects are recorded with evidence and disposition.
- Blocked scenarios and missing owner decisions remain visible.

## 11. Copy-ready review record

### Candidate
- Name:
- Character / rig:
- Clip family:
- Intended approved state:
- State source:
- Root-motion status:

### Captures
- [ ] Resting pose
- [ ] Entry
- [ ] Sustain
- [ ] Exit
- [ ] Interruption
- [ ] Small-screen
- [ ] Busy background
- [ ] Reduced effects
- [ ] Grayscale
- [ ] Supported rig variants

### Scenarios
- [ ] Normal state flow
- [ ] Cancellation / interruption
- [ ] Superseding state
- [ ] Delayed or repeated update, where supported
- [ ] Accessibility review

### Findings
- Decision:
- Defect labels:
- Severity:
- Evidence:
- Required revision:
- Blocked owner inputs:
- Reviewer:
- Review date:

---

**Vault note:** This is a written QA and capture protocol only. It does not claim that assets were generated, imported, executed, tested, or deployed.

## Third-pass Animator replication and marker-independence scenarios — 27 December 2026

Add the following implementation/Studio checks to the capture matrix. They are runtime QA requirements, not animation-editor-only review:

1. **NPC replication:** play Warden/Bellman/Breaker animation from a server-created Animator and confirm two clients observe the same track/state. A locally-created Animator must not be accepted as the replication mechanism.
2. **Player-character replication:** compare owning-client-started track replication with the approved server state snapshot and verify other clients see the intended character presentation.
3. **Repeated snapshot:** send the same animation state/revision repeatedly; confirm LoadAnimation is not called repeatedly and no duplicate tracks accumulate.
4. **Rig generation change:** respawn or replace the rig; confirm old track references and marker connections are cleaned up and do not affect the new character generation.
5. **Workspace prerequisite:** confirm tracks are loaded only after the Animator is in Workspace and that missing/unauthorized assets fall back safely.
6. **Marker omission:** disable/remove a harmless presentation marker; sound/particle feedback may be absent, but attack resolution, objective completion, resource collection and match results remain unchanged.
7. **Marker duplication/delay:** repeat or delay a harmless marker; no gameplay effect is doubled or delayed.
8. **Interruption and stream-out:** interrupt animation, stream the model out/in, and confirm the state snapshot reconstructs a coherent visual without replaying completed gameplay actions.

Record server/client context, rig type, Animator creation location, track count before/after, asset permissions, state revision and console output. Do not mark animation runtime validated from a local editor preview alone.

References: [Animator](https://create.roblox.com/docs/reference/engine/classes/Animator), [Animation events](https://create.roblox.com/docs/animation/events), [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]].

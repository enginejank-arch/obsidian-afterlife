# AFTERLIFE Animation Storyboard Deck: Six High-Impact Sequence Blueprints

**Status:** Proposed creative briefs for future authoring  
**Scope:** Vault-only documentation. These are written storyboards, not finished animation assets or approved gameplay mechanics.

## 1. Storyboard conventions

Each sequence is described in beats rather than fixed frame counts. Exact duration, rig behavior, state keys, and blend values must come from approved project contracts and production standards.

- **Read:** What the player should understand.
- **Pose:** The dominant body shape or movement idea.
- **Transition:** How the pose enters and exits.
- **Guardrail:** What the animation must not imply or control.
- **Review:** What must be checked before approval.

All storyboards must remain interruptible by newer valid states. Animation markers are presentation-only and cannot trigger gameplay outcomes.

---

## Sequence 01: Warden | The Room Goes Quiet

**Creative intent:** Make stillness feel intentional. The Warden appears observant without accidentally telegraphing an attack.

**Beat sheet**
1. **Settle:** The character arrives in a stable neutral stance. Residual movement resolves cleanly.
2. **Attention shift:** A restrained head or upper-body adjustment suggests focus. Keep the silhouette distinct from the approved threat anticipation pose.
3. **Hold:** The character remains nearly still. Secondary motion stays subtle and low priority.
4. **Release:** Attention returns to the neutral presentation or transitions to another validated state.

**Pose direction**
- Balanced center of mass.
- Clear separation between head, shoulders, and arms.
- Avoid a forward lean or limb preparation that could be mistaken for a committed attack.

**Transition requirements**
- Must enter from supported neutral states.
- Must exit promptly when superseded.
- No lingering head or upper-body pose after interruption.

**Guardrails**
- Does not reveal hidden target information.
- Does not start, stop, or modify detection logic.
- Does not serve as a gameplay warning unless the approved design explicitly defines it as one.

**Review focus:** At mid and far distance, can players distinguish observation from threat anticipation?

---

## Sequence 02: Warden | A Threat With a Clear Shape

**Creative intent:** Create a readable, fair threat presentation whose silhouette communicates the approved action without adding reach or changing timing.

**Beat sheet**
1. **Neutral baseline:** Start from a stable, recognizable pose.
2. **Anticipation shape:** Establish a clear line of action and readable directional intent.
3. **Commitment pose:** Present the authored action with a silhouette consistent with the approved action contract.
4. **Resolution:** Return from the action pose without implying a confirmed hit.
5. **Recovery settle:** Arrive at a stable pose that can transition into permitted next states.

**Pose direction**
- Strong negative space around important limbs.
- One dominant directional idea.
- Avoid decorative extra swings or overlapping gestures.

**Transition requirements**
- The approved action contract defines phase timing.
- A newer validated state may interrupt the sequence.
- Recovery must not create an animation-controlled lockout.

**Guardrails**
- No marker opens or closes a hit window.
- No pose changes hitboxes, reach, damage, stun, or collision.
- A visual contact is not proof of a successful hit.

**Review focus:** Compare the anticipation, active, and recovery reads in silhouette against the authoritative action contract.

---

## Sequence 03: Survivor | Momentum Without Root Motion

**Creative intent:** Make movement feel responsive and physical while preserving server-authoritative movement.

**Beat sheet**
1. **Ready:** A balanced stance with a clean path into locomotion.
2. **Start:** Torso and limbs coordinate to communicate the beginning of movement.
3. **Build:** The pose transitions toward the sustained locomotion cycle.
4. **Sustain:** A stable loop communicates direction and effort.
5. **Exit:** A stop, turn, or superseding state takes over without a residual stride.

**Pose direction**
- Clear forward intent.
- Consistent facing read.
- Avoid excessive torso sway or foot motion that visually contradicts actual movement.

**Transition requirements**
- No root-motion displacement.
- Loop must not restart on repeated state updates.
- Stop and turn exits must be available from the sustained cycle.

**Guardrails**
- Animation does not set movement speed, steering, acceleration, braking, or collision.
- Do not add a special movement ability through animation alone.

**Review focus:** Inspect direction changes, interruption points, and foot sliding at gameplay camera distance.

---

## Sequence 04: Survivor | The Interrupted Interaction

**Creative intent:** Make objective interaction tactile and understandable, especially when the character must stop before completion.

**Beat sheet**
1. **Approach:** Character settles into the approved interaction position.
2. **Establish contact:** Hands and torso align with the intended surface or prop.
3. **Sustain effort:** A loop communicates continued interaction without restarting.
4. **Interruption:** The character releases contact cleanly when the authoritative state changes.
5. **Exit:** Character returns to an approved neutral or locomotion state.
6. **Separate confirmation:** Any success response appears only after the authoritative completion state is received.

**Pose direction**
- Contact points remain visually plausible.
- Keep the head and torso readable.
- Avoid exaggerated effort that suggests progress beyond the real state.

**Transition requirements**
- Every contact pose needs a clean release path.
- No hand remains attached to a prop after interruption.
- A later confirmed result is visually distinct from the interaction loop.

**Guardrails**
- Animation time and markers cannot advance objective progress.
- Clip completion cannot complete the objective.
- Do not invent new objective interactions or mechanics.

**Review focus:** Interrupt at several points in the loop and inspect hand release, prop separation, and false-success risk.

---

## Sequence 05: Match Presentation | The Air Changes

**Creative intent:** Give match-phase transitions a distinct atmospheric identity without hiding important information or implying a gameplay event that has not occurred.

**Beat sheet**
1. **Baseline atmosphere:** Establish low-priority environmental motion.
2. **Transition cue:** A restrained change in approved environmental presentation begins after the relevant phase state is received.
3. **Atmosphere shift:** Lighting-adjacent or environmental motion may change only within the approved visual specification.
4. **Settle:** Return to a stable ambient loop that does not compete with characters or objectives.

**Pose and motion direction**
- Favor broad, slow, low-frequency motion.
- Keep character silhouettes and objective landmarks clear.
- Avoid rapid flashes, excessive camera motion, or visual clutter.

**Transition requirements**
- Use validated match-phase presentation state.
- Repeated phase updates must not restart the entire transition.
- Reduced-motion settings need a simpler equivalent.

**Guardrails**
- Environmental animation does not start a match phase, timer, hazard, extraction, or reward.
- No essential information is carried only by a visual flourish or sound.

**Review focus:** Check busy scenes, mobile framing, grayscale, reduced motion, and objective visibility.

---

## Sequence 06: Results Presentation | A Quiet Final Pose

**Creative intent:** End a round with a composed character tableau that feels conclusive without changing the result or delaying access to required UI.

**Beat sheet**
1. **Receive result:** The presentation begins only after the authoritative results state is available.
2. **Settle:** Characters transition into a stable pose.
3. **Tableau:** A short, readable hold provides visual punctuation.
4. **UI priority:** Results information remains immediately legible and accessible.
5. **Exit:** The pose can be skipped, reduced, or superseded according to approved experience rules.

**Pose direction**
- Use simple, distinct silhouettes.
- Avoid forced interactions between characters unless those interactions are separately approved.
- Keep faces and small details optional rather than essential.

**Transition requirements**
- Must not delay result UI.
- Must support reduced motion and rapid exit.
- Must handle missing character rigs with a neutral fallback.

**Guardrails**
- The animation does not determine winners, rewards, statistics, or progression.
- Do not introduce celebratory actions that imply unapproved character relationships or mechanics.

**Review focus:** Confirm UI priority, accessibility, skip behavior, and clean fallback.

---

## 2. Cross-sequence continuity rules

- Keep the same character's pose language consistent across idle, movement, threat, and recovery.
- Reuse a pose only when its meaning remains clear in the new context.
- Avoid reusing a neutral pose that could be mistaken for threat anticipation.
- Use shared transition principles, but do not force identical timing across unrelated actions.
- Keep secondary motion subordinate to the primary action.
- Preserve safe exits from every loop and one-shot.
- Make the essential read survive grayscale, reduced motion, audio-off, and small-screen framing.

## 3. Suggested storyboard review sheet

For each sequence, reviewers should record:

| Review item | Result |
|---|---|
| Main player-facing read is stated | Pass / Revise |
| Key silhouette is distinct | Pass / Revise |
| Entry and exit poses are defined | Pass / Revise |
| Interruptions have safe behavior | Pass / Revise |
| No false gameplay outcome is implied | Pass / Revise |
| No gameplay authority is assigned to animation | Pass / Revise |
| Close, mid, and far reads are checked | Pass / Revise |
| Grayscale and reduced-motion checks are complete | Pass / Revise |
| Audio-off comprehension is preserved | Pass / Revise |
| Mobile/performance review is recorded | Pass / Revise |
| Source contract and revision are referenced | Pass / Revise |

## 4. Suggested authoring order

1. Survivor momentum start/loop/exit, because core locomotion readability supports many other sequences.
2. Warden threat shape, because fairness and action comprehension are critical.
3. Interrupted objective interaction, because it exercises contact and cancellation.
4. Warden quiet observation, to establish contrast with threat presentation.
5. Match atmosphere transition, after character cues are clear.
6. Results tableau, after result UI and skip/accessibility rules are confirmed.

This is a suggested creative sequence, not a production approval or commitment.

## 5. Unresolved production inputs

Keep these as TBD until authoritative project documents or owners supply them:
- Exact character rigs and skeleton versions.
- Approved state identifiers and transition hierarchy.
- Action phase timing and hit-region contracts.
- Locomotion state and movement presentation contracts.
- Objective interaction contract and prop contact requirements.
- Match phase and results presentation states.
- Blend, layer, frame-rate, and clip-length conventions.
- Review owners and performance budgets.

## 6. Definition of done

- [x] Six storyboard sequences written as beat sheets.
- [x] Pose direction and transition requirements included.
- [x] Gameplay-authority guardrails stated for every sequence.
- [x] Cross-sequence continuity rules supplied.
- [x] Review sheet and suggested authoring order included.
- [ ] Project-specific contracts and production conventions confirmed.
- [ ] Actual animation assets authored only through an authorized workflow.

## 7. Explicit non-goals

This storyboard deck does not create animation files, assign asset IDs, implement mechanics, change gameplay timing, write client controllers, or claim in-game validation. It is a creative and production-planning artifact for the vault.

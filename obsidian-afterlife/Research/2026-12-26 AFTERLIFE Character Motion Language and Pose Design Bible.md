# AFTERLIFE Character Motion Language and Pose Design Bible

**Status:** Design proposal for future animation authoring  
**Scope:** Documentation only. No animation assets, Roblox IDs, scripts, uploads, runtime tests, or deployment are created here.

## 1. Creative north star

AFTERLIFE animation should make the match readable before it makes the match pretty. Each movement needs a clear purpose, a recognizable silhouette, and a deliberate relationship to the character's current state.

The visual identity should come from contrast:
- The Warden feels deliberate, controlled, and observant until a committed threat action changes that rhythm.
- Survivors feel adaptive and human, with movement that communicates urgency without becoming noisy or mechanically misleading.
- Objectives feel tactile and understandable, with clear contact and interruption beats.
- The environment adds atmosphere while leaving essential character cues unobstructed.

These are artistic direction principles, not new character abilities or gameplay rules.

## 2. Shared motion principles

### Principle A: One readable idea per pose
A key pose should communicate one dominant idea: direction, balance, threat, effort, contact, or recovery. Avoid combining several competing gestures in a single silhouette.

### Principle B: Clear silhouette before detail
Review the body outline without facial detail, material effects, color, or sound. If the action cannot be understood in silhouette, adding polish will not fix its communication problem.

### Principle C: Weight has a visible cause
A shift of weight should be supported by a believable change in balance, stance, or momentum. Avoid decorative limb movement that has no relationship to the action.

### Principle D: Contrast creates emphasis
Stillness can make a later movement feel important. Use quiet holds, compact poses, and restrained motion to create contrast, rather than making every state continuously active.

### Principle E: Every flourish must survive interruption
A pose or flourish must have a clean exit when a newer approved state supersedes it. No artistic flourish may delay an authoritative state change.

### Principle F: Animation does not grant mechanics
A convincing lean, reach, lunge, stagger, or contact pose must never imply or implement extra reach, speed, damage, stun, invulnerability, collision, or action time.

## 3. Warden motion identity

**Core read:** controlled intent, unnerving stillness, then unmistakable commitment.

### Idle and observation
- Favor a stable center of mass and restrained secondary motion.
- Use small, purposeful shifts rather than constant fidgeting.
- Keep the head/torso relationship readable at mid and far distances.
- Avoid motion that accidentally resembles a threat wind-up.

### Threat anticipation
- Establish a clear direction and a distinct change from the neutral silhouette.
- Keep the pose readable against common map backgrounds.
- Make the anticipation visually honest: it should correspond to the approved threat contract.
- Do not use camera shake, audio, or color as the sole signal.

### Committed action
- Use a strong line of action and a clear directional silhouette.
- Keep the visible action consistent with the approved hit region and timing contract.
- Do not add extra travel, reach, or contact that could misrepresent gameplay.

### Recovery
- Communicate the end of the authored motion without inventing a mechanical cooldown.
- Return to a stable pose that can transition into any permitted next state.
- Remove residual tension cleanly when a newer state takes over.

### Warden signature contrast
A strong authored sequence can move from quiet observation, to a sharply legible anticipation pose, to a compact committed action, then back to controlled stillness. Exact poses and timing remain clip-specific and require approval against the underlying action contract.

## 4. Survivor motion identity

**Core read:** practical movement under pressure, readable intent, human effort without mechanical ambiguity.

### Idle and ready
- Keep the stance balanced and easy to transition from.
- Use subtle breathing or posture adjustments only where they do not obscure incoming state changes.
- Avoid exaggerated nervous motion that competes with threat cues.

### Start and acceleration presentation
- Make the change from stillness to movement clear through torso inclination and coordinated limb action.
- Avoid visual root displacement that conflicts with server-authoritative movement.
- Ensure the pose can be interrupted without a foot slide or frozen stride.

### Sustained locomotion
- Maintain consistent directional readability.
- Avoid excessive upper-body sway that makes the character appear to move in a different direction.
- Keep the loop visually stable across repeated state updates.

### Turning and stopping
- Show the change of intent through a coherent torso/limb transition.
- Do not let animation create steering, braking, or movement authority.
- Provide a clean stop pose and a safe transition back into movement.

### Condition presentation
- If an approved condition has a dedicated visual state, communicate it with restrained, recognizable posture changes.
- Do not exaggerate impairment or imply an unapproved speed/control penalty.
- Ensure condition poses can be superseded cleanly.

## 5. Objective interaction motion language

**Core read:** approach, establish contact, sustain effort, release, and then show confirmed outcome only when the authoritative state confirms it.

Suggested presentation beats:
1. **Approach:** movement settles toward the interaction point.
2. **Contact:** hands/body align with the intended prop or surface.
3. **Sustain:** a loop communicates continued effort without repeatedly restarting.
4. **Interrupt/release:** contact is visibly and cleanly released.
5. **Confirmed result:** a separate response presents only after the authoritative result is received.

The animation marker may synchronize a presentation-only sound or particle. It must not advance progress, complete an objective, or trigger a reward.

## 6. Pose construction toolkit

Use this checklist when designing key poses:

| Element | Design question |
|---|---|
| Line of action | What single directional idea should the body communicate? |
| Center of mass | Where does the character appear to carry its weight? |
| Base of support | Does the stance look balanced for the intended pose? |
| Negative space | Are arms, legs, and torso visually separable? |
| Head/torso relationship | Does attention or intent read without relying on facial detail? |
| Limb silhouette | Are important limb paths distinct at gameplay distance? |
| Contact | Is the hand/foot/prop relationship visually plausible? |
| Exit path | Can the pose transition cleanly into all permitted next states? |
| Camera scale | Does the idea survive close, mid, and far framing? |

## 7. Motion contrast map

This map is an artistic guide. It does not set gameplay priority or state ownership.

| Moment | Motion character | Visual objective |
|---|---|---|
| Warden observation | Restrained, low amplitude | Unease and attention |
| Warden anticipation | Deliberate, increasingly clear | Fair warning |
| Warden committed action | Decisive, directional | Clear action read |
| Warden recovery | Settling, controlled | Clean return to readiness |
| Survivor idle | Quiet, balanced | Readable baseline |
| Survivor acceleration | Building intent | Clear movement start |
| Survivor sustained run | Rhythmic, stable | Direction and continuity |
| Survivor stop/turn | Controlled redirection | No pose pop or false movement |
| Objective sustain | Repeated but stable | Ongoing interaction |
| Objective interruption | Prompt release | Clear cancellation |
| Ambient world | Slow, low-priority | Atmosphere without distraction |

## 8. Secondary motion and restraint

Secondary motion can add life, but it must not:
- obscure the primary action silhouette;
- imply movement or contact that does not occur;
- make a neutral state resemble a threat state;
- continue after the parent pose has been superseded;
- add unnecessary high-frequency motion on mobile;
- become the only carrier of essential gameplay information.

Use a clear parent-child relationship for secondary motion. If the primary pose exits, secondary motion must settle or stop with it.

## 9. Transition design patterns

### Neutral to action
Use a clear change in pose and intent. Avoid a long ornamental lead-in that could confuse the approved action telegraph.

### Action to recovery
Resolve the primary line of action first, then settle into a stable pose. Do not add a decorative extra swing that could be mistaken for another action.

### Loop to one-shot
Provide a defined exit pose or blend path. Avoid cutting from an extreme limb position into a neutral stance.

### One-shot to locomotion
Return control of the visual pose to the approved locomotion state without adding root displacement or delaying the new state.

### Any state to fallback
If a clip is unavailable or invalid, use a neutral safe fallback. Do not invent a substitute state or outcome.

## 10. Visual review exercises

For each candidate clip, review the following passes:

1. **Silhouette pass:** render as a flat dark shape against a plain background.
2. **Value pass:** remove hue and inspect light/dark separation.
3. **Distance pass:** review close, mid, and far gameplay framing.
4. **Thumbnail pass:** inspect key poses as small still frames. The action should remain identifiable.
5. **No-audio pass:** remove all sound and confirm essential meaning remains.
6. **Reduced-motion pass:** remove flourish while preserving essential information.
7. **Interruption pass:** supersede the clip at several points and inspect exits.
8. **Crowded-scene pass:** place the motion among other characters and ambient activity.
9. **Mobile pass:** inspect on a constrained screen and performance budget.
10. **Gameplay-honesty pass:** compare the visual read with the approved state and action contract.

## 11. Art direction pitfalls

| Pitfall | Why it hurts | Correction |
|---|---|---|
| Constant motion | Removes contrast and makes important cues blend into noise | Reserve motion peaks for meaningful beats |
| Overlong anticipation | Can misrepresent the approved threat timing | Match the action contract and keep the cue clear |
| Tiny hand detail as the only cue | Disappears at distance | Strengthen the whole-body silhouette |
| Excessive torso twist | Can imply a different facing or action direction | Keep the dominant line of action honest |
| Decorative extra swing | Can look like a second attack | Remove or clearly separate it from the committed action |
| Overstated injury pose | Can imply unapproved impairment | Use restrained condition presentation |
| Loop with no clean exit | Produces stuck or popping poses | Author explicit exits and interruption paths |
| Sound-dependent meaning | Fails for audio-off players | Preserve the cue visually |

## 12. Candidate signature studies

These are authoring exercises, not approved final clips:

### Study A: The Quiet Watch
A Warden observation pose that communicates attention through stillness and a small, deliberate posture adjustment. Review whether it remains distinct from threat anticipation.

### Study B: The Committed Line
A Warden action pose sequence built around one strong directional silhouette. Compare every key pose with the approved action region and timing.

### Study C: The Survivor's First Step
A locomotion start study that makes the transition from stillness to movement readable without root-motion displacement.

### Study D: The Interrupted Reach
An objective interaction study in which the character releases contact cleanly when the approved state changes. The study must not imply objective progress.

### Study E: The Last Stride
A locomotion stop study focused on balance, foot placement, and a clean exit into another approved state.

### Study F: The World Holds Its Breath
An ambient motion study that uses restrained environmental movement to create atmosphere while preserving character and threat readability.

## 13. Open decisions

The following must remain TBD until authoritative project specifications answer them:
- Exact rig and skeleton definitions.
- Approved state and ability identifiers.
- Clip frame-rate and timing conventions.
- Project-specific blend and layer rules.
- Camera and distance standards for review.
- Named art and engineering approvers.
- Mobile performance budgets and concurrency targets.

## 14. Definition of done

- [x] Shared motion principles defined.
- [x] Distinct Warden and Survivor motion identities described.
- [x] Objective interaction beats separated from authoritative outcomes.
- [x] Pose construction and motion contrast tools supplied.
- [x] Transition patterns and common art pitfalls documented.
- [x] Six signature authoring studies proposed.
- [ ] Project-specific rig, state, timing, and review conventions confirmed from authoritative vault specifications.
- [ ] Actual clips authored and reviewed only through an explicitly authorized production workflow.

## 15. Explicit non-goals

This document does not create animation files, asset IDs, new gameplay abilities, new movement rules, client controllers, or runtime behavior. It is a motion-design guide for future approved work.

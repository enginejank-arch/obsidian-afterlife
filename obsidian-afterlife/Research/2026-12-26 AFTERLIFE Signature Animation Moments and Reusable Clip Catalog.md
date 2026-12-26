# AFTERLIFE — Signature Animation Moments and Reusable Clip Catalog

**Date:** 2026-12-26  
**Status:** Design proposals for owner review; no implementation or asset-creation authorization.  
**Scope:** Animation storyboards, reusable clip families and production handoff.  
**Authority:** Existing AFTERLIFE gameplay, threat, map, client, accessibility and visual/audio contracts remain authoritative. This document adds presentation concepts only.

## Production strategy

Build a small library of high-readability clips before pursuing cinematic complexity. The strongest animation is the one that communicates a useful state, survives a phone-sized screen and does not lie about gameplay.

Production order:
1. Threat anticipation, active and recovery readability.
2. Survivor locomotion and transitions.
3. Objective interaction feedback.
4. Match phase and result presentation.
5. Map atmosphere and optional cosmetic flourishes.

All timings, action windows, movement authority, hit regions and interaction outcomes must come from approved gameplay contracts. No animation marker may grant gameplay effects.

## Signature sequence storyboards

### SIG-01 — Warden: The Listening Stillness
**Priority:** P0 | **Context:** Neutral threat idle, only while the approved state is idle.

**Visual beats**
1. Establish a stable full-body silhouette.
2. Head or upper torso makes a restrained environmental listening adjustment.
3. Weight shifts subtly without changing the character's apparent location or readiness.
4. Motion settles back into the neutral pose.

**Design intent:** Create tension through controlled stillness rather than constant exaggerated movement.

**Constraints:** No fake attack wind-up, no concealed-player detection cue, no camera pull and no gameplay-range implication. Keep the idle readable at distance and in grayscale.

### SIG-02 — Warden: Telegraph-to-Recovery Performance
**Priority:** P0 | **Context:** A separately authored performance for each already-approved ability.

**Visual beats**
1. Neutral pose resolves into a distinct anticipation silhouette.
2. Torso, shoulders and limbs communicate the approved attack family and direction.
3. Active motion follows the approved action direction and danger footprint.
4. Resolution pose is selected only after authoritative hit, miss or counter state.
5. Recovery visibly completes before returning to the actionable locomotion state.

**Required variants:** ability-specific anticipation and active clips; shared recovery only where silhouettes and contact poses remain truthful; interruption variants only for approved outcomes.

**Constraints:** Do not invent abilities, timings, reach, root displacement or invulnerability. Do not use a generic flourish that makes different attacks look identical.

### SIG-03 — Survivor: Momentum Without Control Loss
**Priority:** P0 | **Context:** Approved walk, jog and sprint states.

**Visual beats**
1. Start transition communicates acceleration without root-locking input.
2. Loop maintains consistent stride and upper-body balance.
3. Direction change uses a compact lean and foot placement appropriate to the approved movement model.
4. Stop transition returns promptly to a controllable idle.

**Variants:** forward and directional locomotion as supported by the actual controller; start, loop, stop and turn transitions.

**Constraints:** Animation must not alter speed, acceleration, turning, collision or stamina. Validate for all supported avatar proportions.

### SIG-04 — Objective: Progress, Interruption, Confirmation
**Priority:** P0 | **Context:** Existing approved interactables only.

**Visual beats**
1. Character approaches and aligns to the validated interaction point.
2. Begin pose makes contact with the correct prop region.
3. Work loop communicates ongoing progress without implying completion.
4. On interruption or rejection, hands disengage and character returns to a controllable state.
5. Completion acknowledgement plays only after server-confirmed success.

**Variants:** shared approach/exit primitives plus prop-specific contact loops. Avoid one generic hand motion reused across visibly different tools or surfaces.

### SIG-05 — Match Phase: Atmosphere Transition
**Priority:** P1 | **Context:** Only phase transitions already defined by the match contract.

**Visual beats**
1. Existing ambience shifts subtly to establish transition.
2. Environmental secondary motion responds within approved visual/audio design.
3. Character and threat silhouettes remain readable throughout.
4. Transition settles into the new approved phase presentation.

**Constraints:** No new world event, objective, hazard, route, exposure change or tactical information. Transition must not delay player control or obscure a telegraph.

### SIG-06 — Results: A Clear Ending, Not a Long Cutscene
**Priority:** P1 | **Context:** Confirmed results screen only.

**Visual beats**
1. Short role-appropriate arrival or settle pose.
2. Stable tableau leaves outcome and contribution UI unobstructed.
3. Optional restrained idle variation while the results remain visible.
4. Reduced-motion mode uses a static or minimal-motion alternative.

**Constraints:** Never delay result comprehension, reward confirmation, return or rematch. Do not imply a reward before durable server confirmation.

## Reusable clip catalog

| Clip family | Suggested semantic keys | Priority | Notes |
|---|---|---:|---|
| Warden idle | Warden.Idle.Base, Warden.Idle.VariationA | P0 | Variation must not resemble anticipation |
| Warden locomotion | Warden.Move.Start, Loop, Stop, Turn | P0 | Preserve approved controller response |
| Warden ability | Warden.Ability.<Key>.Anticipation, Active, Recovery | P0 | One set per approved ability |
| Warden outcomes | Warden.Ability.<Key>.Hit, Miss, Countered, Interrupted | P0 | Play only from confirmed outcome |
| Survivor idle | Survivor.Idle.Base, VariationA | P0 | Keep silhouette stable |
| Survivor locomotion | Survivor.Move.Walk, Jog, Sprint, Start, Stop, Turn | P0 | Add directions only if supported |
| Survivor conditions | Survivor.Condition.<ApprovedState> | Conditional | Only approved states |
| Interaction | Shared.Interact.Approach, Begin, Loop, Exit, Confirmed | P0 | Confirmed is server-result gated |
| Cooperation | Shared.Assist.Approach, Loop, Exit, Confirmed | Conditional | Requires approved mechanic |
| Phase presentation | World.Phase.<ApprovedPhase>.Transition | P1 | No new match phases |
| Results | Character.Results.Arrive, Idle, ReducedMotion | P1 | Must not block result actions |
| Environment | Environment.<AssetFamily>.<Motion> | P2 | Cosmetic and low-cost |

Angle-bracket terms in semantic keys are placeholders, not literal asset IDs or approved ability names.

## Animation-state presentation matrix

| Current state | Allowed next presentation | Trigger source | Fallback |
|---|---|---|---|
| Idle | Locomotion, approved anticipation, interaction | Valid movement/action snapshot | Neutral idle |
| Locomotion | Idle, approved anticipation, interaction, approved condition | Valid movement/action snapshot | Safe locomotion loop |
| Anticipation | Active, approved cancellation/interruption | Authoritative action phase | Neutral recovery pose |
| Active | Recovery or confirmed outcome variant | Authoritative resolution | Safe recovery pose |
| Recovery | Idle or locomotion | Authoritative actionable state | Neutral idle |
| Interaction loop | Exit, confirmed completion | Valid interaction state/result | Controllable idle |
| Lobby/result pose | Idle variation or screen exit | Confirmed screen state | Static pose |

This is a presentation mapping only. The server state machine and its transition rules remain the source of truth.

## Clip handoff checklist

For each clip, record:
- Stable semantic key and short human-readable name.
- Character role, rig version and supported avatar scale.
- Start/end pose references and intended silhouette.
- Loop flag, track priority and blend-in/blend-out behavior.
- Interruptibility and authoritative state prerequisites.
- Root-motion policy and any approved root transform limits.
- Contact points and prop alignment requirements.
- Presentation-only marker names and paired cue IDs.
- Reduced-motion/low-effects fallback.
- Asset creator, source, license and revision.
- Validation clips, device matrix and review outcome.
- Rollback version and known limitations.

## Review scenarios

Every P0 clip should be reviewed in:
1. Phone-sized gameplay capture.
2. Grayscale and common color-vision simulations.
3. Low graphics and reduced-effects settings.
4. Audio-muted playback.
5. Crowded and partially occluded scenes.
6. Multiple avatar scales and supported input modes.
7. Interrupted transitions and rapid state changes.
8. Network delay/reconciliation scenarios where relevant.

Reviewers should answer: What state is the character in? What action is beginning or ending? Is the player still in control? Does the animation imply any range, safety or success that the authoritative state does not provide?

## Failure conditions

Reject or revise a clip if it:
- Hides or contradicts a threat telegraph.
- Implies a hit, counter, rescue, interaction completion or reward before confirmation.
- Changes perceived reach, collision, speed or invulnerability.
- Traps input or delays a required player action.
- Relies only on color or sound for critical information.
- Causes excessive camera motion, flashing or visual obstruction.
- Exposes concealed players or communicates unapproved tactical information.
- Has missing provenance, unverified asset IDs or no rollback path.

## Non-goals and authorization boundary

This catalog does not create animation files, Roblox assets, scripts, mechanics, map events or asset IDs. It does not authorize Studio execution, testing, upload, publishing or deployment. All content remains a design handoff until the owner approves the relevant dependencies and production gate.

## Next production gate

Select the first approved Warden ability and final rig, then produce a greybox anticipation/active/recovery storyboard against its existing authoritative timing and hit-region contract. Do not start detailed polish until readability review passes.

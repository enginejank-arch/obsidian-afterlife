# AFTERLIFE Animation Polish Pass and Secondary Motion Standards

**Status:** Design specification for future authoring and review  
**Scope:** Animation polish, secondary motion, contact clarity, and cleanup  
**Authority:** This document proposes presentation standards only. Existing approved gameplay, movement, interaction, and replication contracts remain authoritative. Unknown rig, character, prop, and asset details stay **TBD** until confirmed from the project vault.

---

## 1. Purpose

Define a repeatable polish pass that makes AFTERLIFE animations feel intentional without making them harder to read, less fair, or mechanically misleading.

The polish pass should improve:
- pose clarity and silhouette stability;
- believable weight transfer and follow-through;
- hand, foot, and prop contact;
- restrained secondary motion;
- clean starts, stops, and interruption recovery;
- consistency across character and environment animation families.

Polish is never permission to add gameplay behavior. No secondary movement may alter hit regions, reach, damage, stun, invulnerability, movement speed, action windows, objective progress, rescue state, extraction, or rewards.

## 2. Non-negotiable rules

1. **Primary action first.** The main pose and action read clearly before cloth, accessories, particles, or other secondary detail.
2. **Gameplay truth stays external.** Animation presents validated state. It does not determine whether an action succeeds.
3. **No hidden mechanical cues.** A decorative twitch, sound, prop bounce, or facial pose must not imply a hit, counter, objective completion, or safe window.
4. **No root-motion authority.** Do not use polish motion to move a gameplay character or change movement behavior. Root motion remains disabled for gameplay locomotion/combat unless a separate movement contract explicitly approves it.
5. **Interruption wins.** A canceled, replaced, or invalidated action must not finish a misleading flourish.
6. **Accessibility parity.** Essential meaning remains visible with audio off, reduced effects, grayscale, and reduced-motion settings.
7. **Unknowns remain unknown.** Rig topology, accessory setup, cloth simulation, prop attachment points, and exact timing values are TBD unless specified by approved source material.

## 3. Polish-pass order

Run the pass in this order. Do not polish details on top of a broken primary action.

| Pass | Review question | Failure signal |
|---|---|---|
| 1. Silhouette | Can the action be understood from the main pose? | Limbs merge, body line is unclear, prop hides intent |
| 2. Weight | Does the pose communicate a stable center of mass? | Weightless stops, unexplained leaning, floaty recovery |
| 3. Contact | Do hands, feet, and props appear to meet their intended surfaces? | Visible gaps, clipping, sliding, snapping |
| 4. Overlap | Do secondary parts settle after the main body? | Everything moves at once, or accessories keep moving after the action |
| 5. Transition | Can the clip enter and leave from realistic states? | Popping, frozen limbs, incompatible blend |
| 6. Interruption | Does the animation stop honestly when state changes? | Old action completes after cancellation |
| 7. Accessibility | Does the primary read survive reduced effects and audio off? | Meaning depends on shake, color, sound, or tiny detail |
| 8. Performance | Is the visual gain worth the runtime cost? | Expensive detail with little readable benefit |

## 4. Secondary-motion vocabulary

Use these terms consistently in animation briefs and review notes.

- **Follow-through:** A secondary part continues briefly after the main body changes direction.
- **Overlap:** Different body parts reach their pose at slightly different moments.
- **Settle:** Residual movement resolves into a stable pose.
- **Anticipation accent:** A small preparatory adjustment that supports an already readable primary action.
- **Contact response:** A visual adjustment that makes an already-authorized contact look deliberate.
- **Recovery compression:** A restrained return from an action pose toward a usable neutral or locomotion pose.
- **Idle drift:** Low-amplitude ambient motion that does not suggest movement input or gameplay state.

These are animation descriptions, not event definitions. They must not be used as triggers for gameplay logic.

## 5. Character polish standards

### 5.1 Warden

**Primary read:** deliberate threat, controlled commitment, and clear recovery.

Polish opportunities:
- let the torso establish direction before small accessory follow-through;
- preserve a readable attack silhouette throughout anticipation and active presentation;
- use restrained settling after a committed action;
- keep head and shoulder accents subordinate to the approved threat pose;
- make idle stillness intentional rather than filling every moment with motion.

Avoid:
- extra wind-up that could be mistaken for a longer gameplay telegraph;
- flourish after a canceled or invalidated action;
- accessory movement that obscures the active threat shape;
- recoil that implies a stun, hit, or counter when none was validated.

### 5.2 Survivor

**Primary read:** readable locomotion and condition presentation without false claims about capability.

Polish opportunities:
- preserve foot placement and body balance during locomotion transitions;
- use upper-body overlap to soften direction changes without changing travel;
- keep carried or worn items visually subordinate to the body silhouette;
- distinguish idle settling from movement initiation;
- keep condition accents consistent with the approved state presentation.

Avoid:
- exaggerated stumble that implies an unapproved injury or control loss;
- a recovery pose that suggests invulnerability or a guaranteed escape;
- foot sliding hidden by camera movement or effects;
- secondary motion that makes a stationary character appear to be moving.

### 5.3 Shared character standards

- Keep the head, hands, and action-relevant prop readable at gameplay camera distance.
- Avoid small facial or finger details as the sole carrier of essential information.
- Do not add unapproved carry, drag, heal, revive, rescue, or interaction gestures.
- If a rig cannot support a clean contact pose, document the limitation rather than inventing a new mechanic or attachment system.

## 6. Contact and prop polish

Contact animation may visually reinforce an approved interaction, but cannot establish or complete it.

### Hand contact
- Place the hand against the intended surface with a clear, stable silhouette.
- Avoid visible penetration, hovering, or last-frame snapping.
- Keep fingers simplified when detail reduces readability or increases rig cost.
- If the target moves or disappears, resolve through the approved interruption behavior.

### Foot contact
- Preserve believable planting during stationary weight shifts.
- Avoid sliding during locomotion transitions.
- Do not use foot locking to override authoritative character movement.
- Do not add displacement to make a pose look stronger.

### Prop contact
- Confirm the prop's approved attachment and interaction context before authoring.
- Keep the prop from hiding the hand or the action's important silhouette.
- Do not let a prop bounce or move imply objective progress or completion.
- If attachment behavior is unknown, mark the shot **TBD: attachment contract**.

## 7. Environment and accessory polish

Environmental animation and accessory motion should enrich atmosphere without competing with threat communication.

Recommended treatment:
- keep ambient loops low contrast and low amplitude;
- reserve strong motion for approved hazard telegraphs and state changes;
- avoid moving background elements through the character's key silhouette during critical actions;
- ensure decorative motion can be reduced or disabled where required;
- do not let debris, foliage, cloth, lights, or camera shake conceal a threat boundary or interaction target.

No environmental animation may create a false hazard, safe zone, collision, obstruction, or gameplay affordance.

## 8. Transition and interruption cleanup

Every polished clip or state family must be reviewed for:
- entry from expected locomotion and idle states;
- exit to expected locomotion, idle, or next approved action;
- cancellation during anticipation;
- cancellation during the active presentation;
- replacement by a higher-priority validated state;
- respawn, despawn, or character replacement;
- late, repeated, stale, or missing presentation updates.

When the source state is no longer valid:
1. stop presenting the obsolete action;
2. blend or snap only according to the approved transition policy;
3. clear transient secondary motion that belongs exclusively to the obsolete action;
4. avoid playing a completion flourish;
5. return to the state represented by the latest valid snapshot.

The AnimationStateController may present states from validated revisioned server snapshots and approved local locomotion. It must not decide damage, hit, counter, objective completion, extraction, rescue, or reward.

## 9. Review tests

Use these tests during future asset review. They are review scenarios, not claims that any runtime test has been performed.

| Test | Setup | Pass condition |
|---|---|---|
| Thumbnail read | View the primary pose at small size | Main action remains recognizable |
| Silhouette only | Remove textures and decorative effects | Threat and interaction shapes remain clear |
| Audio off | Mute all sound | Essential action meaning remains visible |
| Reduced effects | Disable optional effects and shake | Primary pose and state remain understandable |
| Grayscale | Remove color distinction | Shape, timing, and contrast still communicate |
| Interruption | Replace the source state mid-clip | Obsolete action does not complete misleadingly |
| Contact frame | Inspect hand, foot, and prop contact | No obvious gap, clipping, or snap |
| Camera distance | Review at intended gameplay distance | Important detail remains visible without zoom |
| Loop seam | Inspect idle and ambient loop boundaries | No visible pop or abrupt reset |
| Performance review | Compare detail against visual benefit | Secondary detail remains proportionate |

## 10. Polish defect labels

Use these labels in review notes:

- **SILHOUETTE:** Primary action is difficult to parse.
- **WEIGHT:** Body balance or momentum feels inconsistent.
- **CONTACT:** Hand, foot, or prop contact is visibly incorrect.
- **OVERLAP:** Secondary motion is mistimed or distracting.
- **TRANSITION:** Entry, exit, or blend produces a pop.
- **INTERRUPTION:** Obsolete animation continues after state replacement.
- **MISLEADING:** Presentation implies an unapproved gameplay result.
- **ACCESSIBILITY:** Essential meaning is lost under an accessibility setting.
- **COST:** Detail adds complexity without meaningful readability gain.
- **UNKNOWN:** Required rig, state, attachment, or timing contract is not documented.

Each defect should include the clip/state name, the observed frame or moment, the expected presentation, and a capture when available.

## 11. Handoff checklist

Before a polished animation is considered ready for a future implementation handoff, record:

- [ ] Clip and state names follow the approved registry convention.
- [ ] Primary action reads at gameplay camera distance.
- [ ] Silhouette remains clear during the entire important phase.
- [ ] Contact has been reviewed where applicable.
- [ ] Secondary motion is subordinate to the primary action.
- [ ] Entry and exit states are documented.
- [ ] Interruption behavior is documented.
- [ ] No gameplay authority is embedded in animation markers or motion.
- [ ] Audio-off and reduced-effects readability are documented.
- [ ] Grayscale and reduced-motion review is documented.
- [ ] Performance cost and optional detail are recorded.
- [ ] Unknowns and required owner decisions are explicit.

## 12. Not included

This document does not authorize or provide:
- animation asset files, rig edits, scripts, code, or asset IDs;
- new gameplay mechanics or character abilities;
- changes to hitboxes, movement, action timing, or server authority;
- new camera behavior or camera shake rules;
- unapproved physics, cloth, or procedural animation systems;
- Studio execution, runtime testing, upload, or deployment.

## 13. Open inputs

The following must be confirmed from approved project material before production:
- supported character rigs and their available joints;
- approved prop and accessory attachment contracts;
- exact animation state names and transition priorities;
- camera distance and supported device presentation targets;
- which secondary effects are optional under reduced-effects settings;
- any per-character constraints not already documented.

Until confirmed, treat these as **TBD**, not assumptions.

---

**Deliverable type:** Written animation polish specification.  
**Implementation status:** Not implemented or runtime-tested.

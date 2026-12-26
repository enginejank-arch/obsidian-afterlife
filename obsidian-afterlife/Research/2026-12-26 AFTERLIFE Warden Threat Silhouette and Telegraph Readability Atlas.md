# AFTERLIFE Warden Threat Silhouette and Telegraph Readability Atlas

**Status:** Written animation-design reference  
**Scope:** Visual silhouette studies for threat actions already approved by the project  
**Authority:** This atlas does not invent, approve, or define attacks. Populate it only with attack families and timing already established in authoritative project specifications.

## 1. Purpose

A threat animation must be readable before it is beautiful. Players need to distinguish the broad shape of an approved threat, understand its presentation phase, and retain enough visual clarity to respond. The silhouette should communicate the action without relying on tiny details, color alone, sound alone, or hidden animation knowledge.

This atlas gives animators and reviewers a repeatable way to assess threat silhouettes. It deliberately avoids assigning new attack names, ranges, timings, hit regions, or effects.

## 2. Authority and fairness rules

- The approved gameplay specification defines the threat action, its valid phases, timing, and hit region.
- The server-authoritative action state controls the client presentation.
- The animation must not determine whether an attack hits, misses, damages, stuns, or can be countered.
- The animation must not change reach, hitboxes, action windows, movement speed, invulnerability, or collision.
- A telegraph's visible body shape must not imply a different hit region or larger reach than the approved action.
- Presentation markers may synchronize cosmetic sounds or effects only.
- Do not add a new attack family because a pose study looks compelling.
- If the source specification does not define an action or its phase boundaries, mark the study blocked for owner clarification.

## 3. Four-phase silhouette review

Every approved threat action must be reviewed through its established phases:

| Phase | Silhouette goal | Must avoid |
|---|---|---|
| Anticipation | Make the beginning of the approved threat legible | Premature active pose or invented warning |
| Active | Preserve the action shape defined by the approved threat | Visual reach beyond the approved hit region |
| Resolution | Clearly show the committed motion resolving | Extra impact or hit confirmation |
| Recovery | Return toward a valid neutral or next state | Recovery that implies protection or a new action window |

These are presentation review goals. Exact phase boundaries and gameplay consequences remain owned by the authoritative action specification.

## 4. Silhouette construction principles

### A. Outer contour first
- Review the character as a solid dark shape with no texture or color.
- Keep the primary action limb distinguishable from the torso.
- Avoid limb overlap that hides the action's direction.
- Preserve head, shoulder, torso, and hip separation where needed for orientation.

### B. Direction second
- Make the apparent direction of the approved action understandable.
- Avoid posing that suggests a different travel direction from the actual action.
- Keep the body orientation consistent with the approved threat presentation.

### C. Contact and reach third
- Keep the acting limb's path consistent with the approved hit region.
- Do not extend fingers, hands, tools, or shoulders beyond the approved visual reach.
- Do not use camera framing to exaggerate the apparent range.

### D. Detail last
- Add clothing folds, facial nuance, and secondary motion only after the silhouette reads.
- Decorative detail must not obscure the action limb or phase distinction.
- Essential readability must survive grayscale and reduced-effects settings.

## 5. Approved-action study cards

Create one card for each attack family already present in the approved project specification. Do not treat the following cards as a list of new attacks.

### Study card template

**Approved action name:** [exact source name]  
**Source specification:** [vault path and section]  
**Character rig:** [supported rig]  
**Approved action direction:** [source-defined direction]  
**Approved hit-region reference:** [source reference]  
**Anticipation silhouette:** [pose description]  
**Active silhouette:** [pose description]  
**Resolution silhouette:** [pose description]  
**Recovery silhouette:** [pose description]  
**Primary limb visibility:** [clear / revise / blocked]  
**Body orientation readability:** [clear / revise / blocked]  
**Reach consistency:** [pass / fail / blocked]  
**Small-screen result:** [pass / revise / blocked]  
**Open questions:** [owner decisions]

### Pose description prompts
For each phase, describe:
- Which body parts form the outer contour?
- Which limb is the primary action limb?
- Is the action direction clear without color?
- Does the torso obscure the acting limb?
- Does the pose imply reach, force, or displacement not present in the source?
- Can a player distinguish the phase at normal gameplay camera distance?

## 6. Telegraph contrast between action families

When multiple approved actions exist, compare their silhouettes side by side.

A useful comparison should test:
- Different primary limb contours.
- Different body orientation where the source action supports it.
- Distinct anticipation shapes.
- Distinct active silhouettes.
- Recovery poses that do not resemble a fresh anticipation.
- Consistent visual language for the same phase across action families.

Do not manufacture differences through color flashes, camera shake, large effects, or exaggerated movement if the underlying pose remains ambiguous. Those additions can obscure rather than solve a silhouette problem.

## 7. Camera-distance and accessibility review

Review every approved threat silhouette in:
1. Full character view.
2. Normal gameplay camera distance.
3. Small-screen mobile presentation.
4. Grayscale.
5. Reduced visual effects.
6. Audio disabled.

Acceptance questions:
- Is the acting limb visible?
- Is the action direction distinguishable?
- Can anticipation be separated from active motion?
- Does the active pose preserve the approved reach?
- Does the sequence remain understandable without sound?
- Do effects conceal the character's outline?
- Does a reduced-effects presentation retain the essential warning?

Color may reinforce a cue but cannot be its only carrier. Audio may reinforce a cue but cannot be its only carrier.

## 8. Common silhouette defects

- **THREAT-SILHOUETTE-OVERLAP:** Acting limb merges into the torso or another limb.
- **THREAT-DIRECTION-AMBIGUOUS:** The action direction is difficult to identify.
- **THREAT-PHASE-CONFUSION:** Anticipation, active, resolution, or recovery are visually confused.
- **THREAT-REACH-MISMATCH:** Pose implies reach beyond the approved hit region.
- **THREAT-FORCE-MISMATCH:** Acting exaggeration implies unapproved force or displacement.
- **THREAT-EFFECT-OBSCURES:** Particles, lighting, or motion blur hide the action silhouette.
- **THREAT-CAMERA-DEPENDENCY:** The cue only reads from a favorable camera angle.
- **THREAT-MOBILE-LOSS:** Essential shape distinction disappears at mobile scale.
- **THREAT-COLOR-DEPENDENCY:** The action cannot be understood in grayscale.
- **THREAT-AUDIO-DEPENDENCY:** The warning cannot be understood with audio disabled.
- **THREAT-RECOVERY-FALSE-TELEGRAPH:** Recovery resembles a new anticipation and creates ambiguity.

## 9. Review capture matrix

| Capture | Required view | Evidence to retain |
|---|---|---|
| Silhouette pass | Flat, untextured character shape | Four phase stills |
| Motion pass | Full sequence at normal speed | Continuous clip |
| Gameplay-distance pass | Normal camera distance | Phase readability clip |
| Mobile pass | Smallest supported presentation | Phase readability clip |
| Grayscale pass | No color distinction | Four phase stills |
| Reduced-effects pass | Optional effects minimized | Continuous clip |
| Audio-off pass | No audio cue | Continuous clip |
| Interruption pass | Newer valid state interrupts sequence | Transition clip |

Each capture should identify the exact approved action and source revision. Do not present a concept study as a validated in-game result.

## 10. Acceptance gate

A silhouette study is ready for handoff only when:
- It maps to an exact approved action in the vault.
- All four phases follow the approved action's phase contract.
- The acting limb and action direction are readable.
- The pose does not imply additional reach, force, or displacement.
- The sequence remains readable at gameplay distance and mobile scale.
- Grayscale, reduced-effects, and audio-off reviews preserve essential meaning.
- Effects do not obscure the primary silhouette.
- Interruption behavior resolves to the newest valid state.
- Any missing source definition is recorded as blocked rather than guessed.

## 11. Unresolved source inputs

The following must be supplied by the approved project specification before a study can be completed:
- Exact inventory of approved Warden threat actions.
- Exact source-defined action names and revisions.
- Phase timing and transition authority.
- Approved hit-region references.
- Supported character rigs and proportions.
- Normal and minimum gameplay camera distances.
- Platform-specific readability requirements.

---

**Vault note:** This is a written silhouette and telegraph review atlas only. It does not add attacks, animation files, effects, scripts, or gameplay behavior.

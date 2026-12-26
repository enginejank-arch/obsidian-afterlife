# AFTERLIFE Wave 1 Animation Specification Matrix

**Created:** 26 December 2026  
**Status:** Design-only specification; provisional durations and presentation guidance, not owner-approved gameplay timing.  
**Destination:** Obsidian vault / Research  
**Scope:** Wave 1 animation design for The Forgotten Valley and The Hollow Forest. Vault-only: no Roblox assets, animation IDs, rigs, Lua modules, tests, Studio actions, publishing, or deployment were created.

## 1. Production objective

Wave 1 makes the most important gameplay states understandable before adding decorative animation volume:

1. Threat intent, commitment, active phase, and recovery.
2. Disaster warning, imminent danger, active hazard, and safe resolution.
3. Survivor condition and locomotion.
4. Objective interaction progress and interruption.
5. Individual escape progress and result.
6. Hazard warning and clearance.

**Authority rule:** gameplay services own state, validation, timing, damage, movement, objective progress, and outcomes. Animation is a client-side representation of authoritative state. An animation must never grant an outcome or decide when a gameplay event is valid.

## 2. Provisional timing language

The ranges below are animation-authoring starting points only. They are not combat balance, server windows, or approved interaction durations. The authoritative gameplay phase may be shorter or longer and must drive the visual playback rate, hold, or transition.

| Motion class | Provisional authoring range | Guidance |
|---|---:|---|
| Tiny state acknowledgement | 0.15–0.35 s | One readable accent, then settle |
| Short anticipation | 0.35–0.80 s | Enough time to identify intent; test under latency |
| Major attack anticipation | 0.55–1.10 s | Keep silhouette stable and direction clear |
| Impact/commit accent | 0.12–0.30 s | Crisp pose; do not imply extra hit frames |
| Recovery transition | 0.30–0.85 s | Follow the real recovery state |
| Repeating interaction loop | 0.80–1.60 s | Seamless loop with visible progress supplied separately |
| Traversal transition | 0.25–0.70 s | Match validated movement, not the reverse |
| Escape presentation | 0.50–1.20 s | Keep interruptibility and control return explicit |

For every candidate, test at 0.75x, 1.0x, and 1.25x playback and with abrupt state changes. Do not stretch an animation across an authoritative phase if doing so creates false information.

## 3. Wave 1 specification matrix

| ID | Candidate | State entry | Visual beats | Exit / interruption | Root motion | Replication |
|---|---|---|---|---|---|---|
| W1-HF-01 | Warden lunge language | Threat state enters wind-up for the approved lunge ability | Acquire direction → compress/load → commit forward → active pose → recovery | Transition only on authoritative phase change; interrupted/stunned uses a distinct reaction | No animation-authored displacement; validated movement system owns travel | Replicate meaningful threat state and phase changes; local clients render the same phase |
| W1-HF-02 | Warden sweep / area-threat language | Approved sweep or area ability enters telegraph | Broad directional load → unmistakable commit → active arc/area pose → recovery | Cancel/interruption must not resemble a hit; recovery ends only when authoritative state says so | No root-motion hitbox or displacement | Replicate ability identity, target direction/region when permitted, and phase |
| W1-FV-01 | Disaster warning cycle | DisasterController enters warning phase for a specific hazard | Distant environmental build → localized imminent cue → active world response → recede/settle | Cleared/settled state has a unique visual end; a new hazard restarts the cycle | No character root motion; props use authored transforms or bounded event-driven motion | Replicate hazard phase and stable hazard identity, not every decorative particle |
| W1-SV-01 | Survivor condition locomotion | Authoritative survivor condition changes | Healthy baseline; exhaustion shoulder/breath change; injury asymmetry; recovery blend | Blend back immediately when condition clears; never trap movement in a long transition | Character controller owns all displacement | Replicate condition state only; locomotion blend is locally rendered |
| W1-OB-01 | Objective interaction state set | Objective adapter confirms the local player's valid interaction state | Available idle → active loop → interrupted / blocked / complete acknowledgement | Exit on authoritative response; cancel loop immediately on interruption or loss of validity | No root motion; preserve player control as contract permits | Replicate objective state/progress through its owner; clients do not infer completion from clip end |
| W1-EX-01 | Individual escape interaction | EscapeCoordinator confirms this participant may begin extraction | Ready cue → short interaction start → mechanism response → threshold crossing → escaped acknowledgement | Interruption returns to the valid prior state; escaped presentation only after participant outcome is authoritative | No root-motion extraction or teleport; movement/transition service owns crossing | Replicate per-participant outcome and extraction phase; do not infer match result |

## 4. Detailed animation briefs

### W1-HF-01 — Warden lunge language

**Purpose:** communicate a committed directional threat and its true recovery without promising a counter window that does not exist.

- Entry: client receives the authoritative lunge ability and phase.
- Anticipation: Warden's torso and center of mass visibly load; head/upper body establish direction.
- Commit: one decisive forward action. The pose must remain distinguishable from ordinary pursuit.
- Active: hold or play the authored active pose only for the authoritative active phase.
- Recovery: visibly absorb the motion and return to locomotion.
- Interrupt: use a unique stun/cancel reaction, never a successful-hit reaction.
- Root motion: disabled for gameplay displacement. Movement service controls actual travel.
- Fallback: preserve body lean and pose timing with particles, camera effects, and secondary motion disabled.
- Acceptance: a new player can distinguish pursuit from lunge anticipation in grayscale at normal mobile camera distance.

### W1-HF-02 — Warden sweep and area-threat language

**Purpose:** make the direction and boundary of a broad threat legible.

- Sweep anticipation loads the shoulder/torso and exposes the attack plane.
- Commit is a clean horizontal action with no extra flourish that hides its direction.
- Area-threat anticipation uses a planted stance and deliberate outward gesture; a separate UI/world cue communicates the actual boundary.
- Recovery is not a vulnerability promise. Match it to the real ability state.
- Never rely on particles, color, audio, or camera shake as the sole warning.
- Acceptance: the safe response remains understandable with reduced effects and reduced motion.

### W1-FV-01 — Disaster warning cycle

**Purpose:** make environmental escalation legible without turning the environment into a false source of gameplay truth.

- Pressure front: broad distant mass develops against stable landmarks.
- Flash flood: waterline and debris motion communicate direction and scale; UI/world hazard boundary remains explicit.
- Grid blackout: lights fail in an authored sequence; darkness must not be the only indication of danger.
- Structural shock: props flex briefly, then settle; critical shelter validity is communicated by explicit state feedback.
- End state: recede/settle is visually distinct from a new warning.
- Use event-triggered prop motion and bounded loops; avoid continuous physics simulation for decorative pieces.
- Acceptance: hazard phase is still understandable on low graphics and without post-processing.

### W1-SV-01 — Survivor condition locomotion

**Purpose:** communicate condition while preserving precise movement and input.

- Healthy: standard locomotion baseline.
- Exhausted: restrained breath/shoulder change; do not exaggerate stride to the point of misrepresenting speed.
- Injured: readable asymmetry; maintain silhouette and directional clarity.
- Recovery: short blend to healthy baseline when authoritative state changes.
- Any downed/disabled locomotion is excluded until the owner-approved survivor-state contract defines that state.
- Condition must also be represented with UI/icon/text. Never use animation or hue alone.
- Acceptance: state reads at small scale without hiding aim, direction, or nearby hazards.

### W1-OB-01 — Objective interaction state set

**Purpose:** show what the objective is doing without letting a clip become the transaction.

- Available: restrained idle motion.
- Active: seamless loop; progress indicator is driven by authoritative objective progress.
- Interrupted: immediate loop exit and clear acknowledgement.
- Blocked: stable pose plus explicit reason text/icon.
- Complete: one concise confirmation, then persistent completed presentation.
- No animation end event may award progress or complete the objective.
- Acceptance: loss of validity or interruption immediately stops the active loop; the player is not trapped by presentation.

### W1-EX-01 — Individual escape interaction

**Purpose:** distinguish one participant's extraction from the match's overall result.

- Ready: local affordance only after valid eligibility is confirmed.
- Interacting: brief, interruptible preparation and mechanism response.
- Crossing: presentation follows the actual validated movement/transition.
- Escaped: show only after the participant's escaped outcome is authoritative.
- Match result remains a separate MatchService/MatchResultsService decision.
- Do not imply that one participant's escape completes the entire match.
- Acceptance: reconnect, interruption, and partial-player escape scenarios do not create a false escaped pose or result.

## 5. Shared blend and interruption rules

- State changes outrank animation completion callbacks.
- Stop or crossfade out of a loop as soon as its owning state becomes invalid.
- Use a distinct transition for cancellation, interruption, stun, successful completion, and ordinary recovery.
- Avoid long blend-outs on critical threat or movement changes.
- Keep locomotion direction and control response readable during all blends.
- Do not let cosmetic idle layers override attack, injured, interaction, or escape priority.
- Do not replicate decorative bone motion as a gameplay protocol.
- If animation playback fails, the gameplay state and UI cues must remain correct.

## 6. Contract dependencies and unresolved decisions

The vault's current design handoffs record important ownership gaps. These must be resolved before implementation-ready animation timing is claimed:

1. **Combat and survivor state:** current source review found no complete CombatService, SurvivorStateService, or HealthService owner. Downed, revive, elimination, and individual escape state ownership require reconciliation.
2. **Escape policy:** one/all/threshold escape victory policy, downed/revive values, and reconnect policy remain owner decisions. The animation must not encode a guessed rule.
3. **Threat ability phase contract:** candidate ability IDs and telegraph/counterplay requirements exist as design proposals. Exact numeric balance and effect ownership remain unapproved.
4. **Objective adapter:** animation must consume confirmed objective state/progress. It cannot assume a client interaction request succeeded.
5. **Disaster phase:** warning/imminent/active/receding phases need stable authoritative identifiers and explicit end conditions before client timing is bound to them.

Related vault notes:
- [[AFTERLIFE Animation Idea Library and Production Blueprint]]
- [[Architecture/AFTERLIFE Combat State Individual Escape and Match Outcome Handoff]]
- [[Architecture/AFTERLIFE Threat Ability Catalog and Counterplay Handoff]]
- [[Architecture/AFTERLIFE Objective Interaction Adapter and Map Graph Design Handoff]]
- [[API Contracts/ThreatService - API Contract]]
- [[API Contracts/ObjectiveService - API Contract.]]

## 7. Device, accessibility, and performance acceptance

- Mobile: evaluate at normal third-person camera distance with touch controls visible.
- Low graphics: retain silhouette, phase, and direction without particles, post-processing, or secondary prop motion.
- Reduced motion: replace camera impulses, large environmental sweeps, and repeated high-amplitude movement with restrained state cues.
- Reduced flash: no rapid high-contrast flashing; provide stable icon/text equivalents.
- Color independence: every critical state uses shape, motion, spatial placement, or text in addition to hue.
- Performance: share rigs and animation grammar; distance-cull ambient motion; avoid per-frame replicated decorative changes.
- Camera: no forced long camera lock or shake during live danger.
- Cosmetics: do not obscure threat direction, role silhouette, interaction affordances, or accessibility cues.

## 8. Wave 1 acceptance checklist

- [ ] State owner and state identifier are documented.
- [ ] Entry, loop, exit, cancel, interruption, and recovery are specified.
- [ ] Gameplay phase timing is authoritative and separate from clip duration.
- [ ] Root-motion policy is explicit and does not grant movement.
- [ ] Replication includes meaningful state, not decorative bone updates.
- [ ] Grayscale and mobile silhouette tests pass.
- [ ] Low-effects and reduced-motion alternatives are defined.
- [ ] UI/icon/text provides equivalent critical information.
- [ ] Animation failure cannot block or falsify gameplay.
- [ ] Owner decisions and unresolved contracts are recorded.
- [ ] Studio prototype, device tests, and playtest evidence are added before marking production-ready.

## 9. Evidence status

This is a rig-neutral design specification derived from the existing animation blueprint and the combat/escape and threat handoffs. It is not a production implementation. Timing ranges are provisional authoring suggestions. No rigs, clips, asset IDs, source code, tests, Studio/runtime validation, publishing, deployment, or human playtesting were performed.

**Next vault work package:** after owner decisions and contract reconciliation, define the animation priority/blend table and per-ability phase-to-presentation mapping. Do not invent unresolved API fields or gameplay timing to complete that table.

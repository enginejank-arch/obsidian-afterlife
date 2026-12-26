# AFTERLIFE HUD Concepts — Tactical Readability and Team Flow

**Date:** 26 December 2026  
**Status:** New design proposals for owner review; not approved implementation.  
**Extends:** [[AFTERLIFE HUD Design System and Screen Concepts]], [[AFTERLIFE HUD Screen Concepts Expansion]] and [[AFTERLIFE HUD Concepts - Field Intelligence and Moment-to-Moment Clarity]].  
**Boundary:** Vault documentation only. No images, UI assets, code, Studio work, tests, playtests or deployment.

## 1. Purpose

HUD-01 through HUD-22 cover core match surfaces, discovery, exposure, hazards, carried items, team pings, escape state and reconnect reconciliation. This pack explores another layer: making immediate tactical information legible without turning the screen into a wall of warnings.

All concepts below are proposals. They are conditional on the relevant gameplay feature, authoritative state and owner approval. They do not assert that an unapproved mechanic exists.

## 2. New concepts

### HUD-23 — Threat Telegraph Readability Layer
**Priority:** P0 if threats have readable attack/ability tells · **Context:** Threat encounter

**Player promise:** understand the category and urgency of a visible threat action, with enough time to make a meaningful response.

**Composition**
- A compact, threat-authored cue appears only when the threat action is legitimately observable.
- Use a consistent hierarchy for wind-up, imminent, resolving and interrupted states.
- Prefer a clear icon plus short action label; use directional framing only when the threat's direction is actually known to the player.
- Keep the cue near the relevant world event without covering the threat or the player's controls.

**Behavior and fairness**
- The client presents an authored tell; it does not predict or invent an attack.
- Do not reveal hidden cooldowns, target selection, exact range or private AI state.
- If the tell is interrupted or superseded, clear it promptly and show the correct resulting state.
- Accessibility alternatives must not make the cue earlier or more informative than the approved gameplay tell.

**Acceptance questions**
- Can a player identify the threat action category at phone scale?
- Does the cue communicate urgency without guaranteeing a successful dodge or escape?
- Is hidden threat state kept hidden?

### HUD-24 — Objective Ownership and Handoff
**Priority:** P1 if objectives can be assigned or handed between players · **Context:** Cooperative tasks

**Player promise:** know who is currently responsible for an objective and whether a handoff actually succeeded.

**Composition**
- A small responsibility label appears in the objective detail surface, not as a permanent floating label above every teammate.
- States: Unassigned, Assigned to You, Assigned to Teammate, Handoff Pending, Handoff Confirmed.
- Show only the minimum teammate identity needed for coordination.
- A handoff confirmation includes the new owner and objective name.

**Behavior and privacy**
- Assignment and handoff are server-authoritative.
- A local tap is not confirmation; pending remains visible until the authoritative result arrives.
- If the assigned teammate leaves or becomes unavailable, show Unassigned/Needs Attention only when that state is confirmed.
- Respect teammate privacy and any approved anonymous/role-based presentation.

**Acceptance questions**
- Can the team tell who owns the task without opening a roster?
- Can a failed or stale handoff be distinguished from a confirmed one?

### HUD-25 — Contextual Interaction Affordance
**Priority:** P0 · **Context:** Nearby usable world objects

**Player promise:** know what can be interacted with, what action is available and which input currently activates it.

**Composition**
- One focused prompt for the best eligible nearby interaction, with a clear verb and current input glyph.
- Secondary eligible interactions appear only when ambiguity genuinely requires a choice.
- Show a short object name where it helps distinguish similar targets.
- Keep the prompt anchored near the object while avoiding overlap with crosshair, subtitles and mobile controls.

**Behavior and fairness**
- Prompt eligibility comes from the approved interaction contract and current server-confirmed object state.
- Revalidate the target when the player activates it; the prompt is not a promise that the action will succeed.
- Distinguish Out of Range, Busy, Locked and Unavailable only when the reason is known and safe to disclose.
- Input glyphs update after rebinding or device switching.

**Acceptance questions**
- Can a player identify the action and input without trial-and-error?
- Does the prompt disappear when the target is no longer valid?
- Are mobile and controller affordances equally clear?

### HUD-26 — Team Formation and Separation Awareness
**Priority:** P1 if distance/separation is a meaningful team mechanic · **Context:** Cooperative movement

**Player promise:** understand whether teammates are nearby, separated or regrouping without exposing exact positions through walls.

**Composition**
- A compact team status label uses broad states such as Together, Spread or Regrouping only if those states are part of approved design.
- Optional teammate direction appears only when permitted by line-of-sight or an explicit game rule.
- Avoid permanent exact-distance meters unless distance is a deliberate player-facing mechanic.
- A regroup cue is temporary and can be dismissed or muted where appropriate.

**Behavior and fairness**
- Do not reveal hidden teammate positions or movement through occlusion.
- Use server-approved visibility and party membership.
- Avoid punishing players with constant alarms; communicate only meaningful transitions.
- Never imply that all teammates are safe merely because the group is close.

**Acceptance questions**
- Does the cue help coordination without becoming wall-hack information?
- Can players understand the broad state without color alone?

### HUD-27 — Objective Step and Dependency Clarity
**Priority:** P0 when objectives contain ordered steps or prerequisites · **Context:** Multi-stage objective

**Player promise:** understand the current step, what is blocking progress and what becomes available next.

**Composition**
- Show one active step, a concise completion count and at most one immediate prerequisite.
- Completed steps collapse into a compact progress summary.
- Blocked state includes a short reason only when that reason is authoritative and intended to be public.
- Optional expanded detail lists the remaining steps without overwhelming the active match view.

**Behavior and fairness**
- Progress derives from authoritative objective state and revision.
- Do not optimistically complete steps from local animation or proximity.
- Distinguish Blocked, In Progress, Complete and Unknown.
- Hidden steps remain hidden until their discovery/visibility condition is satisfied.

**Acceptance questions**
- Can a player answer “what do we do next?” in one glance?
- Does the display avoid revealing undiscovered dependencies?

### HUD-28 — Round Tempo and Transition Readiness
**Priority:** P1 · **Context:** Match phase changes

**Player promise:** understand the current match phase and prepare for a confirmed transition without confusing flavor messaging for a timer.

**Composition**
- A quiet phase label identifies the current state.
- A transition notice appears only when the server announces a real upcoming transition.
- If a countdown exists, show the authoritative value and label what it counts down to.
- After transition, the HUD settles into the new phase and removes obsolete prompts.

**Behavior**
- States: Phase Active, Transition Announced, Transitioning, New Phase, Unknown.
- Do not derive a countdown from a local animation.
- If a transition is delayed or cancelled, replace the previous notice with the confirmed state.
- Avoid unnecessary full-screen interruption during active danger.

**Acceptance questions**
- Can players distinguish current phase from next phase?
- Does a cancelled or delayed transition update cleanly?

### HUD-29 — Team Resource Commitment
**Priority:** P1 if shared resources or team-funded actions exist · **Context:** Cooperative resource decision

**Player promise:** understand the cost and team consequence before committing a shared resource.

**Composition**
- A confirmation surface names the action, resource cost and resulting team-level effect.
- Show the current available amount and the amount that will remain after the action, only when both are authoritative.
- For contested or irreversible choices, require a deliberate confirm step.
- A compact receipt reports Pending, Confirmed or Rejected.

**Behavior and fairness**
- Resource ownership, balance, eligibility and spending are server-authoritative.
- Do not subtract resources visually before confirmation.
- Prevent duplicate spending through stable operation identity and server-side idempotency.
- Never imply unanimous consent unless the rules actually require and confirm it.

**Acceptance questions**
- Can a player see the cost and consequence before committing?
- Are duplicate requests safe under latency and reconnect?
- Is the action's scope (personal or shared) explicit?

### HUD-30 — Alert Priority and Interruption Manager
**Priority:** P0 · **Context:** Multiple simultaneous HUD alerts

**Player promise:** receive the most important actionable information first, without losing lower-priority facts.

**Composition**
- A single alert lane prioritizes urgent, actionable events over informational and celebratory messages.
- Alerts have explicit severity, expiry and interruption policy.
- Non-urgent notices queue or collapse into a small activity log.
- Persistent critical state remains visible until resolved or acknowledged, without repeatedly flashing.
- The alert lane never covers core movement, aim, interaction or accessibility controls.

**Behavior and accessibility**
- Priority is based on authored event type and gameplay consequence, not arbitrary arrival order.
- Deduplicate repeated events with the same identity/revision.
- Reduced-motion mode uses stable changes and concise text rather than pulsing or shaking.
- Sound, visual and haptic channels are supplemental and individually configurable.
- Never suppress a critical safety or match-state message merely because a lower-priority alert is on screen.

**Acceptance questions**
- Can a player identify the single most urgent action during alert overlap?
- Are queued notices still available after the immediate danger passes?
- Does the system avoid alert fatigue during repeated events?

## 3. Shared interaction and alert rules

| Rule | Required behavior |
|---|---|
| One primary focus | Avoid presenting several equally dominant actions at once |
| Pending is not success | Requests remain neutral until authoritative confirmation |
| Known reason only | Never invent a rejection, blocker or failure explanation |
| Stable identity | Repeated events are deduplicated by authoritative event/action identity |
| Input parity | Current glyph and action mapping follow the active device and remapping |
| No hidden-state leak | Visibility follows player permissions and discovery rules |
| Recoverable uncertainty | Unknown/stale states remain explicit and use an approved recovery path |

## 4. Cross-device and accessibility notes

- Mobile: prioritize reachable interaction prompts, preserve camera/movement space and use concise labels instead of tiny dense status clusters.
- Gamepad: provide a deterministic focus path, visible focus ring, consistent confirm/back behavior and no hover-only information.
- Keyboard/mouse: display current remapped bindings and avoid requiring a precise pointer hover for essential prompts.
- Localization: allow labels to expand; never truncate the action verb or state into ambiguity.
- Accessibility: support scalable text, high contrast, color-vision differences, reduced motion and captions/visual equivalents for audio cues.
- Avoid communicating urgency solely through screen shake, blur, color, sound or haptics.
- Alert duration and interruption must be tested against real play context before approval.

## 5. Data authority, ordering and privacy gates

Before approval for implementation:
1. Map each displayed fact to its authoritative state field or event.
2. Define revision ordering, event identity and deduplication behavior.
3. Separate local focus/selection from server-owned objective, threat, resource and match state.
4. Specify visibility permissions for threat tells, teammate state, objectives and shared resources.
5. Define stale, pending, rejected and unknown presentation for every action.
6. Define alert severity, expiry, queueing and interruption policy in one shared contract.
7. Confirm device glyphs, remapping and accessibility alternatives.
8. Identify which concepts depend on mechanics that are not yet approved; omit those surfaces until the mechanic is approved.

## 6. Suggested design review order

| Order | Concept | Review reason |
|---|---|---|
| 1 | HUD-30 Alert Priority Manager | Prevents competing notices from obscuring urgent play |
| 2 | HUD-25 Contextual Interaction | Core moment-to-moment usability across all devices |
| 3 | HUD-23 Threat Telegraph | High fairness and readability sensitivity |
| 4 | HUD-27 Objective Dependency | Reduces confusion in multi-step tasks |
| 5 | HUD-28 Round Tempo | Keeps phase transitions truthful and legible |
| 6 | HUD-24 Objective Handoff | Requires clear ownership and idempotent transfer |
| 7 | HUD-26 Team Separation | Must pass strict hidden-position fairness review |
| 8 | HUD-29 Shared Resource Commitment | Requires an approved shared-resource mechanic |

## 7. Owner decisions required

- Which threat actions have player-visible telegraphs, and what information is intentionally exposed?
- Can objectives be assigned or handed off between teammates?
- Which world objects use the common interaction prompt, and what are their failure states?
- Is team separation a designed mechanic or should no separation indicator exist?
- Which objectives have ordered dependencies and which steps are hidden until discovered?
- Which match phases have real transition deadlines?
- Are shared resources or team-funded actions in scope?
- What severity taxonomy and interruption rules should all HUD notices share?

**Truth status:** eight new HUD proposals only (HUD-23 through HUD-30). No feature existence is assumed, no owner approval is implied, and no implementation, testing or runtime verification has occurred.

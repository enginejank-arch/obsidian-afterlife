# AFTERLIFE Animation Idea Library and Production Blueprint

**Created:** 26 December 2026  
**Status:** Proposed design research; not owner-approved, implemented, tested, or runtime-verified.  
**Destination:** Obsidian vault / Research  
**Scope:** Roblox animation concepts for both AFTERLIFE modes: The Forgotten Valley and The Hollow Forest. This note is intentionally vault-only. It creates no animation assets, rigs, scripts, IDs, products, or source-repository changes.

## 1. Selection brief

The strongest animation ideas are those that do several jobs at once:

1. Make danger, intent, timing, and counterplay readable.
2. Give each mode and role a memorable silhouette and movement identity.
3. Create short, understandable moments for spectators and creator clips.
4. Support teamwork, rescue, objectives, and emotional pacing.
5. Remain readable on mobile, at low graphics quality, and in compressed video.
6. Reuse a small number of robust motion systems rather than multiplying bespoke clips.

These are design hypotheses selected from the vault's visual priorities and cross-platform research, not proven retention winners. Platform views, avatar updates, and competitor popularity do not establish that a particular animation increases AFTERLIFE retention.

## 2. Highest-priority animation concepts

Scoring is an editorial triage (1–5), not measured player data. Weighted score: gameplay clarity 25%, mode identity 20%, accessibility/mobile readability 20%, creator readability 15%, feasibility/reuse 10%, performance 10%.

| Rank | Concept | Priority | Score / 5 | Primary purpose |
|---:|---|---|---:|---|
| 1 | Warden attack-language set | P0 | 4.9 | Fair threat telegraph and counterplay |
| 2 | Survivor condition locomotion | P0 | 4.8 | Communicate injury/exhaustion without color-only cues |
| 3 | Disaster escalation language | P0 | 4.8 | Make environmental threat phases legible |
| 4 | Objective interaction state set | P0 | 4.7 | Show available, active, interrupted, blocked, complete |
| 5 | Individual escape sequence | P0 | 4.7 | Give escape a clear, personal payoff |
| 6 | Warden locomotion identity | P1 | 4.6 | Establish a recognizable threat silhouette |
| 7 | Rescue and assist interaction set | P1 | 4.6 | Reinforce cooperative play |
| 8 | Shelter stress and failure sequence | P1 | 4.5 | Communicate structural danger and repair windows |
| 9 | Environmental hazard warning cycles | P1 | 4.5 | Telegraph danger without relying on effects alone |
| 10 | Role reveal and match-start staging | P1 | 4.4 | Make role assignment and match opening memorable |
| 11 | Resource gathering and carry states | P1 | 4.3 | Improve action readability and physicality |
| 12 | Threat recovery and vulnerability | P1 | 4.3 | Make cooldown/counterplay understandable |
| 13 | Survivor traversal transitions | P1 | 4.2 | Smooth vault, drop, climb, squeeze and landing |
| 14 | Disaster aftermath environmental motion | P2 | 4.2 | Give the Forgotten Valley a distinct evolving identity |
| 15 | Hollow Forest ambient entity behaviors | P2 | 4.1 | Layer uncertainty and optional lore |
| 16 | Match result and return presentation | P2 | 4.0 | Give outcomes a satisfying, concise close |
| 17 | Social emote and group-pose set | P2 | 3.9 | Express identity outside critical combat |
| 18 | Cosmetic idle variations | P2 | 3.8 | Optional character expression without gameplay advantage |

## 3. Production briefs

### A. P0 — Warden attack-language set

**Mode:** The Hollow Forest  
**Purpose:** Every dangerous action has a recognizable anticipation, active window, and recovery. The player should be able to read the threat without needing to identify a tiny VFX detail.

Create a shared attack grammar:
- **Acquire:** torso and head orient toward the intended direction; keep the pose brief and distinct from idle.
- **Wind-up:** load weight into the attack side; maintain a stable silhouette.
- **Commit:** one decisive motion communicates that the attack has begun.
- **Active:** hold the attack pose only for the actual gameplay-active interval.
- **Recovery:** visibly return weight and posture; do not fake a vulnerability window.
- **Cancel/interruption:** use a separate, short reaction that cannot be mistaken for a successful hit.

Candidate attack archetypes:
1. **Lunge:** low compression, clear forward line, committed travel.
2. **Sweep:** shoulder and arm lead a broad horizontal arc; show the side of danger.
3. **Ground strike:** raised mass, vertical drop, readable impact recovery.
4. **Grab attempt:** reach and hand-open pose; no instant visual teleport into a grab.
5. **Area denial:** planted stance and deliberate outward gesture, paired with a readable boundary indicator.

Acceptance checks:
- Anticipation is distinguishable from locomotion and idle in grayscale.
- Animation timing is synchronized to server-authoritative attack phases; animation never decides hit validity.
- The active hit region, direction, and safe response are understandable at mobile scale.
- A low-effects mode retains the essential pose and telegraph.
- Recovery communicates only the actual recovery state; do not imply a counter window that gameplay does not grant.

### B. P0 — Survivor condition locomotion

**Modes:** Both  
Build a compact locomotion state family:
- Healthy locomotion.
- Exhausted locomotion with restrained shoulder/torso change.
- Injured locomotion with a clear asymmetry that does not obscure the avatar silhouette.
- Carrying a resource/object locomotion.
- Helping/assisting locomotion.
- Downed/disabled state, if and only if the final combat rules include it.
- Recovery transition back to normal movement.

Rules:
- Do not reduce movement readability with exaggerated camera shake or full-screen effects.
- Condition must also be represented by icon/text/UI, not animation or color alone.
- Avoid making injury animation so slow or cumbersome that it masks player input or causes unfair control delay.
- Blend transitions cleanly when state changes rapidly.

### C. P0 — Forgotten Valley disaster escalation language

**Mode:** The Forgotten Valley  
The threat is a player-controlled catastrophic environmental disaster, not a humanoid monster. Animate the world as a readable system.

Candidate sequences:
1. **Pressure front:** distant cloud/water/dust mass visibly builds along a broad horizon.
2. **Warning pulse:** environmental props respond in a consistent, low-cost rhythm before the hazard becomes dangerous.
3. **Power failure:** lights and electrical props fail in a directional sequence that hints at the affected region without exposing hidden exact coordinates.
4. **Flood/surge rise:** waterline and floating debris advance with stable landmarks for scale.
5. **Wind impact:** foliage, hanging signs, loose props and survivor clothing react in layered intensity bands.
6. **Aftershock:** short secondary movement follows the main event, never disguising a new active hazard.
7. **Recede/settle:** motion visibly calms when the danger phase ends.

Keep gameplay state authoritative and separate from presentation. Environmental motion must not be the only signal for a critical hazard boundary.

### D. P0 — Objective interaction state set

**Modes:** Both  
Use one consistent interaction grammar:
- Available: small idle motion or subtle mechanical activity.
- Approaching/targeted: restrained highlight or focus movement.
- Active: repeatable loop with visible progress.
- Interrupted: brief stop/recoil and explicit state feedback.
- Blocked: static pose plus a distinct icon/text reason.
- Complete: one concise confirmation movement, then settle into a persistent completed state.

Do not make a long animation lock the player out of movement or threat response. The server owns validation and completion; animation is feedback, not transaction authority.

### E. P0 — Individual escape sequence

**Modes:** Both  
Make escape feel personal and readable:
1. Survivor reaches the valid exit interaction point.
2. Interaction begins with a short, interruptible preparation.
3. Exit mechanism responds with a mode-specific motion.
4. Survivor crosses the threshold with a clean movement transition.
5. The character and camera settle into a brief escape confirmation.
6. Match UI confirms that this individual survivor escaped.

The sequence must reflect the actual per-player escape state. It must not imply that one player's escape ends the whole match or that the map objective is complete unless the rules say so. Keep the sequence skippable or short enough to avoid trapping a player during a live threat.

### F. P1 — Warden locomotion identity

**Mode:** The Hollow Forest  
Create distinct movement profiles sharing the same rig:
- Stillness/idle: low-amplitude breathing and rare head orientation changes.
- Patrol: measured gait with a recognizable weight pattern.
- Pursuit: forward pitch and increased stride cadence without changing hitbox unfairly.
- Search: deliberate head/torso scanning with pauses.
- Stun/interrupt: short, readable loss-of-balance reaction.
- Landing: grounded weight absorption with no excessive camera impulse.

Keep the Warden readable in silhouette. Do not use cosmetic variants that alter perceived reach, hitbox, or role recognition.

### G. P1 — Rescue and assist interactions

**Modes:** Both  
Create paired, role-neutral animations:
- Reach to help a teammate up.
- Stabilize/brace while assisting.
- Pull a teammate across a threshold.
- Pass or receive a resource.
- Shared shelter reinforcement.
- Acknowledge a successful rescue with a brief, optional gesture.

Both participants need clear start, loop, interruption, and completion states. Assistance must remain interruptible where gameplay permits. Do not use long paired cinematics during active danger.

### H. P1 — Shelter stress and repair

**Modes:** Both  
A modular prop animation set:
- Idle shelter: subtle environmental motion.
- Stress: beams/doors/panels flex within restrained limits.
- Damage threshold: one clear structural response and UI state.
- Repair: tool contact, material response, progress loop.
- Repaired: settle and stable-state confirmation.
- Critical failure: short collapse/deformation sequence with clear safe-space boundary.

Avoid physics-heavy continuous simulation for decorative pieces. Use authored loops and event-triggered transforms where possible. Critical collision and shelter validity remain server-controlled.

### I. P1 — Hazard warning cycles

**Modes:** Both  
Each hazard uses a three-part visual rhythm:
- Early warning: distant, low-intensity cue.
- Imminent: stronger, localized cue with a clear safe response.
- Active/cleared: distinct active state and an unmistakable end state.

Use shape, motion, spatial placement and UI together. Do not rely on hue, flashing alone, audio alone, or particles alone. Provide reduced-motion and reduced-flash behavior.

### J. P1 — Role reveal and match-start staging

**Modes:** Both  
A short reveal that distinguishes the player-controlled threat role from survivor roles:
- Role silhouette appears before detailed decoration.
- Role name and one-line objective are visible.
- Camera movement is restrained and skippable.
- All players regain control at a synchronized, authoritative start.
- Avoid revealing hidden survivor locations or tactical information.

### K. P1 — Traversal transitions

**Modes:** Both  
Prioritize transitions that remove visual snapping:
- Start/stop and direction changes.
- Jump takeoff and landing.
- Vault low obstacle.
- Drop from ledge.
- Climb short ledge.
- Squeeze through narrow gap.
- Turn-in-place at low speed.
- Carrying-object movement transitions.

Do not animate traversal through geometry that the collision system does not permit. Animation must follow validated movement, not grant hidden movement capability.

### L. P2 — Mode-specific ambience and optional expression

**Forgotten Valley:** wind-driven cloth, rain runoff, loose debris settling, distant power lines, damaged signage, water ripples, shelter lights stabilizing after a storm phase.

**Hollow Forest:** branch silhouettes shifting in wind, distant figure occlusion, foliage parting, mist layers moving across landmarks, rare non-interactive environmental silhouettes. Ambient motion must not imitate a real attack telegraph.

**Social layer:** short idle variations, greeting, relief, group victory pose, nonverbal team acknowledgement. Keep social animations out of critical input windows and avoid paid emotes that obscure gameplay.

## 4. Shared animation state architecture

Use explicit state names and transition rules rather than one-off clips with hidden assumptions.

| Domain | Suggested states | Authority / boundary |
|---|---|---|
| Character locomotion | Idle, Move, Sprint, Jump, Fall, Land, Vault, Climb, Carry | Movement system owns movement validity |
| Survivor condition | Healthy, Exhausted, Injured, Assisting, Disabled (if approved) | Server-authored condition; client presents it |
| Warden | Idle, Patrol, Search, Pursuit, WindUp, Attack, Recovery, Stunned | Server threat/combat phases own gameplay timing |
| Objective | Available, Active, Interrupted, Blocked, Complete | Objective service owns state and progress |
| Escape | Ready, Interacting, Interrupted, Escaped | Escape coordinator owns individual result |
| Disaster | DistantWarning, Imminent, Active, Receding, Settled | Disaster/threat phase owns hazard state |
| Shelter | Stable, Stressed, Damaged, Repairing, Critical, Repaired | Shelter service owns durability and repair result |

State names are proposed labels. Reconcile them with the authoritative API contracts before implementation.

## 5. Animation production order

### Wave 1 — gameplay readability (first)
1. Warden attack grammar and recovery.
2. Disaster warning/active/settle language.
3. Survivor condition locomotion.
4. Objective interaction state set.
5. Individual escape interaction and confirmation.
6. Hazard warning cycles.

### Wave 2 — cooperative physicality
7. Rescue and assist.
8. Resource pickup/carry/drop.
9. Shelter stress/repair/failure.
10. Traversal transitions.

### Wave 3 — identity and world polish
11. Warden locomotion identity.
12. Role reveal and match-start staging.
13. Forgotten Valley environmental aftermath.
14. Hollow Forest ambient behaviors.
15. Social emotes, victory and idle variations.

This order intentionally prioritizes fairness and comprehension over decorative volume.

## 6. Technical and accessibility guardrails

- **Gameplay authority:** server state and validated movement determine outcomes. An animation never grants damage, stun, escape, resource ownership, crafting completion, or invulnerability.
- **Timing:** telegraph, active, and recovery phases must be defined in gameplay data and synchronized with the visual animation. Avoid independent client-only timers.
- **Interruptibility:** objective, rescue, crafting, escape and social interactions must not create long uninterruptible states during threat escalation.
- **Mobile:** test at small screen size, with touch controls visible and the camera at normal play distance.
- **Low graphics:** retain silhouette, pose, timing, and state cues when particles, post-processing, and secondary props are disabled.
- **Accessibility:** pair animation with text/icon/state; provide reduced motion and reduced flashing; avoid color-only meaning.
- **Performance:** prefer reusable rigs, shared animation sets, restrained simultaneous ambient loops, event-driven prop motion, LOD and distance culling.
- **Network:** replicate meaningful state changes, not every decorative bone/prop movement. Avoid using animation playback as a network protocol.
- **Camera:** no forced camera shake or long lock-on in a live survival round. Any cinematic transition should be brief, skippable where appropriate, and must not hide immediate danger.
- **Cosmetics:** never obscure role silhouette, attack direction, hitbox readability, objective prompts or accessibility cues.

## 7. Acceptance checklist for each future animation

- [ ] Purpose and gameplay state are named.
- [ ] Start, loop, exit, interruption and recovery behavior are documented.
- [ ] Server-authoritative timing and client presentation are separated.
- [ ] Silhouette reads in grayscale and at mobile scale.
- [ ] Critical information remains with particles/post-processing disabled.
- [ ] Reduced-motion and reduced-flash alternatives are defined.
- [ ] No hidden movement, hitbox, invulnerability or interaction advantage.
- [ ] Performance budget and reuse plan are recorded.
- [ ] Both modes are checked for shared-system compatibility.
- [ ] Creator crop remains understandable without misleading the viewer.
- [ ] Prototype and playtest evidence are recorded before any claim of effectiveness.

## 8. Evidence and limits

This shortlist translates existing vault research into animation design proposals:
- [[2026-12-26 Visual Design Research and AFTERLIFE Priority Index]] — readability, threat telegraphs, accessibility, mobile and performance priorities.
- [[2019-2026 Cross-Platform Trends - AFTERLIFE Decision Brief]] — horror storytelling, avatar identity, co-play, creator formats and retention evidence boundaries.
- [[AFTERLIFE - Unified Knowledge Map]] — mode identity, truth labels, authoritative system boundaries and current implementation gaps.
- [[AFTERLIFE Combat State Individual Escape and Match Outcome Handoff]] — combat, survivor condition, individual escape and result ownership.
- [[AFTERLIFE Threat Ability Catalog and Counterplay Handoff]] — threat ability and counterplay design.

**Evidence status:** ideas are inferred design candidates. No AFTERLIFE animation playtests, animation-specific retention measurements, rig compatibility tests, Studio validation, or production asset reviews are recorded here. Do not describe any concept as a proven retention driver.

## 9. Next vault work package

Create a rig-neutral animation specification matrix for the Wave 1 set. For each animation, record state entry/exit conditions, target duration ranges as provisional values, blend behavior, interruption rules, root-motion policy, replication needs, low-end fallback, and acceptance test. Reconcile every row against the relevant combat, threat, objective, escape, map-hazard and client contracts before implementation.

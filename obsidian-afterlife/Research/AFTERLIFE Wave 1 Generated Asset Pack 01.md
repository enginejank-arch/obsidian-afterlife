# AFTERLIFE — Wave 1 Generated Asset Pack 01

**Created:** 26 December 2026  
**Status:** Vault-authored creative production briefs; proposed, not owner-approved, implemented, tested, or runtime-verified.  
**Destination:** Obsidian vault / Research  
**Scope:** First written asset batch from the highest-ranked Wave 1 animation and visual priorities.  
**Authority:** Existing approved game design, API contracts, art direction, map graph and threat catalog remain authoritative.

> [!important] Asset boundary
> This pack creates production-ready written briefs, storyboards, pose descriptions, state coverage and art-direction constraints. It does not create Roblox animation files, rigs, meshes, textures, audio files, asset IDs, Lua source, or live products. It does not authorize implementation, Studio execution, testing, publishing, deployment or playtesting.

## 1. Selection rationale

The first batch promotes the highest-ranked P0 animation concepts from [[AFTERLIFE Animation Idea Library and Production Blueprint]] and aligns them with [[AFTERLIFE Wave 1 Animation Specification Matrix]] and [[Products/AFTERLIFE Visual and Audio Product Specification Pack]].

| Asset | Priority | Primary value | Source concept |
|---|---|---|---|
| A01 — Warden attack language | P0 | Fair warning, readable commitment and recovery | Warden attack-language set |
| A02 — Survivor condition locomotion | P0 | Communicate condition without color-only cues | Survivor condition locomotion |
| A03 — Forgotten Valley disaster language | P0 | Make environmental threat phases legible | Disaster escalation language |
| A04 — Objective interaction states | P0 | Communicate action availability and outcome | Objective interaction state set |
| A05 — Individual escape sequence | P0 | Give each survivor a clear personal outcome | Individual escape sequence |

These are editorially selected design candidates, not validated retention or engagement winners.

## 2. Shared visual direction

- **Style:** premium cinematic stylized survival horror; grounded proportions, deliberate silhouettes, restrained exaggeration and readable staging.
- **Palette:** midnight blue, deep charcoal, storm grey, muted teal, weathered green and ash grey; accents of ember orange, warm amber, muted red and pale moonlight.
- **Shape language:** strong silhouette first, material and value contrast second, color accent last.
- **Camera assumption:** ordinary third-person gameplay camera; no forced cinematic framing during live danger.
- **Mobile assumption:** the action must read at small screen size and normal play distance.
- **Low-effects assumption:** pose, motion, shape and UI carry the meaning even when particles, post-processing and secondary effects are absent.
- **Motion comfort:** no rapid full-screen flashes, prolonged camera shake or unnecessary camera lock.
- **Cosmetic parity:** no outfit, animation or VFX may conceal role identity, attack direction, objective state, interaction affordance or hitbox-relevant movement.

## 3. A01 — Warden attack-language set

**Mode:** The Hollow Forest  
**Role:** Player-controlled Warden  
**Purpose:** Give every dangerous action a readable anticipation, commitment, active phase and recovery.

### Shared attack grammar

1. **Acquire:** head and torso orient toward the intended direction. Keep the pose brief and distinct from search or idle.
2. **Wind-up:** shift weight into the attack side; preserve a clean silhouette and visible limb path.
3. **Commit:** one decisive body action communicates that the attack has begun.
4. **Active:** hold or complete the attack pose only for the actual authoritative active phase.
5. **Recovery:** return weight and posture visibly; do not imply a vulnerability window that gameplay does not grant.
6. **Interrupted:** use a distinct short loss-of-action reaction; never reuse a successful-hit pose.

### Pose and motion briefs

| Candidate | Anticipation silhouette | Commit/action | Readability constraint |
|---|---|---|---|
| Lunge / `HF_POUNCE` | Low compressed stance; shoulders aligned to travel direction | Decisive forward extension with a stable landing/recovery | Direction and travel line remain visible; animation grants no extra movement |
| Sweep | Shoulder and arm load to one side | Broad horizontal arc with clear leading side | Arc communicates direction without exaggerating actual range |
| Ground strike | Upper body rises and mass gathers vertically | Controlled downward strike and grounded follow-through | Impact is not confused with a successful hit confirmation |
| Grab attempt | Reach arm draws back; open hand is visible | Clear reach toward target space | No visual teleport or instant attachment |
| Area denial | Planted stance; deliberate outward gesture | Bounded outward presentation matched to the real danger area | Boundary cue matches authoritative area; never larger or smaller |

### Production notes

- Build one shared timing/state grammar; individual abilities vary through pose, direction and bounded motion rather than unrelated animation logic.
- The existing candidate ability catalog includes `HF_POUNCE`, `HF_ROOT_SNARE`, `HF_ECHO_HOWL` and `HF_SHADOW_STEP`. Their detailed presentation must be mapped only after their approved ability phase definitions are reconciled.
- Do not infer or invent startup, active, cooldown, stun, damage, range or recovery values.
- Use a neutral fallback pose if an animation is missing or interrupted; gameplay must continue from authoritative state.

### Required written deliverables

- Front, side and three-quarter key-pose descriptions for each approved ability.
- Silhouette thumbnails for acquire, wind-up, commit, active and recovery.
- Phase-to-presentation mapping keyed to authoritative ability state IDs.
- Interrupt/cancel pose notes.
- Low-effects and reduced-motion alternatives.

## 4. A02 — Survivor condition locomotion

**Modes:** Both  
**Purpose:** Make condition and carried-task state understandable while preserving player control and survivor identity.

### State family

| State | Body language | Transition rule |
|---|---|---|
| Healthy | Neutral upright posture; economical stride | Default locomotion |
| Exhausted | Restrained shoulder rise and heavier breathing posture | Blend in/out without input delay |
| Injured | Subtle asymmetry in upper body or stride | Must not imply a specific speed penalty unless gameplay defines one |
| Carrying | Object held close to center of mass; clear arm placement | Enter/exit only from confirmed carry state |
| Assisting | Stable braced stance; clear orientation toward teammate | Interruptible where the approved interaction permits |
| Disabled/downed | Reserved for approved combat rules only | Do not author as a live state until the combat/downed contract settles |
| Recovering | Posture gradually returns to neutral | Reflects confirmed condition recovery |

### Visual guardrails

- Keep the survivor's overall silhouette recognizable in every condition.
- Condition must also have a text/icon/UI representation; animation and hue are not sufficient.
- Avoid exaggerated limp, heavy camera sway or long locomotion blend delays that mask input.
- No animation should silently change speed, collision, stamina, invulnerability or control authority.
- Carry poses must not hide the face, hands needed for interaction, or important gameplay objects.

### Required written deliverables

- Neutral, front and side pose descriptions for each state.
- Start/loop/exit transition notes.
- Shared blend priority table, pending actual locomotion-state contract.
- Touch/mobile camera readability notes.
- Grayscale and reduced-motion fallback descriptions.

## 5. A03 — Forgotten Valley disaster escalation language

**Mode:** The Forgotten Valley  
**Threat fantasy:** A player-controlled environmental catastrophe. The world, not a humanoid attacker, communicates the threat.

### Sequence board

| Beat | World presentation | Player-readable meaning |
|---|---|---|
| Distant pressure | Horizon cloud, dust or water mass builds in a broad readable region | A disaster phase is approaching |
| Warning pulse | Selected loose props, cloth and vegetation respond in a restrained rhythm | Warning state; players should orient and prepare |
| Imminent danger | Environmental motion strengthens; a bounded local cue identifies the affected zone | Danger is near; use the valid safe response |
| Active event | Water, wind, structural motion or electrical failure plays as one coherent event | Hazard is active |
| Secondary aftershock | Brief, smaller follow-through after the main event | Event aftermath; must not masquerade as a new warning |
| Recede / settle | Motion visibly calms and props return to a stable state | This event has ended |

### Candidate event treatments

- **Pressure front — `FV_PRESSURE_FRONT`:** distant layered cloud/dust movement, progressive but not screen-filling.
- **Flash flood — `FV_FLASH_FLOOD`:** advancing waterline, debris drift and fixed landmark references for scale.
- **Grid blackout — `FV_GRID_BLACKOUT`:** directional failure of practical lights and electrical props; do not reveal hidden exact player/objective coordinates.
- **Structural shock — `FV_STRUCTURAL_SHOCK`:** restrained prop vibration, dust release and short structural response; preserve route and actor visibility.

### Art and fairness constraints

- Every critical hazard boundary must have a readable shape/UI equivalent; environmental motion alone is insufficient.
- Fog, rain, debris, lighting and water cannot obscure objectives, exits, players or attack telegraphs.
- A visual effect cannot alter collision, movement, hit detection, visibility rules or damage.
- Reuse a small set of event-driven prop responses rather than continuous physics-heavy decoration.
- The end-of-event state must be visually distinct from a new warning state.

### Required written deliverables

- Six-beat storyboard per approved disaster ability.
- Landmark-relative framing notes for both near and far views.
- Prop response inventory with reusable motion families.
- Low-graphics and reduced-motion treatment.
- Event-state-to-visual cue mapping, pending authoritative phase IDs.

## 6. A04 — Objective interaction state set

**Modes:** Both  
**Purpose:** Make an objective's current state understandable without locking a survivor into a long animation.

### Shared state grammar

| State | Presentation | UI pairing |
|---|---|---|
| Available | Quiet mechanical idle or subtle environmental motion | Action name and valid input prompt when eligible |
| Targeted | Restrained focus movement or highlight | Contextual prompt; not proof of server eligibility |
| Active | Short repeatable work loop with visible progress affordance | Progress value from confirmed state |
| Interrupted | Motion stops with a brief recoil/settle | Explicit interrupted status and next valid action |
| Blocked | Stable non-active pose | Concise reason; no misleading active prompt |
| Complete | One concise confirmation movement, then persistent completed pose | Confirmed completion state |

### Animation direction

- Use compact, repeatable loops that can stop cleanly at any point.
- Show progress through mechanical change, hand/tool placement or a small stateful prop movement; do not rely on a long cinematic.
- Keep the survivor's peripheral view and movement response available.
- Avoid progress motion that can be mistaken for server-confirmed completion.
- Do not author a unique animation for every objective if a reusable interaction family can express the same state.

### Candidate objective contexts

- Forgotten Valley: power restoration, communications restoration, route clearing, evacuation staging and final evacuation.
- Hollow Forest: access discovery, facility restoration, extraction preparation, extraction activation and final escape.
- Optional objectives may use the same state grammar with distinct prop identity.

### Required written deliverables

- Shared state pose sheet.
- Reusable interaction families: console, lever/valve, repair, carry/place and environmental clearance.
- Interrupt points and return-to-idle descriptions.
- Prompt/icon pairing list.
- State ID mapping after ObjectiveService and trusted adapter contracts are reconciled.

## 7. A05 — Individual escape sequence

**Modes:** Both  
**Purpose:** Deliver a short, personal escape payoff while preserving the distinction between an individual escape and match completion.

### Storyboard

1. **Reach:** survivor arrives at the valid exit interaction point; no automatic escape is implied.
2. **Prepare:** short, interruptible interaction begins; body orientation and hand placement communicate the action.
3. **Mechanism response:** the exit responds with a map-specific motion.
4. **Threshold crossing:** survivor passes through the valid exit boundary with a clean locomotion transition.
5. **Settle:** brief pose/camera settle; avoid a long forced cinematic.
6. **Confirm:** interface identifies that this individual survivor escaped.

### Map-specific visual identity

- **Forgotten Valley:** evacuation route / rescue transport / secured exit treatment, selected only after the final extraction mechanism is approved.
- **Hollow Forest:** facility or forest extraction threshold treatment, selected only after the final extraction mechanism is approved.

### Non-negotiable semantics

- The EscapeCoordinator owns the individual escape result.
- The sequence must not imply that one player's escape ends the whole match.
- It must not imply the map objective is complete unless the authoritative rules say so.
- The sequence cannot grant escape, invulnerability, teleportation or match completion.
- Keep the action short and skippable/interruptible as permitted by the final gameplay contract.

### Required written deliverables

- Entry, preparation, interruption, crossing and confirmation key poses.
- Map-specific mechanism art notes, explicitly marked provisional.
- Individual result UI pairing.
- No-cinematic fallback if the animation fails or is unavailable.

## 8. Cross-asset handoff requirements

Before any implementation is considered, each asset must have:

- A stable asset/concept ID and named gameplay state.
- A named authoritative state owner and event source.
- Start, loop, exit, interruption and fallback behavior.
- A phase mapping that does not invent gameplay timing.
- Grayscale, small-screen and low-effects readability notes.
- Reduced-motion and reduced-flash alternatives.
- Rig compatibility and reuse plan once the actual rig is selected.
- Rights/source record for any external reference or final production asset.
- Owner approval and a later validation record.

## 9. Deferred decisions — do not invent

- Final rig type, skeleton, animation priority and asset upload format.
- Exact animation durations or combat windows.
- Final downed/revive rules and survivor condition effects.
- Exact escape mechanism for either map.
- Objective-specific interaction duration and progress quantities.
- Final ability phase timings, hit regions, ranges and counter windows.
- Device performance budgets and validation sample sizes.

## 10. Source links and related vault records

- [[AFTERLIFE Animation Idea Library and Production Blueprint]]
- [[AFTERLIFE Wave 1 Animation Specification Matrix]]
- [[AFTERLIFE Threat Ability Catalog and Counterplay Handoff]]
- [[AFTERLIFE Objective Interaction Adapter and Map Graph Design Handoff]]
- [[Architecture/Map Manifest and Objective Graph Design]]
- [[Products/AFTERLIFE Visual and Audio Product Specification Pack]]
- [[AFTERLIFE - Project Dashboard]]

## 11. Status

**Written asset briefs created:** A01–A05.  
**Actual Roblox assets created:** none.  
**Source code changed:** no.  
**Testing / Studio / runtime / publishing / deployment / playtesting:** not performed.  
**Project status:** AFTERLIFE remains incomplete, not operational and not monetized. This pack advances written asset preparation only.

# Ruined Season HUD Design System and Screen Concepts

**Date:** 26 December 2026  
**Status:** Proposed design specification for owner review; not approved implementation.  
**Scope:** Core in-match HUD, role-specific variants, mobile/controller/keyboard layouts, accessibility, state behavior, visual language and measurement.  
**Design boundary:** Documentation only. No UI assets, source code, Studio work, tests, playtests or deployment created.

## 1. Design thesis

The HUD should feel like a quiet field instrument, not a dashboard competing with the horror. The world carries atmosphere; the interface carries certainty. Every persistent element must answer one of four questions:

1. What state am I in?
2. What is the most useful next action?
3. What danger or opportunity needs my attention?
4. Did the action I just took actually succeed?

**Primary principle:** contextual HUD, progressive disclosure, threat-first hierarchy. Keep only essential state persistent; reveal detailed controls and explanations when the player can use them.

## 2. Shared visual language

### Art direction
- Premium cinematic stylized survival horror governed by [[Art/Ruined Season Art Direction Bible]] v1.0 (OD-061 approved), adapted from the historical AFTERLIFE Art Direction Bible. Use [[Art/Ruined Season Material Palette and Damage-State Mapping]] for Ruined Season-specific map assignments and [[Shared Systems/Material Surface and Damage-State Standards]] for reusable material semantics.
- Base surfaces: midnight blue/charcoal translucent panels, storm-grey borders, restrained muted teal.
- Functional accents: pale moonlight for neutral information, warm amber for attention/interaction, muted red for danger, muted green for confirmed safe/completed states.
- Avoid neon cyberpunk styling, excessive glow, sci-fi cockpit framing, ornamental gradients and full-screen notification stacks. Those treatments fight Ruined Season's atmospheric identity.
- Use one strong focal point per screen region; preserve world visibility and negative space.

### Shape and state grammar
| State | Shape/treatment | Required secondary cue |
|---|---|---|
| Available | Open circle / clean outline | Verb label and input glyph |
| In progress | Partial ring / segmented fill | Progress value or concise status |
| Complete | Closed ring / calm fill | “Complete” text or check icon |
| Blocked | Broken outline | Short reason when known |
| Dangerous | Angular marker / pulse limited to onset | Danger label or icon |
| Pending | Hollow moving segment | “Saving”, “Sending” or “Waiting” text |
| Rejected | Static crossed marker | Clear reason and recovery action if available |

Never communicate critical meaning through color alone. Pair color with shape, icon, label, motion or spatial placement.

### Typography and density
- Short action-first labels; plain language over lore.
- One primary type scale for objective/action, one secondary scale for status, one compact scale for supporting metadata.
- Avoid all-caps paragraphs, tiny counters and decorative microtext.
- Localize strings; allow wrapping and text scaling without overlap.
- Keep essential labels readable at phone scale and in a vertical creator crop.

## 3. HUD concepts ranked for Ruined Season

Scores are editorial prototype priorities, not measured retention effects. P0 means essential comprehension/fairness; P1 means valuable after core clarity.

### HUD-01 — Survivor Field HUD
**Priority:** P0 · **Role:** Survivor · **Maps:** Both

**Player promise:** always know the current objective, the nearest useful interaction and personal condition without losing sight of the world.

**Layout**
- Upper-left: compact match phase and short objective title; objective progress directly beneath.
- Upper-center: restrained phase/time indicator only when the value changes player decisions.
- Center: contextual interaction prompt appears near the relevant world object, with one verb, one input glyph and optional progress ring. It never becomes a permanent center-screen panel.
- Lower-left: personal condition and only currently relevant resource counts; use labeled icon chips, not a long inventory strip.
- Lower-center: contextual action slots for currently available abilities/items, with cooldown and unavailable states.
- Upper-right: compact teammate roster/status, collapsible on narrow screens. Show actionable states such as downed/rescued/escaped only when authoritative.
- Edge cue: directional threat attention marker only when the game rules permit that information. No through-wall tracking or exact hidden-threat locator.

**Behavior**
- Objective changes use a brief, quiet transition, then settle.
- Progress is driven by server-authored snapshots. Client prediction may animate local input response but must reconcile to the server result.
- If state is stale or unavailable, show “Updating…” or “Reconnecting…” instead of a false value.
- On objective completion, show one concise confirmation and update the objective line; do not stack banners.

**Map adaptation**
- Forgotten Valley: phase and environmental disaster status receive slightly higher prominence; flood/current/weather cues remain in-world first.
- Hollow Forest: contextual interaction and personal condition stay prominent; forest atmosphere and concealment remain undisturbed.

**Acceptance checks**
- New player identifies the next valid action in a short first-session task.
- Player distinguishes available, in-progress, blocked and complete.
- No objective or teammate status is fabricated from local guesses.
- Critical world cues remain visible at low graphics and phone scale.

### HUD-02 — Threat Controller Command HUD
**Priority:** P0 · **Role:** Disaster Controller / Warden · **Maps:** Role-specific

**Player promise:** understand the current control phase, available powers and their authoritative readiness without exposing hidden survivor information.

**Layout**
- Upper-left: role identity and current phase.
- Upper-center: one compact objective/pressure statement tied to the role's actual win condition.
- Lower-center: ability cards for currently available powers; each shows icon, short name, cooldown/readiness and input glyph.
- Center: world remains dominant. A selected ability may show its valid target/placement footprint only after selection and only from server-approved targeting rules.
- Lower-right: contextual resource/charge state if it is an actual gameplay cost.
- No survivor locator panel, wallhack-like pips or private state summaries.

**Behavior**
- Ability states: Ready, Selecting, Pending, Active, Cooldown, Unavailable, Rejected.
- Pending is visually distinct from rejection. Rejection includes a concise server reason where safe and useful.
- Telegraph previews are informational only; authoritative timing, range, damage and outcomes remain server-owned.
- Cooldown completion is a calm fill/edge change, not a repeated flashing alarm.

**Map adaptation**
- Forgotten Valley / Disaster Controller: show only approved disaster controls and their phase/charge constraints; environmental escalation remains readable in the world.
- Hollow Forest / Warden: show ability readiness and fair telegraph state; never hide wind-up, active danger or recovery windows behind HUD decoration.

**Acceptance checks**
- Players understand ability readiness and rejection.
- No client-side visual suggests an action succeeded before server confirmation.
- No HUD element grants information beyond approved role knowledge.
- Telegraph visuals match the authoritative ability contract.

### HUD-03 — Contextual Interaction Reticle
**Priority:** P0 · **Roles:** All · **Maps:** Both

**Player promise:** interact with the world confidently without a permanent crosshair or cluttered list of nearby objects.

**Design**
- Reticle is normally absent or reduced to a subtle center reference.
- When a valid object is in interaction range, show a small world-anchored prompt with verb, input glyph and optional hold progress.
- If several objects overlap, show the highest-priority valid interaction and a compact cycle hint only if cycling is supported by the input contract.
- Blocked state gives a short reason when known (“Too far”, “Needs power”, “Unavailable”).
- World-anchored prompt clamps to safe readable screen bounds but does not detach so far that the object association becomes confusing.

**Rules**
- Do not show interact prompts for objects the player cannot legitimately perceive.
- Server remains authoritative for range, line of sight, eligibility, costs and completion.
- Avoid false success effects while a request is pending.
- Use consistent object silhouette and prompt grammar across both maps.

### HUD-04 — Threat and Phase Awareness HUD
**Priority:** P0 · **Roles:** All · **Maps:** Both

**Player promise:** recognize a meaningful change in danger or match phase without constant alarm noise.

**Design**
- Phase changes use a short, single transition at the edge of the screen plus a concise text label.
- Threat proximity is represented only through approved, non-exploitative cues and environmental feedback; no exact distance meter by default.
- Objective, hazard and escape status use distinct shapes and labels.
- Alerts are severity-tiered: critical action required, meaningful state change, informational confirmation.
- Critical alerts interrupt lower-priority UI, never stack with other critical alerts, and expire when no longer true.

**Rules**
- Visual and audio cues share the same event meaning; captions or visual equivalents are always available.
- No strobing, repeated full-screen flashes, forced camera shake or loud transient peaks.
- Reduced-motion and low-effects modes preserve the information, not the spectacle.

### HUD-05 — Team and Rescue HUD
**Priority:** P1 · **Role:** Survivor team · **Maps:** Both

**Player promise:** know who needs help and what team progress means without turning the match into a spreadsheet.

**Layout**
- Compact party strip with portrait/silhouette, name and one clear status.
- Expand for details only on deliberate input or when a critical teammate state changes.
- Team objective progress is shown as a shared single meter only when the server contract defines a shared progress value.
- Rescue/assist prompts are contextual and action-oriented.
- Escaped players move to a quiet completed state; they do not remain visually urgent.

**Rules**
- No inferred health values or hidden player state.
- Avoid ranking teammates mid-match.
- Do not punish players with public shame indicators for disconnects or mistakes.
- Party/teammate UI must work without voice chat.

### HUD-06 — Results and Reward Clarity HUD
**Priority:** P1 · **Roles:** All · **Maps:** Both

**Player promise:** understand the match outcome and the status of rewards, even when persistence is delayed.

**Layout**
- Result headline and outcome first.
- Personal contribution and team recap second, using explainable, non-shaming categories.
- Reward ledger states use the existing vocabulary: Earned, Saving, Applied, Pending recovery.
- Return action is explicit and never disguised as a purchase or ad.
- Optional cosmetic/social presentation is visually secondary to outcome and reward truth.

**Rules**
- Never display “received” or “owned” until the authoritative record supports it.
- Pending persistence is not failure; rejection and recovery are separate states.
- No paid power, paid revive or pay-to-win presentation.
- Recap avoids exposing private data or implying skill rankings from noisy metrics.

## 4. Responsive composition

### Mobile
- Respect device safe areas and dynamic orientation.
- Put primary actions in reachable thumb zones; do not cover movement, camera or jump controls.
- Use fewer persistent elements, not smaller text.
- Expand secondary panels on demand; collapse teammate detail and ability descriptions.
- Touch targets must meet platform guidance and remain separated under text scaling.
- Avoid edge-only critical information that may be obscured by device curvature or system UI.

### Gamepad
- Every interactive panel has visible focus and deterministic navigation order.
- Focus never disappears behind a modal or screen edge.
- Use platform-appropriate glyphs and update them when PreferredInput changes.

### Keyboard and mouse
- Use the same semantic actions as touch/gamepad.
- Keep pointer targets large enough and avoid requiring precision hover for essential information.
- Input glyphs follow the active binding, not hard-coded keys.

## 5. Accessibility and comfort requirements

- Text/UI scale setting.
- High-contrast mode with tested shape/icon/label redundancy.
- Color-vision deficiency review; no color-only state.
- Reduced motion and reduced camera shake.
- Low-effects mode preserving all gameplay information.
- Captions and visual equivalents for critical audio cues.
- Independent UI, ambience, music and effects levels.
- No mandatory voice chat.
- Focus navigation and readable screen-reader labels where supported by platform UI.
- No strobing or rapid repeated flashes.
- Localization-safe strings and layouts.
- Mono-speaker and low-volume comprehension for critical audio/UI pairing.

## 6. Snapshot and interaction contract

The HUD is a presentation layer, not a gameplay authority.

- Bind rendered state to the current MatchId, MapVersion and PhaseRevision.
- Reject or ignore stale revisions; never let an old snapshot overwrite a newer one.
- Client sends bounded intents only. Server derives player identity, role, phase, map version, range/LOS, cost, progress, damage and success.
- Reuse a stable OperationId for retries of the same pending operation.
- Distinguish Pending, Accepted/Applied, Rejected and Unknown/Recovering.
- Every displayed gameplay value must identify its authoritative source field in the client data contract before implementation.
- No UI-only cooldown, objective completion, inventory grant or reward ownership.

## 7. Motion and sound direction

- Motion communicates state transitions, not decoration.
- Use short fades, restrained progress fills and small positional shifts; keep critical text stable.
- Do not animate continuously when the underlying state is unchanged.
- Sound confirms important state changes but never becomes the sole signal.
- Critical sounds need captions/visual equivalents, controlled loudness and fatigue review.
- Cosmetic UI sounds must not imitate threat, attack, proximity, objective or warning cues.

## 8. Measurement plan

No retention lift is claimed. Prototype evaluation should measure comprehension and error before interpreting session outcomes.

| Event | When | Useful properties |
|---|---|---|
| hud_viewed | HUD screen/role composition becomes active | role, map, device, layout version |
| objective_prompt_shown | valid objective/action prompt is presented | objective ID, prompt state, input type |
| interaction_attempted | player submits an interaction intent | target type, input type, client revision |
| interaction_resolved | server resolves the intent | accepted/rejected, reason code, latency |
| ability_state_presented | ability state changes visibly | role, ability ID, state |
| phase_transition_presented | phase snapshot is rendered | map, phase, revision |
| teammate_status_presented | actionable teammate status is displayed | status class, role, party size |
| hud_accessibility_setting_changed | accessibility preference changes | setting key, value class |
| result_reward_state_presented | reward status is shown | Earned/Saving/Applied/Pending |

**Primary prototype measures**
- Time to identify next valid action.
- Objective-state comprehension accuracy.
- Interaction rejection and retry rate.
- Wrong-target and missed-interaction rate.
- Threat/phase comprehension.
- UI obstruction reports and touch-control collisions.
- Performance by device tier and input type.
- Accessibility-setting usage and task success.

**Retention guardrail:** compare D1/D7/D30 only from properly defined player cohorts and stable acquisition-source segments. HUD exposure, public CCU, visits, favorites or creator views are not retention measurements.

## 9. Prototype sequence

1. HUD-01 Survivor Field HUD and HUD-03 Contextual Interaction Reticle.
2. HUD-02 Threat Controller Command HUD.
3. HUD-04 Threat and Phase Awareness HUD.
4. HUD-05 Team and Rescue HUD.
5. HUD-06 Results and Reward Clarity HUD.

For each: paper/wireframe review → grayscale and phone-scale comprehension → interaction-state review → accessibility review → performance budget review → owner approval. No implementation or test is authorized by this document.

## 10. Open owner decisions

- Final approved HUD information density and visual treatment.
- Which threat-awareness cues are permitted by each map's information/fairness rules.
- Exact authoritative snapshot fields and phase vocabulary.
- Whether the teammate strip is persistent or collapsed by default on each device class.
- Final control bindings and platform glyph source.
- Which result metrics are approved for player-facing display.

## 11. Source alignment

This design extends, but does not supersede:
- [[Ruined Season Client Experience Architecture and Accessibility Handoff]]
- [[Ruined Season Visual and Audio Product Specifications]]
- [[Research/2026-12-26 Visual Design Research and Ruined Season Priority Index]]
- [[Development Intelligence/Portfolio Dashboard]]
- [[Development Intelligence/Portfolio Knowledge Map]]
- Research/92 client remote protocol and accessibility design.
- Research/95 screen-by-screen client UX state dependencies and asset requirements.

**Truth status:** authored proposal, committed to the design vault only. Not owner-approved, implemented, tested or runtime-verified.

# AFTERLIFE — HUD System Design

> **Lifecycle:** Earlier broad HUD proposal retained as supporting context. For current screen/state authority use [[Design/Client/AFTERLIFE HUD Design System and Screen Concepts]] and [[Design/Client/AFTERLIFE HUD Screen Concepts Expansion]]; for overall UI grammar use [[Design/Client/AFTERLIFE UI Design System and Screen Concepts]].


**Date:** 2026-12-26  
**Design version:** 1.0  
**Status:** Design proposal — gameplay contracts and owner decisions remain pending  
**Scope:** HUD information architecture, screen layouts, states, interaction rules, accessibility and implementation handoff  
**Project:** AFTERLIFE — The Forgotten Valley / The Hollow Forest

---

## 1. Design direction

Build a restrained, diegetic-feeling survival-horror HUD that communicates danger and the next useful action without turning the screen into a dashboard. The world remains the primary navigation surface; the HUD confirms state, exposes urgent changes and supports players who cannot reliably infer information from sound or color alone.

The visual language is **field equipment under stress**: compact instrument panels, stamped labels, restrained signal lighting, subtle wear and clear typography. Avoid excessive blood splatter, noisy glitch effects, permanent screen tint, decorative reticles and oversized sci-fi holograms. Effects may communicate a state change but must never obscure the play space.

### Design principles, in priority order

1. **Threat and objective readability:** threat cues, objective state and immediate player condition win the visual hierarchy.
2. **One obvious next action:** at any moment, the player should be able to identify the most useful available action without reading a tutorial paragraph.
3. **Mobile-first composition:** thumb-reachable controls, short labels, generous touch targets and safe-area-aware placement.
4. **Information parity:** essential sound information has a visual equivalent; color is never the only state channel.
5. **Progressive disclosure:** routine details stay quiet; urgent information expands briefly and then settles.
6. **Fair information:** never reveal an unseen opponent's exact position, hidden player state or server-only outcome.
7. **Clip and spectator clarity:** critical events remain understandable in a narrow vertical crop and at reduced resolution.
8. **Performance restraint:** use simple frames, icons and short tweens; avoid persistent blur, heavy gradients and full-screen post effects.

## 2. Core HUD layout

The layout is responsive rather than a fixed set of pixel coordinates. All anchors must respect device safe areas and Roblox GUI inset behavior.

### Desktop / console landscape

- **Upper left — player condition:** health/condition state and any approved status effects. Keep this compact and persistent.
- **Upper center — phase and match clock:** preparation, exploration, pursuit, crisis or extraction state; timer only when the phase has a meaningful time limit.
- **Upper right — objective summary:** current objective title, concise progress and a state icon. Show at most one primary objective and one short prerequisite hint.
- **Left-middle — team status:** compact roster rows with role-appropriate status, distance only if approved, and clear downed/rescue states.
- **Lower left — inventory quick slots:** only when an inventory contract exists; show item icon, quantity and selected slot.
- **Lower center — contextual interaction prompt:** appears only near a valid, server-resolved interaction target. Includes action verb and input glyph.
- **Lower right — ability / action controls:** only approved role abilities, cooldown state and input glyph.
- **World layer — navigation cues:** subtle landmark and objective direction cues, not a permanent oversized minimap.

### Mobile portrait

- Keep the upper third comparatively clear for world visibility and camera movement.
- Place health/condition and the phase indicator near the upper safe area.
- Use a compact objective chip below the phase indicator; expand it on tap.
- Keep team status in a collapsible side stack, with urgent teammate changes surfaced as a short toast.
- Place inventory and ability buttons in the lower thumb zones without overlapping Roblox's default movement/jump controls.
- Use a large contextual action button only when a valid interaction is available; hide it otherwise.
- Keep touch targets comfortably large (design target: 48 dp minimum, preferably 56 dp for the primary contextual action) and maintain spacing between destructive or high-impact actions.

### Tablet

Use the landscape hierarchy where available, with mobile touch sizing. Do not simply scale the phone HUD up.

## 3. Information hierarchy

| Priority | Information | Presentation | Persistence |
|---|---|---|---|
| Critical | Player incapacitated / critical condition | High-contrast icon + short label + restrained pulse | Until state changes |
| Critical | Immediate threat warning | Directional edge cue + icon/label + brief urgency animation | Event-driven; fades when no longer relevant |
| Critical | Objective completed / blocked / failed | Distinct icon, word and progress transition | Brief confirmation; objective state remains visible |
| High | Current phase / extraction state | Compact phase label and timer where applicable | Persistent while phase is active |
| High | Teammate downed / rescued / disconnected | Roster state and brief event toast | Roster state persists |
| High | Valid interaction | Action verb + key/touch glyph | Only while target is valid |
| Medium | Objective progress | Short bar or segmented count plus text | Persistent while active |
| Medium | Item quantity / ability cooldown | Icon plus numeric or radial state | While equipped/available |
| Low | Lore, flavor, cosmetic identity | Optional inspect panel / post-match screen | Never competes with live survival cues |

## 4. Primary HUD modules

### 4.1 Player condition

**Purpose:** communicate survival state without implying an unapproved health model.

- Use a simple segmented or linear condition indicator only after the authoritative health/condition contract is approved.
- Pair the indicator with an icon and short state label; do not rely on red/yellow/green alone.
- Damage feedback should be brief and localized. Avoid constant heartbeat overlays or a permanent red vignette.
- If a player is downed or incapacitated, replace routine condition detail with the approved recovery state and the next valid action.
- Do not show exact numeric health until the underlying system and design decision require it.

**Open contract:** current source/design inventory does not establish the final player health model, downed state or status-effect catalog.

### 4.2 Objective tracker

**Purpose:** make the next team task legible while keeping the environment central.

- Show one primary objective, a concise verb-first instruction and server-authored progress.
- Use separate visual states for locked, available, active, damaged, blocked, dangerous, completed and failed.
- Distinguish progress from prerequisites: a locked objective must not look partially complete.
- When a dependency becomes available, use a short transition and update the instruction.
- Show a final escape/extraction state only when the server-authoritative objective graph enters that state.
- Tapping the objective chip opens a compact detail view; it must not pause gameplay or block the camera.

**Map variants:** The Forgotten Valley may use stronger route/landmark language; The Hollow Forest may emphasize nearby objective context and occlusion-aware direction cues. Neither variant should reveal hidden threats.

### 4.3 Threat awareness

**Purpose:** communicate fair warning, not omniscience.

- Use a short directional edge pulse or compact directional marker only when a gameplay event legitimately provides threat information.
- Direction and urgency may be communicated; exact distance, identity or through-wall position must not be inferred or displayed unless a future approved ability explicitly grants that information.
- Pair any critical audio cue with a visual cue that remains understandable on mute and mono/mobile speakers.
- Use different shapes/motion patterns for warning, attack, impact and aftermath.
- Never leave a permanent compass full of threat markers.
- Suppress redundant alerts when multiple cues describe the same event; prioritize the most urgent cue.

**Fairness rule:** client-side HUD presentation is not authority for hit validation, damage, detection or threat position. The server owns gameplay state.

### 4.4 Team roster

**Purpose:** support coordination and rescue decisions without clutter.

- Display teammate identity and a compact state: active, injured (if approved), downed, rescued, escaped, disconnected or unknown.
- Do not show exact teammate health or location unless the approved team-information rules grant it.
- Use icon + text/state shape; color is supplementary.
- On mobile, show a compact summary and expand on demand.
- Surface only meaningful state transitions as toasts; avoid constant chatter for routine movement.

### 4.5 Contextual interaction

**Purpose:** make world interaction obvious and consistent.

- Display only for a valid nearby interaction target resolved by the client from trusted replicated state.
- Prompt structure: **verb** (primary), **target** (secondary), **input glyph** (clear).
- Examples are placeholders, not approved gameplay verbs: “Repair — Generator”, “Revive — Teammate”, “Open — Supply Cache”.
- If the target becomes invalid, the prompt disappears immediately.
- Client sends an intent and stable target identifier only; server validates distance, phase, role, target state, cooldown, rate limit and idempotency.
- The HUD must not display success until authoritative state confirms it.

### 4.6 Inventory and quick slots

**Purpose:** make carried resources usable at a glance.

- Reserve a compact slot strip for a future approved inventory model.
- Show icon, quantity and selected state; use a clear empty-slot treatment.
- Do not invent item capacity, slot count, stack size, rarity tiers or item names in the HUD contract.
- Avoid drag-and-drop as the only mobile interaction. Support tap-to-select and contextual use.
- Keep crafting and detailed inventory management in a separate panel, not permanently open during danger.

**Open contract:** InventoryService, ResourceService and CraftingService are not present in the reviewed source baseline.

### 4.7 Role ability and cooldown

- Show only abilities assigned by the authoritative role system.
- Communicate ready, active, unavailable and cooldown states with shape, text and animation—not color alone.
- Avoid revealing hidden enemy cooldowns or private opponent state.
- Do not invent ability names, cooldown durations, charges or targeting rules before role kits are approved.

### 4.8 Phase and match clock

- Use concise phase labels and consistent transitions.
- A timer appears only where a real server-owned deadline exists.
- When a phase changes, briefly animate the new label and update related objective/action prompts together.
- The HUD must never locally decide that time has expired or that a match has ended.

### 4.9 Notifications and event feed

Use two levels:

1. **Urgent toast:** brief, one-line, reserved for threat, teammate state, objective state and phase changes.
2. **Event history:** optional, compact recent-event list opened by the player; not a scrolling kill feed.

Rules:
- Deduplicate repeated events.
- Queue simultaneous events by gameplay priority.
- Do not cover the contextual interaction button or critical player condition.
- Keep text short and localizable.
- Avoid celebratory language during a horror encounter.

## 5. Visual language

### Shape and icon grammar

| State | Shape / treatment | Text label |
|---|---|---|
| Available | Open outline / simple directional notch | Available |
| Active | Solid inner mark / restrained motion | Active |
| Progressing | Segmented fill or clear progress track | Progress |
| Blocked / locked | Closed or interrupted outline | Blocked / Locked |
| Damaged | Broken edge / fracture mark | Damaged |
| Dangerous | Distinct warning silhouette / pulse | Danger |
| Complete | Stable check or completed symbol | Complete |
| Failed | Crossed or interrupted mark | Failed |
| Unknown | Neutral hollow mark | Unknown |

Do not use color as the sole encoding. Final palette and icon artwork are an art-direction deliverable; the state grammar above is the functional contract.

### Typography

- Use a highly legible sans-serif for all live information.
- Reserve condensed or stamped display typography for decorative headings, never tiny body text.
- Prefer short sentence case labels over all-caps paragraphs.
- Establish a clear hierarchy: primary action, state label, secondary detail.
- Support text scaling without truncating essential status.

### Motion

- Short fades and positional transitions for routine updates.
- A single brief pulse for urgent state changes.
- No continuous breathing/glitch animation on persistent panels.
- Respect reduced-motion settings and provide a static equivalent.
- Avoid camera shake or screen flash as the only feedback channel.

## 6. Accessibility and device support

- Every essential audio cue has a visual equivalent; every essential visual state has a non-color cue.
- Provide a reduced-motion mode and avoid rapid flashing.
- Provide text scaling and sufficient contrast in both map environments.
- Keep critical information readable against fog, rain, foliage and bright outdoor scenes.
- Provide adjustable HUD scale and optional team/objective panel collapse.
- Support touch, keyboard/mouse and gamepad glyph families.
- Do not overlap platform-native controls, safe areas, chat or system prompts.
- Avoid requiring color discrimination, fine dragging or rapid repeated taps.
- Keep captions/labels concise and localizable; do not bake text into icon images.

## 7. State and data ownership contract

The HUD is a presentation layer. It consumes replicated, server-authored state and sends only user intent through approved client interfaces.

| HUD concern | Authoritative owner / source | Client responsibility |
|---|---|---|
| Match phase and result | MatchService / future finalized match result contract | Render current replicated phase |
| Role assignment | RoleService | Render approved role identity and abilities |
| Objective definitions/progress | ObjectiveService | Render state and progress |
| Map identity | MapLoader / approved map manifest | Apply map-specific presentation |
| Player profile / persistent unlocks | PlayerDataService | Render only explicitly replicated, permitted fields |
| Threat/damage validation | Server threat/combat owner (not yet present) | Render approved cues; never authorize outcomes |
| Inventory/resources/crafting | Future approved services (not present) | Render replicated inventory state |
| Input glyphs | Client input abstraction (not present) | Display current device mapping |

Do not let a LocalScript decide objective completion, role assignment, hit outcomes, rewards, escape eligibility or match results. The HUD must tolerate missing optional systems by hiding the associated panel rather than fabricating values.

## 8. Proposed screen states

1. **Waiting / arrival:** minimal loading or connection state; no gameplay controls until the server confirms admission and readiness.
2. **Role reveal:** brief role identity card with approved role text; allow immediate dismissal and do not delay player control.
3. **Preparation:** phase label, primary objective preview and available controls.
4. **Exploration:** normal condition, objective, team and contextual interaction modules.
5. **Threat warning:** threat cue takes priority; objective remains visible but visually quieter.
6. **Crisis / downed:** replace routine panels with the approved recovery action and teammate rescue state.
7. **Extraction:** clear objective and extraction state; timer only if server-owned.
8. **Match resolved:** remove live interaction prompts; show a concise outcome summary only after authoritative finalization.
9. **Reconnecting / degraded state:** explain that state is syncing; never imply an action succeeded before confirmation.

All states must be designed for both maps and all supported devices.

## 9. Suggested build sequence

### HUD-0 — Contract and tokens
- Approve condition, downed, threat cue, objective, roster, inventory and ability data contracts.
- Define shared spacing, type scale, icon-state grammar and device safe-area rules.
- Define event priority and notification deduplication.

### HUD-1 — Minimal playable information layer
- Phase label / valid timer.
- Objective tracker and state grammar.
- Player condition placeholder bound only to an approved state source.
- Contextual interaction prompt driven by trusted target state.
- Accessibility alternatives for critical cues.

### HUD-2 — Team and role layer
- Team roster and state transitions.
- Role identity and approved ability/cooldown display.
- Mobile collapse/expand behavior.

### HUD-3 — Resource and polish layer
- Inventory quick slots after inventory contracts exist.
- Event history, map-specific visual accents and post-match summary.
- Reduced-motion, scaling, localization and spectator crop refinements.

Do not begin implementation against invented service APIs. The current source baseline has no client UI/HUD/input tree, and several required gameplay owners are still absent.

## 10. Acceptance criteria for a future implementation review

- A new player can identify their current phase, primary objective and next valid interaction without reading a long instruction.
- Critical threat, downed and objective state remain distinguishable at phone scale and low graphics settings.
- No essential state depends on color or audio alone.
- The HUD does not reveal information the player has not legitimately earned.
- No panel covers platform-native controls or the primary camera view.
- No local UI action is treated as a successful gameplay outcome before server confirmation.
- All live text is localizable and scales without clipping.
- Reduced-motion mode preserves all essential information.
- Notifications are deduplicated and priority ordered.
- Missing optional gameplay systems do not create fake values or broken empty panels.

## 11. Open decisions — do not silently assume

- Final health/condition and downed/revive rules.
- Exact survivor and threat role roster, abilities and information privileges.
- Whether threat direction cues are global, proximity-based, ability-based or event-specific.
- Objective naming, player-facing descriptions and progress presentation.
- Team roster visibility, distance and health-sharing rules.
- Inventory capacity, quick-slot count, item stack rules and crafting access.
- Match phase durations and which phases have a timer.
- Supported input/device matrix and final UI safe-area behavior.
- Final art palette, typography and icon family.
- Whether spectator/replay UI is in V1 or deferred.

## 12. Source context and constraints

This design is grounded in the vault's 2026-12-26 visual research addendum and ranked visual-design audit. The strongest applicable principles are threat silhouette readability, value contrast, landmark navigation, distinct objective states, information-bearing lighting, role identity beyond color, mobile-first HUD, spectator/clip readability and performance-aware effects.

The current MatchPlace source baseline has server-side MatchService, RoleService, MapLoader and ObjectiveService primitives, but no client UI, HUD, input or camera source. Inventory, resource, crafting and threat systems are also absent from the reviewed source baseline. The HUD therefore specifies presentation contracts and clearly marks unresolved dependencies; it does not claim these systems are implemented.

**Execution boundary:** design and vault documentation only. No source-repository changes, tests, Studio/runtime execution, playtesting, publishing or deployment are part of this artifact.

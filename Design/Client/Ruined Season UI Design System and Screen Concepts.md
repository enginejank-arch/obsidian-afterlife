# Ruined Season UI Design System and Screen Concepts

**Date:** 2026-12-26  
**Status:** Design proposal for owner review; not implementation authorization.  
**Authority:** This document translates the existing vault's Ruined Season Art Direction Bible v1.0 (governing visual authority under OD-061), Client Experience Architecture, visual/audio product specifications, and screen-state design into a coherent UI direction. It does not add or approve gameplay rules.

> **Execution boundary:** Design documentation only. No client source, assets, tests, playtests, Studio/runtime execution, publishing, or deployment are created or authorized by this document.

## 1. Design intent

Ruined Season's interface should feel like a field instrument carried into a cinematic survival-horror world: quiet when the player is safe, precise when a decision matters, and unmistakable when danger becomes actionable.

The UI must solve three problems in a single visual language:

1. **Who am I looking at?** Threat, survivor, and relevant state must remain legible without color dependence or unauthorized visibility.
2. **What is the danger doing?** Threat anticipation, active danger, outcome, and recovery must communicate fair counterplay without changing authoritative timing or hitboxes.
3. **What can I do next?** Survivors must recognize the next valid objective or interaction, its availability, and whether the server accepted the action.

These are one coordinated P0 system: V-02 Threat Silhouette and Role-Readability, V-03 Threat Telegraph Visual Grammar, V-04 Survivor Objective and Interaction HUD, paired with A-01 threat warning/counterplay audio. Do not design these as disconnected screens or effects.

## 2. Visual direction

### 2.1 Approved identity translated to interface

Use the approved premium cinematic stylized survival-horror direction. Interface surfaces should inherit the world's restraint rather than resemble a bright generic simulator dashboard.

| Role | Direction |
|---|---|
| Primary canvas | Midnight blue and deep charcoal |
| Secondary surfaces | Storm grey, ash grey, weathered green |
| Quiet information | Muted teal and restrained neutral values |
| Critical warning | Restrained ember orange / warm amber |
| Confirmed danger or failure | Muted red, always paired with shape and text |
| Positive completion | Pale moonlight / restrained neutral highlight, not a saturated arcade green |
| Typography | Highly legible, compact hierarchy; avoid decorative display type for live instructions |
| Surface treatment | Softly layered dark panels, subtle material texture, restrained edge definition |
| Motion | Short, purposeful state transitions; no idle pulsing or competing animated decoration |

Exact color tokens, font families, numerical sizes, opacity values, and motion durations remain unassigned until the approved art and accessibility specifications provide them. Never use hue as the only state encoding.

### 2.2 Shape language

- **Threat state:** distinct silhouette, posture, and directional geometry. Shape must survive grayscale and small-screen reduction.
- **Objective:** stable icon family plus concise label and explicit status text.
- **Interaction:** consistent reticle/target affordance with a clear available, blocked, or in-progress state.
- **Progress:** a bounded meter accompanied by a readable label or value where the authoritative snapshot provides one.
- **Warning:** directional shape and concise semantic label; not a full-screen flash.
- **Completion:** stable check/finished shape and text; do not rely on a brief glow.
- **Unavailable:** subdued but still readable treatment with a reason only when the server supplies one.

No outline, marker, icon, sound, or UI element may reveal concealed players through walls or foliage beyond approved game rules.

## 3. Information hierarchy

### Live-match priority order

1. Immediate threat telegraph and actionable danger.
2. Current role and role-relevant state.
3. Current objective and next valid interaction.
4. Teammate condition and cooperation signals.
5. Match phase / world state.
6. Secondary status, inventory, and optional panels.

Only one element should demand dominant attention at a time. Secondary information should collapse, move, or reduce emphasis on narrow screens rather than cover the play space.

### Attention budget

- Do not stack multiple high-attention pulses.
- Keep permanent HUD elements quiet and stable.
- Use motion only for a meaningful state change or an actionable event.
- Preserve actor silhouettes, routes, objective objects, exits, and telegraph footprints.
- Never use a screen-wide flash as the only warning.
- Prefer local emphasis near the relevant actor/object when it does not obscure the scene.

## 4. P0 coordinated readability system

### 4.1 Threat silhouette and role readability (V-02)

**Goal:** identify threat, survivor, and relevant state from shape/posture/value hierarchy, including grayscale and phone-scale views.

Design treatment:
- Give each approved role a distinct base silhouette and locomotion read.
- Differentiate state through posture and animation grammar before adding UI labels.
- Keep state marks attached to the actor's readable silhouette, not as floating decoration that can detach or mislead.
- Use distance-aware contrast conservatively; do not create through-wall or through-foliage outlines.
- Keep cosmetics inside a silhouette-parity envelope: no cosmetic may conceal wind-up, alter perceived reach, or imply a different gameplay state.
- Provide a text/shape state cue where a critical state cannot be understood from animation alone.

Candidate state vocabulary from the existing specification: idle, wind-up, active, recovery, and applicable injured/downed/rescued states. These are visual labels only; the actual role roster and supported state transitions remain owned by their gameplay contracts.

**Review questions:** Can a player identify role and state in grayscale? Does the silhouette remain readable at phone scale? Does any cosmetic or outline reveal unauthorized information? Does the visible wind-up align with authoritative timing?

### 4.2 Threat telegraph grammar (V-03 + A-01)

Every approved ability must use the same four-part grammar:

| Stage | Visual purpose | Audio relationship | UI rule |
|---|---|---|---|
| Anticipation | Communicate that a threat action is being prepared and provide its approved directional/type read | Paired warning family | Never hide or shorten the authoritative counterplay window |
| Active danger | Make the approved danger footprint and direction understandable | Active cue, mixed above ambience | Visual footprint cannot redefine hitbox or outcome |
| Outcome | Confirm the resolved event without guessing success | Outcome cue only after authoritative result | Distinguish confirmed result from prediction |
| Recovery | Make the recovery state readable where the ability contract exposes it | Recovery cue where specified | Never imply safety before the authoritative state |

Rules:
- Ability-specific shapes and timing semantics must come from approved ThreatService/ability contracts.
- No invented wind-up durations, cooldowns, ranges, hitboxes, or counter actions.
- Audio-off players receive equivalent visual information.
- Captions describe critical audio cues in concise, semantic language.
- Reduced-effects mode preserves the same information and counterplay window.
- Avoid color-only, audio-only, camera-shake-only, or flash-only warnings.
- No stale warning may persist as a false safe/danger signal after the authoritative state changes.

### 4.3 Survivor objective and interaction HUD (V-04)

**Goal:** show the next valid action without turning the screen into a checklist wall.

Suggested hierarchy:
- **Primary objective card:** objective label, concise current step, authoritative status.
- **Contextual interaction prompt:** appears only when a trusted interaction is available in the current snapshot; shows the semantic input action for the active device.
- **Progress feedback:** shows progress only when supplied by the authoritative state.
- **Team context:** compact teammate state indicators using shape + text/icon, not color alone.
- **Phase context:** quiet label or compact world-state marker, subordinate to danger and objective.

Required state distinctions:
- Available
- In progress
- Completed
- Unavailable / blocked
- Pending confirmation
- Rejected

Pending is not success. Rejected is not pending. A client-side animation may acknowledge input submission, but must not claim the gameplay action succeeded until authoritative confirmation arrives.

Do not add objective shortcuts, auto-navigation, new objectives, or match rules. Do not invent a reason for a blocked action when the server has not supplied one.

## 5. Screen concepts

These are screen-level design directions for the 17-screen set already identified in the vault. The exact fields and transitions remain governed by Research/95 and the approved server contracts.

| Screen | Concept | Must make unmistakable |
|---|---|---|
| Lobby | Calm staging space with party/queue status as the primary panel; map/mode briefing secondary | Actual queue state, party state, and next step; no false countdown or assignment promise |
| Match Loading | Minimal branded transition with restrained progress treatment | Loading is not match start; handle timeout/failed transfer distinctly |
| Role Reveal | Short, cinematic identity reveal with role name, role silhouette, and one concise control hint | Assigned role only; no unapproved enemy or teammate information |
| Active HUD | Quiet perimeter HUD with one dominant contextual prompt | Threat, role/state, objective, and current valid action |
| Objective Board | Expandable, readable task overview; collapse cleanly on phone | Authoritative objective states and dependencies only |
| Inventory | Compact item slots/list with explicit selection and capacity state when supplied | Item ownership and selection are not confused with successful use |
| Crafting | Recipe-focused panel with ingredients, availability, and submit/confirmation states | No fabricated recipe, cost, or craft success |
| Shelter Placement | World-space placement preview paired with a compact placement status panel | Preview is not placement success; server acceptance is definitive |
| Threat Ability Controls | Role-specific control cluster with input-aware semantic prompts | Only approved abilities and current availability; no invented cooldowns |
| Pings | Small fixed server-validated communication palette | Meaning remains understandable without voice chat or color |
| Downed / Revive | Conditional high-clarity state panel and contextual rescue information | State and rescue eligibility from server snapshot; do not invent timers |
| Final Objective / Extraction | Clear team objective readiness panel with route/context support where approved | Extraction readiness is not an individual player's escape |
| Results | Quiet result hierarchy: team outcome, role contribution, truthful highlights | Immutable server result; no speculative contribution claims |
| Reward Delivery | Explicit Earned → Saving → Applied progression | Durable grant confirmation; no reward success before Applied |
| Return | Clear continue/return action and transfer status | Pending transfer is not completed arrival |
| Recovery Overlay | Calm, direct recovery status with retry/continue guidance only when supported | Unknown outcome remains unknown until reconciled; never imply a duplicate-safe retry unless contract says so |
| Settings / Accessibility | Persistent, discoverable controls with previews where safe | Text/UI scale, contrast, captions, reduced motion/shake, low effects, independent audio and input/focus support |

### 5.1 Lobby and role reveal composition

Lobby should be the calmest information environment. Use a strong central party/queue panel, a restrained environmental identity element, and a compact briefing region. The social space must not extend required queue time or promise an imminent match.

Role reveal should contrast with the lobby through a brief increase in hierarchy, not a long cinematic interruption. The role name and silhouette are the focal point. Control hints are short, skippable where safe, and reflect the current input device.

### 5.2 Active HUD composition

Desktop/tablet:
- Keep primary objective and contextual interaction in separate but visually related zones.
- Keep threat information near the relevant scene region without obscuring actors.
- Put secondary panels behind explicit open/close actions.

Phone:
- Reserve safe areas and thumb reach.
- Keep the primary action in a predictable reachable zone.
- Collapse secondary information into a single expandable panel.
- Never shrink critical text to preserve desktop density.
- Support portrait/landscape changes without losing action focus or state.

These are layout principles, not fixed pixel coordinates. Exact placement must be checked against actual device safe areas and the Roblox input action mapping before implementation.

### 5.3 Results and reward composition

Use a three-layer reading order:
1. What happened to the team?
2. What was the player's contribution, based only on approved result fields?
3. What is the next valid action?

Reward delivery must visually distinguish:
- **Earned:** result/plan states that the reward is earned.
- **Saving:** persistence is in progress.
- **Applied:** durable application is confirmed.
- **Pending recovery:** outcome is unresolved and needs reconciliation.

Never show a celebratory applied state based solely on a client animation or a request being sent.

## 6. Cross-device and accessibility rules

All devices use the same semantic actions. Presentation changes with PreferredInput and available screen space; gameplay meaning does not.

- Use the Roblox Input Action System concepts already selected by the vault: InputContext, InputAction, InputBinding, and PreferredInput.
- Show the current semantic action binding, not hard-coded keyboard-only instructions.
- Support keyboard/mouse, gamepad, touch, dynamic input switching, and orientation changes.
- Provide text/UI scale, contrast, captions, reduced motion, reduced camera shake, low-effects presentation, independent audio levels, and focus navigation.
- No mandatory voice chat.
- Critical information must not rely only on color, audio, stereo positioning, vibration, or high-motion effects.
- Keep touch targets separated and reachable; do not overlap movement/camera controls.
- Maintain focus visibility and predictable focus order for controller navigation.
- Localize text; avoid embedding essential words in images.
- Reduced-effects and audio-muted modes preserve the same gameplay information.

Exact minimum target sizes, contrast ratios, font sizes, and supported localization list remain to be specified by the approved accessibility/production requirements rather than guessed here.

## 7. Server-state and interaction contract

The UI is a view of server-owned state, never a second gameplay authority.

- Consume revisioned snapshots bound to MatchId, MapVersion, and PhaseRevision.
- Reject or ignore stale/mismatched snapshots according to the client protocol.
- Client submits bounded intent only. Server derives identity, role, phase, map version, range/line of sight, cost, progress, damage, and success.
- Each mutating action uses a stable OperationId. A pending retry reuses the same OperationId as required by the protocol.
- Render accepted, pending, rejected, and completed states distinctly.
- Do not infer objective completion, escape, reward delivery, damage, cooldown, or interaction success from local effects.
- Keep extraction readiness separate from each survivor's individual escape.
- Keep PlanDurable separate from Applied.
- Preserve existing LobbyRequest/LobbyNotification compatibility until an approved migration is made.

### UI failure behavior

| Condition | Presentation |
|---|---|
| Snapshot is stale or revision mismatched | Stop presenting it as current; show a restrained syncing/recovery state |
| Request submitted, outcome unknown | Pending; do not invite a fresh operation with a new identity |
| Server definitively rejects action | Rejected/blocked; show only an authoritative reason if provided |
| Dependency unavailable | Neutral unavailable state; do not fabricate fallback gameplay |
| Transfer unresolved | Recovery/pending state; reconcile before claiming arrival |
| Reward plan durable but not applied | Saving / pending recovery, not Applied |

## 8. Motion and feedback principles

- Use motion to explain state transitions, direction, or progress, never as decoration competing with play.
- Keep threat anticipation readable throughout its authoritative window.
- Use restrained fades, small positional transitions, and bounded meter changes.
- Avoid mandatory screen shake, strobing, rapid full-screen flashes, camera snaps, and looping pulses.
- Reduced-motion mode must preserve direction and state through static shapes, labels, and stable indicators.
- Effects must not conceal actors, routes, objectives, exits, interaction targets, or threat footprints.
- Success sounds and visual confirmations occur only after authoritative confirmation.

No frame durations, animation curves, camera values, or sound onset values are assigned in this concept document.

## 9. Component library proposal

Reusable UI components to design consistently:

- PanelSurface: dark, restrained surface with clear hierarchy.
- SectionLabel: small uppercase/compact section marker with sufficient contrast.
- SemanticStatus: icon + text + optional shape treatment for available, pending, rejected, completed, unavailable.
- ObjectiveCard: objective label, step/status, optional server-provided progress.
- InteractionPrompt: contextual action name and active-device binding.
- ThreatStateCue: role/state label and approved directional/shape cue.
- TelegraphLayer: anticipation/active/outcome/recovery visual primitives, driven only by authoritative event/state.
- TeamStatusItem: compact teammate state with non-color encoding.
- ProgressMeter: bounded progress with readable label and authoritative source.
- InputGlyph: platform/input-aware representation of a semantic action.
- RecoveryNotice: pending/reconciliation state without false success.
- AccessibilityPreview: safe preview of text scale, contrast, caption and reduced-effects settings.

Names are conceptual component labels, not source module names or an implementation mandate.

## 10. Asset and production checklist

For each approved UI/visual/audio/animation asset, record:
- Stable asset key and version.
- Owning product and invoking state.
- Verified asset ID and ownership.
- Creator/source/license and provenance.
- Target platform and fallback.
- Memory, streaming, draw/effect, and concurrency budget.
- Accessibility equivalent.
- Localization keys.
- Review/approval status and rollback version.

Do not invent asset IDs, licensing, approvals, timings, or budgets. Reuse and LOD should be preferred where they preserve readability.

## 11. Validation plan (not authorized to execute)

When the project owner later authorizes validation and the relevant contracts are stable, evaluate:
- V-02: role/state classification in grayscale, motion, phone scale, and cosmetic variants.
- V-03/A-01: pre-resolution threat comprehension and valid counterplay with audio on/off and reduced effects.
- V-04: first valid action comprehension, prompt-state comprehension, mobile safe areas, touch errors, and input switching.
- Cross-screen: stale snapshot, rejected request, pending outcome, dependency failure, transfer recovery, and reward reconciliation.
- Performance: low-end mobile, streaming transitions, asset memory, and effect concurrency.

These are proposed acceptance checks only. No test, playtest, telemetry collection, or experiment is run by this document.

## 12. Dependencies and open owner decisions

Do not freeze final screen layouts or ability-specific graphics until these dependencies are stable:
- Approved role roster, threat ability catalog, animation states, and authoritative telegraph timing semantics.
- Objective graph, objective IDs, trusted interaction adapters, and phase rules.
- Match snapshot fields/revisions and client remote protocol.
- Inventory, crafting, shelter, rescue, extraction readiness, individual escape, immutable result, reward delivery, and return contracts.
- Approved art tokens, typography, accessibility targets, localization list, and asset budgets.

Open decisions are intentionally not guessed here: exact color values, type scale, spacing scale, screen coordinates, icon set, supported languages, ability-specific symbols, numerical animation timing, and final asset IDs.

## 13. Design sequence

1. Review the coordinated V-02/V-03/A-01 threat readability grammar.
2. Review V-04 objective/interaction hierarchy and adaptive layouts.
3. Apply the accepted component language to the 17 existing screen specifications.
4. Resolve missing server fields and failure states with their contract owners.
5. Complete asset briefs and accessibility acceptance matrix.
6. Only after explicit owner approval and a phase change, consider implementation planning.

## Vault references

- [[Ruined Season Client Experience Architecture and Accessibility Handoff]]
- [[Ruined Season Visual and Audio Product Specifications]]
- [[Ruined Season Visual and Audio Product Specification Pack]]
- [[Ruined Season Visual and Audio Product Portfolio]]
- [[Art/Ruined Season Art Direction Bible]]
- [[2026-12-26 Ruined Season Visual Audio and Retention Decision-Grade Deep Dive]]
- [[Development Intelligence/Portfolio Dashboard]]


## Remote protocol source alignment — 26 December 2026

The screen set and UI behavior depend on [[../../API Contracts/Match Client and Remote Protocol - API Contract]] and [[../../Architecture/2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]]. UI must distinguish client RequestId from server OperationId, Accepted from Succeeded, and Pending/Unavailable from failure. Every display uses a MatchId/MapVersion/domain-revision snapshot. No local animation or prompt may claim success without authoritative confirmation.



## Ruined Season Shop / Exchange UI addendum — OD-070/OD-071

**Date:** 2026-12-27  
**Status:** Owner-directed design contract; UI implementation and Studio validation pending  
**Related:** [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Experience Design]], [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]], [[Production/Ruined Season Shop Catalog Expansion/Friend Trade and Gift UX State Machine]], [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Roblox Monetization SKU Integration]]

### 1. Visual system reuse

The Shop and Exchange must be built from the existing Ruined Season design tokens and component grammar in this document. Do not create a separate neon/arcade/gacha visual language.

- Canvas: midnight blue/deep charcoal.
- Secondary surfaces: storm grey, ash grey and weathered green.
- Quiet status: muted teal and neutral values.
- Attention: restrained amber.
- Error/blocked: muted red, paired with shape and explanatory text.
- Typography: compact hierarchy with legible item names, quantity and action labels; no decorative font for transaction detail.
- Motion: purposeful, short state transitions only. No attention-looping glows, fake urgency, strobing or celebratory effects before durable completion.
- No state relies on color alone. Use text, icon/shape and clear status labels together.

### 2. Persistent Shop surface

Shop opens only after explicit user action from persistent lobby navigation or the physical Outfitter & Exchange. It remains a non-blocking, focused panel.

Required regions:
- category navigation: Survivors, Threats, Emotes, Profiles, Owned/Inventory; Featured only when there is genuine approved content;
- item grid/list with stable card height, predictable thumbnail aspect ratio and readable name;
- detail panel with approved preview, compatibility, current player-specific price, available copy quantity, equip/reserved state and purchase CTA;
- clear purchase pending, cancelled, grant pending, confirmed, unavailable and recovery states.

Quantity UX:
- show Available quantity for each CosmeticId;
- distinguish Equipped/MatchReserved from Available copies;
- show TransferEscrow and Consumed state only where it is meaningful to the current player's own inventory;
- do not display raw CopyId, PurchaseId or internal transaction details;
- one completed purchase creates +1 copy, even when the player already owns copies;
- show the death-loss disclosure before purchase: Survivor outfits/Threat presentations may lose the equipped/reserved copy on authoritative death; stored duplicates remain; emotes/banners persist.

### 3. Exchange navigation and invitation notification

- Persistent Exchange entry is visible in the Waiting Room UI, with an unread/pending count sourced from a safe server snapshot.
- A received invitation must never auto-open the Exchange menu, modal, overlay or focused window.
- Do not steal keyboard/controller focus, move camera, block movement, freeze the recipient, or cover core HUD/party/matchmaking controls.
- Use one compact toast per new invitation, edge-positioned and non-blocking. It shows sender, request type (Trade/Gift), a short expiry hint and Accept / Decline / Later.
- Later/dismiss only hides the toast. It does not decline or remove the pending invite.
- The optional Exchange → Pending inbox lists active invites and lets the recipient accept or decline later.
- The Pending count is server-backed; toast visibility/dismiss state is client presentation only and cannot mutate invite status.
- No repeated toast spam for the same InviteId. Rate limits and expiry are server-owned.
- Trade/Gift is available in the Waiting Room only. Never interrupt active match HUD with a trade invite.

### 4. Trade session UI

After the recipient explicitly accepts an invitation:
- open one focused session for both participants;
- show both player names/avatars and the session type;
- show two clear columns/panes: **You give** and **You receive**;
- each line displays item name, icon/preview, category, quantity and applicable death-loss/persistence disclosure;
- only Available copies may be selected; server resolves quantities to concrete CopyIds;
- make item movement and offer ownership obvious; no ambiguous center pile;
- gift mode visually shows one-way giving and a recipient summary, not a fake item-for-item exchange;
- trade mode shows both outgoing and incoming contents;
- never hide a last-second edit, attach extra contents or mutate the offer after final confirmation.

Offer revision/status:
- show whether you are editing, waiting for the other player, ready, or the offer changed;
- every server-accepted edit changes OfferRevision and OfferFingerprint and clears both ready confirmations;
- an explicit **Confirm Offer** button binds agreement to the exact current offer revision/fingerprint;
- one player's readiness never starts countdown;
- visible offer changes must land for both clients in revision order.

### 5. Five-second countdown, cancellation and completion

- Countdown starts only after both participants confirmed the exact same offer revision/fingerprint and the server's preflight checks passed.
- Use a clear stable 5-second count and progress ring/bar; it must be visible to both clients and derived from the server deadline.
- Client UI may use the synchronized server-time deadline to animate the displayed countdown, but only the server owns state and commit.
- Either participant has a continuously visible **Cancel Trade** action.
- Offer edits, cancellation, disconnect, friendship/policy/price-level failure, profile lease loss or copy invalidation cancel/reset the countdown.
- When countdown reaches zero, show **Completing trade…**, not success. The server revalidates and commits through the durable TransferId coordinator.
- Show **Trade complete** only when the server reports durable Completed.
- Unknown write outcome shows **Trade pending recovery**. Never imply success, failure or release escrow until the same TransferId has been reconciled.
- Reduced-motion mode shows static countdown state text and progress without pulsing/scale effects.

### 6. Notification, menu and HUD hierarchy

Priority for the Waiting Room:
1. Core party and matchmaking status.
2. Player action currently selected or required.
3. Passive Exchange notification/toast.
4. Secondary shop/owned inventory state.
5. Decorative/ambient content.

Priority during match:
1. Threat telegraph and actionable danger.
2. Player role/state.
3. Objective and valid interaction.
4. Teammate state and match phase.
5. Secondary/optional panels.

Trade is not available as an overlay during a live match. Shop/Exchange notification must never cover primary objective, threat warning, downed/revive or core input regions. One passive notification is preferable to a stack; additional invites are summarized by the Exchange badge/inbox.

### 7. Responsive layout and input behavior

- Touch: large separated Accept / Decline / Later, thumb-reachable Confirm/Cancel, vertical trade rows on narrow screens, no overlapping movement/camera controls.
- Gamepad: deterministic focus order, visible focus state, semantic input hints, reliable back/cancel and no mouse-hover-only affordances.
- Keyboard/mouse: direct navigation with clear focus/hover, but essential text and options remain visible without hover.
- PreferredInput switching must not reset the selected offer, clear a valid server confirmation without reason, or lose focus.
- Safe-area and orientation-aware layout; long names, item names, quantities and status strings must not clip or overlap.
- Text/UI scale, color contrast, localization, reduced motion, low-effects and audio-muted modes preserve the same meaning.
- Use flexible layouts and constraints rather than a single fixed desktop coordinate layout. Validate in Roblox Studio at actual target viewport sizes; do not invent a minimum pixel size before the device matrix is agreed.

### 8. Studio MCP visual verification capture list

Use the Studio MCP playtest and capture process defined in [[Research/2026-12-27 AI Coding Reliability and Roblox Studio MCP Execution Protocol]].

Required static screenshots:
- Shop category and detail view;
- inventory quantity with Available and Equipped/MatchReserved states;
- invite toast with menu closed;
- Exchange → Pending inbox;
- one-ready/waiting state;
- both-ready state before countdown;
- countdown at 5 and mid-count;
- countdown cancelled by offer edit and by user action;
- Completing, Completed and RecoveryPending;
- gift one-way layout and item-for-item trade layout;
- the same states on touch, gamepad and keyboard/mouse layouts.

Use short video capture for countdown synchronization, toast entrance/dismissal and menu transitions where screenshots cannot verify timing. Record server + both client console logs with the two-client scenarios. UI acceptance requires visual inspection and interaction tests; a successful script compile is not UI proof.

## Implementation blueprint cross-reference

The executable engineering contract for this design is [[Production/Ruined Season Shop Catalog Expansion/Implementation Blueprint - Copy Economy Trading and UI]]. It defines Luau module ownership, server remote contracts, persistence semantics, cross-profile transfer recovery, match reservation/death-loss operations, client screen states, accessibility requirements and mandatory Studio/test acceptance gates. This document remains the product/design authority; the implementation blueprint supplies the coding contract.


## Audio system integration cross-reference

**Status:** Audio production specification is detailed; implementation and Studio validation remain pending.

- [[Production/Ruined Season Audio Production/Ruined Season Complete Audio Design Bible and Event Catalog]] defines the AudioDirector, priority buses, lobby/shop/inventory/exchange/HUD events, captions, volume controls, reduced-effects behavior and acceptance matrix.
- UI success sounds follow authoritative server confirmation. Purchase, gift, trade, reward and match-transfer requests do not play success cues merely because a client submitted them.
- Critical audio cues always have visual/text equivalents. Mute, mono, low volume and reduced-effects settings preserve gameplay information.


## Platform implementation constraints — research cross-reference

The screen/state design above remains the visual and interaction authority. Codex must also apply the current Roblox platform constraints documented in [[Research/Roblox Studio MCP, Persistence, UI and Performance Implementation Addendum]]:

- Important interactive ScreenGuis must respect Roblox/device safe areas; use CoreUISafeInsets unless a specific screen has a documented reason not to.
- Use responsive layouts and constraints together. UIScale is not a substitute for size limits, aspect-ratio protection, text-size handling or device testing.
- Honor GuiService.PreferredTextSize and verify that any UITextSizeConstraint does not defeat the player's chosen text size.
- Preserve keyboard/gamepad focus. Passive trade invitations never steal focus or force a menu open.
- Capture and inspect actual viewport screenshots across touch, keyboard/mouse and gamepad layouts, including safe-area and text-size variants.
- Measure frame-time consistency and network behavior on representative devices. Do not approve UI smoothness from a single desktop screenshot or average FPS alone.
- Use local client-side interpolation for presentation-only UI/effects where server ownership is unnecessary; authoritative game state and transaction results remain server-owned.

These are implementation/verification constraints, not permission to invent final pixel values, breakpoints, color tokens or motion durations. Numerical design tokens remain subject to the UI system's existing approval boundary.


## Audio research and prototype audit update

The current audio implementation authority includes verified AudioPlayer/AudioEmitter/AudioListener lifecycle, permission, spatialization, loading and acceptance details. Before implementation, Codex must also read [[Production/Ruined Season Audio Production/Legacy Audio Prototype Audit and Migration Checklist]] and must not copy the legacy vault prototypes unchanged. UI and map audio success cues remain gated by authoritative state; critical information must retain visual/text equivalents.


## Audio event contract cross-reference

See [[Production/Ruined Season Audio Production/Audio Gameplay Event Contracts and Authority Matrix]] for authoritative sound-trigger semantics. Audio is presentation only and consumes safe, server-authoritative, revisioned outcomes. Never treat a client intent, UI click, local countdown, prompt completion or animation marker as proof of gameplay success. Success cues follow committed domain state; stale revisions and duplicate EventIds/OperationIds are ignored. Critical audio retains visual/text equivalents.

## Platform safe-area and player text implementation clarification — 27 December 2026

- Interactive ScreenGui surfaces (HUD, objective prompts, menu buttons, shop, Exchange, toasts and status labels) should use ScreenInsets = CoreUISafeInsets unless a measured, documented layout requires another mode. DeviceSafeInsets protects device cutouts but not Roblox top-bar controls; ScreenInsets=None is for non-interactive background artwork only.
- Do not use IgnoreGuiInset as a global responsive-layout switch. Roblox documents that this can change the effective ScreenInsets behavior from CoreUISafeInsets to DeviceSafeInsets.
- Do not add custom rapid player-to-player text in trade notes, radios, phones or direct-message panels through ordinary remotes. Conversation under 60 seconds must use TextChatService. Player-editable text displayed to others that is not chat still requires filtering and server-side one-minute rate limits.
- See [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] and the UI state/acceptance contracts for detailed test cases.

## Performance, loading and May 2027 communications update — 27 December 2026

- Every screen, HUD and world-interaction implementation must use the current Roblox performance contract: consistent frame times, not average FPS alone. Profile CPU/GPU/frame spikes using MicroProfiler and expensive Luau calls using Script Profiler in both Client and Server contexts.
- Do not preload the entire Workspace or all five maps. Use ContentProvider:PreloadAsync selectively for loading-screen UI, essential common UI and the selected starting region/role assets. Distant, optional and unselected map assets remain streamed/on-demand. Loading screens need bounded wait/fallback behavior.
- Treat the first 60 seconds as a critical join/asset-loading window. Keep optional friend list, detailed catalog, social and analytics calls out of the blocking join path; do not remove required profile or policy checks.
- Test UI with extreme text scale, longest item names, empty and maximum inventories/offers, and all target aspect ratios. AutomaticSize, layouts, AutomaticCanvasSize and UISizeConstraint must not create overflow or unstable parent sizing.
- World-space pings are non-chat. If a later communication design adds preset phrases, review Roblox Quick Words requirements; if it adds conversation, use TextChatService/platform-integrated chat. Roblox's current guidance schedules platform-integrated chat and Quick Words changes for May 2027, so re-check the official docs before release.
- Full source links and acceptance scenarios: [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §16.

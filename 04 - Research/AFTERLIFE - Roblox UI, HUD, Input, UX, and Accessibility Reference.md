# Roblox UI, HUD, Input, UX, and Accessibility Reference

Date: 2026-12-26 | Status: UI architecture/design only

## Existing project coverage

Game Research/33 provides a broad UI/HUD field guide. Vault Research/54 defines the client architecture gap; the Client Protocol contract defines request/response/notification envelopes. This page expands layout, responsive behavior, semantic input, screen inventory, and accessibility.

## UI/UX principles

Roblox Creator Docs emphasizes prioritization, attention, visual language, conventions, and consistency. Each screen should answer: what is the player doing, what matters now, what choices exist, and what information is needed? AFTERLIFE prioritizes immediate danger/action and current objective; secondary status/progression must not compete.

## Responsive layout

- Use UDim2 scale for proportional placement and offsets for local spacing.
- Set AnchorPoint intentionally.
- Use layout containers for repeated lists/cards.
- Define ZIndex and modal ownership centrally.
- Use UIAspectRatioConstraint for fixed-shape elements.
- Use UIScale/size constraints carefully; do not make text/hit targets unusable.
- Use AutomaticSize for localization/content growth with maximum bounds.
- Use ScrollingFrame with explicit canvas sizing for long menus.
- Define shared typography, spacing, color, icon, radius, and motion tokens.

## Mobile and cross-platform

Roblox docs identify reserved lower-corner touch zones and thumb-reach areas. Keep frequent actions within comfortable reach; do not obstruct movement controls. Design portrait and landscape separately. Contextual actions appear only when relevant. Gamepad needs focus order/default focus/confirm/cancel/back. Do not rely on hover or mouse pointer on console. Explicitly decide supported device classes.

## Semantic input

Candidate actions: Move, Look, Jump, Sprint, Crouch, Interact, PrimaryAbility, SecondaryAbility, Ping, OpenMenu, Confirm, Cancel, Navigate. Exact actions depend on approved mechanics.

Candidate contexts: LobbyNavigation, SurvivorGameplay, ThreatGameplay, ModalMenu, ResultsNavigation, optional Spectator/Rejoin. A modal suppresses conflicting gameplay input.

The Roblox Input Action System uses InputContext, InputAction, InputBinding, and PreferredBinding; captured Creator Docs includes a BetaAlert, so adoption is conditional on current release status. Keep semantic actions independent of the binding API.

## AFTERLIFE screen inventory

Lobby browser/party/room/ready/map vote/invite/privacy; transfer/loading; role reveal/briefing; Survivor HUD; Threat HUD; shared phase/objective alerts; settings/accessibility; results/settlement; return/rejoin; shop only after monetization approval.

Survivor HUD: objective/next action, danger cue, contextual prompt, only approved condition/resource/team data. Threat HUD: own objective/phase/ability/cooldown/resource and approved target context. Neither HUD may leak hidden/private information.

## HUD hierarchy

1. Immediate danger/action.
2. Current objective and next action.
3. Role/participant state needed now.
4. Team progress/contextual resources.
5. Secondary progression/social data.

Important states use text + icon, never color alone. Inactive controls stay hidden until relevant. Role information asymmetry is enforced by server projections.

## UI motion and state

TweenService can animate position, size, rotation, transparency, color, and multi-property transitions. Use motion to communicate state, not decorate every control. Avoid blocking urgent actions or implying success before server confirmation. Cancel obsolete tweens when state changes. Reduced-motion governs shake/flash and nonessential transitions.

Each controller models Uninitialized, Loading, Ready, Submitting, Pending, Confirmed, RetryableFailure, TerminalFailure, Closing. RequestId correlates actions; EventId deduplicates notifications; SnapshotRevision prevents stale overwrite. Revision gaps request a fresh snapshot.

## Accessibility and localization

Use readable scalable text, visible focus, keyboard/controller/touch navigation, audio-independent danger/objective cues, captions for critical audio where feasible, reduced motion/flashes, comfortable touch targets, and localization-safe layout. Never make essential information color-only or audio-only. Respect Roblox core UI, safe zones, notches, and touch controls.

## Privacy

Never replicate profile keys, lease/claim tokens, receipt IDs, reserved-server secrets, operator recovery state, hidden roles, or private inventory. UI consumes allowlisted snapshots only.

## Deferred ideas

Shared UI token/component sheet; role-specific HUD modules from safe snapshots; context prompt with action/cost/progress/device glyph; threat telegraph banner plus spatial cue; journey status reused across lobby/loading/results/reconnect; accessible objective markers; input remapping after action semantics approved.

## Sources

Roblox/creator-docs main: UI/UX blob 35d45828d63590aca1b73c9a9677288aa269446b; UI position/size blob ceb0c9b81094315ff3802dbe4e2f244bb6da3afd; size modifiers blob 8e8f7fb928a50a04616f57f04f9feaaefd7cc5fc; UI animation blob a31433b7ca12762240cd5485e5ba27a6cb1ae852; Input Action System blob 4e78467773c9b275e31d1296fce40451f0895d56; Onboarding blob 72ac0a40b7dbb25717da36b0d3200ea35a7157c9; Remote events blob cf4e465033408fa66fe069d43f75130166f10f1e.

## Status

Design only. No GUI, layouts, LocalScripts, input bindings, HUD, shop, or client mapping created. No tests, Studio, visual validation, runtime simulation, publishing, deployment, or playtesting occurred.


## Cross-repository companion

Game repository Research/35 (AFTERLIFE Client Architecture UI and HUD Production Bible) provides the project-specific screen/component inventory and lobby/match UI sequence. Vault Research/71–72 provide the client journey and remote traceability baseline. This page expands platform layout/input/accessibility principles; it does not approve a visual design or client implementation.

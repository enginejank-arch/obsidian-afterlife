# Ruined Season — Complete UI and HUD Production Specification

**Document ID:** RS-UI-PROD-001  
**Date:** 2026-12-27  
**Status:** Owner-directed design and Codex implementation handoff; implementation remains unverified.  
**Authority:** Subordinate to the approved Ruined Season GDD, Art Direction Bible v1.0 (OD-061), OD-067 social lobby/matchmaking architecture, OD-070/OD-071 copy-economy and exchange decisions, server API contracts, map manifests, and canonical client screen-state map.

> This is a design and implementation contract. It does not claim that any ScreenGui, LocalScript, asset, layout, animation, Studio test, or runtime integration has been created.

## 1. Non-negotiable principles

1. The world is the spectacle; the UI carries certainty. Quiet field-instrument styling, restrained motion, high readability, contextual disclosure.
2. Server state is truth. The client renders revisioned snapshots and submits bounded intent. It never decides purchases, inventory quantities, trade completion, death-loss, objective completion, damage, escape, rewards, or match outcomes.
3. Every action has a lifecycle: available → submitted/pending → authoritative accepted or rejected → completed/reconciled. Pending is never success.
4. One shared design system spans lobby, match, shop, inventory, Exchange, results and settings.
5. Keyboard/mouse, gamepad, touch, dynamic PreferredInput changes, orientation changes and safe areas are first-class.
6. Keep the live HUD quiet; detailed information is progressively disclosed in optional panels. Never hide critical counterplay behind a menu.
7. No through-wall survivor markers, hidden Threat information, false teammate states, or telegraph cues that exceed approved rules.
8. Do not invent match timings, cooldowns, objective values, map availability, queue estimates, prices, product types, interaction ranges, recipes or pixel coordinates. Read the governing contract or record a blocker.
9. Do not silently change existing contracts. Inspect source and authority maps before creating/remapping remotes, modules, attributes or screen states.
10. No fake completion. A mockup, screenshot, authored test or local animation is not proof of server integration or live multiplayer behavior.

## 2. Visual system and reusable component library

### 2.1 Visual direction
Use the approved premium stylized survival-horror direction: charcoal and midnight blue foundations; storm grey, ash grey, weathered green and muted teal secondary surfaces; pale moonlight for neutral information; restrained amber for attention; muted red for danger/failure. Completion uses a calm pale neutral/teal treatment, never loud arcade green.

Panels are layered dark translucent surfaces with subtle edges and restrained texture. Typography is highly legible and compact. Icons pair with text for critical states. Motion is brief and purposeful. All states remain distinguishable in grayscale by shape, icon and text, not hue alone.

### 2.2 Design tokens
Create one shared token registry for semantic colors, typography, spacing, radii, borders, focus, elevation and motion. Screens must not hard-code independent palettes or component dimensions. Exact numerical values are selected during Studio visual review against approved art/accessibility requirements; do not invent a competing palette.

### 2.3 Shared components
Build reusable components with documented inputs, intents, snapshot dependencies, focus behavior, responsive variants and loading/empty/error states:

- AppShell, ScreenRouter, PanelSurface, PanelHeader, SectionLabel, Divider.
- PrimaryButton, SecondaryButton, DestructiveButton, IconButton.
- SemanticStatus, InputGlyph, PlayerIdentity, PlayerRow, PartyMemberCard, TeamStatusItem.
- MapDestinationCard, MapAvailabilityBadge, MapVoteCard.
- ObjectiveCard, ObjectiveStepRow, ProgressMeter, InteractionPrompt, InteractionProgress.
- ThreatStateCue, TelegraphLayer, EnvironmentalThreatStatus.
- InventoryItemCard, QuantityBadge, EquippedBadge, ReservedBadge, CopyLossNotice.
- CosmeticPreviewStage, PreviewControls, ProductPriceLine.
- TradeOfferSlot, TradeOfferSummary, TradeReadyStatus, TradeCountdown.
- Toast, PassiveInviteToast, NotificationCenter, ModalDialog, ConfirmationSheet.
- LoadingState, EmptyState, ErrorState, PendingRecoveryState.
- SettingsRow, ToggleRow, SliderRow, KeybindRow, CaptionPreview.
- Tooltip, ContextMenu, TabBar, NavigationRail, BottomNavigation.

Presentation components must not own server truth. Avoid one giant LocalScript per screen and avoid duplicated state stores.

## 3. Complete screen inventory

### A. Global shell and navigation

**A-01 App Shell / Screen Router**
Owns root ScreenGui lifecycle, safe-area insets, modal/toast layers, focus scope and route stack. Route transitions clean up subscriptions, tweens, input contexts and temporary instances. Prevent duplicate ScreenGuis on respawn/rebootstrap. Match-critical HUD remains mounted while optional panels open only in permitted phases.

**A-02 Persistent Navigation**
Lobby navigation: Junction/Home, Play, Loadout, Shop, Exchange, Profile, Settings. Text plus icons; selected state is clear without color alone. Collapse to compact/bottom navigation on narrow screens. Preserve predictable back/close behavior. Do not expose lobby navigation as interactive during a match unless explicitly permitted.

**A-03 Toast / Notification Center**
Priority queue, coalescing repeated low-priority events, no obstruction of movement or telegraphs. Pending invitations remain discoverable after a toast disappears. Every notification has a semantic label and optional action.

### B. Junction / lobby

**B-01 Junction Home**
First screen after confirmed lobby arrival. Ruined Season identity, profile access, party state and Play/Queue as primary focus; five map briefing destinations and Loadout, Shop, Exchange, Profile, Settings as secondary destinations. Show only server-confirmed party/queue state. Include profile loading, reconnecting and unavailable-service states.

**B-02 Five-Map Browser**
Exactly five V1 maps:
- The Hollow Forest — Warden.
- Rookery Fairgrounds — Bellman.
- Ashglass Foundry — Breaker.
- The Forgotten Valley — Tempest.
- Cinderline Ridge — Wildfire.

Each card shows title, approved art, Threat identity, concise briefing, availability and vote/selection state when supported. Tempest and Wildfire are environmental Threats, never humanoid portraits or character skins. Availability comes from the canonical map catalog/runtime readiness, not card existence.

**B-03 Map Detail / Briefing**
Expanded map view with approved art, Threat identity, high-level mechanics, survival affordances and warnings. Use canonical map specs/manifests. Do not invent routes, objective counts, hazard timing or exits; do not reveal hidden Threat information.

**B-04 Party Panel**
Leader, members, invites, ready/join/leave/disconnect states and capacity from party snapshot. Leader-only actions appear only when server confirms caller leadership. No assumed friendship or fake online status. Confirm destructive actions where contract requires.

**B-05 Player Invite**
Use approved platform/service target selection; do not invent friend enumeration APIs. Show pending, delivered, accepted, declined, expired and unavailable. Handle duplicate submissions and rate limits. Do not expose private profile data.

**B-06 Ready / Queue Panel**
Show party composition, readiness, queue, map selection/vote and next step. Distinguish only states actually exposed by contracts: NotReady, Ready, QueueRequested, Queued, Forming, Reserved, TeleportPending, Arrived, Cancelled, Rejected, RecoveryPending. No invented ETA, countdown or match-start promise. Disable duplicate submission while pending and follow stable operation-ID retry rules.

**B-07 Map Vote**
Render only candidates and vote state from MapVoteService. Show own vote, permitted totals, closed/resolved state and authoritative deadline if present. Server resolves winner. Handle stale vote revisions.

### C. Match entry and role reveal

**C-01 Transfer / Loading**
Restrained branded transition. Distinguish loading, teleport pending, arrival confirmation, timeout, failure, reconnect and recovery pending. Loading completion is not match admission. Do not reveal role/roster before authorization.

**C-02 Role Reveal**
Role identity and one concise control hint. Branch for Survivor, Warden, Bellman, Breaker, Tempest and Wildfire. Tempest/Wildfire are environmental-control presentations, not character avatars. Controls and ability availability come from role/action snapshots and current input bindings. Skip only when safe.

**C-03 Match Briefing**
Map identity, current objective phase, approved mechanics and accessibility cues. Never expose hidden location/state or unsupported information.

### D. Shared in-match HUD

**D-01 Shared Match HUD**
Quiet persistent frame: match phase, role identity, primary objective or Threat state, contextual action, permitted team status and notifications. Preserve central sightlines, actors, routes, objectives, exits and telegraphs. Secondary detail collapses. Mount once and clean up correctly on exit/respawn.

**D-02 Contextual Interaction**
Show only when authoritative snapshot says an interaction is available. Show semantic action and current device glyph. States: hidden, available, submitting, in progress, completed, rejected, blocked, stale/syncing. Progress only from authoritative snapshot. Input animation is not success. Tap/hold semantics only if contract defines them.

**D-03 Objective Tracker / Board**
One primary objective card plus compact team progress and expandable board. Exact IDs, labels, dependencies, statuses and progress from objective snapshots. Distinguish locked, available, in progress, completed, blocked, failed, pending confirmation and rejected. Do not calculate victory, extraction readiness or individual escape locally.

**D-04 Team Status**
Only roster states allowed by privacy/role policy: active, downed, rescued, escaped, disconnected, unknown. No wallhack indicators, unauthorized distance/direction/health. State uses icon/shape plus text.

**D-05 Action Feedback**
One system for accepted, pending, rejected, blocked, unavailable and completed. Show only server-provided rejection reasons. Coalesce duplicate events; ignore stale results; never show success because a button animated.

### E. Survivor HUD and panels

**E-01 Survivor Field HUD**
Objective and contextual action are primary. Team state is compact. Resource indicators only for currently relevant resources present in snapshot. Danger and evacuation context follow approved map/Threat visibility rules. Do not invent health, stamina, noise, visibility or status mechanics absent from contracts.

**E-02 Inventory**
Categorized items, quantity, selection, capacity if authoritative, equipped/reserved/locked states. Separate gameplay resources from durable cosmetic copies. Survivor outfit copy counts distinguish available copies from the currently equipped/match-reserved copy. Reserved copy cannot also be traded or equipped elsewhere. Use is a bounded intent; consumption follows server response. Include empty/loading/stale/full/recovery states.

**E-03 Crafting**
Recipe catalog and ingredients from approved snapshots. Show unavailable ingredients and server-provided reason. Pending → accepted/rejected → applied; no optimistic decrement. No invented recipe, output quantity, time or cost.

**E-04 Shelter / Placement**
World placement preview plus compact valid/invalid status. Reason only if server supplies it. Preview is advisory; server acceptance is definitive. Do not obscure target or controls.

**E-05 Ping / Communication Wheel**
Small fixed server-approved semantic pings, radial/list variants for touch/gamepad/keyboard. No mandatory voice chat. Server validates target/meaning/rate. Do not reveal unauthorized positions.

**E-06 Downed / Rescue**
Clear state and permitted rescue action. Countdown only if authoritative and exposed. Distinguish Downed, RescueAvailable, RescuePending, Rescued, Eliminated, Unknown when supported. No false progress or death-loss before authoritative death. Reconcile on reconnect.

**E-07 Extraction / Individual Escape**
Team extraction readiness and each player's individual escape are separate. Show only valid route/exit and eligibility. “Escaped” only after server records individual escape. Distinguish objective completed, extraction opened, extraction available, player escaped and match finalized.

### F. Threat controller HUDs

**F-01 Threat Command HUD**
Role-specific controls, phase, ability availability and target context. Labels/glyphs from approved ability catalog and PreferredInput. Render only contract-backed ready/unavailable/submitting/active/recovery/rejected/syncing states. No invented cooldown/range/hitbox/charge. Do not obscure field of view.

**F-02 Warden**
Grounded physical hunter. Only approved trace-reading and ability cues. Never imply omniscience, teleportation or through-wall tracking. Cosmetic variants preserve attack wind-up, reach and silhouette.

**F-03 Bellman**
Deliberate fairground misdirector with one signature tolling prop. Only approved misdirection/ability state and validated target context. No clown/jester/ringmaster treatment or arbitrary teleport implication.

**F-04 Breaker**
Heavy physical hunter. Readable grounded attack wind-up/active/recovery only when exposed by authoritative ability state. UI never suggests extra reach, damage, armor or invulnerability.

**F-05 Tempest Environmental Controller**
Environmental control panel for pressure front and approved storm phase. No humanoid portrait, body skin or character animation. Wind/current/grid/structural states only from authoritative disaster snapshot. Preserve high ground and evacuation readability; no false global all-clear.

**F-06 Wildfire Environmental Controller**
Wind shift, bounded fuel region, warned ignition, smoke direction and firebreak/evacuation context only from authoritative snapshot. No humanoid portrait/skin. Smoke is not a substitute for hazard boundary; preserve route readability.

### G. Spectator and match closure

**G-01 Spectator**
Only when server authorizes. Show permitted target and target switching; no hidden information beyond spectator policy. Label spectator mode and prevent gameplay intents. Handle no valid target.

**G-02 Results**
Team outcome, individual escape, role contribution and truthful statistics from immutable result payload. Never invent MVP, kills, assists, contribution or rewards absent result contract.

**G-03 Reward Delivery**
Explicit Earned → Saving → Applied, with PendingRecovery branch. Applied only after durable profile application confirmation. Stable GrantId/operation identity; no duplicate grants on retry.

**G-04 Return / Requeue**
Show per-player return transfer, destination confirmation and state. Requeue is separate and explicit; never auto-requeue. Unknown transfer outcome remains pending/recovery until reconciled.

### H. Shop, copy inventory, gifting and Exchange

**H-01 Shop Landing**
Families: Survivor outfits, Threat cosmetics, lobby emotes, profile banners. Curated launch assortment only; do not expose all 114 mapped rows by default. Cards show name, category, preview, copy count and current player-specific Roblox price when verified. Product appears only after product type, ID, grant, asset, policy and approval gates pass.

**H-02 Product Detail / Preview**
Large preview, concise cosmetic description, compatibility/role, dynamic price and purchase action. No gameplay advantage language. Prompt opened is not purchase success. Distinguish cancelled, pending, receipt pending, grant applied, failed/recovery. Repeat purchase remains possible where configured; quantity increments only after receipt processing.

**H-03 Loadout**
Separate Survivor outfit and Threat presentation loadouts. Show available quantity, equipped copy, match reservation and unavailable state. Prevent double-reserving one copy. Tempest/Wildfire are system presentations, not humanoid skins.

**H-04 Copy Inventory**
Stack by stable CosmeticId and integer quantity. ProductId maps to grant definition, then CosmeticId; never use ProductId as UI identity. Distinguish Available, Equipped, ReservedForMatch, OfferedInTrade, PendingTransfer and ConsumedOnDeath. No client decrement. Duplicate copies are valid quantities, not AlreadyOwned.

**H-05 Exchange Landing / Pending Invites**
Recipient is not forced to open Exchange. A passive, dismissible toast appears; it does not force a modal or open a menu. “Later” or dismissal leaves invite pending until expiry/revocation. Recipient can later open Exchange → Pending to accept/decline. Decline and expiry are distinct. Badge comes from server snapshot, not toast count. Avoid interrupting active gameplay.

**H-06 Trade Session**
Two symmetrical offer panels with partner identity, offered copies, requested copies, quantities and offer revision. Picker excludes unavailable, equipped/reserved, already-offered, non-tradeable and policy-ineligible copies. Both players must confirm the exact same immutable offer revision. Any edit invalidates both confirmations and resets countdown. Five-second countdown begins only after both confirmations. Either side can cancel. Disconnect, eligibility loss, offer change, reservation conflict or invalidation cancels before commit. At zero, server revalidates and commits durable transfer; zero is not success. States: Reviewing, WaitingForPartner, BothConfirmed, Countdown, Committing, Completed, Cancelled, Expired, Rejected, RecoveryPending. Completed only after durable transfer and both inventory views reconcile. Never optimistically remove/add copies. Server checks Roblox paid-item trading eligibility for both players.

**H-07 Gift Flow**
Recipient, item/copy selection, review, confirm, pending, delivered/failed/recovery. One-way durable transfer; show exact recipient and copy quantity before confirmation. Reserved/offered copies cannot be gifted. Success only after recipient inventory confirms. Offline queued delivery only if durable gift contract explicitly supports it. Gifting cannot bypass paid-item eligibility or platform restrictions.

**H-08 Transfer History / Recovery**
Server-backed completed/pending/failed summaries with stable TransferId for support. No internal secrets. Pending is neither failed nor completed until reconciled. Retry only when contract permits.

### I. Profile and social expression

**I-01 Player Profile**
Display name/avatar, selected banner and equipped emotes plus public data allowed by privacy policy. Do not expose private inventory, trade history or purchase data. Banner/emote selection is independent of match-only cosmetic death-loss.

**I-02 Emote Wheel**
Contextual input-aware wheel/list. Only unlocked/equipped emotes. Does not block movement or imply immunity/gameplay action.

**I-03 Player Inspect**
Public profile and allowed social actions. Trade/gift entry only when eligible and policy allows. No private inventory or unauthorized match state.

### J. Settings, accessibility, onboarding and safety

**J-01 Full Settings**
Independent audio categories where supported, text/UI scale, contrast, captions, reduced motion, reduced camera shake, reduced visual effects, input/focus options. Persist through approved settings store. Preview safely; reset confirmation. Every control has label, current value and focus state.

**J-02 Accessibility Quick Panel**
Fast access to captions, reduced motion, camera shake and UI scale. Does not pause authoritative simulation. Changes do not hide critical state.

**J-03 Input Help**
Context-sensitive semantic InputAction mappings and dynamic keyboard/gamepad/touch glyphs. Rebind only if architecture supports persistence. Never hard-code one device's key labels.

**J-04 Onboarding / Tutorial**
Brief, skippable, role-specific guidance teaching only implemented mechanics and approved map interactions. Never block counterplay or fabricate objectives/abilities.

**J-05 Safety / Report / Block**
Use Roblox-supported moderation/report affordances and platform UI where appropriate. Do not build a competing private moderation system or collect unnecessary personal data. No mandatory voice chat.

## 4. Snapshot, intent and lifecycle contracts

- Client reads only approved client snapshots/events.
- Validate MatchId, MapVersion, PhaseRevision and domain revision. Ignore stale/mismatched revisions; never merge incompatible snapshots.
- Server-owned state is rendered; local state is limited to focus, hover, open tab and animation.
- Every mutation documents owning service/remote, bounded payload, stable OperationId/RequestId, phase prerequisites, rate limits, pending/accepted/rejected/reconciliation, idempotent retry and disconnect behavior.
- Do not create a RemoteFunction/RemoteEvent merely because a screen needs one. Reuse approved contracts or propose versioned migration with caller audit.
- One client bootstrap owns subscriptions. Screen controllers subscribe through shared store and clean up connections, tasks, tweens, input contexts and instances on route change, respawn and shutdown.
- No screen polls DataStores or privileged server APIs.

## 5. Responsive layout and input

Device classes: phone portrait, phone landscape, tablet, desktop/windowed and console/TV safe area. Choose breakpoints in Studio against representative devices; do not guess fixed pixel coordinates.

All devices use the same semantic actions. PreferredInput changes glyphs/hints immediately. Keyboard/mouse has pointer and visible focus; no hover-only actions. Gamepad has predictable focus order, visible focus ring and no focus traps. Touch targets are reachable and do not overlap movement/camera zones. Orientation changes preserve route, focus when possible and unsent draft state. Trade confirmation, purchase prompts and critical warnings must work without precision pointer input.

Accessibility gates:
- Critical meaning survives grayscale.
- Critical audio information has captions/visual equivalent.
- Muted audio does not remove gameplay information.
- Reduced motion removes decoration while preserving state/direction.
- Reduced effects preserve counterplay windows and warning footprints.
- Text scaling does not clip buttons, labels, quantities or objectives.
- Controller focus is visible and keyboard navigable.
- No critical state relies only on sound, vibration, color or animation.

## 6. Five-map HUD adaptation

| Map | Adaptation | Required readability |
|---|---|---|
| The Hollow Forest — Warden | Approved trace/evidence and Warden ability cues | No through-wall tracking; preserve evidence and extraction cues |
| Rookery Fairgrounds — Bellman | Approved misdirection/toll cues, route and objective state | Real objective/route information remains legible |
| Ashglass Foundry — Breaker | Approved foundry hazard/structural cues | Physical attack wind-up, objectives and safe routes remain visible |
| The Forgotten Valley — Tempest | Wind, current, flood, grid and structural states | High ground/evacuation legible; no false all-clear |
| Cinderline Ridge — Wildfire | Wind shift, bounded fuel, warned ignition, smoke direction, firebreak | Hazard perimeter and evacuation route distinguishable |

No map-specific HUD mechanic may be added unless present in canonical map specs/manifests.

## 7. Dependencies and target client architecture

Before implementation, build a dependency register for art tokens, screen/component asset keys, map catalog/manifests, role/ability snapshots, objective/interaction snapshots, roster privacy policy, copy lifecycle/trade/gift contracts, purchase/receipt/grant lifecycle, result/reward/return contracts, input mappings, accessibility persistence, localization, verified asset IDs/provenance and performance budgets.

Target architecture to reconcile with actual source (not duplicate blindly): ClientBootstrap, ScreenRouter, ClientSnapshotStore, ClientIntentGateway, InputRouter, AccessibilitySettingsController, NotificationCenter, HUDController, LobbyController, MapBrowserController, PartyController, QueueController, RoleRevealController, ObjectiveController, InventoryController, CraftingController, ShelterPlacementController, ThreatControllerHUD, SpectatorController, ResultsController, ShopController, ExchangeController, ProfileController, SettingsController and shared components/token registry.

Presentation components are separate from data/state controllers. All mutations pass through one validated intent gateway. Prefer declarative render functions driven by normalized view models.

## 8. Codex execution sequence

**Phase 0 — Reconnaissance (blocking):** Confirm actual game repo/branch/dirty state, exact Studio MCP instance and studio_id, place identity, DataModel, Rojo mappings, StarterGui/StarterPlayerScripts/ReplicatedStorage/remotes, existing UI and exact snapshot/request fields. Read all canonical docs/contracts. Produce screen→source→contract→dependency→owner→test crosswalk. Protect unrelated changes. No edits before this crosswalk.

**Phase 1 — Foundations:** Token registry, AppShell, router, modal/toast, input router, safe areas, snapshot store, intent gateway, shared component library. Verify lifecycle cleanup and no duplicate UI/listeners.

**Phase 2 — Lobby/social:** Junction home, five map cards/details, party, invites, ready/queue, map vote, transfer/loading, role reveal and briefing.

**Phase 3 — Match HUD:** Shared frame, survivor HUD, Threat controller variants, objectives, interactions, team status, pings, crafting, shelter, downed/rescue, extraction/individual escape and spectator.

**Phase 4 — Economy/social commerce:** Shop, details, copy inventory, loadout, purchase/receipt feedback, passive invite, pending invites, trade session, mutual-confirm 5-second countdown, gifts and transfer recovery. Keep live commerce/exchange disabled until product types, grants, policy and durable transaction backends pass.

**Phase 5 — Closure/settings:** Results, rewards, return/requeue, profile, emotes, settings/accessibility, onboarding and safety.

**Phase 6 — Verification:** Static/analyzer checks; Studio Play Solo and Start Server with at least two clients; stale snapshot, rejected action, duplicate click, timeout, respawn, reconnect, orientation, device switch, low graphics and reduced motion. Capture screen/state/device screenshots, inspect client/server output, fix introduced errors/warnings, independent review of diffs/contracts/cleanup/exploit surface/evidence.

Parallelize only isolated screen groups after stable interfaces and file ownership. Shared bootstrap, tokens, router, snapshot store, intent gateway and remotes have one integrator.

## 9. Mandatory targeted test scenarios

1. Recipient gets trade invite while Exchange is closed; passive toast; Later/dismiss leaves it pending; later accept via Exchange → Pending.
2. Both players accept invitation; neither can finalize alone.
3. Offer edit after one/both confirmations invalidates confirmations and resets countdown.
4. Five-second countdown starts only after both confirm same offer revision.
5. Either player cancels during countdown; no commit.
6. Disconnect, eligibility loss, stale offer or reservation conflict cancels before commit.
7. Countdown zero triggers final server revalidation and durable commit; Completed only after both inventories reconcile.
8. Duplicate Developer Product purchase grants multiple copies only after receipt processing.
9. Match reservation prevents an equipped/offered copy from concurrent transfer.
10. Confirmed survival/escape returns reserved copy; authoritative death consumes only reserved copy; disconnect is not death.
11. Tempest/Wildfire use environmental UI, never humanoid skin assumptions.
12. Reward stays Saving/PendingRecovery until durable profile application.
13. Individual escape is not inferred from team extraction readiness.
14. Critical Threat cues remain readable with audio muted, grayscale and reduced effects.

## 10. Screen acceptance and evidence

Every screen demonstrates initial/loading, normal, empty, pending, accepted/completed, rejected/error, stale/recovery, disabled/unavailable, back/close, focus/input, safe-area/responsive and cleanup states. Every mutation tests double-click, delay, stale revision, rejection, disconnect and retry/reconciliation.

Capture desktop 16:9, phone portrait/landscape, gamepad focus, and accessibility variant for each screen. Record screen ID, build commit, Studio place/MCP identity, device settings, screenshot path, test ID/result, relevant output, known issues and reviewer status.

A static mockup is not state integration. A Studio screenshot is not proof of live DataStore, TeleportService, cross-server or purchase correctness.

## 11. Completion gates

**Designed:** layout, states and dependencies defined.  
**Implemented:** source exists and is integrated in correct runtime.  
**Studio-Verified:** exercised in connected place with evidence.  
**Accepted:** independent review and owner criteria pass.

Workstream is incomplete until every screen ID has source owner and evidence; critical states pass; no introduced client/server errors; no duplicate listeners/ScreenGuis/input bindings/state authorities; all five map variants preserve gameplay readability; keyboard/mouse, gamepad and touch work; accessibility passes; commerce/trade/gift/death-loss UI matches authoritative contracts; and separate production gates remain respected.

**Current status:** design handoff only. No runtime readiness is implied.


## 12. Platform reliability research addendum — 27 December 2026

Read [[Research/2026-12-27 Ruined Season Roblox UI Client Reliability and Transaction Research]] before implementation. It is a required technical companion to this screen specification.

Additional binding requirements:
- Use Roblox Input Action System semantic actions and one central PreferredInput observer; do not create separate drifting per-device action logic.
- Use ScreenInsets/safe-area-aware interactive layouts, responsive containers, content wrapping and size/text constraints. Treat phone portrait and landscape as different layout targets where needed.
- Define gamepad focus entry, traversal, modal return focus and dynamic-list focus recovery with GuiService/GuiObject selection facilities.
- Keep ScreenGui trees stable; do not rebuild whole trees or all inventory cards every frame/snapshot. Lazy-load previews and profile actual baseline mobile devices.
- Preserve RequestId/OperationId, revision and EventId reconciliation from the API contract. Stale results must not overwrite newer snapshots.
- Developer Product prompt closure is not a grant. Only the single server receipt owner can grant after durable PurchaseId-idempotent processing.
- Paid-item trading eligibility is server-checked for both users; fail closed if either policy check fails.
- Trade countdown is displayed from server deadline. At zero, server revalidates and runs a durable idempotent transfer coordinator; UI says Completed only after both inventories reconcile.
- Death-loss presentation follows authoritative reservation resolution; disconnect or unresolved result is not death.

See the research report for current official API references, AI-assisted failure-mode register and R1–R10 implementation gates.


## 13. Studio automation and persistence QA addendum — 27 December 2026

Read [[Research/2026-12-27 Ruined Season Studio Automation Persistence and Adversarial QA Research]] alongside the UI reliability report before implementation.

New acceptance requirements:
- TestService suites cover view-model/state transitions and integration behavior in Studio playtests; do not present TestService as live-server monitoring.
- StudioTestService multi-client scenarios verify passive invitations, Later/pending state, same-offer mutual confirmation, server-deadline countdown, cancellation, disconnect and recovery.
- StudioDeviceSimulatorService and VirtualInput automate orientation, device profile and input regression; physical device tests remain mandatory.
- UI interaction openers must be backed by server-resolved targets and server-side distance/LOS/phase checks; client prompt events or physics are not proof.
- Unknown persistence outcomes display RecoveryPending, never false failure or success. UI refreshes only from durable reconciled snapshots.
- Keep profile mutations serialized; MemoryStore is ephemeral coordination only, never inventory/receipt/transfer authority.
- Add R11–R16 from the research report to the Codex acceptance checklist.


## Client protocol, rendering and observability addendum — 27 December 2026

Read [[Research/2026-12-27 Ruined Season Client Protocol Rendering Streaming and Observability Research]] with the UI reliability and Studio automation reports.

New requirements:
- Do not block input/render callbacks on yielding RemoteFunction calls. Preserve legacy LobbyRequest until a reviewed migration; future async requests require stable RequestId and payload fingerprint.
- Timeout/transport loss is OutcomeUnknown, not rejection or rollback.
- Routine snapshot/status updates must patch a stable UI hierarchy; do not rebuild full screen subtrees or lose focus, scroll position and text entry.
- Public lobby list and map catalog require independent server-authored CollectionRevision/CatalogVersion.
- Map/objective/hazard markers resolve through stable IDs and tolerate Workspace stream-out/in.
- Client replication audit must exclude hidden Threat state, server logic, secrets and private transaction/profile data.
- Add R17–R21 to the Codex acceptance checklist; production Observability is separate from Studio test evidence.


## Camera, animation, audio, loading and localization addendum — 27 December 2026

Read [[Research/2026-12-27 Ruined Season Camera Animation Audio Asset Loading and Localization Research]] with the prior client reliability reports.

New acceptance requirements:
- CameraController is the sole owner of custom camera mode/effects; reacquire CurrentCamera on respawn/replacement and restore a valid default subject/mode on all exits.
- Animation tracks are cached per Animator/AnimationId. Animator replication must follow Roblox's server-created Animator rules. Animation markers may trigger presentation, never gameplay authority.
- Audio cues are emitted from server-confirmed semantic EventId/CueId. Use modern Audio API for new work or document a deliberate legacy exception. No exact hidden Threat distance side channel.
- Every critical audio cue has an equivalent caption/HUD/visual cue; test mono, muted, reduced motion and low-effects variants.
- Preload only staged critical assets. Optional previews load on demand, with placeholders/failure fallback.
- Translator loading is asynchronous/failure-safe. All UI, captions, shop and transaction text must fit Largest PreferredTextSize and long translations.
- Add R22–R27 to the Codex acceptance gates.


## Authoritative event delivery and UI reconciliation — 27 December 2026

See [[../../API Contracts/Match Event and Presentation Delivery - API Contract]] and [[../../Research/2026-12-27 Ruined Season Gameplay-to-Presentation Event Contract Deep Research]].

MatchSnapshot is persistent screen state; MatchNotification is transient presentation only. Each notification is EventId-deduplicated and fenced by MatchId, MapVersion, PhaseRevision and DomainRevision. The UI reducer must be non-yielding and ordered. Cues wait for their required snapshot revision or are discarded if stale/expired. On reconnect, rehydrate from safe snapshots and outstanding OperationId status, never from old one-shot cue replay. Recipient projection is server-side and audience-specific.

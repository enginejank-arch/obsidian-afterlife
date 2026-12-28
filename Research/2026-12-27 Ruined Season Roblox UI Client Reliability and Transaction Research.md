# Ruined Season — Roblox UI, Client Reliability and Transaction Research Update

**Document ID:** RS-UI-RESEARCH-002  
**Research date:** 2026-12-27  
**Status:** Research and design recommendations; no runtime implementation or test claim.

## Executive findings

The principal risk in AI-authored Roblox UI is not drawing buttons. It is preserving one authoritative state machine across client presentation, server validation, profile persistence, platform receipts, reconnects and device input.

Mandatory additions:
1. Use Roblox's Input Action System for semantic cross-platform actions and react to PreferredInput changes.
2. Respect safe areas, topbar insets, explicit gamepad focus and text-size/reduced-motion preferences.
3. Avoid high-frequency UI tree churn and full ScreenGui reconstruction on every snapshot/frame.
4. Treat every client remote payload as untrusted; validate permissions, state, range/LOS, rate, revision, ownership and transaction eligibility on the server.
5. Treat Developer Product prompt closure as feedback only. Grant only through receipt processing and durable idempotent records.
6. Treat trade as a durable two-player transaction, not two independent inventory edits.
7. Drive the five-second countdown from a server-issued deadline; client timer is presentation only.
8. Check paid-item trading eligibility for both participants on the server; fail closed on policy errors or denial.
9. Render death-loss only from authoritative reservation outcomes; disconnect and uncertain result are not death.

## 1. Cross-reference and current source truth

Canonical vault references:
- [[Design/Client/Ruined Season Complete UI and HUD Production Specification]]
- [[Design/Client/Ruined Season Client Experience Authority and Screen-State Map]]
- [[Architecture/2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]]
- [[Architecture/2026-12-26 P1 Client Shared HUD and Accessibility Design Reconciliation]]
- [[Architecture/Ruined Season Client Experience Architecture and Accessibility Handoff]]
- [[Architecture/Ruined Season Shop and Monetization Architecture]]
- [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Experience Design]]
- [[API Contracts/Match Client and Remote Protocol - API Contract]]
- [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]]
- [[Production/Ruined Season Shop Catalog Expansion/Friend Trade and Gift UX State Machine]]

Rechecked source baseline: enginejank-arch/Afterlife, main.
- default.project.json maps src/server under ServerScriptService; it does not map a production src/client or src/shared tree.
- match.project.json maps src/server/Services and the MatchPlace server bootstrap; it does not map a production client/shared tree.
- src/server/Services/MonetizationCatalog.lua returns frozen empty DeveloperProducts and GamePasses maps. This is intentional; never populate it with guessed IDs.
- src/server/Services/MonetizationService.lua owns receipt processing. UI must not add a second ProcessReceipt callback or grant path.
- src/server/Services/PlayerDataService.lua contains versioned profiles, session lock, OwnedCosmetics, EquippedCosmetics, RewardTransactions and Receipts. This is not evidence that copy-stack schema-v3, escrow or a two-party transfer coordinator already exists.
- src/server/Services/WaitingRoomServer.lua uses strict client request validation and safe response reasons. New client code must preserve that boundary.
- src/server/Services/MultiplayerConfig.lua marks several readiness, timing, recovery and rate-limit values provisional. UI must display authoritative values only; do not copy provisional constants into client timers.
- README states the game is not a complete production-ready V1 and the full MatchPlace runtime is not integrated.

Implementation implication: client architecture and Rojo mappings are a planned dependency. Codex must inspect current branches, feature branches and connected Studio DataModel before adding files; main-branch snapshot alone is not permission to overwrite newer feature work.

## 2. Input architecture: one semantic action, multiple bindings

Roblox's current Input documentation recommends InputContext, InputAction and InputBinding for cross-platform actions. UserInputService.PreferredInput indicates the primary input type and can change when the player connects or uses a different device.

Required behavior:
- Define semantic actions such as OpenMenu, ClosePanel, Interact, Ping, OpenInventory, OpenEmoteWheel, Confirm, Cancel, NavigateNext, NavigatePrevious, TradeAccept and TradeCancel only where supported by gameplay/API contracts.
- Bind keyboard/mouse, gamepad and touch to the same semantic action. The view displays the binding appropriate to current PreferredInput.
- Subscribe once to PreferredInput changes in the central InputRouter; update glyphs and touch affordances without reconstructing the screen.
- Avoid ContextActionService as the default foundation for new systems when Input Action System is available. Inventory existing CAS bindings and migrate only through an approved compatibility plan.
- Avoid per-screen InputBegan listeners that duplicate semantic actions or remain connected after a panel closes.
- Do not assume touch is always preferred on a touch-capable device; a connected keyboard/mouse or gamepad may become primary.

### Gamepad focus
GuiService and GuiObject expose GuiNavigationEnabled, AutoSelectGuiEnabled, SelectedObject, Selectable, SelectionOrder and directional selection links.
- Every screen needs deterministic focus entry, logical traversal and escape/back destination.
- Modal opening moves focus into the modal; closing restores focus to the invoking control if it still exists and is selectable.
- Dynamic list refresh must not strand focus on a destroyed item. Move to a stable neighbor or panel heading.
- Empty/error/loading states need a focusable explanation and valid back path.
- No focus traps or hover-only discovery/actions.
- Verify on a gamepad/emulator and after hot-swapping input type.

## 3. Responsive layout, safe areas and rendering discipline

Roblox ScreenGui supports ScreenInsets and ClipToDeviceSafeArea; GuiService.TopbarInset provides unobstructed topbar area. Size modifiers include UIScale, UISizeConstraint, UITextSizeConstraint and UIAspectRatioConstraint.

Required layout:
- Prefer responsive parent containers, UIListLayout/UIGridLayout, content-driven text wrapping, constraints and deliberate anchors over fixed-offset desktop layouts.
- Use UISizeConstraint for minimum/maximum panel dimensions and UITextSizeConstraint to prevent unreadable or oversized text. Do not use TextScaled indiscriminately as a substitute for authored typography and wrapping.
- Use UIAspectRatioConstraint for preview frames/artwork that must preserve a known ratio; do not constrain whole panels when content must reflow.
- Set ScreenInsets intentionally. Interactive UI must respect Roblox core UI and device cutouts. Background-only layers may intentionally differ; never set all screens to ignore insets by default.
- Recalculate layout when viewport, orientation, topbar inset or safe-area geometry changes.
- Test distinct phone portrait, phone landscape, tablet, desktop and console layouts where content order genuinely differs; do not merely shrink desktop.
- Test dynamic text scale and long/localized strings for clipping, overflow, overlap and inaccessible actions.

Rendering/performance:
- Roblox documents ScreenGui/LayerCollector appearance caching and recomputation when descendants or properties change. Rewriting the full tree every frame defeats stable presentation.
- Keep ScreenGui hierarchy stable; update only changed view-model fields and visibility.
- Never poll or recreate full inventory/trade/shop lists every RenderStepped.
- Virtualize/page long lists; avoid instantiating every item card and preview model at once.
- Pool/reuse transient toast/row instances where useful; bound notification queues and clean all connections/tweens.
- Load preview assets lazily, use placeholders and cancel stale preview work on route change.
- Avoid continuous blur, full-screen transparency layers, idle pulse loops and expensive animated gradients on low-end mobile.
- Profile baseline devices using MicroProfiler/performance stats; set budgets after measuring the experience rather than inventing universal draw-call/memory thresholds.

## 4. Remote protocol and state reconciliation

Roblox security guidance says every client-supplied value must be validated on the server; clients can fabricate remote calls, arguments, local state and interaction triggers. RemoteEvents are asynchronous one-way communication; RemoteFunctions yield. UnreliableRemoteEvents trade ordering/reliability for performance and are inappropriate for durable transaction intent.

Rules:
- UI calls only the approved intent gateway and reads only approved client snapshots/events.
- Server validates player identity (derived from OnServerEvent), role, phase, map, range/LOS, permissions, resource cost, inventory availability, rate limit, request schema and revision.
- Client-supplied UserId, role, price, inventory count, offer total, ownership, success flag, damage, objective progress or policy eligibility is never trusted.
- Preserve RequestId / OperationId distinction from Match Client and Remote Protocol contract. RequestId correlates one client attempt; OperationId identifies the server mutation. Retry uncertain operations with same identity and payload fingerprint.
- Bind snapshots/notifications to protocol version, MatchId, MapVersion, PhaseRevision and domain revision. Ignore stale or mismatched updates.
- Deduplicate notifications by EventId. Late rejection/result must not overwrite newer committed snapshot.
- Accepted means service accepted request for processing, not committed mutation. Pending and Unavailable remain uncertain. Succeeded or AlreadyApplied require authoritative durable evidence.
- RemoteFunction is not a substitute for a complete async transaction state machine; do not leave UI indefinitely blocked on an invocation.
- UnreliableRemoteEvent is only for explicitly noncritical, lossy, high-frequency presentation data. Never use for purchase, trade, inventory, objective, escape or reward state.

## 5. Repeatable Developer Product purchases

Roblox Developer Products are repeat-purchasable. MarketplaceService.ProcessReceipt is the authoritative purchase receipt path; PromptProductPurchaseFinished only reports prompt closure and does not prove successful purchase.

Receipt facts:
- Receipt includes unique PurchaseId, PlayerId, ProductId, purchase place and currency information.
- Pending receipts can be called again; callbacks for one purchase may occur on two servers concurrently if a player changes servers before a callback returns.
- Multiple pending purchases can arrive in non-deterministic order.
- NotProcessedYet does not use a simple time-based retry schedule. A receipt can be called again when the player initiates another purchase or rejoins.
- A receipt may remain unresolved even after an acknowledgement attempt; durable grant and reconciliation must be observable.
- One server-side receipt owner handles all Developer Products. Never register a second ProcessReceipt owner from a UI controller or per-product script.

Ruined Season copy grant contract:
- Each distinct PurchaseId grants exactly one copy of the catalogued CosmeticId.
- A new PurchaseId for the same ProductId grants another copy; no AlreadyOwned purchase blocker.
- Replaying the same PurchaseId grants no additional copy.
- ProductId maps to a server-owned immutable grant definition and stable CosmeticId. Client never supplies the grant.
- Shop price comes from current platform product-price path; do not hardcode if managed/optimized pricing is enabled.
- UI lifecycle: PromptOpened → AwaitingReceipt → GrantPending/RecoveryPending → CopyGranted, or truthful cancellation/failure. Prompt closure alone cannot display Purchased.
- Show pending until durable inventory snapshot reflects copy. Reconcile next session without a false lost-purchase message.
- Purchase history, copy grant and idempotency must coordinate with profile lease/fencing. Memory-only duplicate guard is insufficient for cross-server receipt concurrency.
- Never mutate displayed copy count as the grant itself; wait for authoritative inventory revision.

## 6. Paid-item trade and gift eligibility

PolicyService.GetPolicyInfoForPlayerAsync returns IsPaidItemTradingAllowed. Roblox states this flag governs whether a user may trade virtual items purchased with in-experience currency or Robux. It applies to each player.

Required:
- Server fetches/caches policy under a documented refresh/expiry strategy for each participant.
- Before trade creation, before confirmation and immediately before commit, ensure both users remain eligible.
- If either policy call errors, is unavailable or denies access, fail closed: no paid-copy trade/gift.
- Client receives only a safe reason such as TradingUnavailable; never raw policy internals or inferred sensitive explanation.
- Eligibility loss during countdown aborts transaction; re-evaluate before commit.
- Preserve OD-070/OD-071 V1 constraints: same Waiting Room server, Roblox friends, both participants eligible, copy reservation, no Robux/currency settlement, no auction house or off-platform trade. Change only through canonical owner decision.

## 7. Trade as a durable two-party transaction

A two-player inventory exchange is not safely implemented as two independent UpdateAsync writes followed by a success toast. One write may succeed while the other fails or times out. The interface requires an explicit transfer coordinator.

Required server lifecycle:
1. Validate both participants, same-server/friend/policy constraints and trade phase.
2. Reserve offered quantities against source inventory using stable TransferId and inventory revisions. Reserved copies cannot be equipped, gifted or offered again.
3. Construct canonical offer fingerprint from both sides' item IDs and quantities; client cannot author fingerprint.
4. Each participant confirms exact OfferRevision/Fingerprint.
5. When both confirmations are recorded, server publishes Countdown state with a server deadline five seconds in the future.
6. UI renders countdown from authoritative deadline/server time; client timer is cosmetic and cannot trigger commit.
7. Any edit, cancellation, disconnect, policy loss, invalid inventory revision or eligibility failure invalidates confirmation and aborts countdown.
8. At deadline, coordinator revalidates both source reservations, target eligibility, inventory capacity/stack constraints and current revisions.
9. Commit through durable, idempotent transfer ledger/escrow coordinator. Transfer phases and recovery are queryable by TransferId.
10. Only after both inventory mutations are proven committed and reconciled may UI show Completed.
11. If outcome is uncertain, show TransferPending/RecoveryPending, retain reservation/escrow semantics and reconcile. Never release or duplicate copies based on timeout alone.

UI presentation:
- Passive invitation toast does not force recipient to open Exchange. Dismiss/Later leaves invitation pending in Exchange → Pending until expiry/revocation.
- Pending badge derives from authoritative pending-invite snapshot, not toast state.
- Both panels display exact offered/requested copy quantities and current offer revision.
- Confirmation label makes scope explicit: “Confirm this offer”.
- Confirmation is visually separate from completion.
- Countdown starts only when both participants confirm same revision; visibly resets if offer changes.
- Either participant can cancel before commit; cancellation is server-confirmed.
- No optimistic item removal/addition. Reserved/Offered/Transfer Pending badges follow server snapshots.
- Stable TransferId supports status query, support and duplicate-safe recovery.

## 8. Death-loss and copy reservation UI

Owner-directed policy:
- Available copies are stack quantities.
- Match start reserves one selected outfit or Threat presentation copy.
- Confirmed survivor survival/escape returns reservation.
- Authoritative death/elimination consumes only that reserved copy.
- Disconnect, timeout, unknown result or transfer failure is not death.
- Other duplicate copies remain.
- Emotes and profile banners are not death-consumed.
- Tempest/Wildfire are environmental presentation packages; consume only according to explicitly approved controller-death result contract.

UI states distinguish Available, Equipped, ReservedForMatch, OfferedInTrade, PendingTransfer, ConsumedOnDeath, ReturnedAfterSurvival and RecoveryPending. Never show a copy permanently lost while result unresolved. Same unit cannot be both offered and reserved.

## 9. Accessibility and adaptive UI acceptance

Roblox Accessibility Guidelines emphasize readable text and sufficient contrast; cross-platform docs recommend content-driven sizing, wrapping, scale constraints and avoiding color-only meaning. GuiService exposes ReducedMotionEnabled and PreferredTextSize alongside focus navigation.

Every screen checked for:
- PreferredInput switching during use.
- Touch controls with on-screen keyboard open and mobile orientation changes.
- Safe-area and topbar inset changes.
- Gamepad entry focus, directional traversal, modal entry/exit and list refresh.
- Preferred text size, UI scale, long localization strings and text wrapping.
- Reduced motion and audio-muted operation.
- Grayscale/color-vision simulation; semantic states retain text/icon/shape.
- High contrast against bright and dark world backgrounds.
- No action reachable only through hover, audio, color, vibration or fast animation.
- Accessibility labels where supported by actual Roblox controls.

## 10. AI-assisted implementation risk register

These are engineering failure modes to guard against in Codex-generated changes; they are not claims that every AI model always fails in these ways.

| Failure mode | Typical symptom | Mandatory mitigation |
|---|---|---|
| Invented API or stale docs | Non-existent methods/properties or obsolete input approach | Verify each API against current Creator Hub; record class/member and execution side |
| Parallel source ownership | Multiple controllers create remotes/bootstrap code | One owner for bootstrap, router, tokens, input, snapshots and intent gateway |
| Local UI state treated as truth | Purchase/trade/objective success shown on click | Snapshot/event-driven state; pending/commit/recovery |
| Event/listener leaks | Duplicate actions after respawn/reopen | Central subscription lifecycle and cleanup; reopen/rejoin stress tests |
| Snapshot race | Old response overwrites new inventory/offer | Protocol version, domain revision, MatchId, EventId deduplication |
| Non-atomic exchange | One user loses/gains copy while other does not | Transfer coordinator, escrow/reservations, idempotent ledger and recovery |
| Receipt replay duplication | Repeated receipt creates extra copies | PurchaseId idempotency with durable profile/session coordination |
| Device-specific UI | Touch works but controller focus or portrait fails | Semantic actions, PreferredInput, focus graph and per-device evidence |
| UI overdraw/tree churn | Frame drops on low-end phone | Stable hierarchy, lazy previews, bounded lists and profiling |
| Cosmetic copy race | Same unit equipped/offered or consumed twice | Server reservation token and atomic state transition |
| Hidden-information leak | UI shows state not permitted to role | Snapshot privacy classification and payload review |
| False confidence from mocks | Screenshots pass but multiplayer fails | Multi-client Studio tests, server output, source commit and evidence manifest |

## 11. New Codex implementation gates

R1 API verification: list each Roblox service/class/member, execution side and official Creator Hub reference. No guessed APIs.

R2 source reconciliation: inspect active game branch, Rojo mappings, Studio DataModel and current feature branches before client source creation. Record one source of truth.

R3 state protocol: map every UI action to approved intent, response and snapshot field; no screen-specific alternate status model.

R4 lifecycle: reopen/close/respawn/reconnect stress test; prove no duplicate ScreenGui, listeners, tweens, input bindings or stale tasks.

R5 commerce: test receipt replay, concurrent callback, server-hop, profile-lock contention, delayed grant and recovery with test products only.

R6 trade: two-client tests for passive invite, delayed acceptance, offer revision invalidation, mutual five-second server deadline, cancellation, policy denial, disconnect and uncertain commit recovery.

R7 death-loss: survive, escape, death, disconnect, unresolved result, reserved-copy transfer conflict and duplicate stack cases.

R8 device/accessibility: desktop, phone portrait/landscape, tablet, gamepad, preferred-input switching, safe areas, larger text, reduced motion, grayscale and audio-muted cues.

R9 performance: baseline mobile device, bounded UI instance counts, no per-frame full rebuild, measured frame pacing and memory.

R10 evidence: screen ID, build commit, Studio place/MCP identity, test case, device settings, screenshot, output excerpt, known issues and reviewer status.

## 12. Official Roblox Creator Hub references

Checked 2026-12-27:
- [Input overview and Input Action System](https://create.roblox.com/docs/input)
- [UserInputService — PreferredInput](https://create.roblox.com/docs/reference/engine/classes/UserInputService)
- [GuiService — focus navigation and ReducedMotionEnabled](https://create.roblox.com/docs/reference/engine/classes/GuiService)
- [GuiObject — Selectable and directional focus](https://create.roblox.com/docs/reference/engine/classes/GuiObject)
- [ScreenGui — ScreenInsets, safe area and appearance caching](https://create.roblox.com/docs/reference/engine/classes/ScreenGui)
- [Adaptive design guidelines](https://create.roblox.com/docs/production/publishing/adaptive-design)
- [Accessibility guidelines](https://create.roblox.com/docs/production/publishing/accessibility)
- [Size modifiers and constraints](https://create.roblox.com/docs/ui/size-modifiers)
- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote)
- [Developer Products](https://create.roblox.com/docs/production/monetization/developer-products)
- [MarketplaceService — ProcessReceipt](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService)
- [Player data and purchasing systems](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)
- [Data stores — UpdateAsync](https://create.roblox.com/docs/cloud-services/data-stores)
- [PolicyService — IsPaidItemTradingAllowed](https://create.roblox.com/docs/reference/engine/classes/PolicyService)
- [Paid random items policy — paid item trading](https://create.roblox.com/docs/production/monetization/paid-random-items)
- [Performance optimization](https://create.roblox.com/docs/performance-optimization)
- [Design for performance](https://create.roblox.com/docs/performance-optimization/design)

## 13. Status

- [x] Current Roblox platform documentation cross-referenced.
- [x] Main game repository and Rojo mapping boundary rechecked.
- [x] UI master specification and Codex prompt linked to this research.
- [x] Client authority and shop architecture cross-references updated.
- [ ] Client/shared source tree implemented.
- [ ] Connected Studio MCP implementation and verification.
- [ ] Two-client trade/receipt/death-loss runtime tests.
- [ ] Device/accessibility/performance evidence.
- [ ] Owner production acceptance.

No client source, UI assets, live commerce activation, live trade system, Studio runtime tests or publishing were performed by this research update.


## Camera, animation, audio and localization follow-on — 27 December 2026

See [[Research/2026-12-27 Ruined Season Camera Animation Audio Asset Loading and Localization Research]].

Client reliability now also requires a unified semantic presentation layer. Server-confirmed EventId/CueId drives audio, animation, captions, HUD and visual feedback; camera/animation remain presentation-only; audio privacy must match hidden-information rules; staged asset loading and asynchronous localization cannot block interaction or recovery.

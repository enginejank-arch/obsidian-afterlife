# Ruined Season — Friend Trade and Gift UX State Machine

**Document ID:** RS-MON-TRADE-UX-001  
**Date:** 2026-12-27  
**Status:** Owner-directed UX and transaction specification; implementation and Studio QA pending  
**Authority:** OD-070 and OD-071 in the [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]]  
**Related:** [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]], [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Experience Design]], [[Design/Client/Ruined Season UI Design System and Screen Concepts]], [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Codex Handoff Specification]], [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Roblox Monetization SKU Integration]]

## 1. Player promise

**Trade invitations never force a menu open.** A recipient can ignore, dismiss or defer an invitation without losing the request. They choose whether to enter the Exchange. A trade is never accepted because a client timer finished; both players must agree to the exact same offer, the server runs a five-second confirmation countdown, and the server commits only after a final validation pass.

V1 transfer scope:
- Online Roblox friends in the same Ruined Season Waiting Room server.
- Gift: one-way transfer of available copies.
- Trade: item-for-item exchange of available copies.
- No Robux, in-experience currency, services, auctions, off-platform settlement or random outcomes.
- No trade UI or transfers during an active MatchPlace session or while either party's items are reserved for a match.
- Both players must pass Roblox's paid-item-trading policy check. If Managed Pricing is enabled, use Roblox's price-level safeguards.

## 2. Invitation experience — no forced UI

### 2.1 How an invitation arrives

1. Sender opens the player context card or Exchange friend list, selects an online friend and chooses **Invite to Trade** or **Send Gift**.
2. Server validates inviter/recipient identity, same server, friendship, Waiting Room status, policy eligibility, rate limits and invitation limits.
3. The server creates a durable or recoverable pending invite record with an immutable InviteId, sender/recipient IDs, request type, created time and server expiry deadline.
4. Recipient receives a compact toast notification. It must not open the Exchange menu, steal focus, blur gameplay, change camera, block movement or cover essential HUD information.
5. Toast contains sender name, **Trade request** or **Gift offer**, and **Accept**, **Decline**, **Later** controls. The toast may time out visually; that visual timeout is not the server invitation expiry.
6. Later/dismiss only hides the toast. The invite remains in **Exchange → Pending** until accepted, declined, invalidated or server-expired.
7. Recipient may open Exchange from persistent lobby navigation whenever convenient and accept/decline from the Pending list.
8. Accept is a deliberate input from the toast or Pending list. Only after this action does a focused session panel open for the two participants. Accepting an invite starts negotiation; it does not transfer any item.
9. Decline records a terminal InviteDeclined outcome and removes it from pending lists. Do not repeatedly re-notify the sender or recipient.
10. Expiry uses one server-owned configurable duration. Default recommendation: 60 seconds. On expiry, notify the sender with a concise result and remove it from the active inbox.

### 2.2 Anti-spam behavior

- One active outgoing invite per sender by default; no repeated invites to the same recipient while one is pending.
- Per-sender and per-recipient rate limits.
- Bounded pending-invite count, server-owned expiry and cleanup.
- Never trust client clocks, local UI timers or client-generated invite IDs.
- Ignore duplicate accept/decline inputs idempotently; one invite cannot open multiple trade sessions.
- A dismissed toast does not change invite state.
- The Exchange menu remains optional and discoverable from the Junction's persistent navigation.

## 3. Negotiation and offer UX

The focused trade screen is a single session shared by both participants, not two disconnected local copies.

### Layout

- Header: both player display names/avatars and a clear **Trade** or **Gift** label.
- Left/upper region: **You give**.
- Right/lower region: **You receive**.
- Each row shows item display name, category/role compatibility, quantity and thumbnail where approved.
- Survivor outfit and Threat presentation rows carry a concise **Equipped copy can be lost on death** disclosure.
- Emotes and profile banners show **Persists through death**.
- Show only items that are currently Available and transferable. Equipped/match-reserved/escrowed/consumed/retired items are not selectable.
- Available copies are fungible stack quantities by CosmeticId. The server validates quantity against AvailableCounts and reserves that quantity in the trade session; it does not store one permanent CopyId for every un-equipped copy.
- Gift mode has one outgoing side and a one-way recipient summary. No fake reciprocal offer.
- The offer is mirrored live with an explicit revision label/status so each participant sees the same exact proposal.

### Offer editing rules

- Add/remove by stable CosmeticId and bounded quantity; client never submits trusted CopyIds or inventory ownership.
- Server checks quantity is a positive bounded integer and validates every value, rejecting NaN/infinity and malformed tables.
- Server resolves selected quantities to concrete available copies and reserves them for the trade session.
- Any change increments OfferRevision, computes a new canonical OfferFingerprint, clears both Ready states and resets/cancels any countdown.
- The UI must visibly mark **Offer changed — review again** for both participants.
- No hidden fees, automatic add-ons, auto-selected items, hidden quantities or last-second changes.

## 4. Mutual agreement and five-second countdown

A trade cannot enter countdown until both parties have confirmed the same offer revision and fingerprint.

### State sequence

`InvitePending → Negotiating → BothReady → Countdown → Completing → Completed`

Terminal or recovery states:
`InviteDeclined`, `InviteExpired`, `Cancelled`, `Rejected`, `RecoveryPending`, `Conflict`.

### Exact sequence

1. Either player may edit only their own outgoing offer.
2. Server publishes a fresh full offer snapshot with `OfferRevision` and a canonical fingerprint after every accepted edit.
3. Each player presses **Confirm Offer**. The server records their agreement against the current revision/fingerprint, not a Boolean detached from the offer version.
4. If only one is ready, show **Waiting for [other player]**; no countdown starts.
5. When both confirmations match the same current revision/fingerprint and preflight validation passes, the server locks the offer and enters Countdown.
6. Server chooses a deadline exactly five seconds from its authoritative clock and replicates the deadline, TransferId, OfferRevision and sanitized offer summary.
7. Both clients render a synchronized 5 → 4 → 3 → 2 → 1 countdown using the server deadline. A client cannot accelerate it or declare completion.
8. A clear **Cancel Trade** action remains available during countdown. Either participant can cancel; the server cancels the countdown and releases all pre-commit reservations exactly once.
9. Any offer change invalidates both confirmations. Any player disconnect, profile lease loss, policy ineligibility, friendship invalidation, price-level failure, copy invalidation or session-state conflict cancels the countdown or aborts the session.
10. At deadline, the server performs final validation again and transitions to Completing only if every requirement still passes.
11. Timer expiry alone does not equal trade success. Clients show **Completing trade…** until the durable coordinator reports Completed.
12. If the commit outcome is uncertain, show RecoveryPending and reconcile the same TransferId; never create a second transfer to retry the UI action.

## 5. Server-owned state and API contract

All client requests use exact bounded schemas. No client supplies ProductId, prices, grant payload, policy result, friendship result, inventory ownership, internal CopyId/ReservationId or final state.

Suggested operations (names are conceptual; reconcile to existing remote conventions before implementation):

| Request | Client input | Server action |
|---|---|---|
| GetPendingInvites | none | Return sanitized invites for requesting user |
| SendInvite | RecipientUserId, RequestType | Validate and create one pending InviteId |
| RespondToInvite | InviteId, Decision | Accept/decline exact pending invite idempotently |
| OpenTradeSession | InviteId | Open the already accepted session only |
| UpdateOffer | SessionId, OfferRevision, CosmeticId, QuantityDelta | Validate edit and publish incremented revision |
| ConfirmOffer | SessionId, OfferRevision, OfferFingerprint | Record agreement to exact offer |
| CancelTrade | SessionId, ReasonCode | Cancel pre-commit state and safely release reservations |
| GetTradeSnapshot | SessionId | Return safe current session snapshot and revision |

Server-to-client snapshots must include only information the recipient is allowed to see: session state, own/other offers, quantity, display metadata, offer revision, ready indicators, countdown deadline, stable user-facing status and recovery state. Never include raw receipt IDs, DataStore profile data, session lease tokens, CopyIds, Transfer fingerprints, private logs or hidden inventories.

Server state must bind:
- InviteId, SessionId and TransferId;
- SenderUserId and RecipientUserId;
- immutable request type;
- OfferRevision and OfferFingerprint;
- per-player confirmed revision/fingerprint;
- exact CosmeticId/quantity lines reserved in transfer escrow, plus profile operation IDs;
- policy and price-level validation evidence/status;
- state and terminal reason;
- created/expiry/countdown/commit timestamps;
- catalog/grant versions and idempotency keys.

## 6. Preflight and final validation

The server validates on invite, invite acceptance, every offer mutation, each confirm, countdown start and countdown completion where relevant:

- Both Player instances still connected to the same Waiting Room server.
- They remain Roblox friends.
- Both policy responses are successfully retrieved and `IsPaidItemTradingAllowed == true`.
- If Managed Pricing is active, fresh price levels are returned for both users. Gifting: sender level >= recipient level. Trading: equal levels. Missing/error response fails closed.
- Both profiles are loaded and held under valid current session lease tokens.
- Neither user is in a MatchPlace, queue-locked state or incompatible trade session.
- Requested quantities are valid finite bounded integers.
- Exact server-side AvailableCounts cover each offered CosmeticId/quantity and are reserved by this session.
- No copy is duplicated, offered twice, simultaneously equipped/reserved, consumed, escrowed or committed in another TransferId.
- The offer fingerprint, current revision and both Ready confirmations match.
- Rate limits and invitation/session limits pass.
- Any applicable product/asset restrictions remain valid.

Do not use the visual proximity of players as authorization. The V1 rule is same server and friendship; no world-distance requirement unless an additional owner-approved interaction is later added.

## 7. Durable transfer protocol

The transfer coordinator is the sole owner of TransferId state. PlayerDataService remains the sole profile mutation owner. Available copies are quantity stacks; transfer escrow reserves exact CosmeticId/quantity lines, not an unbounded list of purchased CopyIds.

### Pre-commit
1. Persist a TransferRecord in Preparing with both users, immutable offer fingerprint, OfferRevision and exact outgoing CosmeticId/quantity lines.
2. Reserve the outgoing quantities from each owner's AvailableCounts into TransferEscrow using idempotent per-profile operations.
3. If any reservation definitively fails before commit decision, cancel and release every confirmed escrow quantity exactly once.
4. If a write is uncertain, query the same operation ID/TransferId; do not retry with a new identity.

### Commit decision
5. Only after both sides' outgoing quantities are durably escrowed, advance the TransferRecord to CommitDecided using an atomic UpdateAsync transition.
6. CommitDecided is the one-way decision boundary. A crash after it must recover forward; do not return escrow to the original owner because a recipient delivery is delayed.

### Delivery and completion
7. Deliver outgoing quantities to recipient AvailableCounts using idempotent destination credits keyed by TransferId + recipient + offer-line/CosmeticId.
8. Mark each destination credit confirmed in the TransferRecord.
9. Remove/close source escrow only after destination quantity is durably confirmed.
10. Mark TransferRecord Completed only after every offer line has exactly one destination credit and no active source escrow.
11. Duplicate callbacks return the prior state. A timeout after CommitDecided triggers recovery of the same transfer, not rollback to both owners.

The implementation must model cross-profile transfers as a recoverable saga; Roblox DataStore does not provide an atomic transaction spanning arbitrary keys. Never claim atomic two-profile behavior where only sequential writes exist. Available unit tokens may be used for the small bounded set of equipped/reserved operations, but ordinary stack transfers use quantity deltas and idempotent TransferIds.


## 8. Clean UI system and visual states

Use the single Ruined Season UI design system: midnight blue/deep charcoal surfaces, storm/ash grey secondary surfaces, muted teal for quiet information and restrained amber/red for warning/failure. Use semantic icons + text; never color alone. Do not add neon gradients, gambling-style effects, loud confetti, full-screen flashes or competing HUD treatments.

### Surfaces
- Passive Invite Toast: compact, edge-positioned, non-modal, non-blocking.
- Persistent Exchange entry: visible badge count when pending invites exist; badge count is sourced from server snapshot.
- Exchange Pending tab: invite cards with sender, request type and expiry indicator.
- Trade Session panel: focused two-party offer view with a clear close/cancel control.
- Countdown layer: clear 5-second countdown and explicit Cancel action; no modal that traps focus.
- Completion notice: quiet confirmed state only after durable Completed.
- Recovery notice: pending/unknown state that never looks like success or failure until resolved.

### Cross-device behavior
- Touch: large separated Accept/Decline/Later controls; no hover-only content; vertically stacked offer cards on narrow screens; persistent bottom action bar above device safe area.
- Gamepad: deterministic focus order, visible focus ring, no mouse-hover-only affordances, predictable tab/offer navigation and a clear cancel/back path.
- Keyboard/mouse: hover can supplement but never replace visible labels or focus states.
- All devices: safe-area awareness, text scaling, localization-ready labels, reduced motion and stable layout after dynamic input switching.
- UI never overlays the critical match HUD. Trade is a lobby-only V1 interaction; no forced popups during a match.

### Motion
- Short purposeful slide/fade for toasts and state changes.
- Countdown uses a stable number/progress ring; no camera movement, shake, strobe or celebratory animation before durable completion.
- Reduced-motion mode preserves identical information with static state changes.

## 9. Telemetry and support

Server-authoritative bounded events:
- TradeInviteSent / Accepted / Declined / Deferred / Expired.
- TradeOfferUpdated / OfferConfirmed / CountdownStarted / CountdownCancelled.
- TradeCommitStarted / Completed / RecoveryPending / Recovered / Conflict.
- GiftInviteSent / Accepted / Declined / Completed.
- PaidItemTradingPolicyDenied / PriceLevelTransferDenied.
- CopyEscrowed / CopyDelivered / CopyReturned.

Store internal IDs safely for support. Public analytics must not contain receipt payload, private profile state, raw CopyIds, session leases or other users' inventory.

## 10. Required tests and playtest scenarios

### State-machine tests
- invite sent, toast delivered, toast dismissed, later accepted from Pending inbox;
- accept from toast and accept from Pending produce one session only;
- double accept/decline, expired invite, spam invite and duplicate session attempts;
- one party ready while other is not: no countdown;
- both ready to same fingerprint: five-second countdown starts;
- one offer edited: both confirmations clear and countdown cancels;
- player A/B cancels at every countdown second;
- disconnect before, during and after countdown;
- policy false/throws/missing for either party;
- friendship removed before countdown or commit;
- Managed Pricing price-level unequal/equal/error/missing cases;
- copy sold/equipped/reserved/consumed after UI snapshot but before commit;
- profile lease lost / profile unavailable / datastore throttled / ambiguous write;
- crash in each Preparing, Escrowed, CommitDecided, Delivered and Completed boundary;
- duplicate delivery, same TransferId replay and conflicting fingerprint;
- gift one-way path and trade two-way path;
- death-loss reservation cannot be offered; trade-received Survivor/Threat copy obeys death-loss; emotes/banners survive death.

### MCP visual/device QA
- capture invite toast, pending inbox, trade panel, both-offer view, single-ready state, five-second countdown, cancel, completing, completed and recovery state;
- verify both clients see the same OfferRevision and countdown deadline;
- test touch, mouse/keyboard and gamepad focus;
- test narrow phone, large phone/tablet, desktop, different aspect ratios and safe-area insets;
- verify no overlay blocks core HUD, mobile camera controls, party navigation or matchmaking;
- inspect server and client console logs for warnings, remote errors, stale UI snapshots and layout errors;
- capture screenshots after each iteration and use short video only where motion synchronization cannot be judged from screenshots.

## 11. Acceptance criteria

- [ ] Invitation arrival does not open any menu or steal focus.
- [ ] Later/dismiss leaves the invitation pending in Exchange → Pending.
- [ ] A recipient can accept from the toast or manually from Pending.
- [ ] Accepting opens one focused session and transfers nothing.
- [ ] Both players must confirm the exact same current offer revision/fingerprint.
- [ ] Server starts an exact five-second countdown only after both confirmations.
- [ ] Either player can cancel; any offer edit/eligibility failure resets or aborts.
- [ ] The server, not the client timer, commits at expiry after revalidation.
- [ ] A timer ending does not display success until TransferRecord is durably Completed.
- [ ] Trade recovery can resume after server crash without loss or duplication.
- [ ] All UI works across touch, gamepad and keyboard/mouse, with no forced invite menu.
- [ ] No trade or gift UI interrupts an active match.
- [ ] All tests, Studio screenshots, console output and two-client playtest evidence are recorded.

## 12. Source status

This document is the Codex implementation contract. It does not claim that the trade coordinator, inbox, toast, five-second countdown, policy checks, copy inventory or Roblox Studio integration has been implemented or tested. Keep commerce disabled until the release gates are proven.

## Implementation blueprint cross-reference

The executable engineering contract for this design is [[Production/Ruined Season Shop Catalog Expansion/Implementation Blueprint - Copy Economy Trading and UI]]. It defines Luau module ownership, server remote contracts, persistence semantics, cross-profile transfer recovery, match reservation/death-loss operations, client screen states, accessibility requirements and mandatory Studio/test acceptance gates. This document remains the product/design authority; the implementation blueprint supplies the coding contract.

## Current Roblox policy and pricing API clarification — 27 December 2026

- The server calls PolicyService:GetPolicyInfoForPlayerAsync for both participants. A client cannot query policy for a non-local Player; never accept a client-reported IsPaidItemTradingAllowed value. Fail closed on exception, missing field or false for either party.
- For Developer Product Managed Pricing, GetUsersPriceLevelsAsync returns PriceLevel values from 1–1000 (1000 = full global price; 500 = 50%). Obtain the levels at join for the session and re-fetch at final transfer confirmation; Roblox warns that levels can change and should not be cached across sessions.
- Preserve the approved transfer rule: gift sender price level >= recipient; item-for-item trade requires equal levels. Missing/invalid results block transfer.
- Trade invitation, Accept/Decline/Later and fixed status toasts are action UI, not chat. Do not add a fast free-text trade message/DM feature using ordinary remotes. Any genuine player-to-player conversation must use TextChatService and its privacy, filtering and abuse-reporting behavior.
- See [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] for platform details and test cases.


## Currency separation — OD-072

The Exchange transfers cosmetic CopyIds only. Salvage is a non-premium earned wallet and is never included in a trade offer, gift, escrow, transfer settlement or side payment. The UI must not expose a currency amount field or allow players to send Salvage to one another. Robux is never part of a trade offer.

A cosmetic acquired with Salvage is otherwise the same transferable cosmetic copy as one acquired with a Developer Product receipt, subject to the same PolicyService, Managed Pricing, same-server friendship, copy reservation and durable TransferId rules. Record the acquisition route for audit/analytics, but do not use it to give a different trade entitlement.

Prestige/career rewards are account-bound unlocks, not CopyIds. They never appear in Exchange inventory, are not giftable/tradeable and cannot be consumed by the death-loss system.

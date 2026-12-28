# Ruined Season — Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy

**Document ID:** RS-MON-COPIES-001  
**Date:** 2026-12-27  
**Status:** Owner-directed V1 commerce policy; implementation and release gates remain open  
**Authority:** OD-070 in the [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]]  
**Related:** [[Architecture/Ruined Season Shop and Monetization Architecture]], [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Experience Design]], [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Codex Handoff Specification]], [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]], [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Roblox Monetization SKU Integration]]

## 1. Owner-directed commercial model

Ruined Season's paid cosmetic catalog uses **repeatable Developer Products that grant transferable item copies**. These products are not permanent ownership entitlements.

- Every successfully processed unique Developer Product receipt increments the Available quantity for the mapped CosmeticId by exactly **one unit**.
- A player may buy the same Developer Product repeatedly without an AlreadyOwned restriction or per-player ownership cap.
- Purchases add to the player's inventory count. They do not overwrite an existing copy and do not directly equip an item.
- Available copies are fungible units stacked by CosmeticId. A concrete CopyId/ReservationId is materialized only when one unit is equipped/match-reserved or moved into a stateful operation. Transfers move stack quantities under TransferId; they do not require a permanent CopyId record for every Available unit.
- The actual Creator Hub product type must be verified for every supplied ID. The owner intends all 114 supplied IDs to be Developer Products. Any Pass, unknown listing, wrong-experience ID or listing mismatch is a hard reconciliation stop for that row.
- The source placeholder price of 1 Robux is not a live approved price. Recommended default prices are recorded in the linked SKU crosswalk. No live Creator Hub price changes are authorized by this policy.

Roblox defines Developer Products as items or abilities that can be purchased more than once. Every grant remains subject to durable, idempotent server-side receipt processing. See the official [Developer Products documentation](https://create.roblox.com/docs/production/monetization/developer-products) and [player data and purchasing guidance](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing).

## 2. Item-copy lifecycle and scalable inventory representation

Treat cosmetic copies as **fungible inventory units grouped by CosmeticId while Available**. Do not store an ever-growing array/object containing one permanent record per un-equipped copy inside a single player profile.

Lifecycle for a unit:
- Available stack quantity +1 after a unique purchase receipt;
- Available → Equipped/MatchReserved when one unit is selected for use;
- Equipped/MatchReserved → Available on survive/escape/unequip;
- Equipped/MatchReserved → Consumed on authoritative death;
- Available quantity → TransferEscrow → destination Available quantity for gifts/trades.

A unit can occupy only one lifecycle state at a time. A consumed unit is terminal. An escrowed quantity cannot be equipped, spent, gifted again or included in another trade.

### Inventory representation

Persistent profile should use bounded, compact records:
- `AvailableCounts[CosmeticId] = non-negative integer` for fungible Available copies;
- bounded equipped/reserved slots, each carrying a current CopyId/ReservationId, CosmeticId, lifecycle state and MatchId/operation reference;
- bounded in-flight transfer references/operation state; durable TransferRecord remains owned by the transfer coordinator;
- receipt/grant idempotency references and profile schema/catalog version.

A stable CopyId or unit token is materialized when a fungible stack unit is moved into an individually stateful operation such as equip/match reservation or transfer escrow. The identifier must be deterministic/recoverable from the operation identity or durably recorded before any retry. Returning a unit converts that state back into AvailableCounts and closes its reservation token. Transferring stack quantity uses a TransferId + immutable offer fingerprint + CosmeticId + quantity as the durable operation identity; delivery to the recipient increments their stack exactly once. Never let a UI-generated token become ownership authority.

The UI displays Available quantity by CosmeticId and separate Equipped/MatchReserved/TransferPending quantities/states. Copy IDs, PurchaseIds and raw operation identities remain server-private. Clients submit CosmeticId and bounded quantity intent only; the server resolves the actual available count and reservation/escrow transaction.

### Storage growth and capacity constraints

- The user-facing product policy has no arbitrary per-player purchase count cap or AlreadyOwned restriction. This does **not** mean Roblox storage has infinite physical capacity.
- Roblox documents a 4 MiB maximum data value per DataStore key, plus per-key read/write throughput limits. The current PlayerDataService profile must not accumulate an unbounded per-copy list, raw purchase log or unbounded operation history. See [Roblox DataStore best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices) and [DataStore error codes and limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits).
- Use compact aggregate stack counts for Available copies. Keep receipt idempotency and long-lived recovery data in bounded deterministic receipt-ledger partitions/shards if/when a profile key approaches its validated growth/throughput budget. Keep data that must change atomically together in the same key where possible.
- If a receipt marker and inventory increment cannot be made atomic in one bounded record, design an explicit durable intent/apply/confirm saga with stable PurchaseId, idempotent inventory credit and startup recovery before implementation. Never split writes and assume they are atomic across keys.
- Define warning thresholds, shard/key rollover, migration, monitoring and recovery before production. Do not pick arbitrary caps or shard sizes without measurement and tests.
- If a storage/capacity fault prevents safe durable credit, leave the receipt unacknowledged and retry/recover the same PurchaseId. Never return PurchaseGranted while the copy quantity is missing.

## 3. Death-loss rules

### 3.1 Survivor outfits

- At match admission, reserve at most one selected Survivor outfit copy for that player's match.
- If the Survivor is authoritatively declared dead/eliminated, consume exactly that reserved copy once.
- If the Survivor escapes, survives to a non-death match conclusion, or the match concludes without an authoritative death event, return the reserved copy to Available inventory.
- All other un-equipped copies remain in inventory.
- If the player has no available copy, use the always-available default Survivor appearance. Never require a purchase to play Survivor or complete core gameplay.

### 3.2 Threat presentations

- At match admission, reserve at most one selected Threat presentation copy for the player's assigned Threat identity.
- For Warden, Bellman and Breaker, consume exactly the reserved copy only when the authoritative game state declares that Threat Controller/player dead or eliminated.
- For Tempest and Wildfire, the copy is an environmental presentation package, not a humanoid skin. Associate it with the assigned human Threat Controller and consume it only when an explicit authoritative controller-death/elimination event exists in the match result contract.
- Do not infer death merely from Survivors escaping, a match ending, a controller disconnecting, a teleport failure or a server shutdown. If the game has no defined death/elimination event for that Threat role, return the reserved copy pending a later owner-approved rule rather than destroying it on an invented condition.
- Un-equipped duplicates remain in inventory. The always-available default Threat presentation remains usable without purchase.

### 3.3 Emotes and profile banners

- Emote and profile banner copies are not lost on death.
- Their inventory copies can be stacked, transferred or gifted under the same paid-item transfer rules.
- Death does not delete a player's emote or profile banner stock.

### 3.4 Match reservation and recovery

- A reserved Survivor/Threat copy is unavailable for trade, gift, re-equip or another match until the original MatchId is finalized.
- A definitive death event consumes one reserved copy through an idempotent operation keyed by MatchId + UserId + CopyId + authoritative DeathEventId.
- A survival/escape conclusion releases the reservation back to inventory.
- Disconnects and uncertain match outcomes preserve the reservation until match-result recovery resolves it. A disconnect is not automatically a death.
- Match server retries, duplicate death signals, repeated finalization, or server recovery must never consume more than one copy or duplicate-return a copy.
- If a death event and a terminal match result are committed separately, use a recoverable match-result/death outbox so the item transition can be replayed after a server failure.

Every purchase, transfer, reservation, return and death consumption must have a stable operation identity and idempotent result.

## 4. Friends, gifting and trading

Paid cosmetic copies may be transferred to Roblox friends in the experience, subject to Roblox policy eligibility and the following V1 limits:

- Both sender and recipient must be online in the same server for V1 transfers.
- Both users must be Roblox friends at the time the gift/trade is confirmed. Verify friendship server-side; never trust a client-supplied friend claim.
- Both users must have a successfully retrieved PolicyService result with `IsPaidItemTradingAllowed == true`. Check both participants for every new gift/trade confirmation. If either result is false, missing or unavailable because the API failed, reject the transfer without changing either inventory.
- Only copies in Available inventory can be transferred. Equipped, match-reserved, escrowed, consumed, retired/recovery-only, or otherwise restricted copies cannot be transferred.
- A gift is a one-way transfer of one or more available copies. The giver purchases the copy into their own inventory first, then sends that copy to the friend. The recipient does not receive Robux and no platform purchase is made on the recipient's behalf.
- A trade exchanges explicitly selected copies between the two friends. V1 trading is item-for-item only: no Robux, currency, services, wagers, random outcomes, auction house, public listings or external settlement.
- Both participants see the exact item names, copy quantities and final offer. Any offer change invalidates both prior confirmations. Both must confirm the same immutable offer version before the server begins commit.
- The transfer UI must state that a transferred Survivor outfit or Threat presentation remains subject to death-loss when equipped by its new owner.
- Rate-limit new offers, confirmations and cancellations; maintain a support/audit trail; provide clear refusal reasons and safe cancellation before commit.
- Third-party sales, real-money trades, off-platform deals and cash-convertible rewards are prohibited. Roblox Community Standards apply.

### 4.1 Non-forcing invitation and pending-inbox UX

- Sending a trade/gift request never opens a menu on the recipient's client and never steals focus, changes camera, blocks controls or interrupts gameplay.
- The recipient receives a compact, non-blocking notification/toast: sender display name, request type (trade or gift), short expiry indicator, and **Accept**, **Decline** and **Later** actions.
- **Later** or dismissing the toast does not decline the request. The invitation remains pending and is discoverable in the optional Junction **Exchange → Pending** inbox until it expires or is otherwise invalidated.
- The recipient may also open Exchange manually at any time in the Waiting Room and accept or decline from the Pending list. The menu is never forced open because an invitation arrived.
- Accepting from either the toast or Pending inbox is an explicit user action. Only after acceptance does the focused trade/gift session surface open for both participants. No item is transferred by accepting an invitation.
- Proposed default invitation expiry is 60 seconds, stored as a server deadline and configurable from one source of truth. Expiry removes the pending item from the active inbox and records a terminal result; it never affects inventory.
- Limit duplicate invitations and apply server-side per-sender/per-recipient rate limits. Repeated requests must not flood notifications. A dismissed or ignored invitation must not be silently reissued.
- If a player is already in a trade session, queued for a match, or in a MatchPlace, new invitations are rejected or retained only as a clearly marked pending request according to the Waiting Room-only V1 boundary; do not pop open a modal during active play.

### 4.2 Mutual offer agreement and five-second commit countdown

1. The trade session opens only after the recipient explicitly accepts the invitation.
2. Both players add/remove Available stack quantities to their own offer. The server validates and reserves the exact CosmeticId/quantity lines; clients never choose or assert trusted CopyIds.
3. Every offer edit increments a server-owned OfferRevision and changes the canonical OfferFingerprint. It clears both players' prior Ready/Agree state.
4. Each participant presses Confirm Offer to agree to the exact same OfferRevision and OfferFingerprint. One player's confirmation is not enough.
5. Only when both current confirmations match the current immutable offer revision/fingerprint and all validation is green does the server enter Countdown.
6. The server owns a fixed five-second countdown and sends a server-time deadline plus the offer revision/fingerprint. Both clients render the same countdown from that deadline; clients do not decide when the trade is accepted.
7. During the countdown either participant may press Cancel Trade. Any offer edit, decline, disconnect, player departure, friendship change, policy denial/error, price-level mismatch/error, profile lease loss, insufficient Available quantity, inventory revision conflict or other eligibility failure cancels the countdown and returns the session to a non-committed state or aborts it.
8. At zero, the server performs final validation against both current profiles, policy responses, price levels when applicable, exact offer revision/fingerprint, exact reserved quantities and session membership. It then begins the durable transfer transaction.
9. The five-second timer reaching zero is not itself proof of success. Clients show Completing trade… while the durable transfer coordinator resolves the commit. Show Trade complete only after the server reports the durable Completed state.
10. If a durable commit may have happened but its result is unknown, show Trade pending recovery and reconcile the same TransferId. Never restart with a new TransferId or return escrowed quantities based only on a timeout.

The offer must be fully visible to both players throughout review and countdown: exact item name, category and quantity on each side, clear give/receive labels, and the death-loss disclosure for Survivor outfits and Threat presentations. No hidden add-on, random selection, last-frame offer mutation or changing price/contents is permitted.

**Canonical UX states:** InvitePending, InviteAccepted, InviteDeclined, InviteExpired, Negotiating, OfferUpdated, ReadyByOne, BothReady, Countdown, Completing, Completed, Cancelled, Rejected, Expired and RecoveryPending. The server owns every state transition; clients render server snapshots and submit bounded intent only.

Roblox's PolicyService reference defines `IsPaidItemTradingAllowed`: when true, a player may trade virtual items purchased with in-experience currency or Robux. Its paid-item trading policy says users for whom the flag is not true must not access paid-item trading. [PolicyService](https://create.roblox.com/docs/reference/engine/classes/PolicyService) · [Paid random items and per-user policy](https://create.roblox.com/docs/production/monetization/paid-random-items).

## 5. Regional/Managed Pricing transfer safeguards

If Managed Pricing or regional Developer Product pricing is enabled for any transferable product:

- Use `MarketplaceService:GetUsersPriceLevelsAsync({senderUserId, recipientUserId})` at player join for session context and re-fetch fresh values at final transfer confirmation. Roblox price levels can change; do not cache beyond the current session or rely on an earlier offer-stage value.
- PriceLevel is an integer from 1 to 1000. 1000 represents the full global price; 500 represents 50% of the full global price.
- For gifts, allow only when sender price level is greater than or equal to recipient price level.
- For trades, allow only when both price levels are equal.
- If the call fails, a participant is missing, or either price level is absent/invalid, fail closed and do not transfer.
- Use MarketplaceService:GetProductInfoAsync() or GetDeveloperProductsAsync() for runtime display of player-specific Developer Product prices; proposed defaults in the Vault are never the runtime price.

Roblox's official regional pricing guidance explicitly recommends the API to regulate Developer Product transfers and gives these gift/trade comparison examples. The price level ranges from 1 to 1000, and Roblox warns against caching values across sessions. [Regional pricing and transfer protection](https://create.roblox.com/docs/production/monetization/regional-pricing).

If Managed Pricing is not enabled, the experience must still enforce the PolicyService paid-item-trading eligibility gate. Do not enable Managed Pricing automatically as part of this implementation.

## 6. Durable transfer transaction design

A two-profile direct write is not an atomic trade. Do not implement trading as “remove quantity from A, then add to B” without a durable coordinator and recovery protocol.

Codex must design a transaction state machine with:
1. Stable unique TransferId and immutable offer fingerprint/version.
2. Validate both current profile leases, both players, friendship, paid-trading policy, price levels (when applicable), inventory revision and sufficient AvailableCounts for every offer line.
3. Reserve exact outgoing CosmeticId/quantity lines into TransferEscrow using idempotent per-profile operations. Escrowed quantity cannot be equipped, spent, offered again or transferred elsewhere.
4. Persist a central durable transfer record with both parties, exact CosmeticId/quantity offer lines, offer fingerprint, both reservation outcomes and the commit state.
5. Commit the transfer only after every outgoing quantity is durably escrowed.
6. Deliver incoming quantities to each recipient with idempotent destination operations keyed by TransferId + recipient + offer-line/CosmeticId.
7. Remove/close source escrow only after destination credit is durably acknowledged, then mark the transfer Completed.
8. Recover every intermediate state after disconnect, server shutdown, lease loss, throttling or ambiguous DataStore writes. Never release source escrow after the CommitDecided boundary until forward delivery is proven or a separately audited compensation plan succeeds.
9. Expire/cancel offers only before commit; cancellation must release every confirmed escrow quantity exactly once.
10. Persist a sanitized audit trail and provide a support/reconciliation path for TransferId.

The coordinator is the sole owner of transfer state. PlayerDataService remains the sole profile mutation owner. Use profile lease fencing and per-user serialized mutation queues in deterministic lock order to avoid deadlocks. MemoryStore may coordinate live presence/short-lived locks but is not the durable transfer ledger.

Roblox documents item duplication from trade races where one player leaves and their save fails, and recommends validating all data, transaction-like commits and rollback/error handling. See [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-security).

## 7. Receipt and inventory persistence requirements

- Keep one central authoritative Developer Product receipt-processing architecture per running server process and place configuration. The current source uses the legacy MarketplaceService.ProcessReceipt callback. Current Creator Hub also documents MarketplaceService:BindReceiptHandler() for Enum.ReceiptType.DeveloperProduct; Codex must inspect engine support and deliberately choose the path. If using BindReceiptHandler, account for filtered-handler precedence, catch-all fallback and the distinct Enum.ReceiptDecision return type. Never allow overlapping grant owners for the same ProductId.
- ProcessReceipt has no simple time-based retry guarantee; pending receipts can be redelivered on another purchase or rejoin, multiple receipts can arrive out of order, and the same PurchaseId can run concurrently on two servers. The fenced profile transaction and PurchaseId tombstone must prevent duplicate copy grants.
- Every unique PurchaseId durably increments AvailableCounts[CosmeticId] by exactly one and records a receipt tombstone containing ProductId, ProductKey, CosmeticId, catalog/grant versions, canonical payload fingerprint, grant operation identity and applied result.
- Same PurchaseId replay returns the original committed outcome; it never increments quantity twice.
- Concurrent callbacks, cross-server retries, player leave, profile-load delay, DataStore throttling and ambiguous writes must remain retryable and idempotent.
- Never grant on PromptProductPurchaseFinished or any client signal. Never acknowledge PurchaseGranted until both the durable receipt marker and one-unit inventory credit are confirmed according to the chosen same-key atomic transaction or tested intent/apply/confirm protocol.
- Buying a CosmeticId that the player already has is valid and grants another unit. The old AlreadyOwned check must be removed for Developer Product SKUs.
- No arbitrary per-player purchase cap may discard a valid paid grant. Because DataStore keys have finite size and throughput, use compact stack counts and a proven bounded/sharded receipt ledger strategy; do not store an unbounded purchase/copy log in the main profile.
- Retain receipt replay markers according to a documented durable recovery policy. Do not prune a receipt marker while Roblox may retry that receipt or while an unresolved grant operation exists. Keep receipt idempotency separate from transfer and death-event idempotency.
- Test storage growth, 4 MiB key boundary, key throughput, throttling, rollover/sharding, migrations, and recovery after an ambiguous write.

Roblox's player-data purchasing documentation states that ProcessReceipt must verify PurchaseId, reflect the award in player data, record PurchaseId and persist before returning PurchaseGranted. See [player data and purchasing systems](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing), [DataStore best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices), and [DataStore limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits).

## 8. Profile schema and source migration

The current inspected Afterlife shop source uses schema-v2 `OwnedCosmetics[CosmeticId] = true` and `EquippedCosmetics[slot] = CosmeticId`. This Boolean permanent-ownership model cannot represent repeatable copies, transfer escrow or death consumption.

Codex must plan and test a schema-v3 migration that:
- Replaces the Boolean set with AvailableCounts by CosmeticId plus bounded active CopyId/ReservationId entries for equipped and reserved units.
- Migrates any existing true Boolean entry idempotently to one Available unit for continuity only after inspecting production use and existing entitlement/receipt records. Never invent purchase provenance or fabricate a paid receipt.
- Preserves legacy receipts and any verified permanent platform entitlements in an explicit compatibility/recovery map until a separately approved retirement/migration plan exists.
- Supports staged rollout, old-server drain, rollback and dual-read/controlled migration where necessary.
- Preserves current lease token, generation fencing, ordered per-user mutation queue, shutdown drain and PurchaseFingerprint guarantees.
- Does not change the existing DataStore name/key without a separate migration and rollback plan.
- Keeps the existing player profile as the durable inventory owner; a new trade coordinator may not become a second profile writer.

No schema migration or game source implementation is authorized by writing this policy alone.

## 9. Player-facing disclosure and fairness

Before a purchase, equip, gift or trade confirmation, clearly show:
- exact item name and quantity/copy count;
- one purchase grants one copy;
- repeated purchase is allowed;
- whether the copy can be traded/gifted and any eligibility restriction;
- whether the item is a Survivor outfit or Threat presentation subject to loss on death;
- the precise death-loss rule: **only the equipped/reserved copy is lost; stored duplicates are not**;
- whether an emote/banner persists through death;
- current platform-derived price, never a stale hard-coded price.

Keep free baseline Survivor outfits, default Threat presentations and essential lobby/social functionality available. Do not sell stats, match power, access, extra lives, revives or counterplay. No paid randomized rewards, loot boxes, mystery packs or paid chance mechanics. Never use false scarcity, fake discounts or pressure timers.

## 10. Required copy and transfer telemetry

Use bounded, server-authoritative events with no private receipt or profile payload exposure:
- CosmeticCopyGranted
- CosmeticCopyEquipped
- CosmeticCopyReservedForMatch
- CosmeticCopyReturned
- CosmeticCopyConsumedOnDeath
- CosmeticCopyGiftReserved / GiftCommitted / GiftCancelled
- CosmeticTradeReserved / TradeCommitted / TradeCancelled
- CosmeticTransferRecoveryPending / Recovered / Conflict
- PaidItemTradingPolicyDenied
- PriceLevelTransferDenied

Record stable operation IDs internally. Public analytics must not expose PurchaseId, CopyId, session lease data, transfer fingerprints, other users' inventory or private purchase histories.

## 11. Implementation order and release gates

1. Reconcile all 114 product IDs as intended Developer Products in the correct Creator Hub experience. Stop on any type/name/experience mismatch.
2. Implement and test schema-v3 inventory migration with copy IDs, quantities, equipped/reserved state and receipt-to-copy mapping.
3. Implement repeatable one-copy grants through the single ProcessReceipt owner; remove AlreadyOwned purchase blocking.
4. Implement match loadout reservation, authoritative death consumption, survival return and crash recovery.
5. Implement paid-item PolicyService checks and friend-only same-server gifts/trades.
6. If Managed Pricing is active, implement dynamic player-specific price display and GetUsersPriceLevelsAsync transfer comparisons at final confirmation.
7. Implement durable TransferId escrow/coordinator/recovery, trade confirmation UX, support tooling and audit events.
8. Complete purchase, duplicate receipt, concurrency, transfer, disconnect, DataStore fault-injection, death/revive, match-finalization, price-level, policy-denial, mobile and cross-server tests.
9. Obtain owner review of final default prices, Creator Hub mappings, production assets and operational policy before enabling any product.

Keep `CommerceEnabled = false` and all active product maps empty until every release gate passes and the owner explicitly authorizes commerce activation.

## 12. Current implementation boundary

This document records the owner-directed model and Codex requirements. It does not claim that repeatable item copies, trading, gifting, death-loss, schema-v3 migration, Developer Product IDs, live prices or Roblox policy checks are implemented or runtime-verified. The current shop source remains pass/Boolean-ownership oriented and requires a deliberate architectural migration.

## Implementation blueprint cross-reference

The executable engineering contract for this design is [[Production/Ruined Season Shop Catalog Expansion/Implementation Blueprint - Copy Economy Trading and UI]]. It defines Luau module ownership, server remote contracts, persistence semantics, cross-profile transfer recovery, match reservation/death-loss operations, client screen states, accessibility requirements and mandatory Studio/test acceptance gates. This document remains the product/design authority; the implementation blueprint supplies the coding contract.

## Platform-source precision — PolicyService query context

For trade eligibility, Codex must retrieve GetPolicyInfoForPlayerAsync for both participants in server context. Roblox documents that a client cannot call this method for a non-local Player; client-side policy checks are limited to the local player. The server must verify both returned tables and IsPaidItemTradingAllowed. If either retrieval fails or the field is absent/false, the transfer fails closed. A client-supplied eligibility value is never accepted.

Source: [Roblox PolicyService](https://create.roblox.com/docs/reference/engine/classes/PolicyService) and [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]].


## Salvage acquisition and progression boundary — 27 December 2026

OD-072 adds Salvage as a second acquisition route for the same repeatable cosmetic copy. A copy acquired with Salvage follows the exact same CopyId, reservation, trade/gift and death-loss lifecycle as a copy acquired through a Developer Product receipt. Acquisition route is provenance/analytics metadata, not a different entitlement class.

- Robux route: repeatable Developer Product; the single ProcessReceipt owner grants one copy per unique PurchaseId.
- Salvage route: one atomic in-experience transaction debits earned Salvage and grants one copy. Do not call MarketplaceService or a Developer Product prompt for this route.
- Both routes allow repeated purchases. There is no AlreadyOwned lockout.
- Salvage price is 100× the approved default Robux reference price from the versioned crosswalk; the live player's regional/optimized Robux price does not alter Salvage cost.
- Salvage is non-premium, cannot be purchased with Robux, transferred, traded, gifted or cashed out.
- Death-loss still consumes only the exact reserved/equipped Survivor outfit or Threat presentation copy on an authoritative death/elimination event. It does not consume stored duplicates, emotes, profile banners or milestone entitlements.
- Prestige and career milestone rewards are separate account-bound presentation unlocks, not paid or tradeable cosmetic copy instances. They persist through death and never grant gameplay advantage.

Use [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]] and [[API Contracts/ProgressionService, QuestService and EconomyService - API Contract]] for balances, source caps, XP, quests, prestige and atomic purchase rules. Use [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Salvage Economy, Progression, Quests and Prestige]] for the implementation order and migration checks.

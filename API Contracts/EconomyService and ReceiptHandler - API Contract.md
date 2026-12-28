# Ruined Season — EconomyService and ReceiptHandler API Contract

**Version:** 1.0  
**Status:** Proposed design contract — owner approval required; implementation pending  
**Scope:** Cosmetic economy, entitlements, developer products, passes, receipts, durable grants and analytics  
**Execution boundary:** Design only. No implementation, Studio execution, tests, playtests or deployment.

## 1. Product philosophy

Ruined Season is an asymmetric competitive survival horror experience. Monetization must support the project without selling victory, combat power, required survival resources or unfair role advantages.

V1 proposal prioritizes survivor outfits, Warden/Disaster Controller cosmetic variants that preserve silhouette readability, emotes, lobby poses, banners, profile frames, victory/escape presentation, non-competitive shelter decorations and hub customization.

No paid combat power, paid access to required objectives, pay-to-win upgrades or paid random reward system is approved by this contract.

## 2. Ownership

| Component | Sole responsibility |
|---|---|
| EconomyService (missing) | Product catalog, display metadata, entitlement queries, cosmetic grants and economy policy |
| ReceiptHandler (missing) | One server-side MarketplaceService.ProcessReceipt owner |
| PlayerDataService | Durable player profile and permanent ownership persistence; exact contract status must be confirmed |
| InventoryService | Match-only inventory, not permanent purchased ownership |
| RewardService (missing) | Match-earned reward calculation and idempotent match grants |
| Shop client | Display catalog and request prompts; never grant ownership |
| MatchService | Finalized match result; never grants paid purchases |

Purchase receipts and match-earned rewards use separate idempotency namespaces and grant policies.

## 3. Catalog model

Each entry should include ProductKey, RobloxProductId or RobloxPassId, ProductType, Category, DisplayNameKey, DescriptionKey, IconAssetReference, AvailabilityState, GrantDefinitionVersion, GrantPayload, Repeatable, PriceDisplayPolicy, EligiblePlatforms, EffectiveFrom/EffectiveUntil and CatalogVersion.

Never treat a hardcoded client price as authoritative where platform-managed or regional pricing applies. The server validates ProductId against its approved grant definition, not a client-supplied price.

## 4. Product classes

- **Permanent cosmetic/entitlement:** one-time ownership such as a cosmetic or profile presentation item. A game pass may be appropriate; ownership decisions remain server-authoritative.
- **Repeatable developer product:** repeatable cosmetic token or non-competitive currency pack. Every receipt is separately identified by PurchaseId and granted once.
- **Match-earned reward:** granted from finalized match results by RewardService using MatchId + UserId + RewardDefinitionVersion idempotency.
- **Subscription:** deferred from V1 unless recurring benefits and sustainable support/content capacity are approved.

## 5. ReceiptHandler singleton

Exactly one server-side owner registers MarketplaceService.ProcessReceipt. No other script or service may overwrite the callback.

Conceptual receipt flow:
1. Receive Roblox receipt.
2. Validate PlayerId, ProductId and PurchaseId.
3. Resolve the product through the server-owned ProductId catalog.
4. Load or recover the authoritative player profile.
5. Check the durable receipt ledger for PurchaseId.
6. If already granted, acknowledge without granting again.
7. Otherwise apply the grant and record PurchaseId in one logical idempotent profile update.
8. Confirm durable persistence.
9. Only after durable grant confirmation return PurchaseGranted.
10. If profile data is unavailable or grant persistence is uncertain, return NotProcessedYet so Roblox can retry.

Unknown or retired products require a documented support/recovery policy; never silently grant arbitrary payloads.

Receipt ledger fields: PurchaseId, UserId, ProductId, ProductKey, CatalogVersion, GrantDefinitionVersion, GrantStatus, GrantTimestamp, ProfileRevision and RecoveryMetadata.

A receipt must never be marked granted before its benefit is durable.

## 6. Pass entitlement handling

Use server-side entitlement verification for ownership decisions. Client-side display is presentation only. Cache results only with documented refresh/invalidation. Handle unavailable, refunded or revoked states through platform-supported signals and a support policy. Never grant permanent benefits solely because the client reports ownership.

## 7. Economy mutations and balances

EconomyService owns the authoritative soft-currency ledger and catalog policy. Every mutation includes UserId, CurrencyId, Amount, Source/Sink, TransactionType, IdempotencyKey, ReasonCode, related MatchId/PurchaseId and ProfileRevision.

Requirements:
- Reject negative, non-finite or out-of-range amounts.
- Never trust client balances or prices.
- Prevent duplicate grants/spends with idempotency keys.
- Use concurrency-safe profile updates.
- Maintain an audit history sufficient for support/reconciliation.
- Define caps, overflow, refund policy and migration before implementation.
- Separate Robux purchases from earned soft currency.
- Match services cannot directly edit persistent currency fields.

## 8. Purchase UX and trust

Show item, benefit, price and permanence/repeatability before prompting. Distinguish ownership from consumable currency. Avoid misleading countdowns, false scarcity and dark patterns. Do not interrupt combat or critical moments. Never make core play or required match participation depend on payment. Provide restoration and support paths. Cosmetics preserve gameplay silhouette and readability.

## 9. Analytics and observability

Track product impressions, prompt attempts, prompt completion/cancellation, receipt outcomes/retries, grant latency/failure, unique purchasers, payer conversion, revenue, ARPPU/ARPDAU, currency sources/sinks, average wallet balance, refunds/complaints, and cosmetic equip/use rates.

Roblox Creator Analytics separates retention, engagement and monetization. Economy events support server-side source/sink tracking in published experiences; they are not sent from clients or Studio. Analytics are observational signals, not proof of causation. Do not place sensitive personal data in custom fields. Define schema, sampling, retention and access before implementation.

## 10. API surface proposal

EconomyService:
- GetCatalogSnapshot(locale, platformContext)
- GetProductDefinition(productKey)
- GetEntitlementSnapshot(userId)
- HasEntitlement(userId, entitlementKey)
- GrantEntitlement(userId, entitlementKey, idempotencyKey, source)
- ApplyCurrencyMutation(userId, currencyId, amount, transactionContext)
- GetWalletSnapshot(userId)
- GetTransactionStatus(userId, idempotencyKey)
- Destroy()

ReceiptHandler:
- Start()
- ProcessReceipt(receiptInfo) — internal callback only, never remotely callable.
- GetReceiptStatus(userId, purchaseId) — server-side support/reconciliation.
- Destroy() — only when lifecycle ownership can safely detach the singleton callback.

Exact tuple shapes, retry behavior and profile transaction semantics must be reconciled with PlayerDataService and Bootstrap before implementation.

## 11. Security and abuse boundaries

Product IDs map to server-owned grant definitions. Clients cannot submit grant payloads, amounts, entitlement keys or receipt status. Prompt completion is not grant confirmation. All receipt processing is server-side and durable grants are idempotent. Internal errors/profile contents never reach clients. Rate-limit catalog/prompt requests. Log stable reason codes and correlation IDs, never secrets or full profiles.

## 12. Future verification requirements — not authorized now

When later authorized: duplicate receipt; retry after restart; profile datastore outage; concurrent purchases; unknown ProductId; retired item with outstanding receipt; grant persistence failure; already-granted PurchaseId; pass ownership unavailable/revoked; negative/oversized currency; duplicate match reward; catalog migration; forged client grant; mobile purchase interruption; refund/support reconciliation.

No verification was performed.

## 13. Future ideas register

- Cosmetic collection index with presentation-only set effects.
- Rotating free spotlight cosmetics.
- Earnable premium-quality cosmetics through mastery.
- Event cosmetics with permanent ownership and clear dates.
- Post-match summary separating earned and purchased items.
- Economy inflation simulator and currency sink planner.
- Cosmetic preview room with mobile camera controls.
- Ownership-aware bundles and duplicate prevention.
- Support lookup by PurchaseId with strict operator permissions.
- Product kill switch and catalog rollback manifest.

## 14. Official Roblox references

- Analytics: https://create.roblox.com/docs/production/analytics
- Monetization overview: https://create.roblox.com/docs/production/analytics/monetization
- Developer Products: https://create.roblox.com/docs/production/monetization/developer-products
- Passes: https://create.roblox.com/docs/production/monetization/passes
- Subscriptions: https://create.roblox.com/docs/production/monetization/subscriptions
- Economy events: https://create.roblox.com/docs/production/analytics/economy-events
- Data stores: https://create.roblox.com/docs/cloud-services/data-stores

## 15. Status

- [x] Fair monetization boundary documented.
- [x] Catalog schema proposed.
- [x] Receipt singleton and idempotent grant flow specified.
- [x] Pass entitlement boundary specified.
- [x] Currency mutation and audit requirements specified.
- [x] Analytics requirements specified.
- [ ] PlayerDataService contract reconciled.
- [ ] ReceiptHandler ownership reconciled with Bootstrap.
- [ ] V1 product catalog, prices and refund/support policy approved.
- [ ] Implementation and verification authorized.
- [ ] Production approval.

Ruined Season — Sell identity and expression, never victory.

 
---

## Receipt fingerprint, catalog immutability and pass-trial addendum — proposed revision 1.1

### Developer-product grant identity

PurchaseId is the stable idempotency key. The durable receipt record must include ProductId, ProductKey, CatalogVersion, GrantDefinitionVersion and a canonical grant payload fingerprint. Same PurchaseId/same fingerprint returns AlreadyApplied; same PurchaseId with a changed ProductId or grant fingerprint returns Conflict and enters support recovery. Never silently treat a changed grant as already applied.

ProductId mappings are immutable once sales begin. A retired ProductId remains resolvable to its original GrantDefinitionVersion for outstanding/replayed receipts. Do not repoint an existing ProductId to a different cosmetic or currency amount. Catalog changes create new product IDs or versioned grant entries.

The current PlayerDataService receipt tombstone stores ProductId/GrantedAt only; this is insufficient to prove payload identity. The future profile transaction must commit PurchaseId + fingerprint + grant mutation in one profile-key update.

### Receipt callback ownership

Current source uses the legacy singleton ProcessReceipt callback. Roblox documentation now also describes BindReceiptHandler as a newer alternative with filtered/catch-all routing. Keep one logical receipt authority. Do not register both paths for the same product or create competing grant owners. Any migration to BindReceiptHandler must explicitly map all product IDs, fallback behavior and duplicate handling before the old callback is removed.

ProcessReceipt/BindReceiptHandler must acknowledge only after durable benefit confirmation. Unknown, unavailable or uncertain outcomes remain unresolved and are retried; PromptProductPurchaseFinished is never purchase proof.

### Pass ownership and free trials

Roblox's current passes documentation distinguishes temporary free-trial access from permanent ownership: UserOwnsGamePassAsync may return true during a free trial; GetPassOwnershipAsync and its Owned field are the permanent ownership check. The current MonetizationService source uses UserOwnsGamePassAsync only.

For permanent cosmetics/entitlements, use the permanent ownership semantics. If a pass intentionally supports a free trial, represent TrialAccess and PermanentOwned as separate states and never persist a trial as permanent ownership. No pass or free trial is currently approved.

### Product fairness

V1 paid catalog remains cosmetic/expression only. No paid threat ability, cooldown reduction, stronger shelter, extra life, inventory capacity, objective shortcut, resource multiplier or faster crafting. Avoid paid randomized item rewards in V1. Product IDs and Robux prices must come from Creator Hub and be verified before catalog entries exist.


---

## Current source and 2026 pass/receipt semantics addendum — proposed revision 1.2

Current MonetizationService source uses UserOwnsGamePassAsync and returns one boolean. Roblox now distinguishes temporary free-trial access from permanent ownership:
- UserOwnsGamePassAsync / GetPassOwnershipAsync.Active indicate current access, including a free trial.
- GetPassOwnershipAsync.Owned indicates permanent purchase.

Permanent cosmetic grants/profile unlocks must require Owned. Temporary trial access must never be written as permanent profile ownership. Re-check when access matters; do not cache trial access indefinitely.

Current ProcessReceipt code returns PurchaseGranted only after PlayerDataService.GrantPurchase reports success, which is the correct direction. However the receipt ledger currently lacks CatalogVersion, GrantDefinitionVersion and canonical PayloadFingerprint. These must be committed atomically with PurchaseId and the grant.

Roblox documents that a receipt callback can run on two servers concurrently and that NotProcessedYet has no time-based retry; redelivery occurs on a later purchase opportunity or next join. The profile lease and per-user queue must therefore provide cross-server idempotency. A local in-flight flag is not sufficient.

Roblox also documents BindReceiptHandler as an alternative to ProcessReceipt. Keep one logical receipt authority; do not register duplicate handlers for the same ProductId. Any migration must explicitly define filtered/catch-all routing and fallback behavior.

Source: https://create.roblox.com/docs/reference/engine/classes/MarketplaceService and https://create.roblox.com/docs/production/monetization/passes


---

## Receipt fingerprint, profile queue and callback ownership reconciliation — proposed revision 1.1

**Status:** Proposed; owner approval pending.

Current source MonetizationService is the sole ProcessReceipt owner and conservatively returns NotProcessedYet until PlayerDataService.GrantPurchase reports success. Its profile receipt tombstone currently records PurchaseId/ProductId/GrantedAt only; it lacks CatalogVersion, GrantDefinitionVersion and canonical PayloadFingerprint.

The target receipt envelope includes PurchaseId, ProductId, ProductKey, CatalogVersion, GrantDefinitionVersion, canonical GrantPayload/PayloadFingerprint, GrantStatus, timestamp and applied ProfileRevision. The grant and tombstone are committed in one PlayerDataService profile-key transaction under the current LeaseToken/LeaseGeneration and per-user FIFO queue.

Same PurchaseId/same fingerprint returns AlreadyApplied. Same PurchaseId with changed ProductId/catalog/grant fingerprint returns Conflict and support recovery. ProcessReceipt returns PurchaseGranted only after durable benefit confirmation; unknown, pending, unavailable or uncertain outcomes remain NotProcessedYet.

Use exactly one receipt registration model per server process. ProcessReceipt and BindReceiptHandler must not create duplicate grant paths for the same ProductId. The catalog remains empty until real Creator Hub IDs and approved grant definitions exist.

See [[../Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]] for the current proposed profile/receipt/lease boundary.


## Salvage purchase route and progression integration — OD-072/OD-073

This contract continues to govern the Robux Developer Product receipt boundary. The in-experience Salvage route is deliberately separate and is specified by [[API Contracts/ProgressionService, QuestService and EconomyService - API Contract]].

- MarketplaceService receipts are used only for Robux Developer Product purchases.
- Salvage purchase requests are not receipts and must not enter ProcessReceipt or any MarketplaceService prompt.
- EconomyService resolves CosmeticId, CatalogVersion and SalvagePrice from the server-owned catalog. The client sends no price, quantity, balance or grant payload.
- One PlayerDataService transaction validates funds, debits Salvage, adds one available copy and stores idempotency metadata. A failure or unknown outcome must not create a debit-only state.
- Both acquisition routes increment the same copy inventory. Repeat purchases remain allowed; the grant amount is exactly one for each successful unique transaction.
- The XP/quest/prestige service contract is separate; this document does not become a second profile writer.

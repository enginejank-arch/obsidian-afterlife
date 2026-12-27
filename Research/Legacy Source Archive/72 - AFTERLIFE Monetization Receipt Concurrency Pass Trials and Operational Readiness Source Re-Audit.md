# 72 - AFTERLIFE Monetization Receipt Concurrency, Pass Trials and Operational Readiness Source Re-Audit

**Date:** 2026-12-26  
**Mode:** Static source audit, official Roblox platform research and operations design.  
**Execution boundary:** No implementation, tests, playtests, Studio/runtime execution, publishing, product creation or deployment.

## 1. Current source facts

### Catalog and production identity
- MonetizationCatalog.lua returns empty DeveloperProducts and GamePasses tables.
- MultiplayerConfig.lua sets LobbyPlaceId and MatchPlaceId to zero sentinels.
- Both bootstraps validate configuration and reject zero PlaceIds. The experience cannot become operational until real published PlaceIds are supplied.
- No product IDs, prices, product grant definitions or approved pass benefits exist in source.

### Receipt processing
- MonetizationService is the current receipt owner and assigns MarketplaceService.ProcessReceipt.
- Start rejects an already-populated ProcessReceipt callback.
- ProcessReceipt validates PlayerId, ProductId and PurchaseId, resolves the ProductId from the server catalog, waits for the player profile to load, calls PlayerDataService.GrantPurchase, and returns PurchaseGranted only when the grant reports success.
- Missing player, unknown ProductId, profile timeout, failed grant and service shutdown return NotProcessedYet.
- GrantPurchase is called with UserId, PurchaseId, ProductId and grant payload.
- Current PlayerDataService receipt tombstone records ProductId and GrantedAt but not CatalogVersion, GrantDefinitionVersion or canonical payload fingerprint.
- The current profile system has no acquisition-token lease fence or per-user serialized mutation queue (see Research/65).

### Pass checks
- MonetizationService.HasGamePass calls UserOwnsGamePassAsync and returns a boolean.
- It does not call GetPassOwnershipAsync or distinguish temporary Active trial access from permanent Owned status.
- The pass catalog is empty, so no pass benefit is currently configured.

### Analytics and operations
No source analytics event dictionary, operations dashboard, support/refund workflow, feature kill switches, rollback manifest or incident runbook is tracked. Research/61 proposes these but does not implement them.

## 2. Current official Roblox receipt behavior

The current MarketplaceService documentation describes both the legacy ProcessReceipt callback and newer BindReceiptHandler routing.

Important operational details:
- ProcessReceipt must be assigned once in a single server-side Script for that server process and must handle all developer products.
- BindReceiptHandler is an alternative routing mechanism. Filtered handlers take precedence over ProcessReceipt for matching products; unmatched products may fall through to ProcessReceipt. Do not accidentally register duplicate grant paths.
- A developer-product receipt can be delivered to whichever server the player is currently in.
- The same receipt's callback can run on two different servers at the same time if the player joins another server before the first callback returns.
- ProcessReceipt has no time-based retry mechanism. NotProcessedYet leaves the receipt unresolved; it is redelivered on a later opportunity, such as another purchase or the player's next join.
- The callback may yield without a documented time limit while its server remains running.
- A PurchaseGranted response can still fail to be recorded by Roblox, leaving the receipt unresolved and subject to redelivery.
- PurchaseId is the unique receipt identity.

Therefore one logical grant authority must be idempotent across servers, not merely guarded by a local in-memory boolean.

Official sources:
- https://create.roblox.com/docs/reference/engine/classes/MarketplaceService
- https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- https://create.roblox.com/docs/production/monetization/developer-products

## 3. Required receipt transaction

Stable identity:
- PurchaseId;
- PlayerId;
- ProductId;
- ProductKey;
- CatalogVersion;
- GrantDefinitionVersion;
- canonical PayloadFingerprint.

Required flow:
1. Validate receipt schema and exact ProductId.
2. Resolve an immutable server-owned grant definition.
3. Wait for the exact player's active profile lease/session.
4. Enqueue receipt mutation in the per-UserId profile queue.
5. In one profile-key transaction, check PurchaseId and payload fingerprint, apply benefit, persist PurchaseId/fingerprint/grant revision and publish the resulting profile.
6. If same PurchaseId/fingerprint already committed, return AlreadyApplied.
7. If same PurchaseId has different ProductId or fingerprint, return Conflict and create a support/recovery incident.
8. Return PurchaseGranted only after durable confirmation.
9. Return NotProcessedYet for unknown, pending, unavailable or uncommitted outcomes.

Because callbacks can execute concurrently on different servers, the profile lease fence and durable PurchaseId ledger must coordinate the race. A local in-flight flag is insufficient.

The profile transaction must not use a new PurchaseId when retrying. A changed grant payload cannot be silently treated as the original purchase.

## 4. Catalog immutability and retirement

Once a ProductId is live:
- keep its original ProductKey and GrantDefinitionVersion resolvable;
- do not repoint it to a different cosmetic or currency grant;
- retain a legacy grant definition for outstanding/replayed receipts;
- use a new ProductId or explicit immutable grant version for a changed benefit;
- preserve a support path for unknown/retired IDs.

The catalog should have Draft, Approved, Active, Retired and RecoveryOnly states. Only Active products may be prompted for purchase. Retired/RecoveryOnly definitions remain resolvable for old receipts but are not sold.

Never invent ProductIds or Robux prices. Obtain IDs and prices from Creator Hub and record a reviewed catalog version before source catalog entries are authored.

## 5. Game pass trial versus permanent ownership

Roblox's current pass documentation states:
- UserOwnsGamePassAsync returns true during a free trial and is appropriate for temporary access checks.
- GetPassOwnershipAsync returns separate Owned and Active fields.
- Owned indicates permanent purchase; Active includes permanent purchase or a current free trial.
- When a trial expires, no event fires; re-check ownership when access matters instead of caching it indefinitely.
- Permanent rewards, currency or saved unlocks must not be granted when only a trial is active.

Required entitlement model:
- PermanentOwned = GetPassOwnershipAsync.Owned.
- TemporaryTrialAccess = Active == true and Owned == false.
- AccessAvailable = Active.
- Permanent grants and persistent ownership require PermanentOwned.
- Trial access is never written to permanent profile ownership.

The current HasGamePass boolean API is insufficient for permanent grant decisions. Split temporary access checks from permanent ownership checks before any pass is configured.

Official source: https://create.roblox.com/docs/production/monetization/passes

## 6. Fair V1 monetization boundary

Recommended V1 catalog:
- survivor and threat cosmetic outfits/variants that preserve silhouette readability;
- emotes and non-combat presentation;
- lobby poses, banners, profile frames and result presentation;
- hub customization and non-competitive shelter decoration.

Exclude:
- stronger damage, health, speed or cooldown;
- extra lives, revives or escape priority;
- resource multipliers, inventory capacity or faster crafting;
- exclusive required tools/objective shortcuts;
- stronger shelters or hazard resistance;
- paid competitive information;
- paid randomized rewards.

Cosmetic expression must not conceal hitboxes, role identity, telegraphs or survivor/threat readability. No product is approved until its asset, benefit, price, platform display, refund/support handling and grant version are recorded.

## 7. Operational readiness and kill switches

Required before monetization:
- one receipt authority per server process and one logical grant path across all places;
- durable PurchaseId fingerprint ledger;
- profile lease fencing and ordered queue;
- catalog version and immutable grant mapping;
- unknown-product support path;
- receipt backlog and grant latency monitoring;
- product-specific disable switch that stops new prompts but still resolves outstanding receipts;
- rollback to a previous catalog version without changing old grant meanings;
- support workflow for duplicate, pending, unknown and conflicting receipts;
- refund/revocation policy for permanent cosmetics and currency;
- audit logs keyed by PurchaseId and safe correlation IDs, never full profile payloads or tokens.

A product kill switch must not cause an already purchased receipt to become permanently unresolvable. Keep legacy receipt definitions available for recovery.

## 8. Analytics and privacy

Measure:
- onboarding funnel and first meaningful action;
- D1/D7/D30 retention by acquisition cohort;
- average session time and match completion;
- match start, transfer success, pre-start abort and return success;
- role distribution, match length and individual escape outcomes;
- objective completion/drop-off and cooperative contribution;
- queue wait, profile load, persistence pending and recovery rates;
- shop impression, prompt attempt/cancel, receipt pending/applied, grant latency;
- payer conversion, ARPPU/ARPDAU and currency sources/sinks;
- cosmetic equip/use rates and complaints/refunds.

Roblox Creator Analytics defines D1, D7 and D30 retention by first-play cohorts. Public visits/favorites/active users are not substitutes for these private experience analytics.

Privacy requirements:
- collect only data needed for gameplay, safety, reliability and stated analytics;
- avoid personal data in custom event fields;
- define event schema, purpose, access, sampling and retention before implementation;
- separate operational diagnostics from marketing/monetization analytics;
- aggregate where individual identifiers are not needed;
- restrict support lookup and audit permissions.

Official sources:
- https://create.roblox.com/docs/production/analytics
- https://create.roblox.com/docs/production/analytics/retention
- https://create.roblox.com/docs/production/analytics/get-started

## 9. Future ideas

- Purchase support console keyed by PurchaseId with immutable grant fingerprint and status.
- Catalog diff report that blocks ProductId grant mutation.
- Cosmetic preview and equip UX that never changes gameplay hitboxes.
- Free earnable cosmetics alongside paid cosmetics.
- Per-product kill switch and legacy receipt recovery view.
- Receipt concurrency and pending backlog dashboard.
- Economy source/sink simulator before any currency pack is approved.
- Analytics privacy review checklist embedded in every event schema.

## 10. Owner decisions still open

- Actual Creator Hub ProductIds, PassIds and prices.
- Approved cosmetic catalog and grant definitions.
- Whether any free pass trials will be enabled.
- Permanent versus temporary entitlement semantics for each pass.
- Refund/revocation and customer-support policy.
- Analytics event retention, sampling and access.
- Product kill-switch and rollback authority.
- Whether V1 includes any repeatable developer product at all.

## 11. Status truth

- [x] MonetizationCatalog and MonetizationService source inspected.
- [x] Both bootstraps and zero PlaceId startup gate inspected.
- [x] Current ProcessReceipt and GrantPurchase path inspected.
- [x] Concurrent cross-server receipt behavior and no-time-based retry semantics researched.
- [x] Game pass free-trial versus permanent ownership semantics researched.
- [x] Product catalog immutability, support and kill-switch requirements documented.
- [x] Analytics/privacy and fair V1 monetization boundaries refined.
- [ ] PlayerDataService receipt fingerprint integration approved.
- [ ] Permanent pass ownership API reconciled.
- [ ] Actual product IDs/prices and grants approved.
- [ ] Support/refund and privacy policy approved.
- [ ] Source implementation (not authorized in this phase).
- [ ] Testing/verification (explicitly prohibited).
- [ ] Operational monetized V1.

No product IDs or prices were invented. No source implementation or testing occurred. AFTERLIFE remains incomplete, non-operational and not monetized.

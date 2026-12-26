# AFTERLIFE — MonetizationService API Contract v1

Status: Receipt processor committed; catalog intentionally empty pending real product IDs.

## Ownership

MonetizationService is the only owner of MarketplaceService.ProcessReceipt in each server. It delegates durable grants to PlayerDataService.

## Developer products

- ProductCatalog maps real Creator Hub ProductIds to server-owned grant definitions.
- ProcessReceipt validates PlayerId, ProductId, and PurchaseId.
- The player must be present in the current server; otherwise return NotProcessedYet.
- The callback waits for PlayerProfileSessionService to confirm the profile lease before granting.
- Unknown products remain NotProcessedYet and are logged for correction.
- GrantPurchase commits the PurchaseId and grant atomically in the player profile.
- Return PurchaseGranted only after the durable grant succeeds.
- Any persistence failure returns NotProcessedYet.
- Concurrent callback invocations are safe because PurchaseId and the grant are committed atomically by PlayerDataService.
- PromptProductPurchaseFinished is not a grant authority.

## Gamepasses

- GamePassCatalog maps real pass IDs to server-owned benefits.
- UserOwnsGamePassAsync is called server-side.
- Ownership API failures are not treated as ownership.
- Perks are applied by server gameplay services only.

## Current implementation

src/server/Services/MonetizationService.lua
src/server/Services/MonetizationCatalog.lua

The catalog contains no product IDs or pass IDs. No monetized product is currently operational. The current implementation uses the supported single ProcessReceipt callback; BindReceiptHandler is a documented newer alternative and may be evaluated if Robux-transfer receipts or product-specific routing are later needed.

## Required V1 policy

Cosmetic-first monetization. Do not sell combat power, survivor advantage, threat strength, or paid progression that changes match balance.

## Remaining production work

- Create and publish actual Developer Products and Gamepasses.
- Populate the catalog with verified IDs and approved grant definitions.
- Define prices, product copy, regional considerations, refund/support process, and entitlement UX.
- Add purchase UI and server-side entitlement application.
- Define receipt failure alerts and operational reconciliation.


## Static review addendum — 2026-12-26 (research 21)

`GrantPurchase` currently treats an existing PurchaseId as a duplicate when ProductId matches, but the durable receipt record does not bind the committed grant payload or catalog version. Define an immutable canonical grant fingerprint and catalog version on first fulfillment. A replay is duplicate success only when PurchaseId, ProductId, and grant identity all match; mismatches must surface a durable operator-visible conflict and must never silently re-grant. See `04 - Research/21 - Profile Lease and Transaction Idempotency Static Review.md` (MON-003).

MonetizationCatalog remains intentionally empty. Receipt infrastructure must not be described as active monetization until real product/pass IDs, approved grants, entitlement application, purchase UX, and operational receipt reconciliation exist. No source changes or tests were performed.


## Static review addendum — 2026-12-26 (research 31)

The current product grant validator checks Currency, Experience, and CosmeticId but does not reject unknown fields. PlayerDataService:GrantPurchase applies those three fields and does not apply Stats, unlike GrantRewardTransaction. A future product grant containing Stats can therefore pass catalog validation while its declared benefit is silently omitted. Define one strict, versioned schema shared by catalog validation and fulfillment; reject unsupported fields before startup, or implement an explicitly approved atomic Stats grant. Extend MON-003 so the receipt records a canonical grant fingerprint and catalog revision. Also distinguish pcall exceptions from ordinary grant rejections: ProcessReceipt currently logs the third pcall return value, which is nil when the protected call throws and the error is in the second return value. See `04 - Research/31 - Receipt Grant Schema and Profile Ledger Integrity Static Review.md` (MON-004/MON-005).


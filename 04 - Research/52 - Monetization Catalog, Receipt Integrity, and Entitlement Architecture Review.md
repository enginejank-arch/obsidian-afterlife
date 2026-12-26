# Monetization Catalog, Receipt Integrity, and Entitlement Architecture Review

Date: 2026-12-26
Wave: 35
Status: GitHub-only static source/design review
Game repository: enginejank-arch/Afterlife main
Reviewed source:
- MonetizationService blob 0b28a7635a68b47e08b1a06be74638eefd1d7eec
- MonetizationCatalog blob 38c9c189dd198b6190bc68a8b7802328eb05a166
- PlayerDataService blob 39db028aaa85765a59c258b491f8d1ef3152cce1
- RewardService blob e0ff47e3291d6496f44963cdd706b6e1a11c5de7

## Executive summary

AFTERLIFE has a source-authored ProcessReceipt owner and server-side game-pass ownership lookup. It does not have active monetization: DeveloperProducts and GamePasses are empty, no published product/pass IDs are configured, and game-pass benefits are not applied through a complete entitlement owner.

The current receipt flow is fail-closed when a product is unknown, the player is unavailable, the profile is not loaded, or a grant fails. That is a useful safety property. However, receipt identity still relies on ProductId rather than immutable catalog revision and grant fingerprint; product grants are only partially schema-validated; and game-pass ownership lookup is not a complete entitlement lifecycle.

Wave 35 refines MON-001/002/006/007 and REWARD-004/005. New findings:
- MON-008: catalog validation is incomplete and does not freeze/identify the active catalog revision.
- MON-009: game-pass benefits are retrievable definitions, not an owned entitlement application/reconciliation system.
- MON-010: receipt processing lacks a structured operator reconciliation record for unknown catalog items and prolonged pending outcomes.
- MON-011: catalog and PlayerDataService fulfillment schemas are not one canonical versioned contract.
- MON-012: product/pass availability, entitlement ownership, and grant application are not represented as distinct readiness states.

## 1. Current source behavior

### MonetizationService

- Validates numeric product/pass IDs as positive integers.
- Validates DeveloperProduct Currency, Experience, and optional CosmeticId.
- Assigns one MarketplaceService.ProcessReceipt callback, refusing to overwrite an existing callback.
- Returns NotProcessedYet for invalid/unknown receipts, missing players, unavailable profile sessions, exceptions, and grant failures.
- Waits up to ProfileWaitSeconds for profile readiness.
- Calls PlayerDataService.GrantPurchase and returns PurchaseGranted only after success.
- Exposes HasGamePass through UserOwnsGamePassAsync.
- Exposes GetGamePassBenefit as a shallow clone of the configured benefit.
- Clears ProcessReceipt on Destroy only if the callback is still the callback it installed.

### MonetizationCatalog

Both DeveloperProducts and GamePasses are intentionally empty. No IDs or prices are invented.

### PlayerDataService

GrantPurchase applies Currency, Experience, and CosmeticId and stores ProductId/GrantedAt under PurchaseId. It does not persist catalog revision or a grant fingerprint. Stats are not part of the purchase fulfillment path.

### RewardService

RewardService recalculates grant payloads through RewardPolicy on each retry and has no durable immutable settlement manifest. This remains covered by REWARD-005.

## 2. Findings

### MON-008 — Catalog validation and revision identity are incomplete

Evidence: MonetizationService validates only a subset of DeveloperProduct grant fields and checks that each GamePass benefit is a table. It does not validate unknown fields, nested benefit schemas, revision IDs, catalog fingerprint, currency semantics, or explicit entitlement types. It stores caller-supplied catalog tables without deep immutable normalization.

Impact: A catalog can be modified or interpreted differently across consumers. Unknown fields may be silently ignored by PlayerDataService. An operator cannot identify which exact catalog revision fulfilled a receipt.

Design: A canonical immutable MonetizationCatalog has SchemaVersion, CatalogRevision, CatalogFingerprint, DeveloperProducts, and GamePasses. Each item has a strict type-specific schema. Validate and deep-copy/freeze the catalog at service construction; reject unknown fields and unsupported benefits. Every receipt/entitlement record captures CatalogRevision and a canonical fulfillment fingerprint.

### MON-009 — Game-pass lookup is not an entitlement lifecycle

Evidence: HasGamePass queries platform ownership and returns a boolean/error. GetGamePassBenefit returns the configured benefit table. There is no service that persists or projects active entitlements, applies benefits to gameplay systems, handles ownership refresh, or reconciles temporary lookup failures.

Impact: A positive ownership check has no single canonical application path. Consumers may independently query and apply benefits, creating inconsistent behavior or duplicate side effects. The current empty catalog also means no configured benefits are available.

Design: Create an EntitlementService contract with source-of-truth platform ownership checks, per-player cache state, catalog revision, entitlement status (Unknown, Checking, Owned, NotOwned, Unavailable), idempotent benefit projection, and refresh/invalidation policy. Benefits should be capabilities/entitlements, not unbounded economic grants. Do not persist a platform ownership result as permanent truth without a defined refresh policy.

### MON-010 — Pending receipt outcomes lack an operator reconciliation model

Evidence: ProcessReceipt logs generic events for unknown products, profile wait, and grant pending. It returns NotProcessedYet appropriately, but does not expose a structured receipt processing state or durable operator-facing reconciliation record.

Impact: A long-lived receipt can remain unacknowledged without a clear distinction between UnknownCatalog, PlayerUnavailable, ProfilePending, PersistencePending, GrantConflict, or CatalogRevisionMismatch. Support cannot easily diagnose whether the receipt is safely retryable or needs manual catalog correction.

Design: Maintain privacy-safe receipt diagnostics keyed by a protected receipt reference. States: Received, WaitingForPlayer, WaitingForProfile, GrantPending, Granted, CatalogConflict, Quarantined. Store sanitized reason, attempt count, first/last seen timestamps, ProductId, CatalogRevision, and fingerprint. Do not log raw PurchaseId publicly or expose it to clients. PurchaseGranted only follows durable exact-match grant confirmation.

### MON-011 — Catalog and profile fulfillment schemas are not canonical

Evidence: MonetizationService accepts Currency, Experience, and CosmeticId, while PlayerDataService applies those fields but does not validate an exact allowed-key set or persist a fingerprint. Stats and future benefits can be silently ignored or handled differently by layers.

Impact: Catalog activation could configure a benefit that is validated at one boundary but not applied by the durable profile transaction. This can create a purchase that is acknowledged without delivering the intended configured benefit if schema layers drift.

Design: One versioned FulfillmentSchema is shared by catalog validation and PlayerDataService. Each benefit kind has an explicit apply operation and profile storage effect. Unsupported fields fail catalog activation and grant processing. The profile transaction stores exact schema revision and fulfillment fingerprint.

### MON-012 — Monetization readiness states are conflated

Evidence: Receipt callback infrastructure exists and starts even with empty catalogs. Game-pass lookup methods exist while no pass definitions or benefit application owner exists. No readiness report distinguishes infrastructure configured from products published and entitlements operational.

Impact: The existence of ProcessReceipt can be mistaken for active monetization. Project status may overstate readiness despite empty catalogs and absent Creator Hub IDs.

Design: Report separate states:
1. InfrastructureAuthored.
2. ReceiptOwnerConfigured.
3. CatalogValidated.
4. CreatorHubItemsPublished.
5. IDsVerifiedAgainstUniverse.
6. FulfillmentSchemaApproved.
7. PurchaseUIIntegrated.
8. EntitlementsApplied.
9. Support/Refund/ReconciliationReady.
10. Revenue/ConversionTelemetryAvailable.

Only state 10 plus operational evidence supports a claim of monetization being live. These are readiness gates, not a promise of revenue.

## 3. Product architecture proposal

### Developer products

- One-time consumable or grant, only when explicitly defined in the catalog.
- Stable ProductId and CatalogRevision.
- Immutable fulfillment payload and fingerprint.
- PurchaseId idempotency bound to exact fingerprint.
- Receipt acknowledgement only after durable application.
- Retry-safe state and operator reconciliation.

### Game passes

- Platform ownership is the authority for pass ownership.
- EntitlementService caches only with a documented refresh policy.
- Each benefit has a strict versioned capability schema.
- Applying a benefit is idempotent and reversible where appropriate.
- Match systems consume an entitlement projection, not MarketplaceService calls scattered across gameplay code.
- Passes must not confer unfair competitive power unless the owner explicitly approves a fairness policy; default design is cosmetic, convenience, or noncompetitive personalization.

### Catalog governance

- Catalog changes are reviewed and versioned.
- Existing PurchaseId fulfillment never changes when catalog values change.
- New catalog revisions affect only new purchases.
- Product IDs are verified against the correct experience/universe and published item.
- No fake IDs, placeholder prices, or speculative grants are committed.

## 4. Monetization fairness boundaries

Recommended default boundaries for AFTERLIFE's asymmetric competitive horror:
- No paid exclusive survivor escape advantage.
- No paid Warden/Disaster damage, movement, tracking, or cooldown advantage.
- No pay-to-win role selection or threat assignment priority.
- No paid suppression of earned progression or core gameplay.
- Cosmetics and identity expression are the default premium lane.
- Optional convenience must not bypass match objectives, profile security, or fair matchmaking.
- Any consumable that affects a match requires explicit owner approval and balance review.

These are recommendations, not approved SKUs or final business policy.

## 5. Proposed catalog schema

- SchemaVersion
- CatalogRevision
- CatalogFingerprint
- DeveloperProducts[ProductId] = {FulfillmentSchemaVersion, Fulfillment, FulfillmentFingerprint, Availability}
- GamePasses[PassId] = {EntitlementId, EntitlementSchemaVersion, Benefit, BenefitFingerprint, RefreshPolicy}
- CompatibilityRevision
- PublishedItemEvidence (operator-maintained reference, not a client trust input)

## 6. Required integration order

1. Approve product/pass business and fairness policy.
2. Define canonical fulfillment and entitlement schemas.
3. Harden PlayerDataService receipt fingerprints and exact replay conflict checks.
4. Add durable receipt diagnostics/reconciliation.
5. Author EntitlementService and benefit projections.
6. Verify actual Creator Hub IDs and catalog availability.
7. Integrate purchase/pass presentation and support/refund workflows.
8. Only then describe monetization as active.

## 7. Explicit non-actions

No game source changed. No product IDs or prices were fabricated. No Creator Hub items were published. No purchase experiments, tests, Studio, runtime execution, deployment, or playtesting occurred. Monetization remains inactive and V1 remains incomplete.

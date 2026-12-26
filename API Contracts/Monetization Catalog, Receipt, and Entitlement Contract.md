# Monetization Catalog, Receipt, and Entitlement Contract

Version: 1.0
Status: Proposed architecture — implementation not authorized
Modules: MonetizationService, MonetizationCatalog, PlayerDataService, proposed EntitlementService
Related: [[Monetization Catalog, Receipt Integrity, and Entitlement Architecture Review]], [[Reward Settlement and Profile Ledger Contract]], [[PlayerDataService - Lease Ownership and Profile Integrity Contract]]

## 1. Catalog identity

A catalog is immutable for one running server:
- SchemaVersion
- CatalogRevision
- CatalogFingerprint
- DeveloperProducts
- GamePasses
- CompatibilityRevision

Unknown fields, invalid IDs, unsupported benefit types, invalid numeric values, and mismatched schemas fail catalog activation.

## 2. Developer product fulfillment

Each product definition includes:
- ProductId
- FulfillmentSchemaVersion
- Exact Fulfillment payload
- FulfillmentFingerprint
- CatalogRevision
- Availability state

Receipt processing:
1. Validate receipt shape and product membership.
2. Resolve the exact immutable catalog revision.
3. Wait for the exact current profile session.
4. Apply the canonical fulfillment through PlayerDataService.
5. Compare PurchaseId + ProductId + CatalogRevision + fingerprint on replay.
6. Acknowledge only after exact durable application.
7. Keep conflicts/persistence failures unacknowledged and operator-visible.

## 3. Game-pass entitlement

Proposed EntitlementService API:
- RefreshOwnership(player, passId)
- GetEntitlement(player, entitlementId)
- ApplyEntitlement(player, entitlementId)
- InvalidatePlayer(player)
- GetEntitlementSnapshot(player)

State: Unknown, Checking, Owned, NotOwned, Unavailable.

Platform ownership remains authoritative. Cache lifetime and refresh behavior are explicit policy. Benefit application is idempotent and centrally owned. A temporary platform error never means NotOwned.

## 4. Fulfillment schema

One strict versioned schema is shared by MonetizationService and PlayerDataService. Every allowed field has exact durable effect. Unsupported or ignored fields are rejected. The stored receipt records the fulfillment fingerprint and catalog revision.

## 5. Receipt diagnostics

Protected operator state may include receipt reference, ProductId, CatalogRevision, fingerprint, processing state, attempts, first/last seen, and sanitized reason. Raw PurchaseId and player secrets are not exposed to clients.

## 6. Fairness policy

Default recommendation: cosmetic/personalization monetization, no paid competitive advantage to Survivor or Threat, no pay-to-win role selection, and no purchase that bypasses core match objectives. Consumables with gameplay effects require separate approval.

## 7. Readiness gates

Infrastructure source, receipt callback ownership, catalog validation, published Creator Hub items, verified IDs, approved fulfillment schemas, purchase UI, entitlement application, support/refund operations, and telemetry are separate gates. Receipt infrastructure alone does not mean monetization is live.

## 8. Current status

MonetizationCatalog is empty. No real product/pass IDs, prices, approved fulfillment schema, entitlement application service, or operational reconciliation are configured. No implementation or testing is authorized.

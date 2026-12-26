# AFTERLIFE — Fair Monetization, Analytics, Privacy and Operations Handoff

**Date:** 2026-12-26  
**Mode:** Source inspection and policy design only.

Updated `API Contracts/EconomyService and ReceiptHandler - API Contract.md` with:
- PurchaseId + grant payload fingerprint.
- Immutable ProductId → grant-version mapping.
- Single receipt authority and ProcessReceipt/BindReceiptHandler migration guard.
- Permanent pass ownership versus free-trial access.
- Cosmetic-only competitive fairness boundary.

Source companion: [Research/61 — Fair Monetization, Operational Readiness, Analytics and Privacy Design](https://github.com/enginejank-arch/Afterlife/blob/main/Research/61%20-%20AFTERLIFE%20Fair%20Monetization%20Operational%20Readiness%20Analytics%20and%20Privacy%20Design.md).

## Source findings

- MonetizationCatalog is intentionally empty; no product IDs or prices are approved.
- MonetizationService uses one ProcessReceipt callback and waits for profile grant success before acknowledgement.
- PlayerDataService receipt tombstones currently store ProductId/GrantedAt only, without grant fingerprint or catalog version.
- MonetizationService uses UserOwnsGamePassAsync; current Roblox documentation says this may include free-trial access. Permanent pass ownership needs separate handling.

## V1 policy proposal

Sell identity/expression only: cosmetics, emotes, banners, role presentation and non-functional decoration. No paid damage, cooldown, extra life, inventory capacity, resource yield, crafting speed, objective shortcut or paid random rewards.

## Operations design

The new research document defines a candidate server-authoritative analytics event dictionary, D1/D7/D30 funnel questions, privacy minimization, data-class retention matrix, support taxonomy, feature kill switches and rollback/incident controls.

No product IDs/prices were invented. No Lua implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting occurred.


---

## Current source and Creator Hub re-audit — 2026-12-26

The current source catalog remains empty, and both production PlaceIds remain zero sentinels. MonetizationService owns ProcessReceipt per server process, waits for a loaded profile and acknowledges only after GrantPurchase succeeds. Its PlayerDataService tombstone currently stores ProductId/GrantedAt without a catalog/grant version or payload fingerprint.

New official documentation findings:
- ProcessReceipt may run concurrently on two servers for the same receipt.
- NotProcessedYet does not have a time-based retry; the receipt is redelivered on a later purchase or next join.
- BindReceiptHandler is a newer alternative to ProcessReceipt; do not create competing receipt grant paths.
- UserOwnsGamePassAsync includes temporary free-trial access; GetPassOwnershipAsync.Owned is required for permanent entitlement grants.

Source Research/72 records the exact source gap, required profile receipt fingerprint transaction, catalog immutability, pass trial separation, kill switches, support/refund, analytics and privacy. No ProductIds/prices are invented and no products are created.

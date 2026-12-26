# AFTERLIFE — Receipt Grant Schema and Profile Ledger Integrity Static Review

Date: 2026-12-26  
Review mode: GitHub-only static source review  
Game source branch: `main` at `f502567193b3e3d0cc9b56a9847e3ddc0237cb17`  
Source files reviewed: MonetizationService, MonetizationCatalog, PlayerDataService, PlayerProfileSessionService, RoleHistoryStore, WaitingRoomBootstrap, MatchPlaceBootstrap.  
Implementation status: Static-reviewed; design follow-up only.

## Executive summary

The receipt pipeline has the correct high-level safety boundary: the server owns ProcessReceipt, waits for the profile session, commits the purchase through PlayerDataService, and acknowledges only after a successful durable grant. The catalog is intentionally empty, so this is receipt infrastructure, not active monetization.

The profile persistence layer still needs stricter structural validation for its dynamic ledgers. Current normalization checks that the four dynamic fields are tables, then shallow-clones them. Later transaction paths assume individual ledger entries have expected record shapes. Corrupt or malformed entries can therefore throw inside UpdateAsync callbacks and prevent otherwise valid mutations.

## DATA-006 — Dynamic profile ledgers are container-checked but not entry-schema-checked

**Status:** Static-reviewed; profile integrity design required.

### Evidence

`normalizeProfile` accepts `OwnedCosmetics`, `EquippedCosmetics`, `RewardTransactions`, and `Receipts` whenever each top-level value is a table, then shallow-clones it without validating keys, values, nested fields, cardinality, or total serialized size.

Downstream code assumes record-shaped values:

- `GrantRewardTransaction` reads `existing.Type` from `RewardTransactions[transactionId]`.
- `SpendCurrency` reads `existing.Type` and `existing.Amount` from the same ledger.
- `GrantPurchase` reads `existing.ProductId` from `Receipts[purchaseId]`.

If a persisted ledger entry is a boolean or another non-indexable scalar, the callback can throw. `_update` catches the UpdateAsync failure and retries, but the malformed entry remains, so the same profile mutation may repeatedly fail as a generic persistence error. The profile is not quarantined or surfaced as structurally corrupt at normalization time.

This deepens DATA-004 (unbounded/shallow profile normalization) with a concrete malformed-entry failure path.

### Design requirements

1. Define strict schemas for every dynamic map, including key format/length, allowed value type, required fields, finite numeric bounds, and nested object shape.
2. Validate ledger entries before any mutation callback can index them.
3. Distinguish CorruptProfile / LedgerEntryCorrupt from transient DataStoreUnavailable.
4. Never silently discard an idempotency entry during repair. Any repair or migration must preserve transaction identity and be auditable.
5. Set explicit cardinality and serialized-size budgets for each map and the complete profile.
6. Define safe quarantine, support recovery, and checkpointed archival before ledger limits are reached.
7. Preserve unknown future schema data only through an explicit versioned migration policy; do not shallow-copy arbitrary nested structures into active state.

## MON-004 — Product grant validation accepts fields that the fulfillment path silently ignores

**Status:** Static-reviewed; catalog contract clarification required. Current catalog is empty.

### Evidence

`MonetizationService.validateGrant` validates Currency, Experience, and CosmeticId but does not reject unknown fields or validate a Stats field.

`PlayerDataService:GrantPurchase` applies Currency, Experience, and CosmeticId, but unlike `GrantRewardTransaction`, it does not apply Stats.

As a result, a future catalog entry containing a Stats benefit can pass MonetizationService construction and receipt validation while the purchase fulfillment path silently omits that benefit. Unknown fields are not surfaced as a configuration error.

### Design requirements

1. Define a strict, versioned DeveloperProduct grant schema shared by catalog validation and PlayerDataService fulfillment.
2. Reject unknown fields and unsupported grant types at startup; never acknowledge a purchase with a partial grant that differs from its declared catalog definition.
3. If Stats grants are intentionally supported, validate their allowlist and apply them atomically; otherwise explicitly reject Stats in product catalog entries.
4. Bind each receipt to a canonical grant fingerprint and catalog revision on first fulfillment, extending MON-003.
5. Add catalog review metadata: owner approval, product ID verification, grant version, intended SKU, and non-pay-to-win policy classification.
6. Keep the catalog empty until real Creator Hub product IDs and approved benefits exist.

## MON-005 — Receipt callback exception diagnostics omit the thrown error value

**Status:** Static-reviewed; observability design required.

### Evidence

`ProcessReceipt` captures `local ok, granted, reason = pcall(...)`. When the call throws, the thrown error is returned in `granted`, while `reason` is nil. The failure log records only `Reason = reason`, so the exception path loses the actual failure detail and becomes difficult to distinguish from a normal false grant result.

### Design requirements

1. Separate protected-call failure from an ordinary grant rejection.
2. Emit a bounded, sanitized error category/correlation ID for unexpected exceptions; do not log secrets or raw purchase credentials.
3. Preserve the exact PurchaseId only where permitted by the operational privacy policy; otherwise use a stable one-way diagnostic reference.
4. Record receipt lifecycle states such as Received, WaitingForPlayer, WaitingForProfile, GrantPending, Granted, and ManualReview in a durable operator-facing view.
5. Do not change the acknowledgment rule: PurchaseGranted only after durable fulfillment; otherwise NotProcessedYet.

## Existing findings deepened, not duplicated

### MON-003 — Receipt grant identity

The durable receipt record currently stores ProductId and GrantedAt. If the same PurchaseId and ProductId are replayed after the catalog grant changes, the existing-record branch treats it as duplicate success without comparing the grant payload or catalog revision. The current empty catalog prevents an active SKU from being affected today, but the contract must be fixed before products are populated.

### DATA-002 / DATA-005 — Profile lease fencing

`RenewSession` checks the persisted JobId and expiry but does not require the exact Player instance to remain the current local profile owner before beginning the transform. The local mapping is not rechecked until after persistence in `_updateOwnedSession`; renewal has no equivalent local ownership check. Since the durable lock has no unique token/generation, a stale worker from the same JobId can still be indistinguishable from the current owner.

Design remains: unique durable lease token/generation, exact local Player/profile mapping, compare token + JobId + unexpired lease inside every UpdateAsync transform, and post-yield ownership checks before publishing local state.

### SESSION-003 — Profile load worker fencing

`PlayerProfileSessionService` uses a boolean `_loading[userId]`. PlayerRemoving clears it while an older worker may still be yielding. A reconnect can start a successor worker; the older worker can later clear the same marker. Use exact worker tokens/generations bound to the Player instance, and let a worker clear only its own token.

### ROLE-006 — Role history reconciliation ownership

The two-key per-match/per-user saga still has no independent durable enumerator/reconciler for abandoned Pending records. This remains a separate recovery design requirement; no new root-cause ID is introduced here.

## Monetization and V1 readiness status

- MonetizationCatalog is intentionally empty.
- No real product/pass IDs or approved grants are configured.
- No purchase UI or complete entitlement application path is established.
- Receipt infrastructure is source-authored but does not constitute active monetization.
- The V1 Operational and Monetization Gate remains Not achieved.

## Status and constraints

- Static source inspection only.
- No game source files changed.
- No tests, Studio sessions, runtime simulations, human playtesting, publishing, or deployment occurred.
- Findings are source-level risks/design requirements, not runtime-confirmed defects.
- V1 remains incomplete, operationally unverified, and not monetized.

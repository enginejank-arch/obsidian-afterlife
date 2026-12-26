# Reward Settlement and Profile Ledger Contract

Version: 1.0
Status: Proposed contract — implementation not authorized
Scope: Match rewards, player profile transaction ledger, developer product fulfillment
Related: [[MatchService - API Contract..]], [[MatchPlaceBootstrap - Composition and Shutdown Contract]], [[Reward Settlement Identity and Player Profile Ledger Contract Review]]

---

## 1. Identity invariant

An idempotency key identifies one logical operation. A canonical fingerprint identifies the exact immutable economic instruction. Both must match for a replay to be accepted as AlreadyApplied.

Same key + same fingerprint = idempotent success.
Same key + different fingerprint = conflict requiring reconciliation.
Different key + same fingerprint = separate operation unless policy explicitly defines deduplication.

## 2. Reward transaction schema

Required immutable fields:
- TransactionId
- Type = Reward
- SchemaVersion
- GrantFingerprint
- RewardPolicyRevision
- MatchId
- MatchOutcome
- MatchSnapshotFingerprint
- AppliedAt

Fingerprint coverage:
- Currency
- Experience
- Sorted Stats map
- Cosmetic/entitlement identifiers
- All future economic benefit fields

## 3. Purchase receipt schema

Required immutable fields:
- PurchaseId
- ProductId
- CatalogRevision
- FulfillmentSchemaVersion
- GrantFingerprint
- GrantedAt

A receipt replay with a changed product fulfillment or catalog identity is a conflict, not success.

## 4. Profile schema and migration

RewardTransactions and Receipts require bounded deep schema validation during profile normalization. Malformed entries must be quarantined or migrated with preserved idempotency evidence. Never silently drop transaction records and risk regranting.

## 5. Match settlement saga

- Commit one immutable outcome envelope per MatchId.
- Persist the full participant/grant manifest before applying the first profile grant.
- Apply each participant grant using stable transaction ID plus fingerprint.
- Persist participant-level settlement status.
- Recover all nonterminal manifests after process restart.
- Replayed grants return AlreadyApplied only for exact fingerprint match.
- Conflicting grants remain unresolved for operator action.
- Settlement completion requires all required participants to reach an approved terminal state.

The workflow is a saga across profile keys, not a cross-key atomic transaction.

## 6. Lease ownership

Every profile ledger mutation must verify exact current LeaseToken + LeaseGeneration within the durable UpdateAsync transform. JobId alone is not a sufficient ownership fence. Offline or foreign-owned profiles remain pending unless an explicitly approved alternate grant path exists.

## 7. Catalog schema

Developer product fulfillment must use one versioned strict schema. Unknown fields are rejected. Every configured benefit must be applied exactly or rejected; no silent omission of Stats or other fields.

## 8. Diagnostics and privacy

Operator-safe settlement status may include MatchId, manifest revision, aggregate participant counts, pending/conflict counts, oldest pending age, retry count, and sanitized failure code. Never expose profile keys, lease tokens, raw purchase IDs, or secret payloads to clients.

## 9. Status

This contract is designed only. RewardPolicy, catalog revisioning, durable manifest storage, per-user fingerprint checks, and recovery-worker implementation remain outstanding. No testing or runtime verification was performed.

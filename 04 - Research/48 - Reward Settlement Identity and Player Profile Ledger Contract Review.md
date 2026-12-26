# Reward Settlement Identity and Player Profile Ledger Contract Review

Date: 2026-12-26
Wave: 31
Status: Static source/design review only
Game source: `enginejank-arch/Afterlife` — `main`
Reviewed PlayerDataService blob: `39db028aaa85765a59c258b491f8d1ef3152cce1`
Reviewed RewardService blob: `e0ff47e3291d6496f44963cdd706b6e1a11c5de7`
Related: [[MatchService Lifecycle, Settlement, and Runtime Ownership Review]], [[V1 Runtime Composition and Release Dependency Design]]

---

## 1. Purpose

Wave 29 identified that match outcome/reward retry state exists only in MatchService memory. Wave 31 follows the grant path into PlayerDataService to determine whether its idempotency ledger can safely support durable settlement recovery.

The critical distinction: an idempotency key alone does not prove that a replay carries the same economic instruction. The key and the canonical grant identity must be validated together.

## 2. Source-backed behavior

### RewardService

- Validates MatchId, outcome, snapshot shape, and each participant's role.
- Calls injected RewardPolicy for each participant.
- Creates transaction ID `MatchId:UserId`.
- Calls PlayerDataService:GrantRewardTransaction sequentially.
- Continues through participants after an individual grant failure and returns generic RewardPending if any failed.
- Stores only one in-memory last failure reason.
- Recalculates the grant from RewardPolicy on each retry; it does not persist a complete immutable match settlement manifest.

### PlayerDataService:GrantRewardTransaction

- Validates user ID, transaction ID, currency, experience, optional stats, and cosmetic ID.
- Checks whether the transaction ID already exists.
- If it exists, it only checks that `existing.Type == "Reward"`; it does not compare the existing grant with the newly supplied grant.
- If the Type matches, it returns the existing profile and reports success without verifying that Currency, Experience, Stats, CosmeticId, or policy revision match the original grant.
- New entries store only `{Type = "Reward", AppliedAt = now}`; the grant identity is not persisted.

### PlayerDataService:GrantPurchase

- Validates the purchase ID, product ID, currency, experience, and optional cosmetic ID.
- On replay, it checks only that the stored ProductId matches.
- It does not compare the replayed grant payload or catalog revision with the original fulfillment.
- New receipt entries store ProductId and GrantedAt, but not a canonical grant fingerprint.
- GrantPurchase does not apply or validate Stats in the current implementation, while GrantRewardTransaction supports Stats. The monetization catalog validator also does not define Stats as an accepted product field.

### Profile normalization

- normalizeProfile shallow-clones OwnedCosmetics, EquippedCosmetics, RewardTransactions, and Receipts when each is a table.
- Ledger entries are not deeply schema-validated or bounded during normalization.
- Malformed entry shapes can therefore reach grant transforms that inspect fields such as Type or ProductId.

## 3. New/refined findings

### REWARD-004 — Idempotency key is not bound to grant identity

A repeated transaction ID with a different reward payload is accepted as successful when the existing entry's Type is Reward. This prevents a second application but does not detect changed reward policy, altered match snapshot, or an accidental transaction-ID collision.

**Required design:** persist a canonical immutable grant fingerprint and schema version with each transaction. Replay succeeds only when both transaction identity and fingerprint match exactly. Same ID with a different fingerprint returns TransactionConflict and emits an operator-safe diagnostic.

### MON-006 — Receipt identity is not bound to fulfillment identity

GrantPurchase treats a repeated PurchaseId/ProductId pair as success without verifying that the grant payload or catalog revision is unchanged. A product definition can change while an old receipt is retried, and the ledger cannot prove which fulfillment was originally committed.

**Required design:** persist ProductId, catalog revision, grant schema version, and canonical fulfillment fingerprint. A replay with a different fingerprint or catalog identity must conflict, not silently acknowledge a different fulfillment.

### DATA-008 — Persisted ledger entry schemas are not normalized

RewardTransactions and Receipts are shallow-cloned without validating each key/value. Grant transforms assume entry fields exist and have the expected types. A malformed or legacy record can throw during UpdateAsync transform execution or be misclassified.

**Required design:** validate bounded entry count, key format, value type, supported schema version, timestamps, transaction kind, and fingerprint format. Preserve corrupt evidence in a quarantine/migration path; never silently discard idempotency history and then regrant.

### REWARD-005 — Policy recalculation can drift between settlement attempts

RewardService calculates a new grant on each attempt. Because the PlayerDataService ledger does not store a fingerprint, the system cannot distinguish a valid retry from a retry that recalculates a different amount after policy/config changes.

**Required design:** create an immutable match settlement manifest before the first grant. Include MatchId, terminal outcome, snapshot version/fingerprint, RewardPolicy revision, and one canonical grant per participant. Retries consume the stored manifest, never recalculate.

### MON-007 — Purchase catalog schema is inconsistent across layers

MonetizationService validates Currency, Experience, and CosmeticId. PlayerDataService:GrantPurchase applies those fields but does not support Stats, while RewardService grants can include Stats. The allowed purchase fulfillment schema is not explicitly versioned.

**Required design:** define a strict versioned purchase fulfillment schema with explicit allowed fields and semantics. Reject unsupported fields at catalog activation and grant boundaries; never silently ignore a configured benefit.

## 4. Proposed ledger contract

### Reward transaction entry

- TransactionId: stable MatchId + UserId identity.
- Type: Reward.
- SchemaVersion.
- GrantFingerprint: deterministic identity of the exact canonical grant.
- PolicyRevision.
- MatchOutcome.
- MatchSnapshotFingerprint.
- AppliedAt.

The fingerprint must cover every economic effect: currency, experience, sorted stat deltas, cosmetic/entitlement identifiers, and any future benefit field. It must exclude volatile timestamps and presentation-only text.

### Purchase receipt entry

- PurchaseId.
- ProductId.
- CatalogRevision.
- FulfillmentSchemaVersion.
- GrantFingerprint.
- GrantedAt.

A replay is successful only when all immutable receipt identity fields match.

### Canonicalization

The canonical representation must:
- Sort object keys and stat names deterministically.
- Normalize omitted zero values consistently.
- Reject NaN, infinities, negative values, unknown fields, and oversized strings/collections.
- Include schema and policy/catalog revisions.
- Use a stable server-generated digest or exact canonical comparison.
- Never include player display names, secrets, or client-supplied grant amounts.

## 5. Durable match settlement saga

A multi-player settlement spans multiple profile keys and cannot be assumed atomic. Use an explicit saga:

1. MatchService commits one immutable terminal outcome envelope for MatchId.
2. Settlement coordinator creates a durable manifest containing the exact participant list and exact grant fingerprints.
3. Each user's PlayerDataService transaction applies the manifest's exact grant idempotently.
4. The coordinator records each participant as Pending, Granted, Conflict, or RetryableFailure.
5. If the process crashes after a profile grant but before the coordinator records Granted, replay of the same transaction ID and fingerprint returns AlreadyApplied.
6. Recovery discovers all nonterminal manifests and resumes pending users.
7. Settlement is Complete only when every required participant is terminal under the approved policy.
8. Any conflicting fingerprint is quarantined for operator reconciliation; never overwrite the old ledger entry.

This is a saga, not a cross-key atomic transaction. The manifest is the durable source of intended grants; profile transaction records are the durable evidence of per-user application.

## 6. Profile lease dependency

Existing DATA-002/DATA-005/DATA-007 findings remain relevant: the local profile owner and persisted session lease must be fenced by unique LeaseToken + LeaseGeneration, not JobId alone. Every reward/purchase mutation must verify the current lease identity inside the UpdateAsync transform. A post-write local identity check cannot undo a stale durable write.

The settlement worker must not bypass the player's current profile lease. If the player is offline or the profile is owned by another server, the grant remains pending until a legitimate lease owner can apply it, or a separately approved server-side grant path exists.

## 7. Operational diagnostics design

Expose only aggregate, privacy-safe status:
- MatchId.
- Manifest schema/revision.
- Outcome fingerprint.
- Total participants.
- Pending / Granted / RetryableFailure / Conflict counts.
- Oldest pending age.
- Last sanitized failure code.
- Recovery attempt count.

Do not expose raw profile keys, purchase IDs, player names, session tokens, or full grant payloads in public client state.

## 8. Cross-service ownership

- MatchService owns terminal outcome determination and immutable outcome envelope.
- RewardService owns manifest creation and settlement orchestration.
- RewardPolicy owns approved grant calculation and version.
- PlayerDataService owns lease-checked profile ledger mutation.
- A recovery worker owns discovery/resumption of nonterminal manifests.
- MonetizationService owns receipt callback and catalog identity.
- The bootstrap owns startup/shutdown and recovery-worker lifecycle.

## 9. Owner decisions still required

- RewardPolicy formula, caps, stat deltas, and revisioning.
- Whether Draw/InvalidMatch outcomes grant anything.
- Whether partial settlement can be displayed while remaining users are pending.
- Pending settlement maximum age and operator escalation.
- Purchase fulfillment schema and allowed product benefits.
- Offline reward application mechanism consistent with profile lease ownership.

No economic values or policies are approved by this document.

## 10. Explicit non-actions

No game source changed. No implementation, tests, Studio execution, runtime simulation, publishing, deployment, or playtesting occurred. This is a source-backed design review only. V1 remains incomplete, not fully integrated, operationally unverified, and not monetized.

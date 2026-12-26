# AFTERLIFE — Profile Lease and Transaction Idempotency Static Review

Audit date: 2026-12-26
Source repository: `enginejank-arch/Afterlife`, branch `main`, source tree `5f756b938e37bebaab95fc9e590323c38f7ff552`.
Vault repository: `enginejank-arch/obsidian-afterlife`, branch `research/phase-1-foundation`.
Method: GitHub-only static source and contract review.
Execution boundary: no tests, Studio, runtime simulation, playtesting, deployment, or game-source edits.

## Scope
- `src/server/Services/PlayerDataService.lua`
- `src/server/Services/PlayerProfileSessionService.lua`
- `src/server/Services/MonetizationService.lua`
- `src/server/Services/MonetizationCatalog.lua`
- `src/server/WaitingRoomBootstrap.server.lua`
- `src/server/Services/MatchBackend.lua`
- Existing PlayerDataService and MonetizationService API contracts.

## Findings

### DATA-002 — Session renewal is keyed to JobId, not a unique profile lease generation
Evidence: LoadProfile stores SessionLock `{ JobId, ExpiresAt }`. RenewSession checks only that SessionLock exists and JobId matches; it does not require the lease to be unexpired, compare a per-session ownership token, or verify that `_playersByUserId[userId]` still refers to the same Player before the durable renewal. ReleaseProfile increments `_sessionGenerations[userId]`, then performs a separate UpdateAsync that clears any lock owned by this JobId. The heartbeat checks its generation before starting each renewal, but a renewal already inside a yielding DataStore call can continue after ReleaseProfile invalidates the generation. Because the durable lock identifies only JobId, that stale renewal is not distinguishable from the current player session.
Impact: A reconnect/removal race can allow an in-flight old heartbeat to renew the same JobId lock after release. The local generation stops future heartbeat iterations but does not fence an already-running durable mutation. This can leave an unnecessary lease until expiry or interfere with precise ownership handoff. The same ownership ambiguity weakens protection if multiple same-JobId session generations overlap.
Design: Give every acquired profile lease a unique session token/generation persisted in SessionLock, not merely JobId. Require RenewSession and all owned mutations to compare JobId + exact token + unexpired lease inside UpdateAsync. Release must clear only the exact token it owns. After every yielding persistence call, publish local state only if the same Player instance and generation still own the session. A stale heartbeat must never be able to renew or clear a newer lease. Define token creation, collision resistance, and recovery when the server loses the token.
Status: Static source finding; no source changes.

### DATA-003 — Reward transaction replay validates only transaction type, not the grant payload
Evidence: GrantRewardTransaction treats an existing transaction as a duplicate when `existing.Type == "Reward"`; it does not compare the existing record with the requested Currency, Experience, Stats, or CosmeticId. The transaction record stores only Type and AppliedAt. Reusing a transaction ID with a different reward payload therefore returns success without applying the new payload and without reporting a conflict.
Impact: A caller that accidentally reuses a transaction ID for a different outcome/policy can receive a successful-looking idempotent response even though the stored grant differs. This can conceal a RewardService policy drift or transaction-key collision. It complements the existing REWARD-001 concern that the match reward transaction identity is not bound to immutable outcome/policy data.
Design: Persist a canonical grant fingerprint or immutable normalized grant payload alongside each transaction ID. On replay, return duplicate success only when transaction type and payload fingerprint match exactly; otherwise return TransactionConflict. Canonicalization must sort stat keys and normalize optional zero/absent fields consistently. The fingerprint algorithm/version becomes part of the durable profile contract.
Status: Static source finding; no source changes.

### MON-003 — Purchase receipt replay validates ProductId but not the immutable grant definition
Evidence: GrantPurchase records `ProductId` and `GrantedAt` under PurchaseId. If a PurchaseId already exists, it rejects only a different ProductId. It does not compare the grant payload or catalog revision. A catalog definition changed for the same ProductId can therefore make a replay appear successful even though the original receipt was fulfilled under a different grant.
Impact: Product catalog edits, accidental reconfiguration, or grant-definition drift can be masked by idempotent receipt replay. The durable record proves the ProductId, but not what benefit was actually committed.
Design: Bind each receipt to a canonical immutable grant fingerprint and catalog version. Duplicate PurchaseId succeeds only when ProductId and fingerprint/version match. A mismatch must be a durable conflict surfaced for operator review, not silently accepted or re-granted. Keep the original grant record immutable; catalog changes apply only to new receipts.
Status: Static source finding; no source changes.

### DATA-004 — Profile ledger growth and schema normalization are not bounded
Evidence: normalizeProfile shallow-clones `OwnedCosmetics`, `EquippedCosmetics`, `RewardTransactions`, and `Receipts` without validating key/value schemas, cardinality, or encoded size. GrantRewardTransaction and GrantPurchase append transaction/receipt records indefinitely. The current schema has no retention, compaction, archival, or size budget policy.
Impact: Durable profile records can grow continuously and eventually approach DataStore size or serialization constraints. Shallow copies also allow malformed persisted nested values to pass normalization. Deleting idempotency records without a recovery/retention design could re-enable duplicate grants.
Design: Define explicit schema validators and cardinality/byte budgets for every map. Keep purchase receipts and reward idempotency records durable for at least the full replay/recovery horizon. If compaction is required, use an append-only or partitioned transaction ledger with a verifiable checkpoint/high-water mark and operator recovery path; never silently evict keys. Define migration behavior for legacy records and corruption quarantine before raising SCHEMA_VERSION.
Status: Static source finding; no source changes.

## Additional reconciliation notes
- PlayerProfileSessionService uses `_loading[userId]` as a boolean and its older-worker ownership race is already recorded as SESSION-002 in research document 19; this review does not duplicate it.
- MonetizationCatalog intentionally contains empty DeveloperProducts and GamePasses tables. Receipt infrastructure exists, but no product/pass is configured or operational.
- MonetizationService correctly returns NotProcessedYet for unknown products, absent players, unavailable profile sessions, and grant failures; it returns PurchaseGranted only after PlayerDataService reports success.
- WaitingRoomBootstrap starts profile sessions before accepting lobby adapter requests and registers one ProcessReceipt owner through MonetizationService.
- MatchBackend persists transfer records through UpdateAsync and intentionally preserves them on Destroy for reconciliation; runtime behavior remains unverified.

## Required design updates
1. PlayerDataService contract: unique lease token fencing across load, heartbeat renewal, release, reconnect, and shutdown.
2. PlayerDataService contract: transaction payload fingerprint and explicit conflict behavior.
3. MonetizationService contract: immutable receipt grant fingerprint/catalog version.
4. Profile schema design: map validation, bounded storage, retention, compaction, backup, and migration strategy.
5. Release gate: real Creator Hub product/pass IDs, approved catalog definitions, purchase UI, entitlement application, support/refund process, and operational receipt reconciliation remain prerequisites.

## Explicit non-claims
- No tests, Studio, runtime simulations, or human playtests were run.
- No game source code was changed.
- No gameplay or monetization behavior was implemented.
- No deployment or publishing occurred.
- V1 is not complete, operationally verified, or monetized.
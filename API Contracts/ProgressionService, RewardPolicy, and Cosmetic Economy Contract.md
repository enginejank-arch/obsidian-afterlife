# ProgressionService, RewardPolicy, and Cosmetic Economy Contract

Version: 1.0
Status: Proposed architecture — implementation not authorized
Related: [[Progression, Reward Policy, and Cosmetic Economy Architecture Review]], [[PlayerDataService - Lease Ownership and Profile Integrity Contract]], [[Reward Settlement and Profile Ledger Contract]], [[Monetization Catalog, Receipt, and Entitlement Contract]]

## 1. Ownership

- PlayerDataService: durable profile and lease authority.
- ProgressionService: XP, derived Level, stats, achievements, progression revision.
- RewardPolicy: versioned match reward calculation.
- RewardService: immutable settlement manifest and per-user grants.
- CosmeticCatalog: item definitions and slot compatibility.
- CosmeticService: equip/unequip authorization.
- MonetizationService: developer product receipts.
- EntitlementService: game-pass ownership and benefit projection.

## 2. Experience and level

Level is derived from total Experience using immutable LevelCurveRevision. XP and derived Level update atomically in the profile transaction. Curve migration is explicit and deterministic.

## 3. Reward manifest

Each match settlement records MatchId, outcome, snapshot revision/fingerprint, RewardPolicyRevision, exact per-user grant payload, and grant fingerprint. Retries never recalculate the grant.

## 4. Spend command

OperationId, PurposeType, PurposeId, CatalogRevision, Amount, FulfillmentFingerprint. Replays require exact identity/payload match. Currency deduction and purchased fulfillment are one coordinated durable operation or recoverable saga.

## 5. Cosmetic contract

CosmeticCatalog defines CosmeticId, CosmeticType, AllowedSlots, CompatibilityTags, OwnershipSource, CatalogRevision, and presentation metadata. Equip commands validate catalog and ownership. Cosmetics are presentation-only unless a separately approved policy says otherwise.

## 6. Stats and achievements

Server-owned events carry stable EventId and source revision. ProgressionService applies each event once. Client totals are never authoritative.

## 7. Current status

Experience and Level are stored, but Level is not updated by the current reward/purchase grant methods. RewardPolicy and CosmeticCatalog are absent/unapproved. MonetizationCatalog is empty. Design only.

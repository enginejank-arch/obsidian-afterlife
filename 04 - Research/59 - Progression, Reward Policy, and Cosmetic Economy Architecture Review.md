# Progression, Reward Policy, and Cosmetic Economy Architecture Review

Date: 2026-12-26
Wave: 42
Status: GitHub-only static source/design review
Reviewed source:
- PlayerDataService blob 39db028aaa85765a59c258b491f8d1ef3152cce1
- RewardService blob e0ff47e3291d6496f44963cdd706b6e1a11c5de7
- MonetizationCatalog blob 38c9c189dd198b6190bc68a8b7802328eb05a166
Related: [[Reward Settlement Identity and Player Profile Ledger Contract Review]], [[Monetization Catalog, Receipt Integrity, and Entitlement Architecture Review]], [[Survivor Inventory, Resource, Crafting, and Shelter Domain Architecture]], [[PlayerDataService - Lease Ownership and Profile Integrity Contract]]

## Executive summary

PlayerDataService already stores Currency, Experience, Level, progression stats, owned cosmetics, and equipped cosmetics. However, these fields are persistence primitives, not a complete progression system. RewardPolicy is missing; no progression curve or level derivation owner exists; reward grants increase Experience but do not update Level in the reviewed PlayerDataService source; and cosmetic ownership/equip rules are not backed by a versioned CosmeticCatalog.

Wave 42 defines the progression and cosmetic economy boundary and records source-specific gaps without inventing XP amounts, level curves, reward amounts, or paid products.

## 1. Source-backed baseline

- defaultProfile stores Currency=0, Experience=0, Level=1, approved Stats keys, OwnedCosmetics, EquippedCosmetics, RewardTransactions, and Receipts.
- GrantRewardTransaction adds Currency and Experience and may add Stats/cosmetic ownership. It does not calculate or update Level.
- GrantPurchase adds Currency/Experience/CosmeticId. It does not update Level.
- SpendCurrency deducts a numeric amount and stores a Spend record with Amount.
- EquipCosmetic checks only that the player owns the CosmeticId and accepts any nonempty slot string up to 32 characters.
- RewardService requires injected RewardPolicy, which is not currently approved/available.
- MonetizationCatalog is empty.
- No dedicated ProgressionService or CosmeticCatalog appears in the README source inventory.

## 2. Findings

### PROG-001 — Experience and Level are not connected by an authoritative progression owner

Evidence: PlayerDataService persists Experience and Level separately. GrantRewardTransaction and GrantPurchase increment Experience but do not update Level. No progression curve/service is present in the reviewed source inventory.

Impact: Experience can increase while Level remains unchanged. The persisted Level field is not guaranteed to represent the current XP total.

Design: ProgressionService owns a versioned LevelCurve and derives Level from total Experience through one deterministic calculation. Every XP mutation commits Experience and derived Level atomically in the same profile UpdateAsync transform, or stores a curve revision and migration path that makes derivation reproducible.

### PROG-002 — Reward policy has no approved formula or policy revision

Evidence: RewardService calls injected RewardPolicy:CalculateMatchReward, but the policy module is absent/unapproved. RewardService recalculates on retry and does not persist an immutable manifest.

Impact: Match rewards cannot be integrated, and future balance changes can produce different grants for the same MatchId unless settlement snapshots and policy revisions are immutable.

Design: RewardPolicy v1 defines base participation, role-specific outcome, verified objective contribution, rescue/escape contribution, caps, invalid-match behavior, and anti-farming rules. Every manifest records RewardPolicyRevision and exact grant fingerprint. Formula values remain owner decisions.

### PROG-003 — SpendCurrency idempotency is not bound to purchase purpose

Evidence: SpendCurrency replay checks transaction Type and Amount. It does not bind the transaction to an item, service, shop offer, recipe, or purpose identifier.

Impact: Reusing a transaction ID for a different purchase with the same amount can return duplicate success without proving the intended item/service was granted. Currency deduction and purchased entitlement can become disconnected.

Design: A spend command includes OperationId, PurposeType, PurposeId, CatalogRevision, exact amount, and payload fingerprint. The durable transaction must be linked to the exact purchase fulfillment or reservation. Same operation ID with changed purpose or payload conflicts.

### PROG-004 — Cosmetic equip slots and catalog validity are not constrained

Evidence: EquipCosmetic validates a nonempty slot string and that the cosmetic is owned. There is no catalog lookup for allowed slot, compatibility, cosmetic definition revision, or entitlement type.

Impact: Unknown slot names or incompatible cosmetics can be persisted. Client presentation and server gameplay systems may interpret the same CosmeticId differently.

Design: Versioned CosmeticCatalog defines CosmeticId, CosmeticType, AllowedSlots, CompatibilityTags, OwnershipSource, CatalogRevision, and presentation metadata. Equip validation checks exact catalog definition and slot compatibility inside the authoritative command.

### PROG-005 — Stats and achievements lack a canonical source-of-truth contract

Evidence: PlayerDataService accepts a fixed Stats allowlist, but no dedicated progression/achievement service defines which verified match events increment each stat, how duplicate events are prevented, or how stats relate to outcomes.

Impact: Multiple gameplay services could independently increment stats or grant XP for the same event. Achievements and leaderboards cannot be audited against one event identity.

Design: ProgressionService consumes signed/server-owned match event envelopes with stable EventId, MatchId, UserId, event type, source revision, and policy revision. One event is applied once. Stats/achievements are derived from validated event classes and never client-submitted totals.

### PROG-006 — Persistent progression and match-scoped rewards are not separated by a formal policy boundary

Evidence: PlayerDataService stores permanent profile values, while future inventory/resources/shelters are designed as match-scoped ephemeral state. No versioned transformation policy defines what match events become persistent profile rewards.

Impact: Future services may accidentally persist temporary resources/items or duplicate match inventory into permanent ownership.

Design: MatchSettlementManifest is the only approved bridge from match-scoped state to persistent progression. It converts verified match events into exact currency/XP/stat/cosmetic grants. Temporary inventory, resource nodes, shelter structures, and hazard effects never persist unless explicitly converted by a policy rule.

## 3. Proposed progression architecture

- ProgressionService — XP, LevelCurve, stats, achievements, progression revisions.
- RewardPolicy — versioned match reward formula and caps.
- CosmeticCatalog — immutable cosmetic definitions and allowed slots.
- CosmeticService — equip/unequip validation and safe projection.
- SpendService or PurchaseCoordinator — idempotent spend/purchase intent tied to exact fulfillment.
- PlayerDataService — durable profile transaction and lease authority.
- RewardService — immutable match settlement manifest and per-user grants.
- MonetizationService — platform receipt processing.
- EntitlementService — platform ownership and noncompetitive benefit projection.

## 4. Level curve contract

LevelCurve revision contains:
- CurveRevision.
- MaxLevel (owner decision).
- RequiredTotalExperienceByLevel.
- Overflow/cap behavior.
- Migration behavior when curve revision changes.
- Display rounding/formatting policy.

Level is a derived projection from total Experience. If a curve changes, the policy must define whether old XP preserves level, is recalculated, or receives a migration adjustment. No numeric curve is approved.

## 5. Reward policy dimensions

A future RewardPolicy should explicitly define:
- Participation eligibility.
- Survivor/Threat role.
- Match outcome.
- Verified objective participation.
- Rescue, escape, and survival contribution.
- Anti-AFK/AFK farming rules.
- Disconnect/rejoin eligibility.
- Draw and InvalidMatch handling.
- Per-match caps and duplicate-event behavior.
- Policy revision and immutable settlement snapshot.

Rewards must not encourage griefing, prolonging matches unnaturally, abandoning teammates, or pay-to-win purchases.

## 6. Cosmetic economy and monetization

- Cosmetics are presentation-only by default.
- CosmeticId must exist in a versioned catalog.
- Equip slots are explicit and compatible.
- Ownership sources distinguish earned, purchased, event, and entitlement.
- Purchase fulfillment records catalog revision and fingerprint.
- Game passes grant capabilities/entitlements, not hidden combat stats.
- No paid Survivor/Threat competitive advantage.
- No SKU, price, ID, or XP amount is approved here.

## 7. Migration and audit

- Progression formula revisions are versioned.
- XP/Level migration is deterministic and idempotent.
- Stats event IDs are retained for the approved replay horizon.
- Cosmetic catalog migration preserves unknown owned items in a safe legacy state rather than deleting them.
- Transaction conflicts are operator-visible.
- Every manual adjustment has an audited operation ID and reason.

## 8. Deferred owner decisions

- Level curve and maximum level.
- Currency and XP sources.
- Role/outcome reward weights and caps.
- Contribution measurement and anti-AFK policy.
- Draw/InvalidMatch reward policy.
- Achievement list and leaderboard scope.
- Cosmetic categories/slots and catalog.
- Paid product/pass benefit policy.
- Seasonal progression and resets, if any.

No balance values or progression formulas are approved by this document.

## 9. Explicit non-actions

No game source changed. No ProgressionService, RewardPolicy, CosmeticCatalog, purchase coordinator, or entitlement modules were implemented. No tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete and not monetized.

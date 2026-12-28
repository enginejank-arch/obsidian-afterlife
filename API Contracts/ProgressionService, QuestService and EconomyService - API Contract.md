# API Contract — ProgressionService, QuestService and EconomyService

**Document ID:** RS-API-PROG-ECON-001  
**Date:** 2026-12-27  
**Status:** Proposed contract; reconcile with existing service interfaces before implementation  
**Related:** [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]], [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Salvage Economy, Progression, Quests and Prestige]]

## 1. Ownership and authority

- PlayerDataService: sole writer of durable profile state, schema migration, serialization, profile leases and atomic transactions.
- MatchResultsService + RewardPolicy: MatchResultsService finalizes the immutable result and invokes the pure, versioned RewardPolicy to construct and persist the immutable RewardPlan through MatchResultsRepository. The plan pins reward/quest definition versions and contains server-authored participant facts and finalized UTC period keys.
- RewardService: delivery only. It claims persisted MatchResultsRepository GrantDeliveryLedger obligations and applies their immutable envelopes through PlayerDataService under the active profile lease. It does not calculate or recalculate rewards.
- ProgressionPolicy: pure, deterministic XP/level/prestige rules; no DataStore or Roblox Instance calls.
- ProgressionService: validates progression requests and delegates atomic profile mutations.
- QuestService: owns immutable quest definitions, period keys and progress/reward policy; delegates persistence to PlayerDataService.
- EconomyService: owns the Salvage wallet API, catalog validation and Salvage purchase orchestration; delegates all profile writes to PlayerDataService.
- MonetizationService: single ProcessReceipt owner for Developer Products; issues one copy per unique valid receipt through the existing durable grant interface.
- Client controllers: render committed snapshots and submit intent only.

No two services may own separate copies of the player wallet, level, quest claims or cosmetic ownership. No client is authoritative for any of these values.

## 2. Data contract

Recommended logical fields (final Luau table names must match the active code conventions):

| Field | Type | Invariant |
|---|---|---|
| Wallets.Salvage | integer | Non-negative safe integer |
| Progression.CurrentLevel | integer | Starts at 1; no designed cap |
| Progression.XPIntoLevel | integer | 0 <= value < XPRequired(CurrentLevel) |
| Progression.LifetimeXP | integer | Monotonic; never resets on Prestige |
| Progression.CareerLevel | integer | Monotonic; never resets on Prestige |
| Progression.PrestigeCount | integer | Monotonic; increments exactly once per valid request |
| Progression.RewardClaims | map | Idempotency marker for one-time milestones |
| Quests.DailyPeriodKey | string | Server-authored UTC date key |
| Quests.DailyProgress | map | Progress for versioned daily quest IDs |
| Quests.WeeklyPeriodKey | string | Server-authored ISO week key in UTC |
| Quests.WeeklyProgress | map | Progress for weekly quest IDs |
| Quests.ThreatSpecialistProgress | integer | Lifetime/persistent; does not reset weekly |
| Quests.ThreatSpecialistRewardCycles | integer | Number of completed 10-match reward cycles |

Copy inventory, match reservations and transfer escrow remain governed by the existing copy inventory/trade policy. Do not store cosmetic ownership in both OwnedCosmetics and CosmeticCopies after migration.

## 3. Standard response shape

Every service result should return a stable, typed outcome with no ambiguous nil success:

- Success: true/false.
- Code: stable machine-readable code such as Success, InvalidRequest, ProfileNotLoaded, PersistencePending, InsufficientSalvage, CatalogUnavailable, StaleCatalogVersion, AlreadyProcessed, TransactionConflict, NotEligible, PrestigeLocked, QuestPeriodExpired or SessionLost.
- Snapshot: only the minimal committed server snapshot needed by the client; omitted for failed/no-commit requests.
- RequestId/TransactionId: echoed only as a correlation value, never accepted as proof of commit.

The client must distinguish a persisted success from a pending/unknown commit and retry the same idempotency key when directed.

## 4. ProgressionPolicy / ProgressionService

Pure policy functions:
- RequiredXPForLevel(level: integer) -> integer.
- ApplyXP(currentProgression, xpDelta, rewardDefinitionVersion) -> newProgression, levelUps, milestoneRewards.
- GetLevelMilestoneReward(careerLevel) -> reward definition or nil.
- GetPrestigeMilestoneReward(prestigeCount) -> reward definition or nil.
- ValidatePrestige(progressSnapshot) -> boolean, stable reason code.
- BuildProgressionSnapshot(profile) -> safe client view.

Required rule:
XPRequired(L) = 150 + 3 × (L - 1) + floor(0.02 × (L - 1)²).

Prestige request:
- Input: RequestId, ClientSnapshotRevision (optional optimistic UI guard only).
- The client does not send level, XP, prestige count or reward.
- Server validates CurrentLevel >= 100 and the current profile lease.
- PlayerDataService atomically increments PrestigeCount by one, resets CurrentLevel/XPIntoLevel only, preserves CareerLevel/LifetimeXP/Salvage/inventory/quest lifetime contracts and inserts all newly due reward claims.
- A retry with the same RequestId cannot increment twice.

## 5. QuestService

Read APIs:
- GetQuestBoard(player) -> committed daily/weekly/long-contract snapshot.
- GetQuestBoardConfigVersion() -> version metadata.

Internal server-only APIs:
Pure policy helper:
- ResolvePeriodKeys(finalizedAtUnixUTC) -> dailyKey, weeklyKey.
- BuildQuestMutation(currentProfileSnapshot, immutableMatchEventEnvelope, questDefinitionVersion) -> deterministic profile mutation descriptor. This helper is invoked by the PlayerDataService-owned transaction handler while the user's existing FIFO mutation is active. It receives the current authoritative profile state and an immutable server-authored match event envelope; it never writes profile data itself.

There is no separate client-facing or match-runtime `OnFinalizedMatch` reward writer. Finalized match facts are pinned in the RewardPlan by MatchResultsService/RewardPolicy; RewardService later delivers the persisted envelope. This prevents a second quest path from racing or double-counting the same MatchId.

Do not expose a client API that accepts a QuestId plus arbitrary progress delta. The client may request a refreshed snapshot but cannot report objective completion. Quest progress, completion, rewards and claim markers must commit together.

## 6. EconomyService

Read APIs:
- GetShopSnapshot(player, catalogVersion) -> listings, SalvageBalance, current copy counts, display price references and availability reasons.
- GetWalletSnapshot(player) -> SalvageBalance and committed profile revision.

Write intent:
- PurchaseCosmeticWithSalvage(player, cosmeticId, catalogVersion, requestId).

Validation:
1. Validate Player instance, profile loaded, session lease and request shape/rate limit.
2. Resolve CosmeticId and price from the server-owned active catalog version.
3. Verify listing is enabled and both purchase routes are approved.
4. Verify price is a positive integer equal to ApprovedDefaultRobuxPrice ×100.
5. Verify sufficient Salvage and copy-inventory capacity/validity.
6. Create stable transaction fingerprint covering UserId, RequestId, CosmeticId, CatalogVersion, GrantDefinitionVersion and SalvagePrice.
7. PlayerDataService performs one atomic mutation: if new RequestId, subtract Salvage, add one available copy, store transaction ledger row and update revision. If same matching RequestId, return its prior committed outcome; if same RequestId with different fingerprint, return TransactionConflict.
8. After commit, emit one server-side economy sink event and return the committed snapshot.

The client never sends SalvagePrice, RobuxPrice, balance, quantity or grant payload. Quantity is always one per successful purchase request; repeated new RequestIds allow repeated copies.

## 7. Developer Product receipt boundary

- Exactly one server-owned ProcessReceipt callback per server process.
- Validate the receipt's UserId, ProductId and receipt state.
- Resolve immutable ProductId -> ProductKey -> CosmeticId -> GrantDefinitionVersion from the server catalog.
- Persist exactly one copy for each unique PurchaseId; do not block because the player already has copies.
- Return the Roblox purchase acknowledgement only after the durable copy grant is known successful.
- Duplicate receipt replay is idempotent.
- Never use PromptProductPurchaseFinished as receipt authority.
- Do not route Salvage purchases through MarketplaceService.

## 8. Match reward input contract

For quest evaluation, Match XP means direct XP credited by finalized match reward envelopes before any quest-completion XP is applied. Quest XP bonuses and milestone XP do not count toward Match XP quest thresholds.

MatchResultsService finalizes the server-authored result and invokes the pure, versioned RewardPolicy. Its immutable per-participant RewardPlan input contains:
- MatchId, ResultVersion, FinalizedAtUTC and ValidityState.
- UserId, assigned role, eligible seconds and active-role seconds from the locked participant roster.
- Bounded server-authoritative contribution facts produced by approved role systems.
- MapId and ThreatId for analytics/context only, not as mandatory daily quest eligibility filters.
- Authoritative UTC daily and weekly period keys and pinned RewardDefinitionVersion / QuestDefinitionVersion.

RewardPolicy calculates the direct match XP/Salvage deltas and stores the immutable event facts needed for quest progression in the RewardPlan. MatchResultsRepository persists Result + RewardPlan + GrantDeliveryLedger + ReturnLedger as the canonical per-MatchId aggregate. RewardService only claims and delivers the persisted GrantDeliveryLedger envelopes through PlayerDataService under the active profile lease; it never calculates or recalculates the plan.

Within the serialized PlayerDataService grant transaction, the registered pure ProgressionPolicy and QuestService policy helpers apply match XP, Salvage, level transitions, quest progress, quest completions and automatic quest XP/Salvage rewards against the current authoritative profile revision. The profile delta, MatchId grant marker, quest period progress and all due reward-claim markers commit as one idempotent profile mutation. A matching replay returns AlreadyApplied; a changed fingerprint or definition version returns Conflict. Invalid result state, missing participant proof or conflicting version grants nothing and is surfaced for reconciliation.

## 9. Remote security contract

Allowed client intent examples:
- RequestShopSnapshot
- RequestQuestBoardSnapshot
- RequestProgressionSnapshot
- PurchaseCosmeticWithSalvage(CosmeticId, CatalogVersion, RequestId)
- RequestPrestige(RequestId)

Each request must be validated by the server for types, length, rate, permissions, profile state and current context. Do not accept arbitrary UserId, price, balance, XP, level, reward amount, quest progress, role, match result, receipt status or inventory count from the client.

A remote request is an intent, not a grant. Roblox's client-server boundary guidance is binding.

## 10. Analytics contract

After durable commit, emit:
- Salvage sources as Gameplay for match, level and quest earnings.
- Salvage sinks as Shop for CosmeticId purchase.
- IAP only for the actual Roblox Developer Product route, using actual receipt details.
- Custom events for shop route selection, daily/weekly quest completion, level-up, prestige, inventory equip, death-loss, trade and copy recovery.

Analytics failure never reverses a committed game transaction. Studio uses a test/mock sink; real Roblox economy/custom analytics are verified in a published private test.
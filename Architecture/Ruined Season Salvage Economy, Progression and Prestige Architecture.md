# Ruined Season — Salvage Economy, Progression and Prestige Architecture

**Document ID:** RS-PROG-ECON-ARCH-001  
**Date:** 2026-12-27  
**Status:** Owner-directed system policy and proposed balance baseline; source implementation and live tuning pending  
**Authority:** OD-072 and OD-073 in [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]]  
**Related:** [[Architecture/Ruined Season Shop and Monetization Architecture]], [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]], [[Design/Progression/Ruined Season Daily and Weekly Quest Board Specification]], [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Salvage Economy, Progression, Quests and Prestige]]

## 1. Player promise

Ruined Season uses one earned, non-premium currency called **Salvage**. Players earn it by participating in matches, levelling and completing daily/weekly quests. Every cosmetic in the approved cosmetic shop has two independent acquisition routes:

1. **Buy with Robux:** prompt the mapped repeatable Developer Product. The Roblox receipt handler grants one cosmetic copy after a durable, idempotent receipt commit.
2. **Buy with Salvage:** spend the player's earned Salvage through the game's server-authoritative shop transaction. The same CosmeticId receives one copy after the debit and inventory grant commit atomically.

A Developer Product is still a Robux purchase. Salvage is not a payment method accepted by MarketplaceService and must not be passed to PromptProductPurchase. The Salvage route is a separate in-experience economy transaction that grants the same copy.

Salvage is the only in-game currency in this design. It is not purchased with Robux, is not a premium currency, cannot be converted to Robux or real value, cannot be gifted or traded, and is not included in cosmetic copy trades.

## 2. Cosmetic price rule — 100:1 reference

The proposed Salvage price is exactly:

**SalvagePrice = ApprovedDefaultRobuxPrice × 100**

All 114 rows in the SKU crosswalk now have a derived Salvage price. The proposed ranges are 29–99 Robux and 2,900–9,900 Salvage.

| Category | Rows | Default Robux total | Salvage total |
|---|---:|---:|---:|
| Survivor outfits | 32 | 1,768 R$ | 176,800 |
| Threat cosmetics / presentations | 30 | 2,520 R$ | 252,000 |
| Lobby emotes | 27 | 1,733 R$ | 173,300 |
| Profile banners | 25 | 1,065 R$ | 106,500 |
| **All mapped rows** | **114** | **7,086 R$** | **708,600** |

The total is the sum of one listed copy of every mapped SKU. It is not a revenue forecast or a promise that all 114 rows are approved for launch. The nine extension concepts remain proposed/unselected; original missing placeholder keys 10 and 104 remain unresolved; key 69 remains sourced as ##; key 1 retains source alias name.

### Price-source rules

- ApprovedDefaultRobuxPrice is a versioned server-owned catalog field, not a client input.
- If Roblox Price Optimization or regional pricing changes the Robux price shown to a user, the Robux button displays the current user-specific platform price. The Salvage price remains anchored to the approved default Robux price for that catalog version.
- Do not multiply a per-user regional/optimized price to compute Salvage. Otherwise the same cosmetic would have different earned-currency prices by player.
- Repricing requires a catalog version change, a reviewed Salvage price, analytics review and release approval. Do not mutate a live grant definition or reinterpret an outstanding receipt.
- A missing/default Robux reference price, unverified SKU, mismatched Creator Hub listing or unsupported product type hides both purchase buttons for that row.

## 3. Salvage sources and initial rate limits

The numbers below are proposed V1 tuning values, not measured outcomes. They are intentionally weighted toward quest completion. Match time and level-ups provide a slow baseline; quests create the dependable weekly income.

| Source | Initial grant | Guardrail |
|---|---:|---|
| Valid finalized match | 15 Salvage | Maximum 10 match grants per UTC day (150/day); any role/map |
| Qualified live-match time | 5 Salvage per 5 minutes | Maximum 40/day; only active-role time in a live MatchPlace; awarded from the finalized match record |
| Career-level increase | 25 Salvage per level gained | Once per CareerLevel transition; no regrant on reconnect/replay |
| Each daily quest | 100 Salvage | Three daily quests; 300 if all three completed |
| Daily completion bonus | 150 Salvage | Award once after all three daily quests; 450 total daily quest maximum |
| Each standard weekly quest | 250 Salvage | Complete any 3 of 4 to earn the weekly completion bonus |
| Weekly completion bonus | 600 Salvage | One award per weekly period; 1,350 minimum for three quests, 1,600 if all four are completed |
| Threat specialist long contract | 800 Salvage | Optional lifetime contract; every 10 finalized Threat assignments; progress does not expire |

**No idle lobby income.** Time-based Salvage accrues only while assigned to an active match role, not while in the Junction, waiting in a queue, spectating, viewing menus or sitting in a paused/closed match. It is capped and settled from the server's finalized match summary. Do not require a specific role action every five minutes: that would penalize legitimate hiding, stealth, listening, defensive or environmental play. The cap keeps match-time grants supplemental rather than the dominant source.

Match, time and quest payouts are issued only for valid, server-finalized match participation. A client timer, client-reported time, client quest counter or client-submitted result cannot grant currency. No XP or Salvage is awarded for purchasing, gifting, trading, equipping or losing a cosmetic.

### Currency sink and transfer rule

The initial primary Salvage sink is the cosmetic shop. A Salvage purchase debits the wallet and grants exactly one cosmetic copy in a single durable profile transaction. Salvage balances never move between players. Gifts/trades transfer cosmetic copies only, preserving OD-070/OD-071. No paid Salvage packs, currency exchange, loot boxes, random rewards or gameplay-power sinks are introduced.

## 4. Match XP and leveling curve

### XP award policy

The first tuning baseline for a valid finalized match is:

| XP component | Grant |
|---|---:|
| Eligible match participation | 80 XP |
| Valid role-normalized contribution score | 0–60 XP |
| Valid finalized result | 20 XP |
| Qualified live-match time | 5 XP per 5 minutes, maximum 20 XP |
| **Maximum from one match** | **180 XP** |

The same top-level reward opportunity applies to Survivors and the assigned Threat. Contribution scoring must map approved server-authoritative events from both roles into a common bounded score. It must not be a kill counter, damage race or win-only reward. A valid draw still receives the valid-result component; InvalidMatch receives no grant. Disconnect handling uses the immutable match participant summary and the approved eligibility rule, not a client claim.

### XP requirement

For a player currently at cycle level L:

**XPRequired(L) = 150 + 3 × (L - 1) + floor(0.02 × (L - 1)²)**

- Current cycle level starts at 1.
- XP requirements increase gradually and have no designed level cap.
- The total of the first 99 level transitions (Level 1 to Level 100) is **35,729 XP**.
- Example thresholds: Level 1 → 150 XP; Level 25 → 233 XP; Level 50 → 345 XP; Level 75 → 481 XP; Level 99 → 636 XP; Level 100 → 643 XP.
- Apply XP in whole-number units. Validate finite values, non-negative deltas, safe integer bounds and overflow before committing.
- XP is granted from finalized match rewards and durable quest rewards. No Robux purchase, Salvage spend or paid item grants XP.

These figures target a multi-week first-prestige journey for a regularly active player. They are initial hypotheses; live tuning must use match XP distributions, session lengths, daily/weekly quest completion and mature retention cohorts.

## 5. Career level, optional prestige and permanent flex

Keep two distinct level concepts:

- **CurrentLevel:** the level within the current prestige cycle. It starts at 1 and can exceed 100 indefinitely if the player chooses not to prestige.
- **CareerLevel:** a monotonic lifetime count of levels earned. It never decreases or resets, including when the player prestiges. This is the permanent flex number.

At CurrentLevel >= 100, expose **Prestige** as an optional action. The game never auto-prestiges or forces a reset. If the player declines, they keep levelling past 100. If they choose Prestige:

1. The server verifies the profile lease, current level >= 100, pending-reward/transaction state, no duplicate request and the prestige reward state.
2. One atomic profile mutation increments PrestigeCount by exactly one.
3. CurrentLevel returns to 1 and current-cycle XP resets to zero.
4. CareerLevel, LifetimeXP, Salvage, cosmetic inventory, equipped persistent items, trade history, quest lifetime contracts and already-unlocked prestige rewards remain unchanged.
5. The server grants the one-time account-bound rewards for the newly reached PrestigeCount.
6. The server returns an authoritative progression snapshot. The client never writes a level or prestige number.

One prestige action grants one PrestigeCount. Level 150 without prestiging does not award 1.5 prestiges or multiple prestige milestone rewards. After that player chooses Prestige once, they must progress through a new cycle before another prestige.

### Milestone rewards

Career milestones are one-time account-bound presentation unlocks keyed to **CareerLevel**, not CurrentLevel. A milestone is granted only the first time the monotonic CareerLevel reaches its threshold; prestiging cannot grant it again.

| CareerLevel first reached | Reward |
|---|---|
| Reach CareerLevel 25 | Profile insignia: **The First Watch** |
| Reach CareerLevel 50 | Profile title: **Night Carrier** |
| Reach CareerLevel 75 | Profile frame: **Ashglass** |
| Reach CareerLevel 100 | Profile title: **The Hundredth Watch**; Prestige becomes available when CurrentLevel >= 100 |

Prestige-rank rewards:

| Prestige reached | Reward |
|---:|---|
| 1 | Lobby nameplate crest: **First Ash** |
| 2 | Profile banner: **Long Vigil** |
| 3 | Profile frame: **Black Signal** |
| 5 | Lobby nameplate trim: **Cinderline** |
| 10 | Title and profile crest: **Afterlight** |
| 15 | Nameplate crest: **Deep Watch** |
| 20 | Profile frame: **No Safe Season** |
| 25 / 50 / 100 | Distinct higher-tier crest treatments; no gameplay advantage |

Prestige rewards are earned, account-bound presentation unlocks. They are not Developer Product copies, are not transferable, are not consumed on death, and do not alter combat, match selection, role assignment, hitboxes, map access or rewards. Any visual effect must remain subtle and pass mobile, low-graphics and role-readability QA.

## 6. Daily and weekly quests

The complete quest board and exact objectives are in [[Design/Progression/Ruined Season Daily and Weekly Quest Board Specification]]. For its 250 / 2,500 XP objectives, **Match XP** means direct XP from finalized match reward envelopes before quest-reward XP; XP from quest bonuses and milestone grants is excluded. This avoids circular quest completion.

- Daily quests are short, map-neutral and role-neutral. The player does not have to be assigned Survivor or Threat, select a particular map, win, play a particular character or use a particular mechanic.
- Weekly core quests are harder, but the player chooses any 3 of 4 broad objectives. None requires a particular role or map.
- The requested 10-Threat-match example is a long-form optional specialist contract with progress carried across weekly resets. It is not a mandatory weekly gate. The current canonical match design has exactly one Threat in a 2–12 player match; current source config still contains provisional population values and a fairness-based role assignment. A time-limited 10-Threat weekly task would be highly variable and could require very different match counts depending on roster size and assignment history.
- There are no login streaks, missed-day penalties, forced catch-up purchases, or unclaimed reward expiries. Completed quest rewards are automatically committed and acknowledged by the server.
- Daily and weekly period keys use UTC consistently. The board communicates its next reset in the player's local display while the server owns the UTC boundary.

## 7. Persistent data and service ownership

PlayerDataService remains the only writer of durable player profiles. It owns profile leases, schema migration, per-user serialization, atomic UpdateAsync mutations and committed snapshots. Economy, progression and quest modules may validate policies and calculate pure values, but they must not mutate profile tables directly.

Recommended profile v3 shape (field names are a proposal to reconcile with the actual v2 branch; do not deploy this schema without migration review):

- Wallets.Salvage: non-negative safe integer.
- Progression.CurrentLevel, Progression.XPIntoLevel, Progression.LifetimeXP, Progression.CareerLevel, Progression.PrestigeCount, Progression.RewardClaims.
- Quests.DailyPeriodKey, Quests.DailyProgress, Quests.DailyClaims, Quests.WeeklyPeriodKey, Quests.WeeklyProgress, Quests.WeeklyClaims, Quests.ThreatSpecialistProgress, Quests.ThreatSpecialistRewardCycles.
- Copy-aware cosmetic inventory remains governed by [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]]. Do not create a second ownership representation.

Current inspected game branch feature/ruined-season-junction-shop-area-sync is schema v2. It has Currency, Experience, Level, OwnedCosmetics and EquippedCosmetics; it does not yet have Salvage wallets, a prestige model or a quest model. The actual PlayerDataService already has profile leases and a per-user mutation queue. The new schema migration must preserve all balances, XP, levels, receipts, reward transactions, equipped items, reservations and session fencing. Audit every legacy receipt/ProductId before converting Boolean ownership to copy quantities; do not infer copies from a Boolean alone.

### Atomic mutations

- Robux receipt: existing singleton MonetizationService/ProcessReceipt flow; exactly one copy for every new, valid PurchaseId; retry-safe durable receipt grant.
- Salvage purchase: one atomic mutation checks catalog version, active listing, ownership compatibility, sufficient balance and RequestId idempotency; debit Salvage and increment the CosmeticId copy count together.
- Match reward: MatchResultsService finalizes the immutable match result and invokes pure, versioned RewardPolicy to create RewardPlan. MatchResultsRepository durably stores Result + RewardPlan + GrantDeliveryLedger + ReturnLedger. RewardService only delivers persisted grant obligations through PlayerDataService; it never calculates/recalculates rewards. The PlayerDataService transaction applies direct match XP/Salvage/stats and the deterministic QuestService mutation from the pinned event envelope exactly once.
- Quest completion: reward state and currency/XP grant commit in the same profile transaction, keyed by QuestPeriodKey/QuestId/RewardDefinitionVersion.
- Level-up: process every level transition deterministically, persist resulting CareerLevel and one-time rewards in the same transaction.
- Prestige: update PrestigeCount, reset cycle state and insert milestone rewards atomically.
- No separate SpendCurrency() followed by GrantCosmetic() calls. A crash between those calls would destroy currency without granting the item.

Roblox DataStore UpdateAsync callbacks cannot yield. Avoid network requests, task waits, remote calls, analytics calls or side effects in the callback. Pre-validate immutable inputs, keep the callback deterministic, commit the profile operation, then emit analytics outside the callback.

## 8. Analytics, economy health and rollout

Instrument server-authoritative economy and progression events:
- Salvage source by category: Match, QualifiedMatchTime, LevelUp, DailyQuest, WeeklyQuest, ThreatSpecialist.
- Salvage sink by SKU, category and acquisition route.
- Robux cosmetic receipt grant by ProductId/CosmeticId/actual paid Robux.
- Current Salvage wallet balance distribution and average balance.
- EarnedSalvageSpent, RobuxCopiesGranted, CosmeticCopiesAcquired, CosmeticCopiesConsumedOnDeath, TradeCopiesTransferred, DailyQuestCompletion, WeeklyQuestCompletion, PrestigeReached.
- Level-up distribution, time to Level 25/50/75/100, first-prestige time, prestige adoption, CareerLevel percentiles, and share of players who continue above Level 100 without prestiging.
- D1/D7/D30 retention, play days, match completion, first-session bounce and role split by new/returning players. Do not infer retention from visits, CCU or playtime alone.

Use Roblox AnalyticsService.LogEconomyEvent for server-side currency sources and sinks in published experiences, and custom events for progression/quest funnel details. Roblox documents that economy/custom events cannot be sent from Studio; Studio QA must use a local test sink/mocked analytics interface, followed by a published private test before production measurement.

Launch in configuration-controlled stages: disabled schema migration in a test place; then progression with synthetic reward policy; then quest tracking; then Salvage currency grants; then Salvage shop purchases; then verified Robux products; then trade/death-loss integration; finally owner-approved release. Keep CommerceEnabled = false and active catalog tables empty until the pre-existing commerce gates and these new profile/economy tests pass.

## 9. Non-negotiable invariants

1. Salvage cannot be bought, traded, gifted, cashed out or converted to Robux.
2. Salvage and Robux are two independent routes to one CosmeticId copy, never two grants for one user action.
3. A Robux receipt grants once per unique PurchaseId; a separate new purchase grants one additional copy.
4. A Salvage purchase atomically debits and grants exactly one copy, or does neither.
5. Cosmetic duplication is allowed; there is no AlreadyOwned restriction.
6. Daily quests never require a specific role, map, win, character or playstyle.
7. Standard weekly completion never requires a specific role; the Threat specialist contract is optional and persistent.
8. Prestige is opt-in, increments once, resets only current-cycle state and never reduces CareerLevel.
9. Earned rewards and completed quests survive reconnects and server shutdowns.
10. Client-submitted values never authoritatively set Salvage, XP, level, prestige, quest progress, rewards, catalog price or ownership.
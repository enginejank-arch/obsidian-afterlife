# Ruined Season — Progression, Economy and Quest Balance Simulation and Adversarial Review

**Document ID:** RS-PROG-REVIEW-001  
**Date:** 2026-12-27  
**Status:** Two-pass design review complete; numbers are proposed tuning baselines, not live observations  
**Related:** [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]], [[Design/Progression/Ruined Season Daily and Weekly Quest Board Specification]], [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]]

## 1. First-pass review — expected player loop

### Price arithmetic

The crosswalk contains 114 unique mapped rows. Every row now uses:

**SalvagePrice = ProposedDefaultRobuxPrice × 100**

| Metric | Result |
|---|---:|
| SKU rows | 114 |
| Minimum default Robux price | 29 R$ |
| Maximum default Robux price | 99 R$ |
| Minimum Salvage price | 2,900 |
| Maximum Salvage price | 9,900 |
| Sum of default Robux prices | 7,086 R$ |
| Sum of Salvage prices | 708,600 |

Category reconciliation:
- Survivor outfits: 32 rows, 1,768 R$, 176,800 Salvage.
- Threat cosmetics: 30 rows, 2,520 R$, 252,000 Salvage.
- Lobby emotes: 27 rows, 1,733 R$, 173,300 Salvage.
- Profile banners: 25 rows, 1,065 R$, 106,500 Salvage.

The arithmetic was recalculated from every row, not estimated from the category ranges. Nine extension concepts remain proposals, not accepted production items.

### Level curve

**XPRequired(L) = 150 + 3 × (L - 1) + floor(0.02 × (L - 1)²)**

The first 99 transitions require 35,729 XP to move from Level 1 to Level 100. The requirement is 150 XP at Level 1 and 643 XP at Level 100. There is no design cap. CareerLevel is monotonic even if CurrentLevel resets during Prestige.

### Reward-rate scenarios (planning, not telemetry)

Assumptions for modelling:
- Average valid match XP: 150 XP (actual grant range depends on the server-authoritative participation and contribution record).
- Daily quest set: 450 Salvage and 280 XP when all three are completed.
- Weekly board: 1,350 Salvage and 850 XP when any three of four objectives are completed; all four produce 1,600 Salvage and 1,000 XP.
- Match completion: 15 Salvage per valid match, maximum 10/day.
- Qualified time: 5 Salvage per 5 live-match minutes, maximum 40/day.
- Level-up: 25 Salvage per level.

Illustrative player patterns:
| Pattern | Weekly activity assumption | Approx. Salvage before specialist contract | XP direction |
|---|---|---:|---|
| Quest-light | 6 valid matches over 3 days; daily/weekly tasks mostly missed | About 250–450 | Slow; several months if this is the only weekly pattern |
| Regular | 3 matches/day on 5 days; daily set on those days; three weekly objectives | About 4,300–4,700 | Approximately 7–8 weeks to first Level 100 under the 150 XP/match planning average |
| Frequent | 3 matches/day every day; daily set; all four weekly objectives | About 5,500–6,000 | Approximately 5–6 weeks to first Level 100 under the planning average |
| Heavy | 5 matches/day; daily set; all four weekly objectives; match/time caps apply | About 6,000–7,000 | Approximately 4–5 weeks to first Level 100 under the planning average |

These are transparent rate scenarios, not promises and not measured player behaviour. Actual results depend on match duration, contribution distributions, task completion rates, player role assignment and the number of eligible match results. The most important early tuning question is whether the 100× Salvage prices create a satisfying replacement cadence without making the daily quest board feel compulsory.

## 2. Second-pass hostile review — defects found and mitigations

| Failure mode | Why it is dangerous | Required mitigation / final disposition |
|---|---|---|
| Treating Salvage as a Roblox Developer Product payment type | Marketplace Developer Products are Robux purchases; soft currency purchases are a separate game transaction | Keep the Robux receipt route and Salvage purchase route separate; both grant one copy of the same CosmeticId |
| Client controls price, wallet or reward amount | Exploitable remote boundary | Send only CosmeticId, catalog version and request ID; server resolves price and balance |
| Debit then grant in separate calls | Crash can permanently remove Salvage without granting the item | One atomic profile transaction for debit + AvailableCounts increment + idempotency marker |
| Repeat purchase blocked by OwnedCosmetics == true | Conflicts with the owner-approved copy economy | Replace boolean semantics with copy quantities and receipt-derived grants |
| Duplicate result/quest event | Replayed match result can duplicate Salvage, XP or claims | Idempotency keyed by MatchId/UserId/RewardDefinitionVersion and QuestPeriodKey/QuestId |
| Daily tasks require a particular role, map or win | Role fairness and map voting make completion dependent on queue luck | All dailies role-neutral/map-neutral; no win, escape or specific Threat identity requirement |
| Ten Threat matches made mandatory in one week | Role assignment currently selects one Threat per 2–12 player match; player-level assignment rate varies | Persistent optional specialist contract; not part of standard weekly completion |
| Playtime drip becomes AFK farming | Idle rewards can inflate supply and reward non-play | No lobby/queue rewards; active MatchPlace time only, capped at 40/day and settled from the final match record |
| Overly strict per-interval activity detector | Legitimate hiding, listening, stealth and defensive play can be misclassified as AFK | Do not require repeated ability/objective actions; use low cap and qualified role-time definition |
| Daily streaks create obligation or penalize absences | Converts short goals into pressure rather than useful guidance | No login streak, no missed-day multiplier/penalty, no paid catch-up |
| Prestige erases the player's flex number | Contradicts infinite level display request | CareerLevel and LifetimeXP never reset; only CurrentLevel/current-cycle XP reset |
| Level 100 automatically prestiges | Removes player choice | Explicit, opt-in confirmation; no automatic reset |
| High-level numeric overflow | Infinite level is bounded by practical numeric/storage representation | Safe integer checks, bounded profile sizes, versioned migration and controlled fail-closed overflow |
| Prestige rewards are duplicate-granted | Replayed level or prestige operation creates repeated entitlements | Unique RewardId + reward version + atomic claim marker |
| Prestige reward is lost on death or traded | Milestone reward becomes frustrating and ambiguous | Prestige rewards are account-bound, persistent presentation unlocks |
| DataStore callback yields or performs analytics | Roblox UpdateAsync callbacks cannot yield; retries can repeat side effects | Pure deterministic callback; emit analytics after durable commit |
| Quest period rolls over while a match reward retries | Same result might be assigned to two daily/weekly periods | Stamp finalized UTC period keys once in immutable result; process idempotently |
| UI shows stale balance or false completion | Client predicts success before durable grant | Refresh from committed snapshot; show Pending / Retrying separately |
| UI forces players into menus or popups | Interrupts match and increases friction | Quest toast only after results; persistent optional menu; no focus-stealing panels |
| Shop uses one price for both acquisition routes | Regional/optimized Robux prices differ from the default anchor | Display player-specific live Robux price; keep Salvage price fixed to approved default price ×100 |

## 3. Final design decisions after two passes

1. Use Salvage as the only earned soft currency; do not add a premium currency.
2. Keep the 100:1 price reference and all 114 row-level Salvage values.
3. Keep daily quests simple and role/map neutral.
4. Keep weekly core completion flexible (any 3 of 4).
5. Keep the 10-Threat-match challenge optional and persistent across weeks.
6. Keep playtime income small and capped; quests must remain the dominant predictable Salvage source.
7. Let players continue beyond Level 100 without prestiging.
8. Preserve CareerLevel and LifetimeXP through every prestige.
9. Make level/prestige rewards bound, cosmetic-only and persistent.
10. Do not edit live game data, Creator Hub prices or ProductIds in a design-only pass.

## 4. Release test matrix

### Economy and purchase
- Concurrent Salvage purchase and Developer Product receipt for the same CosmeticId.
- Two concurrent Salvage purchases with the same RequestId.
- Same RequestId with a changed CosmeticId/price fingerprint must fail with conflict.
- Insufficient balance leaves both balance and inventory unchanged.
- DataStore timeout after commit resolves by replaying the same transaction ID without double debit/grant.
- Catalog version change between snapshot and purchase rejects stale price safely.
- User-specific regional/optimized Robux price displays correctly while Salvage price remains stable.

### Progression and prestige
- XP added around a level threshold crosses exactly one or several levels with all rewards granted exactly once.
- XP replay, reconnect and match replay cannot duplicate level-up Salvage or milestone unlocks.
- Level 100 exposes Prestige but does not invoke it automatically.
- Declining Prestige preserves all current values.
- Prestige commits exactly +1, resets CurrentLevel only, and preserves CareerLevel, LifetimeXP, Salvage and inventory.
- Level 150 followed by Prestige grants one prestige, not multiple skipped prestiges.
- Reaching Prestige 1/2/3/5/10/15/20/25/50/100 grants only the exact milestone reward once.
- Large numeric values, NaN, infinities, negative XP and overflow are rejected.

### Quest and match rewards
- Daily quests advance from either role and every approved map.
- Weekly standard reward is achievable without being assigned Threat.
- The Threat specialist persists across UTC weekly reset.
- A match result arriving during reset uses its immutable finalized UTC period.
- Duplicate result and contribution events do not duplicate progress or rewards.
- InvalidMatch and spectators receive no match reward.
- Legitimate low-action stealth/hiding play is not blanket-disqualified from the capped time stipend.

### UI / platform
- No quest or level toast covers threat telegraphs, objectives, mobile controls or result decisions.
- Shop displays Robux and Salvage routes with separate labels and accurate current balance/price.
- Touch, gamepad and keyboard/mouse navigation work with stable focus order.
- Narrow aspect ratio, safe areas, text scaling and low graphics are reviewed.
- Published private test verifies real Roblox Analytics events; Studio uses a mock/test sink.

## 5. Truth boundary

No private Ruined Season telemetry has been supplied. No price, quest reward rate, time-to-prestige or retention lift in this document is a measured result. The figures are testable starting values. Source implementation, profile migration, two-client Studio tests, published-private analytics verification and owner release approval remain pending.
# Ruined Season — Daily and Weekly Quest Board Specification

**Document ID:** RS-QUEST-DESIGN-001  
**Date:** 2026-12-27  
**Status:** Owner-directed quest policy and proposed V1 tuning; implementation pending  
**Authority:** OD-073 in [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]]  
**Related:** [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]], [[Research/2026-12-27 Ruined Season Progression, Soft Currency and Quest Systems Research Delta]], [[Design/Client/Ruined Season UI Design System and Screen Concepts]]

## 1. Design principles

Quests give players short, medium and long-term goals without dictating how they must play Ruined Season.

**Daily quests are universal.** No daily objective may require a specific role, map, Threat identity, Survivor build, weapon, ability, win, escape, friend, party, purchase or cosmetic. A player assigned Threat and a player assigned Survivor must be able to progress the same daily board by playing normally.

**Weekly quests are flexible.** The player completes any 3 of 4 standard objectives. They are harder and reward more, but remain role-neutral and map-neutral. Role-specific mastery is optional and never blocks the main weekly payout.

No login streak, missed-day penalty, forced catch-up purchase, randomized paid reward or unclaimed-reward expiry is used.

## 2. Daily board

Reset: every UTC calendar day at 00:00. The UI shows the next reset in the player's local time, but only the server's UTC period key determines progress.

Each daily objective grants **100 Salvage + 60 XP**. Completing all three grants an additional **150 Salvage + 100 XP**. Maximum daily quest payout: **450 Salvage + 280 XP**.

| Quest ID | Display title | Server-authoritative requirement | Restrictions |
|---|---|---|---|
| DAILY_MATCH_01 | Clock In | Complete 1 valid match | Any map, either role |
| DAILY_XP_01 | Leave a Mark | Earn 250 Match XP | XP from any valid match, either role |
| DAILY_TIME_01 | Stay in the Field | Accumulate 15 eligible live-match minutes | Any map, either role |

**Match XP definition:** for the 250 / 2,500 XP quest objectives, Match XP means the direct XP credited by a finalized match reward envelope before applying any quest-completion XP bonuses. XP granted by daily/weekly quest rewards, milestone grants or other non-match sources does not count toward these two objectives. This prevents a quest reward from recursively completing or advancing its own XP objective.

All three may progress during the same normal match session. Do not force three separate sessions. If a match is interrupted, only finalized eligible match summaries contribute. A player does not need to win or survive to count a match if the match result contains a valid participation record.

## 3. Weekly board

Reset: Monday 00:00 UTC. Progress is stored against a server-authored WeeklyPeriodKey.

Complete **any 3 of 4** standard weekly objectives. Each completed objective grants **250 Salvage + 150 XP**. Completing any three additionally grants **600 Salvage + 400 XP**. Completing the fourth objective grants its own 250 Salvage + 150 XP, so the full-board maximum is **1,600 Salvage + 1,000 XP**.

| Quest ID | Display title | Requirement | Restrictions |
|---|---|---|---|
| WEEKLY_MATCH_01 | Long Haul | Complete 8 valid matches | Any map, either role |
| WEEKLY_XP_01 | Seasoned Operator | Earn 2,500 Match XP | Any valid match, either role |
| WEEKLY_TIME_01 | Hours in the Dark | Accumulate 120 eligible live-match minutes | Any map, either role |
| WEEKLY_CONTRIB_01 | Make It Count | Record 12 approved contribution events | Events from either role's approved action map |

The contribution event map must be authored from real gameplay systems and mapped to approved server event IDs for both roles. Example categories in this document are candidate mapping guidance, not permission to invent event types. Do not activate WEEKLY_CONTRIB_01 until the source action map and tests prove valid Survivor and Threat events. Until then, hide/disable this weekly card and keep the other three objectives available; do not silently replace it with an easier objective. Do not use raw client RemoteEvent counts, damage spam, emote spam or repeated no-op interactions.

Quest objectives are deliberately overlapping. Players can complete matches, earn XP, accumulate time and contribute during the same core loop. No quest should ask the player to throw a match, avoid a teammate, delay an objective, take damage, stay idle, or use a particular paid cosmetic.

## 4. Threat specialist contract — the 10-match challenge

**Contract:** THREAT_SPECIALIST_10 — complete 10 valid matches while assigned the Threat role.

This is displayed in the Weekly tab under **Long Contracts**, but it is not a time-limited standard weekly requirement:
- Progress persists across daily and weekly resets until completed.
- It does not count toward or block the standard 3-of-4 weekly completion.
- Every 10 completed Threat assignments grants 800 Salvage and 400 XP.
- The first completed cycle also unlocks the account-bound profile title **The Other Side**. The title is one-time; the 10-match reward cycle may repeat.
- It counts only finalized server role assignments and completed/eligible match records. Client role claims do not count.

Rationale: the approved match model has 2–12 participants and exactly one Threat Controller. Current source configuration still contains provisional population values and the source role service performs fairness-based assignment rather than allowing unrestricted Threat selection. A time-limited 10-Threat weekly task would be easy or exceptionally difficult depending on lobby size, queue population and assignment history. Preserve the challenge as a long-form mastery objective until live role-assignment telemetry proves a fair weekly target or matchmaking gains a validated role-preference path.

If a future weekly rotation adds role-specific challenges, they must be optional bonus contracts, must not block the core weekly reward, and must be checked against actual assignment probability and completion data.

## 5. Reward and persistence semantics

- Quest definitions are versioned and server-owned.
- QuestId, PeriodKey, RewardDefinitionVersion and originating MatchId form idempotency keys.
- Daily/weekly progress advances only from immutable finalized match summaries and server-owned progression results.
- Quest progress, completion state, Salvage/XP reward and reward claim marker commit atomically through PlayerDataService.
- Completed rewards auto-credit. No player can lose a completed reward because they left the match, changed place or did not press a claim button.
- A duplicate/replayed match result does not increment progress or grant reward twice.
- On period rollover, incomplete progress expires from the active board without resetting the wallet, CareerLevel, PrestigeCount, lifetime contracts, cosmetic inventory or historical reward ledger.
- A period transition and a match reward arriving at the boundary must be ordered deterministically. The server stamps the result with its authoritative finalized timestamp and period keys; the profile transaction resolves the correct period exactly once.
- Retain bounded claim/replay protection. Do not store an unbounded event per action in the profile.

## 6. UI state contract

Each quest card has:
- Title and one-line objective.
- Explicit progress current / target.
- Reward +100 Salvage • +60 XP or weekly equivalent.
- State: In progress, Completed, Reward credited, or Unavailable with a server-supplied reason.
- No confusing claim button when rewards are automatic.
- Reset time displayed locally, with an accessibility-friendly textual date/time in addition to any countdown.
- One progress animation at a time; no stacked full-screen pop-ups.

At the end of a match, use a compact result summary to show match XP, Salvage and quest progress. Do not overlay live threat telegraphs, objective prompts or match HUD with quest cards. A player can open the Quest Board from persistent lobby navigation at any time.

## 7. Test acceptance

- The same daily board is completable by a Survivor-only sample and by a Threat-only sample.
- Every map in the approved five-map set is accepted; no map is required.
- A draw counts as a valid completed match; InvalidMatch does not.
- A disconnect follows the finalized participant-summary eligibility rule; the client cannot set it.
- Duplicate result delivery does not double-count match, XP, time, contribution or quest completion.
- UTC daily/weekly rollover during a server restart, reconnect, match completion and profile retry is deterministic.
- The 10-Threat contract persists across weekly resets and never blocks core weekly completion.
- Quest reward + Salvage + XP + claim marker are atomic and retry-safe.
- Mobile, gamepad and keyboard navigation can inspect progress and dismiss progress feedback without focus loss.
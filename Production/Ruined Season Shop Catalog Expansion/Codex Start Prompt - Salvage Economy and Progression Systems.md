# Codex Start Prompt — Salvage Economy and Progression Systems

Use this as the first Codex task after GitHub and Roblox Studio MCP are connected.

## Mission

Implement the Ruined Season Salvage economy, dual-route repeatable cosmetic acquisition, match XP, daily/weekly quests, optional Prestige, infinite CareerLevel display, and clean Shop/Quest/Progression/Locker UI exactly against the linked Afterlife vault specifications.

This is implementation work in the actual Roblox game repository and connected Studio place. It is not permission to change Creator Hub products, prices, place settings, live player data, or production release state.

## Read these sources before making any code change

1. Owner authority: [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]] — read OD-070 through OD-073 in full.
2. Core rules: [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]].
3. Quest definitions and reward values: [[Design/Progression/Ruined Season Daily and Weekly Quest Board Specification]].
4. Implementation contract: [[API Contracts/ProgressionService, QuestService and EconomyService - API Contract]].
5. Full build sequence and acceptance criteria: [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Salvage Economy, Progression, Quests and Prestige]].
6. Two-pass review and test matrix: [[Production/Ruined Season Shop Catalog Expansion/Progression, Economy and Quest Balance Simulation and Adversarial Review]].
7. UI requirements: [[Design/Client/Ruined Season Progression HUD, Quest Board and Dual-Route Shop UI]] and [[Design/Client/Ruined Season UI Design System and Screen Concepts]].
8. Cosmetic copy/trade/death-loss rules: [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]] and [[Production/Ruined Season Shop Catalog Expansion/Friend Trade and Gift UX State Machine]].
9. SKU mapping: [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]].
10. Research: [[Research/2026-12-27 Ruined Season Progression, Soft Currency and Quest Systems Research Delta]], [[Research/2026-12-27 AI Coding Reliability and Roblox Studio MCP Execution Protocol]], [[Research/2026-12-26 Player Retention Evidence Atlas and Ruined Season Measurement Plan]], [[Research/Retention Data Dictionary and Instrumentation Blueprint]].

## First action: prove workspace truth

- Use the connected GitHub integration to inspect enginejank-arch/Afterlife, every relevant branch, open PR and latest commit.
- Inspect the actual local Roblox Studio MCP tool inventory and exact schemas. Do not guess tool names, arguments or Studio session identifiers.
- Connect to the intended experience and place, record the exact Studio session identifier, then inspect the live DataModel and server/client output.
- Inspect the complete Rojo project mapping, existing modules/remotes/UI and profile DataStore schema.
- The last inspected source baseline was branch feature/ruined-season-junction-shop-area-sync, schema v2. This may have changed. Treat it as a reference, not as guaranteed current truth.
- The docs vault branch production/ruined-season-progression-economy is not the Roblox source branch.
- If the actual Studio place, source branch, DataStore namespace or profile schema is unclear, stop before mutation and report the precise discrepancy.

## Binding design rules

- There is one non-premium earned currency: Salvage.
- Cosmetic purchase has two independent routes to one copy: Robux via the mapped repeatable Developer Product receipt, or Salvage via an atomic game-economy purchase. Do not describe or implement Salvage as a MarketplaceService Developer Product payment.
- Salvage price = approved default Robux price ×100. Do not compute it from a personalized regional Robux price.
- Salvage sources: match completion 15 (max 10/day), qualified live-match time 5/5 minutes (max 40/day), 25 per CareerLevel transition, daily quests, weekly quests and the optional long Threat specialist contract.
- Dailies are role/map-neutral: finish one match, earn 250 Match XP, accumulate 15 eligible live-match minutes. Each gives 100 Salvage +60 XP; full set gives 150 Salvage +100 XP.
- Weekly core: complete any 3 of 4 universal challenges (8 matches, 2,500 XP, 120 eligible minutes, 12 approved contributions). Each gives 250 Salvage +150 XP; completion bonus 600 Salvage +400 XP.
- 10 completed Threat matches is a persistent optional long contract; it does not reset weekly and does not gate the main weekly payout.
- XPRequired(L) = 150 + 3×(L-1) + floor(0.02×(L-1)^2). Match XP max 180 under the specified policy.
- CurrentLevel may pass 100 infinitely if the player does not prestige. Prestige at Level 100+ is opt-in. On Prestige, CurrentLevel/current-cycle XP reset; CareerLevel and LifetimeXP never decrease.
- Level and Prestige rewards are account-bound profile/lobby presentation. They are not purchased copy inventory, not tradeable, and not consumed on death.
- Preserve OD-070 copy quantities, OD-071 passive trade invites and mutual five-second confirmation, friends/policy checks, reservations, death-loss and recovery.
- CommerceEnabled stays false and MonetizationCatalog remains empty until Creator Hub verification, all runtime tests and explicit owner release approval.

## Work order

1. Reconnaissance and discrepancy report.
2. Schema migration design and dry-run fixture; preserve all existing balances, XP, levels, receipts, reward transactions, leases, equipped items and trade state.
3. ProgressionPolicy pure math and exhaustive unit tests.
4. MatchResult reward integration using immutable finalized participant summaries.
5. Daily/weekly QuestService with UTC periods and exactly-once grants.
6. EconomyService and atomic Salvage purchase; preserve the single ProcessReceipt owner for Robux.
7. Optional Prestige transaction and milestone reward grants.
8. Lobby progression strip, player nameplates/profile, Quest Board, dual-route Shop, copy-aware Locker.
9. Integration tests, fault injection, two-client Studio tests, UI/device review and private published analytics verification.

Do not parallelize edits to shared services or profile schema. Parallel work may begin only after interfaces and file ownership are frozen; assign disjoint modules and integrate through one reviewer.

## Hard implementation constraints

- PlayerDataService is the only persistent profile writer.
- No client can submit wallet, price, XP, level, CareerLevel, PrestigeCount, quest progress, match results, copy counts or receipt claims.
- Salvage purchase debits currency and grants one copy in one atomic profile mutation. Never split those writes.
- All grants are idempotent: receipt PurchaseId, match reward transaction, quest period/ID and purchase RequestId.
- DataStore UpdateAsync callbacks are deterministic and non-yielding. Do not call remotes, MarketplaceService, analytics, task.wait or other side effects inside them.
- Do not use client prompt completion as purchase proof. Only ProcessReceipt grants Robux-purchased copies.
- Use immutable result summaries for XP, Salvage, quests and role assignment history.
- Do not invent missing objective/contribution events. If the real systems do not expose them, implement the universal match/XP/time quests and block contribution quest activation until the event map exists.
- No forced shop/menu open, no modal during matches, no login streaks, no required Threat weekly assignment and no unverified catalog row.

## Definition of done

A phase is not complete because a module, remote or UI frame exists. Each phase requires:
- exact branch/commit and files changed;
- API contract review;
- tests actually run with results;
- Studio server/client output and screenshots where relevant;
- idempotency, concurrency and failure tests;
- migration dry-run evidence and rollback notes;
- unresolved blockers and a clear list of things not implemented.

Do not claim live Creator Hub configuration, published analytics, profile migration, trade/death-loss integration or zero defects without actual evidence.
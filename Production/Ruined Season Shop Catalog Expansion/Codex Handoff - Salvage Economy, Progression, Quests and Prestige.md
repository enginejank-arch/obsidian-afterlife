# Codex Handoff — Salvage Economy, Progression, Quests and Prestige

**Document ID:** RS-CODEX-PROG-ECON-001  
**Date:** 2026-12-27  
**Status:** Implementation-ready specification; implementation not yet started  
**Target source repository:** enginejank-arch/Afterlife  
**Target documentation repository:** enginejank-arch/obsidian-afterlife  
**Related:** [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]], [[Design/Progression/Ruined Season Daily and Weekly Quest Board Specification]], [[Production/Ruined Season Shop Catalog Expansion/Progression, Economy and Quest Balance Simulation and Adversarial Review]], [[Production/Ruined Season Shop Catalog Expansion/Codex Start Prompt - Salvage Economy and Progression Systems]]

## 1. Mission

Implement the owner-approved Salvage dual-purchase economy, copy-aware item inventory integration, server-authoritative match XP, daily and weekly quests, optional prestige, infinite CareerLevel display, and clean Shop/Quests/Progression/Locker UI.

The goal is a tested, inspectable Roblox implementation, not just files that compile. Preserve existing Afterlife service boundaries and all OD-070/OD-071 copy, trading, death-loss and passive-invite decisions.

Do not change Creator Hub prices, create products, activate commerce or deploy to production as part of this handoff.

## 2. Source repository reconnaissance — exact known baseline

Inspected source repo: enginejank-arch/Afterlife  
Inspected working branch: feature/ruined-season-junction-shop-area-sync

Known source state on that branch:
- PlayerDataService uses profile schema v2, a per-user serialized mutation queue, profile leases and session fencing.
- The v2 profile includes Currency, Experience, Level, OwnedCosmetics, EquippedCosmetics, RewardTransactions, Receipts and SessionLock.
- MonetizationService owns the ProcessReceipt flow and validates versioned purchase grants.
- Developer Product cosmetic grants still set Boolean ownership; they need to become one-copy grants.
- ShopService's purchase/ownership flow is built around Pass mapping and the Boolean OwnedCosmetics shape. There is no Salvage purchase route.
- MonetizationCatalog has CommerceEnabled false and empty DeveloperProducts/GamePasses tables.
- CosmeticCatalog contains 18 internal Draft planning entries; these are not a production-ready 114-row catalog.
- ShopController has an existing UI shell, but not the requested dual-price copy economy.
- There is no implemented PrestigeService, QuestService, Salvage wallet, CareerLevel system or daily/weekly quest board.
- RewardService exists, but the final RewardPolicy and complete MatchPlace runtime path are not proven integrated.
- README states the game is not production-ready V1 and several match systems remain incomplete.

**Branch rule:** this is the last inspected baseline, not permission to assume it is still the current branch. Before edits, inspect repository branches/PRs, current Studio DataModel, Rojo mapping and the connected MCP session. If the actual working branch or source schema differs, stop and update the implementation plan and migration notes before editing.

## 3. Dependency order — do not skip phases

### Phase 0 — workspace truth

1. Confirm GitHub repo, active branch, latest commit and open PR.
2. Confirm Roblox Studio MCP is connected to the intended AFTERLIFE experience and correct place; retain the exact returned Studio session identifier for all later actions.
3. Inspect the entire relevant DataModel, ServerScriptService, ReplicatedStorage, StarterPlayer, StarterGui, existing remotes, module dependencies and Rojo project mappings.
4. Compare the real source to this vault contract and record discrepancies.
5. Confirm test place/DataStore namespace is isolated from production. Never enable Studio API access against live production data.

### Phase 1 — profile schema and atomic transaction foundation

Implement the next explicit schema version after v2. The exact version number must be chosen only after inspecting the current branch.

Recommended logical profile fields:
- Wallets.Salvage: integer, non-negative.
- Progression.CurrentLevel, Progression.XPIntoLevel, Progression.LifetimeXP, Progression.CareerLevel, Progression.PrestigeCount, Progression.RewardClaims.
- Quests.DailyPeriodKey, Quests.DailyProgress, Quests.DailyClaims, Quests.WeeklyPeriodKey, Quests.WeeklyProgress, Quests.WeeklyClaims, Quests.ThreatSpecialistProgress, Quests.ThreatSpecialistRewardCycles.
- Cosmetic copy counts/reservations/escrow stay within the canonical copy inventory model. Do not create another ownership table.
- Any legacy fields required for migration and reconciliation remain available until the migration verifier approves their retirement.

Migration requirements:
1. Preserve the exact v2 Currency balance. Map to Salvage only after verifying legacy currency semantics; never zero, round down, silently reset or issue an unapproved conversion.
2. Preserve the exact v2 Experience and Level values. The inspected source does not establish a fully implemented historical XP threshold curve. Do not invent one to recalculate past levels. Preserve legacy values; initialize the new XP-into-level state by an explicit, documented rule and keep an audit marker.
3. Preserve all Receipts and RewardTransactions. Do not recreate, delete or re-acknowledge receipts during schema normalization.
4. Reconcile each true OwnedCosmetics entry with unique, verifiable receipt ProductIds and grant history before converting it to copy quantities. If receipt evidence is incomplete/ambiguous, preserve the legacy entitlement in a MigrationReview state; do not delete or duplicate it.
5. Preserve EquippedCosmetics and assign an unambiguous CopyId only when a copy is proven available. If not, keep the equipped legacy mapping and gate death consumption/trading until reconciled.
6. Preserve profile lease, Revision, LastUpdatedAt, session fencing and serialized mutation behavior.
7. Test migration from clean v2, populated v2, duplicate receipt replay, unknown ProductId, corrupt field, lease loss and DataStore retry. Include rollback procedure and profile backups/test fixtures.

Do not perform a one-time mass live migration in this phase. Produce a dry-run report and reconcile it before any live migration.

### Phase 2 — pure progression and reward policy

Implement a pure policy module for:
- XPRequired(CurrentLevel).
- Applying whole-number XP without losing overflow or level transitions.
- Deterministic multi-level advancement if one match/quest reward crosses more than one threshold.
- CareerLevel increments exactly once per level transition.
- 25 Salvage level-up reward per CareerLevel transition.
- First-career level milestone rewards at 25/50/75/100.
- Optional Prestige validation and milestone reward resolution.
- Safe integer/finite/non-negative checks.

Target formula:
XPRequired(L) = 150 + 3 × (L - 1) + floor(0.02 × (L - 1)²).

Do not let a client choose XP amount, current level, career level, PrestigeCount, reward ID or threshold.

### Phase 3 — finalized match rewards

MatchResultsService owns immutable result finalization. During that finalization, it invokes the pure, versioned RewardPolicy to calculate the immutable RewardPlan and commits Result + RewardPlan + GrantDeliveryLedger + ReturnLedger through MatchResultsRepository. RewardService is delivery-only: it claims persisted GrantDeliveryLedger entries and applies their immutable grant envelopes through PlayerDataService under the active profile lease. It must not calculate or recalculate rewards. Before implementation, inspect the active MatchResultsService/MatchResultsRepository composition and do not assume the proposed runtime is already integrated.

Initial match XP policy:
- 80 XP for eligible match participation.
- 0–60 XP for approved role-normalized server contributions.
- 20 XP for a valid finalized result.
- 5 XP per five qualified live-match minutes, capped at 20 XP.
- Total cap 180 XP per valid match.

Salvage match rewards:
- 15 for an eligible finalized match, maximum 10 per UTC day.
- 5 per 5 qualified live-match minutes, maximum 40 per UTC day.
- A player is rewarded according to the finalized participant summary and match validity, not local timers.
- Do not require a win or role-specific action for the base participation component.
- Do not pay for lobby, queue, spectator or paused match time.

Generate a deterministic immutable per-participant reward envelope from the finalized result, MatchId, UserId and pinned RewardDefinitionVersion / QuestDefinitionVersion. The finalized event envelope must carry server-authored contribution facts and authoritative UTC daily/weekly period keys. Persist the full MatchResultsRepository aggregate before delivery. RewardService only delivers persisted obligations. The PlayerDataService transaction then applies direct match XP/Salvage and the deterministic quest mutation against the current profile revision. Duplicate/replayed result handling must be idempotent.

### Phase 4 — daily/weekly quest service

Implement the exact definitions and values in the quest board document. For the 250 / 2,500 XP objectives, Match XP means direct XP credited by finalized match reward envelopes before quest-completion bonus XP; XP from quests or milestone grants does not count toward those thresholds.
- Daily: one valid match; earn 250 Match XP; accumulate 15 eligible live-match minutes. Each gives 100 Salvage +60 XP; all three add 150 Salvage +100 XP.
- Weekly: any three of four universal challenges — 8 matches, 2,500 Match XP, 120 eligible match minutes, 12 approved contribution events. Each gives 250 Salvage +150 XP; completion adds 600 Salvage +400 XP; finishing the fourth grants its own reward too.
- Threat specialist: 10 finalized Threat assignments, persistent across weekly periods; optional, never blocks standard weekly completion.

QuestService supplies pure, versioned quest policy helpers to the PlayerDataService-owned transaction path; it does not create a parallel match-reward writer. The MatchResultsService/RewardPolicy-pinned envelope is the sole source of finalized match facts. Within the one PlayerDataService grant transaction, apply match XP/Salvage, quest progress/completions, all due Salvage/XP rewards and the MatchId/quest claim markers atomically against the current profile revision. Use the envelope's authoritative UTC daily and Monday-UTC weekly period keys. Auto-credit completed rewards so disconnects cannot forfeit rewards.

The contribution event map must be authored from actual server systems for both roles. If those systems do not exist, keep Make It Count inactive and implement only the match-count, XP and time objectives; do not invent fake contribution events.

### Phase 5 — EconomyService and two acquisition routes

EconomyService owns the Salvage wallet API and shop purchase validation. PlayerDataService remains the only profile writer.

Robux route:
- Continue one singleton ProcessReceipt handler for all Developer Products.
- Verify receipt UserId, ProductId, status, mapped ProductKey, catalog version and grant fingerprint.
- Every new valid PurchaseId adds exactly one cosmetic copy; replaying the same PurchaseId adds none.
- Keep receipt handling separate from UI prompt completion. PromptProductPurchaseFinished is not proof of purchase.

Salvage route:
- Client sends only CosmeticId, CatalogVersion and a unique RequestId.
- Server resolves active listing, SalvagePrice and grant definition from the versioned catalog.
- One atomic PlayerDataService transaction validates balance, debits Salvage, adds exactly one available copy, and records the RequestId/fingerprint.
- Insufficient funds, disabled listing, stale catalog version or duplicate conflicting RequestId changes nothing.
- The operation must be retry-safe after timeout or unknown commit result.
- Do not call SpendCurrency and GrantCosmetic as two independent writes.

For every SKU:
SalvagePrice = ApprovedDefaultRobuxPrice × 100.
Robux UI price is the current platform price for the current user. Salvage price uses the approved default reference, not the player's personalized/regional Robux price. Hide purchase actions for unverified/unapproved IDs. Nine extension concepts remain proposals and cannot be listed because they appear in the reconciliation file.

### Phase 6 — Prestige

Prestige is an optional user-initiated lobby action when CurrentLevel >= 100:
- The server processes exactly one prestige per request.
- CurrentLevel -> 1; current-cycle XP -> 0.
- PrestigeCount increments by exactly 1.
- CareerLevel, LifetimeXP, Salvage, inventory, quest lifetime contract and existing unlocks are preserved.
- Milestone reward and prestige count commit atomically.
- A player can decline Prestige and keep levelling to 101, 200, 1,000 or beyond.
- A player at Level 150 who prestiges gets one prestige, not multiple.
- Prestige milestone rewards are account-bound profile/lobby presentation, persistent through death, non-tradeable and no gameplay advantage.

### Phase 7 — UI, HUD and lobby integration

Build against [[Design/Client/Ruined Season UI Design System and Screen Concepts]] and the new Progression/Quest section:
- Compact Salvage balance and career progression in lobby navigation.
- Player lobby nameplate: display name, Prestige badge/PrestigeCount and CareerLevel as the visible permanent flex value. Show CurrentLevel and XP in the player's own progression panel; do not make CareerLevel optional or profile-only.
- Profile: CareerLevel, PrestigeCount, CurrentLevel, XP progress, unlocked milestone presentation and selected title/frame.
- Quest Board: Daily / Weekly / Long Contracts tabs, precise progress, reward amount and reset time.
- Shop: separate Buy with Salvage and Buy with Robux actions; visible wallet, current inventory quantity and clear confirmation state.
- Inventory: quantity per CosmeticId plus equipped/reserved/trade-escrow states. No single Owned/Not Owned Boolean.
- Result panel: match XP, Salvage, quest progress and level-up milestone in one clean summary.

Never open a forced full screen modal for quest progress, level-up or invitation notifications. No shop, quest or progression pop-up may interrupt an active match, threat telegraph, objective interaction or result choice. Use non-blocking toasts and optional panels.

### Phase 8 — verification and rollout

Run the test matrix in [[Production/Ruined Season Shop Catalog Expansion/Progression, Economy and Quest Balance Simulation and Adversarial Review]]. Add unit, service integration, two-client, multi-server/reconnect, DataStore fault-injection and visual/device tests.

At minimum:
- One Robux receipt / one copy; same receipt replay / zero additional copies; new receipt / +1 copy.
- Salvage purchase debit and grant are atomic; no balance loss on failure.
- Match reward and quest progress are exactly-once under replay and disconnect.
- Daily/weekly rollover during match finalization is deterministic.
- Survivor and Threat can progress the same daily tasks.
- Standard weekly completion does not require a Threat assignment.
- Threat contract progress survives reset.
- Level 100 offers optional Prestige; declining preserves level; prestige resets only cycle state.
- CareerLevel never decreases.
- All milestone rewards are exactly-once, account-bound and unaffected by death.
- Existing death-loss/trade reservation remains correct for copy items and does not consume profile-only rewards.
- Mobile/touch, gamepad and keyboard/mouse focus order and safe areas pass.

Keep CommerceEnabled false and active product catalogs empty until product verification, grant definitions, all tests and owner release authorization are complete.

## 4. Codex reporting format

For each phase, report:
1. Exact branch/commit and Studio place/session identity used.
2. Files created/changed and why.
3. Contracts/API changes.
4. Tests actually run with exact pass/fail counts.
5. Screenshots or Studio output for UI/runtime verification.
6. Data migration dry-run evidence.
7. Unresolved blockers and explicit non-claims.

Never report a feature as implemented because a prompt, stub, module name, UI mock-up or untested script exists.
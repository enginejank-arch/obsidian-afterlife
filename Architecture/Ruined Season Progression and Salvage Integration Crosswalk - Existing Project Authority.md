# Ruined Season — Progression and Salvage Integration Crosswalk

**Document ID:** RS-INTEGRATION-PROG-001  
**Date:** 2026-12-27  
**Status:** Integration guide; proposed new systems, existing project contracts remain authoritative for shared runtime boundaries  
**Scope:** Connect Salvage, XP, CareerLevel, Prestige and quests to the already-defined Ruined Season match, profile, reward, monetization, inventory and UI architecture.

## 1. Why this document exists

This is the bridge between the new progression/economy workstream and the existing Project 001 architecture. It explains where each new responsibility fits, which existing service remains authoritative, and which proposed module is allowed to calculate or request a mutation.

Read this with:
- [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]]
- [[API Contracts/ProgressionService, QuestService and EconomyService - API Contract]]
- [[API Contracts/PlayerDataService - API Contract]]
- [[API Contracts/RewardService - API Contract]]
- [[API Contracts/MatchResults and ReturnToHub - API Contract]]
- [[API Contracts/EconomyService and ReceiptHandler - API Contract]]
- [[Design/Progression/Ruined Season Daily and Weekly Quest Board Specification]]
- [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Salvage Economy, Progression, Quests and Prestige]]

## 2. Existing Project 001 authority is retained

The new feature does not replace or fork the existing project architecture.

| Concern | Existing/canonical authority | New feature relationship |
|---|---|---|
| Match phase and terminal outcome | MatchService | No new outcome authority. |
| Immutable match result | MatchResultsService | Finalizes result and participant evidence. |
| Match reward calculation | Pure RewardPolicy invoked by MatchResultsService | Calculates version-pinned match XP/Salvage reward plan; RewardService does not calculate. |
| Durable result and reward obligations | MatchResultsRepository | Stores Result, RewardPlan, GrantDeliveryLedger and ReturnLedger in the existing per-MatchId aggregate. |
| Match reward delivery | RewardService | Delivers persisted grant envelopes only. |
| Persistent profile | PlayerDataService | Sole writer for Salvage, XP, levels, prestige, quests, cosmetics and receipt/reward markers. |
| Robux Developer Product receipt | Existing MonetizationService singleton / MarketplaceService.ProcessReceipt | Remains the one Robux receipt owner; one copy per unique durable PurchaseId. |
| Earned Salvage purchase | EconomyService (proposed) | Separate server transaction through PlayerDataService; never a MarketplaceService purchase. |
| XP and level rules | ProgressionPolicy (proposed pure policy) / ProgressionService (orchestration) | Adds deterministic level transitions and opt-in Prestige without creating a second profile writer. |
| Quest definitions and progress policy | QuestService (proposed) | Pure versioned policies; progress is committed through PlayerDataService using finalized event facts. |
| Cosmetic copy lifecycle | Existing copy-aware inventory/shop/trade/death-loss contracts | Salvage purchase grants the same CosmeticId copy type; no alternate ownership or death-loss rules. |
| Client presentation | Existing Ruined Season Client Experience and Shop Experience authorities | New HUD/quest/dual-route screens are extensions of the current UI language, not a replacement. |

## 3. Canonical match-to-progression flow

Use this ownership sequence. Do not move calculation into delivery or create a parallel quest writer.

1. MatchService remains the sole authority for match phase and terminal outcome.
2. MatchResultsService validates and freezes the result and the locked participant summaries.
3. During finalization, MatchResultsService invokes the pure, versioned RewardPolicy. The policy calculates the immutable match reward plan and pins its RewardDefinitionVersion and QuestDefinitionVersion.
4. The plan carries finalized server-authored participant facts, including eligible role time, approved contribution facts and the authoritative UTC daily/weekly period keys. It is persisted with the result and grant-delivery obligations in MatchResultsRepository.
5. RewardService claims only persisted GrantDeliveryLedger obligations. It does not accept a mutable MatchService snapshot, recalculate XP/Salvage or create quest progress itself.
6. RewardService applies each immutable grant envelope through PlayerDataService under the active profile lease and the existing per-user FIFO mutation queue.
7. Within that one profile transaction, the registered pure ProgressionPolicy and QuestService helpers calculate the resulting level/quest changes against the current authoritative profile state. The profile mutation commits direct match XP/Salvage, level transitions, quest progress, quest rewards and idempotency/claim markers together.
8. RewardService marks the aggregate grant Applied only after PlayerDataService durably confirms the matching GrantId and payload fingerprint. Uncertain results remain Pending/Unavailable and are reconciled; they are not paid twice.

**Important boundary:** Match XP used by the 250/2,500 XP quest objectives is only the direct XP credited by finalized match rewards, before quest-reward XP. Quest bonus XP can advance the player's level, but it does not count toward its own or another Match XP objective.

If quest evaluation cannot safely run inside the serialized profile transaction, stop and revise the contract before implementation. Do not add a second profile writer for finalized matches or update quest progress from client events.

## 4. Two separate cosmetic acquisition paths

### Robux path

Client requests the normal Roblox Developer Product prompt for the server-mapped listing. The existing single MonetizationService receipt owner validates ProductId/PurchaseId and applies the grant using the existing durable profile transaction path. A successful new PurchaseId grants one additional copy; replay of the same PurchaseId cannot grant again.

Do not register a second ProcessReceipt callback for the new economy. Do not treat prompt completion as a receipt.

### Salvage path

Client sends only CosmeticId, CatalogVersion and RequestId to the server. EconomyService loads the server-owned listing and price, validates the profile lease and balance, and delegates one atomic PlayerDataService transaction that debits Salvage, grants one copy and stores the request/fingerprint marker.

The two routes grant the same repeatable CosmeticId copy but are independent transactions. Salvage is not passed to MarketplaceService, does not create a PurchaseId and cannot be transferred, gifted or converted to Robux.

After a Salvage purchase, the copy enters the existing inventory lifecycle. It does not bypass copy reservation, trade escrow, equip state, death-loss or recovery rules.

## 5. Profile and migration compatibility

The source audit previously inspected feature/ruined-season-junction-shop-area-sync as a schema-v2 baseline. That snapshot included legacy Currency, Experience, Level, Boolean OwnedCosmetics, EquippedCosmetics, RewardTransactions, Receipts and SessionLock, with a PlayerDataService lease and per-user mutation queue.

This is a historical baseline, not proof of the currently checked-out source. Before coding, Codex must re-check:
- Active game repository branch and open PRs.
- Current PlayerDataService schema and exact legacy fields.
- Current receipt and reward grant formats.
- Current MatchResultsService/MatchResultsRepository/RewardService composition and bootstrap injection.
- Rojo mapping and the actual Roblox Studio DataModel.

The next schema version must be selected only after that inspection. Preserve existing Currency balances, Experience/Level state, every receipt/reward transaction, equipped items, profile leases and session fencing. Never infer cosmetic copy quantities from a Boolean OwnedCosmetics flag. Copy quantities require reliable receipt/grant provenance; ambiguous legacy entitlements remain preserved and unresolved for support review.

PlayerDataService remains the only durable profile writer. No new service may call DataStoreService directly for player profile keys or keep a separately authoritative copy of balances, levels, claims or cosmetic ownership.

## 6. Quest compatibility and release gating

- Daily board: valid match, 250 Match XP, 15 eligible live-match minutes. Role-neutral and map-neutral.
- Weekly board: any 3 of 4 standard objectives. Do not force a Threat assignment or a particular map.
- The 10-finalized-Threat-match contract is persistent and optional; it never blocks the standard weekly payout.
- Make It Count must remain disabled until real server-authoritative Survivor and Threat contribution event IDs are mapped and validated. Candidate examples are not permission to fabricate events.
- Period boundaries are server-authored UTC keys pinned to the finalized match event. A delivery retry must not silently move a completed match into another quest period.
- Quest reward, Salvage/XP changes, progress and claim marker commit in the same PlayerDataService transaction. UI toasts and result panels are projections of committed state, never grant sources.

## 7. Client experience fit

The new progression HUD, Quest Board and dual-route Shop specification extends existing Ruined Season client experience design. It should reuse current navigation, typography, panels, focus/input rules, safe-area behavior and screen-state conventions.

The client may request shop/quest/progression snapshots, request a Salvage purchase, or request Prestige. It may not submit currency price/balance, quantity, XP delta, level, prestige count, quest progress, role, match result, receipt status or reward claim. A Prestige button is an intent; the server validates CurrentLevel >= 100 and commits one atomic transition.

Do not add a second HUD framework or conflicting modal system. Result panels summarize the authoritative match reward and quest update after profile/aggregate confirmation. No progression, shop or quest overlay may interrupt an active match or critical gameplay telegraph.

## 8. Known implementation boundary

At the time of the previous source audit, Salvage, ProgressionService, QuestService, PrestigeService and the dual-route shop were not implemented in the inspected source branch. RewardService existed, but its final RewardPolicy and complete MatchPlace runtime integration were not verified. Commerce was disabled and the catalog was empty.

Treat this as a source-inspection baseline to revalidate, not a statement about the current branch. The new documents specify intended behavior. They do not prove source implementation, Studio composition, DataStore migration, live Creator Hub SKU verification, analytics delivery or runtime success.

## 9. Codex acceptance checklist

- [ ] Read the Project 001 current specification, architecture and API indexes before edits.
- [ ] Confirm MatchService, MatchResultsService, MatchResultsRepository, RewardPolicy and RewardService responsibilities from the active source and contracts.
- [ ] Keep MatchResultsService + RewardPolicy as reward calculation owners; keep RewardService delivery-only.
- [ ] Keep PlayerDataService as the only profile writer and reuse its lease fencing/FIFO queue.
- [ ] Keep MarketplaceService.ProcessReceipt under the existing one-owner MonetizationService.
- [ ] Implement Salvage shop purchase as a distinct atomic profile transaction.
- [ ] Preserve current cosmetic copy inventory, trade and death-loss semantics.
- [ ] Ensure quest progress and rewards are applied exactly once from finalized event envelopes; never from client claims.
- [ ] Prove contribution event mapping before enabling Make It Count.
- [ ] Run migration fixtures and fault/replay tests before any live migration.
- [ ] Keep CommerceEnabled false until all existing and new release gates are passed and activation is explicitly approved.

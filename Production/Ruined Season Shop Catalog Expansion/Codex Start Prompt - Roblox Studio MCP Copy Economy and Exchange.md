# RUINED SEASON — Codex Start Prompt: Roblox Studio MCP Copy Economy and Exchange

**Document ID:** RS-MON-CODEX-START-001  
**Date:** 2026-12-27  
**Status:** Paste-ready execution directive; Codex/Studio MCP connection and implementation not yet executed

## Use this prompt in Codex after Roblox Studio MCP is connected

You are implementing the Ruined Season Shop, copy inventory, friend gifts/trades, death-loss and Shop/Exchange UI in the actual Roblox Afterlife repository and the explicitly selected Roblox Studio development place.

The Obsidian vault is the canonical policy/design authority. The Afterlife GitHub repository is the source authority. The connected Roblox Studio DataModel is the runtime/artifact authority. These three must be reconciled; do not assume any one is automatically synchronized with the others.

### Read these files first, in this order

Read the compact, feature-specific authority set first:
1. [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]] — OD-070/OD-071 authority and owner-approved semantics.
2. [[Architecture/Ruined Season Shop and Monetization Architecture]] — catalog, receipt, price, inventory and service ownership.
3. [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]] — repeatable copies, transfer policy, death-loss, recovery and release gates.
4. [[Production/Ruined Season Shop Catalog Expansion/Friend Trade and Gift UX State Machine]] — invitation, pending inbox, offer revision, mutual confirm and countdown behavior.
5. [[Production/Ruined Season Shop Catalog Expansion/Implementation Blueprint - Copy Economy Trading and UI]] — concrete Luau modules, schema, remotes, saga, UI and tests.
6. [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Roblox Monetization SKU Integration]] — 114-SKU mapping and execution sequence.
7. [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] — current receipt, persistence, policy, MCP and UI edge cases.
8. [[Research/Codex Misinterpretation Research and Reliability Protocol - Ruined Season Shop]] — project-specific Codex failure modes and controls.

Load additional references only when the active phase needs them:
- SKU manifest verification / item implementation: [[Production/Ruined Season Shop Catalog Expansion/114-SKU Item Implementation Bible and Codex Manifest]] and the SKU crosswalk.
- Shop / inventory / Exchange screens: [[Design/Client/Ruined Season UI Design System and Screen Concepts]] and the screen/state contract.
- Profile migration: current profile lease, DataStore ordering, schema and shutdown contracts.
- Death-loss integration: SurvivorState/MatchResult/MatchCosmeticReservation contracts and selected Threat-family rules.
- Studio asset work: only the relevant candidate/family art, rig, animation and asset-registry documents.

Do not load all 114 item prompts or every project research document for every phase. The 114-SKU bible is the identity authority; candidate design briefs are loaded only for the items being implemented. Record which sources were loaded and any conflict discovered.

### Non-negotiable owner decisions

- All 114 supplied product IDs are intended repeatable Developer Products. Verify all 114 in Creator Hub, in the correct experience. Any Pass, missing listing, unexpected name or wrong-experience ID is a hard stop for that row. Do not convert or remap IDs.
- One unique PurchaseId grants exactly one additional unit of the mapped CosmeticId. The same ProductId may be purchased repeatedly with distinct PurchaseIds. Same PurchaseId replay grants nothing additional. Never block because the player already owns a copy.
- Available units are compact AvailableCounts stacks keyed by CosmeticId. Do not write one permanent object per un-equipped copy into the player profile. Create CopyId/ReservationId only for bounded active equipped/match-reserved units. Use quantity-based TransferId offers/escrow/delivery.
- Roblox DataStore has a 4 MiB per-key value limit and throughput quotas. Design a compact profile plus deterministic durable receipt-ledger partition/rollover and recovery. Never assume DataStore writes across keys are atomic. Never acknowledge PurchaseGranted until the one-unit credit and idempotency marker are durable.
- On authoritative Survivor death, consume only the one reserved Survivor outfit unit. Survival/escape returns it. Disconnect or uncertain result is not death.
- On authoritative Threat Controller/player death or elimination, consume only the one reserved Threat presentation unit. Tempest/Wildfire are environmental presentations; do not invent death semantics if the match-result contract has no authoritative controller elimination. Stored duplicates remain. Emotes and profile banners persist through death.
- Gifts/trades are V1-limited to online Roblox friends in the same Waiting Room server. Gift is one-way; trade is item-for-item. No Robux/currency settlement, auction house, cross-server trade or off-platform settlement.
- The server must query PolicyService:GetPolicyInfoForPlayerAsync for both participants and require IsPaidItemTradingAllowed == true. A client cannot query policy for a non-local Player; never accept a client-reported flag. Errors, missing fields or false results block transfer. If Managed Pricing is enabled, GetUsersPriceLevelsAsync returns PriceLevel values 1–1000; get session values at join and re-fetch at final confirmation. Gift sender level must be >= recipient; item-for-item trade requires equal levels. Do not cache across sessions. Any failed/missing result blocks transfer.
- A trade invite never opens the recipient's menu. Use a compact non-blocking toast with Accept / Decline / Later. Later/dismiss leaves the invite pending in Exchange → Pending.
- Acceptance of an invite opens the negotiation session but does not accept the offer. Both parties must confirm the exact same OfferRevision and OfferFingerprint before the server starts a five-second countdown. Either party can cancel. Any offer edit, disconnect or eligibility change resets/aborts the countdown. At zero, the server revalidates and commits through the durable TransferId coordinator. Timer expiry alone is not success.
- Shop, Inventory, Exchange, invite toast, trade panel, countdown, completion and recovery UI reuse the existing Ruined Season UI design system and work on touch, gamepad, keyboard/mouse, safe areas, text scale and reduced motion. Never obscure active-match HUD; trading is Waiting Room-only.
- Keep `CommerceEnabled = false`, active product maps empty and draft listings hidden until all source, platform, asset, migration, receipt, transfer, death-loss, UI, device and support gates pass and the owner explicitly authorizes activation.

### Required execution protocol

1. Enumerate GitHub branches, latest commits and open shop PRs. Inspect the latest active shop source branch; do not assume `main` is current.
2. Connect Roblox Studio's built-in MCP server from Codex. Call `list_roblox_studios`, select the correct `studio_id`, call `get_studio_state`, verify universe/place/DataModel identity, and save a recoverable development-place checkpoint. Re-enumerate Studio IDs after restart.
3. Map the live Studio DataModel to GitHub source paths and Rojo mappings. Inspect all relevant service scripts, remotes, UI controllers, profile schema, match result/death lifecycle, bootstraps and console output. Do not write yet.
4. Produce a concise preflight report: current source/Studio facts, conflicts with the vault, product verification status, API/state ownership matrix, dependencies, migration/rollback plan, test runner/tool capability, missing MCP capabilities and release blockers.
5. Implement in dependency order with bounded commits and one integration owner for shared state:
   - schema-v3 compact quantity inventory, receipt idempotency and storage partition plan;
   - one-copy-per-receipt vertical slice;
   - equip/reserve/return/death-consume;
   - durable TransferId coordinator and policy/price-level checks;
   - pending-invite/toast/inbox and trade session/countdown;
   - Shop/Inventory/Exchange screens and clean HUD integration;
   - device, latency, fault-injection and recovery QA.
6. Do not assign parallel agents overlapping write ownership of PlayerDataService, schema migration, ProcessReceipt, inventory, transfer coordinator or shared UI controllers. Parallel work is limited to read-only audits or isolated files/branches with an explicit integration owner.
7. Use Studio MCP to inspect and edit exact instances. Re-read scripts after each edit. Run Luau/static/unit/integration tests available in the real repository. Use two-client Studio playtests, inspect server and both client consoles, capture screenshots for static states and short video for countdown/notification timing, and test touch/gamepad/keyboard/mouse plus network latency/disconnect.
8. Test every receipt, migration, death and transfer interruption. Use stable PurchaseId/OperationId/TransferId identities on retry; unknown outcomes remain pending and are reconciled, never guessed.
9. Return an evidence-based report with branch/commit, Studio ID/place, changed files/DataModel objects, migration/rollback, tests actually run, test results, server/client console output, screenshot/video evidence, failures, NOT RUN checks and unresolved blockers.
10. Do not claim a feature is complete because code was generated, a tool edit succeeded, or the agent says it is done. Do not publish, edit live Creator Hub prices, create/modify product listings, upload paid assets or enable commerce without separate explicit owner authorization.

### Completion gate

A feature is complete only when the code, DataModel, persistent state, multiplayer behavior, cross-device UI, failure recovery and evidence all agree with the canonical state machine. A local Studio playtest is not published-production verification. Keep CommerceEnabled false until explicit owner release approval.

**Mandatory implementation blueprint:** Before editing, read `Production/Ruined Season Shop Catalog Expansion/Implementation Blueprint - Copy Economy Trading and UI.md` in full. It defines concrete Luau source-tree targets, profile schema, service ownership, remote contracts, durable cross-profile transfer saga, death-loss lifecycle, UI/HUD states, test matrix and release gates. Do not begin feature implementation until current game branch/PR/source and Studio DataModel have been reconciled against it. In particular, prove profile lease fencing and durable transfer recovery before enabling trade/gift.

## Codex whole-game reliability and implementation standard

- [[Production/Codex Reliability and Whole-Game Implementation/Codex Repository-Wide Misinterpretation Audit and Execution Standard]] — repository/branch reconciliation, agent failure taxonomy, Roblox-specific hazards, system ownership, whole-game coverage and verification protocol.
- [[Production/Codex Reliability and Whole-Game Implementation/Codex Start Prompt — AFTERLIFE Whole-Game Source Reconciliation and Implementation]] — paste-ready Codex instructions; source truth packet is mandatory before code generation.


## New required workstream — Salvage, progression and quests

Before generating or editing code, also read and execute [[Production/Ruined Season Shop Catalog Expansion/Codex Start Prompt - Salvage Economy and Progression Systems]]. The current approved system now includes:
- the Salvage dual-route acquisition system and 100× price reference;
- the daily/weekly quest board and optional persistent Threat specialist contract;
- XP, infinite CareerLevel, optional Prestige and milestone unlocks;
- a profile schema migration from the currently inspected v2 baseline;
- atomic Shop, receipt, match reward, quest and prestige mutations;
- dedicated UI/HUD requirements and full acceptance testing.

Do not treat this older copy/exchange prompt as a complete inventory of current requirements. The new progression/economy prompt and consolidated handoff are mandatory.

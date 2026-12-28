# RUINED SEASON — Codex Handoff: Roblox Monetization SKU Integration

**Document ID:** RS-MON-CODEX-001  
**Date:** 2026-12-27  
**Status:** Owner-directed repeatable-copy/trade/death-loss policy and implementation handoff; game-source migration and Studio verification pending  
**Start here:** [[Production/Ruined Season Shop Catalog Expansion/Codex Start Prompt - Ruined Season 114 Shop Items]] (complete 114-item execution entry point); [[Production/Ruined Season Shop Catalog Expansion/Codex Start Prompt - Roblox Studio MCP Copy Economy and Exchange]] (copy/trade-specific entry point)
**Item bible:** [[Production/Ruined Season Shop Catalog Expansion/114-SKU Item Implementation Bible and Codex Manifest]]
**Extension concepts:** [[Production/Ruined Season Shop Catalog Expansion/Shop Extension Concepts - Nine Proposed Items]]  
**Primary input:** [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]]  
**Required policy:** [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]]  
**Trade UX:** [[Production/Ruined Season Shop Catalog Expansion/Friend Trade and Gift UX State Machine]]  
**AI/Studio protocol:** [[Research/2026-12-27 AI Coding Reliability and Roblox Studio MCP Execution Protocol]]  
**Related:** [[Production/Ruined Season Shop Catalog Expansion/Roblox Monetization Research and Pricing Strategy]], [[Architecture/Ruined Season Shop and Monetization Architecture]], [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Codex Handoff Specification]], [[Design/Client/Ruined Season UI Design System and Screen Concepts]]

## Implementation-grade coding contract

The detailed source tree, Luau service ownership, profile schema, mutation APIs, remote payload contracts, trade saga, death-loss state transitions, UI screen/component requirements, telemetry, failure-injection matrix and release gates are specified in [[Production/Ruined Season Shop Catalog Expansion/Implementation Blueprint - Copy Economy Trading and UI]]. Read that blueprint before editing source. It is normative for implementation details; if the live game source conflicts, stop and write a reconciliation decision rather than silently adapting semantics.

The source baseline inspected while authoring the blueprint was commit `e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708`; Codex must re-inspect the current default branch, active shop branches and open PRs. That snapshot had schema-v1 Boolean OwnedCosmetics, an empty DeveloperProducts catalog, a single ProcessReceipt owner, and no production InventoryService/ShopService/TradeService/client UI implementation. The snapshot is not proof of current branch state.

Critical implementation constraints:
- Fix profile lease fencing and serialize per-user writes before enabling repeatable copy grants or transfers.
- Use AvailableCounts stacks; no per-copy persistent rows for idle copies.
- Make each receipt grant one copy idempotently by PurchaseId.
- Cross-profile transfers require a durable TransferJournal saga; two profile DataStore keys are not atomic together.
- Do not enable trade/gifting unless failure-injection proves either full commit or full abort/recovery without copy duplication/loss.
- Only an immutable authoritative match result consumes or returns the exact match-reserved death-loss copy; disconnect is not death.
- All client UI is presentation/input only. The server owns catalog, inventory, offer revisions, countdown deadline and transfer result.
- No Studio/MCP implementation or test execution is claimed by the vault update.

## Objective

Prepare the actual Afterlife Roblox game repository to support 114 owner-supplied **repeatable Developer Product IDs** as copy-based cosmetics. Implement one-copy-per-receipt grants, unlimited repeat purchases, copy-aware inventory, match reservation, death-loss, friend gifts/trades, passive invitations, mutual five-second server countdown, clean Shop/Exchange UI and complete HUD/device QA. The crosswalk maps 105 existing selected concepts (100 original mappings plus five retained banners) and nine further concepts that remain Proposed/Unselected. The owner's intended type for all 114 IDs is Developer Product; Creator Hub listing name, actual type and experience ownership still require verification. Do not activate commerce, alter live Creator Hub prices or publish without the separate release approval.

## Non-negotiable source of truth

- Vault repo: `enginejank-arch/obsidian-afterlife`, branch `production/ruined-season-shop-catalog-expansion`.
- Game repo: `enginejank-arch/Afterlife`. Inspect the current branch and all open shop PRs before editing. Do not assume `main` is the newest shop implementation.
- SKU crosswalk: [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]].
- All 114 original source placeholder price fields were `1`. The revised proposed default-price sum is **7,086 Robux** across one copy of each mapped SKU; this is a catalogue sum, not a sales forecast. Preserve all Product IDs exactly.
- Original keys 15–103 and 105–115 remain unchanged. The 14 added keys are 0–9 and 11–14. Keys 10 and 104 are absent; key 69 was supplied as `##`; key 1 carried literal source-name text `name`.
- Keys 0–4 now provisionally map to retained banners RS-BANNER-021–025. The nine other extension entries (two Survivor, five Threat, two emotes) remain Proposed/Unselected and outside the owner-selected 105-candidate pool.
- Owner direction is that all 114 supplied IDs are repeatable Developer Products, but every ID must still be verified in the correct Creator Hub experience. A mismatch is a hard stop for that row.

## Phase 0 — repository and platform reconnaissance

Before changing code:
1. Inspect active branch, default branch, current working tree, open PRs, latest commits, CI and Rojo project mappings.
2. Inspect every shop-related module: `MonetizationCatalog`, `MonetizationService`, `ShopService`, `CosmeticCatalog`, `PlayerDataService`, profile schema/session service, shop remotes/controllers, receipt processor and startup wiring.
3. Reconcile latest source against the vault architecture and prior shop handoff. Record whether the implementation uses Passes or Developer Products.
4. Verify each of the 114 supplied IDs in the correct Creator Hub experience. Owner intent is Developer Product for every row. Record exact Creator Hub listing name, actual product type, experience ownership, enabled/sale state, Managed Pricing status and current player price behavior.
5. If any ID is a Pass, missing, belongs to another experience, has an unexpected listing name or cannot be verified, stop that row and report the mismatch. Do not convert product types, reassign IDs or silently remap names.

Deliver a reconciliation report before data activation.

## Phase 1 — typed SKU manifest

Create a draft-only manifest for 114 supplied Product IDs. Confirmed rows use DeveloperProduct as the intended product type. Keep the nine new concept extensions explicitly Proposed/Unselected; they may exist in the planning manifest but must not be emitted into the active catalog or receive grants until owner selection and production acceptance. The five added banner IDs map to retained candidates RS-BANNER-021–025.

Create a draft-only manifest with fields equivalent to:
- immutable internal `SkuKey`
- stable `CosmeticId`
- candidate ID and category
- display name
- Roblox `ProductId` (preserved exact integer)
- verified product type: `DeveloperProduct` (owner intent; Creator Hub evidence required)
- proposed default Robux price (metadata only; never use as runtime display price)
- exact versioned grant definition
- catalog version and grant-definition version
- production status (Draft / QA / Approved / Active / Retired / RecoveryOnly)
- asset/provenance/preview references
- compatibility and equip slot
- owner approval record

Do not merge the internal CosmeticId with the Roblox ProductId. Do not use a ProductId as the catalog's primary identity.

## Phase 2 — repeatable copy grants and receipt integrity

- All confirmed SKUs are repeatable Developer Products. Each unique PurchaseId durably increments AvailableCounts[CosmeticId] by exactly one and records its idempotent receipt grant marker.
- The same CosmeticId can be purchased repeatedly without an AlreadyOwned restriction or player-level purchase cap. Remove the current Pass-era AlreadyOwned purchase blocker.
- Duplicate PurchaseId replay returns the prior committed outcome and never increments quantity twice. A genuinely new PurchaseId for the same ProductId creates one additional unit.
- Keep one central Developer Product receipt-processing architecture per running server process and place. The inspected baseline uses MarketplaceService.ProcessReceipt; current Creator Hub also documents MarketplaceService:BindReceiptHandler() for DeveloperProduct receipts with filtered/catch-all precedence and a different return enum. Choose deliberately after checking deployed Studio engine support; never double-register a ProductId grant. Reuse PurchaseFingerprint, durable receipt tombstones, profile lease-token fencing, ordered per-user mutation queues, shutdown drain and existing recovery protections.
- Model out-of-order pending receipts, same-PurchaseId callbacks running concurrently on two servers, acknowledgement loss and the fact that ProcessReceipt NotProcessedYet has no simple timed redelivery mechanism.
- Do not grant from PromptProductPurchaseFinished or any other client event. Do not acknowledge PurchaseGranted until the receipt tombstone and one-unit inventory credit are durably committed.
- Keep old ProductId/ProductKey/catalog/grant fingerprints available for receipt recovery when products are retired. Unknown IDs, mismatched experience/product type, duplicate IDs or changed payload fingerprints remain hard errors.
- Do not add premium currency, paid random rewards, loot boxes, paid gameplay effects, subscriptions or paid power.

## Phase 2A — scalable copy-aware profile schema and inventory

- Replace Boolean OwnedCosmetics[CosmeticId] = true with compact AvailableCounts[CosmeticId] = non-negative integer plus bounded active-copy state.
- Available copies are fungible stacks grouped by CosmeticId. Do not store an unbounded array/object of one CopyId per un-equipped purchase.
- Materialize a stable CopyId/ReservationId only when one unit leaves an Available stack for an individually stateful operation such as equipping or match reservation. Bind that token to CosmeticId, owner, operation ID and, when relevant, MatchId. The token is server-private and cannot occupy two states at once.
- Transfer quantities are represented by an immutable TransferId + offer fingerprint/revision + CosmeticId + quantity. The transfer coordinator tracks escrow/commit/delivery; do not duplicate all historical units inside a player profile.
- UI displays AvailableCounts and separate Equipped/MatchReserved/TransferPending state. Client submits CosmeticId and bounded quantity intent only; server resolves the authoritative stack balance.
- Plan and test schema-v2 to schema-v3 migration, legacy ownership interpretation, old-server drain, staged rollout, compatibility reads and rollback. Legacy Boolean true may become one Available unit to preserve access, but do not invent a paid PurchaseId or assert purchase provenance.
- Preserve the existing DataStore name/key, lease tokens, profile-generation fencing, ordered mutation queue, receipt fingerprints and shutdown semantics unless a separately tested migration justifies a different storage strategy.
- Roblox DataStore values have a 4 MiB per-key limit and per-key throughput quotas. Keep profile inventory compact. Design deterministic receipt-ledger partitions/shards and rollover before any profile/ledger approaches size or throughput budgets. Keep changes that must be atomic in one key where possible. If a receipt/inventory update must span keys, explicitly design and test an intent/apply/confirm saga; never assume cross-key atomicity.
- Rehearse migration and scale tests using copied profiles: malformed/partial data, legacy ownership, repeated PurchaseId, 4 MiB boundary, throughput throttling, shard rollover, unknown writes and rollback. Never rewrite live profiles until independently reviewed.

## Phase 2B — match reservation and death-loss

- At match loadout lock/admission, reserve at most one selected Survivor outfit token and one selected Threat presentation token against MatchId and the player's authoritative role.
- Only the exact reserved Survivor outfit token is consumed when the authoritative match result declares that Survivor dead/eliminated. A survive/escape/non-death terminal outcome returns one unit to AvailableCounts.
- Only the exact reserved Threat presentation token is consumed when the authoritative result declares the assigned Threat Controller/player dead or eliminated. Do not infer death from a Survivor escape, round end, disconnect, teleport failure, shutdown or missing result.
- Tempest and Wildfire are environmental presentation packages, not humanoid skins. Do not invent an environmental-controller death event. If the authoritative result model does not expose a corresponding Threat Controller elimination, return the reserved unit pending a separately defined rule.
- Un-equipped duplicate units stay in AvailableCounts after a death. Never delete the player's whole stack.
- Emotes and profile banners are never consumed on death; their quantities remain available.
- Consumption and return are idempotent, keyed by MatchId + UserId + active CopyId/ReservationId + authoritative DeathEventId or terminal-result operation. Duplicate callbacks, retries and recovery must not double-consume or double-return.
- Disconnect and uncertain match outcomes preserve the reservation until the match-result recovery path resolves it. Disconnect is not death.

## Phase 2C — friend gifts and item-for-item trades

Follow [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]] and [[Production/Ruined Season Shop Catalog Expansion/Friend Trade and Gift UX State Machine]] exactly.

- V1 permits gifts/trades only between Roblox friends who are online in the same Ruined Season Waiting Room server. No cross-server trade, public listing, auction, currency settlement, Robux settlement or off-platform value exchange.
- Only Available stack quantities are transferable. Equipped, match-reserved, escrowed, consumed or recovery-pending units are not.
- On the server, call PolicyService:GetPolicyInfoForPlayerAsync for both participants and require IsPaidItemTradingAllowed == true. Use pcall and fail closed if either result is false, absent or unavailable.
- If Managed Pricing is enabled, retrieve fresh price levels for both users at final confirmation via GetUsersPriceLevelsAsync. Gift: sender level >= recipient. Trade: equal levels. Error/missing result fails closed; do not rely on stale cached levels.
- Use a durable TransferId coordinator with immutable offer fingerprint/revision, quantity-based escrow, two-party confirmation, final server validation, idempotent source debit and destination credit, and crash recovery. Two uncoordinated sequential profile writes are not an acceptable trade implementation.
- Trade invitations never force the recipient's menu open. A non-blocking toast has Accept / Decline / Later. Later/dismiss leaves the request pending in Exchange → Pending.
- Accepting the invite is not agreeing to the items. It opens a deliberate trade session.
- Offer edits increment OfferRevision and OfferFingerprint and clear both readiness confirmations. Countdown is permitted only after both players confirm the exact same revision/fingerprint.
- Then server owns a five-second countdown. Either player can cancel. Any offer edit, disconnect, friendship change, profile lease loss, policy/price-level failure, or quantity change cancels/resets the countdown.
- At zero, final server validation occurs before the durable transfer commit. Timer expiry alone never means Accepted/Completed. Show success only after the TransferRecord is durably Completed. Unknown outcome shows RecoveryPending and reconciles the same TransferId.

## Phase 2D — repeat purchase scale and storage constraints

The intended user-facing rule is no arbitrary product-level or per-player purchase count cap. This does not mean Roblox storage has mathematically infinite capacity.

- Keep Available stack quantities compact by CosmeticId.
- Keep only active equipped/reserved tokens in the profile, with a bounded count based on actual slots.
- Keep receipt idempotency in a bounded deterministic ledger partition strategy, and active transfer journals in a bounded transfer record store.
- Do not put an unbounded receipt array, per-copy CopyId list or event history into one player profile.
- Define storage growth estimates, warnings, deterministic shard/rollover policy, migration and support recovery before production.
- When a safe durable grant cannot complete because of storage/throttling failure, keep the receipt unacknowledged and recover the same PurchaseId. Never acknowledge a missing unit or silently discard it.

Official references:
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing

## Phase 3 — dynamic price presentation

- Use Roblox MarketplaceService product information at runtime for the current player-specific price.
- Do not display the proposed default price from the vault as if it were the current transaction price.
- Test with Roblox Dynamic Price Check and regional-price scenarios.
- If Managed Pricing is enabled, ensure the shop UI price always matches the Roblox purchase prompt.
- Do not enable Managed Pricing or edit Creator Hub defaults automatically; report eligibility and request owner action.


## Phase 4 — Shop, Exchange, invitations, menus and HUD

All screens reuse [[Design/Client/Ruined Season UI Design System and Screen Concepts]]. Do not invent a second visual identity. The UI is a projection of authoritative, revisioned server snapshots.

### Shop and inventory
- Shop categories: Survivor outfits; Threat cosmetics grouped by Warden, Bellman, Breaker, Tempest and Wildfire; Emotes; Profile banners; Owned/Inventory.
- Display item name, clear visual preview, compatibility, quantity of Available copies, Equipped/Reserved status, current player-specific platform price and precise death-loss disclosure.
- Survivor/Threat detail pages say: **One copy is consumed if your equipped/reserved copy is lost to an authoritative death. Stored duplicates are not lost.**
- Emote/banner detail pages say: **This copy is not lost on death.**
- Buying the same item again is valid and grants another copy. Remove any AlreadyOwned purchase-block state.
- The UI never displays CopyId, PurchaseId, receipt payload, private profile data, session lease, TransferId internals or hidden other-player inventory.
- Draft/Proposed/Unselected items remain hidden from live catalog and prompts.
- Tempest and Wildfire are environmental presentations, not humanoid character skins.

### Exchange / Pending Invitations
- Add a persistent but restrained Exchange navigation entry, with a server-derived pending-invite count.
- Receipt of an invite never forces a menu to open, steals focus, moves the camera, blocks movement or interrupts active play.
- Show one compact, non-blocking toast with sender, Trade/Gift label and Accept / Decline / Later actions.
- Later or dismiss only hides the toast. The invite remains in the server-backed Exchange → Pending list until accepted, declined, invalidated or expired.
- The recipient may manually open Exchange and accept/decline from Pending. Accepting is explicit; only then open a focused session.
- A trade invite acceptance is not agreement to the proposed contents and does not transfer inventory.
- V1 exchange is Waiting Room only, online friends in the same server. No trade/gift modal during a match.

### Trade session and countdown
- Show both players, clearly separated You give and You receive panels, exact item names/categories/quantities and death-loss/persistence disclosures.
- Offer edits increment OfferRevision and OfferFingerprint. Any edit clears both players' ready confirmations.
- Each participant explicitly confirms the exact same revision/fingerprint. One ready player cannot start the timer.
- Only after both confirmations and preflight validation does the server start a five-second countdown.
- Server owns the countdown deadline and final outcome. Clients render the shared deadline and submit cancel/intent only.
- Either player may cancel. Offer edit, disconnect, friendship/policy/price-level change, profile lease loss or copy invalidation cancels/resets/aborts.
- At zero, server performs final validation and durable TransferId commit. Timer completion alone is not success.
- Show Negotiating, ReadyByOne, BothReady, Countdown, Completing, Completed, Cancelled and RecoveryPending as distinct states. Completion only after durable Completed. Unknown commit outcome remains RecoveryPending against the same TransferId.
- Pending-invite default expiry is 60 seconds, configurable and server-owned; it is not a client timer authority.

### Clean HUD and cross-device layout
- Reuse the global dark, restrained Ruined Season design system: charcoal/midnight canvas, storm/ash surfaces, muted teal quiet information, restrained amber/red alerts, icons paired with text, no color-only states.
- Invite toast and pending badge never obscure essential HUD, mobile movement/camera controls, party actions, matchmaking or objective/threat information. Avoid stacks of attention-grabbing notifications.
- Shop/Exchange is non-modal until the player deliberately opens it. Trade is a focused Waiting Room panel, never an active-match popup.
- Touch: large separated actions, no hover-only controls, vertically stacked offers on narrow screens, actions above device safe areas.
- Gamepad: deterministic focus order, visible focus/selection, semantic action hints and consistent back/cancel behavior.
- Keyboard/mouse: conventional focus and optional hover; no hover-only information.
- Support PreferredInput switching, orientation changes, text scaling, localization-ready labels, reduced motion and low effects.
- Use stable layout constraints and actual device safe areas. Do not shrink critical text to fit desktop density onto a phone.
- Use a shared server-time deadline for the countdown display. The server's own state and validation remain authoritative.
- No success sound, celebration, completed copy or inventory delta before durable confirmation.


## Phase 5 — tests and verification

Required automated/service tests:
- manifest schema and unique ProductId, ProductKey, CosmeticId and SkuKey checks;
- all intended Developer Products resolve to the correct experience, listing and exact copy grant;
- unlimited purchases of the same CosmeticId under distinct PurchaseIds;
- replay of the same PurchaseId grants exactly zero additional copies;
- changed grant fingerprint for an existing PurchaseId is a conflict;
- schema-v2 to schema-v3 migration, legacy Boolean ownership, malformed records, unknown cosmetics, rollback and old-server drain;
- no inventory cap silently discards a paid copy;
- equip/unequip by CopyId and exclusivity between Available/Equipped/MatchReserved/TransferEscrow/Consumed;
- Survivor death consumes one exact reserved copy; survival/escape returns it; duplicate event and retry are idempotent;
- Threat death only consumes on authoritative controller death/elimination; Tempest/Wildfire no-invented-death path returns or holds safely;
- emote/banner copies survive death;
- invite toast Later/dismiss retains pending invite; accept from toast or pending inbox opens exactly one session; decline/expiry terminal;
- one Ready player produces no countdown; matching two-party confirmations starts exactly five seconds;
- changed offer invalidates both confirmations; cancel at every second prevents commit;
- disconnect, friendship loss, profile lease loss, policy false/missing/error, price-level mismatch/error, item invalidation and duplicate requests block/cancel correctly;
- two-profile escrow/CommitDecided/delivery/completion recovery after crash or unknown write; no copy duplication/loss;
- same TransferId replay is idempotent; conflicting fingerprint is rejected;
- dynamic player-specific price display matches native prompt;
- no client authority over receipt, ownership, grant, trade commit or death-loss;
- commerce kill switch prevents new prompts but must not block receipt recovery for previously issued active/recovery definitions.

Required Studio integration/playtests:
- Start a local server with two clients in the same Waiting Room server and test friend invite, gift, trade, pending inbox, dual confirmation, five-second countdown and cancellation.
- Verify no menu auto-opens on the receiving client; no focus steal or interruption.
- Test actual input: touch, gamepad, keyboard/mouse; switch PreferredInput during open menus.
- Test multiple viewport classes/aspect ratios, phone safe areas, text scale and 24-player lobby crowding.
- Start at low-latency baseline, then use Roblox Studio network simulation (initial 50–150 ms inbound/outbound) to observe offer revision ordering, countdown synchronization, disconnect and cancellation races.
- Inspect server and both client console outputs. Capture screenshots for all static states and short videos for countdown/notification motion where screenshots cannot establish timing.
- Run the actual repository's formatter, linter, type/static checks and test runner discovered in Phase 0. Clearly mark unavailable checks NOT RUN.

## Extension concept notes for Codex (draft only)

These nine additions are pricing/catalog proposals, not owner-selected candidates or asset-production authorizations:

| Draft ID | Display name | Proposed default price | Build/validation direction |
|---|---|---:|---|
| RS-SURV-031 | Signal-Bearer Jacket | 59 R$ | Weathered charcoal field shell, restrained muted-orange signal tabs and reinforced seams; no increased visibility or detection effect. |
| RS-SURV-032 | Firebreak Crew Layer | 59 R$ | Ash-grey canvas work layer, repaired cuffs and restrained ember-thread detail; no heat/fire resistance or movement effect. |
| RS-THRT-026 | Mosswater Reliquary (Warden) | 89 R$ | Moss-grey and wet-stone material pass; preserve Warden silhouette, face/hand readability and all tracking/counterplay rules. |
| RS-THRT-027 | The Closed Pavilion (Bellman) | 99 R$ | Faded dark-velvet and aged-brass presentation; preserve one signature tolling prop and identical lure/audio cues. |
| RS-THRT-028 | Quenchline Iron (Breaker) | 89 R$ | Cooled steel, water-stained soot and restrained oxide; do not change mass, apparent reach, defensive tells or attack readability. |
| RS-THRT-029 | Floodplain Static (Tempest) | 79 R$ | Storm-slate cloud layers and bounded localized utility flicker; keep hazard bounds, forecasts, route landmarks and warning states identical. |
| RS-THRT-030 | Blackwind Afterglow (Wildfire) | 79 R$ | Wind-shaped ember and smoke presentation; preserve authoritative fireline, warning windows, visibility and safe-route readability. |
| RS-EMOTE-026 | Hold the Line | 69 R$ | Brief planted stance and open-palm gesture; must not communicate a real gameplay command or alter movement/collision. |
| RS-EMOTE-027 | Radio Check | 59 R$ | Short shoulder-radio mime and return to idle; no audio, range, ping or team-information advantage. |

Treat every one of these rows as Draft / Proposed / Unselected until the owner makes a separate selection decision. Do not generate grant definitions from names alone.


## Phase 6 — Roblox Studio MCP execution protocol

Read [[Research/2026-12-27 AI Coding Reliability and Roblox Studio MCP Execution Protocol]] before operating Studio. Use Roblox Studio's built-in MCP server from the user's connected Codex client.

1. Refresh GitHub branches, open PRs and latest commit. The inspected reference branch was feature/ruined-season-junction-shop-area-sync at bcfa87a236f6a97bf798f9ee6ca4305e53c44c42; Codex must refresh rather than assume that snapshot remains current.
2. In Roblox Studio, enable Assistant → Manage MCP Servers → Studio as MCP server and connect Codex through the documented local stdio/Quick Connect flow.
3. Call list_roblox_studios, select the exact active Studio instance and retain its studio_id. Call get_studio_state; confirm universe/place identity, edit/play mode and DataModel hierarchy.
4. Save a recoverable local place copy/checkpoint. Do not begin on a live production place. Inspect DataModel, Rojo mappings, scripts, remotes, UI hierarchy, bootstraps and current console before changing anything.
5. Read all relevant scripts before editing: PlayerDataService, profile schema/migration, MonetizationCatalog, MonetizationService, ShopService, CosmeticCatalog, trade coordinator, transfer store/repository, match-result/death-result services, client controllers, remotes and bootstraps.
6. Write the dependency/ownership matrix and API/state contracts before implementation. One integration owner controls shared profile, receipt, inventory and transfer files. Parallel reviewers must not write those same files concurrently.
7. Implement in dependency order: migration contract/tests; one-copy receipt vertical slice; copy equip/reserve/return/consume; durable transfer state machine; remote/UI snapshots; passive inbox/toast; negotiation/countdown; visual/device polish.
8. Use Studio MCP read/search/inspect tools before editing. Use multi_edit only for one coherent bounded change against the current instance/path. After every edit, re-read changed scripts, inspect the tool result and check Studio console.
9. Use execute_luau only with explicit DataModel context. Run static/runtime assertions and test fixtures; do not assume executing a snippet proves production behavior.
10. Use start_stop_play for two-client tests, get_console_output for server and both clients, screen_capture for static UI states, and short video capture for countdown/notification motion. Use supported input simulation for touch/gamepad/keyboard; test network latency and disconnect paths.
11. Re-enumerate Studio IDs after Studio closes/reopens. Never use stale studio_id values.
12. Never publish, upload paid assets, edit live Creator Hub prices, create/modify product listings or enable commerce without separate explicit authorization.

### MCP evidence packet

For each phase return:
- repository, branch, commit and changed paths;
- exact Studio instance/place identity and edit/play mode;
- DataModel path changes and script diff;
- tests run, commands/tools and actual results;
- server/client console output summary;
- screenshot/video evidence for relevant UI states;
- failures and NOT RUN items;
- profile migration compatibility, backup and rollback state;
- remaining risks. Agent narration is not evidence.

## Phase 7 — owner approval and release gate

Keep CommerceEnabled = false, active product maps empty and draft listings hidden until all are complete:
- all 114 supplied IDs verified as Developer Products in the correct Creator Hub experience, with exact listings and one-to-one candidate/grant mapping reconciled;
- category allocation and key 69 (##) anomaly confirmed against the owner's original inventory source;
- all 105 retained candidate selections, nine extension decisions, final assets, provenance and CosmeticIds handled at their appropriate approval states;
- exact one-copy grant, purchase receipt replay and profile schema-v3 migration pass tests;
- death-loss, survival-return and ambiguous match recovery pass authoritative tests;
- gifts/trades satisfy PolicyService and any applicable Managed Pricing price-level rules for both participants;
- transfer escrow, CommitDecided recovery, dual confirmation, five-second countdown, cancellation and delivery pass two-client fault-injection tests;
- Shop/Exchange/invite/HUD UI passes touch, gamepad, keyboard/mouse, safe-area, text-scale, network-latency and 24-player Waiting Room review;
- prices and support/refund/revocation policies are explicitly owner-approved;
- the owner explicitly authorizes commerce activation.

Codex must not edit live Creator Hub prices, change Product IDs, publish, or turn commerce on. Those are separate explicit owner-controlled actions.

## Required Codex report

Return:
1. branch and commit inspected;
2. 114-row Creator Hub verification matrix;
3. unresolved/conflicting/missing rows;
4. exact files changed and why;
5. catalog/grant schema and migration details;
6. test commands and actual results;
7. Studio/sandbox status;
8. rollback and receipt recovery plan;
9. remaining owner decisions;
10. explicit confirmation that no live prices, Product IDs or commerce switches were changed.

**Success criterion:** a reproducible, draft-only, correctly typed SKU-to-CosmeticId-to-grant handoff that Codex can safely implement without guessing. A populated table or passing static checks alone is not production release approval.

## Latest platform-source corrections — 27 December 2026

Before implementing the 114 repeatable SKUs and exchange, read [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]]. In particular: one deliberate receipt-processing architecture (legacy ProcessReceipt or newer BindReceiptHandler), same-PurchaseId concurrent cross-server delivery and no timed ProcessReceipt retry guarantee, bounded per-key DataStore queues/unknown outcomes, session-fenced profile updates, server-side PolicyService checks for both trade users, Managed Pricing price-level refresh, and non-authoritative MemoryStore/MessagingService notifications. The updated [[Production/Ruined Season Shop Catalog Expansion/Implementation Blueprint - Copy Economy Trading and UI]] contains the implementation and verification requirements.


## OD-072/OD-073 addendum — Salvage, quests and progression

The new end-to-end Codex contract supersedes any interpretation that Robux receipts are the only cosmetic acquisition route: [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Salvage Economy, Progression, Quests and Prestige]]. It defines the second, atomic Salvage purchase route, one currency, level/XP policy, daily and weekly quest service, optional Prestige, infinite CareerLevel, new profile fields, UI, migration, staged rollout and adversarial acceptance tests.

For the typed remote/API boundary, read [[API Contracts/ProgressionService, QuestService and EconomyService - API Contract]]. For exact UI layout, read [[Design/Client/Ruined Season Progression HUD, Quest Board and Dual-Route Shop UI]]. For numeric source/sink rates and the 100× per-row Salvage column, read [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]] and the updated SKU crosswalk.

The previous SKU-only handoff remains useful for receipt, copy, trade, death-loss, policy and ProductId verification. It is not the sole execution prompt; the new consolidated handoff is required.

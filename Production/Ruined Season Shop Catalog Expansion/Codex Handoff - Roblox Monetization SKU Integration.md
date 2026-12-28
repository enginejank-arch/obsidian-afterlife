# RUINED SEASON — Codex Handoff: Roblox Monetization SKU Integration

**Document ID:** RS-MON-CODEX-001  
**Date:** 2026-12-27  
**Status:** Owner-directed repeatable-copy/trade/death-loss policy and implementation handoff; game-source migration and Studio verification pending  
**Primary input:** [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]]  
**Required policy:** [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]]  
**Trade UX:** [[Production/Ruined Season Shop Catalog Expansion/Friend Trade and Gift UX State Machine]]  
**AI/Studio protocol:** [[Research/2026-12-27 AI Coding Reliability and Roblox Studio MCP Execution Protocol]]  
**Related:** [[Production/Ruined Season Shop Catalog Expansion/Roblox Monetization Research and Pricing Strategy]], [[Architecture/Ruined Season Shop and Monetization Architecture]], [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Codex Handoff Specification]], [[Design/Client/Ruined Season UI Design System and Screen Concepts]]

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

- All confirmed SKUs are repeatable Developer Products. Each unique PurchaseId grants exactly one new CopyId linked to a stable CosmeticId and immutable grant-definition/catalog version.
- The same CosmeticId can be purchased repeatedly without an AlreadyOwned restriction or player-level ownership cap. Remove the current Pass-era AlreadyOwned purchase blocker.
- Duplicate PurchaseId replay returns the prior committed outcome and never increments quantity twice. A genuinely new PurchaseId for the same ProductId creates another copy.
- Keep one ProcessReceipt owner per running server process. Reuse PurchaseFingerprint, durable receipt tombstones, profile lease-token fencing, ordered per-user mutation queues, shutdown drain and existing recovery protections.
- Do not grant from PromptProductPurchaseFinished or any other client event. Do not acknowledge PurchaseGranted until both the receipt tombstone and copy grant are durably committed.
- Keep old ProductId/ProductKey/catalog/grant fingerprints available for receipt recovery when products are retired. Unknown IDs, mismatched experience/product type, duplicate IDs or changed payload fingerprints remain hard errors.
- Do not add premium currency, paid random rewards, loot boxes, paid gameplay effects, subscriptions or paid power.

## Phase 2A — copy-aware profile schema and inventory

- Replace Boolean `OwnedCosmetics[CosmeticId] = true` with a copy-aware model. Each copy has CopyId, CosmeticId, current owner, source transaction/grant, creation catalog/grant version and lifecycle state.
- Required copy states: Available, Equipped or MatchReserved, TransferEscrow, Consumed, and explicit RecoveryPending where the coordinator cannot yet prove the outcome. A CopyId may have exactly one owner/state at a time.
- UI may aggregate identical Available copies as a quantity. Equipped/reserved/escrowed/consumed copies remain individually addressable and auditable by the server.
- Equip by CopyId, not merely by CosmeticId. A specific copy cannot be simultaneously equipped, reserved for a match, escrowed for transfer, consumed or otherwise made available.
- Plan schema-v2 to schema-v3 migration, legacy ownership interpretation, old-server drain, staged rollout, compatibility reads and rollback. Never invent purchase provenance for old Boolean ownership. Do not discard an existing legacy cosmetic merely because its receipt provenance is unknown.
- Preserve the existing DataStore name/key, lease tokens, profile-generation fencing, ordered mutation queue, receipt fingerprints and shutdown semantics unless a separately tested migration justifies a different storage strategy.
- The migration must be rehearsed against copied test profiles and include malformed/partial legacy profiles, duplicate receipt references, unknown CosmeticIds and rollback validation. No live profile rewrite until the migration is independently reviewed.

## Phase 2B — match reservation and death-loss

- At match loadout lock/admission, reserve at most one selected Survivor outfit CopyId and one selected Threat presentation CopyId against MatchId and the player's authoritative role.
- Only the exact reserved Survivor outfit copy is consumed when the authoritative match result declares that Survivor dead/eliminated. A survive/escape/non-death terminal outcome returns the reserved copy to Available inventory.
- Only the exact reserved Threat presentation copy is consumed when the authoritative result declares the assigned Threat Controller/player dead or eliminated. Do not infer death from a Survivor escape, round end, disconnect, teleport failure, shutdown or missing result.
- Tempest and Wildfire are environmental presentation packages, not humanoid skins. Do not invent an environmental-controller death event. If the authoritative result model does not expose a corresponding Threat Controller elimination, return the reserved copy pending a separately defined rule.
- Un-equipped duplicate copies stay in inventory after a death. Never delete the player's whole stack.
- Emotes and profile banners are never consumed on death; their copies remain transferable and usable.
- Consumption and return are idempotent, keyed by MatchId + UserId + CopyId + authoritative DeathEventId or terminal-result operation. Duplicate callbacks, retries and recovery must not double-consume or double-return a copy.
- Disconnect and uncertain match outcomes preserve the reservation until the match-result recovery path resolves it. Disconnect is not death.

## Phase 2C — friend gifts and item-for-item trades

Follow [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]] and [[Production/Ruined Season Shop Catalog Expansion/Friend Trade and Gift UX State Machine]] exactly.

- V1 permits gifts/trades only between Roblox friends who are online in the same Ruined Season Waiting Room server. No cross-server trade, public listing, auction, currency settlement, Robux settlement or off-platform value exchange.
- Gifts are one-way copy transfers. Trades are item-for-item only. Every outgoing copy must be Available and not Equipped, MatchReserved, escrowed, consumed or otherwise restricted.
- On the server, call PolicyService:GetPolicyInfoForPlayerAsync for both participants and require `IsPaidItemTradingAllowed == true`. Use pcall and fail closed if either result is false, absent or unavailable.
- If Managed Pricing is enabled, retrieve fresh price levels for both users at final confirmation via GetUsersPriceLevelsAsync. Gift: sender level >= recipient. Trade: equal levels. Error/missing result fails closed; do not rely on stale cached levels.
- Use a durable TransferId coordinator with immutable offer fingerprint/revision, per-copy escrow, two-party confirmation, final server validation, idempotent delivery and crash recovery. Two uncoordinated sequential profile writes are not an acceptable trade implementation.
- Trade invitations never force the recipient's menu open. A non-blocking toast has Accept / Decline / Later. Later/dismiss leaves the request pending in Exchange → Pending.
- Accepting the invite is not agreeing to the items. It opens a deliberate trade session.
- Offer edits increment OfferRevision and OfferFingerprint and clear both readiness confirmations. Countdown is permitted only after both players confirm the exact same revision/fingerprint.
- Then server owns a five-second countdown. Either player can cancel. Any offer edit, disconnect, friendship change, profile lease loss, policy/price-level failure, or copy invalidation cancels/resets the countdown.
- At zero, final server validation occurs before the durable transfer commit. Timer expiry alone never means Accepted/Completed. Show success only after the TransferRecord is durably Completed. Unknown outcome shows RecoveryPending and reconciles the same TransferId.

## Phase 3 — dynamic price presentation

- Use Roblox MarketplaceService product information at runtime for the current player-specific price.
- Do not display the proposed default price from the vault as if it were the current transaction price.
- Test with Roblox Dynamic Price Check and regional-price scenarios.
- If Managed Pricing is enabled, ensure the shop UI price always matches the Roblox purchase prompt.
- Do not enable Managed Pricing or edit Creator Hub defaults automatically; report eligibility and request owner action.

## Phase 4 — UI and player trust

- Keep the shop optional and accessible without interrupting matchmaking.
- Display exact item name, category, preview, compatibility, ownership state and current platform price.
- Distinguish owned, available, earnable, draft/hidden and retired states truthfully.
- Do not expose draft items or products without approved assets and grants.
- No fake discounts, false scarcity, resetting countdowns or misleading value comparisons.
- Preserve equivalent visual quality and discovery for all five Threat identities.
- Tempest and Wildfire remain environmental presentation cosmetics, not character skins.
- No cosmetic may change hitboxes, collision, detection, movement, stealth, attack timing, hazard bounds, warning windows, damage, route availability, objective speed or counterplay.

## Phase 5 — tests and verification

Required tests:
- manifest schema and unique ProductId checks
- unique CosmeticId/SkuKey checks
- verified product type matches purchase path
- exact ProductId-to-grant mapping
- duplicate/unknown/missing ID handling
- wrong-experience ID and Creator Hub mismatch handling
- pass ownership and already-owned state
- Developer Product receipt replay and changed-payload conflict
- profile unavailable, pending receipt, reconnect and multi-server recovery
- purchase cancellation and failure
- player-specific dynamic price and UI/prompt parity
- item compatibility, equip/unequip and retirement
- no client authority over grants or ownership
- commerce kill switch prevents all purchase prompts

Run the repo's actual formatter, linter, type/static checks and tests discovered in Phase 0. Then execute Roblox Studio runtime and purchase-sandbox verification if the environment supports it. Clearly mark any unavailable verification as NOT RUN.


## Extension concept notes for Codex (draft only)

These nine additions are pricing/catalog proposals, not owner-selected candidates or asset-production authorizations:

| Draft ID | Display name | Proposed default price | Build/validation direction |
|---|---|---:|---|
| RS-SURV-031 | Signal-Bearer Jacket | 149 R$ | Weathered charcoal field shell, restrained muted-orange signal tabs and reinforced seams; no increased visibility or detection effect. |
| RS-SURV-032 | Firebreak Crew Layer | 149 R$ | Ash-grey canvas work layer, repaired cuffs and restrained ember-thread detail; no heat/fire resistance or movement effect. |
| RS-THRT-026 | Mosswater Reliquary (Warden) | 199 R$ | Moss-grey and wet-stone material pass; preserve Warden silhouette, face/hand readability and all tracking/counterplay rules. |
| RS-THRT-027 | The Closed Pavilion (Bellman) | 229 R$ | Faded dark-velvet and aged-brass presentation; preserve one signature tolling prop and identical lure/audio cues. |
| RS-THRT-028 | Quenchline Iron (Breaker) | 199 R$ | Cooled steel, water-stained soot and restrained oxide; do not change mass, apparent reach, defensive tells or attack readability. |
| RS-THRT-029 | Floodplain Static (Tempest) | 179 R$ | Storm-slate cloud layers and bounded localized utility flicker; keep hazard bounds, forecasts, route landmarks and warning states identical. |
| RS-THRT-030 | Blackwind Afterglow (Wildfire) | 179 R$ | Wind-shaped ember and smoke presentation; preserve authoritative fireline, warning windows, visibility and safe-route readability. |
| RS-EMOTE-026 | Hold the Line | 69 R$ | Brief planted stance and open-palm gesture; must not communicate a real gameplay command or alter movement/collision. |
| RS-EMOTE-027 | Radio Check | 59 R$ | Short shoulder-radio mime and return to idle; no audio, range, ping or team-information advantage. |

Treat every one of these rows as Draft / Proposed / Unselected until the owner makes a separate selection decision. Do not generate grant definitions from names alone.

## Phase 6 — owner approval and release gate

Keep `CommerceEnabled = false`, all active product maps empty, and draft listings hidden until:
- all 114 ID/product-type/listing mappings are verified;
- the category allocation and key 69 mapping are confirmed;
- all assets, provenance, CosmeticIds and grants are production accepted;
- prices are explicitly owner-approved;
- transaction, receipt, profile, UI and device QA pass;
- the owner explicitly authorizes commerce activation.

Codex must not edit live Creator Hub prices or enable commerce. Those are separate explicit owner-controlled actions.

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

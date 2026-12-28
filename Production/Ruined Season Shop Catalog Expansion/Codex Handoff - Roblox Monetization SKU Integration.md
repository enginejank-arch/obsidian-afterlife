# RUINED SEASON — Codex Handoff: Roblox Monetization SKU Integration

**Document ID:** RS-MON-CODEX-001  
**Date:** 2026-12-27  
**Status:** Ready for repository reconnaissance and implementation planning; live commerce activation prohibited  
**Primary input:** [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]]  
**Related:** [[Production/Ruined Season Shop Catalog Expansion/Roblox Monetization Research and Pricing Strategy]], [[Architecture/Ruined Season Shop and Monetization Architecture]], [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Codex Handoff Specification]]

## Objective

Prepare the actual Afterlife Roblox game repository to support the 100 owner-supplied cosmetic SKU placeholders with a deterministic, server-authoritative, auditable catalog and correct dynamic price display. Use the crosswalk as a proposed mapping, not as proof of Creator Hub listing identity. The task is to reconcile and implement safe draft data and code contracts—not to activate commerce or alter Creator Hub prices.

## Non-negotiable source of truth

- Vault repo: `enginejank-arch/obsidian-afterlife`, branch `production/ruined-season-shop-catalog-expansion`.
- Game repo: `enginejank-arch/Afterlife`. Inspect the current branch and all open shop PRs before editing. Do not assume `main` is the newest shop implementation.
- SKU crosswalk: [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]].
- Original placeholder prices are all 1. Proposed default prices are in the crosswalk. Preserve every supplied Product ID exactly.
- Placeholder keys are not proven Creator Hub product names. Key 69 was supplied as `##`; key 104 is absent.
- The crosswalk's category block mapping is provisional and must be checked against Creator Hub and any original source list.
- 5 banner concepts RS-BANNER-021–025 have no Product IDs and must remain unassigned.

## Phase 0 — repository and platform reconnaissance

Before changing code:
1. Inspect active branch, default branch, current working tree, open PRs, latest commits, CI and Rojo project mappings.
2. Inspect every shop-related module: `MonetizationCatalog`, `MonetizationService`, `ShopService`, `CosmeticCatalog`, `PlayerDataService`, profile schema/session service, shop remotes/controllers, receipt processor and startup wiring.
3. Reconcile latest source against the vault architecture and prior shop handoff. Record whether the implementation uses Passes or Developer Products.
4. Verify each of the 100 supplied IDs in the correct Creator Hub experience. Record exact listing name, product type, enabled/sale state and current platform price. Do not assume the numeric IDs are all the same product type.
5. Stop any row whose Creator Hub listing name/type/experience conflicts with the proposed crosswalk. Do not silently remap it.

Deliver a reconciliation report before data activation.

## Phase 1 — typed SKU manifest

Create a draft-only manifest with fields equivalent to:
- immutable internal `SkuKey`
- stable `CosmeticId`
- candidate ID and category
- display name
- Roblox `ProductId` (preserved exact integer)
- verified product type: `GamePass` or `DeveloperProduct`
- proposed default Robux price (metadata only; never use as runtime display price)
- exact versioned grant definition
- catalog version and grant-definition version
- production status (Draft / QA / Approved / Active / Retired / RecoveryOnly)
- asset/provenance/preview references
- compatibility and equip slot
- owner approval record

Do not merge the internal CosmeticId with the Roblox ProductId. Do not use a ProductId as the catalog's primary identity.

## Phase 2 — entitlement and receipt model

- Permanent one-time cosmetic ownership should use the existing verified Pass path where the supplied ID is confirmed to be a Game Pass.
- A verified Developer Product requires the existing single ProcessReceipt owner and deterministic versioned grant. Do not turn a repeatable product into an unbounded permanent entitlement by assumption.
- Reuse the existing durable PurchaseId idempotency, payload fingerprint, profile lease and ordered-write mechanisms where present.
- Never grant from a client purchase-finished event.
- Treat unknown IDs, mismatched ProductIds, wrong product types, duplicate mappings and conflicting grant fingerprints as hard errors requiring reconciliation.
- Retain historical receipt tombstones and recovery mappings if an item is retired.
- Do not add premium currency, loot boxes, randomized paid rewards, paid gameplay effects, subscriptions or trading.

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

## Phase 6 — owner approval and release gate

Keep `CommerceEnabled = false`, all active product maps empty, and draft listings hidden until:
- all 100 ID/product-type/listing mappings are verified;
- the category allocation and key 69 mapping are confirmed;
- all assets, provenance, CosmeticIds and grants are production accepted;
- prices are explicitly owner-approved;
- transaction, receipt, profile, UI and device QA pass;
- the owner explicitly authorizes commerce activation.

Codex must not edit live Creator Hub prices or enable commerce. Those are separate explicit owner-controlled actions.

## Required Codex report

Return:
1. branch and commit inspected;
2. 100-row Creator Hub verification matrix;
3. unresolved/conflicting/missing rows;
4. exact files changed and why;
5. catalog/grant schema and migration details;
6. test commands and actual results;
7. Studio/sandbox status;
8. rollback and receipt recovery plan;
9. remaining owner decisions;
10. explicit confirmation that no live prices, Product IDs or commerce switches were changed.

**Success criterion:** a reproducible, draft-only, correctly typed SKU-to-CosmeticId-to-grant handoff that Codex can safely implement without guessing. A populated table or passing static checks alone is not production release approval.

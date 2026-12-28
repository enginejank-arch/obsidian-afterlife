# RUINED SEASON — Codex Handoff: Roblox Monetization SKU Integration

**Document ID:** RS-MON-CODEX-001  
**Date:** 2026-12-27  
**Status:** Ready for repository reconnaissance and implementation planning; live commerce activation prohibited  
**Primary input:** [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]]  
**Related:** [[Production/Ruined Season Shop Catalog Expansion/Roblox Monetization Research and Pricing Strategy]], [[Architecture/Ruined Season Shop and Monetization Architecture]], [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Codex Handoff Specification]]

## Objective

Prepare the actual Afterlife Roblox game repository to support 114 owner-supplied cosmetic SKU placeholder IDs with a deterministic, server-authoritative, auditable catalog and correct dynamic price display. The crosswalk contains 105 existing selected concepts (100 originally mapped SKUs plus five newly mapped retained banners) and nine additional creative concept proposals that have not been owner-selected. Use all mappings as provisional until Creator Hub listing identity and product type are verified. The task is to reconcile and implement safe draft data and code contracts—not to activate commerce or alter Creator Hub prices.

## Non-negotiable source of truth

- Vault repo: `enginejank-arch/obsidian-afterlife`, branch `production/ruined-season-shop-catalog-expansion`.
- Game repo: `enginejank-arch/Afterlife`. Inspect the current branch and all open shop PRs before editing. Do not assume `main` is the newest shop implementation.
- SKU crosswalk: [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]].
- All 114 source placeholder prices are 1. Proposed default prices for 114 rows are in the crosswalk; the proposed catalog-price sum is 12,936 Robux (not a revenue forecast). Preserve every supplied Product ID exactly.
- Original keys 15–115 are mapped as before; extension keys 0–9 and 11–14 are assigned provisionally. Keys 10 and 104 are absent. Key 69 was supplied as `##`; key 1 carried the literal source-name alias `name`.
- The five previously unassigned retained banner concepts now have proposed IDs. Nine further concepts (two Survivor, five Threat, two emotes) are draft extensions, not part of the owner-selected 105-candidate pool and not production/sale approved.
- The crosswalk's original category mapping and the new creative assignments are provisional and must be verified against Creator Hub and the owner's original source list.
- 5 banner concepts RS-BANNER-021–025 have no Product IDs and must remain unassigned.

## Phase 0 — repository and platform reconnaissance

Before changing code:
1. Inspect active branch, default branch, current working tree, open PRs, latest commits, CI and Rojo project mappings.
2. Inspect every shop-related module: `MonetizationCatalog`, `MonetizationService`, `ShopService`, `CosmeticCatalog`, `PlayerDataService`, profile schema/session service, shop remotes/controllers, receipt processor and startup wiring.
3. Reconcile latest source against the vault architecture and prior shop handoff. Record whether the implementation uses Passes or Developer Products.
4. Verify each of the 114 supplied IDs in the correct Creator Hub experience. Record exact listing name, product type, enabled/sale state and current platform price. Do not assume the numeric IDs are all the same product type.
5. Stop any row whose Creator Hub listing name/type/experience conflicts with the proposed crosswalk. Do not silently remap it.

Deliver a reconciliation report before data activation.

## Phase 1 — typed SKU manifest

Create a draft-only manifest for 114 supplied Product IDs. Keep the nine new concept extensions explicitly Proposed/Unselected; they may be represented in a planning manifest, but must not be emitted into the active catalog or receive grants until the owner selects them and assets are accepted. The five added banner IDs map to existing retained candidates RS-BANNER-021–025, not new concepts.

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

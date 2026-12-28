# Ruined Season — V1 Shop Catalog Proposal

**Document ID:** RS-SHOP-CATALOG-001  
**Date:** 2026-12-27  
**Status:** Proposed item-family and SKU planning inventory; no item or price approved for sale  
**Authority:** Obsidian vault is canonical. Related: [[Architecture/Ruined Season Shop and Monetization Architecture]], [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Experience Design]].

## 1. Catalog rules

- Stable CosmeticIds are internal content identity; they are not Roblox product IDs.
- The owner has supplied 114 placeholder Product IDs and instructed that all are intended repeatable Developer Products. Preserve IDs exactly; verify exact Creator Hub listing identity, product type and experience ownership before implementation.
- The detailed 114-row product-ID-to-candidate/price mapping is maintained in [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]]. The older 18 planning rows below are not a replacement for that row-level SKU crosswalk.
- Proposed default prices are in [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]]. They are not live platform prices or sale approval.
- Every successful unique Developer Product receipt grants one additional copy unit. Repeat purchase of the same CosmeticId is allowed; there is no AlreadyOwned restriction or arbitrary per-player purchase cap.
- Survivor outfit and Threat presentation copies use match reservation and authoritative death-loss. Only the equipped/reserved unit is consumed; stored duplicates remain. Emotes and profile banners persist through death.
- Gifts/trades of Available copies are permitted with eligible Roblox friends under PolicyService and applicable Managed Pricing safeguards. V1 transfers are same Waiting Room server, online and friend-only.
- Each sellable SKU still needs final asset, rights/provenance, role/context compatibility, exact one-copy grant, stable CosmeticId, storage-safe copy inventory, localization, icon/thumbnail, support policy and QA evidence.
- No premium currency, paid random items, loot boxes, paid power, paid consumables, subscriptions, Robux/currency settlement, auctions or off-platform trade.

## 2. Proposed launch assortment

These are planning slots, not approved items or final names.

| Planning ID | Category | Concept | Compatibility | Acquisition proposal | Product ID | Price |
|---|---|---|---|---|---|---|
| RS-COS-SURV-OUTFIT-01 | Survivor | Reclaimed field uniform | Survivor | Repeatable Developer Product copy; death-loss on authoritative death | Placeholder mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-SURV-OUTFIT-02 | Survivor | Evacuation crew jacket | Survivor | Repeatable Developer Product copy; death-loss on authoritative death | Placeholder mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-SURV-OUTFIT-03 | Survivor | Weatherproof salvage kit | Survivor | Repeatable Developer Product copy; death-loss on authoritative death | Placeholder mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-THREAT-WARDEN-01 | Threat | Warden alternate presentation | Warden | Repeatable Developer Product copy; death-loss on authoritative controller death | Placeholder mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-THREAT-BELLMAN-01 | Threat | Bellman alternate presentation | Bellman | Repeatable Developer Product copy; death-loss on authoritative controller death | Placeholder mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-THREAT-BREAKER-01 | Threat | Breaker alternate presentation | Breaker | Repeatable Developer Product copy; death-loss on authoritative controller death | Placeholder mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-THREAT-TEMPEST-01 | Threat | Tempest alternate presentation | Tempest | Repeatable Developer Product copy; death-loss on authoritative controller death | Placeholder mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-THREAT-WILDFIRE-01 | Threat | Wildfire alternate presentation | Wildfire | Repeatable Developer Product copy; death-loss on authoritative controller death | Placeholder mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-EMOTE-01 | Emote | Acknowledgement gesture | Lobby | Repeatable Developer Product copy; persists through death | Mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-EMOTE-02 | Emote | Quiet salute | Lobby | Repeatable Developer Product copy; persists through death | Mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-EMOTE-03 | Emote | Sit / rest gesture | Lobby | Repeatable Developer Product copy; persists through death | Mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-EMOTE-04 | Emote | Group signal | Lobby | Repeatable Developer Product copy; persists through death | Mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-PROFILE-BANNER-01 | Profile | Junction dispatch banner | Profile | Repeatable Developer Product copy; persists through death | Mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-PROFILE-BANNER-02 | Profile | Hollow Forest banner | Profile | Repeatable Developer Product copy; persists through death | Mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-PROFILE-BANNER-03 | Profile | Rookery Fairgrounds banner | Profile | Repeatable Developer Product copy; persists through death | Mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-PROFILE-BANNER-04 | Profile | Ashglass Foundry banner | Profile | Repeatable Developer Product copy; persists through death | Mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-PROFILE-BANNER-05 | Profile | Forgotten Valley banner | Profile | Repeatable Developer Product copy; persists through death | Mapped in SKU crosswalk | Proposed in SKU crosswalk |
| RS-COS-PROFILE-BANNER-06 | Profile | Cinderline Ridge banner | Profile | Repeatable Developer Product copy; persists through death | Mapped in SKU crosswalk | Proposed in SKU crosswalk |

## 3. Bundles to evaluate

- **Survivor Field Set:** one or more Survivor cosmetics; contents must be explicit.
- **Threat Signature Set:** only consider per-threat bundles after individual item demand and art quality are validated.
- **Junction Identity Set:** profile banner plus one lobby emote.

Bundles are not automatically part of V1. They must disclose exact contents, ownership overlap behavior and a clear comparison to individual acquisition. No randomized contents.

## 4. Earnable catalog path

The same catalog may contain items marked Earnable if the final progression/reward policy defines an exact, non-purchase unlock condition. Do not invent currency prices or reward thresholds. Earned items must never require a purchase to complete core gameplay or a map.

Potential earnable families for later owner approval:
- Map/threat mastery banners.
- Match participation profile titles.
- Non-power emotes from milestones.
- Survivor and Threat role progression presentation.
- Seasonal/community achievement cosmetics, only after a sustainable event cadence is approved.

## 5. Content-production checklist per SKU

- [ ] Stable CosmeticId.
- [ ] Final approved item name and description.
- [ ] Final asset and provenance/rights.
- [ ] Role/character/context compatibility.
- [ ] Equip slot and conflict rules.
- [ ] Preview model/icon/thumbnail.
- [ ] Cosmetic-only validation (no gameplay/stat/hitbox/readability impact).
- [ ] Acquisition route and exact grant definition.
- [ ] Real platform ProductId, if paid.
- [ ] Owner-approved price and pricing mode.
- [ ] Catalog and grant-definition versions.
- [ ] Localization and accessibility review.
- [ ] Purchase/ownership/equip QA.
- [ ] Support, refund, retirement and revocation handling.

## 6. Launch recommendation

Start with a small curated launch set rather than a large low-quality catalog: three Survivor outfit concepts, five threat identity cosmetics (one per V1 threat), a small universal emote set and profile banners. Expand only after the core shop, durable ownership, receipt recovery and item-quality pipeline are proven.

No line in this proposal is an active product listing. The live MonetizationCatalog must remain empty until real IDs and approved grant definitions exist.


## Pricing research cross-reference — 27 December 2026

See [[Production/Ruined Season Shop Catalog Expansion/Roblox Monetization Research and Pricing Strategy]] for the current Roblox platform research, proposed Robux price bands, launch assortment, Managed Pricing/Regional Pricing guidance, analytics plan and owner-supplied placeholder reconciliation contract. The proposed default prices are owner-review recommendations for repeatable copies, not live Creator Hub prices. The crosswalk preserves all 114 Product IDs and source placeholder prices. Creator Hub listing identity/type/experience verification and runtime implementation remain open. Keep the active catalog empty and `CommerceEnabled=false` until the per-SKU and transaction release gates are satisfied.


## Owner SKU inventory and proposed prices

- [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]]
- [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Roblox Monetization SKU Integration]]

The owner-supplied inventory contains 114 unique Product IDs and all 114 source prices were 1. The crosswalk preserves the original 100 row mappings and prices and adds 14 extension IDs: five IDs map the remaining retained banners RS-BANNER-021–025, while nine IDs have draft concept proposals (two Survivor outfits, five Threat presentations and two emotes). Those nine concepts are not part of the owner-selected 105-candidate pool. Keys 10 and 104 are absent; key 69 was supplied as `##`; key 1 includes source-name alias `name`. All 114 IDs are intended Developer Products per owner direction, but exact Creator Hub listing identity/type/experience remains unverified. The revised one-copy-per-SKU proposed price total is 7,086 Robux, not a sales forecast or live price change. See the crosswalk for exact item names, IDs and proposed prices. No live listing, platform price, game source catalog or commerce setting has been changed.


## Salvage price cross-reference — OD-072

The proposed default Robux price for each mapped SKU now also has a proposed earned-currency price at exactly 100× that default. The 114-row crosswalk lists both values. This does not change the existing 18-item curated launch target or approve the nine new extension concepts for sale. Product type, Creator Hub identity, final assets, grant definitions and SKU-level release gates remain unresolved until verified.

Salvage is one non-premium earned currency. A Salvage purchase is an in-experience EconomyService transaction, not a Developer Product paid through MarketplaceService. The Robux route remains the repeatable Developer Product path. Both routes grant the same copy and preserve the copy/death-loss/trade policy.

Use [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]], [[Design/Progression/Ruined Season Daily and Weekly Quest Board Specification]] and [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]] for exact rules and pricing.

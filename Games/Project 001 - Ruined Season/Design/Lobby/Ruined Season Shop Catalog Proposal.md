# Ruined Season — V1 Shop Catalog Proposal

**Document ID:** RS-SHOP-CATALOG-001  
**Date:** 2026-12-27  
**Status:** Owner-mandated complete V1 launch catalog; individual SKU, asset, price and commerce approvals remain open  
**Authority:** Obsidian vault is canonical. Related: [[Architecture/Ruined Season Shop and Monetization Architecture]], [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Experience Design]].

## 1. Catalog rules

- Stable CosmeticIds are internal content identity; they are not Roblox product IDs.
- Product IDs remain blank until created in the real Creator Hub experience.
- Prices remain TBD until asset scope, price research, platform configuration and owner approval.
- Each sellable SKU needs final asset, rights/provenance, role/context compatibility, exact grant contents, entitlement model, localization, icon/thumbnail, support policy and QA evidence.
- V1 is deterministic cosmetic commerce only. No premium currency, paid random items, loot boxes, paid power, paid consumables, subscriptions or trading.

## Owner launch requirement — 27 December 2026

The owner has made the **complete V1 launch catalog mandatory for release**. This is a launch acceptance gate, not a recommendation.

- The complete approved V1 launch assortment must be present, production-finished and correctly configured before release.
- Every entry designated as launch content must have a stable CosmeticId, final approved item/asset, rights and provenance record, role/context compatibility, exact grant/entitlement definition, acquisition path, localization, icon/thumbnail, support handling and QA evidence.
- Every item must be obtainable through its intended path. Purchase paths must complete platform confirmation, server validation, durable idempotent grant, ownership refresh and equip/unequip without granting on an unverified client callback.
- Earnable entries must have an approved deterministic unlock condition and must not depend on paid power or required match progression.
- No Draft, placeholder, unavailable, misleading or unconfigured entry may be exposed as launch content.
- Future post-launch catalog expansion is not a V1 launch dependency.
- The current planning rows remain proposals until their item, asset, grant, acquisition and commercial fields are resolved. Do not invent Creator Hub IDs, prices, grant payloads or commercial terms. Any reduction or replacement of the owner-mandated launch assortment requires explicit owner approval.
- The store/catalog implementation agent retains ownership of catalog items, pricing/configuration, purchase logic and entitlement delivery. Lobby/storefront integration consumes the agent's published interfaces and does not duplicate that implementation.
- The shop and purchase pipeline must be implementation-complete for launch. Live commerce must remain fail-closed until real Creator Hub product/pass IDs, approved prices and exact grant definitions are configured and validated.

## 2. Proposed launch assortment

These are planning slots, not approved items or final names.

| Planning ID | Category | Concept | Compatibility | Acquisition proposal | Product ID | Price |
|---|---|---|---|---|---|---|
| RS-COS-SURV-OUTFIT-01 | Survivor | Reclaimed field uniform | Survivor | Direct permanent cosmetic entitlement | TBD | TBD |
| RS-COS-SURV-OUTFIT-02 | Survivor | Evacuation crew jacket | Survivor | Direct permanent cosmetic entitlement | TBD | TBD |
| RS-COS-SURV-OUTFIT-03 | Survivor | Weatherproof salvage kit | Survivor | Direct permanent cosmetic entitlement | TBD | TBD |
| RS-COS-THREAT-WARDEN-01 | Threat | Warden alternate presentation | Warden | Direct permanent cosmetic entitlement | TBD | TBD |
| RS-COS-THREAT-BELLMAN-01 | Threat | Bellman alternate presentation | Bellman | Direct permanent cosmetic entitlement | TBD | TBD |
| RS-COS-THREAT-BREAKER-01 | Threat | Breaker alternate presentation | Breaker | Direct permanent cosmetic entitlement | TBD | TBD |
| RS-COS-THREAT-TEMPEST-01 | Threat | Tempest alternate presentation | Tempest | Direct permanent cosmetic entitlement | TBD | TBD |
| RS-COS-THREAT-WILDFIRE-01 | Threat | Wildfire alternate presentation | Wildfire | Direct permanent cosmetic entitlement | TBD | TBD |
| RS-COS-EMOTE-01 | Emote | Acknowledgement gesture | Lobby | Direct cosmetic entitlement or earned unlock | TBD | TBD |
| RS-COS-EMOTE-02 | Emote | Quiet salute | Lobby | Direct cosmetic entitlement or earned unlock | TBD | TBD |
| RS-COS-EMOTE-03 | Emote | Sit / rest gesture | Lobby | Direct cosmetic entitlement or earned unlock | TBD | TBD |
| RS-COS-EMOTE-04 | Emote | Group signal | Lobby | Direct cosmetic entitlement or earned unlock | TBD | TBD |
| RS-COS-PROFILE-BANNER-01 | Profile | Junction dispatch banner | Profile | Direct cosmetic entitlement or earned unlock | TBD | TBD |
| RS-COS-PROFILE-BANNER-02 | Profile | Hollow Forest banner | Profile | Direct cosmetic entitlement or earned unlock | TBD | TBD |
| RS-COS-PROFILE-BANNER-03 | Profile | Rookery Fairgrounds banner | Profile | Direct cosmetic entitlement or earned unlock | TBD | TBD |
| RS-COS-PROFILE-BANNER-04 | Profile | Ashglass Foundry banner | Profile | Direct cosmetic entitlement or earned unlock | TBD | TBD |
| RS-COS-PROFILE-BANNER-05 | Profile | Forgotten Valley banner | Profile | Direct cosmetic entitlement or earned unlock | TBD | TBD |
| RS-COS-PROFILE-BANNER-06 | Profile | Cinderline Ridge banner | Profile | Direct cosmetic entitlement or earned unlock | TBD | TBD |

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

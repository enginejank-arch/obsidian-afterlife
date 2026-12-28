# Ruined Season — Roblox SKU Placeholder Reconciliation and Proposed Prices

**Document ID:** RS-MON-SKU-001  
**Date:** 2026-12-27  
**Branch:** `production/ruined-season-progression-economy`  
**Status:** Proposed pricing and ID crosswalk for Codex; Creator Hub product type, listing identity and ownership verification pending  
**Source:** Owner-provided placeholder inventory: original 15–115 block (repeated once and deduplicated) plus a 0–14 extension block  
**Authority:** This is a working reconciliation document. It does not activate commerce or authorize live Creator Hub price edits.

## 1. Parsing and reconciliation

- The original 15–115 block appeared twice in the first submission; the repeated copy was deduplicated. The later extension block adds 14 new IDs.
- **114 unique Product ID rows** are now reconciled: 100 original rows plus 14 extension rows. All 114 supplied source price fields are `1`.
- Original keys present: 15–103 and 105–115. Extension keys present: 0–9 and 11–14.
- Placeholder keys **10** and **104** are absent. No Product IDs are inferred for either.
- Placeholder key **69** was supplied as `##`; Product ID `3754108510` is preserved and mapped to the 25th Threat concept based on the category-block assumption. The original placeholder label remains recorded as `##`.
- Extension key **1** included the literal source name `name`; it is preserved as a source-name alias, not treated as proof of the live Creator Hub listing identity.
- All 114 supplied Product IDs are copied unchanged and unique within the submitted inventory.
- Product type (Pass vs Developer Product), exact listing name and experience ownership have **not** been verified. An ID alone does not establish product type or grant behavior.
- Original category allocation is preserved: keys 15–44 = Survivor; 45–69 = Threat; 70–94 = Emote; 95–103 and 105–115 = first 20 banners.
- Creative extension allocation: keys 0–4 provisionally fill the five remaining retained banners; keys 5–6 add two proposed Survivor concepts; keys 7–12 (excluding absent key 10) add one proposed cosmetic for each of the five Threat identities; keys 13–14 add two proposed emotes. The nine new concepts are not part of the owner-selected 105-candidate pool and are not approved for production or sale.
- All category assignments, including the creative extension allocation, must be confirmed against Creator Hub and the owner's original naming/source convention before live wiring.

## 2. Proposed price summary

| Category | Rows mapped | Proposed range | Mean proposed price |
|---|---:|---:|---:|
| Survivor outfits | 32 | 39–79 R$ | 55 R$ |
| Threat cosmetics | 30 | 59–99 R$ | 84 R$ |
| Lobby emotes | 27 | 49–89 R$ | 64 R$ |
| Profile banners | 25 | 29–49 R$ | 43 R$ |

The original 100-row names, Product IDs and source prices remain unchanged; the proposed default prices are revised for the repeatable-copy/death-loss model. The 14-row extension still uses five IDs to finish the retained banner pool and nine IDs for clearly marked draft concept proposals. The nine proposals remain unselected. Survivor outfits and Threat presentations are priced as replaceable copies because the equipped/reserved copy can be consumed on death; un-equipped duplicates remain. Emotes and profile banners persist through death. Price does not convey gameplay power. Tempest/Wildfire remain environmental Threat presentation packages, not character skins.

**Total of proposed default prices across all 114 mapped SKU rows:** 7,086 Robux. The 14-row extension contributes 896 Robux. These are catalog sums, not sales forecasts or expected revenue.

**Dual-route earned-currency pricing:** every row's proposed Salvage price is exactly 100× its proposed default Robux price. The minimum is 2,900 Salvage and the maximum is 9,900 Salvage. Across all 114 rows, the one-copy total is 708,600 Salvage. Salvage is the game's earned soft currency and is not a Developer Product payment method; Robux purchases use ProcessReceipt, while Salvage purchases use a separate atomic server-side economy transaction. If Managed Pricing changes the Robux price displayed to a player, the Salvage price stays anchored to the approved default price in this crosswalk.

## 3. Complete SKU crosswalk

| Placeholder key | Candidate ID | Category | Proposed display name | Supplied Product ID (unchanged) | Old price | Proposed default price (R$) | Proposed Salvage price (100×) |
|---:|---|---|---|---:|---:|---:|
| 0 | RS-BANNER-021 | Profile Banner | Field Notes | 3754100026 | 1 | 39 | 3900 |
| 1 | RS-BANNER-022 | Profile Banner | Search Grid (source name: `name`) | 3754099003 | 1 | 39 | 3900 |
| 2 | RS-BANNER-023 | Profile Banner | Night Watch | 3754099206 | 1 | 39 | 3900 |
| 3 | RS-BANNER-024 | Profile Banner | The Long Walk | 3754099298 | 1 | 49 | 4900 |
| 4 | RS-BANNER-025 | Profile Banner | No Safe Season | 3754099390 | 1 | 49 | 4900 |
| 5 | RS-SURV-031 (proposed) | Survivor Outfit | Signal-Bearer Jacket | 3754099463 | 1 | 59 | 5900 |
| 6 | RS-SURV-032 (proposed) | Survivor Outfit | Firebreak Crew Layer | 3754099543 | 1 | 59 | 5900 |
| 7 | RS-THRT-026 (proposed) | Threat Cosmetic — Warden | Mosswater Reliquary | 3754099603 | 1 | 89 | 8900 |
| 8 | RS-THRT-027 (proposed) | Threat Cosmetic — Bellman | The Closed Pavilion | 3754099868 | 1 | 99 | 9900 |
| 9 | RS-THRT-028 (proposed) | Threat Cosmetic — Breaker | Quenchline Iron | 3754099927 | 1 | 89 | 8900 |
| 11 | RS-THRT-029 (proposed) | Threat Cosmetic — Tempest | Floodplain Static | 3754100111 | 1 | 79 | 7900 |
| 12 | RS-THRT-030 (proposed) | Threat Cosmetic — Wildfire | Blackwind Afterglow | 3754100172 | 1 | 79 | 7900 |
| 13 | RS-EMOTE-026 (proposed) | Lobby Emote | Hold the Line | 3754100240 | 1 | 69 | 6900 |
| 14 | RS-EMOTE-027 (proposed) | Lobby Emote | Radio Check | 3754101140 | 1 | 59 | 5900 |
| 15 | RS-SURV-001 | Survivor Outfit | Reclaimed Field Uniform | 3754101207 | 1 | 49 | 4900 |
| 16 | RS-SURV-002 | Survivor Outfit | Evacuation Crew Jacket | 3754101282 | 1 | 59 | 5900 |
| 17 | RS-SURV-003 | Survivor Outfit | Weatherproof Salvage Kit | 3754101354 | 1 | 59 | 5900 |
| 18 | RS-SURV-004 | Survivor Outfit | Junction Night Shift | 3754101419 | 1 | 49 | 4900 |
| 19 | RS-SURV-005 | Survivor Outfit | Surveyor's Layer | 3754101479 | 1 | 59 | 5900 |
| 20 | RS-SURV-006 | Survivor Outfit | Foundry Shift Gear | 3754101539 | 1 | 59 | 5900 |
| 21 | RS-SURV-007 | Survivor Outfit | Fairground Groundskeeper | 3754101619 | 1 | 49 | 4900 |
| 22 | RS-SURV-008 | Survivor Outfit | Forest Ranger Remnant | 3754101714 | 1 | 59 | 5900 |
| 23 | RS-SURV-009 | Survivor Outfit | Valley Relay Technician | 3754101882 | 1 | 59 | 5900 |
| 24 | RS-SURV-010 | Survivor Outfit | Ridge Firewatch Coat | 3754101942 | 1 | 59 | 5900 |
| 25 | RS-SURV-011 | Survivor Outfit | Floodline Wader Set | 3754102007 | 1 | 79 | 7900 |
| 26 | RS-SURV-012 | Survivor Outfit | Salvage Depot Coveralls | 3754102105 | 1 | 49 | 4900 |
| 27 | RS-SURV-013 | Survivor Outfit | Dispatch Officer's Coat | 3754102174 | 1 | 59 | 5900 |
| 28 | RS-SURV-014 | Survivor Outfit | Cold Front Insulation | 3754102352 | 1 | 59 | 5900 |
| 29 | RS-SURV-015 | Survivor Outfit | Last Watch Outfit | 3754102414 | 1 | 79 | 7900 |
| 30 | RS-SURV-016 | Survivor Outfit | Rainline Courier | 3754102483 | 1 | 49 | 4900 |
| 31 | RS-SURV-017 | Survivor Outfit | County Search Team | 3754102533 | 1 | 59 | 5900 |
| 32 | RS-SURV-018 | Survivor Outfit | Abandoned Camp Outfit | 3754102617 | 1 | 39 | 3900 |
| 33 | RS-SURV-019 | Survivor Outfit | Night-Route Hoodie | 3754102662 | 1 | 39 | 3900 |
| 34 | RS-SURV-020 | Survivor Outfit | Utility Lineworker | 3754104769 | 1 | 59 | 5900 |
| 35 | RS-SURV-021 | Survivor Outfit | Emergency Shelter Volunteer | 3754108230 | 1 | 39 | 3900 |
| 36 | RS-SURV-022 | Survivor Outfit | Quarry Hauler | 3754108233 | 1 | 59 | 5900 |
| 37 | RS-SURV-023 | Survivor Outfit | Backcountry Medic | 3754108237 | 1 | 59 | 5900 |
| 38 | RS-SURV-024 | Survivor Outfit | Signal Hill Operator | 3754108251 | 1 | 59 | 5900 |
| 39 | RS-SURV-025 | Survivor Outfit | Boardwalk Custodian | 3754108262 | 1 | 39 | 3900 |
| 40 | RS-SURV-026 | Survivor Outfit | Ashfall Drifter | 3754108267 | 1 | 49 | 4900 |
| 41 | RS-SURV-027 | Survivor Outfit | River Survey Crew | 3754108273 | 1 | 59 | 5900 |
| 42 | RS-SURV-028 | Survivor Outfit | Timber Crew Flannel | 3754108278 | 1 | 39 | 3900 |
| 43 | RS-SURV-029 | Survivor Outfit | Winter Road Warden | 3754108284 | 1 | 79 | 7900 |
| 44 | RS-SURV-030 | Survivor Outfit | Junction Archive Clerk | 3754108296 | 1 | 39 | 3900 |
| 45 | RS-THRT-001 | Threat Cosmetic — Warden | Rainworn Pursuer | 3754108310 | 1 | 89 | 8900 |
| 46 | RS-THRT-002 | Threat Cosmetic — Warden | Bark and Iron | 3754108315 | 1 | 79 | 7900 |
| 47 | RS-THRT-003 | Threat Cosmetic — Warden | Research Perimeter Remnant | 3754108321 | 1 | 89 | 8900 |
| 48 | RS-THRT-004 | Threat Cosmetic — Warden | Winter Trace | 3754108327 | 1 | 79 | 7900 |
| 49 | RS-THRT-005 | Threat Cosmetic — Warden | Hollow Watcher | 3754108333 | 1 | 99 | 9900 |
| 50 | RS-THRT-006 | Threat Cosmetic — Bellman | Tarnished Midway Host | 3754108340 | 1 | 89 | 8900 |
| 51 | RS-THRT-007 | Threat Cosmetic — Bellman | Glasshouse Formal | 3754108355 | 1 | 89 | 8900 |
| 52 | RS-THRT-008 | Threat Cosmetic — Bellman | Last Performance | 3754108367 | 1 | 99 | 9900 |
| 53 | RS-THRT-009 | Threat Cosmetic — Bellman | Brass Tollkeeper | 3754108372 | 1 | 99 | 9900 |
| 54 | RS-THRT-010 | Threat Cosmetic — Bellman | Weathered Ticketmaster | 3754108385 | 1 | 79 | 7900 |
| 55 | RS-THRT-011 | Threat Cosmetic — Breaker | Ash-Caked Foundryman | 3754108392 | 1 | 89 | 8900 |
| 56 | RS-THRT-012 | Threat Cosmetic — Breaker | Oxide Platework | 3754108403 | 1 | 89 | 8900 |
| 57 | RS-THRT-013 | Threat Cosmetic — Breaker | Furnace Shift Relic | 3754108416 | 1 | 99 | 9900 |
| 58 | RS-THRT-014 | Threat Cosmetic — Breaker | Concrete and Rebar | 3754108430 | 1 | 79 | 7900 |
| 59 | RS-THRT-015 | Threat Cosmetic — Breaker | Tempered Iron | 3754108443 | 1 | 99 | 9900 |
| 60 | RS-THRT-016 | Threat Cosmetic — Tempest | Slatewater Front | 3754108451 | 1 | 69 | 6900 |
| 61 | RS-THRT-017 | Threat Cosmetic — Tempest | Grid-Failure Night | 3754108462 | 1 | 79 | 7900 |
| 62 | RS-THRT-018 | Threat Cosmetic — Tempest | Valley Cloud Shelf | 3754108468 | 1 | 69 | 6900 |
| 63 | RS-THRT-019 | Threat Cosmetic — Tempest | Silt and Surge | 3754108475 | 1 | 79 | 7900 |
| 64 | RS-THRT-020 | Threat Cosmetic — Tempest | Cold Rain Warning | 3754108485 | 1 | 59 | 5900 |
| 65 | RS-THRT-021 | Threat Cosmetic — Wildfire | Cinderwind Front | 3754108490 | 1 | 79 | 7900 |
| 66 | RS-THRT-022 | Threat Cosmetic — Wildfire | Charline Aftermath | 3754108493 | 1 | 69 | 6900 |
| 67 | RS-THRT-023 | Threat Cosmetic — Wildfire | Emberfall Evening | 3754108499 | 1 | 79 | 7900 |
| 68 | RS-THRT-024 | Threat Cosmetic — Wildfire | Smoke Shelf | 3754108505 | 1 | 89 | 8900 |
| 69 | RS-THRT-025 | Threat Cosmetic — Wildfire | Dry Ridge Season | 3754108510 | 1 | 69 | 6900 |
| 70 | RS-EMOTE-001 | Lobby Emote | Quiet Acknowledgement | 3754108516 | 1 | 49 | 4900 |
| 71 | RS-EMOTE-002 | Lobby Emote | Two-Finger Salute | 3754108521 | 1 | 49 | 4900 |
| 72 | RS-EMOTE-003 | Lobby Emote | The Long Exhale | 3754108534 | 1 | 59 | 5900 |
| 73 | RS-EMOTE-004 | Lobby Emote | Check the Map | 3754108542 | 1 | 79 | 7900 |
| 74 | RS-EMOTE-005 | Lobby Emote | Stay Close | 3754108562 | 1 | 59 | 5900 |
| 75 | RS-EMOTE-006 | Lobby Emote | Noted | 3754108576 | 1 | 59 | 5900 |
| 76 | RS-EMOTE-007 | Lobby Emote | Nervous Glance | 3754108593 | 1 | 79 | 7900 |
| 77 | RS-EMOTE-008 | Lobby Emote | Hands Up | 3754108619 | 1 | 49 | 4900 |
| 78 | RS-EMOTE-009 | Lobby Emote | Cold Hands | 3754108632 | 1 | 69 | 6900 |
| 79 | RS-EMOTE-010 | Lobby Emote | Shoulder Roll | 3754108643 | 1 | 59 | 5900 |
| 80 | RS-EMOTE-011 | Lobby Emote | Sit and Rest | 3754108657 | 1 | 89 | 8900 |
| 81 | RS-EMOTE-012 | Lobby Emote | Knees Up | 3754108693 | 1 | 89 | 8900 |
| 82 | RS-EMOTE-013 | Lobby Emote | Crossed Arms | 3754108713 | 1 | 59 | 5900 |
| 83 | RS-EMOTE-014 | Lobby Emote | Pocket Check | 3754108732 | 1 | 69 | 6900 |
| 84 | RS-EMOTE-015 | Lobby Emote | Dust Off | 3754108751 | 1 | 59 | 5900 |
| 85 | RS-EMOTE-016 | Lobby Emote | Small Wave | 3754108767 | 1 | 49 | 4900 |
| 86 | RS-EMOTE-017 | Lobby Emote | Back Again | 3754108778 | 1 | 59 | 5900 |
| 87 | RS-EMOTE-018 | Lobby Emote | Thank You | 3754108792 | 1 | 49 | 4900 |
| 88 | RS-EMOTE-019 | Lobby Emote | After You | 3754108806 | 1 | 59 | 5900 |
| 89 | RS-EMOTE-020 | Lobby Emote | Fairground Bow | 3754108821 | 1 | 79 | 7900 |
| 90 | RS-EMOTE-021 | Lobby Emote | Foundry Wipe | 3754108835 | 1 | 69 | 6900 |
| 91 | RS-EMOTE-022 | Lobby Emote | Rain Shake | 3754108849 | 1 | 69 | 6900 |
| 92 | RS-EMOTE-023 | Lobby Emote | Listening | 3754108865 | 1 | 59 | 5900 |
| 93 | RS-EMOTE-024 | Lobby Emote | Resolve | 3754108875 | 1 | 59 | 5900 |
| 94 | RS-EMOTE-025 | Lobby Emote | Lights Out | 3754108898 | 1 | 79 | 7900 |
| 95 | RS-BANNER-001 | Profile Banner | Junction After Hours | 3754108918 | 1 | 49 | 4900 |
| 96 | RS-BANNER-002 | Profile Banner | The Hollow Canopy | 3754108942 | 1 | 49 | 4900 |
| 97 | RS-BANNER-003 | Profile Banner | Rookery in Ruins | 3754108970 | 1 | 49 | 4900 |
| 98 | RS-BANNER-004 | Profile Banner | Ashglass Shift | 3754108989 | 1 | 49 | 4900 |
| 99 | RS-BANNER-005 | Profile Banner | Valley Pressure | 3754109007 | 1 | 49 | 4900 |
| 100 | RS-BANNER-006 | Profile Banner | Cinderline Horizon | 3754109019 | 1 | 49 | 4900 |
| 101 | RS-BANNER-007 | Profile Banner | Last Known Route | 3754109039 | 1 | 39 | 3900 |
| 102 | RS-BANNER-008 | Profile Banner | County Signal | 3754109051 | 1 | 39 | 3900 |
| 103 | RS-BANNER-009 | Profile Banner | Shelter Lights | 3754109063 | 1 | 39 | 3900 |
| 105 | RS-BANNER-010 | Profile Banner | The Empty Platform | 3754109079 | 1 | 39 | 3900 |
| 106 | RS-BANNER-011 | Profile Banner | Rain on Glass | 3754109114 | 1 | 29 | 2900 |
| 107 | RS-BANNER-012 | Profile Banner | Forest Perimeter | 3754109122 | 1 | 39 | 3900 |
| 108 | RS-BANNER-013 | Profile Banner | Midway Ticket Wall | 3754109137 | 1 | 39 | 3900 |
| 109 | RS-BANNER-014 | Profile Banner | Brass and Velvet | 3754109152 | 1 | 49 | 4900 |
| 110 | RS-BANNER-015 | Profile Banner | Foundry Blueprints | 3754109164 | 1 | 39 | 3900 |
| 111 | RS-BANNER-016 | Profile Banner | Oxide Layers | 3754109175 | 1 | 39 | 3900 |
| 112 | RS-BANNER-017 | Profile Banner | Floodline Marker | 3754109192 | 1 | 39 | 3900 |
| 113 | RS-BANNER-018 | Profile Banner | Cloud Shelf | 3754109202 | 1 | 49 | 4900 |
| 114 | RS-BANNER-019 | Profile Banner | Dry Ridge Grass | 3754109100 | 1 | 29 | 2900 |
| 115 | RS-BANNER-020 | Profile Banner | Firebreak | 3754108377 | 1 | 49 | 4900 |

## 4. Extension concepts and missing source rows

The five remaining retained banner concepts are now provisionally mapped to the newly supplied keys 0–4:
- RS-BANNER-021 — Field Notes (key 0)
- RS-BANNER-022 — Search Grid (key 1; supplied source-name alias: `name`)
- RS-BANNER-023 — Night Watch (key 2)
- RS-BANNER-024 — The Long Walk (key 3)
- RS-BANNER-025 — No Safe Season (key 4)

The other nine extension IDs have been given provisional creative catalog concepts to use the owner's additional placeholders without altering the existing 105-candidate decision record:
- RS-SURV-031 — Signal-Bearer Jacket (key 5; proposed, not owner-selected)
- RS-SURV-032 — Firebreak Crew Layer (key 6; proposed, not owner-selected)
- RS-THRT-026 — Mosswater Reliquary / Warden (key 7; proposed, not owner-selected)
- RS-THRT-027 — The Closed Pavilion / Bellman (key 8; proposed, not owner-selected)
- RS-THRT-028 — Quenchline Iron / Breaker (key 9; proposed, not owner-selected)
- RS-THRT-029 — Floodplain Static / Tempest (key 11; proposed, not owner-selected)
- RS-THRT-030 — Blackwind Afterglow / Wildfire (key 12; proposed, not owner-selected)
- RS-EMOTE-026 — Hold the Line (key 13; proposed, not owner-selected)
- RS-EMOTE-027 — Radio Check (key 14; proposed, not owner-selected)

These nine proposals are pricing/catalog placeholders only. They need owner selection, design briefs, final assets, provenance, grant definitions and normal production/sale gates before they can be implemented or sold. Their IDs are not evidence that the live Creator Hub listings actually represent those concepts.

Placeholder keys **10** and **104** are missing source rows, not licenses to allocate IDs. Do not shift any existing mapping. Placeholder key **69** remains recorded as the supplied label `##`.

## 5. Pricing rationale — repeatable copies and death-loss

- **Survivor outfits (39–79 R$):** lower replacement-stock pricing. One copy is reserved for the match and consumed only if its wearer is authoritatively declared dead. Survive/escape returns it; stored duplicates are unaffected.
- **Character Threat cosmetics (79–99 R$):** Warden, Bellman and Breaker copies are premium role-expression stock but remain exposed to death-loss while equipped/reserved. The upper price tier is reserved for the most distinctive authored materials/props and additional readability QA.
- **Environmental Threat presentations (59–89 R$):** Tempest and Wildfire are environment-wide presentation packages, not character skins. The reserved copy is consumed only on an authoritative Threat Controller/player death or elimination event.
- **Emotes (49–89 R$):** persistent, repeatable and transferable social-expression copies. They are not lost on death.
- **Profile banners (29–49 R$):** persistent, repeatable and transferable static identity copies. They are not lost on death.

Every successfully processed new Developer Product receipt grants one additional copy, even when the player already has copies. The price total is one copy of each catalog SKU, not expected revenue or a sales forecast. These are recommended default prices only; Creator Hub prices remain unchanged until separately approved and manually updated. Revisit the bands using purchase conversion, repurchase frequency, death-loss rate, gifting/trading volume, retention and refund/support data after a sufficiently large live sample exists.

## 5A. Salvage acquisition route

Every active, fully verified SKU has two separate purchase actions: Robux through its mapped Developer Product receipt, and Salvage through the in-experience EconomyService. A successful action grants exactly one additional copy. Repeated new Developer Product receipts and repeated new Salvage transaction IDs may grant repeated copies.

The Salvage cost is fixed by the crosswalk's 100× rule and is server-owned. The client submits only CosmeticId, CatalogVersion and RequestId; it never submits a price or wallet balance. One atomic PlayerDataService mutation must debit Salvage and increment the copy count together. Do not split payment and grant into separate writes. Salvage cannot be gifted or transferred and no Salvage bundles are in scope.

Roblox regional/optimized Robux prices are displayed from the player's current platform price. They do not change this crosswalk's default-price-based Salvage reference unless a separately reviewed catalog version changes both values.

## 6. Codex integration contract

Codex must:

1. Inspect the current game repository, current source branch and latest shop PR before editing. Reconcile the vault against `enginejank-arch/Afterlife`, especially `feature/ruined-season-junction-shop-area-sync`, rather than assuming `main` is current.
2. Verify all 114 supplied IDs in the correct Creator Hub experience. The owner intends all supplied IDs to be repeatable Developer Products. Record exact listing name, type, experience, sale state and current price. Any Pass, unknown listing, or wrong-experience ID is a hard stop for that row.
3. Preserve every supplied Product ID. Never convert a Developer Product ID into a Pass ID or silently remap a listing.
4. Implement one-copy-per-receipt grants through the existing single ProcessReceipt owner. PurchaseId idempotency must prevent replay duplication while allowing genuinely new receipts for the same ProductId to grant additional copies. Remove AlreadyOwned purchase blocking.
5. Replace Boolean permanent ownership with copy-aware inventory: CopyId, CosmeticId, available/reserved/equipped/escrowed/consumed state, source transaction and versioned provenance. Quantity displays may aggregate identical available copies; server records remain individually addressable.
6. Plan and test the existing schema-v2 to copy-aware schema-v3 migration with explicit rollback/drain/compatibility strategy. Never invent provenance for legacy Boolean ownership or rewrite live profiles without a proven migration.
7. Reserve one selected Survivor outfit or Threat presentation copy against a MatchId. Consume only that exact copy on an authoritative death/elimination event. Return it after survival/escape. Disconnect, uncertain result, or server shutdown is not death. Stored duplicate copies remain. Emotes and banners are never death-consumed.
8. Implement gifts/trades only between Roblox friends in the same Waiting Room server for V1. Require `PolicyService:GetPolicyInfoForPlayerAsync` to return `IsPaidItemTradingAllowed == true` for both parties at final confirmation. Fail closed on false, missing or failed results.
9. If Managed Pricing is enabled, obtain fresh `GetUsersPriceLevelsAsync` results at final confirmation: gift sender price level must be greater than or equal to recipient; item-for-item trade participants must have equal levels. Fail closed on errors/missing values and do not rely on stale cache.
10. Use a durable TransferId state machine with immutable offer revision/fingerprint, escrow, two-party agreement, five-second server countdown, final validation, idempotent recipient delivery and crash recovery. No direct pair of uncoordinated profile writes.
11. **Trade invitations must not forcibly open a menu.** Deliver a small non-blocking invite toast with Accept, Decline and Later. Dismissing/Later leaves the invite pending until expiry. A persistent Exchange icon/tab exposes pending invitations and lets the recipient accept later. Accepting is an explicit player action; only then does a focused trade panel open.
12. A trade countdown begins only after both players have confirmed the exact same offer revision. The server owns the five-second deadline. Either party may cancel. Any offer edit, disconnect, policy failure, friendship change, invalid copy, profile lease loss or eligibility change cancels/resets the countdown. At zero, the server revalidates all conditions and commits; the timer reaching zero alone is not success.
13. Keep the Exchange menu, shop, inventory, invite toast and trade panel inside the shared Ruined Season UI design system. Do not add competing visual languages. Support touch, gamepad, keyboard/mouse, preferred input switching, safe areas, narrow aspect ratios, readable text and deterministic focus order.
14. Display current player-specific platform prices; the proposed default prices in the crosswalk are not runtime price values and do not authorize Creator Hub edits.
15. Keep all catalog rows Draft/hidden until verified IDs, final assets, copy grants, schema migration, transfer/death-loss logic, UI and device QA, support/recovery and owner release gates pass.
16. Keep `CommerceEnabled = false` and active product maps empty until all verification and release gates pass and the owner explicitly authorizes commerce activation.

## 7. Release status

- [x] Owner-provided list parsed and duplicate block deduplicated.
- [x] 114 Product ID strings preserved verbatim; no IDs changed.
- [x] Original 100-row crosswalk and prices preserved.
- [x] Fourteen extension IDs mapped to five retained banners and nine draft concept proposals.
- [x] Missing keys 10 and 104, source label `name` on key 1, and anomalous key 69 label `##` disclosed.
- [ ] Verify all 114 product types and listing identities in Creator Hub.
- [ ] Verify each ID belongs to the correct experience.
- [ ] Confirm the original placeholder-key/category mapping and creative extension allocation against the original source convention.
- [ ] Final assets, CosmeticIds, grants and preview evidence approved.
- [ ] Runtime price retrieval and Managed Pricing compatibility tested.
- [ ] Purchase/receipt/ownership recovery tests passed.
- [ ] Owner approves exact final prices and SKU activation.
- [ ] Owner explicitly enables commerce.

**No live Roblox price, Product ID, Creator Hub listing, or game source catalog has been changed by this document. The nine new concepts are draft proposals, not accepted candidates.**

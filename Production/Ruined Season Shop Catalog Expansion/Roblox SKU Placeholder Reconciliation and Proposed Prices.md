# Ruined Season — Roblox SKU Placeholder Reconciliation and Proposed Prices

**Document ID:** RS-MON-SKU-001  
**Date:** 2026-12-27  
**Branch:** `production/ruined-season-shop-catalog-expansion`  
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
| Survivor outfits | 32 | 99–179 R$ | 139 R$ |
| Threat cosmetics | 30 | 129–249 R$ | 190 R$ |
| Lobby emotes | 27 | 49–89 R$ | 64 R$ |
| Profile banners | 25 | 29–49 R$ | 43 R$ |

The original 100-row mapping remains unchanged. The 14-row extension uses five IDs to finish the existing banner pool and nine IDs for clearly marked new concept proposals. Those nine proposals carry draft IDs and are not owner-selected production candidates. The schedule uses a tiered value model: low-friction static banners and simple emotes, mid-tier full Survivor looks, and premium authored Threat presentations. Price is not a measure of gameplay power. Tempest/Wildfire remain environmental Threat systems, not character skins.

**Total of proposed default prices across all 114 mapped SKU rows:** 12,936 Robux. The new 14-row extension contributes 1,626 Robux. These are catalog sums, not sales forecasts or expected revenue.

## 3. Complete SKU crosswalk

| Placeholder key | Candidate ID | Category | Proposed display name | Supplied Product ID (unchanged) | Old price | Proposed default price (R$) |
|---:|---|---|---|---:|---:|---:|
| 0 | RS-BANNER-021 | Profile Banner | Field Notes | 3754100026 | 1 | 39 |
| 1 | RS-BANNER-022 | Profile Banner | Search Grid (source name: `name`) | 3754099003 | 1 | 39 |
| 2 | RS-BANNER-023 | Profile Banner | Night Watch | 3754099206 | 1 | 39 |
| 3 | RS-BANNER-024 | Profile Banner | The Long Walk | 3754099298 | 1 | 49 |
| 4 | RS-BANNER-025 | Profile Banner | No Safe Season | 3754099390 | 1 | 49 |
| 5 | RS-SURV-031 (proposed) | Survivor Outfit | Signal-Bearer Jacket | 3754099463 | 1 | 149 |
| 6 | RS-SURV-032 (proposed) | Survivor Outfit | Firebreak Crew Layer | 3754099543 | 1 | 149 |
| 7 | RS-THRT-026 (proposed) | Threat Cosmetic — Warden | Mosswater Reliquary | 3754099603 | 1 | 199 |
| 8 | RS-THRT-027 (proposed) | Threat Cosmetic — Bellman | The Closed Pavilion | 3754099868 | 1 | 229 |
| 9 | RS-THRT-028 (proposed) | Threat Cosmetic — Breaker | Quenchline Iron | 3754099927 | 1 | 199 |
| 11 | RS-THRT-029 (proposed) | Threat Cosmetic — Tempest | Floodplain Static | 3754100111 | 1 | 179 |
| 12 | RS-THRT-030 (proposed) | Threat Cosmetic — Wildfire | Blackwind Afterglow | 3754100172 | 1 | 179 |
| 13 | RS-EMOTE-026 (proposed) | Lobby Emote | Hold the Line | 3754100240 | 1 | 69 |
| 14 | RS-EMOTE-027 (proposed) | Lobby Emote | Radio Check | 3754101140 | 1 | 59 |
| 15 | RS-SURV-001 | Survivor Outfit | Reclaimed Field Uniform | 3754101207 | 1 | 129 |
| 16 | RS-SURV-002 | Survivor Outfit | Evacuation Crew Jacket | 3754101282 | 1 | 149 |
| 17 | RS-SURV-003 | Survivor Outfit | Weatherproof Salvage Kit | 3754101354 | 1 | 149 |
| 18 | RS-SURV-004 | Survivor Outfit | Junction Night Shift | 3754101419 | 1 | 129 |
| 19 | RS-SURV-005 | Survivor Outfit | Surveyor's Layer | 3754101479 | 1 | 149 |
| 20 | RS-SURV-006 | Survivor Outfit | Foundry Shift Gear | 3754101539 | 1 | 149 |
| 21 | RS-SURV-007 | Survivor Outfit | Fairground Groundskeeper | 3754101619 | 1 | 129 |
| 22 | RS-SURV-008 | Survivor Outfit | Forest Ranger Remnant | 3754101714 | 1 | 149 |
| 23 | RS-SURV-009 | Survivor Outfit | Valley Relay Technician | 3754101882 | 1 | 149 |
| 24 | RS-SURV-010 | Survivor Outfit | Ridge Firewatch Coat | 3754101942 | 1 | 149 |
| 25 | RS-SURV-011 | Survivor Outfit | Floodline Wader Set | 3754102007 | 1 | 179 |
| 26 | RS-SURV-012 | Survivor Outfit | Salvage Depot Coveralls | 3754102105 | 1 | 129 |
| 27 | RS-SURV-013 | Survivor Outfit | Dispatch Officer's Coat | 3754102174 | 1 | 149 |
| 28 | RS-SURV-014 | Survivor Outfit | Cold Front Insulation | 3754102352 | 1 | 149 |
| 29 | RS-SURV-015 | Survivor Outfit | Last Watch Outfit | 3754102414 | 1 | 179 |
| 30 | RS-SURV-016 | Survivor Outfit | Rainline Courier | 3754102483 | 1 | 129 |
| 31 | RS-SURV-017 | Survivor Outfit | County Search Team | 3754102533 | 1 | 149 |
| 32 | RS-SURV-018 | Survivor Outfit | Abandoned Camp Outfit | 3754102617 | 1 | 99 |
| 33 | RS-SURV-019 | Survivor Outfit | Night-Route Hoodie | 3754102662 | 1 | 99 |
| 34 | RS-SURV-020 | Survivor Outfit | Utility Lineworker | 3754104769 | 1 | 149 |
| 35 | RS-SURV-021 | Survivor Outfit | Emergency Shelter Volunteer | 3754108230 | 1 | 99 |
| 36 | RS-SURV-022 | Survivor Outfit | Quarry Hauler | 3754108233 | 1 | 149 |
| 37 | RS-SURV-023 | Survivor Outfit | Backcountry Medic | 3754108237 | 1 | 149 |
| 38 | RS-SURV-024 | Survivor Outfit | Signal Hill Operator | 3754108251 | 1 | 149 |
| 39 | RS-SURV-025 | Survivor Outfit | Boardwalk Custodian | 3754108262 | 1 | 99 |
| 40 | RS-SURV-026 | Survivor Outfit | Ashfall Drifter | 3754108267 | 1 | 129 |
| 41 | RS-SURV-027 | Survivor Outfit | River Survey Crew | 3754108273 | 1 | 149 |
| 42 | RS-SURV-028 | Survivor Outfit | Timber Crew Flannel | 3754108278 | 1 | 99 |
| 43 | RS-SURV-029 | Survivor Outfit | Winter Road Warden | 3754108284 | 1 | 179 |
| 44 | RS-SURV-030 | Survivor Outfit | Junction Archive Clerk | 3754108296 | 1 | 99 |
| 45 | RS-THRT-001 | Threat Cosmetic — Warden | Rainworn Pursuer | 3754108310 | 1 | 199 |
| 46 | RS-THRT-002 | Threat Cosmetic — Warden | Bark and Iron | 3754108315 | 1 | 179 |
| 47 | RS-THRT-003 | Threat Cosmetic — Warden | Research Perimeter Remnant | 3754108321 | 1 | 199 |
| 48 | RS-THRT-004 | Threat Cosmetic — Warden | Winter Trace | 3754108327 | 1 | 179 |
| 49 | RS-THRT-005 | Threat Cosmetic — Warden | Hollow Watcher | 3754108333 | 1 | 229 |
| 50 | RS-THRT-006 | Threat Cosmetic — Bellman | Tarnished Midway Host | 3754108340 | 1 | 199 |
| 51 | RS-THRT-007 | Threat Cosmetic — Bellman | Glasshouse Formal | 3754108355 | 1 | 199 |
| 52 | RS-THRT-008 | Threat Cosmetic — Bellman | Last Performance | 3754108367 | 1 | 229 |
| 53 | RS-THRT-009 | Threat Cosmetic — Bellman | Brass Tollkeeper | 3754108372 | 1 | 249 |
| 54 | RS-THRT-010 | Threat Cosmetic — Bellman | Weathered Ticketmaster | 3754108385 | 1 | 179 |
| 55 | RS-THRT-011 | Threat Cosmetic — Breaker | Ash-Caked Foundryman | 3754108392 | 1 | 199 |
| 56 | RS-THRT-012 | Threat Cosmetic — Breaker | Oxide Platework | 3754108403 | 1 | 199 |
| 57 | RS-THRT-013 | Threat Cosmetic — Breaker | Furnace Shift Relic | 3754108416 | 1 | 229 |
| 58 | RS-THRT-014 | Threat Cosmetic — Breaker | Concrete and Rebar | 3754108430 | 1 | 179 |
| 59 | RS-THRT-015 | Threat Cosmetic — Breaker | Tempered Iron | 3754108443 | 1 | 229 |
| 60 | RS-THRT-016 | Threat Cosmetic — Tempest | Slatewater Front | 3754108451 | 1 | 149 |
| 61 | RS-THRT-017 | Threat Cosmetic — Tempest | Grid-Failure Night | 3754108462 | 1 | 179 |
| 62 | RS-THRT-018 | Threat Cosmetic — Tempest | Valley Cloud Shelf | 3754108468 | 1 | 149 |
| 63 | RS-THRT-019 | Threat Cosmetic — Tempest | Silt and Surge | 3754108475 | 1 | 179 |
| 64 | RS-THRT-020 | Threat Cosmetic — Tempest | Cold Rain Warning | 3754108485 | 1 | 129 |
| 65 | RS-THRT-021 | Threat Cosmetic — Wildfire | Cinderwind Front | 3754108490 | 1 | 179 |
| 66 | RS-THRT-022 | Threat Cosmetic — Wildfire | Charline Aftermath | 3754108493 | 1 | 149 |
| 67 | RS-THRT-023 | Threat Cosmetic — Wildfire | Emberfall Evening | 3754108499 | 1 | 179 |
| 68 | RS-THRT-024 | Threat Cosmetic — Wildfire | Smoke Shelf | 3754108505 | 1 | 199 |
| 69 | RS-THRT-025 | Threat Cosmetic — Wildfire | Dry Ridge Season | 3754108510 | 1 | 149 |
| 70 | RS-EMOTE-001 | Lobby Emote | Quiet Acknowledgement | 3754108516 | 1 | 49 |
| 71 | RS-EMOTE-002 | Lobby Emote | Two-Finger Salute | 3754108521 | 1 | 49 |
| 72 | RS-EMOTE-003 | Lobby Emote | The Long Exhale | 3754108534 | 1 | 59 |
| 73 | RS-EMOTE-004 | Lobby Emote | Check the Map | 3754108542 | 1 | 79 |
| 74 | RS-EMOTE-005 | Lobby Emote | Stay Close | 3754108562 | 1 | 59 |
| 75 | RS-EMOTE-006 | Lobby Emote | Noted | 3754108576 | 1 | 59 |
| 76 | RS-EMOTE-007 | Lobby Emote | Nervous Glance | 3754108593 | 1 | 79 |
| 77 | RS-EMOTE-008 | Lobby Emote | Hands Up | 3754108619 | 1 | 49 |
| 78 | RS-EMOTE-009 | Lobby Emote | Cold Hands | 3754108632 | 1 | 69 |
| 79 | RS-EMOTE-010 | Lobby Emote | Shoulder Roll | 3754108643 | 1 | 59 |
| 80 | RS-EMOTE-011 | Lobby Emote | Sit and Rest | 3754108657 | 1 | 89 |
| 81 | RS-EMOTE-012 | Lobby Emote | Knees Up | 3754108693 | 1 | 89 |
| 82 | RS-EMOTE-013 | Lobby Emote | Crossed Arms | 3754108713 | 1 | 59 |
| 83 | RS-EMOTE-014 | Lobby Emote | Pocket Check | 3754108732 | 1 | 69 |
| 84 | RS-EMOTE-015 | Lobby Emote | Dust Off | 3754108751 | 1 | 59 |
| 85 | RS-EMOTE-016 | Lobby Emote | Small Wave | 3754108767 | 1 | 49 |
| 86 | RS-EMOTE-017 | Lobby Emote | Back Again | 3754108778 | 1 | 59 |
| 87 | RS-EMOTE-018 | Lobby Emote | Thank You | 3754108792 | 1 | 49 |
| 88 | RS-EMOTE-019 | Lobby Emote | After You | 3754108806 | 1 | 59 |
| 89 | RS-EMOTE-020 | Lobby Emote | Fairground Bow | 3754108821 | 1 | 79 |
| 90 | RS-EMOTE-021 | Lobby Emote | Foundry Wipe | 3754108835 | 1 | 69 |
| 91 | RS-EMOTE-022 | Lobby Emote | Rain Shake | 3754108849 | 1 | 69 |
| 92 | RS-EMOTE-023 | Lobby Emote | Listening | 3754108865 | 1 | 59 |
| 93 | RS-EMOTE-024 | Lobby Emote | Resolve | 3754108875 | 1 | 59 |
| 94 | RS-EMOTE-025 | Lobby Emote | Lights Out | 3754108898 | 1 | 79 |
| 95 | RS-BANNER-001 | Profile Banner | Junction After Hours | 3754108918 | 1 | 49 |
| 96 | RS-BANNER-002 | Profile Banner | The Hollow Canopy | 3754108942 | 1 | 49 |
| 97 | RS-BANNER-003 | Profile Banner | Rookery in Ruins | 3754108970 | 1 | 49 |
| 98 | RS-BANNER-004 | Profile Banner | Ashglass Shift | 3754108989 | 1 | 49 |
| 99 | RS-BANNER-005 | Profile Banner | Valley Pressure | 3754109007 | 1 | 49 |
| 100 | RS-BANNER-006 | Profile Banner | Cinderline Horizon | 3754109019 | 1 | 49 |
| 101 | RS-BANNER-007 | Profile Banner | Last Known Route | 3754109039 | 1 | 39 |
| 102 | RS-BANNER-008 | Profile Banner | County Signal | 3754109051 | 1 | 39 |
| 103 | RS-BANNER-009 | Profile Banner | Shelter Lights | 3754109063 | 1 | 39 |
| 105 | RS-BANNER-010 | Profile Banner | The Empty Platform | 3754109079 | 1 | 39 |
| 106 | RS-BANNER-011 | Profile Banner | Rain on Glass | 3754109114 | 1 | 29 |
| 107 | RS-BANNER-012 | Profile Banner | Forest Perimeter | 3754109122 | 1 | 39 |
| 108 | RS-BANNER-013 | Profile Banner | Midway Ticket Wall | 3754109137 | 1 | 39 |
| 109 | RS-BANNER-014 | Profile Banner | Brass and Velvet | 3754109152 | 1 | 49 |
| 110 | RS-BANNER-015 | Profile Banner | Foundry Blueprints | 3754109164 | 1 | 39 |
| 111 | RS-BANNER-016 | Profile Banner | Oxide Layers | 3754109175 | 1 | 39 |
| 112 | RS-BANNER-017 | Profile Banner | Floodline Marker | 3754109192 | 1 | 39 |
| 113 | RS-BANNER-018 | Profile Banner | Cloud Shelf | 3754109202 | 1 | 49 |
| 114 | RS-BANNER-019 | Profile Banner | Dry Ridge Grass | 3754109100 | 1 | 29 |
| 115 | RS-BANNER-020 | Profile Banner | Firebreak | 3754108377 | 1 | 49 |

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

## 5. Pricing rationale

- **Survivor outfits:** 99 R$ entry points for simpler/less elaborate looks; 129–149 R$ for standard authored outfit sets; 179 R$ for more distinctive layered or specialized visual construction. No gameplay/statistical effect.
- **Character Threat cosmetics:** 179–249 R$ depending on material/prop/visual authoring scope. The premium tier is reserved for the most distinct, high-effort variants. Warden/Bellman/Breaker identity and attack readability remain intact.
- **Environmental Threat presentations:** 129–199 R$ for a coherent environment-wide visual presentation with state parity and extensive readability QA. The lower 129 R$ tier is for restrained variants; the 199 R$ tier is reserved for the most elaborate presentation. Never change hazard bounds, warning windows, damage, routes or counterplay.
- **Emotes:** 49 R$ for simple social gestures; 59–69 R$ for moderate acting; 79–89 R$ for more involved poses/loops requiring additional animation and interruption QA.
- **Profile banners:** 29–49 R$ for static artwork, with the most distinctive map/identity compositions at 49 R$.

These are initial owner-review prices, not data-optimized values. Revisit after actual shop funnel and retention evidence exists. Avoid fake discounts, false scarcity and pressure timers.

## 6. Codex integration contract

Codex must:

1. Inspect the actual checked-out game repository, active branch, current Shop/CosmeticCatalog, MonetizationCatalog, ShopService, MonetizationService, PlayerDataService, receipt path, profile schema, UI price display and Rojo mappings before editing.
2. Confirm every supplied Product ID in the correct Creator Hub experience and record whether it is a Game Pass or Developer Product. Never infer type from numeric ID format.
3. Reconcile the source key and Product ID to the exact intended candidate and exact grant. If Creator Hub name/type disagrees with this mapping, stop that row and report the conflict; do not silently remap.
4. Treat proposed prices in this file as default-price recommendations only. Do not call Roblox APIs to alter Creator Hub prices. That is a separate owner-authorized platform action.
5. For permanent cosmetic ownership, prefer the existing pass-backed permanent entitlement architecture where the verified product type is a Pass. Do not turn a Developer Product into a permanent cosmetic grant without an explicitly designed, idempotent receipt grant.
6. If any Developer Product is used, use the existing single ProcessReceipt owner, exact ProductId-to-versioned-grant mapping, durable PurchaseId idempotency, replay/conflict checks, and profile lease/ordered-write protections. Never grant from client-side purchase-finished events.
7. Use runtime MarketplaceService product information to display player-specific current prices. Never hard-code the default price in client UI; Managed Pricing/regional price can differ.
8. Preserve unknown, duplicate, missing, retired and out-of-pool rows in a reconciliation report. Do not fabricate Product IDs, grant definitions, asset IDs or purchase status.
9. Keep all catalog rows Draft/hidden until final assets, stable CosmeticIds, exact grants, verified IDs/types, receipt/ownership QA and owner approval are complete.
10. Keep `CommerceEnabled = false` and active product maps empty until all release gates pass and the owner explicitly authorizes activation.
11. Add tests for unknown IDs, wrong product type, duplicate ProductId, mismatched grant, missing profile, receipt replay, changed payload fingerprint, already-owned pass, cancellation, pending receipt, reconnect, multi-server recovery and price/UI parity.
12. Return a row-by-row audit with changed files, test commands/results, unresolved rows and evidence. Static source inspection is not a substitute for Luau analysis, Studio runtime, sandbox purchase and published verification.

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

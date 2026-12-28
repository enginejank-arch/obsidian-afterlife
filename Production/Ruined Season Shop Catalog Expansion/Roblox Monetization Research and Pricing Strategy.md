# Ruined Season — Roblox Monetization Research and Pricing Strategy

**Document ID:** RS-MON-RESEARCH-001  
**Date:** 2026-12-27  
**Status:** Research-backed pricing proposal and 114-row owner-inventory crosswalk completed; exact SKU mapping and prices remain subject to Creator Hub verification and owner release approval  
**Authority:** Obsidian vault is canonical. This document supplements the Shop Catalog Proposal, Shop Experience Design, Shop and Monetization Architecture, and 105-Candidate Cosmetic Expansion Tracker.

> **Truth boundary:** This is a pricing and monetization recommendation, not approval to activate commerce. It does not change Product IDs, grant definitions, catalog activation, or `CommerceEnabled`. Existing placeholder names, prices and IDs must be reconciled from the owner-supplied source before SKU-level edits.

## 1. Executive recommendation

Ruined Season should launch with a compact, high-quality, deterministic cosmetic shop rather than exposing the entire 105-concept pool at once.

Recommended commercial posture:

- Free-to-play core experience; all maps, roles, objectives, counterplay, progression access and essential social functions remain available without purchase.
- Paid inventory is expression-only: Survivor outfits, Threat presentation cosmetics, lobby emotes and profile banners.
- Permanent cosmetics should use a one-time durable entitlement model. Roblox Passes are the leading candidate for permanent one-time entitlements; validate each supplied SKU's existing product type before mapping.
- Developer Products are not the default for permanent cosmetics. Reserve them for a later, explicitly approved repeatable product use case.
- No premium currency, paid random rewards, loot boxes, gameplay power, paid consumables, subscriptions or trading in V1.
- Price presentation must be platform-derived and dynamic. Never hard-code a Robux amount into the client UI.
- Keep the 105 candidates as the creative pipeline. Curate a smaller launch assortment, then expand based on production quality, player demand and analytics.

## 2. Vault cross-reference and authority reconciliation

The pricing plan must remain subordinate to these canonical project authorities:

1. `Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Catalog Proposal.md`
   - Explicitly says prices and Product IDs remain TBD until platform setup, research and owner approval.
   - Recommends a small launch set: three Survivor concepts, five Threat identities, a small emote set and profile banners.
   - Requires exact grants, stable CosmeticIds, compatibility, provenance and QA per SKU.
2. `Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Experience Design.md`
   - Requires transparent value, preview, ownership state, compatibility and current platform price.
   - Rejects pay-to-win, fake scarcity, misleading discounts, pressure tactics and paid random rewards.
   - Requires the shop to remain optional and never obstruct the lobby or matchmaking.
3. `Architecture/Ruined Season Shop and Monetization Architecture.md`
   - Separates product IDs, grant definitions, CosmeticIds, durable ownership, receipt processing and presentation.
   - Requires versioned grant definitions, idempotent receipts, durable grant recovery and server-authoritative ownership.
   - Explicitly keeps `CommerceEnabled = false` and product catalogs empty until approval and complete SKU packets exist.
4. `Production/Ruined Season Shop Catalog Expansion/Cosmetic Expansion Master Tracker - 105 Candidates.md`
   - Tracks 30 Survivor outfits, 25 Threat cosmetics, 25 emotes and 25 profile banners.
   - KEEP means retained for design/curation, not accepted production assets or approved sale listings.
5. `Development Intelligence/Portfolio Decision Ledger.md`
   - A recommendation must not be converted into an accepted owner decision without explicit approval.

The five Threat identities must remain balanced: Warden, Bellman, Breaker, Tempest and Wildfire. Tempest and Wildfire are environmental presentation systems, not humanoid skins. Their premium value must come from authored environmental presentation and state-compatible effects—not a character-skin label or gameplay advantage.

## 3. Current Roblox platform findings

Research checked against Roblox Creator Hub documentation available on 27 December 2026.

### 3.1 Managed Pricing

Roblox Managed Pricing combines price optimization and regional pricing under one opt-in. Price optimization tests different prices with user cohorts and recommends changes based on observed performance. Roblox applies optimized changes only when the test produces positive incremental total revenue. Tests recur at least every 90 days or sooner when the system identifies a need.

Important eligibility limitation: Roblox says a successful optimization test generally requires approximately 60,000 product transactions over the previous 30 days. A new or low-volume experience should not assume it will qualify immediately.

Implementation consequences:
- Use platform APIs to retrieve current prices at runtime.
- Run Roblox's Dynamic Price Check before enabling price optimization.
- Do not use hard-coded client price labels.
- Review Managed Pricing eligibility and item enrollment in Creator Hub after products exist.
- Treat Roblox optimization as a later evidence-based refinement, not a substitute for initial price strategy.

Official references:
- https://create.roblox.com/docs/production/monetization/managed-pricing
- https://create.roblox.com/docs/production/monetization/price-optimization

### 3.2 Regional pricing

Managed Pricing can set regional prices using purchasing power, exchange rates and local spending behavior. Roblox states that regional prices are bounded between 30% and 100% of the default price. Economic location is determined from multiple signals and may differ from account location.

Implementation consequences:
- Display the current player-specific platform price, not a cached global amount.
- Do not promise a fixed regional price in marketing copy.
- If future trading or gifting is ever introduced, assess price-level abuse and the `GetUsersPriceLevelsAsync` protections first. Trading remains excluded from V1.

Official reference:
- https://create.roblox.com/docs/production/monetization/regional-pricing

### 3.3 Passes versus Developer Products

Roblox describes Passes as one-time purchases for permanent privileges or items, while Developer Products are repeatable purchases. For Ruined Season's durable cosmetic ownership, a Pass is the more natural default candidate. The exact mapping must still respect the supplied IDs and their actual Creator Hub type.

Implementation consequences:
- Do not silently convert a supplied Developer Product ID into a Pass ID or vice versa.
- Do not make a permanent cosmetic accidentally repeat-purchasable.
- Preserve old IDs and receipt recovery mappings even when a listing is retired.
- Every purchase must resolve to an exact, versioned grant.

Official references:
- https://create.roblox.com/docs/production/monetization/passes
- https://create.roblox.com/docs/production/monetization/developer-products

### 3.4 Analytics and monetization health

Roblox exposes revenue, conversion rate, paying users, ARPPU and ARPDAU. Its guidance recommends a variety of price points, clear shop discovery and product value, funnel analysis, and balancing payer conversion with spend depth. High ARPPU alongside low ARPDAU can indicate that revenue is concentrated in a small spender segment.

For Ruined Season, evaluate:
- Shop open rate per active player.
- Item detail views per shop visitor.
- Preview-to-prompt rate.
- Prompt-to-purchase conversion.
- Purchase conversion by category and price tier.
- Revenue per daily active user (ARPDAU).
- Average revenue per paying user (ARPPU).
- Repeat buyer rate and cosmetic equip rate.
- Refund/chargeback, receipt-pending and grant-recovery rates.
- Retention and session quality alongside revenue; revenue growth is not healthy if it damages retention or trust.

Official references:
- https://create.roblox.com/docs/production/analytics/monetization
- https://create.roblox.com/docs/production/analytics/analytics-dashboard

### 3.5 Storefront trust and policy

Roblox's current guidance emphasizes transparent, user-friendly presentation. Fake discounts, perpetual sales, misleading urgency, pressure timers and unclear purchase consequences are not acceptable strategies. Ruined Season should avoid them even where a mechanic might technically be possible.

Official references:
- https://create.roblox.com/docs/production/monetization
- https://create.roblox.com/docs/production/game-design/monetization-foundations

## 4. Proposed Ruined Season price architecture

The following are **initial target bands for research and owner review**. A first-pass 114-row crosswalk has now assigned proposed default prices, but these are not live prices or verified Creator Hub listing settings. Final approval must account for actual asset scope, visual quality, rig complexity, production cost, compatibility and the existing product type.

| Product family | Initial target band (Robux) | Pricing logic |
|---|---:|---|
| Profile banners | 29–49 | Low-friction entry item; static 2D identity expression |
| Lobby emotes | 49–89 | Low-to-mid tier; animation quality, polish and loop complexity matter |
| Survivor outfits | 99–179 | Durable full-look value; price according to authored geometry/material scope, not just a recolor |
| Threat cosmetics — character Threats | 179–249 | Premium authored presentation for Warden, Bellman and Breaker; maintain gameplay readability |
| Threat cosmetics — environmental Threats | 129–199 | Price by coherent environmental presentation package and QA scope; Tempest/Wildfire are not character skins |
| Fixed-content bundles | 10–15% below the sum of individually listed contents | Only where contents are final, explicit, and the comparison is genuine; no automatic discount promise if platform behavior cannot support it |

### Price-point ladder

Prefer a small, understandable set of price points rather than dozens of arbitrary values. Candidate ladder for SKU assignment after the placeholder inventory is received:

**29 / 39 / 49 / 59 / 69 / 79 / 89 / 99 / 129 / 149 / 179 / 199 / 229 / 249 Robux**

Use the lowest tiers for banners and simple emotes, the middle tiers for high-quality outfits and more involved emotes, and the upper tiers only for exceptional, clearly differentiated Threat presentation or fixed-content bundles. Avoid pricing a simple recolor like a bespoke model or complex environmental package.

The bands intentionally overlap. Asset scope and audience evidence—not category labels alone—determine the final price.

## 5. Launch assortment and merchandising

Retain the existing catalog proposal's smaller launch approach. The 105 candidates are the creative backlog, not the launch SKU count.

Recommended launch curation:
- Three production-ready Survivor outfits with distinct silhouettes and strong five-map readability.
- One production-ready cosmetic presentation for each of the five Threat identities.
- Four polished lobby emotes covering acknowledgement, social coordination, idle/rest and one signature expression.
- Six profile banners covering the Junction identity and the five V1 map identities.
- No bundle at launch unless its contents and individual ownership behavior are fully implemented and tested.

This produces an 18-item curated launch target. It should be reduced further if asset production, inventory, receipts or UI are not ready. Do not create placeholder store listings to make the shop look full.

Merchandising principles:
- A small Featured section should rotate based on genuine new releases, not fake timers.
- Always include at least one low-cost expression item when available.
- Make preview and compatibility obvious before a purchase prompt.
- Show exact ownership and duplicate status.
- Keep free earned cosmetics visible alongside paid products.
- Ensure all five Threat identities receive comparable presentation quality and shop visibility.
- Do not use paid camouflage or any visual treatment that reduces opponent readability.

## 6. Bundles and promotions

Bundles should be a later optimization, not a launch dependency.

Approved design direction:
- Fixed contents only; list every CosmeticId.
- Show the normal combined price and bundle price only when the discount is genuine and the comparison is accurate.
- Handle already-owned items explicitly. Do not promise prorating or partial refunds unless verified in the platform flow.
- Avoid bundles that pressure a player to buy unwanted items to obtain one desired cosmetic.
- Do not use randomized contents, paid mystery packs, loot boxes or paid chance mechanics.

Promotions:
- Prefer launch-week featured placement or a genuine, clearly dated event offer only when the original price is a real established price.
- Never maintain an item permanently on sale.
- Never use a countdown that resets or falsely implies scarcity.
- Prefer earned event rewards for participation and mastery; do not make the event's core experience paywalled.

## 7. What not to monetize

Never sell:
- Survivor movement, stealth, visibility, noise reduction, objective speed or extra survivability.
- Threat detection, attack range, damage, cooldowns, hazard radius, wind/flood/fire intensity or counterplay reduction.
- Map access, role access, essential tools, revives, escape priority, matchmaking priority or required progression.
- Essential communication pings, accessibility features or core social functionality.
- Randomized paid rewards or paid odds boosts.
- Premium currency or subscriptions in V1.

The commercial proposition is identity, expression and collectability—not competitive advantage.

## 8. Pricing and launch experiment plan

### Phase A — Before SKU mapping
- Receive the owner's current placeholder list containing names, prices and Product IDs.
- Preserve the source values and record provenance.
- Identify duplicate IDs, duplicate names, mismatched product types, stale products and missing catalog rows.
- Match each entry to stable CosmeticId, candidate ID, category, asset scope and grant definition.
- Produce a proposed price delta and rationale for each SKU; do not alter the platform IDs.

### Phase B — Prelaunch
- Verify every asset and its provenance.
- Confirm the exact grant and permanent ownership behavior.
- Verify product type and real Creator Hub ID.
- Confirm current platform price retrieval in the UI.
- Run purchase sandbox, receipt replay, duplicate purchase, already-owned, cancellation, pending receipt, reconnect and multi-server recovery tests.
- Keep the global commerce kill switch off until every gate passes.

### Phase C — Early live operation
- Start with the curated 18-item target only if production and transaction gates pass.
- Track the full shop funnel, retention and support metrics.
- Do not overreact to a small sample. Record sample size and confidence limits.
- Review pricing on a scheduled cadence and after major content releases.
- Enable Managed Pricing only when Creator Hub eligibility and dynamic-price checks are satisfied.

### Phase D — Expansion
- Expand from the 105 owner-selected candidates based on preview interest, equip rate, purchase conversion, retention and qualitative feedback.
- Evaluate the nine separately drafted SKU extensions only after the owner records a KEEP/REVISE/REMOVE decision; they are not included in the 105-candidate selection count.
- Retire weak listings without revoking already-owned cosmetics.
- Maintain a stable low-price entry tier and a restrained premium tier.
- Revisit bundles only after individual SKU demand and ownership-overlap behavior are understood.

## 9. Owner-supplied placeholder reconciliation contract

The owner inventory has now been received and a 114-row crosswalk created. Preserve these fields for each row and keep unresolved evidence explicit:

| Field | Handling |
|---|---|
| Original placeholder name | Preserve verbatim as source input |
| Original displayed price | Preserve verbatim; do not assume it is approved |
| Original Product ID | Preserve verbatim; never fabricate or rewrite |
| Actual Roblox product type | Verify Pass vs Developer Product |
| Stable CosmeticId / SKU key | Map to the vault's stable identity |
| Candidate ID | Map to the 105-candidate pool where applicable |
| Final display name | Recommend only where needed; retain original mapping |
| Recommended Robux price | Proposed value from this strategy and asset scope |
| Price delta | Explicit before/after comparison |
| Grant definition | Exact deterministic contents |
| Catalog status | Draft / QA / Active / Retired / RecoveryOnly |
| Evidence / unresolved issue | Record all missing proof and conflicts |

If the same Product ID appears against different names or grant payloads, stop that row for manual reconciliation. Do not infer a mapping from name similarity alone. If a key is missing, leave it missing. The 14-ID extension was provisionally assigned to five previously unmapped retained banners plus nine new creative concepts. Those nine are assistant-drafted ideas, not owner-supplied names, not part of the 105 selected concepts and not approved for production or sale. Keep their source identity, display-name proposal and approval status as separate fields.

## 10. Release gates

A price recommendation is not a release authorization. No SKU can become Active until all are true:

- [ ] Owner has approved the exact item and price.
- [ ] Real platform Product ID and product type are verified in Creator Hub.
- [ ] Asset, rights/provenance and compatibility are approved.
- [ ] Stable CosmeticId and exact versioned grant definition exist.
- [ ] Durable entitlement / receipt processing and replay recovery pass tests.
- [ ] Dynamic price display matches the platform purchase prompt.
- [ ] Shop copy, bundle contents and discount claims are accurate.
- [ ] No gameplay advantage or readability degradation exists.
- [ ] Support, refund, revocation and retirement procedures are documented.
- [ ] Commerce is explicitly enabled by the owner after evidence review.

Until then, retain `CommerceEnabled = false`, empty active product maps and all existing Product IDs as unmodified placeholders.

## 11. Research references

- Roblox Managed Pricing: https://create.roblox.com/docs/production/monetization/managed-pricing
- Roblox Price Optimization: https://create.roblox.com/docs/production/monetization/price-optimization
- Roblox Regional Pricing: https://create.roblox.com/docs/production/monetization/regional-pricing
- Roblox Passes: https://create.roblox.com/docs/production/monetization/passes
- Roblox Developer Products: https://create.roblox.com/docs/production/monetization/developer-products
- Roblox Monetization Analytics: https://create.roblox.com/docs/production/analytics/monetization
- Roblox Monetization Policy and Practices: https://create.roblox.com/docs/production/monetization
- Roblox Monetization Foundations: https://create.roblox.com/docs/production/game-design/monetization-foundations

---

**Current disposition:** pricing research, initial price architecture and a 114-row proposed placeholder-to-SKU/price crosswalk are documented. The 100 original row mappings are preserved; 14 new IDs have provisional assignments. Creator Hub listing identity, product type and experience ownership remain unverified. No live Roblox catalog prices, Product IDs or game catalog entries were changed; commerce remains disabled.


## Owner placeholder pricing and SKU mapping — 27 December 2026

The owner supplied 114 unique Product ID rows across the original block and a later 14-ID extension. All 114 source prices were 1. The complete row-level proposed price/name/ID crosswalk is maintained in [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]]. Codex's implementation instructions are in [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Roblox Monetization SKU Integration]].

The proposed mapped catalog contains 32 Survivor outfits, 30 Threat cosmetics, 27 emotes and 25 profile banners. This comprises the 105 existing retained concepts plus nine draft extensions. Five remaining retained banners now have proposed ID mappings. Keys 10 and 104 are absent; key 69 was supplied as `##`; key 1 includes source-name alias `name`. The original 100 mapping rows and prices were preserved. The proposed default-price sum across 114 rows is 12,936 Robux; this is catalog value, not a revenue forecast. Product type and Creator Hub listing identity remain unverified. The nine extensions are unselected proposals, not owner-approved production or sale items. No live platform prices or game catalog were changed.

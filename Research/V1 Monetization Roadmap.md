# AFTERLIFE — V1 Monetization Roadmap

Status: Design research only. No products, prices, or IDs are approved or published.

## Guardrail

Monetization must not sell combat power, survivor survival advantage, threat strength, map information, extra lives, or objective progress. The core asymmetric match must remain fair regardless of spend.

## Strong V1 candidates

### Direct cosmetics
- Survivor outfit variants.
- Warden visual skins and cosmetic animation sets.
- Disaster Controller interface themes and environmental visual effects that do not alter hazard timing or range.
- Lobby emotes and gestures.
- Nameplates, profile frames, banners, and victory/escape poses.
- Cosmetic home themes, furniture sets, and decorations.
- Non-functional shelter appearance skins that do not change durability or protection.

### Cosmetic currency
- Optional developer products that grant a transparent amount of cosmetic currency.
- Currency can purchase only catalog cosmetics and home decorations.
- Currency grants must be idempotent by PurchaseId.
- Currency spending must be atomic and idempotent by server-generated transaction ID.

### Gamepasses
Possible non-competitive perks:
- Additional cosmetic loadout slots.
- Additional personal-home decoration presets.
- Additional cosmetic display slots.
- Expanded profile customization.

Any gamepass benefit must be explicitly reviewed to ensure it does not affect match balance, progression speed, threat power, survivor strength, or resource access.

## Defer until post-V1

- Seasonal cosmetic tracks, unless there is a sustainable content cadence.
- Premium home plot systems.
- Creator marketplace integrations.
- Limited-time collections.
- Social gifting and trading.
- Bundled cosmetic packs.

These features introduce additional content, support, moderation, and economy requirements.

## Explicitly avoid

- Paid revives or extra lives.
- Paid threat energy or ability cooldown reductions.
- Paid survivor speed, health, stamina, or damage resistance.
- Paid resource multipliers.
- Paid objective skips.
- Paid map reveals or survivor tracking.
- Randomized paid loot boxes without a fully reviewed legal, platform, and disclosure policy.

## Implementation already present

- MonetizationService owns MarketplaceService.ProcessReceipt.
- PlayerDataService stores PurchaseId receipts and grants in one atomic UpdateAsync.
- Purchase replay does not double-grant.
- UserOwnsGamePassAsync is checked server-side.
- Currency spending is atomic and transaction-keyed.
- ProductCatalog is intentionally empty.

## Operational requirements before monetized V1

1. Create real Developer Products and Gamepasses in Creator Hub.
2. Populate MonetizationCatalog with exact published IDs and server-owned grant definitions.
3. Approve product names, descriptions, prices, and benefit terms.
4. Implement purchase UI and entitlement application.
5. Add receipt failure alerts and a reconciliation procedure.
6. Confirm the receipt callback has one owner in every published place.
7. Ensure rewards and purchases cannot create a pay-to-win advantage.
8. Ensure every purchase grant is durably recorded before PurchaseGranted is returned.

No product ID, price, or grant amount is invented in this roadmap.

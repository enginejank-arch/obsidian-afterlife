# Monetization and Persistent Economy

Status: Architecture research; catalog not approved.

## Monetization principles
AFTERLIFE requires monetization in V1. Monetization must integrate with progression and personal-home economy without making asymmetric matches pay-to-win.

Preferred categories to investigate:
- Personal-home cosmetics and decoration themes.
- Permanent cosmetic character/monster appearances.
- Emotes, animations, profile presentation, lobby effects.
- Additional home customization that does not grant match combat advantage.
- Optional home organization convenience, subject to fair limits.
- Developer products for clearly defined non-competitive consumables only if the economy supports them.

Avoid by default:
- Paid damage, monster speed, disaster intensity, threat energy, or stronger survivor defense.
- Paid escape progress, objective skips, or direct match victory.
- Paid randomized rewards unless policy requirements and odds are explicitly designed.
- Subscriptions without sustainable recurring benefits.
- Artificial scarcity or misleading purchase presentation.

## Transaction architecture
Passes are for genuinely permanent entitlement grants. Developer products use server-side ProcessReceipt as grant authority. Receipt handling must be idempotent, use PurchaseId as deduplication key, and persist the grant before acknowledging completion. Subscriptions require explicit benefit start/end semantics, renewal/expiration behavior, and fallback behavior when status cannot refresh.

## Economy separation
Maintain distinct ledgers:
1. Match resources: wood, scrap/metal, cloth, electronics, food, medical supplies, map-specific materials. Match-scoped unless explicit conversion exists.
2. Persistent progression currency: durable player value earned by approved reward rules.
3. Personal-home inventory: durable decorations, furniture, building pieces, upgrades.
4. Platform entitlements: passes, subscriptions, purchases.
5. Match reward settlement: server-calculated result and contribution rewards.

Never allow arbitrary conversion between these ledgers. Define every source and sink.

## Receipt/profile interaction
- One server-owned receipt processor.
- Product catalog maps IDs to explicit grant handlers.
- Deduplicate using PurchaseId.
- Record successful grant in durable player data.
- Acknowledge only after grant state is safely recorded.
- Handle absent player/profile-unavailable outcomes without falsely granting.
- Reconcile delayed or repeated receipts.
- Log outcomes without exposing secrets.

## Analytics
Server-authored economy events record source/sink, item/currency, amount, context, match/home context, and transaction reference where supported. Analytics is not the authoritative purchase ledger.

## Open decisions
Persistent currency names/amounts; survivor/threat reward parity; home materials earned or purchased; cosmetic catalog; pass vs developer product per SKU; subscription viability; regional pricing; refund/support process.

Sources:
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/monetization/developer-products.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/cloud-services/data-stores/player-data-purchasing.md
- https://github.com/Roblox/creator-docs/blob/main/content/en-us/production/monetization/index.md
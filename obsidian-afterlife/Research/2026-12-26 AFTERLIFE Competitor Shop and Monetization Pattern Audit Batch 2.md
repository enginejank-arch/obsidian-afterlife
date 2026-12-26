# 2026-12-26 AFTERLIFE Competitor Shop and Monetization Pattern Audit — Batch 2

**Status:** Research synthesis / design input only  
**Scope:** Publicly observable competitor shop structures and monetization patterns for AFTERLIFE.  
**Not scope:** Price recommendations, product approval, live catalog creation, or implementation. No product IDs, prices, grants, or owner policies are approved by this note.

## Executive synthesis

This batch adds four comparison cases to the existing competitor research corpus: 99 Nights in the Forest, DOORS, Pressure, and Forsaken. Evidence quality differs materially by title. Roblox experience pages are treated as first-party evidence for experience positioning and public metadata. Shop prices and detailed product descriptions from community wikis, game guides, and pass trackers are treated as secondary observations, not authoritative or stable price records.

The clearest transferable pattern is **separating permanent identity/presentation products from consumable or progression products**, with the important caveat that some successful comparators also sell gameplay-affecting advantages. AFTERLIFE should not copy those advantages automatically: its one-threat / many-survivors competitive structure makes paid power, extra escape chances, paid revives, paid threat strength, or paid resource advantages unusually likely to undermine fairness.

## Evidence ledger

| Experience | Observed shop pattern | Evidence quality | Design implication |
|---|---|---|---|
| 99 Nights in the Forest | Secondary sources report a furniture/decorator pass tied to building customization and trader utility; other guides report paid currency, revives and starter bundles. | Secondary/community reporting; current first-party shop contents not fully verified in this batch. | Building expression is a monetizable theme, but discounts, extra items or survival boosts would need strict competitive review. |
| DOORS | Public Roblox page promotes UGC-linked rewards; secondary documentation describes currency bundles, item skins, boosts and limited-use revives with run-level restrictions. | First-party page for UGC/reward positioning; secondary sources for prices and detailed revive rules. | Keep any AFTERLIFE paid cosmetics outside match power. Avoid paid revive/escape continuation in asymmetric competitive rounds. |
| Pressure | First-party Roblox page describes its alpha status, group discount and Dead-Drop shop. Secondary pass trackers list cosmetics/companions, a ghost/after-death ability pass and currency boost. | First-party page for shop framing; secondary trackers for pass inventory and prices. | Presentation items and companions are a lower-risk category; post-death abilities and currency multipliers are gameplay-impacting and should not be treated as default precedent. |
| Forsaken | Secondary shop guide describes a lobby-only Robux tab with permanent passes and consumable products; community sources list VIP, emote, skin and seasonal bundles. | Secondary sources only in this batch. | A lobby-only purchase surface keeps purchasing out of active matches; permanent identity products are easier to communicate than mid-round offers. |

## Source register and caveats

1. **DOORS official Roblox experience page** — https://www.roblox.com/games/6516141723/DOORS  
   First-party page snapshot surfaced the UGC reward message, loud-sound/flashing-light warning, headphones/graphics recommendation, and public experience metadata. It does not expose a complete shop catalog in the retrieved page.

2. **Pressure official Roblox experience page** — https://www.roblox.com/games/12411473842/Pressure  
   First-party page surfaced the game's alpha disclaimer, headphone/graphics recommendation and group discount statement. The full current Dead-Drop catalog was not independently retrieved from an official shop page.

3. **99 Nights in the Forest gamepass wiki** — https://99nightsinforest.wiki/wiki/gamepasses/  
   Secondary source updated September 2026. Reports a Decorator pass associated with furniture customization and trader benefits. Treat its price and availability statements as time-sensitive and unverified against the live in-game purchase prompt.

4. **DOORS Revives wiki** — https://doorswiki.com/wiki/revives/  
   Secondary source updated October 2026. Describes one-revive-per-run constraints and time-limited revival eligibility. Prices and rules can change; use only as a mechanic observation.

5. **DOORS store wiki** — https://doors.aeywoo.com/index.php/Shops  
   Secondary source describing lobby store, currency, revives, boosts and rotating cosmetic offers. Not a first-party source.

6. **Pressure pass tracker** — https://www.rolimons.com/game/12411473842  
   Third-party tracker listing pass names and observed prices/updates. Useful for catalog discovery, not authoritative pricing.

7. **Pressure pass guide** — https://bloxnew.com/pressure/gamepasses/  
   Secondary guide with pass descriptions. Some entries may be stale or incomplete; not a canonical source.

8. **Forsaken shop guide** — https://allthings.how/forsaken-how-to-buy-with-robux-in-the-in-game-shop/  
   Secondary guide describing the lobby Robux tab and product-type distinction. Its full catalog details require further first-party confirmation.

9. **Forsaken community pass listing** — https://bloxodes.com/wiki/forsaken  
   Secondary listing of permanent passes and seasonal bundles. Treat all catalog details as observed snapshots.

## AFTERLIFE design recommendations — proposals only

### 1. Monetization hierarchy

Prioritize in this order, subject to owner approval and platform policy review:

1. **Cosmetic identity:** survivor outfit variants, threat visual variants, lobby poses, profile banners, nameplate treatments and emotes.
2. **Non-competitive expression:** lobby-only animations, cosmetic loadout presentation, inspect/preview interactions and collection display.
3. **Optional supporter products:** clearly labeled support bundles with cosmetic-only grants.
4. **Avoid for V1 unless explicitly approved after fairness analysis:** paid revives, paid extra escapes, paid threat abilities, paid resource multipliers, paid crafting speed, paid shelter strength, paid objective progress, or paid matchmaking priority.

### 2. Match integrity boundaries

- No purchase prompt during a chase, attack telegraph, downed state, escape interaction, objective contest, or other time-critical match state.
- Purchases must never change role selection odds, survivor count, map voting weight, spawn placement, objective requirements, resource scarcity, damage, movement, protection, extraction eligibility or result calculation.
- A cosmetic must not obscure threat telegraphs, survivor silhouettes, status states, objective affordances, hitboxes or accessibility cues.
- A cosmetic's sound, particles, emissive materials and animation must not create false gameplay information or mask required audio cues.
- If a product is unavailable, revoked, refunded or not yet granted, the base gameplay loop remains fully playable.

### 3. Shop information architecture proposal

- Lobby-only shop entry point.
- Separate tabs: Featured Cosmetics, Survivor, Threat, Emotes, Supporter.
- Every item preview must show ownership state, exact grant contents, permanence/consumable status, and whether it is purely cosmetic.
- No randomized paid reward containers in the proposed V1 catalog.
- No limited-time urgency copy until the owner approves an actual availability schedule and the experience can enforce it honestly.
- Purchase completion must be server-confirmed; client UI must not optimistically claim ownership.
- Catalog definitions, receipt processing, entitlement checks and grant ledgers must share one canonical product identity.

### 4. Research follow-ups

- Retrieve first-party Creator Store / experience Store listings for each competitor where accessible; record product name, type, current displayed price, observed date, and official URL.
- Distinguish developer products from passes and subscriptions; do not compare unlike grant types.
- Confirm whether each effect is cosmetic, convenience, progression, or direct competitive power.
- Track availability snapshots over time; never treat one search snapshot as a permanent catalog.
- Keep public visits, CCU, pass listings and video views separate from private revenue, conversion, payer retention and cohort retention.
- Continue only with dated, verifiable public evidence; mark inaccessible or private values **Unknown**.

## Owner decisions preserved

- V1 product categories and whether any convenience products are allowed: **Pending owner approval**.
- Exact product names, IDs, prices, grant values and availability windows: **TBD; do not invent**.
- Whether paid supporter products may include non-match lobby perks: **Pending**.
- Refund/revocation and entitlement-removal policy: **Pending**.
- Any paid random-item mechanic: **Not proposed for V1; requires separate policy review and explicit owner approval**.

## Completion status

- [x] Add four competitor shop-pattern cases to the research corpus.
- [x] Separate first-party positioning evidence from secondary catalog observations.
- [x] Translate patterns into AFTERLIFE fairness constraints and shop architecture proposals.
- [ ] First-party product-by-product catalog verification for all four titles.
- [ ] Continue remaining competitor shop audit in the existing ranked competitor register.
- [ ] Owner approval of AFTERLIFE product categories and any commercial terms.

**Execution boundary:** This is research and design only. No source code, monetization catalog, Creator Hub product, receipt grant, or in-game shop was changed or created.

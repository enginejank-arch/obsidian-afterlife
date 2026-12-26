# AFTERLIFE — Discovery, Retention and Receipt Evidence Refresh

**Research date:** 2026-12-26  
**Evidence type:** Current official Roblox Creator Hub documentation  
**Status:** Research synthesis and design implications only  
**Execution boundary:** No implementation, tests, playtests, Studio execution or deployment.

## 1. Executive findings

1. Roblox's current Recommended for You documentation explicitly prioritizes user-level play-through rate, first-play bounce, play days and playtime. Other signals include intentional co-play days, qualified sessions, spend days and Robux spent per user.
2. Roblox says organic recommendation ranking evaluates the behavior of users acquired through Recommended for You. Ads, search, friends, social sharing and other acquisition sources can help seed discovery, but their engagement is not counted as RFY ranking-stage behavior.
3. Accurate metadata and a custom thumbnail matter. Roblox says a custom thumbnail is required for Home recommendation impressions; misleading metadata, repetitive/non-unique packaging and giveaway-led metadata can limit exposure.
4. Creator Analytics provides cohort-based retention, acquisition-source and engagement views. Public competitor visits, CCU, likes and views remain proxies, not D1/D7/D30 retention.
5. ProcessReceipt remains a critical developer-product grant boundary. Roblox's current MarketplaceService documentation states that a receipt callback can run on two servers at once for the same purchase, unresolved receipts have no time-based retry, and a callback result can fail to be recorded even after PurchaseGranted. The current source therefore needs durable PurchaseId idempotency and explicit recovery design before catalog activation.
6. Roblox now documents BindReceiptHandler as an alternative to ProcessReceipt for receipt routing. This is a platform option to evaluate, not an automatic mandate to replace the current MonetizationService design.

## 2. Discovery implications for AFTERLIFE

### 2.1 Packaging must communicate the actual game

AFTERLIFE's differentiator is asymmetric player-controlled danger. Every title, icon, thumbnail, video and description should truthfully communicate:
- One player controls the danger.
- The remaining players cooperate to survive.
- The Forgotten Valley is the disaster-control experience.
- The Hollow Forest is the Warden/monster experience.

Do not use unrelated trending keywords, generic horror imagery that misrepresents the actual game, Robux giveaways or promotional monetary rewards as a discovery tactic.

### 2.2 First-session design is a discovery system

Recommended for You signals make first-session clarity a product requirement:
- Show the threat/survivor premise immediately.
- Explain the player's role and next objective before deep systems.
- Reduce lobby-to-match friction.
- Make friend-group formation and re-entry understandable.
- Ensure the first objective, first threat encounter and first match outcome are legible.
- Keep a finite match's payoff satisfying even when players do not return daily.

These are design priorities, not promises about algorithmic placement.

### 2.3 Measure by acquisition source and cohort

The analytics plan should distinguish:
- Home recommendation impressions and plays.
- Search, Discover, sponsored, friend, social and direct acquisition.
- Play-through rate and first-play bounce.
- D1, D7 and D30 cohort retention.
- Session time, play days and intentional co-play.
- Payer conversion, ARPPU and Robux spend per user.
- Version/update cohort and device/platform segment.

Do not combine all traffic sources into one number when diagnosing recommendation performance. Do not infer private competitor retention from public CCU or visit counts.

## 3. Receipt reliability implications

The current code has one MonetizationService instance in each place's server process. This is compatible with the per-process callback ownership rule, provided no second script in that process assigns another ProcessReceipt callback.

Before activating products, the design must explicitly cover:
- Stable PurchaseId idempotency across servers.
- Profile lease validation before grant.
- Atomic persistence of the grant and handled PurchaseId.
- Duplicate concurrent callback behavior.
- Player departure/profile unavailable behavior.
- The case where the profile grant commits but Roblox does not record the callback result.
- No time-based retry assumption; unresolved purchases may be retried on a later purchase or rejoin.
- Operator/support lookup and safe manual reconciliation.
- Product catalog/version governance and refund policy.

Evaluate BindReceiptHandler only after checking how its filtered/catch-all precedence and per-process registration map to the approved catalog architecture. Keep one canonical grant policy and one durable PurchaseId ledger regardless of callback API.

## 4. Official evidence references

- Discovery: https://create.roblox.com/docs/discovery
- Discovery FAQ: https://create.roblox.com/docs/discovery-faq
- Acquisition analytics: https://create.roblox.com/docs/production/analytics/acquisition
- Analytics overview: https://create.roblox.com/docs/production/analytics
- Retention analytics: https://create.roblox.com/docs/production/analytics/retention
- MarketplaceService and receipt processing: https://create.roblox.com/docs/reference/engine/classes/MarketplaceService
- Player data and purchasing systems: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing

## 5. AFTERLIFE design actions

1. Add source attribution and cohort definitions to the analytics event dictionary.
2. Make first-session role comprehension, first objective and time-to-first-match explicit onboarding design measures.
3. Add accurate metadata/thumbnail requirements to the release packaging checklist.
4. Expand receipt recovery design to include simultaneous cross-server delivery and missing backend acknowledgement.
5. Evaluate BindReceiptHandler as a documented option; retain current ProcessReceipt design unless an approved architecture change is made.
6. Keep cosmetics-first monetization separate from gameplay power and do not activate the catalog until product IDs, benefits, pricing and support policy are approved.

## 6. Evidence limits

This document reports official platform guidance, not AFTERLIFE analytics. No platform-level trend guarantees discovery, retention or revenue for this experience. No competitor public activity metric is represented as a private cohort measure. No product or price decision is approved by this research.

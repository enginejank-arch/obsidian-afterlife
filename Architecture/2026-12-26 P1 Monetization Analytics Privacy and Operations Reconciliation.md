# Ruined Season — P1 Monetization, Analytics, Privacy and Operations Reconciliation

**Date:** 26 December 2026  
**Status:** Policy/operations design synthesis; proposed, owner approval pending  
**Execution boundary:** Vault design/documentation only. No source implementation, product creation, tests, Studio/runtime execution, publishing or deployment.

## 1. Current V1 truth

The game source still has zero production PlaceId sentinels and empty DeveloperProducts/GamePasses catalogs. The empty catalog is intentional: no real Creator Hub product IDs, grant definitions, prices or approved product scope exist. The Vault has cosmetic product candidates and economy/receipt contracts, but those are not live products and do not make V1 monetized.

Do not create placeholder product IDs, prices, catalog entries or fake purchase success. A monetized V1 requires actual Creator Hub products, approved grant definitions, working receipt persistence, entitlement restoration, support/refund handling and operational controls. Those prerequisites are not complete.

## 2. Monetization principles

**V1 proposal:** optional identity/expression only:
- survivor outfits and non-functional presentation variants;
- Warden/Disaster Controller cosmetic variants that preserve role and threat silhouette;
- emotes, lobby poses, banners, profile frames and postcards;
- non-functional shelter/hub decorations;
- optional lobby/result presentation themes that do not mask critical cues.

Never sell:
- damage, health, extra lives, revives, movement or cooldown advantages;
- stronger shelter, protection, extra inventory capacity, resource yield or faster crafting;
- objective shortcuts, escape advantage or hidden threat/survivor information;
- critical warning audio, captions, visual equivalents or accessibility settings;
- cosmetic changes that alter apparent hitbox/reach, conceal threat wind-up, camouflage a role or obscure objective readability.

Existing catalog candidates VIS-01–VIS-08 and AUD-01–AUD-04 remain proposals. Consolidate overlaps; do not create duplicate SKUs. Direct purchase and clear permanent ownership are preferable for the proposed first catalog. No pricing is recommended here.

**V1 recommendation:** avoid paid randomized items. If any paid random item is ever considered later, it requires policy review, exact odds disclosures and per-user eligibility via PolicyService; this is not part of the current proposal.

## 3. Product and entitlement catalog governance

A real server-owned catalog entry must define:
- stable ProductKey and actual Roblox ProductId/PassId;
- ProductType, Category, display/localization keys and icon asset reference;
- AvailabilityState and effective dates;
- immutable CatalogVersion and GrantDefinitionVersion;
- canonical GrantPayload and fingerprint;
- repeatable/permanent semantics;
- eligible platforms and platform-managed price display policy;
- retirement and outstanding-receipt compatibility.

ProductId-to-grant mappings are immutable once sales begin. Retired IDs remain mapped to their original grant definition for outstanding/replayed receipts. Do not repoint an old ProductId to a different cosmetic or amount. Catalog changes require new IDs or versioned entries.

Actual price and eligibility must come from Creator Hub/platform context, not client constants. Product creation/publication requires explicit owner approval and real IDs.

## 4. Receipt and entitlement ownership

EconomyService owns catalog semantics, soft currency and entitlement queries/grants. PlayerDataService remains the sole persistent profile writer. One logical ReceiptHandler owns developer-product receipt processing per server process.

Current source uses MarketplaceService.ProcessReceipt. Roblox documentation also describes BindReceiptHandler as a newer alternative with filtered/catch-all routing. The project must choose one coherent registration design and ensure there is never competing grant authority or duplicate handler coverage for the same ProductId.

Receipt protocol:
1. Receive server receipt with PurchaseId, PlayerId, ProductId and purchase context.
2. Resolve ProductId to the immutable server catalog/grant version.
3. Acquire/recover the authoritative profile under its current lease.
4. Check PurchaseId and canonical grant fingerprint.
5. Same PurchaseId/same fingerprint returns AlreadyApplied; changed ProductId/grant fingerprint is Conflict and support recovery.
6. Commit the grant and PurchaseId + CatalogVersion + GrantDefinitionVersion + fingerprint tombstone atomically in the profile key.
7. Only after durable benefit confirmation acknowledge Processed/PurchaseGranted.
8. Unavailable/unknown/uncertain profile or write state remains unresolved/NotProcessedYet.

PromptProductPurchaseFinished is not purchase proof. A purchase prompt closing does not mean a purchase succeeded. A local in-flight flag is not cross-server idempotency. Receipt grants and match-earned rewards retain separate identities and ledgers.

For permanent pass entitlements, temporary free-trial access must not be persisted as permanent ownership. Current source pass lookup must be reconciled with permanent-owned semantics; trial access and permanent ownership are separate states.

## 5. Analytics event architecture

Use server-authoritative events for gameplay outcomes and economy ledger events for transactions. Keep event telemetry separate from durable transaction ledgers.

Current Creator Hub custom-event guidance:
- events are server-only and published-game-only;
- up to 100 custom event names;
- up to 3 custom fields;
- custom field combinations group as Other after 8,000 combined values;
- events roll off after 90 days from the last data received;
- global request rate limit is 120 + 20 × CCU per minute.

Design implication: keep event names low-cardinality and put map, role, device, status class and version into bounded custom fields. Do not put UserId, raw IDs, chat, profile data or other sensitive data in custom fields.

Core lifecycle event families should cover:
- first session/onboarding and lobby funnel;
- queue/party/readiness and transfer;
- admission/profile readiness and match start;
- objective/interaction/resource/craft/shelter actions;
- threat ability use and server-resolved outcomes;
- individual escape and match result;
- reward plan/grant status and return/reconnect;
- shop impression/prompt, receipt resolution and cosmetic equip;
- support incidents and recovery state.

Keep the event dictionary compact, versioned and tied to schema/config/MapVersion. Analytics cannot be the source of truth for purchases, inventory, results or transfer completion.

## 6. Retention measurement and causal integrity

Use proper first-play-date cohorts for D1/D7/D30. Keep the following separate:
- new-user acquisition and first-session funnel;
- first-session completion and time-to-first-meaningful-action;
- D1/D7/D30 cohort return;
- match completion and role/team balance;
- party/co-play and queue wait;
- purchase conversion and revenue;
- cosmetic equip/use.

Public CCU, visits, favorites, likes, creator coverage, video views and total platform hours are not Ruined Season retention or revenue. Purchasers may already be more engaged; buyer/non-buyer retention differences are observational, not causal. Any future experiment requires a pre-registered primary metric, guardrails, sample-size approach, stopping rule and observation window. Never optimize session length by adding confusion, waiting, coercive streaks or artificial friction.

Actual Ruined Season D1/D7/D30, conversion, ARPDAU/ARPPU, LTV and satisfaction remain Unknown/private until real project telemetry exists.

## 7. Privacy, support and operations

Required design:
- data minimization and explicit privacy classification for every event/property;
- documented access, retention, deletion/erasure and support workflow;
- sanitized correlation IDs and stable reason codes;
- no receipt secrets, reserved-server credentials, profile snapshots or hidden gameplay state in logs;
- feature flags/kill switches for shop visibility, receipt grants, reward grants, matchmaking, maps and risky content;
- safe catalog rollback without repointing ProductIds;
- incident runbook for duplicate/unknown receipt, profile lease loss, grant pending, refund/charge dispute, catalog mismatch, transfer failure and privacy request;
- support lookup by PurchaseId with strict operator permissions and auditable access;
- backup/restore and rollback procedures for profile schema and catalog version.

A kill switch must not silently erase an already purchased benefit or acknowledge an unresolved receipt. It may stop new offers or new risky flows while preserving recovery obligations.

## 8. Official Roblox research refresh

- MarketplaceService now documents both legacy ProcessReceipt and BindReceiptHandler. BindReceiptHandler supports filtered and catch-all developer-product handlers; bound handlers take precedence and unmatched products fall through to ProcessReceipt. Choose one logical owner and avoid duplicate processing.
- ProcessReceipt can be invoked concurrently on two servers. NotProcessedYet has no time-based retry; it is redelivered on a later purchase opportunity or the player's next join. This reinforces the need for profile lease fencing and durable PurchaseId/fingerprint idempotency.
- PromptProductPurchaseFinished does not confirm a successful purchase.
- Roblox's paid random item policy requires all possible outcomes and numerical odds before purchase and per-user PolicyService restrictions. Avoid paid randomized rewards in V1.
- Custom analytics events are server-only, published-game-only and have the cardinality/rate/retention limits listed above.
- Monetization UX must avoid false scarcity, misleading countdowns and pressure language, especially for a global, age-diverse audience.

Official references:
- [MarketplaceService API](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService)
- [Developer Products](https://create.roblox.com/docs/production/monetization/developer-products)
- [Monetization overview and policy](https://create.roblox.com/docs/production/monetization)
- [Paid random items policy](https://create.roblox.com/docs/production/monetization/paid-random-items)
- [Custom events](https://create.roblox.com/docs/production/analytics/custom-events)
- [Custom fields](https://create.roblox.com/docs/production/analytics/custom-fields)
- [Analytics event types and limits](https://create.roblox.com/docs/production/analytics/event-types)
- [Player data and purchasing](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)
- [Client-server security](https://create.roblox.com/docs/scripting/security/client-server-boundary)

## 9. Research work packages and future ideas

Parallel review lenses:
1. Product fairness and cosmetic silhouette parity.
2. Product catalog versioning and Creator Hub identifier lifecycle.
3. Receipt concurrency, retry and profile lease integrity.
4. Pass trial/permanent ownership semantics.
5. Analytics cardinality, event budget and schema governance.
6. Retention cohort measurement and causal inference.
7. Privacy, deletion, support access and retention matrix.
8. Kill switches, rollback and incident recovery.

Future ideas:
- Cosmetic preview room with accessibility-aware camera controls.
- Ownership-aware bundles and duplicate prevention.
- Earnable cosmetic path alongside direct purchase.
- Free spotlight cosmetic rotation without false scarcity.
- Catalog linter for ProductId/grant version immutability.
- Receipt support console linking PurchaseId → grant fingerprint → profile revision.
- Feature-flag dashboard with safe rollback and outstanding-receipt awareness.
- Economy/retention dashboard separating payer behavior from cohort retention.

## 10. Owner decisions still required

- Is cosmetic-only monetization approved for V1?
- Which existing product candidates, if any, enter asset concept production?
- Pass versus developer-product mechanism for each entitlement.
- Supported launch platforms and localization.
- Price and catalog approval by actual Creator Hub data.
- Refund/support policy, permanent ownership and pass-trial behavior.
- Whether any paid random items are excluded permanently (recommended for V1).
- Analytics event/property approval, access roles and retention/deletion windows.
- Kill-switch authority and incident escalation.

## 11. Next ordered work

1. P2 animation/model/audio/VFX asset specifications and registries.
2. P2 release-readiness and human playtest entry criteria.
3. Keep the V1 playtest gate closed until implementation, operational readiness and approved monetization are separately complete and verified.

## 12. Status

- [x] Empty catalog and zero PlaceId truth recorded.
- [x] Cosmetic-only fairness boundary consolidated.
- [x] Receipt ownership, fingerprint and retry requirements recorded.
- [x] BindReceiptHandler migration guard documented.
- [x] Paid random item policy implications reviewed.
- [x] Analytics event limits and cohort integrity refreshed.
- [x] Privacy, support, kill-switch and incident work packages recorded.
- [ ] Owner approval of monetization scope/catalog.
- [ ] Real Creator Hub IDs and grant definitions created/approved.
- [ ] Receipt/profile integration separately authorized.
- [ ] Analytics/privacy/operations policies approved.
- [ ] Verification separately authorized.

**No products, IDs, prices, source code or tests were created. No publication or deployment occurred.**


## Wave 22 — current receipt, chat, preset and content-rating policy reconciliation (26 December 2026)

### Receipt registration: one governed route

The current Creator Hub API exposes MarketplaceService.ProcessReceipt and MarketplaceService:BindReceiptHandler(). The MarketplaceService reference describes BindReceiptHandler as an alternative for developer-product receipts and supports filtered product handlers plus a catch-all. A matching bound handler takes precedence; an unmatched developer-product receipt falls through to ProcessReceipt. The Developer Products guide still instructs creators to use ProcessReceipt, validate the receipt and acknowledge only after the benefit is granted.

**Current Ruined Season code:** MonetizationService owns one ProcessReceipt callback. MonetizationCatalog is empty. No production product/pass IDs or grant values exist. The current code does not need a registration migration merely because the API exposes BindReceiptHandler.

**Required design gate:** retain one logical receipt owner and one explicit registration/governance path. If BindReceiptHandler is ever selected, define filtered product ownership and fallback behavior so a product cannot be granted by two authorities. All paths must converge on the same durable PurchaseId/product/grant fingerprint and PlayerDataService commit. Unavailable or unknown outcomes remain unacknowledged and retryable. OD-050 remains Pending.

### Chat and gameplay communication

Any feature enabling player-to-player back-and-forth text in under 60 seconds is chat and must use TextChatService. This includes radio, direct/team messages and custom messaging UI. A finite fixed preset list for gameplay intent is a narrower, non-chat design only if it does not simulate free-form conversation.

For any custom preset system, the current Roblox requirements include filtering preset strings through TextService, a 10-second send rate limit, no more than 12 displayed presets per Universe, distinct/labelled system-preset UI, and restrictions against open-ended, encoded or socially exploratory messages. Editable player text visible to others must be filtered and limited to one submission per minute per player; it must not support reply chains outside TextChatService.

**Project boundary:** preset pings in older research remain a product candidate, not an approved feature. Roblox Quick Words is the preferred platform-native option to evaluate before custom implementation. No custom chat, radio text, player-authored ping or moderation tool is currently implemented in the production source.

### Content maturity and horror safety gate

The current Creator Hub content-rating guidance defines Roblox maturity levels and regional IARC ratings. The questionnaire is based on the most mature content players can encounter and its frequency, not just the stated genre. For Ruined Season, final review must account for scary vs horrifying elements and frequency, violence against humans and non-humans/monsters, realism, intensity, character reactions, and whether violence is directly shown, inferred or referenced. Actual content rating cannot be pre-approved from a concept document.

**Required gate:** after the actual map, animation, audio, UI, violence/effect and marketing content exists, complete the current Content Ratings Questionnaire, compare IARC and Roblox descriptors, and update the questionnaire when material content changes. Do not claim a particular maturity level in advance.

### Evidence and release boundary

Official sources: [MarketplaceService API](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService), [Developer Products](https://create.roblox.com/docs/production/monetization/developer-products), [Chat system guidelines](https://create.roblox.com/docs/chat/guidelines), [Preset system guidelines](https://create.roblox.com/docs/chat/preset-system-guidelines), [Content ratings](https://create.roblox.com/docs/production/promotion/content-ratings).

No purchase receipt, custom chat/preset, content rating questionnaire, privacy review or live operation was tested. This update changes no owner approval, product catalog, communication feature or release status.

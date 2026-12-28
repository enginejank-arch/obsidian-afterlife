# Codex Start Prompt — Ruined Season 114 Shop Items

You are implementing the Ruined Season shop in the actual Roblox experience through the connected Roblox Studio MCP. This prompt is an execution entry point, not permission to guess or bypass approval gates.

## Read before editing
1. [[114-SKU Item Implementation Bible and Codex Manifest]]
2. [[Roblox SKU Placeholder Reconciliation and Proposed Prices]]
3. [[Shop Extension Concepts — Nine Proposed Items]]
4. [[Ruined Season UI Design System and Screen Concepts]]
5. [[Ruined Season Shop Experience Design]]
6. [[Ruined Season Shop and Monetization Architecture]]
7. [[Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]]
8. [[Friend Trade and Gift UX State Machine]]
9. [[AI Coding Reliability and Roblox Studio MCP Execution Protocol]]
10. Every linked family design brief, modeling pack and Codex asset prompt pack referenced by the Item Bible.

## Mandatory first phase — no code edits
- Inspect connected Studio instances and retain the correct studio_id.
- Inspect the exact place/universe, DataModel, Rojo mapping, source repository, active branch and latest PR.
- Verify current source state; do not assume GitHub main or a vault branch equals the running place.
- Reconcile 114 ProductIds against Creator Hub. Owner intends Developer Products; each must actually resolve to a Developer Product in the correct experience. Stop any mismatch.
- Produce a 114-row report: ProductId, source key, candidate ID, category, proposed display name/price, verified Creator Hub name/type/experience, owner selection, source design brief, actual asset readiness, grant class and blockers.
- Resolve source-key anomalies 10/104 missing, key 69 literal ##, key 1 literal source alias name without inventing IDs.

## Implementation order
A. Establish typed catalog and copy-aware inventory contracts, one authoritative ProductId-to-versioned-grant map, schema migration and validator.
B. Build receipt idempotency and repeatable one-copy grants.
C. Build asset pipeline and representative proof items for five families: Survivor outfit, character Threat, environmental Threat, emote, static banner.
D. Build match reservation, authoritative death consumption, survival return and crash recovery.
E. Build eligible friend gifts/trades with durable escrow/TransferId, passive invites, optional Pending inbox, mutual agreement, server-owned five-second countdown and final policy/price-level validation.
F. Build shop, item detail/preview, inventory, loadout, Exchange, gift, trade, pending, error/recovery states and clean HUD integration.
G. Batch remaining selected concepts only after representative family proof passes. Nine extension concepts remain disabled until owner selection.

## Per-item execution
For every SKU, read the canonical visual brief. Do not invent a new design or rename candidate IDs. Create an asset manifest, source asset, runtime export, thumbnail/icon, preview, provenance, versioned grant definition and QA evidence. Tempest/Wildfire are environmental presentations, not character skins. Banners are static 2D art. Emotes are lobby-only animations. Survivor outfits and Threat cosmetics are cosmetic-only character/environment presentation.

## UI quality contract
Use one coherent design system and existing project architecture. Shop, item detail, preview, inventory, equipped/reserved/available copy states, purchase pending/success/recovery, passive trade invite toast, optional Exchange inbox, two-sided offer, revision reset, both-ready, five-second countdown, completing, completed, cancelled, denied and recovery-pending states must all be authored. No forced menu opening on incoming invites. Support touch/gamepad/keyboard, safe areas, text scaling, focus management, reduced motion and readable HUD layering. Never put a blocking trade modal over an active match.

## Hard safety gates
- Client submits intent; server validates every purchase grant, copy mutation, equip, reservation, death result, gift and trade.
- Unique ProcessReceipt PurchaseId grants exactly one copy; replay grants none; new receipt grants another copy.
- One exact reserved outfit/Threat copy is consumed only on authoritative death; stored duplicates remain. Emotes/banners persist.
- Paid item transfers require both users' PolicyService eligibility and friendship; if Managed Pricing is enabled, apply fresh regional price-level rules at final confirmation.
- No direct uncoordinated two-profile trade writes. Durable escrow, TransferId, idempotent delivery and crash recovery required.
- Never hard-code live price; use platform price APIs.
- No pay-to-win, paid random rewards, fake scarcity, misleading discounts or purchase pressure.
- Keep CommerceEnabled=false and active catalog empty until every release gate passes and owner explicitly authorizes enablement.

## Quality gates
Run Luau/static checks, catalog schema validation, duplicate ID validation, grant completeness, purchase replay/fault injection, data migration rollback, inventory concurrency, match death/survival, two-client transfer and disconnect tests, price/policy denial tests, UI visual review, mobile/gamepad/accessibility checks, five-map visual checks and performance profiling. Independent verification must review the diff and evidence. Do not claim implementation complete based on authored files alone. Report exact blockers, test logs, Studio screenshots and commit/PR links.

Begin with reconnaissance and the 114-row reconciliation report. Do not modify production data or enable commerce during this first pass.


## Mandatory interpretation and reliability references
- [[Production/Ruined Season Shop Catalog Expansion/Item-by-Item Design Detail Addendum - 105 Selected Concepts]] — mandatory candidate-level art direction for every selected item. Do not substitute generic family output.
- [[Research/Codex Misinterpretation Research and Reliability Protocol - Ruined Season Shop]] — mandatory failure-mode controls, phase gates, scenario tests and evidence requirements.
- [[Production/Ruined Season Shop Catalog Expansion/Shop Extension Concepts - Nine Proposed Items]] — nine proposals only; remain disabled pending owner selection.

Before any asset batch, demonstrate a vertical slice and independent review for all five asset families. No bulk generation based only on item names. Treat every unknown numeric spec, rig, UI breakpoint, API or asset ID as a discovery task or blocker, never a guess.

# Ruined Season — Junction Outfitter & Exchange Codex Handoff Specification

**Document ID:** RS-SHOP-HANDOFF-001  
**Version:** 1.0  
**Date:** 2026-12-27  
**Status:** Implementation baseline reconciled; commercial policy and production assets remain owner-gated  
**Authority:** Obsidian vault is canonical for product/design decisions. This document is the implementation handoff derived from the canonical shop experience, shop architecture, catalog proposal, OD-067 lobby constraints, and current Afterlife source branch.

## 1. Purpose

Give Codex one implementation contract for completing the Junction shop without requiring it to infer product policy, invent catalog data, or silently expand V1. The shop is a permanent service inside The Junction social lobby. It is not a sixth map, match mode, or separate destination.

This is a structural and UX implementation specification. It does **not** approve paid V1 commerce, any SKU, price, Creator Hub ID, final asset, or grant payload.

## 2. Authority and precedence

Resolve conflicts in this order:

1. Explicit owner decisions recorded in the current Obsidian decision register.
2. Ruined Season V1 GDD and OD-067 lobby/matchmaking architecture.
3. Ruined Season Shop Experience Design.
4. Ruined Season Shop and Monetization Architecture.
5. Ruined Season Shop Catalog Proposal.
6. This Codex handoff (implementation detail only; it cannot override higher-level product decisions).
7. Existing source behavior.

The Obsidian vault is the canonical product/design record. The Afterlife repository is the executable implementation record. Keep both synchronized when requirements or implementation status materially change.

## 3. Approved structural baseline vs unresolved policy

### Structural baseline for implementation

- A permanent Outfitter & Exchange service exists in The Junction.
- Shop access is available from persistent lobby navigation and an optional physical storefront counter.
- Physical interaction is optional; players must not need to walk to the counter.
- The shop remains usable in a social lobby of up to 24 players and must not obstruct spawn, party/communications, dispatch/matchmaking, destination sightlines, queue space, or circulation.
- The UI is a curated catalog/detail/inventory/equip surface. PlayerDataService remains the durable inventory/profile authority.
- Server snapshots, ownership, equip compatibility, product publication, and transaction outcomes are authoritative.
- The product philosophy is cosmetic identity and expression only. Never sell competitive power or access to core gameplay.
- Every item has a stable internal CosmeticId independent of Roblox product IDs and display names.
- The five threat identity families must be treated fairly: Warden, Bellman, Breaker, Tempest, and Wildfire.
- Touch, gamepad, and keyboard/mouse operation are required.
- Platform-derived prices only; never author or hard-code Robux prices.
- The native Roblox purchase prompt is the payment surface. Do not create an imitation payment prompt.

### Explicitly unresolved owner decision

**Whether V1 enables paid commerce / launches with a live store remains OPEN.** The V1 GDD lists monetization policy and whether V1 includes a store as an open decision. Existing shop experience and architecture docs recommend deterministic cosmetic purchases but do not themselves constitute owner approval.

Therefore:
- Build and verify the shop shell, catalog presentation, owned inventory, equip flow, physical entry, and safe unavailable/coming-soon states.
- Keep `CommerceEnabled = false` and both monetization product tables empty until the owner explicitly approves V1 monetization and supplies approved SKU definitions.
- Do not interpret the existence of Game Pass purchase code, planning slots, or a proposed assortment as approval to sell.
- Do not enable Developer Products, premium currency, bundles, subscriptions, paid random items, paid consumables, trading, or paid gameplay benefits without separate explicit decisions and supporting architecture.

## 4. Player-facing information architecture

### Entry points

1. Persistent `Shop` navigation from the Junction lobby UI.
2. Physical Outfitter & Exchange counter using the `JunctionShopCounter` tag and server-validated interaction.
3. Optional contextual links from loadout/profile screens when those screens exist.

Both entry points open the same shop state and use the same server snapshot. No duplicate catalog or separate physical-shop inventory is allowed.

### Categories

The intended category set is:
- Featured
- Survivors
- Threats
- Emotes & Gestures
- Profiles
- Bundles
- Owned

Render a category only when it has applicable, approved catalog content. Do not render empty categories as broken or temporarily missing. Featured must not use fake scarcity, countdowns, or false urgency.

### Item detail contract

A detail view should present:
- Customer-facing name and concise visual/fantasy description.
- Approved preview asset, or a clearly labeled unavailable placeholder.
- Role, threat, character, lobby, or profile compatibility.
- Ownership/equip state.
- Acquisition route: purchase, earned unlock, or unavailable.
- Exact bundle contents and per-item ownership only if bundles are later approved.
- Current platform-derived price only for a genuinely active, eligible paid listing.
- Cosmetic-only disclosure where confusion with gameplay power is possible.
- Clear back/cancel behavior.

Preview/try-on must be local-only and must never write ownership, inventory, profile, or match state. If a compatible preview rig/asset is not supplied, show the unavailable state; do not fabricate a model or claim try-on is implemented.

### Required presentation states

Loading; catalog available; catalog unavailable/retry; category empty; item detail; preview unavailable/active; unavailable item; earnable; for sale; owned; equipped; retired; purchase prompt opened; purchase cancelled; purchase pending; receipt/grant pending recovery; ownership confirmed; already owned; profile unavailable; equip success; equip rejected.

Do not show "Purchased" based only on a client callback. Ownership is shown only after a durable grant or verified permanent pass entitlement is visible to the server.

## 5. V1 product and fairness policy

Allowed product family candidates, subject to owner approval and final asset/rights review:
- Survivor outfits and purely cosmetic accessories.
- Cosmetic appearance/presentation variants for each of the five Threat identities.
- Lobby/social emotes and gestures.
- Profile banners, titles, frames, badges, and profile-card presentation.
- Fixed-content bundles only if separately approved and fully disclosed.

Hard exclusions:
- Damage, health, speed, stealth, detection, sound footprint, hitbox, objective speed, hazard strength, cooldown, resource capacity, or any match advantage.
- Paid revives, extra lives, escape priority, objective shortcuts, required tools, map access, role-selection priority, or matchmaking priority.
- Paid randomized items, loot boxes, mystery boxes, paid wheels, odds modifiers, or randomized paid bundles.
- Premium currency/currency packs, subscriptions, trading/gifting, repeatable purchases for permanent cosmetics, or paid consumable power in V1.
- Any product that hides essential gameplay information or weakens accessibility/counterplay.

All core gameplay, maps, roles, essential tools, counterplay, and core social features remain available without purchase.

## 6. Catalog and entitlement contracts

- Stable `CosmeticId` is the internal content identity. It is never a Roblox ProductId or PassId.
- Catalog lifecycle is explicit: Draft → Approved → Active → Retired → RecoveryOnly, with only valid transitions defined by the catalog validator.
- Draft/Approved concepts are not public sale listings.
- An Active paid listing requires final approved asset/preview metadata, exact compatibility, an immutable grant definition/version, a real Creator Hub identifier, exact bidirectional mapping, a supported entitlement model, and a support/revocation plan.
- For permanent one-time cosmetics, Game Pass is the current candidate model. The server must require permanent `Owned == true`; temporary `Active` trial access is not permanent ownership.
- Developer Products are repeatable and are not the V1 path for permanent cosmetics.
- Retired owned items remain in the player's inventory and usable unless a documented legal/moderation action requires revocation.
- Bundles are not V1 commitments. If approved later, list exact contents and overlap/partial-ownership behavior; never promise prorating unless platform behavior is verified.
- Earnable items require an approved RewardPolicy and exact unlock condition. Do not invent currency prices or reward thresholds.

## 7. Technical ownership and trust boundaries

| Component | Owns | Must not own |
|---|---|---|
| CosmeticCatalog | Stable IDs, presentation, compatibility, slot, lifecycle, acquisition metadata | Player ownership or receipts |
| MonetizationCatalog | Immutable platform ID → grant definition mapping, versions, commerce kill switch | Profile mutation |
| ShopService | Safe snapshots, server-side request validation, equip authorization, purchase prompt authorization | Client UI state or durable inventory ledger |
| MonetizationService | Single receipt authority, platform receipt validation, grant orchestration | Client-confirmed ownership |
| PlayerDataService | Durable profile, owned CosmeticIds, equipped slots, idempotent grant ledger | Catalog publication policy |
| ShopController | Navigation, rendering, local preview, user intent, truthful status | Granting, price authority, purchase success authority |
| JunctionShopAreaService | Physical greybox/authored area and tagged counter placement | Catalog, inventory, purchases, prices |

All remotes must validate exact schemas, action names, identifiers, profile/session readiness, rate limits, and role/slot compatibility. Client input must never supply trusted PassIds, ProductIds, prices, grants, ownership, or catalog lifecycle.

Keep one ProcessReceipt owner across all places. Use idempotent transaction identities and canonical grant fingerprints. Treat ambiguous writes, duplicate IDs with changed metadata, legacy receipt tombstones without fingerprints, and offline grants as explicit recovery/support cases; never silently grant twice.

Profile lease fencing, per-user serialized persistence, shutdown drain, schema rollout and rollback must remain compatible with the repository's current persistence architecture. Do not add a second profile writer or bypass PlayerDataService.

## 8. Physical storefront contract

- Prefer an authored `Workspace.JunctionShopArea` or designer placement anchor tagged `JunctionShopAreaAnchor`.
- Reuse an authored `JunctionShopCounter` if present; never generate duplicate storefronts/counters.
- Generated greybox is a fallback for development only, not final art or proof of correct placement.
- A fallback based on spawn position or world origin must be treated as temporary and visibly documented; final placement requires Junction greybox review.
- Counter interaction uses the existing server-validated `JunctionShopCounter` path, including profile, character-root, range, and line-of-sight checks.
- Physical shop must not block spawn, central rotunda circulation, party/communications, dispatch/matchmaking, destination bays, or queue staging.
- At 24 lobby members, persistent UI access remains fully usable without counter access or body-blocking.

## 9. Roblox platform commerce contract (conditional)

- Recheck current Creator Hub API documentation before implementation/release.
- Retrieve local player price client-side where managed/regional pricing requires it; verify returned product/pass identity and sale status.
- Server independently resolves the internal CosmeticId to the canonical platform ID and rechecks listing status, sale eligibility, profile readiness, and permanent ownership before opening a native prompt.
- Client submits only CosmeticId.
- Prompt completion is not a durable grant. Server rechecks permanent pass ownership or processes the developer-product receipt through the single receipt authority.
- Show pending/cancelled/error/recovery states truthfully.
- Native Shop/OpenShop handoff is optional and capability-gated; if sandbox/capability restrictions prevent it, disable the entry safely and retain the custom catalog detail surface.
- Never hard-code or invent a price, product ID, pass ID, or creator asset ID.

## 10. Telemetry and privacy

Use approved MonetizationLifecycle event names only where the event contract exists: ShopViewed, ProductDetailViewed, PreviewStarted/Ended, PromptOpened/Cancelled, ReceiptPending/Applied/Conflict, CosmeticEquipped/Unequipped. Transactional events must be server-authoritative. Analytics is not the ownership ledger. Do not log private receipt payloads, profile contents, session tokens, or another player's purchase history.

## 11. Codex execution boundaries

Codex should:
1. Read this handoff and the linked canonical vault documents before editing.
2. Inspect the current PR branch and its latest base/head; do not assume an older branch snapshot.
3. Preserve existing APIs, stable IDs, data schemas, and owner decisions unless a migration is explicitly scoped.
4. Work in small reviewable increments; update this handoff/status and tests with each increment.
5. Add tests only after selecting a Luau test runner compatible with the repo/CI; document the runner and invocation.
6. Run all available static checks, tests, Rojo project validation, and report unavailable Studio/runtime checks without claiming success.
7. Keep commerce disabled unless a separate explicit owner approval and complete product packet exist.
8. Never fabricate assets, platform IDs, prices, grants, support policies, telemetry contracts, or approval status.
9. Produce a changed-file summary, architectural rationale, migration/rollback notes, test evidence, unresolved gates, and exact commit/PR references.

Codex must not merge, publish, enable commerce, create Creator Hub products, or change live experience settings unless the owner explicitly instructs it.

## 12. Acceptance criteria and proof ladder

### Foundation acceptance
- [ ] Persistent Shop navigation opens the shared shop panel.
- [ ] Physical counter opens the same panel and is server validated.
- [ ] No duplicate storefront/counter is generated.
- [ ] Physical placement uses an authored anchor or is explicitly marked temporary.
- [ ] UI remains usable at 24 lobby members and does not block core lobby circulation.
- [ ] Catalog categories are derived from approved content, not static empty tabs.
- [ ] Owned inventory and equip state are server authoritative.
- [ ] Compatibility and equip validation are server enforced.
- [ ] No draft concepts leak into public listings.
- [ ] Missing art/metadata produces a truthful unavailable state.
- [ ] Touch, gamepad, and keyboard/mouse navigation are implemented and tested.
- [ ] Commerce remains disabled with empty product tables unless explicitly approved.

### Commerce acceptance (blocked pending owner approval and product packet)
- [ ] Every paid SKU has approved final asset/provenance, CosmeticId, compatibility, immutable grant definition, real platform ID, price mode, support policy and QA evidence.
- [ ] Publication validator proves exact bidirectional mapping and lifecycle validity.
- [ ] Client displays current platform-derived price and fails closed on lookup errors.
- [ ] Server independently validates listing and opens native prompt.
- [ ] Permanent entitlement/receipt path grants exactly once and recovers ambiguous writes.
- [ ] Cancelled, pending, duplicate, conflict, offline, retired and refund/revocation cases are covered.
- [ ] No paid random items, premium currency or gameplay power exist.

### Proof ladder
1. Static source and project-file validation.
2. Luau lint/type analysis and service/unit tests.
3. Integration tests with fake MarketplaceService/DataStore/Profile dependencies.
4. Fault injection for throttling, ambiguous writes, duplicate receipts, stale leases, disconnects and shutdown.
5. Roblox Studio UI, prompt, physical placement, touch/gamepad and crowd testing.
6. Purchase sandbox and end-to-end durable ownership verification.
7. Explicit owner release approval.

## 13. Canonical source links

- Obsidian: [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Experience Design]]
- Obsidian: [[Architecture/Ruined Season Shop and Monetization Architecture]]
- Obsidian: [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Catalog Proposal]]
- Obsidian: [[Architecture/Ruined Season OD-067 Five-Map Social Lobby and Matchmaking Architecture]]
- Afterlife: `Design/ShopImplementationStatus.md`
- Afterlife: `src/server/Services/ShopService.lua`
- Afterlife: `src/server/Services/JunctionShopAreaService.lua`
- Afterlife: `src/server/Services/CatalogPublicationValidator.lua`


## 14. Implemented local preview and navigation bridge — 27 December 2026

- The active ShopController now creates `PlayerGui.AfterlifeShop.OpenShopRequest`, a client-local BindableEvent. Lobby composition may fire it to open the existing panel; it carries no purchase or server authority.
- The prototype LobbyScreen uses injected `actions.onShop` when available, otherwise it binds to that event if the shop controller is present. It does not create another shop panel.
- `default.project.json` maps `ReplicatedStorage.ShopPreviewAssets` as the approved local preview asset folder.
- Each optional preview is a Model or Accessory named by exact stable CosmeticId. The client clones it into a local ViewportFrame/WorldModel, removes scripts and interactive descendants, anchors parts, disables collision/touch/query where available, and renders it with a local camera. Model assets provide static 3D previews. Accessory assets may be attached to a sanitized clone of the local avatar only when the catalog declares Survivor compatibility and a matching Attachment exists. The live avatar is never changed.
- Preview priority: eligible local Model/Accessory, then approved catalog image, then explicit unavailable placeholder.
- Accessory try-on is preview-only and never equips or writes inventory/profile state. Full outfit replacement, Threat rig try-on, and emote animation preview are not implemented. No approved preview Models or Accessories currently exist.
- The prototype LobbyScreen is still excluded from active Rojo runtime mappings and no production lobby composition root is present in the active runtime tree. The live persistent Shop button and physical counter remain active entry points. Do not claim production lobby ScreenRouter integration complete.
- Source change commit on Afterlife integration branch: `3ad584664c6a16c340268a5546ef7bc6cf4ea017` (preview and navigation bridge), followed by prototype/project-map/documentation commits.


### Preview asset authoring contract

The detailed authoring and QA contract is maintained in Afterlife `Design/ShopPreviewAssetAuthoring.md`. It defines the `ReplicatedStorage.ShopPreviewAssets` folder, exact CosmeticId naming, supported Model and Accessory forms, rig/attachment requirements, safety boundaries, approval packet and QA checklist. The folder is mapped but currently contains no approved preview assets.


### Preview capability correction — 27 December 2026

The Afterlife implementation now includes local Survivor-compatible Accessory try-on in addition to static Model previews. The Accessory is applied only to a cloned local avatar after matching an Attachment; the live avatar and all server/profile state remain unchanged. This does not provide full outfit replacement or Threat rig try-on. The detailed canonical authoring and QA guide is [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Preview Asset Authoring Guide]].

## Owner approval migration — 2026-12-28

The owner-approved V1 documentation record [[Architecture/2026-12-28 Ruined Season Authored V1 Documentation Cross-Reference and Blanket Approval]] and current autonomous production directive supersede older statements in this handoff that V1 shop/catalog inclusion or product presentation awaits owner approval. Complete the V1 launch catalog presentation under delegated authority, including original artwork, icons, descriptions, compatibility and preview states. Historical approval-gate wording above is not current authority.

This design approval does not supply Roblox Marketplace IDs, platform prices, grant payloads or verified asset provenance. Keep purchase activation fail-closed until those actual inputs exist and are recorded. Do not leave the product presentation undesigned because external values are missing.

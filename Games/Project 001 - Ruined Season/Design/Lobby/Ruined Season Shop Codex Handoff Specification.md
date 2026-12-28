# Ruined Season — Junction Outfitter & Exchange Codex Handoff Specification

**Document ID:** RS-SHOP-HANDOFF-001  
**Version:** 1.0  
**Date:** 2026-12-27  
**Status:** OD-070/OD-071 copy, trade and UI policies approved; source migration, production assets and release remain gated  
**Authority:** Obsidian vault is canonical for product/design decisions. This document is the implementation handoff derived from the canonical shop experience, shop architecture, catalog proposal, OD-067 lobby constraints, and current Afterlife source branch.

## 1. Purpose

Give Codex one implementation contract for completing the Junction shop without requiring it to infer product policy, invent catalog data, or silently expand V1. The shop is a permanent service inside The Junction social lobby. It is not a sixth map, match mode, or separate destination.

This handoff includes owner-approved product rules OD-070/OD-071. Those approvals define copy grants, transfer eligibility, death-loss and trade UX; they do not verify Creator Hub listings, approve final sale prices/assets, complete source implementation or authorize turning commerce on.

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

**The decision to launch V1 with live paid commerce and the final release activation remain gated.** OD-070 and OD-071 now approve the product model and trade UX. They do not by themselves activate any SKU or approve a live sale.

Therefore:
- Codex must prepare the copy-aware inventory, trade/gift and death-loss architecture and implement the shop/Exchange UI behind the kill switch.
- Keep CommerceEnabled = false and active product maps empty until all 114 Product IDs are verified as Developer Products in the correct experience, assets/grants and profile migration are production accepted, all receipt/death-loss/transfer/UI tests pass, prices and support policy are approved, and the owner explicitly authorizes activation.
- The nine extra concept additions remain Proposed/Unselected and hidden unless separately selected.
- Do not change Creator Hub prices, publish, or enable commerce under this documentation approval alone.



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

Loading; catalog available; catalog unavailable/retry; category empty; item detail; preview unavailable/active; unavailable item; earnable; for sale; Available quantity; Equipped/MatchReserved; TransferEscrow; Consumed; RecoveryPending; purchase prompt opened; purchase cancelled; purchase pending; copy grant pending recovery; copy granted; profile unavailable; equip success; equip rejected; death-loss pending/confirmed; invite pending/accepted/declined/expired; trade negotiating/ready/countdown/completing/completed/cancelled/recovery pending.

Do not show "Purchased" based only on a client callback. Ownership is shown only after a durable grant or verified permanent pass entitlement is visible to the server.

## 5. V1 product and fairness policy — repeatable paid copies

OD-070 approves all 114 owner-supplied placeholder IDs as intended repeatable Roblox Developer Products, pending Creator Hub verification:
- One new cosmetic copy per unique successful Developer Product receipt.
- Repeat purchases of the same CosmeticId are unlimited; no AlreadyOwned restriction or arbitrary per-player ownership cap.
- Survivor outfit and Threat presentation copy stocks are replaceable. One equipped/reserved copy may be consumed by authoritative death; stored duplicates remain.
- Emote and profile banner copies remain through death.
- Gift/trade of Available copies with Roblox friends is permitted under OD-070 policy; eligibility, regional-price, escrow and recovery safeguards are mandatory.
- The nine creative extension concepts are unselected; no grants or sale listings until the owner explicitly chooses them.

Hard exclusions remain:
- Damage, health, speed, stealth, detection, sound footprint, hitbox, objective speed, hazard strength, cooldown, resource capacity, or any match advantage.
- Paid revives, extra lives, escape priority, objective shortcuts, required tools, map access, role-selection priority, or matchmaking priority.
- Paid randomized items, loot boxes, mystery boxes, paid wheels, odds modifiers, or randomized paid bundles.
- Premium currency/currency packs, subscriptions, paid consumable power, or off-platform/cash-convertible trades.
- Any product that hides essential gameplay information or weakens accessibility/counterplay.

All core gameplay, maps, roles, essential tools, counterplay and core social features remain available without purchase. Baseline Survivor outfits and Threat presentations always remain available without purchase.



## 6. Catalog and copy contracts

- Stable CosmeticId is the content identity, never a Roblox ProductId.
- CopyId identifies one individual inventory copy and is separate from CosmeticId, ProductId and PurchaseId.
- Catalog lifecycle is explicit: Draft → Approved → Active → Retired → RecoveryOnly. Draft/Proposed/Unselected entries are never public sale listings.
- An Active Developer Product listing requires verified Creator Hub listing identity/type/experience, approved final asset/provenance, exact Compatibility/EquipSlot, stable CosmeticId, immutable one-copy grant definition/version, support policy and complete QA evidence.
- Every unique PurchaseId creates one CopyId; duplicate receipt replay creates no additional copy. A new PurchaseId for the same product grants another copy.
- Copy lifecycle includes Available, Equipped/MatchReserved, TransferEscrow, Consumed and RecoveryPending. One copy cannot occupy more than one state.
- A copy may be consumed on death only by the rules in [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]].
- Survivor outfit copies and Threat presentation copies may be death-loss copies; emote/banner copies persist through death.
- A gift/trade transfer is not a purchase and does not create a fresh purchased copy. It transfers the existing CopyId under the durable TransferId state machine.
- Retired products remain resolvable for outstanding receipt recovery; old receipts must not be reinterpreted under a new grant definition.
- Bundle purchase, bundle discount, paid currency, subscriptions and randomized rewards are not V1 commitments.



## 7. Technical ownership and trust boundaries

| Component | Owns | Must not own |
|---|---|---|
| CosmeticCatalog | Stable CosmeticIds, presentation, compatibility, slot, assets, lifecycle, death-loss class | Player copy ownership or receipts |
| MonetizationCatalog | Immutable DeveloperProductId → one-copy grant definition mapping and version/status | Profile writes |
| ShopService | Safe catalog/inventory snapshots, request validation, purchase prompt authorization, equip intent | Durable copy mutation |
| MonetizationService | One ProcessReceipt owner, receipt validation/fingerprint and grant orchestration | Client-confirmed grant or private UI state |
| PlayerDataService | Durable CopyIds, ownership, quantity state, equipped/reserved/escrowed/consumed states, receipt and profile transactions | Pricing, menus, platform prompts or cross-profile coordinator |
| TradeTransferCoordinator | Invite/session/TransferId state machine, offer fingerprint, escrow/commit/delivery/recovery | Direct profile DataStore writes outside PlayerDataService |
| ExchangeService | Pending invites, friendship/policy checks, session requests, safe snapshots and rate limits | Item ownership mutation or client-authored policy |
| Match result/death result owner | Authoritative death/elimination and terminal-result event IDs | Cosmetic inventory mutation |
| Shop/Exchange UI controllers | Navigation, rendering, local preview, user intent and safe state display | Grants, prices, ownership, countdown commit or trade completion |
| JunctionShopAreaService | Physical greybox/authored area and tagged counter placement | Catalog, inventory, purchases or transfer outcomes |

All remotes validate exact schemas, finite numeric values, action names, identifiers, profile/session readiness, rate limits, offer revision/fingerprint and state permissions. Client input never supplies trusted ProductIds, CopyIds, prices, grants, ownership, friend status, policy result, transfer result or catalog lifecycle.

Keep one ProcessReceipt owner per server process. All profile mutations pass through the fenced, ordered PlayerDataService mutation path. TradeTransferCoordinator owns transfer state, not player profiles. Preserve current lease tokens, FIFO mutation queue, receipt fingerprints, shutdown drain and schema rollout discipline.



## 8. Physical storefront contract

- Prefer an authored `Workspace.JunctionShopArea` or designer placement anchor tagged `JunctionShopAreaAnchor`.
- Reuse an authored `JunctionShopCounter` if present; never generate duplicate storefronts/counters.
- Generated greybox is a fallback for development only, not final art or proof of correct placement.
- A fallback based on spawn position or world origin must be treated as temporary and visibly documented; final placement requires Junction greybox review.
- Counter interaction uses the existing server-validated `JunctionShopCounter` path, including profile, character-root, range, and line-of-sight checks.
- Physical shop must not block spawn, central rotunda circulation, party/communications, dispatch/matchmaking, destination bays, or queue staging.
- At 24 lobby members, persistent UI access remains fully usable without counter access or body-blocking.

## 9. Roblox platform purchase and transfer contract

### Developer Product purchase
- Owner intent is that all 114 supplied IDs are Developer Products. Codex verifies each ID in Creator Hub and stops mismatches. Do not silently convert to GamePass.
- Client submits stable CosmeticId to the server. Server resolves exact verified ProductId and current sale eligibility.
- Client opens native PromptProductPurchase. Prompt completion is presentation only.
- ProcessReceipt is the only grant authority. One unique PurchaseId → one durable CopyId; duplicate PurchaseId → prior outcome; new PurchaseId for same SKU → another copy.
- A receipt is acknowledged only after copy grant and durable receipt tombstone are committed.

### Transfer eligibility
- V1 transfer is online Roblox friends in the same Waiting Room server.
- Server calls PolicyService:GetPolicyInfoForPlayerAsync for both parties and requires IsPaidItemTradingAllowed == true. False, missing or failed policy result blocks the transfer.
- When Managed Pricing is enabled, server obtains fresh GetUsersPriceLevelsAsync results at final confirmation. Gift sender price level must be >= recipient; item-for-item trade requires equality. Missing/error result fails closed.
- Only Available copies are transferable. A copy cannot be transferred while equipped, match-reserved, escrowed, consumed or recovery-pending.
- Transfer uses durable TransferId, immutable offer fingerprint/revision, escrow, two-party confirmation, commit decision, idempotent delivery and recovery. Direct sequential profile writes are prohibited.

### Passive invitation and five-second countdown
- Invite receipt never opens Exchange or steals focus. Non-blocking toast provides Accept / Decline / Later. Later/dismiss leaves the invitation in the optional Exchange → Pending inbox.
- Accepting an invite deliberately opens a focused session but is not accepting the item offer.
- Both players must confirm the exact same OfferRevision and OfferFingerprint before the server begins a five-second countdown.
- Either player can cancel. Any offer edit, disconnect, friendship/policy/price-level change, profile lease loss or CopyId invalidation cancels/resets.
- At zero, the server revalidates and starts/continues the durable TransferId commit. Timer completion alone is not success.

### Price and presentation
- Use current player-specific Roblox product information. Never hard-code the vault proposed default price into runtime transaction UI.
- Native purchase prompts are the only payment surface; never imitate a platform payment prompt.
- See [[Production/Ruined Season Shop Catalog Expansion/Friend Trade and Gift UX State Machine]] and [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]].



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

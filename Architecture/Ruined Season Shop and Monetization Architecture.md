# Ruined Season — Shop, Catalog and Monetization Architecture

**Project:** Project 001 — Ruined Season  
**Document ID:** RS-SHOP-ARCH-001  
**Version:** 1.0  
**Date:** 2026-12-27  
**Status:** Proposed architecture / implementation handoff; source changes and runtime verification outstanding  
**Authority:** Obsidian vault is canonical. This document supplements OD-067 and the V1 completion/monetization architecture.  
**Related:** [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Experience Design]], [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Catalog Proposal]], [[Architecture/Ruined Season OD-067 Five-Map Social Lobby and Matchmaking Architecture]]

## 1. Objective

Connect a real, player-facing lobby shop to a durable and auditable item catalog, player inventory, platform purchases, entitlements, receipt recovery and cosmetic equip validation.

A shop is complete only when the entire transaction is correct:

`Catalogued → Discovered → Previewed → Prompted → PlatformConfirmed → ServerValidated → DurablyGranted → Owned → Equipped`

A UI prompt or platform callback alone is not proof of durable ownership.

## 2. Verified current source baseline

The inspected main-branch source contains:
- `MonetizationService.lua`: one ProcessReceipt owner, developer-product catalog validation, profile-session wait, PlayerDataService grant call, and server-side gamepass ownership checks.
- `MonetizationCatalog.lua`: intentionally empty `DeveloperProducts` and `GamePasses` tables.
- `PlayerDataService.lua`: versioned profiles, Currency, Experience, OwnedCosmetics, EquippedCosmetics, RewardTransactions and Receipts, plus profile session leases.
- Lobby and MatchPlace bootstraps that construct monetization services.

The source does **not** establish that a player-facing shop, client inventory, product UI, cosmetic equip UI, real product IDs, final prices, approved grants or purchase support operations exist. Research/61 and Research/72 identify receipt-concurrency and durable grant-definition/versioning gaps. Research/65 describes the wider profile lease-fencing and ordered-persistence work; do not assume those designs are implemented merely because they are documented.

## 3. V1 product philosophy

V1 should sell optional identity and expression only:
- Survivor appearance cosmetics.
- Cosmetic variants for Warden, Bellman, Breaker, Tempest and Wildfire.
- Emotes and lobby gestures.
- Profile banners, titles and frames.
- Fixed-content cosmetic bundles.

Explicitly excluded from V1:
- Damage, health, speed, stealth, detection, objective speed, hazard strength, cooldown, resource capacity or other match-power upgrades.
- Paid extra lives, revives, escape priority, required tools, objective shortcuts or map access.
- Paid randomized items, loot boxes, paid wheels, mystery packs, paid odds modifiers or randomized paid bundles.
- Premium currency and currency packs until a separate economy decision, earn/spend rules, sink/source analysis and policy review are approved.
- Subscriptions and recurring benefit promises.
- Trading/gifting of paid items until regional pricing, policy eligibility, fraud and support are designed.

## 4. Roblox commerce mapping (conditional on Roblox remaining the target)

The repository and source use Roblox/Luau/Creator Hub concepts. Treat this mapping as platform-specific and recheck the current platform documentation before release.

- **Passes:** candidate for permanent one-time cosmetic entitlements and fixed permanent bundles. The server catalog maps pass ID to a stable entitlement definition. For permanent grants, use `MarketplaceService:GetPassOwnershipAsync(player, passId)` and require `Owned == true`. `UserOwnsGamePassAsync` reports active access and can return true during a free trial; it is not sufficient proof of permanent ownership. Never persist trial access as permanent inventory. Keep pass free trials disabled by default for permanent cosmetics unless a separately designed temporary-preview experience is approved.
- **Developer Products:** repeatable purchases only. V1 does not require them unless a later approved repeatable, non-power product exists. A permanent cosmetic must not be exposed as a repeatable product that lets an already-owning player pay again accidentally.
- **Creator Hub Shop / native Shop overlay:** configure only approved products and categories. Evaluate `MarketplaceService:OpenShop(player)` as the native purchase/discovery overlay launched from the Outfitter & Exchange. The custom Junction UI remains the curated experience layer for item previews, compatibility, owned inventory and equip state; avoid maintaining conflicting price/product catalogs. Listed passes and eligible Developer Products may also surface outside the experience, so receipt and entitlement handling must be correct before listing.
- **Dynamic/managed pricing:** never hard-code displayed Robux prices. Resolve current product information at runtime and display the price returned for the player. Recheck pricing API behavior and regional pricing before release.
- **Randomized items:** excluded. If ever proposed, it requires separate policy, eligibility, exact numerical odds and per-user restrictions before any implementation.

Official platform references:
- Monetization overview: https://create.roblox.com/docs/monetize-experiences
- Passes: https://create.roblox.com/docs/production/monetization/passes
- Developer Products: https://create.roblox.com/docs/production/monetization/developer-products
- Shop: https://create.roblox.com/docs/production/monetization/shop
- Managed pricing: https://create.roblox.com/docs/production/monetization/regional-pricing
- Paid random items policy: https://create.roblox.com/docs/production/monetization/paid-random-items

## 5. Logical ownership boundaries

| Component | Owns | Must not own |
|---|---|---|
| MonetizationCatalog | Immutable, versioned product ID → grant definition mapping | Player inventory mutation |
| CosmeticCatalog (new logical catalog) | Stable CosmeticId, asset references, compatibility, slot, presentation metadata, acquisition routes, status/version | Purchase receipts or player ownership |
| ShopQueryService (new logical boundary) | Safe catalog filtering, current price lookup, ownership-aware presentation payload | Durable grant authority |
| MonetizationService | Single receipt callback, pass ownership verification, platform purchase validation | Client UI state or private profile access outside public PlayerDataService APIs |
| PlayerDataService | Durable profile, ownership, equip state, receipt/transaction ledger | Pricing, UI, platform prompts |
| CosmeticInventoryService (new logical boundary) | Equip/unequip validation against owned catalog items and role/context compatibility | Purchase authority or arbitrary profile writes |
| Analytics adapter | Privacy-safe shop funnel and lifecycle events | Transactional ownership, currency or receipt state |
| Client Shop UI | Browse, preview, prompt, render server snapshots | Declaring purchase success, price, ownership or entitlement |

The final source design may combine small logical boundaries into existing modules, but it must not create multiple authorities for the same state.

## 6. Canonical data contracts

### 6.1 CosmeticDefinition

Required fields:
- `CosmeticId`: stable immutable identifier.
- `CatalogVersion`.
- `DisplayNameKey` and `DescriptionKey`.
- `Category`: Survivor, Threat, Emote, Profile, Bundle.
- `Compatibility`: Survivor, one named ThreatId, Lobby, Profile, or explicitly enumerated contexts.
- `AssetKey` / approved asset reference.
- `EquipSlot` where applicable.
- `AcquisitionType`: Earned, Pass, DeveloperProduct (only if approved), or Unavailable.
- `ProductId` only for an approved platform SKU.
- `Status`: Draft, Active, Retired, RecoveryOnly.
- `ContentVersion` and approval/provenance metadata.

Display names and prices are not stable identity. CosmeticId never changes when text or price changes.

### 6.2 ProductDefinition

Required fields:
- Platform product ID.
- Product type (Pass or DeveloperProduct).
- Stable ProductKey.
- CatalogVersion.
- GrantDefinitionVersion.
- Immutable grant payload or payload fingerprint.
- Status (Draft, Active, Retired, RecoveryOnly).
- Grant type and exact CosmeticIds/entitlements.
- Purchase support/refund/revocation policy reference.

Never reinterpret an old receipt using a changed grant definition. A retired product may remain RecoveryOnly for resolving old receipts without appearing for sale.

### 6.3 Public shop snapshot

Only safe fields:
- CatalogVersion.
- Product/Cosmetic stable IDs and display metadata.
- Category, compatibility and preview reference.
- Current platform price and currency label where available.
- Acquisition route and availability.
- Player's own ownership/equip state.
- Bundle contents.
- Pagination/filter state if required.

Never send PurchaseId, receipt payload, DataStore profile, session lease, reserved server data, internal product grant payload or another player's purchase history.

## 7. Purchase and grant lifecycle

1. Client requests a catalog snapshot or item detail by stable ID.
2. Server returns only active and player-eligible items, current ownership and platform-derived price data.
3. Client opens the platform-native purchase prompt for the server-approved ProductId.
4. Client prompt completion is presentation only. It does not grant an item.
5. Platform invokes the server receipt path for Developer Products; server validates PlayerId, ProductId and PurchaseId.
6. Server resolves the product against the active or recovery catalog and waits for the authoritative profile session.
7. PlayerDataService commits the grant and PurchaseId idempotency record atomically under the current fenced profile lease.
8. Only after durable success does the receipt owner acknowledge the purchase.
9. Client refreshes the safe ownership snapshot and shows success only after durable ownership is visible.
10. Failed/uncertain writes remain pending and retryable. Never compensate with an untracked second grant.

For passes, server verifies ownership with the platform API and maps the owned pass to a versioned entitlement. A client assertion is never sufficient.

## 8. Required integrity upgrades before live sale

The current source re-audits identify these blockers. Resolve them before configuring real products:
- Durable receipt tombstones must include ProductId, CatalogVersion, GrantDefinitionVersion and canonical grant-payload fingerprint.
- Same PurchaseId with different ProductId or incompatible payload is a conflict/incident, never a second grant.
- Concurrent callbacks across servers must be fenced and serialized by durable profile ownership; process-local locks are insufficient.
- Profile acquisition must have a fencing token / generation so stale server sessions cannot write after losing ownership.
- All profile mutations must use an ordered per-user mutation path; receipt, reward, equip and progression updates cannot race through independent snapshots.
- Unknown-write outcomes must be reconciled by rereading durable state before retrying.
- Receipt tombstone retention must cover the approved replay/dispute horizon; do not prune unresolved or replayable IDs.
- Shutdown must drain/resolve receipt work without acknowledging an uncommitted grant.
- Purchase support needs safe lookup by correlation/PurchaseId with no disclosure of private profile data.
- Refund, chargeback, moderation revocation and entitlement revalidation policy must be explicit.

Research/61, Research/65 and Research/72 are the detailed source-of-truth engineering references in the game repository; reconcile exact contracts before changing source.

## 9. Inventory and equip rules

- OwnedCosmetics is the durable set of CosmeticIds.
- EquippedCosmetics maps approved equip slots/context to owned CosmeticIds.
- Server validates the item is active or still usable, owned, compatible with the selected role/character/context, and valid for the slot.
- A player cannot equip a Threat cosmetic as a Survivor item or equip two mutually exclusive items into one slot.
- A retired cosmetic remains owned and usable unless policy requires a documented revocation.
- Preview never changes the durable profile.
- Equipping is not a purchase and must not call ProcessReceipt.
- Cosmetic application must not alter hitboxes, movement, visibility, sound footprint, animation timing, telegraph readability, collision, gameplay tags or network authority.

## 10. Catalog versioning and rollout

- Every release pins an explicit CatalogVersion and GrantDefinitionVersion.
- Product IDs are never invented or copied from competitor examples.
- Do not add an active MonetizationCatalog entry until a real published platform ID, approved contents, ownership model and support policy exist.
- Catalog rollout is staged: Draft → Internal/QA → Active → Retired → RecoveryOnly.
- Kill switch may stop new purchase prompts, but must not disable receipt resolution, grant recovery or entitlement verification.
- Existing owned cosmetics remain available during shop outage.
- Roll back presentation/catalog exposure without deleting receipt recovery definitions.

## 11. Analytics and support

Reuse the existing MonetizationLifecycle family where compatible:
- ShopViewed, PromptOpened, PromptCancelled, ReceiptPending, ReceiptApplied, ReceiptConflict, EntitlementChecked.
- Add ProductCategory and CatalogVersion as bounded fields.
- Analytics is not a financial ledger or source of ownership.
- Do not log raw receipt payloads, full profile snapshots, session tokens or unnecessary personal data.
- Support workflow distinguishes unknown SKU, pending receipt, duplicate delivery, conflicting receipt, profile lease loss, durable grant failure, pass ownership unavailable, refund/revocation and retired SKU.

## 12. Release gates

### Design
- [ ] Owner approves commercial scope, shop experience and catalog categories.
- [ ] Each SKU has stable ID, exact contents, compatibility and acquisition path.
- [ ] Price and support/refund policy are approved.
- [ ] No paid gameplay advantage or paid random reward.

### Source
- [ ] Product catalog is real-ID-backed and versioned.
- [ ] Receipt fingerprint and catalog/grant version are durable.
- [ ] Profile fencing and ordered mutation path are implemented.
- [ ] Duplicate/concurrent receipt handling is idempotent across servers.
- [ ] Inventory equip validation is server-authoritative.
- [ ] Client shop UI only renders safe server snapshots.
- [ ] Dynamic price display matches platform prompt.

### Verification
- [ ] Studio purchase sandbox covers success, cancel, duplicate, concurrent callback, player leave, profile timeout, DataStore failure and retry.
- [ ] Pass entitlement checks cover ownership, non-ownership and API unavailable.
- [ ] Catalog migration and retired-product recovery are tested.
- [ ] Purchase cannot grant twice.
- [ ] Shop remains usable on touch/gamepad/keyboard and at full lobby occupancy.
- [ ] Live product IDs and prices are verified in Creator Hub before publication.

## 13. Explicit status

This document defines the architecture target. The current source has monetization primitives but an empty product catalog, no completed player-facing shop, and unresolved receipt/profile integrity work. No real SKU, price, product ID, purchase test, or live transaction is claimed.


## Platform-specific source correction — pass free trials

The current source `MonetizationService:HasGamePass` uses `UserOwnsGamePassAsync`. Roblox's current Pass documentation distinguishes temporary trial access from purchased ownership: `UserOwnsGamePassAsync` can return true during a free trial, while `GetPassOwnershipAsync` returns separate `Owned` and `Active` fields. For permanent cosmetic ownership, only `Owned == true` may create a durable entitlement. `Active == true` without `Owned` is temporary access and must never be saved into `OwnedCosmetics`.

This is a source-level release blocker for permanent pass-backed cosmetics. The implementation issue must include an API migration, failure behavior, ownership refresh, and Studio verification of trial start/expiry. See Roblox Passes documentation: https://create.roblox.com/docs/production/monetization/passes.

## Native Shop integration option

Roblox exposes `MarketplaceService:OpenShop(player)` for opening the experience's personalized native Shop overlay. Evaluate this as the purchase/discovery surface launched from the physical storefront and persistent Shop navigation. The custom Junction panel remains responsible for curated lore/context, compatibility, preview, owned inventory and equip. Creator Hub Shop configuration must not be treated as a replacement for server-side receipt, entitlement and inventory validation. Reference: https://create.roblox.com/docs/production/monetization/shop.


## Source implementation update — 27 December 2026

First source increment is on https://github.com/enginejank-arch/Afterlife/tree/feature/ruined-season-junction-shop-v1 and draft PR https://github.com/enginejank-arch/Afterlife/pull/5.

Implemented: versioned `CosmeticCatalog` category contract (18 hidden Draft planning entries); the single `CommerceEnabled=false` switch is in MonetizationCatalog, server `ShopService` with profile gating/rate limiting/strict `ShopRequest` schemas/safe snapshots/compatibility-checked equip and unequip, client `ShopController` with persistent shop entry and category/owned views, StarterPlayerScripts mapping and WaitingRoom bootstrap wiring. MonetizationService now uses `GetPassOwnershipAsync` and distinguishes permanent Owned from temporary Active trial access.

The platform-native `OpenShop` call is present in the client but cannot be invoked until the server returns `HasLiveProducts=true`; that result is additionally gated by `MonetizationCatalog.CommerceEnabled`, currently false. No products can be sold in this increment.

Not implemented: real SKUs/grants/prices, final item assets/previews, physical shop model, receipt fingerprinting, profile acquisition-token fencing, ordered per-user persistence queue, Studio runtime execution, purchase sandbox tests or published verification. These are mandatory before enabling commerce. The current source remains a partial implementation and the pull request remains draft.


## In-world counter interaction adapter

The lobby source now includes a CollectionService tag contract: `JunctionShopCounter`. The server ShopService binds a ProximityPrompt to tagged BaseParts or Models, validates profile readiness, HumanoidRootPart, server-side distance and line of sight, then sends a server-to-client `ShopOpen` event. The persistent Shop navigation and physical counter share one client panel. This adapter does not generate the counter model; the greybox/environment must add and tag the actual Outfitter & Exchange counter. No tagged world object exists in the current repository source baseline.

Source: https://github.com/enginejank-arch/Afterlife/pull/5 (draft).


### Permanent pass-to-cosmetic mapping implementation

ShopService receives the server GamePassCatalog and only treats a pass as backing a cosmetic when the benefit's `CosmeticId` exactly matches the catalog entry. Ownership is derived from `MonetizationService:GetGamePassOwnership().Owned`; `Active` trial access is not permanent ownership. Equipping a pass-backed cosmetic passes a server-verified entitlement flag to PlayerDataService only after that check. Draft entries have no pass IDs, and the commerce hard gate remains false.

The CosmeticCatalog now holds 18 stable internal planning entries (3 Survivor outfits, 5 Threat cosmetics, 4 emotes, 6 profile banners), all Status Draft. These are not active products, do not appear in player snapshots and cannot be bought.


## Latest source head and verification state

Implementation branch head: https://github.com/enginejank-arch/Afterlife/commit/30d095b54604a12d127b072686397673d61ba002. The source catalog contains 18 Draft-only planning entries; the native Shop handoff is gated by `CommerceEnabled=false`. ShopService maps permanent passes to exact CosmeticIds and uses `GetPassOwnershipAsync().Owned`, never trial-only Active access. PlayerDataService's verified-entitlement equip path is only called by ShopService after this server-side ownership check.

No GitHub Actions runs or commit statuses were returned for the head. No Luau compiler, Studio runtime, purchase sandbox or published verification has been performed. PR #5 remains draft; receipt fingerprinting and profile lease/ordered-mutation work remain blockers to enabling commerce.


### Final source snapshot for this implementation pass

Latest branch head: https://github.com/enginejank-arch/Afterlife/commit/d1c8f416796127318338b14375dd4bc9a55de763 (25 commits ahead of main, 8 changed files). Client ownership refresh after pass purchase and server-enforced tagged counter distance/line-of-sight checks are included. Static checks confirmed catalog, remote, profile gate, rate limiting, compatibility validation, pass entitlement mapping, commerce kill switch and Rojo client mapping. No Actions runs/status checks, Luau compiler, Studio runtime, sandbox purchase or published verification were available/performed. PR #5 remains draft.


## Purchase-integrity implementation update — 27 December 2026

The current shop branch implements the Research/65 and Research/72 source requirements for profile lease fencing, ordered persistence and receipt replay identity:
- Schema-v2 profiles carry a unique LeaseToken per acquisition.
- Every mutation/renew/release compares JobId and LeaseToken and checks lease expiry inside the UpdateAsync transform.
- Active legacy locks without a token are treated as occupied and returned unchanged until expiry; no token is inferred from JobId.
- All per-user writes use a bounded FIFO queue. UpdateAsync retries, cache publication and queue handoff are serialized.
- Shutdown rejects new work, releases loaded profiles and drains accepted queues for a bounded interval.
- Developer-product catalog entries require immutable ProductKey, CatalogVersion, GrantDefinitionVersion, status and grant payload. A shared deterministic canonical fingerprint is recomputed at the service and profile layers.
- Receipt tombstones persist ProductId, ProductKey, CatalogVersion, GrantDefinitionVersion, PayloadFingerprint, GrantedAt and AppliedProfileRevision. A repeated PurchaseId with changed metadata, or an old tombstone without a fingerprint, is rejected as a conflict.

This is source implementation only. Legacy receipt conflicts need an operational reconciliation path. Reward transaction fingerprints/outbox remain separate and the RewardPolicy is unapproved. Schema-v2 data is incompatible with old schema-v1 servers; deploy only behind a controlled server-drain/rollout barrier. No Luau analysis, Studio execution, purchase sandbox or live transaction has been performed. MonetizationCatalog remains empty and commerce remains disabled.


### Synchronized branch status — 27 December 2026

Latest source head: https://github.com/enginejank-arch/Afterlife/commit/9f640288d8b893ff70296a8880b66c822585f646. Branch is synchronized with main (61 ahead, 0 behind); draft PR #5 reports mergeable=true. Shop items now expose truthful Owned, For Sale and Earnable availability states. The source profile lease and receipt fingerprint increments are present, but remain unverified at runtime. No Luau analysis, Studio execution, automated tests, purchase sandbox or published transactions have been run. Commerce remains disabled.

Before release: drain schema-v1 servers before schema-v2 profile writes, establish schema-v2 rollback, reconcile legacy receipt tombstones without fingerprints, complete support/refund/revocation policy, finish physical storefront and final item assets/previews, and execute purchase sandbox/device verification. Reward transaction fingerprints/outbox and approved RewardPolicy remain separate work.


### Server-authoritative pass refresh and preview detail

The client shop includes an item detail surface and optional preview. ShopService forwards preview image IDs and alt text only from catalog definitions that pass the same public visibility rules as the item itself. Draft catalog entries remain hidden and current items have no final preview assets.

The server listens to `PromptGamePassPurchaseFinished`, rechecks `GetPassOwnershipAsync().Owned`, and only then sends a `ShopRefresh` event. The client does not use the purchase-finished signal as ownership authority. Roblox documents `MarketplaceService:OpenShop` as requiring `PromptExternalPurchase`; this LocalScript currently runs outside any sandboxed container. If sandboxing is enabled in the future, grant the minimum required capability and verify the Studio configuration.


### Latest shop source head — 27 December 2026

Latest branch head: https://github.com/enginejank-arch/Afterlife/commit/d80d3344b214c071e60790317c44502246df877d. Branch is 71 ahead of main and 0 behind; draft PR #5 reports mergeable=true. Current source includes item detail/preview UI and server-filtered preview metadata, plus server-authoritative pass purchase refresh only after `GetPassOwnershipAsync().Owned`. `MarketplaceService:OpenShop` requires `PromptExternalPurchase`; the current StarterPlayerScripts LocalScript is unsandboxed, so if sandboxing is enabled later the capability must be explicitly granted and verified.

No final preview assets, product IDs, prices or active SKUs exist. Commerce remains disabled. No Luau compiler, Studio runtime, automated test, sandbox purchase or published verification has been performed.


## Source reconciliation and Codex handoff — 27 December 2026

The implementation handoff is [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Codex Handoff Specification]]. The current Afterlife stacked branch `feature/ruined-season-junction-shop-area-sync` includes the shop and purchase-integrity foundation plus physical shop-area integration. This updates the historical source baseline above; it does not erase the documented runtime and operational gaps.

The V1 GDD still treats monetization policy and whether V1 includes a store as an open decision. The architecture's cosmetic-only direct-purchase recommendation is not itself owner approval. Keep `CommerceEnabled = false`, `DeveloperProducts = {}`, and `GamePasses = {}` until that decision is explicitly closed and complete SKU packets are approved. Source implementation and static inspection are not Luau, Studio, sandbox, or release verification.


## Local preview and navigation bridge implementation update — 27 December 2026

The Afterlife active shop controller now exposes a client-local `OpenShopRequest` BindableEvent for future lobby composition. It opens the existing panel only and conveys no server or purchase authority. The prototype LobbyScreen can use the event, but is not mapped into active runtime and no production lobby composition root currently exists.

Static local 3D previews are supported through Models in `ReplicatedStorage.ShopPreviewAssets`, keyed by CosmeticId. The client clones and sanitizes each Model inside a local ViewportFrame/WorldModel; it never enters Workspace or mutates the player's avatar. This is a preview surface, not character try-on. No preview models or compatible rig/accessory assets are approved. All asset and runtime QA gates remain in force.


## Accessory preview/try-on update — 27 December 2026

The current Afterlife client also supports local Survivor-compatible Accessory try-on. It operates on a sanitized clone of the local avatar, requires a matching named Attachment, calls `Humanoid:AddAccessory()`, verifies an Accessory Weld, and attempts `Humanoid:BuildRigFromAttachments()` on the clone if the client-side weld is missing. A failed attachment falls back safely. This is a preview-only local clone and never changes the live avatar, inventory, profile or match state.

This does not provide full outfit replacement, Threat rig try-on, or emote animation preview. No preview Models or Accessories are approved/supplied. The canonical asset and QA contract is [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Preview Asset Authoring Guide]].


## Pricing research and Managed Pricing cross-reference — 27 December 2026

The current pricing research and provisional Ruined Season price architecture are maintained in [[Production/Ruined Season Shop Catalog Expansion/Roblox Monetization Research and Pricing Strategy]]. That document supplements this architecture with current Roblox Managed Pricing, price optimization, regional pricing, analytics and SKU reconciliation guidance. It does not override the server-authoritative grant, receipt-recovery or owner-approval requirements in this architecture.

- Keep platform prices dynamic and player-specific; the client must not hard-code Robux amounts.
- Verify Pass vs Developer Product type for every owner-supplied ID before mapping it to a grant.
- Use Managed Pricing only after Creator Hub eligibility, dynamic-price validation and owner review.
- Do not activate any product, alter any Product ID, or enable commerce from a price recommendation alone.
- Retain `CommerceEnabled = false` and empty active product maps until the exact SKU packet, transaction tests and owner approval are complete.


## Owner-supplied SKU reconciliation and Codex handoff

The owner-provided 100-row placeholder inventory and proposed prices are documented in [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]]. Codex execution requirements are in [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Roblox Monetization SKU Integration]]. The crosswalk does not establish whether a numeric ID is a Pass or Developer Product; Creator Hub verification is mandatory. Preserve IDs and keep all products Draft/hidden until exact listing type, grants, asset QA and owner approval are complete. Keep `CommerceEnabled=false`.

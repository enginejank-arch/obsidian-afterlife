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


> **Current binding policy correction — OD-070/OD-071:** the earlier permanent-Pass proposal and exclusion of paid-item trading below are superseded for the current owner-directed design. The 114 owner-supplied SKUs are intended as repeatable Developer Products that grant individual cosmetic copies; copies may be gifted/traded with eligible friends; one equipped/reserved Survivor outfit or Threat presentation copy is consumed on authoritative death. Trade invites are passive, pending invites are optional to open, and a trade requires both parties to confirm the same immutable offer before a server-owned five-second countdown. See [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]] and [[Production/Ruined Season Shop Catalog Expansion/Friend Trade and Gift UX State Machine]]. These decisions authorize policy direction, not live commerce or unverified source implementation.

## 2. Verified current source baseline

The inspected main-branch source contains:
- `MonetizationService.lua`: one legacy ProcessReceipt owner in the inspected main baseline, developer-product catalog validation, profile-session wait, PlayerDataService grant call, and server-side gamepass ownership checks. Current Creator Hub also documents BindReceiptHandler for DeveloperProduct receipts; that is an alternative that Codex must evaluate against the deployed Studio engine, not an automatic second handler.
- `MonetizationCatalog.lua`: intentionally empty `DeveloperProducts` and `GamePasses` tables.
- `PlayerDataService.lua`: versioned profiles, Currency, Experience, OwnedCosmetics, EquippedCosmetics, RewardTransactions and Receipts, plus profile session leases.
- Lobby and MatchPlace bootstraps that construct monetization services.

The source does **not** establish that a player-facing shop, client inventory, product UI, cosmetic equip UI, real product IDs, final prices, approved grants or purchase support operations exist. Research/61 and Research/72 identify receipt-concurrency and durable grant-definition/versioning gaps. Research/65 describes the wider profile lease-fencing and ordered-persistence work; do not assume those designs are implemented merely because they are documented.

## 3. Current product philosophy — OD-070

V1 paid catalogue candidates are copy-based cosmetics, never permanent Pass entitlements:
- Survivor outfits;
- presentation cosmetics for Warden, Bellman, Breaker, Tempest and Wildfire;
- lobby emote copies;
- profile banner copies.

Every unique Developer Product receipt increments AvailableCounts[CosmeticId] by exactly one. Players may repeatedly buy the same CosmeticId without an AlreadyOwned restriction or arbitrary per-player business-rule cap. Available copies are fungible stack quantities; only the bounded active equipped/match-reserved units need CopyId/ReservationId tokens. Transfers move stack quantities under durable TransferIds.

Death-loss rule:
- Reserve one selected Survivor outfit copy for the match. Consume exactly that reserved copy only when the authoritative result declares the Survivor dead/eliminated; survive/escape returns it.
- Reserve one selected Threat presentation copy for the match. Consume it only on authoritative Threat Controller/player death/elimination. Tempest/Wildfire are environmental presentation packages; do not invent a death condition if the result contract does not expose one.
- Stored duplicate copies remain. Disconnect or uncertain result is not death.
- Emotes and profile banners are not death-consumed.

Friend gifts/trades are approved only within the restrictions in the paid-copy policy: Roblox friends, same Waiting Room server for V1, both participants eligible under PolicyService, and Managed Pricing price-level safeguards when applicable. There is no Robux/currency settlement, auction house, off-platform trade or cash-convertible reward.



## 4. Roblox commerce mapping — Developer Product copies

- **Developer Products:** all 114 supplied IDs are owner-intended repeatable Developer Products, pending Creator Hub verification. One unique PurchaseId grants exactly one copy. A new PurchaseId for the same ProductId grants another copy; replaying an existing PurchaseId grants nothing more. Do not reject purchases because the player already holds copies.
- **Passes:** these 114 SKUs are not intended to use Pass entitlements. If Creator Hub shows a supplied ID is actually a Pass, stop that row and report the mismatch. Do not silently convert the product type. Any future separate Pass decision requires its own stable entitlement mapping.
- **Receipt authority:** one central Developer Product receipt-processing architecture per server process. The inspected main source uses ProcessReceipt; current Creator Hub also documents BindReceiptHandler for DeveloperProduct receipts with filtered/catch-all precedence and a distinct return enum. Codex must verify engine support and existing registrations before choosing; do not double-register a ProductId. ProcessReceipt callbacks can be concurrent across servers, non-deterministically ordered, and NotProcessedYet has no simple timed redelivery guarantee. Preserve immutable ProductKey/CatalogVersion/GrantDefinitionVersion/fingerprint, fenced durable AvailableCounts increment and PurchaseId tombstone before acknowledging.
- **Player-specific prices:** read runtime MarketplaceService product information. Proposed default prices in the vault are owner-review metadata, never hard-coded client transaction prices. Managed Pricing remains a separate Creator Hub enablement decision; Developer Product Managed Pricing requires dynamically scripted prices.
- **Paid item policy:** the server must retrieve and validate PolicyService eligibility for both Player instances; a client can query only its local player. For Managed Pricing, retrieve price levels at join and re-fetch at final transfer confirmation. PriceLevel ranges 1–1000 (1000 = full global price; 500 = half); gifts require sender >= recipient, trades require equal levels. Do not cache across sessions; failure/missing data blocks transfer.
- **Native Shop:** use only when the current Roblox purchase surface and capabilities are validated; custom Junction UI remains responsible for product detail, inventory quantity, copy selection, compatibility, trade invitations and state feedback.
- **Paid random items, loot boxes, premium currency, gameplay power, subscriptions and paid consumables remain excluded.**

Official references:
- Developer Products: https://create.roblox.com/docs/production/monetization/developer-products
- Player data and purchases: https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing
- PolicyService: https://create.roblox.com/docs/reference/engine/classes/PolicyService
- Regional pricing: https://create.roblox.com/docs/production/monetization/regional-pricing
- Client-server security: https://create.roblox.com/docs/scripting/security/client-server-security



## 5. Logical ownership boundaries

| Component | Owns | Must not own |
|---|---|---|
| MonetizationCatalog | Immutable ProductId → copy-grant definition, versions, status, kill switch | Player-profile mutation |
| CosmeticCatalog | CosmeticId, display metadata, compatibility, asset references, equip slot, lifecycle | Receipts or copy ownership |
| PlayerDataService | Copy inventory, ownership, equipped/reserved/escrowed/consumed states, receipt/copy transaction ledger | Price, UI, platform prompt or cross-profile trade coordinator |
| MonetizationService | One ProcessReceipt owner, receipt validation, fingerprint and one-copy grant orchestration | Client-confirmed purchase or arbitrary profile writes |
| CosmeticInventory boundary | Equip/unequip, quantity-safe inventory snapshots, copy reservation/return/consume authorization | Purchase authority |
| TradeTransferCoordinator | Invite/session/TransferId state machine, escrow/commit/delivery/recovery orchestration | Direct DataStore profile writes outside PlayerDataService |
| ShopService / ExchangeService | Safe snapshots, remotes, request validation, policy and friendship gate orchestration, UX states | Direct profile mutation |
| Client Shop/Exchange UI | Browse, preview, request, render safe snapshots and user intent | Granting, prices, ownership, offer fingerprint or commit authority |
| Match result/death result owner | Authoritative death/elimination result and stable event identity | Cosmetic inventory writes |
| Analytics adapter | Privacy-safe funnel and lifecycle telemetry | Transactional state or ownership |

The final source design may combine logical boundaries, but it must retain one authoritative owner for each mutable state and one idempotency identity per operation.



## 6. Canonical data contracts

### 6.1 CosmeticDefinition
- Stable CosmeticId; catalog/content version.
- Display name/description keys.
- Category: Survivor, Threat, Emote or Profile.
- Compatibility: Survivor, named ThreatId, Lobby or Profile.
- Approved asset/provenance/preview reference.
- EquipSlot and presentation metadata.
- Acquisition route and publication status.
- DeathLossClass: SurvivorOutfit, ThreatPresentation, PersistentSocial (emote/banner).
- Status: Draft, Approved, Active, Retired, RecoveryOnly.

### 6.2 DeveloperProductDefinition
- Exact Developer Product ID (verified in Creator Hub).
- Immutable ProductKey, CatalogVersion and GrantDefinitionVersion.
- CosmeticId and exact quantity grant (one copy per unique receipt).
- Canonical payload fingerprint and source policy.
- Status (Draft, Active, Retired, RecoveryOnly).
- Support/recovery policy reference.

### 6.3 CosmeticCopy
- AvailableCounts[CosmeticId]: compact non-negative integer for fungible Available units.
- CopyId/ReservationId: unique active token created when one unit leaves the Available stack for equip/match reservation or another individually stateful operation.
- Active token binds CosmeticId, owner, grant/source operation reference where available, lifecycle state and MatchId/death event.
- TransferRecord: stable TransferId, immutable offer fingerprint, CosmeticId/quantity lines, escrow/commit/delivery state and idempotency references.
- Do not store an unbounded row per un-equipped purchased copy inside a player profile.

### 6.4 Public shop/exchange snapshot
Expose safe fields only: catalog version, CosmeticId, approved display metadata, compatibility, preview reference, current player-specific price, available quantity, equipped/reserved indicator, invite/session state, offer revision and user-facing outcome. Never expose CopyId, PurchaseId, raw receipt, DataStore profile, lease token, internal fingerprint, hidden inventory or another player's private purchase history.



## 7. Purchase and grant lifecycle

1. Client requests a safe catalogue/inventory snapshot.
2. Server returns active, eligible items and available quantities with current player-specific price display data.
3. Client submits intent to purchase the stable CosmeticId; server resolves the exact verified Developer Product ID.
4. Client opens the platform-native Developer Product prompt. Prompt completion is presentation only.
5. Roblox invokes the single ProcessReceipt owner; server validates PlayerId, ProductId and PurchaseId.
6. Server resolves the immutable product/grant version, waits for the correct fenced profile session and increments AvailableCounts[CosmeticId] by one under a durable PurchaseId idempotency operation.
7. PlayerDataService commits the copy grant and PurchaseId tombstone atomically within the profile transaction.
8. ProcessReceipt returns PurchaseGranted only after the durable write is confirmed; unresolved outcome remains retryable.
9. Client refreshes from the server and displays the updated quantity only after the durable grant is visible.
10. A genuinely new PurchaseId for the same ProductId adds a new copy. Same PurchaseId replay never adds a second copy.

No client purchase-complete callback grants an item. Never use an AlreadyOwned check for these repeatable Developer Product SKUs.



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

### Storage growth and receipt ledger

Roblox documents a 4 MiB maximum DataStore value per key plus per-key throughput quotas. Keep Available inventory as compact stack counts and bound active CopyId/ReservationId records by actual equip/match slots. Do not persist an ever-growing array of one object per purchased copy in the player profile.

Keep receipt PurchaseId replay protection durable. If receipt markers approach the profile key-size budget, Codex must design and test deterministic receipt-ledger partitions/shards with an explicit intent/apply/confirm recovery protocol before splitting writes across keys. Keep data that must mutate atomically together in one key where possible. Roblox DataStore does not provide a transaction across arbitrary keys. MemoryStore may coordinate short-lived presence/locks but is not the durable receipt or transfer ledger.

Roblox references: https://create.roblox.com/docs/cloud-services/data-stores/best-practices · https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits · https://create.roblox.com/docs/cloud-services/memory-stores.


## 9. Copy inventory, equip and death-loss

- PlayerDataService owns the durable copy inventory. Boolean OwnedCosmetics is not sufficient.
- Equip and match reservation identify a bounded active CopyId/ReservationId token. Available inventory is represented by compact CosmeticId stack counts.
- One selected Survivor outfit unit and one applicable Threat presentation unit may be reserved for a MatchId using an active CopyId/ReservationId. Reserved units cannot be traded/gifted or used in another match. Consuming a reserved token decrements the active reservation; returning it increments AvailableCounts exactly once.
- Authoritative Survivor death consumes exactly the reserved outfit copy; survive/escape returns it.
- Authoritative Threat Controller/player death/elimination consumes exactly the reserved Threat presentation copy only when the match result model exposes that event. Tempest/Wildfire remain environmental. Do not invent death semantics.
- Stored duplicate copies remain. Disconnect/uncertain result is not death. Emotes and profile banners persist through death.
- Retired copies remain available/transferable according to policy unless a documented moderation/legal action blocks them. Consumed copies are terminal.
- All state transitions require stable idempotency keys and ordered profile mutations. Preview never changes inventory.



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


## 14. OD-070/OD-071 implementation correction — copy inventory, trades and passive invitations

The earlier permanent-Pass and no-trading assumptions in historical source snapshots are superseded by the current owner decisions OD-070 and OD-071. The controlling detailed specifications are:
- [[Production/Ruined Season Shop Catalog Expansion/Paid Cosmetic Copies, Trading, Gifting and Death-Loss Policy]]
- [[Production/Ruined Season Shop Catalog Expansion/Friend Trade and Gift UX State Machine]]
- [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]]
- [[Research/2026-12-27 AI Coding Reliability and Roblox Studio MCP Execution Protocol]]

Binding additions:
- All 114 owner-supplied IDs are intended Developer Products and each unique receipt grants one new transferable copy; repeated purchase of the same SKU is allowed without a per-player AlreadyOwned blocker.
- Copy-aware inventory and schema-v3 migration replace Boolean ownership.
- One equipped/reserved Survivor outfit or Threat presentation copy may be consumed on authoritative death; survive/escape returns it; stored duplicates are not lost. Emotes and banners persist.
- Gifts/trades are limited to online Roblox friends in the same Waiting Room server for V1, subject to per-user PolicyService eligibility and Managed Pricing price-level protections when applicable.
- Trade invitations are passive. Accept/Decline/Later toast; Later leaves the invite pending in Exchange → Pending. No menu auto-opens.
- Both users must confirm the same immutable offer revision/fingerprint. Only then server begins five-second countdown. Either may cancel; any offer edit/eligibility/state change aborts. At zero the server revalidates and commits through a durable TransferId coordinator.
- Clean Shop, Inventory, Exchange, toast and trade surfaces share the Ruined Season UI system and pass touch/gamepad/keyboard, safe-area, latency and two-client testing.
- The current inspected source branch remains Pass/Boolean-ownership oriented; this is a source migration requirement, not an implemented feature.

**Implementation boundary:** OD-070/OD-071 approve the product and UX policies. They do not activate commerce or constitute source/runtime verification. Keep CommerceEnabled false until creator listing verification, migration, assets, transaction recovery, Studio QA and explicit release approval pass.



## Salvage economy and progression addendum — 27 December 2026

OD-072 and OD-073 add the approved Salvage acquisition route and infinite progression system. The canonical specification is [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]]; the API contract is [[API Contracts/ProgressionService, QuestService and EconomyService - API Contract]]; the Codex execution handoff is [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Salvage Economy, Progression, Quests and Prestige]].

The shop now has two independent purchase routes for the same cosmetic copy:
- **Robux:** the existing repeatable Developer Product route. One new durable receipt grants one additional copy.
- **Salvage:** a server-authoritative in-experience purchase. Salvage is earned through matches, qualified live-match time, level-ups and quests. It is not a MarketplaceService payment type and cannot be used as input to a Developer Product prompt.

The initial Salvage cost is 100× the approved default Robux price for each SKU. It is anchored to the versioned default price, not a player-specific regional/optimized Robux price. Every Salvage purchase atomically debits the wallet and grants one copy through PlayerDataService. No ownership Boolean or AlreadyOwned blocker may prevent additional purchases.

The currency is named Salvage, is non-premium, and is not purchased with Robux, gifted, traded, converted or cashed out. Cosmetic copies may be gifted/traded as defined by OD-070/OD-071; currency never moves between players.

Initial daily/weekly quest rewards, match/time caps, XP curve, optional Prestige, CareerLevel and all milestones are defined in the canonical architecture and quest specification. Daily objectives remain role/map-neutral; standard weekly completion is flexible; the 10-Threat-match target persists as an optional specialist contract rather than a weekly gate.

**Source status:** the inspected source branch still has schema v2, Currency/Experience/Level fields, Boolean cosmetic ownership and a Pass-oriented shop path. It does not have the Salvage route, career progression, prestige or quests. This section is a product/implementation contract, not evidence of live code or data migration.

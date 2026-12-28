# Ruined Season — The Junction Shop Experience Design

**Project:** Project 001 — Ruined Season  
**Document ID:** RS-SHOP-DESIGN-001  
**Version:** 1.0  
**Date:** 2026-12-27  
**Status:** OD-070/OD-071 owner-directed copy, transfer and UI policy incorporated; implementation and production approval remain open  
**Authority:** Obsidian vault is canonical. Subordinate to the V1 GDD, OD-067, the Lobby Design Document, the Monetization and Shop Architecture, and the Ruined Season Art Direction Bible.  
**Related:** [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Five-Map Social Lobby Design Document]], [[Architecture/Ruined Season Shop and Monetization Architecture]], [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Catalog Proposal]]

> **Truth boundary:** This document defines the intended shop experience. It does not create approved SKUs, real Roblox product IDs, prices, final assets, purchase grants, or implementation evidence.

---

## 1. Purpose and player promise

The Junction includes a permanent, discoverable shop where players can inspect, preview, acquire, equip and manage optional items sold by Ruined Season. The shop is part of the social refuge, not a separate game mode or a generic neon storefront.

The shop must:
- Give players a clear view of what is available, what they own, and how an item can be acquired.
- Support cosmetic products and profile expression across both Monster and Disaster survival pillars.
- Keep the free core game complete and fair.
- Never imply that a cosmetic purchase improves survival, damage, detection, objective speed, hazard strength, role selection or matchmaking priority.
- Remain usable from the lobby UI and a physical in-world shop location.
- Render truthful, server-backed ownership and availability.

**Working in-world name: THE OUTFITTER / SUPPLY COUNTER.** The label is a proposed presentation name. The commercial function is a shop, regardless of final lore naming.

## 2. Physical placement in The Junction

Add a dedicated **Outfitter & Exchange** storefront on the edge of the Operations Rotunda, adjacent to but not blocking the Party / Communications Desk or Matchmaking / Dispatch Desk.

Spatial requirements:
- Visible from the central rotunda through a strong sign and a distinct warm practical light source.
- One clear entrance and a small preview/display zone; no long browsing corridor.
- The counter must not occupy the spawn landing zone, primary circulation path, destination-bay sightlines or queue staging space.
- A small changing/inspection alcove may be placed behind the counter if the greybox proves it does not create a crowd choke.
- Physical display mannequins, lockers, garment racks, insignia boards or specimen display cases are optional art dressing. They are not separate authoritative inventories.
- At 24 lobby members, players must still be able to access the shop through the persistent UI without crowding or body-blocking the physical counter.
- The storefront is a hub service area, not a sixth map destination.

## 3. Navigation and information architecture

The shop is accessible through:
1. Persistent lobby navigation: **Shop**.
2. Physical Outfitter & Exchange interaction.
3. Optional contextual links from owned-item loadout/profile screens.

The shop opens as a focused panel with the player's current balance/ownership summary only where those values are approved and authoritative. Do not add a second currency merely to decorate the UI.

Proposed tabs:
- **Featured:** curated seasonal or launch highlights; never fake a countdown or false scarcity.
- **Survivors:** survivor outfits and approved survivor presentation cosmetics.
- **Threats:** cosmetics grouped by the five threat identities.
- **Emotes & Gestures:** lobby/social expression.
- **Profiles:** banners, titles and profile frames.
- **Bundles:** fixed-content cosmetic bundles with every included item listed.
- **Owned:** owned items, equip state and duplicate-safe inventory management.

A tab is hidden only when it has no applicable catalog content. The UI must not show empty tabs as if products are temporarily missing.

Each item detail view includes:
- Display name and concise fantasy/visual description.
- Full preview and applicable role/character/map compatibility.
- Exact included contents for bundles.
- Ownership state.
- Acquisition route: direct purchase, earned unlock, or unavailable.
- Current price as returned by the platform purchase API when applicable; never hard-code a price that can diverge from regional/managed pricing.
- Purchase confirmation flow and clear cancel/back behavior.
- Clear statement that the item is cosmetic where confusion with gameplay power is possible.

## 4. Product families

The V1 shop should focus on identity and expression.

### 4.1 Survivor cosmetics
- Outfit sets and clothing variations.
- Cosmetic accessory/appearance variants where supported by the final character rig.
- Non-functional profile presentation linked to Survivor identity.
- No camouflage, concealment, hitbox, visibility, sound, movement or interaction advantage.

### 4.2 Threat cosmetics
- Cosmetic appearance variants for Warden, Bellman, Breaker, Tempest and Wildfire.
- Cosmetic lobby poses, entrance/intro presentation and victory presentation where technically supported.
- No changed attack silhouette, telegraph clarity, hitbox, detection, movement, cooldown, hazard radius or counterplay.

### 4.3 Social expression
- Emotes and gestures that are safe in the lobby and do not block navigation, obscure UI, or interfere with queue interactions.
- No paid gameplay communication advantage. Essential pings and accessibility cues remain free.

### 4.4 Profile identity
- Banners, titles, frames, badges and profile-card presentation.
- Achievement and mastery-earned variants alongside paid cosmetics.
- No paid leaderboard placement, hidden matchmaking priority or deceptive prestige indicator.

### 4.5 Bundles
- Fixed-content bundles only.
- List every included item and its individual ownership state before purchase.
- If the player owns part of a bundle, show the exact remaining contents and the platform-supported price behavior; do not promise automatic prorating unless verified.
- No randomized bundle contents or mystery boxes in V1.

## 5. V1 commercial guardrails — OD-070 copy model

Paid cosmetics are **repeatable Developer Product copies**, not permanent entitlements. All 114 supplied product IDs are owner-intended Developer Products pending Creator Hub verification.

- One successful, unique Developer Product receipt grants one new copy.
- Players may buy the same CosmeticId repeatedly. Do not show AlreadyOwned or block a new purchase merely because a copy is already in inventory.
- Inventory tracks individual CopyIds and lifecycle state; UI may group Available identical copies into a visible quantity.
- Survivor outfits and Threat presentations use one equipped/reserved copy at a time. That copy is consumed only on authoritative death/elimination. Survive/escape returns it; stored duplicates remain.
- Emote and profile banner copies are not consumed on death.
- Players may gift/trade available copies with Roblox friends, subject to both users' paid-item-trading policy and applicable regional/Managed Pricing checks.
- V1 gifts/trades are online, same Waiting Room server, friends-only, one-way gift or item-for-item trade. No currency/Robux settlement, auction listings, third-party sales or off-platform exchange.
- All gameplay-critical systems, maps, roles, essential tools, counterplay, progression access and core social features remain available without purchase.
- No paid random rewards, loot boxes, premium currency, paid power, subscriptions, pay-to-win, fake discounts or false scarcity.
- Default free Survivor outfits and Threat presentations remain available, ensuring every player can participate without buying replacement stock.
- Display the current player-specific price from Roblox, not a hard-coded global price. Proposed defaults in the SKU crosswalk are not the transaction price unless Creator Hub independently confirms them.
- Refund, revocation, moderation and support policy must be implemented before live commerce.



## 6. Preview, try-on and loadout behavior

- Players may preview an item before purchasing.
- Preview must not write ownership or equip state.
- Preview changes are local presentation only and cannot alter match gameplay.
- Preview must work on supported touch, gamepad and keyboard/mouse input.
- Items show compatibility: Survivor, named Threat, lobby-only, profile-only, or all supported contexts.
- The shop and inventory must distinguish **Owned**, **Equipped**, **Earnable**, **For sale**, **Unavailable**, and **Retired**.
- Retired items remain visible in the player's owned inventory and remain usable unless a documented moderation/legal reason requires revocation.
- An item that is unavailable for purchase must not be represented as purchasable.

## 7. Relationship to inventory, copy lifecycle and transfers

The Shop is a catalogue/purchase surface; PlayerDataService remains the durable profile and copy-inventory authority. A transfer coordinator may own the TransferId state machine, but it must mutate profile inventory only through PlayerDataService's fenced, ordered mutation APIs.

### 7.1 Copy inventory
- CosmeticId is the content identity; CopyId is the individual transferable copy identity.
- A copy records CosmeticId, owner, grant/source reference, grant/catalog version and lifecycle state.
- States: Available, Equipped/MatchReserved, TransferEscrow, Consumed, RecoveryPending.
- Available copies can be counted together in the UI. Equipped/reserved/escrowed/consumed copies remain individually represented by the server.
- Equip, match reserve, trade/gift and death-loss reference a concrete CopyId. No copy can occupy two states simultaneously.
- Clients never submit trusted CopyIds as proof of ownership. They submit bounded CosmeticId/quantity intent; the server resolves and validates copies.

### 7.2 Match death-loss
- One selected Survivor outfit copy is reserved at match loadout lock; authoritative death consumes exactly that copy.
- One selected Threat presentation copy is reserved for the assigned Threat Controller; authoritative controller death/elimination consumes exactly that copy.
- Survival/escape returns the reserved copy. Disconnect and uncertain match results are not death.
- Tempest/Wildfire are environmental presentation systems. Do not invent a death trigger if the match result contract does not expose an authoritative Threat Controller elimination.
- Stored duplicates remain; emotes and banners persist through death.
- Copy consumption/return is idempotent and recovered against MatchId + UserId + CopyId + authoritative event/result identity.

### 7.3 Gifts and trades
- Same-server, online Roblox friends only for V1.
- PolicyService must return IsPaidItemTradingAllowed true for both participants. Fail closed on false or failed lookup.
- If Managed Pricing is enabled, use fresh GetUsersPriceLevelsAsync results at final confirmation: gift sender level >= recipient; trade levels equal.
- Only Available copies can be transferred. Gifts are one-way; trades are item-for-item. No currency, Robux or external settlement.
- Trade uses durable TransferId, immutable offer fingerprint and revision, escrow, two-party confirm, commit decision, idempotent delivery and crash recovery. Do not use two uncoordinated profile writes.
- Trade invite arrival never opens a menu or steals focus. Recipient gets Accept / Decline / Later toast; Later/dismiss leaves it in Exchange → Pending.
- Accepting is a voluntary player action and opens the negotiation panel; accepting the invitation does not accept any offer.
- Both players confirm the exact same offer revision/fingerprint before the server starts a five-second countdown. Either can cancel; any offer edit, disconnect, policy/friendship/price-level/lease/copy change cancels or resets.
- The server revalidates at countdown end and commits through the transfer coordinator. Timer completion alone is not success. UI shows Completed only after durable completion.
- Exchange is a Waiting Room-only feature, never a forced active-match popup.



## 8. Lobby shop presentation and atmosphere

The shop should feel like a practical outfitter's counter in an emergency coordination refuge:
- Reclaimed lockers, tagged clothing rails, evidence-style display cases, salvaged signage, inventory cards and clipped paper labels.
- Warm task lighting with the project's approved material palette; avoid arcade neon, fantasy gem piles, casino wheels or bright mall retail language.
- Display products as curated artifacts, not loot drops.
- The five threat identity sections may use each threat's approved visual language, but the shop must not make one pillar appear commercially privileged over the other.
- Sound is restrained: paper/card handling, locker mechanisms, fabric movement and quiet radio ambience. Purchase success uses a concise, non-intrusive UI sound.

All physical dressing follows the Ruined Season Art Direction Bible and approved shared material standards. Do not introduce new material IDs or unapproved palette definitions.

## 9. Accessibility and device behavior

- Full shop operation on touch, gamepad and keyboard/mouse.
- Large touch targets, visible focus state, deterministic back navigation and safe mobile layout.
- Text labels accompany icons.
- Rarity or availability never relies on color alone.
- Item previews can be reduced or disabled for performance/accessibility.
- Motion, camera movement and animated previews respect reduced-motion settings.
- Prices, item contents and purchase consequences are readable before confirmation.
- Purchase prompts use platform-supported native purchase flows; the game never imitates a platform payment prompt.

## 10. Required states

- Loading catalog.
- Catalog available.
- Catalog unavailable / retry.
- Item detail.
- Preview active.
- Purchase prompt opened.
- Purchase cancelled.
- Purchase pending / receipt not yet resolved.
- Ownership confirmed.
- Grant pending recovery.
- Already owned.
- Item retired.
- Item unavailable in this experience or for this player.
- Equip success / equip rejected.
- Profile unavailable.

Never show "Purchased" based solely on a client purchase-complete callback. Show ownership only after the server's durable grant or verified entitlement check.

## 11. Telemetry

Use the existing approved MonetizationLifecycle event family where compatible:
- ShopViewed.
- ProductDetailViewed.
- PreviewStarted / PreviewEnded.
- PromptOpened.
- PromptCancelled.
- ReceiptPending.
- ReceiptApplied.
- ReceiptConflict.
- CosmeticEquipped / CosmeticUnequipped.

Events must be server-authoritative where transactional. Analytics is not the ownership ledger. Do not log private receipt payloads, profile contents or secrets.

### Shop and Exchange UI quality requirements
- Reuse [[Design/Client/Ruined Season UI Design System and Screen Concepts]] for palette, typography, semantic status and restrained motion.
- Provide clean, consistent screens for Shop categories, item detail/preview, inventory quantities, equipped/reserved/consumed status, Exchange Pending invites, trade offer review, dual-ready state, countdown, completion, cancellation and recovery.
- Passive invite toast never forces a menu, captures focus, blocks gameplay or obscures essential HUD.
- The Exchange entry has a server-backed pending badge; dismissing a toast is not declining the invite.
- The five-second countdown uses a shared server deadline for display. Client timers never commit a transfer.
- Touch layouts use separated thumb-reachable controls and safe-area padding. Gamepad uses deterministic focus order and visible focus. Keyboard/mouse has full parity. PreferredInput switches do not lose current selection or focus.
- No hover-only information, color-only statuses, tiny touch targets, text clipping, looping decorative motion, or overlays on critical gameplay controls.
- Test phone/tablet/desktop aspect ratios, text scaling, reduced motion, low graphics and 24-player Waiting Room occupancy. Capture screenshots for static states and short video for timed transitions.

## 12. Acceptance criteria

- [ ] Shop is reachable from persistent lobby navigation and the physical Outfitter & Exchange.
- [ ] The storefront is part of The Junction, not a separate gameplay map.
- [ ] Physical shop access remains optional and usable at 24 lobby members.
- [ ] Shop categories reflect actual approved catalog contents.
- [ ] All five threat identities have a fair cosmetic category path.
- [ ] Survivor cosmetics and social/profile cosmetics are supported.
- [ ] Every item has a stable ID, compatibility, ownership model, acquisition route and status.
- [ ] Bundle contents are fully disclosed.
- [ ] No V1 paid random rewards, premium currency, consumable power or gameplay advantage.
- [ ] Price display uses current platform product information.
- [ ] Client purchase completion never grants ownership.
- [ ] Owned inventory and equip state are server-authoritative.
- [ ] Purchase pending/failure/retry states are truthful.
- [ ] Touch, gamepad and keyboard/mouse flows are accessible.
- [ ] Shop works without blocking party, map browsing or matchmaking.
- [ ] No final product ID, price, asset or live status is fabricated.
- [ ] Greybox crowd review, UI review, purchase sandbox verification and end-to-end evidence are recorded before release.

## Final design statement

**The Junction shop is a permanent, atmospheric outfitter and identity exchange. It sells deterministic cosmetic expression across Survivors, all five Threat identities, social emotes and profile presentation. It is always accessible but never mandatory, and it never sells competitive power.**


## Platform storefront integration note

Where Roblox remains the shipping platform, evaluate the native `MarketplaceService:OpenShop(player)` overlay as the platform purchase/discovery surface launched from the physical Outfitter & Exchange and persistent Shop navigation. Keep the custom Junction experience layer for curated item presentation, compatibility, preview, owned inventory and equip. Do not maintain conflicting hard-coded prices. This is an integration recommendation pending source implementation and UX validation.


## Implementation status — 27 December 2026

A first source implementation increment now exists on https://github.com/enginejank-arch/Afterlife/tree/feature/ruined-season-junction-shop-v1 (draft PR https://github.com/enginejank-arch/Afterlife/pull/5): persistent lobby Shop entry, responsive category browser, owned-item view, server-backed shop snapshots, and server-side equip/unequip validation. The client can hand off to Roblox's native Shop overlay only after approved live products exist and the server commerce hard gate is enabled.

The physical Outfitter & Exchange environment, counter/proximity interaction, product thumbnails/3D preview, approved item definitions, product IDs/prices and live purchase flows are not implemented. The catalog remains empty and commerce is explicitly disabled. No Studio, device, purchase-sandbox or live verification is claimed.


The source increment also adds the `JunctionShopCounter` CollectionService tag contract. When the physical counter BasePart or Model is added to the Junction greybox and tagged, the server attaches a ProximityPrompt and opens the same client shop panel after validating distance and line of sight. The interaction adapter exists; the actual environment model and tag placement do not yet exist.


The source catalog now includes 18 stable internal planning entries aligned to the proposed V1 assortment: three Survivor outfits, one cosmetic variant for each of the five Threats, four emotes and six profile banners. Every entry is Draft-only, hidden from the player catalog, and has no Roblox product ID or price. Historical pass-backed implementation note, superseded by OD-070: the intended V1 paid catalog now uses repeatable Developer Product copies, AvailableCounts by CosmeticId, and bounded active CopyId/ReservationId tokens. The current inspected source branch still needs migration; do not treat this historical pass path as the target architecture. Commerce remains disabled.


## Physical Outfitter & Exchange area implementation — 27 December 2026

A lobby-only physical area scaffold now exists on the stacked source branch [feature/ruined-season-junction-shop-area](https://github.com/enginejank-arch/Afterlife/tree/feature/ruined-season-junction-shop-area-sync), based on the current shop branch. `JunctionShopAreaService` is constructed by `WaitingRoomBootstrap` after `ShopService` starts. If an authored `Workspace.JunctionShopArea` or any existing `JunctionShopCounter` tagged counter is found, it is preserved and no duplicate storefront is generated. If neither exists, a lightweight open-front greybox storefront is generated, with an Outfitter & Exchange sign, accessible front approach, counter, lockers/display shelves and task lighting. Its counter receives the existing `JunctionShopCounter` tag, allowing ShopService to attach its existing server-validated proximity prompt and open the same shop panel.

Placement precedence:
1. A designer-authored BasePart tagged `JunctionShopAreaAnchor` places the storefront origin exactly at that transform.
2. Otherwise, the service offsets from `JunctionLobbySpawn`, then the first SpawnLocation, then a Model named `Junction`.
3. If no lobby anchor exists, it uses world origin as a temporary greybox fallback and emits a warning.

The generated environment is deliberately separate from store catalog, products, pricing, entitlement, purchase and inventory logic; those remain with the store workstream. This is a functional greybox/source integration, not final environment art. The current project source has no authored Junction environment/greybox, so final placement must be reviewed against the real Operations Rotunda and adjusted with `JunctionShopAreaAnchor`. No Roblox Studio execution, crowd-flow review, mobile/gamepad test or runtime verification has been performed. The persistent Shop UI remains the non-blocking access path at full lobby occupancy.


Stacked lobby-area integration PR: https://github.com/enginejank-arch/Afterlife/pull/7 (draft; mergeable; runtime verification outstanding).


## Lobby navigation source increment — 27 December 2026

The lobby composition prototype now renders a first-class `SHOP` header action and accepts the host callback as `actions.onShop`. It delegates to the existing ShopController panel rather than creating a second shop UI or catalog/purchase path. The existing StarterPlayerScripts ShopController continues to expose its own persistent entry, and the physical Outfitter & Exchange counter continues to open the same panel.

**Integration boundary:** the lobby ScreenRouter and LobbyScreen remain under `prototypes/`, excluded from active Rojo mappings. No production composition root currently supplies `actions.onShop`. The prototype affordance is implemented, but its callback is not yet end-to-end integrated or Studio-verified. The Shop Experience acceptance criterion for persistent lobby navigation remains open until runtime composition and device verification are complete. Store catalog, items, prices, purchase, entitlement and inventory ownership were not changed.


## Codex handoff reconciliation — 27 December 2026

The implementation handoff is now recorded in [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Codex Handoff Specification]]. It preserves this document's player-facing experience requirements while explicitly distinguishing the permanent structural shop service from the still-open owner decision on whether paid commerce ships in V1. The Afterlife source branch `feature/ruined-season-junction-shop-area-sync` contains the shop foundation and physical greybox integration. Source presence does not establish Studio/runtime completion; final placement, 24-player circulation, device accessibility, preview/try-on, and end-to-end transaction verification remain proof gates. No products, prices, platform IDs, grants, or final assets are approved by this addendum.


## Local preview and navigation implementation update — 27 December 2026

The active shop controller now exposes a client-local `OpenShopRequest` BindableEvent so lobby composition can open the existing panel without duplicating it. The prototype LobbyScreen can use this bridge, but remains outside the active Rojo mapping and no production lobby composition root exists yet.

The detail panel now supports local 3D preview Models and Survivor-compatible Accessory try-on stored in `ReplicatedStorage.ShopPreviewAssets`, keyed by stable CosmeticId. Models are cloned into a local ViewportFrame. Accessories may be attached to a sanitized clone of the player's current avatar only when the catalog marks Survivor compatibility and a matching Attachment exists. The live character and all server/profile state remain unchanged. Approved catalog images and an unavailable placeholder remain the fallbacks. No preview Models or Accessories are currently approved. Full outfit replacement, Threat rig try-on, and emote animation preview remain unsupported.


### Accessory try-on implementation correction — 27 December 2026

The source now supports preview-only attachment of an approved Accessory to a local clone of the player's avatar. It requires `Compatibility.Survivor = true`, a valid Accessory Handle Attachment, and a matching Attachment on the cloned avatar. It does not equip the item or modify the live character/profile. See [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Preview Asset Authoring Guide]] for the asset contract. No approved preview assets exist yet, so this capability is implemented but not content-validated.


## Audio event contract cross-reference

See [[Production/Ruined Season Audio Production/Audio Gameplay Event Contracts and Authority Matrix]] for authoritative sound-trigger semantics. Audio is presentation only and consumes safe, server-authoritative, revisioned outcomes. Never treat a client intent, UI click, local countdown, prompt completion or animation marker as proof of gameplay success. Success cues follow committed domain state; stale revisions and duplicate EventIds/OperationIds are ignored. Critical audio retains visual/text equivalents.


## Salvage and Robux dual-route shop experience — OD-072/OD-073

Every active, fully verified cosmetic listing has two distinct actions: **Buy with Salvage** and **Buy with Robux**. Both acquire one repeatable copy of the same CosmeticId.

- The Robux action opens the Roblox Developer Product prompt and is confirmed only by ProcessReceipt.
- The Salvage action submits a server purchase intent. Server-side EconomyService resolves the catalog price and atomically debits Salvage while adding one copy.
- Display current Salvage balance, exact Salvage cost and current player-specific Robux platform price separately.
- The Salvage price is the approved default Robux reference price ×100; it is not calculated from a player's regional/optimized Robux price.
- Show available copy quantity and per-copy equipped/reserved/trade/consumed state, not a Boolean Owned flag.
- Completed purchases are rendered only after the corresponding server transaction commits. Button taps or prompt completion do not imply receipt success.
- Prestige rewards remain in the profile's bound unlock area and are not listed in the tradeable/death-loss copy catalog.

The canonical economy, quest and progression design is [[Architecture/Ruined Season Salvage Economy, Progression and Prestige Architecture]]; the complete new screen contract is [[Design/Client/Ruined Season Progression HUD, Quest Board and Dual-Route Shop UI]].

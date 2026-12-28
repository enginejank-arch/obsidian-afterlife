# RUINED SEASON — 114-SKU Item Implementation Bible and Codex Manifest

**Document ID:** RS-SHOP-ITEM-BIBLE-001  
**Branch:** `production/ruined-season-shop-catalog-expansion`  
**Status:** Complete written SKU-level implementation manifest; art production, Creator Hub verification, production acceptance and sale approval remain open.  
**Source of truth:** owner-supplied 114-ID inventory reconciled in [[Roblox SKU Placeholder Reconciliation and Proposed Prices]].  
**Purpose:** Codex must use this document together with each family design brief and prompt pack. It is the item-by-item contract for catalog identity, presentation, copy behavior, shop data and acceptance.

## 1. Critical authority and status rules

1. There are 114 supplied unique Developer Product IDs in the current owner-intended inventory. Preserve each ID exactly. Verify each in the correct Creator Hub experience before wiring. Unknown, Pass, wrong-experience, unavailable or mismatched IDs are hard stops for that row.
2. All supplied source prices were 1 Robux. The proposed defaults below are recommendations only. Client UI must request the player's current platform price; do not hard-code proposed values into purchase UI.
3. The original 105 concepts are owner-selected KEEP for curation/design only: 30 Survivor outfits, 25 Threat cosmetics, 25 emotes and 25 banners. KEEP is not final visual approval, asset acceptance, production acceptance or sale approval.
4. Nine extension concepts are provisional creative proposals and are NOT owner-selected: RS-SURV-031–032, RS-THRT-026–030 and RS-EMOTE-026–027. Keep them disabled and out of the active catalog until owner approval.
5. Source docs contain historical status text that conflicts with later owner decision tables. The selection worksheets are the authority for selection: all 30 Survivor concepts, all 25 Threat concepts, all 25 emotes and all 25 banners are KEEP. Revision/modeling documents are design guidance, not a status override.
6. Keys 10 and 104 were not supplied. Do not invent or shift IDs. Key 69 was literally supplied as `##`; preserve source key anomaly while retaining Product ID 3754108510 and the existing crosswalk mapping. Key 1 source name was literally `name`; preserve it as an alias only.
7. ProductId, ProductKey, CosmeticId, asset IDs, display names, grant definition and price are separate fields. Never use one as a substitute for another.
8. `CommerceEnabled=false` and active catalog maps remain empty until every gate in §8 passes and owner explicitly authorizes activation.

## 2. Shared runtime data contract

Each SKU must resolve to a versioned catalog record:

- `CosmeticId`: stable candidate ID, unique and immutable.
- `ProductKey`: stable internal key, independent of Roblox ProductId.
- `DeveloperProductId`: verified numeric ID from this manifest.
- `GrantDefinitionVersion`: immutable grant payload version.
- `Category`: SurvivorOutfit | ThreatPresentationCharacter | ThreatPresentationEnvironment | LobbyEmote | ProfileBanner.
- `DisplayName`, `Description`, `ThreatIdentity` where applicable, `PreviewAssetId`, `IconAssetId`, `ThumbnailAssetId`.
- `DefaultPriceRecommendation`: owner-review metadata only; never used as current price.
- `DeathLossPolicy`: MatchReservedCopyConsumedOnAuthoritativeDeath | Persistent.
- `TransferPolicy`: GiftAndTradeIfPolicyEligible.
- `AssetStatus`, `OwnerSelectionStatus`, `ProductionAcceptanceStatus`, `SaleApprovalStatus`.
- `CatalogEnabled`: false until row-level gates are met.

Use schema-validated typed Luau definitions. Fail startup validation for duplicate ProductIds, duplicate CosmeticIds, missing grant mappings, unsupported category, malformed asset IDs or any enabled SKU with incomplete approval. Do not silently skip an enabled row.

## 3. Universal purchase and copy rules

- Every successful, unique Developer Product receipt PurchaseId grants exactly one additional copy. The central receipt owner may use legacy ProcessReceipt or the newer BindReceiptHandler DeveloperProduct route after verifying engine support; do not create duplicate grant owners. A genuinely new PurchaseId for the same DeveloperProductId grants another copy even if the player already has copies.
- A replayed PurchaseId grants nothing extra and returns the previously committed receipt outcome.
- Never grant from client purchase-finished events. The server's single central receipt-processing architecture is authoritative; the current source baseline uses ProcessReceipt, while BindReceiptHandler is a documented alternative with a distinct return enum and filtered/catch-all precedence.
- No AlreadyOwned block, Boolean ownership set, arbitrary purchase cap or copy deletion on re-purchase.
- Aggregate identical Available copies for UI display, but keep individually addressable CopyIds for equipped, match-reserved, escrowed and consumed units.
- Available copies may be gifted/traded only after both players pass all policy, friendship, same-server and regional-price gates.
- A transferred item moves; it is never duplicated. TransferId ledger and idempotent recovery are mandatory.
- Survivor outfits and Threat presentations: only the exact match-reserved copy is consumed on authoritative death. Survival/escape returns it. Disconnect/unknown outcome is pending recovery, not death. Stored duplicates remain.
- Emotes and banners persist through death and are not consumed by match results.
- Never allow a reserved/equipped/escrowed/consumed/recovery-pending copy to be offered, gifted, traded or equipped elsewhere.
- Free baseline outfit and baseline Threat presentation remain available. No purchase may confer power or counterplay advantage.

## 4. Per-SKU implementation cards

The detailed visual direction for each retained concept lives in the referenced canonical family documents. Codex MUST read those source docs, not invent an alternate design. The cards below bind each visual brief to its exact SKU identity, proposed price, grant class, UI disclosure and runtime behavior.

### RS-BANNER-021 — Field Notes
- **Source key:** 0 (original source price 1 R$)
- **Product ID:** `3754100026` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-021`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-022 — Search Grid (source name: `name`)
- **Source key:** 1 (original source price 1 R$)
- **Product ID:** `3754099003` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-022`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-023 — Night Watch
- **Source key:** 2 (original source price 1 R$)
- **Product ID:** `3754099206` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-023`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-024 — The Long Walk
- **Source key:** 3 (original source price 1 R$)
- **Product ID:** `3754099298` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-024`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-025 — No Safe Season
- **Source key:** 4 (original source price 1 R$)
- **Product ID:** `3754099390` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-025`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-031 (proposed) — Signal-Bearer Jacket
- **Source key:** 5 (original source price 1 R$)
- **Product ID:** `3754099463` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** PROPOSED CONCEPT — not owner-selected, not production-approved, not sale-approved. Use the separate Extension Concept Design Addendum for visual and asset scope.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-031`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-032 (proposed) — Firebreak Crew Layer
- **Source key:** 6 (original source price 1 R$)
- **Product ID:** `3754099543` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** PROPOSED CONCEPT — not owner-selected, not production-approved, not sale-approved. Use the separate Extension Concept Design Addendum for visual and asset scope.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-032`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-026 (proposed) — Mosswater Reliquary
- **Source key:** 7 (original source price 1 R$)
- **Product ID:** `3754099603` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 89 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Warden
- **Design status:** PROPOSED CONCEPT — not owner-selected, not production-approved, not sale-approved. Use the separate Extension Concept Design Addendum for visual and asset scope.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-026`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-027 (proposed) — The Closed Pavilion
- **Source key:** 8 (original source price 1 R$)
- **Product ID:** `3754099868` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 99 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Bellman
- **Design status:** PROPOSED CONCEPT — not owner-selected, not production-approved, not sale-approved. Use the separate Extension Concept Design Addendum for visual and asset scope.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-027`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-028 (proposed) — Quenchline Iron
- **Source key:** 9 (original source price 1 R$)
- **Product ID:** `3754099927` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 89 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Breaker
- **Design status:** PROPOSED CONCEPT — not owner-selected, not production-approved, not sale-approved. Use the separate Extension Concept Design Addendum for visual and asset scope.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-028`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-029 (proposed) — Floodplain Static
- **Source key:** 11 (original source price 1 R$)
- **Product ID:** `3754100111` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Tempest
- **Design status:** PROPOSED CONCEPT — not owner-selected, not production-approved, not sale-approved. Use the separate Extension Concept Design Addendum for visual and asset scope.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Environmental presentation package for the named Threat controller. Not a character skin. Reserve one copy for the match; consume only on an authoritative elimination/death result for that controller. On survival/escape return it. Never invent a death trigger from weather/hazard state.
- **Stable runtime identity:** `RS-THRT-029`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-030 (proposed) — Blackwind Afterglow
- **Source key:** 12 (original source price 1 R$)
- **Product ID:** `3754100172` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Wildfire
- **Design status:** PROPOSED CONCEPT — not owner-selected, not production-approved, not sale-approved. Use the separate Extension Concept Design Addendum for visual and asset scope.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Environmental presentation package for the named Threat controller. Not a character skin. Reserve one copy for the match; consume only on an authoritative elimination/death result for that controller. On survival/escape return it. Never invent a death trigger from weather/hazard state.
- **Stable runtime identity:** `RS-THRT-030`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-026 (proposed) — Hold the Line
- **Source key:** 13 (original source price 1 R$)
- **Product ID:** `3754100240` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 69 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** PROPOSED CONCEPT — not owner-selected, not production-approved, not sale-approved. Use the separate Extension Concept Design Addendum for visual and asset scope.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-026`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-027 (proposed) — Radio Check
- **Source key:** 14 (original source price 1 R$)
- **Product ID:** `3754101140` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** PROPOSED CONCEPT — not owner-selected, not production-approved, not sale-approved. Use the separate Extension Concept Design Addendum for visual and asset scope.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-027`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-001 — Reclaimed Field Uniform
- **Source key:** 15 (original source price 1 R$)
- **Product ID:** `3754101207` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-001`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-002 — Evacuation Crew Jacket
- **Source key:** 16 (original source price 1 R$)
- **Product ID:** `3754101282` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-002`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-003 — Weatherproof Salvage Kit
- **Source key:** 17 (original source price 1 R$)
- **Product ID:** `3754101354` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-003`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-004 — Junction Night Shift
- **Source key:** 18 (original source price 1 R$)
- **Product ID:** `3754101419` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-004`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-005 — Surveyor's Layer
- **Source key:** 19 (original source price 1 R$)
- **Product ID:** `3754101479` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-005`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-006 — Foundry Shift Gear
- **Source key:** 20 (original source price 1 R$)
- **Product ID:** `3754101539` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-006`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-007 — Fairground Groundskeeper
- **Source key:** 21 (original source price 1 R$)
- **Product ID:** `3754101619` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-007`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-008 — Forest Ranger Remnant
- **Source key:** 22 (original source price 1 R$)
- **Product ID:** `3754101714` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-008`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-009 — Valley Relay Technician
- **Source key:** 23 (original source price 1 R$)
- **Product ID:** `3754101882` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-009`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-010 — Ridge Firewatch Coat
- **Source key:** 24 (original source price 1 R$)
- **Product ID:** `3754101942` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-010`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-011 — Floodline Wader Set
- **Source key:** 25 (original source price 1 R$)
- **Product ID:** `3754102007` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-011`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-012 — Salvage Depot Coveralls
- **Source key:** 26 (original source price 1 R$)
- **Product ID:** `3754102105` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-012`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-013 — Dispatch Officer's Coat
- **Source key:** 27 (original source price 1 R$)
- **Product ID:** `3754102174` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-013`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-014 — Cold Front Insulation
- **Source key:** 28 (original source price 1 R$)
- **Product ID:** `3754102352` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-014`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-015 — Last Watch Outfit
- **Source key:** 29 (original source price 1 R$)
- **Product ID:** `3754102414` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-015`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-016 — Rainline Courier
- **Source key:** 30 (original source price 1 R$)
- **Product ID:** `3754102483` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-016`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-017 — County Search Team
- **Source key:** 31 (original source price 1 R$)
- **Product ID:** `3754102533` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-017`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-018 — Abandoned Camp Outfit
- **Source key:** 32 (original source price 1 R$)
- **Product ID:** `3754102617` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-018`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-019 — Night-Route Hoodie
- **Source key:** 33 (original source price 1 R$)
- **Product ID:** `3754102662` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-019`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-020 — Utility Lineworker
- **Source key:** 34 (original source price 1 R$)
- **Product ID:** `3754104769` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-020`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-021 — Emergency Shelter Volunteer
- **Source key:** 35 (original source price 1 R$)
- **Product ID:** `3754108230` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-021`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-022 — Quarry Hauler
- **Source key:** 36 (original source price 1 R$)
- **Product ID:** `3754108233` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-022`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-023 — Backcountry Medic
- **Source key:** 37 (original source price 1 R$)
- **Product ID:** `3754108237` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-023`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-024 — Signal Hill Operator
- **Source key:** 38 (original source price 1 R$)
- **Product ID:** `3754108251` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-024`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-025 — Boardwalk Custodian
- **Source key:** 39 (original source price 1 R$)
- **Product ID:** `3754108262` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-025`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-026 — Ashfall Drifter
- **Source key:** 40 (original source price 1 R$)
- **Product ID:** `3754108267` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-026`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-027 — River Survey Crew
- **Source key:** 41 (original source price 1 R$)
- **Product ID:** `3754108273` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-027`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-028 — Timber Crew Flannel
- **Source key:** 42 (original source price 1 R$)
- **Product ID:** `3754108278` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-028`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-029 — Winter Road Warden
- **Source key:** 43 (original source price 1 R$)
- **Product ID:** `3754108284` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-029`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-SURV-030 — Junction Archive Clerk
- **Source key:** 44 (original source price 1 R$)
- **Product ID:** `3754108296` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Survivor Outfit
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Survivor Outfit Revision Design Brief - 30 Concepts.md; Survivor Outfit 3D Modeling Production Pack - 30 Concepts.md; Codex Design and Asset-Build Prompts - 30 Survivor Outfits.md
- **Copy/grant behavior:** One copy is cosmetic loadout stock. Available copies stack by CosmeticId; one selected copy is reserved for a MatchId, returned on survival/escape, consumed only on authoritative Survivor death. Stored duplicates remain.
- **Stable runtime identity:** `RS-SURV-030`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-001 — Rainworn Pursuer
- **Source key:** 45 (original source price 1 R$)
- **Product ID:** `3754108310` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 89 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Warden
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-001`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-002 — Bark and Iron
- **Source key:** 46 (original source price 1 R$)
- **Product ID:** `3754108315` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Warden
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-002`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-003 — Research Perimeter Remnant
- **Source key:** 47 (original source price 1 R$)
- **Product ID:** `3754108321` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 89 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Warden
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-003`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-004 — Winter Trace
- **Source key:** 48 (original source price 1 R$)
- **Product ID:** `3754108327` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Warden
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-004`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-005 — Hollow Watcher
- **Source key:** 49 (original source price 1 R$)
- **Product ID:** `3754108333` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 99 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Warden
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-005`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-006 — Tarnished Midway Host
- **Source key:** 50 (original source price 1 R$)
- **Product ID:** `3754108340` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 89 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Bellman
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-006`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-007 — Glasshouse Formal
- **Source key:** 51 (original source price 1 R$)
- **Product ID:** `3754108355` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 89 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Bellman
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-007`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-008 — Last Performance
- **Source key:** 52 (original source price 1 R$)
- **Product ID:** `3754108367` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 99 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Bellman
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-008`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-009 — Brass Tollkeeper
- **Source key:** 53 (original source price 1 R$)
- **Product ID:** `3754108372` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 99 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Bellman
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-009`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-010 — Weathered Ticketmaster
- **Source key:** 54 (original source price 1 R$)
- **Product ID:** `3754108385` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Bellman
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-010`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-011 — Ash-Caked Foundryman
- **Source key:** 55 (original source price 1 R$)
- **Product ID:** `3754108392` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 89 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Breaker
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-011`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-012 — Oxide Platework
- **Source key:** 56 (original source price 1 R$)
- **Product ID:** `3754108403` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 89 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Breaker
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-012`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-013 — Furnace Shift Relic
- **Source key:** 57 (original source price 1 R$)
- **Product ID:** `3754108416` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 99 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Breaker
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-013`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-014 — Concrete and Rebar
- **Source key:** 58 (original source price 1 R$)
- **Product ID:** `3754108430` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Breaker
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-014`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-015 — Tempered Iron
- **Source key:** 59 (original source price 1 R$)
- **Product ID:** `3754108443` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 99 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Breaker
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Character presentation copy for the named Threat. Reserve one selected copy for a MatchId; consume only on authoritative Threat-player death/elimination. On survival/escape return it; stored duplicates remain.
- **Stable runtime identity:** `RS-THRT-015`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-016 — Slatewater Front
- **Source key:** 60 (original source price 1 R$)
- **Product ID:** `3754108451` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 69 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Tempest
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Environmental presentation package for the named Threat controller. Not a character skin. Reserve one copy for the match; consume only on an authoritative elimination/death result for that controller. On survival/escape return it. Never invent a death trigger from weather/hazard state.
- **Stable runtime identity:** `RS-THRT-016`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-017 — Grid-Failure Night
- **Source key:** 61 (original source price 1 R$)
- **Product ID:** `3754108462` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Tempest
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Environmental presentation package for the named Threat controller. Not a character skin. Reserve one copy for the match; consume only on an authoritative elimination/death result for that controller. On survival/escape return it. Never invent a death trigger from weather/hazard state.
- **Stable runtime identity:** `RS-THRT-017`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-018 — Valley Cloud Shelf
- **Source key:** 62 (original source price 1 R$)
- **Product ID:** `3754108468` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 69 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Tempest
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Environmental presentation package for the named Threat controller. Not a character skin. Reserve one copy for the match; consume only on an authoritative elimination/death result for that controller. On survival/escape return it. Never invent a death trigger from weather/hazard state.
- **Stable runtime identity:** `RS-THRT-018`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-019 — Silt and Surge
- **Source key:** 63 (original source price 1 R$)
- **Product ID:** `3754108475` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Tempest
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Environmental presentation package for the named Threat controller. Not a character skin. Reserve one copy for the match; consume only on an authoritative elimination/death result for that controller. On survival/escape return it. Never invent a death trigger from weather/hazard state.
- **Stable runtime identity:** `RS-THRT-019`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-020 — Cold Rain Warning
- **Source key:** 64 (original source price 1 R$)
- **Product ID:** `3754108485` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Tempest
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Environmental presentation package for the named Threat controller. Not a character skin. Reserve one copy for the match; consume only on an authoritative elimination/death result for that controller. On survival/escape return it. Never invent a death trigger from weather/hazard state.
- **Stable runtime identity:** `RS-THRT-020`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-021 — Cinderwind Front
- **Source key:** 65 (original source price 1 R$)
- **Product ID:** `3754108490` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Wildfire
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Environmental presentation package for the named Threat controller. Not a character skin. Reserve one copy for the match; consume only on an authoritative elimination/death result for that controller. On survival/escape return it. Never invent a death trigger from weather/hazard state.
- **Stable runtime identity:** `RS-THRT-021`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-022 — Charline Aftermath
- **Source key:** 66 (original source price 1 R$)
- **Product ID:** `3754108493` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 69 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Wildfire
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Environmental presentation package for the named Threat controller. Not a character skin. Reserve one copy for the match; consume only on an authoritative elimination/death result for that controller. On survival/escape return it. Never invent a death trigger from weather/hazard state.
- **Stable runtime identity:** `RS-THRT-022`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-023 — Emberfall Evening
- **Source key:** 67 (original source price 1 R$)
- **Product ID:** `3754108499` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Wildfire
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Environmental presentation package for the named Threat controller. Not a character skin. Reserve one copy for the match; consume only on an authoritative elimination/death result for that controller. On survival/escape return it. Never invent a death trigger from weather/hazard state.
- **Stable runtime identity:** `RS-THRT-023`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-024 — Smoke Shelf
- **Source key:** 68 (original source price 1 R$)
- **Product ID:** `3754108505` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 89 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Wildfire
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Environmental presentation package for the named Threat controller. Not a character skin. Reserve one copy for the match; consume only on an authoritative elimination/death result for that controller. On survival/escape return it. Never invent a death trigger from weather/hazard state.
- **Stable runtime identity:** `RS-THRT-024`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-THRT-025 — Dry Ridge Season
- **Source key:** 69 (original source price 1 R$)
- **Product ID:** `3754108510` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 69 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Threat Cosmetic — Wildfire
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Threat Cosmetic Revision Design Brief - 25 Concepts.md; Codex Design and Asset-Build Prompts - 25 Threat Cosmetics.md
- **Copy/grant behavior:** Environmental presentation package for the named Threat controller. Not a character skin. Reserve one copy for the match; consume only on an authoritative elimination/death result for that controller. On survival/escape return it. Never invent a death trigger from weather/hazard state.
- **Stable runtime identity:** `RS-THRT-025`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-001 — Quiet Acknowledgement
- **Source key:** 70 (original source price 1 R$)
- **Product ID:** `3754108516` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-001`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-002 — Two-Finger Salute
- **Source key:** 71 (original source price 1 R$)
- **Product ID:** `3754108521` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-002`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-003 — The Long Exhale
- **Source key:** 72 (original source price 1 R$)
- **Product ID:** `3754108534` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-003`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-004 — Check the Map
- **Source key:** 73 (original source price 1 R$)
- **Product ID:** `3754108542` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-004`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-005 — Stay Close
- **Source key:** 74 (original source price 1 R$)
- **Product ID:** `3754108562` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-005`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-006 — Noted
- **Source key:** 75 (original source price 1 R$)
- **Product ID:** `3754108576` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-006`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-007 — Nervous Glance
- **Source key:** 76 (original source price 1 R$)
- **Product ID:** `3754108593` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-007`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-008 — Hands Up
- **Source key:** 77 (original source price 1 R$)
- **Product ID:** `3754108619` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-008`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-009 — Cold Hands
- **Source key:** 78 (original source price 1 R$)
- **Product ID:** `3754108632` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 69 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-009`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-010 — Shoulder Roll
- **Source key:** 79 (original source price 1 R$)
- **Product ID:** `3754108643` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-010`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-011 — Sit and Rest
- **Source key:** 80 (original source price 1 R$)
- **Product ID:** `3754108657` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 89 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-011`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-012 — Knees Up
- **Source key:** 81 (original source price 1 R$)
- **Product ID:** `3754108693` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 89 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-012`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-013 — Crossed Arms
- **Source key:** 82 (original source price 1 R$)
- **Product ID:** `3754108713` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-013`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-014 — Pocket Check
- **Source key:** 83 (original source price 1 R$)
- **Product ID:** `3754108732` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 69 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-014`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-015 — Dust Off
- **Source key:** 84 (original source price 1 R$)
- **Product ID:** `3754108751` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-015`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-016 — Small Wave
- **Source key:** 85 (original source price 1 R$)
- **Product ID:** `3754108767` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-016`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-017 — Back Again
- **Source key:** 86 (original source price 1 R$)
- **Product ID:** `3754108778` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-017`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-018 — Thank You
- **Source key:** 87 (original source price 1 R$)
- **Product ID:** `3754108792` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-018`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-019 — After You
- **Source key:** 88 (original source price 1 R$)
- **Product ID:** `3754108806` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-019`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-020 — Fairground Bow
- **Source key:** 89 (original source price 1 R$)
- **Product ID:** `3754108821` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-020`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-021 — Foundry Wipe
- **Source key:** 90 (original source price 1 R$)
- **Product ID:** `3754108835` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 69 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-021`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-022 — Rain Shake
- **Source key:** 91 (original source price 1 R$)
- **Product ID:** `3754108849` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 69 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-022`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-023 — Listening
- **Source key:** 92 (original source price 1 R$)
- **Product ID:** `3754108865` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-023`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-024 — Resolve
- **Source key:** 93 (original source price 1 R$)
- **Product ID:** `3754108875` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 59 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-024`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-EMOTE-025 — Lights Out
- **Source key:** 94 (original source price 1 R$)
- **Product ID:** `3754108898` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 79 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Lobby Emote
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Emote Revision and Animation Design Brief - 25 Concepts.md; Codex Production Prompts - 25 Emotes.md
- **Copy/grant behavior:** Persistent lobby/social animation entitlement represented as repeatable copies. Never consumed by death. A copy may be gifted/traded only while Available; emote playback is lobby-only and cancellable.
- **Stable runtime identity:** `RS-EMOTE-025`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-001 — Junction After Hours
- **Source key:** 95 (original source price 1 R$)
- **Product ID:** `3754108918` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-001`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-002 — The Hollow Canopy
- **Source key:** 96 (original source price 1 R$)
- **Product ID:** `3754108942` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-002`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-003 — Rookery in Ruins
- **Source key:** 97 (original source price 1 R$)
- **Product ID:** `3754108970` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-003`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-004 — Ashglass Shift
- **Source key:** 98 (original source price 1 R$)
- **Product ID:** `3754108989` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-004`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-005 — Valley Pressure
- **Source key:** 99 (original source price 1 R$)
- **Product ID:** `3754109007` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-005`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-006 — Cinderline Horizon
- **Source key:** 100 (original source price 1 R$)
- **Product ID:** `3754109019` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-006`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-007 — Last Known Route
- **Source key:** 101 (original source price 1 R$)
- **Product ID:** `3754109039` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-007`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-008 — County Signal
- **Source key:** 102 (original source price 1 R$)
- **Product ID:** `3754109051` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-008`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-009 — Shelter Lights
- **Source key:** 103 (original source price 1 R$)
- **Product ID:** `3754109063` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-009`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-010 — The Empty Platform
- **Source key:** 105 (original source price 1 R$)
- **Product ID:** `3754109079` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-010`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-011 — Rain on Glass
- **Source key:** 106 (original source price 1 R$)
- **Product ID:** `3754109114` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 29 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-011`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-012 — Forest Perimeter
- **Source key:** 107 (original source price 1 R$)
- **Product ID:** `3754109122` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-012`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-013 — Midway Ticket Wall
- **Source key:** 108 (original source price 1 R$)
- **Product ID:** `3754109137` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-013`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-014 — Brass and Velvet
- **Source key:** 109 (original source price 1 R$)
- **Product ID:** `3754109152` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-014`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-015 — Foundry Blueprints
- **Source key:** 110 (original source price 1 R$)
- **Product ID:** `3754109164` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-015`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-016 — Oxide Layers
- **Source key:** 111 (original source price 1 R$)
- **Product ID:** `3754109175` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-016`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-017 — Floodline Marker
- **Source key:** 112 (original source price 1 R$)
- **Product ID:** `3754109192` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 39 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-017`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-018 — Cloud Shelf
- **Source key:** 113 (original source price 1 R$)
- **Product ID:** `3754109202` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-018`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-019 — Dry Ridge Grass
- **Source key:** 114 (original source price 1 R$)
- **Product ID:** `3754109100` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 29 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-019`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.

### RS-BANNER-020 — Firebreak
- **Source key:** 115 (original source price 1 R$)
- **Product ID:** `3754108377` (preserve exactly; Creator Hub verification required)
- **Proposed default price:** 49 Robux (display only through platform-derived price APIs; not a hard-coded client price)
- **Family:** Profile Banner
- **Design status:** Owner-selected KEEP for curation/design only; not final asset acceptance or sale approval. Use the canonical family design brief and Codex prompt pack for exact visual/animation direction.
- **Design source:** Profile Banner Visual Design and Asset Production Brief - 25 Concepts.md; Codex Production Prompts - 25 Profile Banners.md
- **Copy/grant behavior:** Persistent static profile-art copy. Never consumed by death. A copy may be gifted/traded only while Available; equip changes profile presentation only.
- **Stable runtime identity:** `RS-BANNER-020`; ProductId maps to exactly one versioned grant definition and CosmeticId. Never use display name as primary key.
- **Shop card fields:** canonical display name, category, approved preview asset, one-copy purchase explanation, current platform-derived price, available-copy count/owned state, death-loss or persistence disclosure, gift/trade eligibility and disabled/reason state.
- **Asset gate:** source asset, runtime export, thumbnail/icon, preview camera or crop, manifest, provenance, measured performance, supported-device QA and owner visual acceptance must exist before sale listing is enabled.
- **Negative scope:** cosmetic only; no stats, hitbox/collision, visibility, stealth, detection, sound, movement, interaction, objective, cooldown, damage, route, hazard or counterplay changes.


## 5. Family-specific asset implementation contracts

### 5.1 Survivor outfits — RS-SURV-001–030
Read the survivor revision design brief, 3D modeling production pack and 30 Codex asset prompts. Build against actual production Survivor rig(s), never assumed R6/R15. Use stable modular clothing/mesh/texture pipeline, shallow details, animation-safe hems/collars/sleeves and optional accessory compatibility. Produce source model, textures, exports, front/back/side/three-quarter previews, rig animation deformation evidence, five-map lighting checks, mobile/low-graphics checks, cosmetic-only proof, provenance manifest and reproducible export. Do not invent rig scale, texture budgets or asset IDs.

### 5.2 Threat cosmetics — RS-THRT-001–025
Read Threat revision brief and 25 Codex prompts. Warden, Bellman and Breaker are character presentation variants; Tempest and Wildfire are environmental presentation packages. Character variants must preserve base silhouette, body anatomy, props and all gameplay tells. Environmental variants must be material/presentation layers over authoritative hazard state and geometry; state timing, hazard bounds, wind/current vectors, water depth, warning windows, safe routes and objective readability remain identical. Produce base-vs-variant evidence across every forecast/warning/active/recovery phase.

### 5.3 Lobby emotes — RS-EMOTE-001–025
Read emote design brief and Codex prompts. Use canonical rig and existing animation controller. Root locked; no root movement/rotation, camera movement, spawned props, audio, particles, lights, UI or gameplay events. Each has explicit start/action/settle/exit, interruption and cancellation. Lobby-only. Verify replication, late join, respawn, accessory clipping, mobile and reduced-motion behavior. Do not invent AnimationIds.

### 5.4 Profile banners — RS-BANNER-001–025
Read banner visual brief and Codex prompts. Static 2D art only; no 3D avatar model, animation, live weather, parallax, audio or gameplay-state binding. Inspect actual profile UI geometry and breakpoints before final export. Produce editable layered source, runtime exports, responsive crops, safe-area/overlay composites, mobile compression preview, light/dark contrast and grayscale proof. Do not invent dimensions or asset IDs.

## 6. Nine proposed extension concepts — not selected

The nine provisional extension concepts have separate detailed production briefs in [[Shop Extension Concepts — Nine Proposed Items]]. Do not activate them, show them as available for purchase, or include them in launch assortment until owner selection, design approval, assets and sale approval are separately recorded.

## 7. Required shop UX for every SKU

Every detail page/card must show:
- exact canonical item name and category;
- truthful family preview and approved thumbnail;
- current player-specific Roblox price returned by platform API;
- one purchase grants one copy; repeat purchases grant additional copies;
- current available copy count and equip/reserved/escrow state;
- Survivor/Threat death-loss disclosure: the equipped/match-reserved copy alone is lost on authoritative death; stored duplicates are not;
- Emote/banner persistence disclosure;
- Gift and Trade actions only when eligible, with clear disabled reason otherwise;
- purchase pending, receipt processing, granted, retry/recovery, insufficient platform availability and policy denial states;
- accessible focus order, gamepad/touch/keyboard support, safe-area layout, scalable text and reduced-motion support;
- no fake scarcity, pressure timer, fake discount, loot box or gameplay power.

Shop categories: Survivor Outfits, Threat Cosmetics, Emotes, Profile Banners. Filters/search/sort must not expose disabled, unapproved or missing-asset SKUs. Preview never equips or consumes a copy. Purchase prompt is only opened by explicit user action. Do not automatically purchase after a preview.

## 8. SKU release gates

A SKU can become enabled only after all are true:
1. Creator Hub confirms exact ID is a Developer Product in the correct experience and sale configuration is valid.
2. Listing identity/category/product mapping is reconciled and signed off; keys 10/104 remain absent, key 69 anomaly and key 1 alias resolved with owner/source evidence.
3. Stable CosmeticId/ProductKey and versioned grant definition pass catalog validator.
4. Source assets and runtime asset IDs exist, are owned/licensed correctly and load in Studio.
5. Preview, icon, thumbnail and all family-specific QA evidence exist.
6. Rig, animation, environment-state parity, mobile, low-graphics and accessibility QA pass as relevant.
7. Receipt grant, repeat purchase, replay idempotency, inventory copy count, equip, reservation, death consumption, survival return and recovery tests pass.
8. Gift/trade policy, friendship, regional price-level, escrow, crash recovery and abuse tests pass.
9. Owner approves final visual, price recommendation, product mapping, production acceptance and sale enablement.
10. Independent verifier reviews evidence and signs the release record.

Until then: disabled SKU row, no prompt purchase, no active grant mapping and no live catalog registration.

## 9. Codex execution protocol

1. Read the current Afterlife game repo and latest shop branch/PR. Read this bible, the SKU crosswalk, all four family briefs, the survivor modeling pack, all four Codex prompt packs, the shop UI system, monetization architecture, copy/death-loss policy and trade state machine.
2. Produce a machine-readable reconciliation report comparing every candidate, ProductId, price recommendation, owner decision, source design and asset status. Report all contradictions before editing.
3. Inspect actual Roblox Studio MCP connection, place, DataModel, current server/client scripts, remotes, UI, animation controllers, character rigs, asset pipeline and runtime config. Do not assume docs reflect source.
4. Implement shared typed catalog/inventory contracts before UI wiring. Keep one source of truth for IDs and grant versions.
5. Build and validate a representative item from each family before batching the rest: one Survivor outfit, one character Threat cosmetic, one environmental Threat presentation, one emote, one banner.
6. Batch only after each representative proves pipeline compatibility. Every item gets an independent manifest and QA result.
7. UI must consume typed catalog/inventory state; clients submit intent only. Server owns price-independent grant, inventory, equip, death, gift and trade authority.
8. Test every SKU's identity/grant mapping and at least one full path for each family, then exhaustive static validator for all 114 rows.
9. Run multi-client tests, purchase receipt replay/fault injection, transfer crash recovery, match death/survival, five-map lighting, mobile/gamepad, accessibility and performance tests.
10. Do not report complete from file creation or code generation alone. Require Studio evidence, logs, test results, independent review and owner gates.

## 10. Known reconciliation blockers

- Placeholder key 10 and 104 missing; no inferred IDs.
- Placeholder key 69 supplied as `##`; ProductId preserved but owner/source convention must be verified.
- Key 1 supplied source name `name`; display-name proposal is Search Grid but Creator Hub listing and original owner label require verification.
- Nine extension concepts are not owner-selected.
- Creator Hub product types, experience ownership, exact live listing names, sale states and current prices not yet verified.
- No final asset IDs, source assets or owner production acceptance have been recorded here.

## 11. Definition of done

The shop item bible is ready for Codex only when the docs above are read and reconciled; implementation is complete only when all enabled SKU rows validate, assets are real and approved, receipts/copies/transfers/death-loss are tested, UI passes visual/device QA, and commerce is separately authorized. Written specifications are not a substitute for runtime verification.


## Candidate-level design detail and Codex reliability research

- **All 105 owner-selected concept directions, expanded item by item:** [[Production/Ruined Season Shop Catalog Expansion/Item-by-Item Design Detail Addendum - 105 Selected Concepts]]. This is mandatory reading for every asset task; it contains the 30 individual Survivor briefs, 25 individual Threat briefs, 25 emote directions and 25 banner compositions.
- **Codex misinterpretation and execution controls:** [[Research/Codex Misinterpretation Research and Reliability Protocol - Ruined Season Shop]]. This is mandatory reading before planning or using Studio MCP. It enumerates 18 project-specific failure modes, stop conditions, test scenarios, phase order and evidence rules.

Do not assume the 114 item cards in this bible are all visually self-sufficient. Each card's design source must be followed to its individual detail section. The addendum is the item-level visual authority for the 105 selected concepts; the separate nine-concept addendum remains the authority for the nine proposed, unselected additions.

## Roblox asset rights, permission and runtime-acceptance gate — mandatory

Use [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19, [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]] and the exact asset-family registry before producing/importing any candidate.

For each candidate and all dependent assets, preserve:
- internal CandidateId / stable design key separately from RobloxAssetId;
- source file/path/hash/revision and editable source;
- exact Roblox AssetType, owner/group, creator, legal rights/provenance and moderation state;
- privacy/access mode and exact target UniverseId permission;
- dependent mesh/texture/SurfaceAppearance/decal/animation/audio/model/package IDs;
- import/version, runtime load, client/server execution context, Output result, fallback and device QA evidence.

Asset Privacy only changes default access for newly created Images, Decals and Meshes. Audio, animations, models, MeshParts, packages and video have separate permission workflows. A collaborator's ability to insert an asset is not enough; the actual game must have access. Restricted game-level permission is permanent and cannot be revoked. Validate in a development universe; never grant the production UniverseId during exploratory work.

Inspect every Creator Store model's embedded scripts and dependencies. Disable unreviewed scripts. Verify third-party rights and reject unauthorized Restricted dependencies. For meshes, keep render geometry separate from collision proxies, inspect CollisionFidelity in Studio, test with the actual rig, and profile before choosing PreciseConvexDecomposition. MeshPart.MeshId is not writable from scripts; use an imported Studio asset or documented AssetService path with error/fallback handling.

A file, generated preview, import, asset ID, moderated asset, permission grant, runtime integration and production acceptance are different states. Do not claim one from another. Missing/denied assets must fall back cleanly and never be presented as uploaded or ready.

## Studio AI generation and AssetService publication handoff — 27 December 2026

For any model, avatar, mesh, animation, image or other asset candidate, Codex must use the current Studio generation and publication rules in [[Research/2026-12-27 Roblox Studio, Open Cloud Assets API, Rojo and Codex Delivery Research]] §12 and record evidence in [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] §§9–10.

Do not infer integration or approval from a generation preview. AssetService model publication may leave nested assets behind when a root upload fails; a retry can duplicate child assets. Record the publish operation, reconcile child references and warnings, preserve version-pinned Content and update source references separately. Standard R15 generation cannot be assumed to fit nonstandard rigs or environmental Threats. Sale approval remains separate from technical asset publication.

# Art & Model Production Index — Project 001

**Scope:** Ruined Season characters, threats, props, equipment, landmarks, environments, materials, visual identity and asset build specifications. These are Ruined Season production records, not portfolio-wide art standards.

## Canonical specifications
- [[Products/Ruined Season Product Authority and Asset Lifecycle Map]]

- [[Art/Ruined Season 3D Model Asset Catalog and Build Specifications]]
- [[Art/Ruined Season Art Direction Bible]]
- [[Art/Ruined Season Material Palette and Damage-State Mapping]]
- [[Shared Systems/Material Surface and Damage-State Standards]]
- [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]]
- [[Art/Ruined Season Wave A Individual Model Design Sheets]]
- [[Art/Ruined Season Wave B Supporting Model Design Sheets]]
- [[Products/README - Products]]
- [[Products/Generated Asset Packs/README - Generated Asset Packs]]

## Logical filing taxonomy

The following are recommended subject tags/sections for future records, not a claim that matching subfolders already exist:

- Characters and creatures — survivor, Warden and NPC model families.
- Environment — map landmarks, architecture, foliage and set dressing.
- Props and equipment — objectives, resources, crafting stations, shelter pieces and tools.
- VFX and hazards — impacts, telegraphs, weather and status effects.
- Materials — surface, lighting, texture and damage-state direction.
- References — licensed/reference material with provenance and usage restrictions.

## Required production metadata

Stable asset ID; owning game or shared system; model family; gameplay/readability purpose; scale reference; LOD, collision and performance budget; animation attachment points; material/texture requirements; accessibility contrast; provenance/license; dependencies; lifecycle state; acceptance criteria; and import/source location.

## Lifecycle truth

Concept → approved brief → generated/created source asset → reviewed asset → imported asset → runtime-integrated asset. Record the actual file/asset identifier at each transition. All current vault entries are written specifications unless a separate asset and provenance record proves otherwise. Do not claim a model was generated or imported based on a written brief.

Related: [[Development Intelligence/Creative Production and Code Index]] · [[Products/README - Products]] · [[Research/00 - Deep Research Navigation]]


## Art-direction authority — current approved standard

[[Art/Ruined Season Art Direction Bible]] v1.0 is the governing Ruined Season art-direction authority, approved under OD-061 on 27 December 2026. It adapts the historical AFTERLIFE Art Direction Bible v1.0, preserving useful foundational material and provenance while revising the direction for the five-map/two-pillar Ruined Season V1.

The historical [[Games/Project 001 - AFTERLIFE/Legacy/Art Direction Bible v1.0]] remains preserved as source history and is not a competing current authority. Existing asset, HUD, UI, product and visual briefs should cite the Ruined Season Bible. This does not automatically approve every concept, palette detail, asset specification or product in those briefs.

OD-062 is implemented as a controlled scope split:
- [[Shared Systems/Material Surface and Damage-State Standards]] — reusable portfolio-wide material families, surface vocabulary and damage-state semantics.
- [[Art/Ruined Season Material Palette and Damage-State Mapping]] — five-map Ruined Season-specific material assignments and presentation rules.
- [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]] — retained legacy path, now a compatibility/provenance index to the split records.

Exact numeric color/PBR values, texture sizes, shader settings, LODs, per-asset assignments and performance budgets remain TBD pending production evidence.



## Legacy compatibility paths

- [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]] → [[Art/Ruined Season 3D Model Asset Catalog and Build Specifications]]
- [[Art/AFTERLIFE Wave A Individual Model Design Sheets]] → [[Art/Ruined Season Wave A Individual Model Design Sheets]]
- [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]] → [[Art/Ruined Season Wave B Supporting Model Design Sheets]]

The mixed-scope [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]] is retained at its existing path as a migration/provenance index to the two canonical split records. OD-062 classification is complete; do not add new mixed-scope standards there.

## Threat and disaster visual bibles
- [[Art/Threat Bibles/README - Ruined Season Threat Art Bible Index]] — central index for all five V1 Threat design and art bibles.

## Roblox asset permissions and model runtime gate — 27 December 2026

The written art/model catalog does not establish asset upload, moderation, rights, experience permissions or collision validation. Before an asset is imported/integrated, use the exact registry and permission requirements in [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]] and [[Research/2026-12-27 Second-Pass Roblox API Edge Cases, Studio MCP Tooling and Codex Context Controls]] §19.

Keep StableDesignId separate from RobloxAssetId. Record owner/group, source/license, asset type, dependencies, moderation, privacy/access mode, exact target UniverseId permission, import/asset version, collision/render properties and runtime evidence. Production game grants for Restricted assets are permanent; validate in a development UniverseId before owner-approved production granting.

## Reusable asset ledger

Use [[Production/Asset Rights, Permission and Runtime Load Ledger — Template]] as the row-level record for each actual Roblox asset and every dependent asset. It separates design IDs from RobloxAssetIds, source files from uploads, moderation from game permission, and development verification from production release. It is a template only; no real assets or permissions are asserted by it.

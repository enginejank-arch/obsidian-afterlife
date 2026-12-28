# Ruined Season — Product Authority and Asset Lifecycle Map

**Date:** 26 December 2026  
**Scope:** Project 001 production and product proposals only  
**Status:** Canonical navigation/lifecycle map; not product approval, monetization approval or asset-existence evidence.

## 1. Separate product types

The vault uses "product" in two different ways. Keep these categories separate.

### A. Experience feature packages

- [[Products/Ruined Season Visual and Audio Product Portfolio]] is the curated candidate portfolio: 8 visual (V-01–V-08) and 4 audio (A-01–A-04) experience-quality packages.
- [[Products/Ruined Season Visual and Audio Product Specifications]] is the current detailed specification authority for those 12 feature packages.
- These are not automatically paid products. Core readability, threat telegraphs, accessibility equivalents and fair counterplay remain available to all players.

### B. Optional cosmetic/monetization proposals

- [[Products/Ruined Season Proposed Cosmetic Product Catalog - Visual and Audio Shortlist]] contains the original VIS-01–VIS-08 and AUD-01–AUD-04 shortlist.
- [[Products/Ruined Season Productization Addendum - Top Visual Audio Candidates]] adds VIS-09–VIS-12 and AUD-05–AUD-07; it extends the proposal pool rather than replacing the base catalog.
- [[Products/2026-12-26 Ruined Season Productization Wave 2 Visual Audio Concept Briefs]] contains 11 selected production briefs (P-VIS-01–07 and P-AUD-01–04) from the wider proposal pool. These briefs are not a separate live catalog or evidence of completed assets.

All cosmetic concepts remain proposal-only. The source repository's MonetizationCatalog remains intentionally empty. No Roblox product IDs, pass IDs, prices, approved grants, purchase flows or release decisions may be invented.

## 2. Specification authority

| Document | Authority / lifecycle |
|---|---|
| [[Products/Ruined Season Visual and Audio Product Portfolio]] | Candidate portfolio and product-level outcomes; P0/P1 means prototype priority, not validated preference. |
| [[Products/Ruined Season Visual and Audio Product Specifications]] | Current detailed design proposal for the 12 experience feature packages; owner approval and implementation remain separate. |
| [[Products/Ruined Season Visual and Audio Product Specification Pack]] | Historical detailed pack; preserve as supporting reference. The newer Specifications document is authoritative where wording/status differs. |
| [[Products/Ruined Season Proposed Cosmetic Product Catalog - Visual and Audio Shortlist]] | Original optional cosmetic proposal catalog; no pricing or Roblox IDs. |
| [[Products/Ruined Season Productization Addendum - Top Visual Audio Candidates]] | Adds later cosmetic concepts and overlap refinements; does not approve them. |
| [[Products/2026-12-26 Ruined Season Productization Wave 2 Visual Audio Concept Briefs]] | 11 production briefs selected from the proposal pool; no assets, IDs, prices or purchase grants created. |
| [[Research/Ruined Season Visual Audio Validation and Retention Experiment Plan]] | Detailed future experiment test-card authority; no experiment authorized or run. |

## 3. Written asset packs are not assets

[[Products/Generated Asset Packs/README - Generated Asset Packs]] indexes 54 written pack documents plus the index. The entries are prompts, briefs, design sheets and animation concept studies. They do not prove that a binary asset exists, is original/licensed, has been imported into Roblox, or is referenced by runtime code.

Batch numbers repeat across categories (for example, 020, 021 and 022); the batch number alone is not a globally unique asset ID. Before any asset is promoted, create a stable asset record containing:
- stable asset ID and owning game/system;
- exact source file and version;
- original/generated/commissioned provenance and license/usage rights;
- editable source and binary deliverable locations;
- technical metadata, rig/material/LOD/texture/audio format and performance budgets;
- review, accessibility, gameplay-readability and device acceptance evidence;
- Roblox asset ID only after a real upload;
- import path and runtime consumer only after integration;
- lifecycle status and rollback/supersession link.

Keep written prompt, generated preview, editable source, licensed final deliverable, uploaded Roblox asset and runtime-integrated asset as distinct lifecycle states.

## 4. Art, audio and animation production authorities

- [[Art/README - Art and Models]] owns the art/model specification route and build metadata.
- [[Audio/README - Audio Design]] owns the audio cue, soundscape and accessibility design route.
- [[Research/Ruined Season Animation Idea Library and Production Blueprint]] owns animation concept inventory.
- [[Research/Ruined Season Wave 1 Animation Specification Matrix]] owns the prioritized Wave 1 animation specification route.
- [[Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard]] proposes stable animation naming/identity.
- [[Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Animation QA Capture Protocol and Scenario Matrix]] defines future review evidence.

None of these notes creates or imports assets or authorizes source implementation.

## 5. Promotion and release lifecycle

Research → candidate → product portfolio → detailed specification → owner-approved prototype → measured validation → owner-approved production → created/commissioned/licensed asset → import → runtime integration → release verification.

At each transition, preserve the prior artifact and record evidence. P0/P1 is a proposal priority only. A prototype is not a production release; a prompt is not an asset; an uploaded asset is not runtime-integrated; a written acceptance criterion is not a passed test.

## 6. Current truth boundary

- The feature portfolio and cosmetic proposal catalog are separate.
- No live monetization catalog, real product IDs/prices or approved grant definitions exist.
- No asset should be described as generated, licensed, imported or runtime-integrated without its own source/provenance record.
- No experiment, playtest, Studio test, product release or deployment is authorized by these documents.

Related: [[Products/README - Products]] · [[Products/Generated Asset Packs/README - Generated Asset Packs]] · [[Research/00 - Research Authority and Evidence Map]] · [[Architecture/Ruined Season Architecture Canonical Authority and Conflict Register]]

## Wave 5 organization review

The Research/Products authority and index cross-check is recorded in [[Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Research and Products Organization Wave 5 Review]]. The 54 indexed pack documents remain written briefs/prompts unless separate binary, rights/provenance, import and runtime evidence is recorded. No candidate or asset was promoted by this review.


## Evidence boundary from the Wave 5 pack sweep

All 54 indexed pack notes were fetched for a document-header/lifecycle sweep. Thirteen Animation Prototype notes describe editable animated SVG concept studies saved in the vault; these remain concept-source artifacts, not rigged/imported Roblox clips or runtime-integrated assets. Verify the exact SVG files and per-asset provenance before advancing lifecycle status. See [[Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Research and Products Organization Wave 5 Review]].


## Asset subtree inventory revalidation — 2026-12-26

The current root Git tree confirms 54 canonical written pack documents plus the index, 40 verified former AFTERLIFE-path compatibility stubs, 13 animation-prototype pack notes and 38 linked SVG concept-source studies. All 38 SVGs are referenced exactly once; no missing or orphan SVG references were found. No other binary asset formats are tracked under Generated Asset Packs. These SVGs are not rigged/imported Roblox clips and no asset has been promoted to runtime production. Per-file rights/provenance, technical acceptance and owner approval remain open. See [[Products/Generated Asset Packs/README - Generated Asset Packs]] for the file-level classification.


## Ruined Season five-map source and prototype asset lifecycle — 2026-12-28

**Canonical map source set:** HollowForest, ForgottenValley, RookeryFairgrounds, AshglassFoundry, CinderlineRidge.

| Artifact | Classification | Lifecycle status | Production eligibility |
|---|---|---|---|
| `studio/BuildFiveMapGreyboxes.lua` | Procedural greybox source | Authored; Studio execution pending | No |
| `studio/BuildFiveMapVisualPass.lua` | Asset-free prototype dressing source | Authored; Studio execution pending | No |
| `studio/ValidateFiveMapGreyboxes.lua` | Studio validation source | Authored; execution pending | No |
| `studio/InstallFiveMapGreyboxesAsTemplates.lua` | Guarded ServerStorage prototype installer | Authored; execution pending | No |
| `studio/ValidateFiveMapTemplateRegistration.lua` | ServerStorage registration validator | Authored; execution pending | No |
| `studio/ValidateFiveMapTraversalPaths.lua` | Default-agent navigation baseline | Authored; execution pending | No |
| Five map ServerStorage models | Physical prototype templates | Not verified/installed in this session | No |
| Imported production meshes, textures, audio and licensed art | Production asset class | No binary production assets found in the repository tree | No |
| Objective/resource/shelter/hazard/Threat marker identities | Stable design references | Authored in source; physical Studio inspection pending | No |

All generated world geometry is provisional primitive blockout. The installer is guarded to preserve existing non-greybox map templates and explicitly leaves PrototypeOnly=true, RuntimeReady=false, ManifestStatus=DesignOnly and MapVersion=TBD. No asset rights/provenance, imported asset IDs, final art approval, physical Studio execution or runtime promotion is claimed. The per-map evidence ledger is [[Games/Project 001 - Ruined Season/Technical/Five-Map Runtime Content Deficiency Report]].


## Five-map Obsidian manifest reconciliation — 2026-12-28

The five Obsidian map manifest documents were synchronized against the current canonical source register while preserving their original design-route, objective, fallback and resource-group material. They now contain the exact 11 Survivor spawn IDs, resource node IDs and per-node item/region candidates, canonical shelter-zone candidate allowlists, hazard IDs/types/regions, six objective interaction identities and six objective point identities per map. ResourceGroupId remains `TBD_OWNER_CROSSWALK`; no item quantity/yield/respawn, shelter permission/bounds/limit or hazard numeric tuning is approved.

The five map specification evidence blocks now use the correct MapId for each document. These remain design documents, not imported or runtime-ready assets. MapVersion=TBD and RuntimeReady=false.


Two additional read-only Studio QA tools are authored: `ValidateMapStreamingConfiguration.lua` (Workspace streaming/model persistence) and `ValidateMapCollisionAndQueryFlags.lua` (anchoring, collision/touch/query flags and collision-group counts). Both are source-only and have not been run in the MatchPlace.


Shelter candidate IDs are cross-referenced against the shared GameplayCatalog. The current map manifest candidates are design-only: HollowForest has a KIT_NOISE_DECOY versus ITEM_NOISE_DECOY naming mismatch; ForgottenValley candidates are present but Draft; RookeryFairgrounds/AshglassFoundry/CinderlineRidge contain unregistered or map-disallowed candidate IDs. Agent 3 did not invent or add catalog entries. The compiler records unresolved candidates and blocks Production.

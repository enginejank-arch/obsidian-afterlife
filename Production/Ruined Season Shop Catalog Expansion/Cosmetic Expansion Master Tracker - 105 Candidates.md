# RUINED SEASON — Cosmetic Expansion Master Tracker

**Document ID:** RS-SHOP-COS-EXP-MASTER-001  
**Date:** 2026-12-27  
**Branch:** `production/ruined-season-shop-catalog-expansion`  
**Status:** Owner selection complete — KEEP 105/105 for final-shop curation; production and sale approvals remain pending  
**Target:** 105 candidate concepts across four cosmetic families  
**Commerce:** Disabled. No approved sale items, prices, Roblox Product IDs or grant definitions.

## 1. Expansion inventory

| Cosmetic family | Target | Worksheet | Selection state |
|---|---:|---|---|
| Survivor outfits | 30 | [[Production/Ruined Season Shop Catalog Expansion/Survivor Outfit Expansion - 30 Candidate Selection Pool]] | KEEP 30; retained for final-shop curation |
| Threat cosmetics | 25 | [[Production/Ruined Season Shop Catalog Expansion/Threat Cosmetic Expansion - 25 Candidate Selection Pool]] | KEEP 25; retained for final-shop curation |
| Emotes | 25 | [[Production/Ruined Season Shop Catalog Expansion/Emote Expansion - 25 Candidate Selection Pool]] | KEEP 25; retained for final-shop curation |
| Profile banners | 25 | [[Production/Ruined Season Shop Catalog Expansion/Profile Banner Expansion - 25 Candidate Selection Pool]] | KEEP 25; retained for final-shop curation |
| **Total** | **105** | | **105 KEEP; 0 awaiting owner review** |

## 2. Candidate-pool status

The four candidate pools now total 105 concepts, expanding the original 18-slot planning assortment to a roughly fivefold concept pool. The owner has selected KEEP for all 105. This is a concept-selection inventory, not a 105-item launch catalog.

- Survivor outfits: 30 retained for final-shop curation.
- Threat cosmetics: 25 retained for final-shop curation.
- Emotes: 25 new concepts — KEEP 25.
- Profile banners: 25 new concepts — KEEP 25.

**Owner decision update (2026-12-27):** KEEP all 25 emote candidates (RS-EMOTE-001–025) and all 25 profile banner candidates (RS-BANNER-001–025). All 105 concepts are retained for final-shop curation and detailed design. KEEP does not authorize final asset production acceptance or sale.

## 3. Production handoffs already created

- Survivor 30-concept revision design brief and 3D modeling production pack.
- Survivor 30-outfit Codex design and asset-build prompt pack.
- Threat 25-concept revision design brief.
- Threat 25-cosmetic Codex design and asset-build prompt pack.
- Threat cosmetic production workstream tracker.

These are design and execution instructions, not proof that 55 final assets have been generated, validated or accepted.

## 4. Next sequence

1. Produce detailed design briefs for all 25 retained emotes and all 25 retained profile banners.
2. Produce candidate-specific Codex asset-build prompts and acceptance checklists.
3. Execute in the actual Ruined Season development/asset workspace after Phase 0 repository, rig, animation, UI and export-pipeline reconnaissance.
4. Capture editable sources, previews, manifests, provenance and QA evidence.
5. Obtain owner visual approval, then production acceptance as separate gates.
6. Keep sale approval separate from production acceptance.

## 5. Cross-category quality and commerce gates

**Cosmetic-only:** No outfit, Threat presentation, emote or banner may change gameplay statistics, hitboxes, collision, movement, stealth, detection, attack timing, hazard geometry, warning windows, objectives, routes or counterplay.

**Category-specific:** Character variants preserve rig and silhouette readability; Tempest/Wildfire remain environmental presentations; emotes are lobby/social-only unless explicitly approved otherwise and have no root motion; banners remain static profile art with responsive crop and UI safe zones.

**Commerce:** Keep `CommerceEnabled=false` and MonetizationCatalog empty. Do not invent prices, Product IDs, grant definitions, acquisition routes or live SKU records. Concept retention, production acceptance and sale approval are distinct decisions.

## 6. Execution integrity

This tracker does not run in the background. Each production batch must be executed in an active workspace and reported with exact candidate IDs, changed files, commit references, tool versions, validation results, evidence links and unresolved blockers. Never mark a prompt, request or unverified render as a completed asset.


## 7. Emote and profile banner production handoffs

### Emotes — RS-EMOTE-001–025
- [[Production/Ruined Season Shop Catalog Expansion/Emote Revision and Animation Design Brief - 25 Concepts]]
- [[Production/Ruined Season Shop Catalog Expansion/Codex Production Prompts - 25 Emotes]]

The prompt pack includes a master Codex reconnaissance/build prompt and 25 candidate-specific animation prompts. Required outputs include editable animation sources, verified Roblox exports where available, pose previews, timing sheets, root-motion/joint audits, runtime manifests, interruption/replication tests and QA evidence. Emotes are lobby/social-only and must not create gameplay signals or alter gameplay state.

### Profile banners — RS-BANNER-001–025
- [[Production/Ruined Season Shop Catalog Expansion/Profile Banner Visual Design and Asset Production Brief - 25 Concepts]]
- [[Production/Ruined Season Shop Catalog Expansion/Codex Production Prompts - 25 Profile Banners]]

The prompt pack includes a master Codex reconnaissance/build prompt and 25 candidate-specific artwork prompts. Required outputs include editable layered sources, high-resolution masters, verified runtime exports, responsive crops based on actual profile UI geometry, thumbnails, light/dark composites, grayscale proofs, provenance manifests and QA evidence. Banners remain static 2D artwork; no runtime 3D models or animation are authorized for this family.

These documents are written handoffs only. Actual generation, export, import, runtime integration and validation must be executed in the real development workspace and verified before status changes.


## Pricing and monetization research

- [[Production/Ruined Season Shop Catalog Expansion/Roblox Monetization Research and Pricing Strategy]]

The 105 retained concepts are not 105 approved launch listings. The current launch recommendation remains a curated 18-item target from the canonical Shop Catalog Proposal, subject to asset readiness and transaction QA. Proposed price bands are research inputs only; exact SKU prices and ID mappings await the owner's current placeholder inventory. No live product catalog or commerce setting is changed by this research.


## Owner-supplied Roblox SKU crosswalk and pricing

- [[Production/Ruined Season Shop Catalog Expansion/Roblox SKU Placeholder Reconciliation and Proposed Prices]]
- [[Production/Ruined Season Shop Catalog Expansion/Codex Handoff - Roblox Monetization SKU Integration]]

The owner supplied 114 unique placeholder Product ID rows across the original 100-row list and a later 14-ID extension. The linked crosswalk preserves the original 100 names/prices/IDs and adds 14 provisional assignments: five remaining retained banners and nine draft concepts (two Survivor outfits, five Threat presentations and two emotes). This yields 32 Survivor, 30 Threat, 27 emote and 25 banner price rows. The 105 owner-selected concept pool remains distinct from the nine new unselected extensions. Keys 10 and 104 are absent; key 69 was supplied as `##`; key 1 carries source-name alias `name`. Product type, live listing identity and experience ownership remain unverified. No live prices, Product IDs or game catalog entries were modified.

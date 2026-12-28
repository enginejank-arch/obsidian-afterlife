# RUINED SEASON — Cosmetic Expansion Master Tracker

**Document ID:** RS-SHOP-COS-EXP-MASTER-001  
**Date:** 2026-12-27  
**Branch:** `production/ruined-season-shop-catalog-expansion`  
**Status:** Candidate-pool expansion complete; owner selection and production handoffs pending by category  
**Target:** 105 candidate concepts across four cosmetic families  
**Commerce:** Disabled. No approved sale items, prices, Roblox Product IDs or grant definitions.

## 1. Expansion inventory

| Cosmetic family | Target | Worksheet | Selection state |
|---|---:|---|---|
| Survivor outfits | 30 | [[Production/Ruined Season Shop Catalog Expansion/Survivor Outfit Expansion - 30 Candidate Selection Pool]] | KEEP 30; retained for final-shop curation |
| Threat cosmetics | 25 | [[Production/Ruined Season Shop Catalog Expansion/Threat Cosmetic Expansion - 25 Candidate Selection Pool]] | KEEP 25; retained for final-shop curation |
| Emotes | 25 | [[Production/Ruined Season Shop Catalog Expansion/Emote Expansion - 25 Candidate Selection Pool]] | UNDECIDED 25; owner review required |
| Profile banners | 25 | [[Production/Ruined Season Shop Catalog Expansion/Profile Banner Expansion - 25 Candidate Selection Pool]] | UNDECIDED 25; owner review required |
| **Total** | **105** | | **55 KEEP; 50 awaiting owner review** |

## 2. Candidate-pool status

The four candidate pools now total 105 concepts, expanding the original 18-slot planning assortment to a roughly fivefold concept pool. This is a concept-selection inventory, not a 105-item launch catalog.

- Survivor outfits: 30 retained for final-shop curation.
- Threat cosmetics: 25 retained for final-shop curation.
- Emotes: 25 new concepts entered as UNDECIDED.
- Profile banners: 25 new concepts entered as UNDECIDED.

No KEEP decision is inferred for emotes or banners. Record the owner's explicit KEEP / REVISE / REMOVE decision against each stable candidate ID before creating detailed production handoffs.

## 3. Production handoffs already created

- Survivor 30-concept revision design brief and 3D modeling production pack.
- Survivor 30-outfit Codex design and asset-build prompt pack.
- Threat 25-concept revision design brief.
- Threat 25-cosmetic Codex design and asset-build prompt pack.
- Threat cosmetic production workstream tracker.

These are design and execution instructions, not proof that 55 final assets have been generated, validated or accepted.

## 4. Next sequence

1. Obtain owner decisions for all 25 emote candidates and all 25 profile banner candidates.
2. Resolve every REVISE decision into an explicitly mapped revised concept; exclude REMOVE candidates.
3. Produce detailed design briefs for the retained emotes and banners.
4. Produce candidate-specific Codex asset-build prompts and acceptance checklists.
5. Execute in the actual Ruined Season development/asset workspace after Phase 0 repository, rig, animation, UI and export-pipeline reconnaissance.
6. Capture editable sources, previews, manifests, provenance and QA evidence.
7. Obtain owner visual approval, then production acceptance as separate gates.
8. Keep sale approval separate from production acceptance.

## 5. Cross-category quality and commerce gates

**Cosmetic-only:** No outfit, Threat presentation, emote or banner may change gameplay statistics, hitboxes, collision, movement, stealth, detection, attack timing, hazard geometry, warning windows, objectives, routes or counterplay.

**Category-specific:** Character variants preserve rig and silhouette readability; Tempest/Wildfire remain environmental presentations; emotes are lobby/social-only unless explicitly approved otherwise and have no root motion; banners remain static profile art with responsive crop and UI safe zones.

**Commerce:** Keep `CommerceEnabled=false` and MonetizationCatalog empty. Do not invent prices, Product IDs, grant definitions, acquisition routes or live SKU records. Concept retention, production acceptance and sale approval are distinct decisions.

## 6. Execution integrity

This tracker does not run in the background. Each production batch must be executed in an active workspace and reported with exact candidate IDs, changed files, commit references, tool versions, validation results, evidence links and unresolved blockers. Never mark a prompt, request or unverified render as a completed asset.

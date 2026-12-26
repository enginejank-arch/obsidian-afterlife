# AFTERLIFE — 3D Survivor Personal Keepsake and Identity Dressing Model Batch 021

**Date:** 26 December 2026  
**Batch:** 021  
**Status:** Vault-only written model specifications; proposed, owner approval pending.  
**Selection basis:** Promoted from the queued idea “a compact survivor-prop identity kit for non-competitive character storytelling” in [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]]. Distinct from Batch 007 resource, pickup, crafting and survivor-equipment models.  
**Execution boundary:** Documentation only. No meshes, textures, Roblox instances, scripts, source changes, tests, imports or publishing.

## 1. Purpose and guardrails

Create a compact library of personal keepsake and identity-dressing models for survivor presentation and authored environments. These are visual storytelling props, not equipment, inventory items, quest objects, objectives or gameplay-affecting cosmetics.

The forms remain generic. They do not assign objects to named survivors, establish relationships or define biographies. No readable personal data, real photographs, real handwriting, or unapproved cultural, religious, political, national, faction or organization insignia is permitted.

**Shared rules**
- Non-competitive: no changes to hitboxes, visibility, movement, sound, interaction range, threat recognition or tactical readability.
- Silhouette first; one broad identifying feature carries each prop.
- Blank or abstract paper/photo surfaces until narrative content is separately approved.
- Use shared MAT-PAPER, MAT-FABRIC, MAT-METAL, MAT-POLYMER, MAT-GLASS and MAT-WOOD families.
- Separate visible geometry, collision, attachment and presentation. No gameplay logic or runtime scripts.
- Props are non-interactive and non-collectible by default.
- Any worn/character-attached variant requires the approved canonical rig and cosmetic attachment rules.
- Exact dimensions, pivots, LODs, texture resolutions and performance budgets remain TBD.

## 2. Asset register

| Proposed ID | Model family | Primary read | Intended use |
|---|---|---|---|
| SURV-KEEPSAKE-021-A | Folded keepsake photograph | Small framed/folded rectangle | Static dressing |
| SURV-KEEPSAKE-021-B | Pocket notebook | Soft rectangular book with strap | Static dressing |
| SURV-KEEPSAKE-021-C | Worn fabric patch set | Sewn cloth shapes | Optional identity dressing |
| SURV-KEEPSAKE-021-D | Personal keyring cluster | Ring with two or three broad tokens | Static dressing |
| SURV-KEEPSAKE-021-E | Letter bundle | Folded paper and plain tie | Static dressing |
| SURV-KEEPSAKE-021-F | Keepsake tin | Small closed rounded container | Static dressing |
| SURV-KEEPSAKE-021-G | Wristband and fabric tie set | Broad loop/strap forms | Optional identity dressing |
| SURV-KEEPSAKE-021-H | Memento display grouping | Sparse shelf/ledge arrangement | Authored scene dressing |

## 3. Individual model briefs

### SURV-KEEPSAKE-021-A — Folded keepsake photograph
**Components:** Blank image face with abstract tonal blocks; paper border or plain frame; optional folded sleeve; softened-corner variant.  
**Materials:** MAT-PAPER, optional MAT-GLASS or MAT-WOOD frame.  
**Rules:** No real people, faces, names, dates, relationship labels or readable handwriting. Not a clue, collectible or objective item.  
**Read:** Recognizable as a kept photograph without needing its contents to be legible.

### SURV-KEEPSAKE-021-B — Pocket notebook
**Components:** Closed notebook shell, page block, broad strap/elastic and optional bookmark ribbon.  
**Materials:** MAT-PAPER with MAT-FABRIC or MAT-POLYMER cover.  
**Variants:** Broad wear, softened corners and damp page edges.  
**Rules:** Pages blank or abstract. No maps, codes, coordinates, instructions, diary text or quest progression. Distinct from field manuals and objective paperwork.

### SURV-KEEPSAKE-021-C — Worn fabric patch set
**Components:** Neutral rounded-rectangle, circular and shield-like patch silhouettes; broad stitched border; blank motif field.  
**Materials:** MAT-FABRIC; restrained SURF-01 Broad wear and SURF-07 Fabric fray.  
**Rules:** No unapproved insignia, faction, national, political, religious or real-organization symbols. No role, rank, team or ability coding. Any future emblem needs owner approval and accessible contrast.

### SURV-KEEPSAKE-021-D — Personal keyring cluster
**Components:** Simple ring, one plain key silhouette, one abstract token and optional fabric tab.  
**Materials:** MAT-METAL and MAT-POLYMER.  
**Rules:** Keys open nothing and imply no lock compatibility, access, puzzle or route. No tiny serial numbers or pickup silhouette.

### SURV-KEEPSAKE-021-E — Letter bundle
**Components:** One or two folded paper sheets, blank envelope/wrap and plain band or tie.  
**Materials:** MAT-PAPER and MAT-FABRIC.  
**Variants:** Water-stained, softened edge and folded presentation.  
**Rules:** No legible text, names, addresses, dates, threats, medical information or personal identifiers. Not a clue or quest item unless separately approved.

### SURV-KEEPSAKE-021-F — Keepsake tin
**Components:** Closed rounded shell, lid seam and broad clasp detail; abstract exterior mark only.  
**Materials:** MAT-METAL or MAT-POLYMER; restrained SURF-01 wear, SURF-03 oxidation or SURF-05 impact dent.  
**Rules:** No contents, loot, storage capacity, hidden compartment or interaction. Must not resemble medical cases, batteries, fuel cells or research sample cases.

### SURV-KEEPSAKE-021-G — Wristband and fabric tie set
**Components:** Plain broad band, fabric tie and optional simple clasp.  
**Materials:** MAT-FABRIC and MAT-POLYMER.  
**Variants:** Faded, damp and repaired surface treatments.  
**Rules:** No status, team, role, health or ability encoding. Do not attach to a character until the canonical rig and cosmetic attachment convention are approved. Keep subtle and animation-safe.

### SURV-KEEPSAKE-021-H — Memento display grouping
**Components:** Neutral shelf/ledge insert with two or three individually addressable props from A–G; optional plain backing.  
**Rules:** An authored assembly, not a new gameplay object. Do not imply a named character, family, relationship or event. Keep outside route, camera, objective and interaction clearance. Do not stage it as a clue.

## 4. Attachment and presentation boundaries

World-placed versions are static dressing. Character-worn versions are optional cosmetic presentation only and require:
- Approved survivor roster and canonical rig.
- Reviewed attachment points and cosmetic envelope.
- No changes to canonical head, shoulder, torso or limb readability.
- A no-prop/default appearance with identical gameplay information.
- No independent animation or hand-held pose unless separately specified and approved.
- No effect on collision, hitboxes, visibility or tactical silhouette.

No final attachment names, pivots or transforms are set in this batch.

## 5. Material and state mapping

| Family | Material | Suitable surface treatment | Prohibited implication |
|---|---|---|---|
| Photograph | Paper, optional glass/wood | Faded print, softened corner | Real identity or clue |
| Notebook | Paper, fabric/polymer | Broad wear, damp edge | Readable notes or map |
| Patches | Fabric | Fray, faded print, repair seam | Faction or role |
| Keyring | Metal, polymer | Broad wear, restrained oxidation | Access or puzzle key |
| Letter | Paper, fabric | Water stain, folded edge | Personal information |
| Tin | Metal, polymer | Dent, oxidation, patch | Loot/container behavior |
| Wristband | Fabric, polymer | Fade, fray, damp | Status or ability |
| Display | Reused materials | Cohesive light wear | Character biography |

Weathering is purely visual. It never communicates ownership, health, availability, danger or objective state.

## 6. Dependencies and exclusions

**Dependencies:** Approved survivor roster and rig; cosmetic compatibility standards; shared material library; narrative approval/localization workflow for any future text; asset provenance and moderation review; mobile/low-graphics standards.

**Exclusions:** New survivor names or biographies; relationships or family histories; gameplay equipment, tools, weapons, consumables, pickups or inventory; clues, quests, puzzles or unlocks; real photographs or personal data; runtime attachment scripts, animation, interaction logic or source integration; paid competitive differentiation.

## 7. Acceptance review

- [ ] Each prop reads as a personal keepsake, not a gameplay item.
- [ ] Each family has a distinct broad silhouette.
- [ ] No duplication of Batch 007 resource, pickup, crafting or equipment identities.
- [ ] No unapproved biography, insignia, personal information or readable text.
- [ ] Character variants preserve canonical silhouette and gameplay readability.
- [ ] No prop implies access, loot, clue, quest or interaction behavior.
- [ ] Material use matches the shared library.
- [ ] Mobile, grayscale and low-graphics review remains pending until assets exist.
- [ ] Owner approval and provenance review remain pending.

## 8. Lifecycle truth

| Stage | Status |
|---|---|
| Idea / selection | Promoted from queued Wave B idea |
| Written specifications | Complete for this batch |
| Binary mesh/texture creation | Not created |
| Character rig attachment | Not authored |
| Roblox import / asset IDs | None |
| Source integration | None |
| Tests / Studio verification | Not performed |
| Owner approval | Pending |

## Related vault sources
- [[Art/AFTERLIFE 3D Model Asset Catalog and Build Specifications]]
- [[Art/AFTERLIFE Wave A Individual Model Design Sheets]]
- [[Art/AFTERLIFE Wave B Supporting Model Design Sheets]]
- [[Art/AFTERLIFE Shared Material Surface and Damage-State Library]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Resource Crafting and Survivor Equipment Model Generation Batch 007]]
- [[Products/Generated Asset Packs/2026-12-26 AFTERLIFE 3D Ranger Station and Research Outpost Interior Dressing Model Batch 020]]
- [[Architecture/Design Reconciliation and Owner Decisions]]

**Eight proposed personal keepsake model families. Written specifications only; no binary models or character lore are created.**

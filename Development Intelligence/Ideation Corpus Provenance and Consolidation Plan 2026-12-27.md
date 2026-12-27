# Ideation Corpus Provenance and Consolidation Plan

**Review date:** 27 December 2026  
**Status:** Provenance and role comparison completed at document level; entry-level semantic deduplication remains open.  
**Scope:** Six 1,000-entry audio/visual banks and their two ranked audits.  
**Authority:** Research and ideation only; no concept is an approved production requirement.

## 1. Corpus inventory

| Modality | Document | Entry count | Primary role |
|---|---|---:|---|
| Audio | [[Research/1,000 Audio Design Ideas for Roblox Experiences]] | 1,000 | Generic Roblox audio idea bank; structured 25-domain × 40-prompt collection |
| Audio | [[Research/1,000 Distinct Audio Design Concepts - Research Generated]] | 1,000 | Curated production-oriented distinct audio briefs with validation and production notes |
| Audio | [[Research/1,000 Generated Audio Design Ideas for Ruined Season]] | 1,000 | Project-specific treatments, acceptance checks and editorial priority scores |
| Visual | [[Research/1,000 Visual Design Ideas for Roblox Experiences]] | 1,000 | Generic Roblox visual design idea bank |
| Visual | [[Research/1,000 Distinct Visual Design Concepts - Research Generated]] | 1,000 | Curated production-oriented distinct visual briefs with validation and production notes |
| Visual | [[Research/1,000 Generated Visual Design Ideas for Ruined Season]] | 1,000 | Project-specific treatments, acceptance checks and editorial priority scores |
| Audio audit | [[Research/Ruined Season Audio Design Audit - All 1000 Ranked]] | 1,000 scored entries | Deterministic editorial scoring of the generic Roblox audio bank; source link explicitly points to the generic bank |
| Visual audit | [[Research/Ruined Season Visual Design Audit - All 1000 Ranked]] | 1,000 scored entries | Deterministic editorial scoring of the generic Roblox visual bank; source link explicitly points to the generic bank |

**Total:** 6,000 idea entries across the six source banks, plus 2,000 ranked audit records. These counts are document entry counts, not 8,000 unique concepts.

## 2. Document-level distinctions verified

- The generic audio bank begins with a main-theme domain and repeats a small number of treatment dimensions across 25 domains.
- The distinct audio bank is a separately authored 25-domain × 40-treatment production brief set, with per-entry validation and production notes.
- The Ruined Season audio bank starts with footsteps/surface design and uses game-specific live-round acceptance checks and editorial priority scores.
- The visual banks follow the same three-layer pattern: generic Roblox prompts, a distinct production-oriented brief library, and a Ruined Season-specific prioritized treatment bank.
- The two ranked audits state that their scores are editorial prioritization heuristics, not statistical predictions, player preference measurements or evidence of retention lift.
- The ranked audits cite the generic Roblox idea banks as their source inventories. They should not be described as scoring the separate Ruined Season-specific banks unless a row-by-row mapping proves that relationship.

## 3. Consolidation rules

1. Preserve all six source banks and both audits during the comparison. They have different scopes, scoring methods and production usefulness.
2. Build a stable row identity for every entry: source document, source entry number, title, modality, domain, target, treatment, validation, project applicability and status.
3. Normalize only for comparison; never overwrite original wording or source numbering.
4. Detect exact duplicates, near-duplicates, contradictory treatments and the same concept expressed at different implementation levels.
5. Compare each candidate against the five approved Ruined Season map/threat identities, both gameplay pillars, solo 1v1 minimum, mobile performance, accessibility and rights requirements.
6. Distinguish reusable portfolio-level standards from Ruined Season-specific content.
7. Preserve original rank and source citation when a candidate is mapped to a consolidated concept.
8. Do not use the generated priority score as a measured player outcome or automatically promote the top-ranked item into production.

## 4. Required output of the next audit

- Entry-level duplicate and similarity report with source row references.
- Unique-concept count by modality, source bank and design domain.
- Candidate-to-map/threat applicability matrix.
- Candidate clusters by gameplay function (critical information, navigation, threat warning, objective state, social expression, atmosphere, rewards, discovery).
- Accessibility, performance, rights and production-cost risk flags.
- Shortlist of prototypes tied to a measurable question and acceptance test.
- Explicit retirement/retention recommendation for each bank; preserve provenance and links even if a bank is later archived.

## 5. Competitor research interpretation

The Top 50 competitor document is a baseline and collection schema, not proof that every one of the 50 positions has a fully captured catalog, update timeline and creator sample. The ten archived title batches cover 50 ranked positions but contain 44 distinct experiences because six entries repeat. Separate dated update and creator refresh documents cover selected samples and must be interpreted within their stated sampling windows.

Do not collapse these layers:
- Top 50 database: identity, ranking baseline, collection schema and initial evidence.
- Ten title audit batches: dated title-level snapshots and comparisons.
- Update cadence refresh: dated update evidence and corrections.
- Creator discovery batches: sampled creator posts/videos with explicit coverage limits.
- Shop audit batches: selected catalog observations, often secondary-source and time-sensitive.

**Current research gap:** complete product-by-product first-party shop capture, repeat update/creator sampling, source-date reconciliation and confidence tagging across all target titles. Public activity remains a proxy; private competitor retention and revenue are not available.

## 6. Status and boundaries

- Document-level inventory and role distinction: completed for the eight records listed above.
- Entry-level cross-bank semantic comparison: not yet completed.
- No entries were deleted, merged or renumbered.
- No design score was converted into a product requirement.
- No implementation, asset creation, tests, Studio execution or player research was performed in this audit.


## 7. First automated title/entry scan

A deterministic line parser extracted exactly 1,000 numbered entries from each of the six banks.

| Bank | Numbered entries | Unique normalized titles | Repeated title groups | Identical full entry lines |
|---|---:|---:|---:|---:|
| Generic audio | 1,000 | 944 | 52 | 0 |
| Distinct audio | 1,000 | 1,000 | 0 | 0 |
| Ruined Season audio | 1,000 | 1,000 | 0 | 0 |
| Generic visual | 1,000 | 964 | 36 | 0 |
| Distinct visual | 1,000 | 1,000 | 0 | 0 |
| Ruined Season visual | 1,000 | 1,000 | 0 | 0 |

The repeated titles in the generic banks are **not exact duplicate entries**: every repeated-title group has different full entry wording/treatment. Examples include the same target/outcome pair appearing under different design principles or treatment variants. Do not delete these based on title collisions. The practical defect is that title-only references are ambiguous; row identity must include the source file and four-digit entry number.

Cross-bank exact normalized-title comparison found zero matches among the three audio banks and zero among the three visual banks. A preliminary title-token similarity screen also found no matches above its conservative threshold, but the naming grammars differ substantially (generic prompt grammar vs. production brief grammar vs. project-specific grammar). This is not a semantic similarity proof and does not close the cross-bank overlap audit.

**Next level:** compare full entry text using a curated concept taxonomy and human review of nearest-neighbor clusters. Preserve all source wording and numbers; use stable composite IDs such as `AUD-GEN-0165`, `AUD-DIST-0001`, `AUD-RS-0001`, `VIS-GEN-0001`, `VIS-DIST-0001`, and `VIS-RS-0001` in the derived comparison ledger only. These are proposed ledger keys, not source identifier changes.



## 8. Competitor batch count correction

A direct parse of all ten batch documents (Research/73–82) found 50 title headings and seven repeat/cross-reference headings: Forsaken, Dandy's World, Natural Disaster Survival, Piggy, Evade, The Mimic, and Survive the Killer. The normalized unique-name count is therefore **43**, not 44. The prior refresh statement claiming 44 distinct titles was incorrect and has been corrected. This count is based on section headings; any title identity ambiguity beyond these headings requires source-level review.

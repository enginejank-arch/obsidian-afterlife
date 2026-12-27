# Research Authority Reconciliation — First Deep Comparison

**Review date:** 27 December 2026  
**Repository ref:** `main` at `306508a837197ebb105485cc2e00752712c14087`  
**Status:** First bounded comparison completed; full research corpus review remains open.  
**Purpose:** distinguish true duplicate records from compatibility aliases, overlapping evidence, separate research functions and production handoffs. This is a disposition record, not a deletion authorization.

## 1. Current structural facts

The recursive Git tree is complete (`truncated=false`).

| Measure | Verified value |
|---|---:|
| Recursive entries | 1,132 |
| Blob files | 1,057 |
| Canonical-root files (paths not under `obsidian-afterlife/`) | 700 |
| Canonical-root Markdown files | 596 |
| Nested historical mirror files | 357 |
| Nested historical mirror Markdown files | 319 |
| Canonical-root directories containing Markdown | 42 |
| Those directories with a direct README/index | 42 |
| Mirror files with same relative path in canonical root | 357 |
| Exact same-blob mirror/root pairs | 3 |
| Same-path mirror/root pairs with different blob hashes | 354 |
| Mirror-only paths | 0 |

**Interpretation:** the nested tree is not a byte-identical backup. 354 of 357 same-path pairs differ at the blob level. The canonical root remains the designated working authority according to the existing vault governance records; the mirror is historical evidence. A different blob hash does not by itself prove which individual statements are current, nor does it authorize deletion. Preserve the mirror until semantic differences, backlinks, attachments, aliases, persisted identifiers and live-vault dependencies are checked.

The 42/42 direct-index result is structural presence only. It does not prove each README lists every child or that every listed target is valid.

## 2. Research authorities and dispositions

### 2.1 Audio and visual priority indexes

- `Research/2026-12-26 Audio Design Research and AFTERLIFE Priority Index.md` is a short compatibility stub that explicitly points to `Research/2026-12-26 Audio Design Research and Ruined Season Priority Index.md`.
- `Research/2026-12-26 Visual Design Research and AFTERLIFE Priority Index.md` is the equivalent compatibility stub for the Ruined Season visual priority index.
- The two Ruined Season destination documents contain substantive prioritization rules, score weights, evidence labels, candidate concepts and QA criteria.

**Disposition:** retain the AFTERLIFE-named stubs as compatibility aliases; treat the Ruined Season-named documents as the substantive project records. Do not merge or delete the stubs while backlinks may target them. The substantive indexes explicitly state that they are proposals and that heuristic scores do not establish retention lift.

### 2.2 Retention evidence and measurement

These records are related but not interchangeable:

| Record | Primary job | Disposition |
|---|---|---|
| `2026-12-26 Player Retention Evidence Atlas and Ruined Season Measurement Plan` | Current Ruined Season metric definitions, evidence boundaries, event taxonomy, dashboard and hypotheses | Project-facing measurement authority candidate; keep current |
| `2026-12-26 Player Retention Data Ledger and Cohort Experiment Blueprint` | Public benchmark/source ledger, metric definitions, cohort templates, experiment registry and causal-inference rules | Evidence ledger and experiment method; keep distinct |
| `2026-12-26 Player Retention Data Pack and Cohort Operating Model` | Consolidated Ruined Season journey, segmentation, event schema and dashboard operating model | Supporting operating synthesis; cross-link and reconcile, do not blindly merge |
| `2026-12-26 Player Retention Data and AFTERLIFE Instrumentation Plan` | Earlier portfolio-level instrumentation synthesis | Historical/supporting; its own lifecycle note routes readers to newer project measurement authorities |
| `Retention Data Dictionary and Instrumentation Blueprint` | Event/property definitions | Keep as event-schema reference; validate against current contracts before implementation |
| `Player Retention Intelligence - Metrics and Playbook` | Broader explanatory playbook | Retain as supporting education; do not let it compete with the current atlas |

All reviewed retention documents state that private Ruined Season telemetry is absent or not supplied. D1/D7/D30 must remain **Not measured** until eligible first-play cohorts exist. Public platform scale, competitor CCU, visits, playtime, likes, favorites and creator views are not substitutes for game retention.

**Next reconciliation:** create a field-by-field crosswalk between event taxonomy, data dictionary, match lifecycle contracts and the instrumentation plan. Resolve naming and required-property conflicts before implementation; no runtime event contract is approved by this review.

### 2.3 Competitor intelligence

- `Top 50 Roblox Competitor Intelligence - Shop Updates Creators and Retention Proxies` is an active-style structured title-by-title database with a dated baseline and collection schema for catalogs, updates, creators and activity proxies.
- Ten numbered competitor audit batches in `Research/Legacy Source Archive` preserve earlier samples and title-specific source observations.
- The newer competitor refresh notes and decision-grade deep dives synthesize or update selected evidence, but do not automatically replace every underlying observation.

**Disposition:** keep the Top 50 structured database as the current research workbench candidate; preserve numbered audit batches as dated source evidence. Reconcile title identity, observation date, source URL, sample method, catalog snapshot, update evidence and creator sample before importing any row. Do not infer retention causality from public activity proxies.

### 2.4 Animation concepts and production handoffs

The following documents perform different production functions:

- `Ruined Season Animation Idea Library and Production Blueprint`: broad concept bank, production order and technical/accessibility guardrails.
- `Ruined Season Animation Storyboard Deck Six High-Impact Sequences`: six authored sequence briefs with beat-level direction and unresolved authoring inputs.
- `Ruined Season Signature Animation Moments and Reusable Clip Catalog`: reusable clip families, presentation-state matrix and handoff checklist.
- `Ruined Season Animation Production Wave 2`: ranked animation briefs, state/transition contract, QA and proposed manifest schema.
- `Production/Animation/Animation Asset Registry and Naming Standard`: production registry/naming authority candidate for actual asset records.

**Disposition:** preserve all five as complementary stages. Use the registry for actual asset identity and lifecycle; idea library for candidate generation; storyboard for sequence intent; signature catalog for reusable families; wave document for prioritized production briefs. None of these design notes proves an animation asset exists, is licensed, imported, wired, or runtime-tested.

## 3. Large ideation libraries

The 1,000-entry visual and audio libraries and their ranked audits are not treated as redundant solely because they are large. The priority indexes explicitly frame the banks as prompt inventories, not statistically validated rankings or proven retention mechanics.

**Disposition:** preserve source inventories and ranking methodology until entry-level overlap, provenance, unique candidate value, and downstream production links are checked. Avoid generating more raw volume in these workstreams until the existing candidates are scored against current game requirements and tested.

## 4. High-priority unresolved checks

1. Compare the four 1,000-entry banks and ranked audits at entry level; detect exact duplicates, near duplicates, unsupported claims and missing source provenance.
2. Crosswalk retention event fields across the atlas, ledger, data pack, data dictionary, and API/runtime contracts.
3. Reconcile competitor rows across the Top 50 database, ten historical batches and dated refreshes; preserve source dates and sample boundaries.
4. Map each animation brief to a requirement, state owner, rig/clip dependency, asset ID, rights record, import status, runtime caller and QA evidence.
5. Scan all canonical-root and mirror Markdown for wiki links, aliases, heading anchors, block references, Markdown links, embeds and attachment paths.
6. Complete per-file disposition and metadata validation for all 596 canonical-root Markdown documents and 319 nested mirror Markdown documents.
7. Obtain a live Obsidian export/inventory before certifying plugin state, canvases, ignored files, untracked attachments, local settings or device sync.

## 5. Non-actions and authority limits

- No files were deleted, renamed, or moved in this comparison.
- No project requirements, owner decisions, approval states, gameplay mechanics or source contracts were changed.
- No private player telemetry, runtime performance, Studio import, playtest, monetization, publishing or deployment was asserted.
- No direct live Obsidian application state was inspected. GitHub `main` is the verified repository snapshot, not a live-app sync receipt.
- This is a bounded first comparison, not full-corpus closure.

## 6. Related records

- [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Triage and Purposeful Legacy Disposition Register 2026-12-27]]
- [[Development Intelligence/Pure Obsidian Vault Intelligence Memory Operating System and Research Standards]]
- [[Development Intelligence/Deep Research - Portfolio Intelligence Memory and Ruined Season Product Audit 2026-12-27]]
- [[Architecture/Pure Obsidian Vault Intelligence Memory Vault-Wide Review Workboard]]
- [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]]


## 7. Compatibility-path audit — animation, competitor and productization (27 December 2026)

A second bounded audit verified 19 legacy-named paths that are already explicit compatibility stubs. They preserve inbound Obsidian links and route readers to substantive current records. They are not content duplicates to delete.

| Legacy compatibility path | Substantive destination |
|---|---|
| `Research/2026-12-26 AFTERLIFE Animation Clip-Family Variants and Blend Compatibility Guide` | `Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Animation Clip-Family Variants and Blend Compatibility Guide` |
| `Research/2026-12-26 AFTERLIFE Animation Contact Choreography Atlas` | `Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Animation Contact Choreography Atlas` |
| `Research/2026-12-26 AFTERLIFE Animation Failure-State and Interruption Atlas` | `Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Animation Failure-State and Interruption Atlas` |
| `Research/2026-12-26 AFTERLIFE Animation Framing and Screen-Readability Review Standard` | `Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Animation Framing and Screen-Readability Review Standard` |
| `Research/2026-12-26 AFTERLIFE Animation Layering Priority and Interruption Design Standard` | `Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Animation Layering Priority and Interruption Design Standard` |
| `Research/2026-12-26 AFTERLIFE Animation Performance LOD and Crowd Readability Plan` | `Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Animation Performance LOD and Crowd Readability Plan` |
| `Research/2026-12-26 AFTERLIFE Animation Polish Pass and Secondary Motion Standards` | `Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Animation Polish Pass and Secondary Motion Standards` |
| `Research/2026-12-26 AFTERLIFE Animation QA Capture Protocol and Scenario Matrix` | `Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Animation QA Capture Protocol and Scenario Matrix` |
| `Research/2026-12-26 AFTERLIFE Animation Timing Rhythm and Transition Design Guide` | `Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Animation Timing Rhythm and Transition Design Guide` |
| `Research/2026-12-26 AFTERLIFE Competitor Shop and Monetization Pattern Audit Batch 2` | `Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Competitor Shop and Monetization Pattern Audit Batch 2` |
| `Research/2026-12-26 AFTERLIFE Competitor Update Cadence and Creator Evidence Refresh` | `Research/2026-12-26 Pure Obsidian Vault Intelligence Memory Competitor Update Cadence and Creator Evidence Refresh` |
| `Research/2026-12-26 AFTERLIFE Animation Asset Registry and Naming Standard` | `Games/Project 001 - Ruined Season/Production/Animation/Animation Asset Registry and Naming Standard` |
| `Research/2026-12-26 AFTERLIFE Animation Production Wave 2` | `Research/2026-12-26 Ruined Season Animation Production Wave 2` |
| `Research/2026-12-26 AFTERLIFE Animation Storyboard Deck Six High-Impact Sequences` | `Research/2026-12-26 Ruined Season Animation Storyboard Deck Six High-Impact Sequences` |
| `Research/2026-12-26 AFTERLIFE Environmental Animation Cue Library Shelter Storm and Map Atmosphere` | `Research/2026-12-26 Ruined Season Environmental Animation Cue Library Shelter Storm and Map Atmosphere` |
| `Research/2026-12-26 AFTERLIFE Signature Animation Moments and Reusable Clip Catalog` | `Research/2026-12-26 Ruined Season Signature Animation Moments and Reusable Clip Catalog` |
| `Research/2026-12-26 AFTERLIFE Visual Audio Retention Deep Research Delta` | `Research/2026-12-26 Ruined Season Visual Audio Retention Deep Research Delta` |
| `Research/2026-12-26 AFTERLIFE Visual Audio and Retention Decision-Grade Deep Dive` | `Research/2026-12-26 Ruined Season Visual Audio and Retention Decision-Grade Deep Dive` |
| `Products/2026-12-26 AFTERLIFE Productization Wave 2 Visual Audio Concept Briefs` | `Products/2026-12-26 Ruined Season Productization Wave 2 Visual Audio Concept Briefs` |

**Disposition:** keep all 19 stubs until inbound links, attachments and external references are inventoried and the live vault confirms alias behavior. The target documents are the content authorities; stub paths are navigation compatibility records.

## 8. Manifest and asset inventory checks

The canonical-root tracked tree currently contains six YAML files: five map manifests and one shared catalog. Each map manifest and the shared catalog explicitly declares `design-only` / `runtimeReady: false`; map/catalog versions, geometry, numeric tuning, quantities, asset rights and other required values remain unresolved.

A section-scoped static identifier scan of the visible definition arrays found no repeated IDs within these checked lists:
- Shared catalog: `sharedItems` (11), `mapSpecificItems` (9), `buildables` (16), `recipes` (14), `resourceFamilies` (3), `additionalItemDefinitions` (12), `additionalRecipeDefinitions` (6), `controllerArchetypes` (5).
- Five map manifests: `resources` (17 total), `threatAbilities` (21 total), and `fallbackPaths` (11 total).

This is a scoped text/section scan, **not** a complete YAML parse or schema validation. It does not prove cross-section reference resolution, required objective graph uniqueness, field types, schema conformance or runtime consumption. A naïve global scan produces false duplicate alarms because identifiers legitimately recur as references (e.g. objective IDs inside fallback paths and region IDs inside source-region references). Do not repair those as if they were duplicate definitions.

The tracked tree contains 38 SVG concept-source files. The Project 001 animation asset registry records that 13 Markdown pack notes reference all 38 SVG filenames exactly once, with no missing or unreferenced filenames. This verifies filename/path linkage only; it does not prove semantic quality, rights clearance, rigging, import, runtime use or binary asset completion. The tracked tree has no binary production animation, model, audio or video assets. Local-only attachments remain unverified.

## 9. Revised disposition and validation priorities

1. Preserve the 19 verified compatibility stubs; verify inbound references and live Obsidian behavior before any retirement.
2. Complete actual YAML parsing/schema validation and cross-reference validation for all six YAML files; add tests for definition-vs-reference semantics.
3. Build a requirement-to-SVG/pack-note-to-asset-registry-to-runtime-caller traceability table; distinguish concept SVGs from finished assets.
4. Compare all 38 SVGs semantically and visually against the five approved map identities, accessibility rules and art-direction decision status; OD-061 remains pending.
5. Keep all six YAML files design-only until missing values, source contracts, approvals and implementation verification are complete.



## 10. Six-bank ideation provenance and competitor coverage

A document-level inventory confirmed six separate 1,000-entry banks: generic Roblox audio and visual prompt banks; distinct production-oriented audio and visual concept banks; and Ruined Season-specific audio and visual banks. Two separate 1,000-entry editorial audits cite the generic Roblox banks as their source inventory. The Ruined Season-specific banks should not be described as the material scored by those audits without a row-level mapping.

The six banks contain 6,000 entries in aggregate, but this is not a unique-concept count. The audits add 2,000 scoring records, not 2,000 additional concepts. Their scores are explicitly editorial heuristics, not measured preference or retention effects.

The inventory, provenance, scope, consolidation protocol and next deliverables are recorded in [[Development Intelligence/Ideation Corpus Provenance and Consolidation Plan 2026-12-27]]. Preserve all banks until entry-level exact/near-duplicate comparison is complete; no rows were merged or deleted.

Competitor research has a similar layering boundary: the Top 50 database is a baseline and collection schema, ten title audit batches cover 50 positions / 44 distinct experiences, while update cadence, creator discovery and shop audit documents cover selected samples. The Top 50 file explicitly says it is not proof of full product-by-product catalog, update or creator coverage. Keep these records separate and reconcile source dates and sampling scope.



## 11. Competitor batch coverage count correction

All ten archived title batches (Research/73–82) were fetched and their title headings parsed: 50 title sections, seven repeated/cross-reference entries, 43 normalized distinct experience names. The prior statement in the competitor refresh saying 44 distinct experiences was incorrect and is corrected. The Top 50 database itself is a baseline/collection schema and explicitly does not claim complete shop/update/creator capture for every title.


## 12. Mirror comparison language correction

The 354/357 result is a raw blob-hash difference count. It must not be described as 354 proven semantic content divergences. The historical mirror is byte-divergent and not an identical backup; semantic differences remain unclassified pending normalized comparison. This wording supersedes any stronger interpretation in earlier summaries.


## Current art-authority correction — 27 December 2026

The earlier SVG review instruction marked OD-061 pending. That status is superseded by the owner's approval and the completed migration. The governing visual authority is now [[Art/Ruined Season Art Direction Bible]]. Future SVG and asset review must use that Bible's five-map/two-pillar direction, while retaining per-asset rights, accessibility, gameplay-readability and production acceptance gates. OD-061 is Approved; current owner register status is 0 Pending / 64 Approved / 0 Rejected.


## Current structural refresh — Wave 134 (27 December 2026)

Latest complete recursive GitHub tree: `e5f9ed3d27548df651b8d847384437fe1f118d62`, 1,145 entries / 1,069 blobs, not truncated.

| Measure | Current verified value |
|---|---:|
| Canonical-root files | 712 |
| Canonical-root Markdown | 605 |
| Canonical-root non-Markdown | 107 |
| Historical mirror files | 357 |
| Historical mirror Markdown | 319 |
| Historical mirror non-Markdown | 38 |
| Total Markdown | 924 |
| Total non-Markdown | 145 |
| Complete tracked file inventory rows (excluding its own file) | 1,068 |
| Canonical-root Markdown directories with direct README/index | 42 / 42 |

Mirror hash refresh: all 357 mirror files have same-relative-path root counterparts; only 3 are raw-byte identical and 354 differ. All 319 Markdown pairs differ at raw blob hash level. Of 38 SVG pairs, 3 match and 35 differ. These are byte-level comparisons only; normalized text, visual, semantic, rights, link, attachment and live-vault dependency review remains open.

Current disposition ledgers:
- Markdown: 924 rows, 229 `REVIEWED_BOUNDED`, 695 `NOT_REVIEWED`.
- Non-Markdown: 144 rows (the ledger excludes itself), 30 `REVIEWED_BOUNDED`, 38 `REVIEWED_PATH_REFERENCE_ONLY`, 3 `REVIEWED_HASH_ONLY`, 73 `NOT_REVIEWED`.
- Inventory: 1,068 tracked rows, excluding itself.

Owner decision state: the final repository-owner register commit `fe043ed289061c72db05f0d3275eed66f3290dfb` records 0 Pending / 64 Approved / 0 Rejected. OD-060/061/062 are approved; the earlier 62/2 count is a historical review-time snapshot. This approval state does not imply implementation.

Runtime source review: all 21 runtime Lua/Luau modules were bounded-reviewed; 36 prototype modules remain not runtime integrated. The confirmed P0 blockers remain the 8-player admission rule versus the approved 2-player minimum, two-map allowlists versus the five-map scope, incomplete MatchPlace gameplay composition, profile lease fencing and durable outcome/reward/return ownership. No code or tests were changed.

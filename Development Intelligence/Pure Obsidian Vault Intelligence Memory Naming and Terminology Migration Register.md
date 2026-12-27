# Pure Obsidian Vault Intelligence Memory — Naming and Terminology Migration Register

**Status:** Owner-directed naming migration; canonical content remains in the Obsidian vault.  
**Base:** `enginejank-arch/obsidian-afterlife` · `main` · `a085dcbc9dc38167767738295c89bf48933d79a6`  
**Scope:** Current-facing Project 001 documentation and reusable/general research labels.  
**Preservation rule:** Former paths remain as compatibility stubs; source history retains the previous document content.

## 1. Canonical naming rules

- **Ruined Season** is the current name for Project 001 and all project-specific design, product, asset, architecture, API inventory, research translation and V1 preparation records.
- **Pure Obsidian Vault Intelligence Memory** is the umbrella name for reusable systems, general-purpose code knowledge, shared tools, research methods, evidence, standards, experiments and cross-project learning.
- The existing `Development Intelligence/` directory remains the physical organization path. It is not a competing brand or authority.
- The Obsidian vault remains the single source of truth. The `obsidian-afterlife` GitHub repository name remains the configured synchronization/repository identity and is not renamed here.

## 2. Migration inventory

- 107 clearly game-scoped canonical records were moved to **Ruined Season** filenames and had their current-facing project-name references updated.
- 28 reusable/general research and vault-intelligence records were moved to **Pure Obsidian Vault Intelligence Memory** filenames.
- Each of the 135 former file paths remains as a lightweight Obsidian compatibility stub pointing to its canonical renamed file.
- Current portfolio, research, shared-systems and product navigation pages were updated to the new naming model.
- Two vault-governance records were additionally moved into Pure Obsidian Vault Intelligence Memory: the canonicalization/lifecycle register and the dated vault index-coverage/integrity audit. Their former root paths remain compatibility stubs.
- The legacy duplicate `00_-_Vault_Home.md` now points to the canonical `00 - Vault Home.md`.

## 3. Preserved historical and compatibility references

The following are intentional and must not be changed by a blind replacement:

- The nested `obsidian-afterlife/` mirror and its 357 historical paths.
- `Research/Legacy Source Archive/` notes 49–100, plus their archive indexes and evidence provenance.
- The former `Games/Project 001 - AFTERLIFE/` path and its historical/compatibility pages.
- The historical game source repository `enginejank-arch/Afterlife` and its old URLs/commit provenance.
- Persistent Roblox DataStore namespaces: `AFTERLIFE_PlayerProfiles_v1`, `AFTERLIFE_RoleHistory_v1`, and `AFTERLIFE_MatchTransfers_v1`. These are durable storage identifiers; changing them requires a separate staged data migration.
- `AfterlifeMaps` fallback in `MapLoader.lua`, retained until existing Studio assets are inspected and migrated to `RuinedSeasonMaps`.
- Prototype import-origin paths such as `Code/Audio/AFTERLIFEAudioController.lua` and `AFTERLIFE_SoundDesignCatalog.lua`.
- Third-party product names, licenses, source citations and unrelated external identifiers.

## 4. Ambiguous or intentionally deferred records

- `Art/AFTERLIFE Shared Material Surface and Damage-State Library.md` combines reusable material standards with Forgotten Valley/Hollow Forest-specific palettes. Its category is mixed, so its old path/title is retained pending a clear owner classification.
- `Research/2026-12-26 Player Retention Data and AFTERLIFE Instrumentation Plan.md` is an earlier provenance synthesis, not the active measurement authority; retained.
- `2026-12-26 AFTERLIFE Current Continuation Checkpoint — Source and Vault Reconciliation.md` and its underscore-named duplicate are mixed source/vault checkpoints, so their category remains ambiguous and they are preserved unchanged.
- `Research/2026-12-26 AFTERLIFE Animation Asset Registry and Naming Standard.md` and `Research/2026-12-26 Eight-Year Trend Synthesis and AFTERLIFE Design Translation.md` are existing compatibility redirects; retained.
- `Design/Client/Implementation/AFTERLIFEClientUI/README.md` is a historical source-pack handoff. It does not identify a live module or authorize a runtime rename; retained.
- Root-level AFTERLIFE alias/snapshot files and old project landing/index files remain historical compatibility entries.

## 5. Behavior and implementation boundary

No gameplay logic, Lua/Luau source, API behavior, data formats, dependency graph, persistent keys, configuration values, project file mappings, external repository, asset IDs, or runtime functionality were changed by this terminology pass. Current Rojo project names and service folder names were already Ruined Season-aligned.

This migration changes documentation and canonical vault paths only. Existing owner decisions remain at their prior statuses; no proposal was converted into an approval.

## 6. Validation record

**Latest migration content commit:** [`a20b3ca1590462dfd8a46906c6bbf588e1a594c2`](https://github.com/enginejank-arch/obsidian-afterlife/commit/a20b3ca1590462dfd8a46906c6bbf588e1a594c2). **Validated tree after the two governance-record moves:** `d548736a32f759200ab44efe8b1e295c4d01c840`.

- Reconciled **135** old-path/new-path pairs: **107 Ruined Season** and **28 Pure Obsidian Vault Intelligence Memory**. Every old path and every canonical destination exists in the staged tree.
- The previous paths are retained as compatibility stubs, each pointing to its canonical destination. No renamed source note was deleted.
- The two additional vault-governance migrations are also verified: both old paths and both new paths exist; old paths are stubs pointing to the current canonical documents.
- Revalidated the final 14 Architecture destinations and their headings; no repository-slug or former-title corruption was found.
- Compared all **69** files under `Games/Project 001 - Ruined Season/Source Code/` against the pre-migration main tree: **0 path additions, 0 removals, 0 blob changes**.
- Parsed `default.project.json`, `match.project.json`, and `prototypes/catalog.json`: all three are valid JSON.
- The content-only source boundary means no Luau runtime behavior changed. No Roblox Studio, runtime, multiplayer session, or live playtest was run. A Studio build was not available through this repository-only workflow.
- Final repository inventory: **1,015 tracked paths** (879 Markdown, 76 SVG, 60 other), including the unchanged 357-file nested mirror.
- Path-level compatibility was verified for all 135 migrated pairs. This is not a claim of a complete semantic review of every remaining historical note or a full backlink audit of every root document.

## 7. Remaining review items

- `Art/AFTERLIFE Shared Material Surface and Damage-State Library.md` remains unchanged because it mixes cross-project reusable material standards with Ruined Season-specific map palettes. Assign its ownership explicitly before renaming.
- Root-level legacy title aliases and underscore-era snapshots, the former `Games/Project 001 - AFTERLIFE/` path, `Research/Legacy Source Archive/` notes 49–100, the nested 357-file mirror, old prototype import paths and the dated prior instrumentation synthesis remain intentional historical/provenance material.
- `AFTERLIFE_PlayerProfiles_v1`, `AFTERLIFE_RoleHistory_v1`, `AFTERLIFE_MatchTransfers_v1`, and the `AfterlifeMaps` Studio fallback remain compatibility identifiers. Renaming them would require a separate data/asset migration, not a terminology-only pass.
- The historical source repository `enginejank-arch/Afterlife` and the sync repository slug `enginejank-arch/obsidian-afterlife` remain unchanged.


## Wave 39 — API and architecture title migration follow-through — 27 December 2026

- Updated **29 canonical API contract/addendum titles** from AFTERLIFE to Ruined Season. RoleHistoryStore had already been retitled in the earlier OD-060 correction. The remaining canonical API titles were already Ruined Season or neutral service titles.
- Updated 12 current Project 001 architecture/design/research titles that still used AFTERLIFE: HUD System Design (marked Historical Proposal), Map Manifest and Objective Graph Design, Deep Trend Intelligence Addendum, MatchPlace Composition/Lifecycle/Reward Ownership, Gameplay Transaction Ownership/Idempotency, Match Gameplay Integration/Readiness, Roblox Platform Services/Production Architecture, P0-B Role History, P0-G MatchService, P0 Lobby/Map Vote/Config, Inventory/Progression/Economy, and P1 Monetization/Analytics/Privacy/Operations.
- Updated current project-name wording in the trend, HUD, inventory/economy and monetization docs. Repaired HUD navigation to the current Ruined Season HUD/UI authorities. Reclassified the two-map manifest as a documented proposal rather than an approved concept.
- Preserved compatibility stubs, historical source/repository provenance and persistent AFTERLIFE DataStore names. The mixed-scope Art shared material library remains deliberately deferred under section 4; its temporary move was reverted in Wave 38.
- No runtime code, API signatures, project IDs, data stores or gameplay policy changed.


## Wave 42 — architecture reconciliation title and identifier normalization — 27 December 2026

- Normalized **19 additional current Project 001 architecture/P0/P1/P2 reconciliation titles** from AFTERLIFE to Ruined Season, including reward/profile, transfer, gameplay transaction, client/accessibility, map/catalog, combat/escape, match results/return and visual/audio production records.
- Updated current project-name wording in two reconciliation documents and corrected current map-catalog cross-links to the Ruined Season canonical handoff and research crosswalk.
- Renamed the proposed client remote folder from `AfterlifeRemotes` to `RuinedSeasonRemotes`; this is a design proposal, not a created runtime folder.
- Preserved historical import repository references, DataStore names (`AFTERLIFE_PlayerProfiles_v1`, `AFTERLIFE_RoleHistory_v1`, `AFTERLIFE_MatchTransfers_v1`) and the current source `ServerStorage/AfterlifeMaps` compatibility path. These require a separate migration plan, not a text-only rename.
- No runtime code, API signature, DataStore key, map folder or deployment configuration changed.


## Wave 43 — animation registry prefix and visual prototype labels

- Corrected the Animation Asset Registry token table: the fixed current project prefix is `RS`, consistent with its `RS_<ROLE>_<SUBJECT>_<ACTION>_<VARIANT>_<REV>` key pattern. The former `AL` entry was internally inconsistent.
- Updated the current Cross-Platform Trend and Retention Evidence Refresh title and project-specific body references to Ruined Season.
- Updated the three SVG concept-source title labels that still said AFTERLIFE to Ruined Season.
- Preserved all 38 legacy `AF_V_ANIM_*.svg` source filenames. They are concept-source filenames, not runtime animation IDs. New authored keys should use RS_; no automatic file/key mapping, asset ID, upload or integration is implied.
- No runtime animation asset or gameplay authority was created.


## OD-062 cross-reference — mixed-scope material library

OD-062 is approved. The former mixed-scope source is retained at its original path as a compatibility/provenance index, while reusable standards live at [[Shared Systems/Material Surface and Damage-State Standards]] and Ruined Season-specific assignments live at [[Art/Ruined Season Material Palette and Damage-State Mapping]]. The complete original source is preserved in [[Art/Archive/AFTERLIFE Shared Material Surface and Damage-State Library - Original Mixed-Scope Snapshot]]. Do not collapse the split or rewrite historical provenance.


## OD-062 completed classification — 27 December 2026

The owner approved the material-library split. The shared standards and Ruined Season-specific mapping are separate canonical records; the original mixed-scope file remains as a migration index and its original content is preserved in an archive snapshot. This supersedes earlier pending classification notes.

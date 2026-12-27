# Portfolio Organization and Migration Workboard

**Authority:** Obsidian vault.  
**Operating mode:** one canonical editor with parallel research/review workstreams; no competing writers.  
**Status:** active migration. Completion is not claimed.

## Non-negotiable rules
1. Vault is the single source of truth for all portfolio knowledge, requirements, decisions, canonical project source code, research, assets and history.
2. GitHub is the designated sync/version-control channel for the vault. Verify the correct repository/branch and resulting commit; do not treat a separate project repository as an authority.
3. Never delete ideas, rejected decisions, historical evidence, source code or assets merely to make the structure cleaner.
4. Keep Ruined Season-specific material inside its project boundary. Promote only classified lessons to Development Intelligence.
5. Do not globally replace names or rename paths until references, code identifiers, manifests, sync configuration and backlinks are checked.
6. Preserve the original content when migrating. Use compatibility links/stubs where path changes would otherwise break navigation.
7. Report repository-sync proof separately from direct access to the local Obsidian application. A successful canonical vault GitHub update proves delivery to the configured GitHub target, not inspection of untracked local-only content.

## Workstream plan
| ID | Workstream | Scope | Completion gate |
|---|---|---|---|
| ORG-01 | Authority and snapshot reconciliation | Root vs nested snapshot, aliases, hidden/native content inventory | Canonical root documented; no silent loss |
| ORG-02 | Identity migration | Ruined Season title, old Afterlife provenance, path/link and internal identifier audit | Current references use exact official title; history preserved |
| ORG-03 | Code restoration | All runtime/prototype source and metadata in vault | File counts, paths and hashes reconcile to imported baseline |
| ORG-04 | Development Intelligence | Decisions, lessons, reusable code/patterns, future ideas | Registries and transferability rules in place |
| ORG-05 | Game isolation | Project-specific requirements, design, architecture, assets and code | No game-specific requirement appears as portfolio default |
| ORG-06 | Research and evidence | Design, engineering, platform, market, production, operations | Findings carry source, date, confidence and limits |
| ORG-07 | Structural cleanup | Duplicates, naming, indexes, links, aliases and templates | Full root scan and targeted validation pass |
| ORG-08 | Validation and sync | Markdown links, attachments, code tree, sync target | Correct GitHub vault branch updated and commit verified |

## Current execution plan
### Phase A — Protect and map
- Snapshot current canonical Git tree and commit before edits.
- Inventory all tracked and untracked vault content where accessible.
- Compare root-level canonical content with nested mirror using hashes.
- Record conflicts; do not infer that root or nested content is safe to delete.

### Phase B — Restore source and correct authority
- [x] Place the complete Ruined Season source snapshot under Games/Project 001 - Ruined Season/Source Code/.
- [x] Keep runtime source and prototype source separate.
- [x] Mark prototypes as non-runtime until a documented promotion gate is met.
- [x] Make the vault source folder canonical; any external code repository becomes a derived export/sync target.
- [x] Verify all 57 Lua/Luau blob hashes and three JSON metadata hashes against source commit c3ead1ce57277879550c4d96e1f05c16aef8cee3.
- [x] Preserve the original README and create a 60-row import manifest.

### Phase C — Establish Development Intelligence
- Maintain accepted/denied decision records.
- Extract lessons with provenance and transferability.
- Promote shared systems only after a second-project use case, contract and adoption gate.
- Separate future game opportunities from Ruined Season's current roadmap.

### Phase D — Rename and reorganize safely
- Normalize current title to **Ruined Season**.
- Retain Afterlife only in historical provenance, original commit/path references and migration notes.
- Audit every wikilink, Markdown link, embed, YAML/JSON manifest, script/module identifier and external automation before renaming paths or identifiers.
- Preserve old links through aliases/compatibility pages until validation passes.

### Phase E — Deep project review
- Run the workstreams in [[Development Intelligence/Deep Research - Ruined Season Project Audit]].
- Record findings as observed, proposed, accepted, denied or unknown.
- Update only canonical authority documents; update dependent indexes after the source document.

### Phase F — Validate and sync
- Verify source file counts, hashes and folder structure.
- Run full wiki-link/Markdown-link and embed checks across the canonical root.
- Validate JSON/YAML syntax and source mapping consistency.
- Verify all updated documents are on the intended vault GitHub branch and inspect the resulting commit/tree.
- Record local Obsidian sync as verified only when direct evidence is available.

## Status log
| Date | Work | Result |
|---|---|---|
| 2026-12-26 | Initial authority and source inventory | Vault has 726 tracked files / 650 Markdown / 76 SVG at baseline; nested mirror divergence remains unresolved |
| 2026-12-26 | Source snapshot import | 57/57 Lua/Luau files and 3/3 JSON metadata files hash-matched; source README preserved; import manifest recorded. Complete for this snapshot. |
| 2026-12-26 | Development Intelligence structure | Initial index, decision ledger, lessons library and opportunity bank created |


## Latest owner-directed execution update — 2026-12-26

### Authority and mirror reconciliation
- **Canonical authority:** the Obsidian vault. The owner confirmed that the correct GitHub vault update proves delivery through the agreed synchronization path. The vault repository's root-level `main` tree is the designated synchronized representation for this work.
- **Current repository tree snapshot before this update:** `c1b420d6613add4c50a412f00d2344acd19b293a`; 808 tracked files total.
- Root-level representation: 451 files (353 Markdown, 38 SVG and 60 other files).
- Nested `obsidian-afterlife/` snapshot: 357 files.
- Every nested path has a root-level counterpart; 357 path pairs total. Raw blob hashes: 3 identical and 354 different.
- The nested snapshot is retained as non-authoritative historical mirror pending normalized comparison and an archive/cleanup decision. No file from it was deleted or overwritten.
- Local-only Obsidian settings, untracked attachments, canvases or plugin configuration are not inspected by GitHub tree access and remain outside this evidence.

### Completed in this execution
- **Code restoration:** 57/57 Lua/Luau source files and 3/3 JSON metadata files imported; original README saved; original blob hashes recorded.
- **Code identity migration:** runtime/prototype headers, runtime instance names, attributes, remotes, runtime locks, Rojo project mappings and prototype filenames now use Ruined Season naming. The current code hash manifest is recorded in [[Games/Project 001 - Ruined Season/Source Code/Import Manifest]].
- **Compatibility preservation:** the persistent keys `AFTERLIFE_PlayerProfiles_v1`, `AFTERLIFE_RoleHistory_v1` and `AFTERLIFE_MatchTransfers_v1` were not renamed. The map loader prefers `RuinedSeasonMaps` and temporarily falls back to `AfterlifeMaps`.
- **Current navigation:** Project 001 now has a canonical Ruined Season landing page, specification index, adoption register, decision/risk index, source-code authority page and implementation traceability matrix. Former project paths are compatibility links and previous landing/index pages are preserved.
- **Development Intelligence:** portfolio home, accepted/denied decision structure, lessons/transferability library, future-game opportunity bank and migration workboard are in place. Four explicit owner decisions and fifteen initial evidence-linked lessons are recorded; no project proposal was promoted to an owner-approved design decision.
- **Master rules:** one additive section was appended once. Existing preceding content was preserved.
- **Deep research:** the static code audit covers all 21 runtime modules; current Roblox Creator Hub guidance refreshed for security, data stores, teleport, receipts, matchmaking, discovery, retention and performance.

### Workstream status

| ID | Current status | Remaining gate |
|---|---|---|
| ORG-01 | Partially complete | Finish 357-file normalized root/mirror comparison; preserve all divergent content until reviewed; no deletion yet |
| ORG-02 | Substantially complete for current navigation and code identifiers | Triage current/active subject documents and historical research names; keep persistent identifiers and provenance intact |
| ORG-03 | Complete for the imported 57-file/3-JSON source snapshot and naming pass | Luau syntax, lint, unit tests, Studio and runtime verification remain unperformed |
| ORG-04 | Foundation complete; curation ongoing | Extract additional accepted and denied decisions from canonical project records without inferring approval; review code patterns before shared-system promotion |
| ORG-05 | Project area established | Continue relocating or linking subject-domain material without breaking established backlinks; no game-specific requirements to portfolio defaults |
| ORG-06 | Static engineering/platform wave complete; broader review ongoing | Complete design, asset, research corpus, operations and release workstreams; refresh external research before time-sensitive decisions |
| ORG-07 | Partially complete | Full root link/alias/embed/frontmatter/asset scan and normalized mirror reconciliation |
| ORG-08 | Repository sync path confirmed by owner; targeted checks only | Run full link validation against a stable root tree and keep untracked local-vault inventory separate |

### Deep-review priorities (ordered)
1. Compose and verify the MatchPlace runtime graph before adding more game systems.
2. Resolve MatchBackend / MatchRecordRepository durable writer ownership without dual writers.
3. Add per-acquisition profile lease fencing and per-user ordered persistence.
4. Design immutable match results and durable disconnected-player reward delivery.
5. Add VoteId/generation protection to map voting.
6. Implement trusted objective/world interaction adapters.
7. Author maps/manifests and core gameplay runtime systems.
8. Implement client/shared runtime and accessibility.
9. Complete analytics, operations, privacy, release and rollback gates.

### Explicitly not claimed
No Luau parser/linter, automated tests, Roblox Studio session, published-place inspection, live multiplayer test, asset import, live telemetry review, monetization setup, deployment or release was performed. Current source is statically inspected and committed in the vault only.


### Final verification snapshot — 2026-12-26

**Vault GitHub main head inspected:** `9d594278439859298fc112b21a2cdcf85a0f10d9` (before this workboard status update).

| Check | Result |
|---|---|
| Tracked vault tree | 809 files: 673 Markdown, 76 SVG, 60 other |
| Root-level canonical representation | 452 files: 354 Markdown, 38 SVG, 60 other |
| Nested historical mirror | 357 files |
| Root/nested path pairs | 357; all nested paths have root counterparts |
| Raw blob comparison | 3 exact matches, 354 different; full line-ending-normalized comparison not yet run |
| Ruined Season source folder | 69 files: 57 Lua/Luau, 3 JSON and 9 documentation/support files |
| Runtime / prototypes | 21 runtime files; 36 prototype modules |
| Current source manifest | 60 current code/JSON rows; 0 missing paths; 0 hash mismatches against the root Git tree |
| Project JSON / prototype catalog | All three JSON files parse successfully; mapping names match Ruined Season |
| Master rule amendment | Exactly one additive section present |
| Current navigation spot check | 19 core pages checked; 0 broken wikilink targets in that sample |

The 19-page check is a targeted navigation sample, not a full-vault scan. The root/nested pair comparison is based on raw blob hashes; normalized content reconciliation is still required before any archival or deletion decision.

**Current identity note:** Ruined Season is the current game title. Persistent DataStore names and the map-template fallback are intentionally preserved for data/asset compatibility. Full runtime verification remains open.

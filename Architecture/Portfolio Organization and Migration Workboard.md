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

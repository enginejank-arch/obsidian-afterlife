# Pure Obsidian Vault Intelligence Memory and Ruined Season Naming Policy

**Decision status:** Owner-directed and canonical  
**Effective date:** 2026-12-26  
**Current game name:** **Ruined Season**  
**Former name:** Afterlife (historical provenance only)  
**Portfolio knowledge authority:** **Pure Obsidian Vault Intelligence Memory**  
**Canonical authority:** the complete Obsidian vault

## 1. Official identity
Project 001 is officially named **Ruined Season**. The spelling “Ruin Season” is a prior naming error and must not be used as the current title. “Afterlife” is retained only where required to identify historical provenance, old commits, original artifacts, legacy identifiers or the migration itself.

Current-facing references to the game must use Ruined Season, including project dashboards, game indexes, design briefs, architecture records, source-code documentation, asset specifications and game-specific research.

## 2. Pure Obsidian Vault Intelligence Memory
Pure Obsidian Vault Intelligence Memory is the portfolio-wide learning and knowledge domain, organized in the `Development Intelligence/` vault folder for stable navigation. It contains:
- reusable code knowledge, modules, algorithms and implementation patterns;
- system architectures, service boundaries, API contracts and data models;
- gameplay, interaction, UX, UI and accessibility patterns;
- production pipelines, asset standards, art, animation, audio, VFX and tooling workflows;
- research, evidence, experiments, prototypes, failures and lessons;
- testing, QA, performance, release operations and automation;
- future game opportunities, templates and development workflows.

It is not a second game and does not inherit Ruined Season-specific requirements.

## 3. Authority boundaries
- The Obsidian vault is the single source of truth for portfolio rules, requirements, canonical project code, decisions, research, assets and history.
- GitHub is a synchronization/version-control channel for the vault and may host derived project exports. It is not a competing source of truth.
- Ruined Season project records own Ruined Season-specific design, architecture, implementation, assets, requirements, decisions and history.
- Pure Obsidian Vault Intelligence Memory owns portfolio-wide knowledge, reusable patterns, research methods, standards and lessons.
- Every future game owns its own requirements and implementation. It must explicitly adopt, adapt or decline relevant intelligence.

## 4. Provenance and transferability
Every promoted item records its origin project, vault path, source version/commit, date, evidence and constraints where available.

Use one of four classifications:
1. **Directly reusable** — portable with minimal change, subject to compatibility review.
2. **Adaptable pattern** — the principle transfers but implementation must change.
3. **Project-specific case study** — useful for learning, not a shared drop-in solution.
4. **Not transferable without redesign** — depends on Ruined Season assumptions and must not be reused as-is.

Preserve original artifacts and licensing/attribution constraints. Prototype status and knowledge value are separate from production readiness.

## 5. Project and intelligence authority
- Ruined Season-specific requirements stay in Ruined Season.
- Cross-project knowledge stays in Pure Obsidian Vault Intelligence Memory.
- A reusable candidate is not globally approved because it originated in Ruined Season.
- Promotion requires evidence, scope, constraints, ownership, versioning, a documented decision and a receiving-project adoption path.
- Future games are free to reject or replace inherited patterns.

## 6. Code authority and synchronization
Canonical executable source is stored in each game's Source Code folder inside the vault. Runtime source is separated from prototypes and experiments. External repositories may be used as import evidence or derived exports/sync targets; they must not silently override the vault. Imported snapshots retain their source commit/hash provenance.

## 7. Rename and migration rules
- Use **Ruined Season** for current game identity.
- Preserve Afterlife only for historical provenance, old commit/path references, legacy identifiers and the rename record.
- Do not blindly replace every occurrence of Afterlife. Distinguish current naming, historical evidence, old filenames, code identifiers, data-store keys, manifests, package/module names and external references.
- Before renaming paths or identifiers, audit wikilinks, Markdown links, embeds, build mappings, code references, automation and sync dependencies.
- Preserve all original content. Prefer reversible migration and compatibility links until validation passes.

## 8. Required workflow for future development
1. Read the relevant project dashboard, specification index and current decision authority.
2. Search Development Intelligence for related reusable code, systems, research, patterns and prior failures.
3. Check provenance, transferability, compatibility, security, performance, platform constraints and licensing.
4. Record adoption, adaptation, rejection or pending evaluation in the correct project and portfolio records.
5. Keep game-specific implementation and decisions inside that project.
6. Verify source changes, tests, runtime evidence, vault links and GitHub synchronization separately.

## 9. Canonical summary
**Current game:** Ruined Season  
**Former game name:** Afterlife (historical provenance only)  
**Portfolio knowledge domain:** Pure Obsidian Vault Intelligence Memory  
**Single source of truth:** Obsidian vault  
**GitHub role:** synchronization/version control and derived export channel  
**Core rule:** preserve everything useful, extract transferable knowledge with provenance, and never confuse a reusable lesson with a universally reusable implementation.


## 10. Runtime identity and data-compatibility exceptions

The current-facing Ruined Season runtime identifiers have been migrated in the canonical vault source. The original project name remains only in historical provenance and compatibility identifiers that must not be changed through blind text replacement.

### Persistent Roblox DataStore names retained
- `AFTERLIFE_PlayerProfiles_v1`
- `AFTERLIFE_RoleHistory_v1`
- `AFTERLIFE_MatchTransfers_v1`

These are persistent storage namespace identifiers, not the current game title. They remain in place until an explicit, staged data migration has been designed and validated. A future migration must include old-store read and validation, destination writes, idempotent progress markers, rollback, concurrency handling and evidence that no profile/history/transfer record is stranded.

### Temporary map-asset compatibility
The map loader now prefers `RuinedSeasonMaps` and temporarily falls back to `AfterlifeMaps` so existing Studio-place assets are not silently orphaned. Remove the fallback only after the actual place asset tree is inspected and migrated.

### Historical repository and path compatibility
- `enginejank-arch/Afterlife` is retained as the historical source-import repository and provenance reference. It is not a source-of-truth authority over the vault.
- `enginejank-arch/obsidian-afterlife` remains the configured vault synchronization repository name. Do not rename it without confirming and updating the live Obsidian Git/sync configuration.
- Former Project 001 paths remain compatibility redirects or historical source folders until backlink and alias checks justify archival.

These compatibility exceptions do not change the official current title: **Ruined Season**.


---

## 11. Superseding owner naming instruction — OD-072 (2026-12-28)

**Current game name:** **Ruin Season**. This is the latest explicit Project Owner instruction and supersedes the earlier current-title wording in this policy and DI-DEC-0002.

**Historical names:** Ruined Season is the superseded current title; Afterlife remains historical repository identity and provenance. Preserve old document titles, paths, commit references, source identifiers and persistent storage namespaces unless a separate compatibility-safe migration is approved.

Use Ruin Season in all new/current-facing documentation. Do not perform global text replacement or mass path renames. First audit Obsidian backlinks/embeds, GitHub paths, Rojo mappings, source references, Roblox assets, product metadata and persistent data identifiers. Record any migration separately with rollback and verification evidence.

**Authority:** Project Owner, explicit instruction in the 28 December 2026 Agent 02 execution conversation. **Status:** APPROVED. See [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]] and [[Games/Project 001 - Ruined Season/Ruin Season Canon Reconstruction and OD-001-072 Decision Crosswalk]].

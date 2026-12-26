# Official Project Rename and Development Intelligence Policy

**Decision status:** Owner-directed and canonical  
**Effective date:** 2026-12-26  
**Supersedes:** The former game identity "Afterlife" / "AFTERLIFE"  
**Canonical game name:** **Ruin Season**  
**Knowledge destination:** **Development Intelligence Vault** (the vault's reusable development-knowledge domain)

## 1. Official identity

Project 001 is officially named **Ruin Season**. All current and future references that identify the game itself must use Ruin Season, including project dashboards, game indexes, design briefs, architecture records, source-code documentation, asset specifications, research that is specifically about the game, and future development tasks.

The former name **Afterlife** is retained only where needed to identify historical provenance, legacy repository/path names, old commits, original artifacts, or the rename itself. It is not the current game title.

## 2. Separate the game from reusable intelligence

The former "Afterlife Core" concept is not a second game and is not a reason to keep reusable knowledge trapped inside the old game identity. Its reusable contents are to be curated into the **Development Intelligence Vault**.

The Development Intelligence Vault is the cross-project knowledge destination for:
- reusable code, modules, algorithms, snippets, and implementation patterns;
- system architectures, service boundaries, API contracts, data models, and security patterns;
- gameplay mechanics, interaction patterns, UX, UI, accessibility, and design systems;
- production pipelines, asset standards, art, animation, audio, VFX, and tooling workflows;
- research, evidence, technical evaluations, experiments, prototypes, failures, and lessons learned;
- testing strategies, QA checklists, performance practices, release operations, and automation;
- reusable prompts, templates, planning methods, and development workflows.

Do not blindly copy every artifact into a shared implementation library. Preserve the complete source artifact in its project record and promote useful knowledge into the intelligence domain with provenance and an explicit transferability classification.

## 3. Required provenance and transferability labels

Every promoted item must record its original source project/repository/path and, where available, commit or version.

Use one of these labels:
1. **Directly reusable** — can be reused with minimal or no change.
2. **Adaptable pattern** — the principle or structure transfers, but needs modification.
3. **Project-specific case study** — retained as a learning/example, not a shared drop-in solution.
4. **Not transferable without redesign** — depends on Ruin Season assumptions and must not be reused as-is.

Preserve original code and its license/attribution constraints. Do not imply a prototype is production-ready, tested, integrated, or approved unless evidence proves it. Keep implementation status separate from knowledge value.

## 4. Project and intelligence authority

- **Ruin Season project records** remain authoritative for Ruin Season-specific requirements, decisions, design, implementation status, assets, and history.
- **Development Intelligence Vault** is authoritative for cross-project reusable knowledge, patterns, reference implementations, research methods, and development standards.
- A reusable candidate is not globally approved merely because it originated in Ruin Season. Promotion requires review, documented constraints, ownership, versioning, and adoption by a future project.
- A future game must explicitly adopt, adapt, or decline relevant intelligence; it must not inherit Ruin Season-specific assumptions automatically.

## 5. Rename and migration rules

- Update canonical navigation, dashboards, project home pages, current task references, and new documents to say **Ruin Season**.
- Replace "Afterlife Core" as a current knowledge-domain label with **Development Intelligence Vault**.
- Retain "Afterlife" in historical provenance, old paths, old repository names, commit references, and compatibility aliases until a safe migration is verified.
- Do not perform blind global text replacement. Distinguish the old game name from historical references, unrelated terms, repository identifiers, and preserved evidence.
- Do not rename project folders, source repositories, branches, package/module identifiers, or every historical filename until backlinks, scripts, build references, sync behavior, and both vault copies have been audited.
- Preserve all original content. Reorganization must be additive and reversible until link/sync integrity is verified.

## 6. Required workflow for future development tasks

Before implementing a new feature or system:
1. Read the Ruin Season project dashboard and current specification/decision authority.
2. Search the Development Intelligence Vault for relevant reusable code, systems, research, patterns, and prior failures.
3. Evaluate provenance, transferability, compatibility, security, performance, platform constraints, and license.
4. Record whether the item is adopted, adapted, rejected, or still under evaluation.
5. Keep project-specific implementation and decisions in Ruin Season; update reusable intelligence only when the knowledge genuinely transfers.
6. Verify source changes, tests, runtime evidence, Obsidian links, and live-vault synchronization separately. Never claim a GitHub commit alone updated the live Obsidian vault.

## 7. Migration status and known boundary

This policy establishes the canonical naming and knowledge architecture. It does not claim that every historical document, filename, source-code identifier, GitHub repository name, or local Obsidian copy has already been physically renamed. The existing vault contains a nested mirror and unresolved live-vault-root/synchronization questions. Preserve both copies and all historical content until the owner-confirmed vault root and a complete link-safe migration plan are available.

## 8. Canonical summary

**Current game:** Ruin Season  
**Former game name:** Afterlife (historical provenance only)  
**Reusable knowledge domain:** Development Intelligence Vault  
**Project-specific authority:** Ruin Season project records  
**Cross-project authority:** Development Intelligence Vault  
**Core rule:** Preserve everything useful, extract transferable knowledge, retain provenance, and never confuse a reusable lesson with a universally reusable implementation.

# AFTERLIFE — Vault Canonicalization and Document Lifecycle Register

**Purpose:** govern the full 400+ file knowledge vault without losing source history, creating duplicate authorities or allowing old proposals to masquerade as current specifications.

## Authority layers

1. Portfolio charter, governance and owner-approved decisions.
2. Current game-specific or shared-system specification.
3. Versioned API/system contract.
4. Source repository for committed implementation.
5. Static audit and runtime evidence, each labelled by what it actually proves.
6. Research, proposals, historical notes and generated concept packs.

## Scope labels

- **Portfolio-wide:** applies to all games unless a project records an exception.
- **Shared-system candidate:** not a shared contract until promoted and versioned.
- **Project 001:** specific to the first AFTERLIFE game.
- **Historical:** preserved for provenance; not current authority.
- **Research/proposal:** evidence or ideas, not approval.
- **Prototype:** experimental code or asset brief, not production implementation.

## Canonical filing model

- Portfolio home, charter, dashboard, knowledge map and decision governance remain at the vault root.
- [[Games/README - Game Portfolio]] is the project registry.
- [[Games/Project 001 - AFTERLIFE/README - Project 001]] is the first game's home.
- Project 001 architecture and contracts remain in their established subject folders with explicit Project 001 scope to preserve existing path-qualified Obsidian links.
- Art, audio, client, products, code and generated assets retain subject-specific entry points, linked from the Project 001 specification index.
- [[Shared Systems/README - Shared Systems Registry]] is the only promotion registry for genuinely reusable cross-game systems.
- [[Research/00 - Deep Research Navigation]] and [[Research/00 - Research Library Index]] are the evidence navigation layer.
- [[Templates/Production Item Template]] is the starting point for new production records.

## Legacy documents

Five original `Untitled` source documents were renamed into descriptive files under [[Games/Project 001 - AFTERLIFE/Legacy/README - Legacy Source Documents]]. Their content is preserved byte-for-byte. The old paths now contain navigation stubs to keep older path-qualified links discoverable.

The early player-count proposals conflict (5–9 vs 8–12). Neither is silently selected. Resolve through the owner decision register before updating current specifications.

## Code deduplication

Vault-side Lua/Luau files duplicated the Project 001 prototype library. The duplicate copies were removed from the vault. The authoritative code locations are:
- [Runtime source](https://github.com/enginejank-arch/Afterlife/tree/main/src)
- [Prototype library](https://github.com/enginejank-arch/Afterlife/tree/main/prototypes)

The vault retains requirements, contracts, reviews and source links. A prototype is not runtime integration.

## Redundancy policy

- Keep one current canonical specification per subject.
- Keep dated audits/checkpoints as immutable evidence snapshots; link them from the current index rather than repeating their content.
- Keep competing proposals only when their disagreement is meaningful; label both and route the decision to the owner register.
- Keep generated asset briefs separate from actual imported asset files.
- Keep research separate from requirements and approval.
- Remove exact duplicate code copies and stale navigation, not useful historical context.
- Do not merge documents solely because titles are similar; compare scope, version, evidence and decisions first.

## Full-vault maintenance rule

Every future document must declare scope, status, canonical subject, owner/authority, date/version where relevant, dependencies and next action. New games must not inherit Project 001 assumptions by default. Every shared system must have a stable ID, versioned contract and per-game adoption record.

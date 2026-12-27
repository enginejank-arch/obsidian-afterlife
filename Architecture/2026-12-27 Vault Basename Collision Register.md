# Vault Basename Collision Register — 27 December 2026

**Snapshot:** `main` at `bd8960057dc9262d8dc0d8453eda94e471ecba26`  
**Scope:** canonical root-level tracked files only; nested historical mirror excluded.  
**Status:** inventory complete for this snapshot; collision cleanup deferred pending backlinks and compatibility review.

## Result

- Root-level files: 674.
- Distinct extensionless basenames: 660.
- Basename collision groups: 11.
- Files in collision groups: 25.
- These are filename collisions, not proof of duplicate content. Most are intentional legacy/compatibility paths or same-named documents in separate project scopes.
- Obsidian links to these subjects must be path-qualified. Do not rely on basename-only links while a collision exists.

## Collision inventory

| Basename | Paths | Required handling |
|---|---|---|
| `00 - Deep Research Navigation` | `Games/Project 001 - Ruined Season/Research/00 - Deep Research Navigation.md`<br>`Research/00 - Deep Research Navigation.md` | Path-qualified links required; preserve current and legacy paths until backlink audit. |
| `Adopted Shared Systems` | `Games/Project 001 - AFTERLIFE/Adopted Shared Systems.md`<br>`Games/Project 001 - Ruined Season/Adopted Shared Systems.md` | Path-qualified links required; preserve current and legacy paths until backlink audit. |
| `Decisions and Risks` | `Games/Project 001 - AFTERLIFE/Decisions and Risks.md`<br>`Games/Project 001 - Ruined Season/Decisions and Risks.md` | Path-qualified links required; preserve current and legacy paths until backlink audit. |
| `Project 001 - Current Specification Index` | `Games/Project 001 - AFTERLIFE/Project 001 - Current Specification Index.md`<br>`Games/Project 001 - Ruined Season/Project 001 - Current Specification Index.md` | Path-qualified links required; preserve current and legacy paths until backlink audit. |
| `README` | `Design/Client/Implementation/AFTERLIFEClientUI/README.md`<br>`Games/Project 001 - Ruined Season/Source Code/README.md` | Path-qualified links required; preserve current and legacy paths until backlink audit. |
| `README - Architecture` | `03 - Architecture/README - Architecture.md`<br>`Architecture/README - Architecture.md` | Path-qualified links required; preserve current and legacy paths until backlink audit. |
| `README - Legacy Source Documents` | `Games/Project 001 - AFTERLIFE/Legacy/README - Legacy Source Documents.md`<br>`Games/Project 001 - Ruined Season/Legacy/README - Legacy Source Documents.md` | Path-qualified links required; preserve current and legacy paths until backlink audit. |
| `README - Project 001` | `Games/Project 001 - AFTERLIFE/README - Project 001.md`<br>`Games/Project 001 - Ruined Season/README - Project 001.md` | Path-qualified links required; preserve current and legacy paths until backlink audit. |
| `Untitled` | `01 - Project Overview/Untitled.md`<br>`02 - Game Design/Untitled.md`<br>`03 - Architecture/Untitled.md` | Path-qualified links required; preserve current and legacy paths until backlink audit. |
| `Untitled 1` | `02 - Game Design/Untitled 1.md`<br>`03 - Architecture/Untitled 1.md` | Path-qualified links required; preserve current and legacy paths until backlink audit. |

| `Legacy Compatibility Index` | `Architecture/Legacy Compatibility Index.md`<br>`API Contracts/Legacy Compatibility Index.md`<br>`Products/Legacy Compatibility Index.md`<br>`Products/Generated Asset Packs/Legacy Compatibility Index.md` | Domain-specific indexes; retain path-qualified links. |

## Resolution policy

1. Keep canonical and historical project paths distinct. A historical path is not an active authority merely because its basename matches.
2. Preserve old paths as compatibility pages or archived snapshots until every inbound link, embed and external reference is reviewed.
3. Use fully path-qualified wiki links for all 11 collision groups.
4. Do not rename, merge, or delete solely to reduce collision count.
5. Re-run this inventory after migrations and include the exact commit and file count.
6. A collision is resolved only when there is one canonical target or a documented intentional coexistence with unambiguous path-qualified links.

## Next validation

- Search every occurrence of each basename in canonical Markdown, including embeds and aliases.
- Distinguish references to current canonical docs from historical citations.
- Validate heading/block anchors after any path change.
- Update canonical indexes and compatibility stubs together.


## Current baseline addendum — 27 December 2026

The current verified main snapshot is `81f921a18fc3c79054ff2259e707802da5dabf4c`. It contains 673 root-level files (575 Markdown, 57 Lua/Luau, 3 JSON and 38 SVG), with 659 distinct extensionless basenames. The registered 11 collision groups / 25 files remain current. All 41 root directories containing direct Markdown have direct README/index files. Collision cleanup remains deferred pending backlink, semantic-authority and compatibility review.


## Current baseline addendum — root snapshot index

The current tracked snapshot also includes [[Architecture/Root-Level Historical Snapshot Index]]. Root inventory is 674 files and 660 distinct extensionless basenames; the 11 registered collision groups / 25 files are unchanged. The new index is path-qualified and all of its targets resolve.

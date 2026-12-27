# Code Vault — Canonical Source and Portfolio Knowledge Boundary

**The Obsidian vault is the single source of truth for canonical project source code.** Project 001 — Ruined Season's code is stored under [[Games/Project 001 - Ruined Season/Source Code/README]].

## Canonical code locations
- [[Games/Project 001 - Ruined Season/Source Code/README]] — Ruined Season runtime and prototype source.
- [[Development Intelligence/Transferability and Lessons Library]] — reusable implementation patterns, engineering lessons and code knowledge, each with provenance and transferability labels.
- [[Shared Systems/README - Shared Systems Registry]] — versioned shared-system contracts and adoption records.

## Vault boundary
The former policy that executable code must live only in a separate GitHub project repository is superseded by the owner's explicit authority clarification. The vault now owns canonical code. External repositories are derived export/synchronization targets and must not override vault content.

## Source organization
Keep each project's runtime code inside that project's Source Code folder. Keep prototypes, experiments, generated files and production code distinguishable. Shared code is not copied into a common library merely because it looks reusable; first assess ownership, versioning, compatibility, dependencies, security, licensing and a genuine second-project use case.

## Promotion rule
Prototype → review → approved integration plan → canonical source change → static/automated validation → Roblox Studio verification → playtest → release approval. Never infer integration from a prototype's presence.

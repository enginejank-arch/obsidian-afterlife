# Ruined Season — Codex project instructions

Read this file first. Keep it concise; detailed authority lives in the linked canon.

## Authority and required reading

1. Owner-approved decisions and latest explicit owner instructions.
2. [Consolidated Owner Decision Brief and Approval Register](Architecture/2026-12-26%20Ruined%20Season%20Consolidated%20Owner%20Decision%20Brief%20and%20Approval%20Register.md).
3. [V1 Map Portfolio](Games/Project%20001%20-%20Ruined%20Season/Design/Maps/README%20-%20V1%20Map%20Portfolio.md), relevant subsystem specifications, manifests and API contracts.
4. Current source on this repository's `main`, then current GitHub issues/PRs and verified tests.
5. Proposals and external research are advisory only.

Before changing a subsystem, read its contract, implementation, tests, owning workstream and active PR stack. Load the relevant skill under `.agents/skills/`; use `config-schema-reconciliation` whenever branches or consumers disagree on shared configuration fields. If this is a continuation, read [PROJECT_STATUS.md](PROJECT_STATUS.md), [PLANS.md](PLANS.md) and [WORKSTREAMS.md](WORKSTREAMS.md).

## Non-negotiable project constraints

- Social lobbies: 1–24 players. Standard matches: 2–12 total, exactly one human Threat Controller and 1–11 Survivors.
- Target 12 players with an approximately 30-second fill window; start sooner when full, otherwise start a valid roster of at least two at expiry.
- A party/group identity must not exclude an eligible member from Threat selection. Keep group admission/continuity distinct from role assignment; follow the latest owner-approved role contract.
- V1 map/threat pairs: HollowForest/Warden, ForgottenValley/Tempest, RookeryFairgrounds/Bellman, AshglassFoundry/Breaker, CinderlineRidge/Wildfire.
- The complete approved V1 shop catalog is mandatory. The designated store agent owns catalog, SKU, pricing, purchase and entitlement implementation.
- Preserve exact selected MapId through queue, transfer, admission and loading. No silent substitution.
- Full player journey and all five individually playable maps are release gates.

## Engineering rules

- Never invent SKU identities, prices, Creator Hub IDs, asset IDs, grants, policy, tuning or approvals. Unknown values remain explicit blockers; fail closed.
- Do not treat a prototype, manifest, document, readiness flag, static test or open PR as production completion.
- Server-authoritatively validate all state changes, including roles, objectives, inventory, resources, crafting, shelter, abilities, extraction, results, currency, purchases, entitlements and rewards.
- Preserve existing work, history, source provenance and unrelated changes. Never overwrite another workstream's files or merge a stacked PR out of order.
- Do not duplicate the store agent's work. Coordinate shared interfaces with their owner before editing.
- Keep changes small, isolated and reviewable. Prefer tests before implementation; add regression tests for every corrected defect.
- Run only commands actually supported by the checked-out toolchain. Record exact commands, exit codes and environment limitations.
- Never claim Studio, multiplayer, commerce, publishing or deployment verification without observed evidence.
- Do not deploy, publish, change live configuration or expose credentials without separate explicit authorization.

## Repository layout and workflow

- Canonical vault/source: `Games/Project 001 - Ruined Season/`.
- Source snapshot: `Games/Project 001 - Ruined Season/Source Code/`.
- Contracts: `API Contracts/`; architecture and decisions: `Architecture/`.
- V1 launch integration gate: GitHub issue [#105](https://github.com/enginejank-arch/obsidian-afterlife/issues/105).
- Harness status and execution order: [PROJECT_STATUS.md](PROJECT_STATUS.md), [PLANS.md](PLANS.md), [SYSTEM_MAP.md](SYSTEM_MAP.md), [IMPLEMENTATION_INVENTORY.md](IMPLEMENTATION_INVENTORY.md).
- Work ownership and shared interfaces: [WORKSTREAMS.md](WORKSTREAMS.md), [INTERFACE_REGISTRY.md](INTERFACE_REGISTRY.md).
- Validation currently available in-repository: `python tools/validate_project.py`, `python tools/validate_manifests.py`, `python tools/validate_harness.py`. These are structural checks, not Roblox runtime tests.
- Roblox Studio/TestService, Luau analysis and multiplayer checks require their documented external toolchain. Do not invent substitute commands.

## Definition of done

A task is complete only when its acceptance criteria, tests, diff review, source-of-truth updates, evidence and handoff are recorded. Mark status as verified only at the level actually demonstrated. Stop at the assigned phase; do not silently expand scope.

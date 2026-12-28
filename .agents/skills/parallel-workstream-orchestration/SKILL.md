---
name: parallel-workstream-orchestration
description: Use when decomposing Ruined Season implementation into concurrent Codex agents or independent workstreams while protecting shared files and existing ownership.
---

# Parallel workstream orchestration

1. Confirm the host actually supports subagents/parallel agents. If not, do not claim a swarm; create independently reviewable task packets for external Codex sessions.
2. Read WORKSTREAMS.md, INTERFACE_REGISTRY.md, SYSTEM_MAP.md and current PR inventory.
3. Assign one accountable owner per workstream, explicit scope/non-goals, file ownership, interfaces, dependencies, acceptance criteria and evidence requirements.
4. Parallelize only independent files or stable contracts. One integration owner controls MatchPlaceBootstrap, MapLoader/MapCatalog, profile schema, MatchBackend and results aggregate.
5. Keep the designated store agent as sole owner of catalog, SKU, pricing, purchase and entitlement internals. Other agents integrate through published interfaces.
6. Give each agent an isolated branch/worktree and base SHA. Never allow concurrent edits to the same file.
7. Require each agent to run the applicable tests, inspect its diff and produce the standard handoff packet before integration.
8. Integrate in dependency order. Resolve shared-contract changes with producers and consumers together.
9. Do not equate number of agents, open PRs or lines changed with completion. Report actual parallel execution and evidence, not intended activity.

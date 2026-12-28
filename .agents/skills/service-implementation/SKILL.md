---
name: service-implementation
description: Use when implementing or changing a Ruined Season Luau service, bootstrap, repository, adapter, remote boundary, or gameplay transaction.
---

# Service implementation

1. Run project-discovery and confirm the owning workstream and base SHA.
2. Read the service's API Contract, architecture record, callers, constructors, initialization order, persistence schema and existing tests.
3. Write acceptance cases first: happy path, invalid caller, duplicate/replay, stale revision, concurrency, disconnect, persistence uncertainty and restart recovery as applicable.
4. Preserve public facades, data compatibility, idempotency keys, revision fences and single-writer ownership.
5. Keep all authoritative mutations on the server. Validate player, role, match, object identity, range, prerequisites, rate, revision and ownership at the boundary.
6. Never fabricate catalog IDs, prices, assets, grants, tuning or platform policy. Use explicit fail-closed configuration boundaries.
7. Make the smallest change that satisfies the contract. Do not rewrite adjacent services or take another agent's files.
8. Run exact available parser/type/test/build checks. If unavailable, report them as not run; do not replace with claims.
9. Inspect the full diff, update the relevant contract/status/evidence and hand off the branch, commit, files, tests and unresolved dependencies.

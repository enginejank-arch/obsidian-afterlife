---
name: config-schema-reconciliation
description: Use when multiple Ruined Season branches, contracts or services represent the same configuration concepts with different field names, defaults, aliases or validation rules.
---

# Configuration schema reconciliation

1. Read the latest owner-approved decision register. Separate approved values/behavior from proposed field names and implementation conventions.
2. Identify the canonical config producer, every consumer, every API contract, every test, and each active PR/worktree that changes them. Record exact base/head SHAs.
3. Build a field matrix: semantic meaning, current names by branch, type, required/optional status, approved value/range, default, validation, consumer and migration impact.
4. Do not merge branches independently when they use incompatible schemas. Do not silently choose one branch or create duplicate fields.
5. Recommend one canonical field name per semantic value. Prefer the name used by the widest stable set of consumers and the clearest domain distinction between lobby and match. Record the choice as a proposed engineering contract unless explicitly owner-approved.
6. If temporary aliases are necessary, make one field authoritative, validate exact equality at initialization, mark aliases deprecated, add migration tests, and define their removal condition. Never allow aliases to drift independently.
7. Update the config producer, every consumer, contracts, validators, tests and examples in one coordinated integration change. Include startup-fail-closed behavior for missing, invalid or contradictory values.
8. Test boundary values, invalid types, missing keys, cross-field relationships, legacy persisted records, stale revisions and both sides of any compatibility adapter.
9. Preserve branch ancestry. Prefer a dedicated integration branch/worktree over editing multiple published stacks in place. Never force-push, rebase public branches or merge children out of order without authorization.
10. Update INTERFACE_REGISTRY.md, PROJECT_STATUS.md, IMPLEMENTATION_INVENTORY.md and the owning GitHub issue with the selected schema, affected consumers, exact tests and unresolved blockers.
11. Report what was actually executed. Structural assertions do not replace Luau parsing, Studio tests or live service validation.

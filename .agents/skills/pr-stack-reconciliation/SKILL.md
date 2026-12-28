---
name: pr-stack-reconciliation
description: Use before merging, rebasing, cherry-picking, replacing, or synchronizing any Ruined Season branch or stacked pull request.
---

# PR stack reconciliation

1. Refresh current main SHA and every relevant PR's base/head SHA, ancestry, changed files, mergeability, checks, reviews and draft state.
2. Draw the parent/child graph. Never merge a child before its parent or silently flatten a stack.
3. Compare changed-file overlap and patch semantics across canonical Obsidian and derived Afterlife. Canonical Obsidian owns decisions/contracts; Afterlife is a derived implementation target.
4. Identify stale bases and dirty/conflicting branches. A clean GitHub mergeability result is not semantic approval.
5. Read all affected source, contracts, tests and issue acceptance criteria. Preserve legacy schemas and provenance.
6. Check workstream ownership. Store agent exclusively owns catalog/SKU/pricing/purchase/entitlement internals.
7. Propose an explicit integration order with conflict resolution by file and contract. Do not choose an entire branch wholesale when it contains mixed work.
8. Do not force-push, rebase published branches, close PRs, merge, or discard commits without explicit authorization.
9. After an authorized integration, run tests, inspect the complete diff, record exact SHAs and update IMPLEMENTATION_INVENTORY.md.

---
name: agent-handoff
description: Use when handing work between Codex agents, workstreams, sessions, reviewers, or an integration owner.
---

# Agent handoff

Produce one bounded, reproducible handoff containing:

- Workstream ID, owner and explicit scope/non-goals.
- Repository, branch, base SHA and final commit SHA.
- Changed files and interface/schema changes.
- Dependencies satisfied and dependencies still blocking.
- Tests added and exact commands executed.
- Exit codes, logs/evidence links and checks not run with reasons.
- Diff-review findings, regressions and residual risks.
- Canonical docs/decision/Intelligence records updated.
- Next owner, next action and integration order.

Do not claim completion beyond observed evidence. Do not merge stacked branches out of order. Preserve the store agent's ownership. If context is lost, link this packet and the current PROJECT_STATUS.md rather than relying on chat history.

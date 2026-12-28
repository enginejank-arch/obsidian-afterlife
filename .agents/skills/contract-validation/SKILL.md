---
name: contract-validation
description: Use when reviewing or changing shared service APIs, data schemas, state machines, remote payloads, map manifests, transfer records, or cross-workstream integrations.
---

# Contract validation

1. Identify the canonical contract and its approval status. A proposal is not an active contract.
2. Enumerate every producer, consumer, persistence writer, remote boundary, test and migration path.
3. Check required/optional fields, types, enums, identifier namespaces, revisions, version pins, ownership and lifecycle states.
4. Check invariants across retries, duplicate delivery, concurrency, stale data, partial completion, disconnect and restart.
5. Preserve exact MapId/MatchId/player attempt identity end to end; never silently coerce or substitute.
6. Check compatibility with existing persisted records and in-flight transfers. Define staged migration and rollback before schema changes.
7. Validate that one component owns each write path and that no client can assert server-owned outcomes.
8. Add producer/consumer contract tests. Report any check that cannot execute in the current environment.
9. Update INTERFACE_REGISTRY.md and the owning API Contract; record evidence and coordinated consumers.

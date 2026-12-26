# AFTERLIFE Security and Remote Authorization Contract

Version: 1.0
Status: Proposed architecture — implementation not authorized
Related: [[Security, Exploit Prevention, and Trust Boundary Architecture Review]], [[AFTERLIFE Client Protocol and Presentation Contract]], [[AFTERLIFE Production Operations and Recovery Contract]], [[MatchBackend - Transfer Attempt Ownership and Monotonic Recovery Contract]], [[PlayerDataService - Lease Ownership and Profile Integrity Contract]]

## 1. Authority model

- The server is authoritative for identity, lobby membership, match admission, role, phase, participant state, world interactions, inventory, economy, progression, outcomes, and entitlements.
- The engine-provided Player argument is the only source of caller identity for a client command.
- Client payloads express intent. They never establish permission, successful interaction, position, ownership, price, reward, or state transition.
- Every service method is classified ClientCommand, ServerInternal, OperatorOnly, or LifecycleOnly.
- A remote adapter exposes only narrow ClientCommand methods. Generic method-name dispatch is prohibited.

## 2. Command envelope

Every client command uses:
- ProtocolVersion
- RequestId
- Action
- Payload
- OperationId when a mutation can be retried or replayed
- ExpectedRevision when stale intent must be rejected

The server derives UserId from Player and all other authority from current server services. RequestId correlates one request/response exchange. OperationId identifies one logical mutation and must be bound to its immutable payload fingerprint.

## 3. Validation pipeline

1. Connected Player identity.
2. Protocol/action/schema validation.
3. Payload depth, size, string, array, map, and finite-number bounds.
4. Per-action and aggregate rate/concurrency budgets.
5. Profile/admission eligibility.
6. Current membership, participant state, role, phase, host, entitlement, and target authorization.
7. Revision and idempotency checks.
8. Server-derived world/physics constraints.
9. Owning-service authoritative commit.
10. Sanitized response or versioned authoritative snapshot.

The service owning the state repeats critical authorization at commit time. Yielding operations revalidate their operation token and lifecycle generation before later effects.

## 4. Domain rules

- Lobby: caller, host, privacy, capacity, membership, readiness, and revision are server-derived.
- Admission: TeleportData is a lookup hint only. Durable MatchBackend roster, MatchId, source place/universe, and actual reserved-server identity are required.
- Objectives: client sends intent only; server resolves objective and derives progress from trusted world interaction.
- Inventory/resources/crafting/shelter: server catalogs, capacity, stock, recipe, costs, spatial bounds, and transaction coordinator own results.
- Threat: server validates role, phase, cooldown, cost, range, target, and effect.
- Economy/progression: server policy/catalog/event source and current profile lease own every mutation; exact fingerprints bind idempotency.
- Cosmetics: catalog revision, ownership, and allowed slot are server-validated.
- Operator actions: no public remote; restricted identity, scope, audit, and recovery contract required.

## 5. Payload rules

- Exact allowlisted keys at every nesting level.
- Bounded strings, arrays, maps, nesting depth, and aggregate payload size.
- Reject NaN, positive/negative infinity, invalid integer ranges, unknown enum values, and unexpected Instance references.
- Never accept arbitrary paths, asset IDs, module names, method names, or server mutation targets.
- Never persist a client-supplied arbitrary table.
- Never log raw payloads, credentials, bearer tokens, or private backend identifiers.

## 6. Replay and transaction rules

- Same OperationId and same canonical fingerprint: idempotent result.
- Same OperationId and different fingerprint: hard conflict, no side effect, operator-visible event.
- Durable transactions include source identity and catalog/policy revision.
- Client-generated RequestId does not replace server-side OperationId ownership.
- Verified terminal states are monotonic; stale failure/retry callbacks cannot regress them.

## 7. Rate and abuse policy

- Per-action burst and sustained budgets.
- Per-player concurrency limits.
- Aggregate service/backend budgets for expensive operations.
- Deduplication for yielding or durable operations.
- Server-side telemetry and anomaly correlation.
- Deny/correct/mitigate before punitive action; severe enforcement requires approved, auditable policy.
- All numeric limits remain provisional until approved.

## 8. Response and replication rules

- Stable public reason codes only.
- No internal exception details, stack traces, DataStore keys, lease tokens, secrets, or sensitive backend metadata.
- Snapshots are immutable projections with monotonic revisions.
- Clients ignore stale revisions.
- Reliable remotes for critical commands/state; unreliable transport only for disposable presentation data.
- Server is a gatekeeper for any client-to-client effect.

## 9. Non-exposable internal APIs

The following categories must never be exposed directly through client remotes:
- SetRoster, CompleteObjective, FailObjective, ClearObjectives.
- MatchBackend transfer preparation/reconciliation/arrival mutation.
- Profile load/release and PlayerDataService mutation methods.
- Reward grant, receipt processing, entitlement mutation.
- Role assignment/history mutation.
- Inventory reservation/commit internals and Threat effect resolution.
- Service Start/Destroy and operator recovery methods.

## 10. Required integration evidence

Before a feature is considered integrated, its design must identify:
- Remote and adapter name.
- Exact request and response schema.
- Authorization predicate and authoritative state owner.
- Rate/concurrency budget.
- Operation identity and replay behavior.
- Revision/ordering behavior.
- World/physics validation where applicable.
- Telemetry, privacy, and abuse response.
- Cleanup and failure recovery behavior.

This contract defines design requirements only. It does not assert that any remote or gameplay feature has been implemented or verified.

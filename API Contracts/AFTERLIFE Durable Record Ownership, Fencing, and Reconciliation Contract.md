# AFTERLIFE Durable Record Ownership, Fencing, and Reconciliation Contract

Date: 2026-12-26
Wave: 51
Status: Proposed design contract; proposed records/services are not implemented
Related research: `04 - Research/68 - V1 Data Ownership and Persistence Topology Review.md`
Related policy contract: `API Contracts/AFTERLIFE Owner Decision and Policy Versioning Contract.md`

## 1. Normative intent

This contract defines source-of-truth ownership and safe mutation semantics for AFTERLIFE durable records. It is intended to prevent split-brain writers, stale-session mutation, duplicate economic effects, and recovery actions based on stale indexes.

The terms MUST, MUST NOT, SHOULD, SHOULD NOT, and MAY are normative design terms. They do not imply implementation.

## 2. Domain ownership

| Domain | Authority | Non-authoritative consumers |
|---|---|---|
| Live lobby | LobbyService process-local state | WaitingRoomServer, UI, MatchCoordinator |
| Transfer/admission | MatchBackend durable transfer record | MatchCoordinator, MatchArrivalService |
| Player profile/economy | PlayerDataService aggregate under lease | ProfileSession, RewardService, MonetizationService |
| Threat fairness | RoleHistoryStore per-user and per-match records | RoleService, MatchService |
| Match phase/outcome | MatchService live match authority | MatchRuntimeService, UI, settlement producer |
| Objective progress | ObjectiveService live objective authority | trusted map adapters, MatchService, UI |
| Map content | immutable versioned MapContentManifest (proposed) | MapLoader, objective/controller services |
| Match policy | immutable PolicySnapshot (proposed) | all match-critical services |
| Match settlement | immutable MatchSettlementManifest (proposed) | RewardService, ProgressionService, operations |
| Recovery discovery | rebuildable RecoveryCase index (proposed) | authorized operators and recovery workers |
| Receipt fulfillment | MonetizationService callback + PlayerDataService durable grant ledger | storefront, entitlement projection, support |

No consumer may write another domain's authoritative record directly.

## 3. Durable record envelope

Where applicable, a durable record SHOULD include:
- RecordType, SchemaVersion, RecordId, AggregateId;
- Revision and LastTransitionId;
- CreatedAt, UpdatedAt;
- CorrelationId, OperationId;
- OwnerGeneration or LeaseToken;
- PolicySnapshotId and policy version references;
- PayloadFingerprint for immutable commands/intents;
- State and recovery reference.

Fields are domain-specific. Do not copy mutable authoritative state into a generic cross-domain record.

## 4. Lease and fencing requirements

1. A lease MUST identify a unique ownership generation/token, not only a server JobId.
2. The owner MUST validate the token and expected revision inside the atomic durable transition.
3. A worker MUST capture its owner token, operation identity, and expected revision before starting asynchronous work.
4. After every yield, and before each externally visible side effect, the worker MUST verify that it still owns the same generation and record revision.
5. Destroy/release MUST invalidate the generation before waiting for workers or releasing owned resources.
6. A stale worker MUST NOT mutate, release, or renew a newer owner's lease.
7. Lease expiry alone is not proof that a previous owner stopped. Reacquisition requires a fencing generation.
8. Release MUST be conditional on the exact token/generation that acquired the lease.
9. Profile, transfer, role-history, and recovery leases are separate; one cannot stand in for another.
10. A failed or ambiguous release/write MUST be reconciled by reading the authoritative record.

## 5. Atomic update transform requirements

An UpdateAsync transform MUST:
- be deterministic for the same input and captured constants;
- not yield;
- not call external services;
- not emit events, log as a side effect, teleport, or mutate process-local state;
- validate expected state, revision, lease token, operation identity, and fingerprint;
- return the previous state unchanged when the command is stale or conflicting;
- encode the complete resulting state for one aggregate transition.

The caller MUST treat the transform as retryable and MUST NOT assume it executes exactly once.

## 6. Idempotency contract

Every retryable command with durable effects MUST carry:
- stable OperationId/TransactionId;
- canonical payload fingerprint;
- AggregateId and expected policy revision;
- command type and schema version.

The authoritative writer returns one of:
- Applied;
- AlreadyAppliedSamePayload;
- ConflictDifferentPayload;
- StaleOwner;
- StaleRevision;
- RetryableFailure;
- TerminalFailure;
- ReconciliationRequired.

Same identity + same fingerprint is a safe replay. Same identity + different fingerprint is an integrity conflict. A caller MUST NOT reinterpret a conflict as success.

Idempotency history retention MUST be at least as long as the maximum possible replay/recovery horizon, or a compact tombstone/archive strategy MUST preserve duplicate detection. The numeric horizon remains owner/platform dependent and unresolved.

## 7. Immutable intent and effect separation

A match settlement intent is not the same record as a player's resulting profile balance. The settlement coordinator freezes what should happen; PlayerDataService commits each player's effects under that player's lease.

The workflow MUST:
1. verify terminal match facts and policy snapshot;
2. create immutable settlement intent with stable MatchId and fingerprint;
3. calculate deterministic effects under exact RewardPolicy version;
4. commit each player's effect idempotently;
5. record per-effect status and profile revision;
6. reconcile incomplete effects without recalculating under a newer policy;
7. finalize settlement only when all required effects reach terminal status or an owner-approved unresolved disposition exists.

This is not a distributed transaction. Partial effects are expected to be recoverable.

## 8. Cross-place transfer protocol

- TransferRecord is authoritative for reserved-server routing, expected roster, and admission state.
- Teleport API return/exception is not by itself proof of destination admission.
- Destination admission MUST validate MatchId, source place, destination place, reserved server identity, and roster membership against durable authority.
- Each player's arrival is idempotent and tied to exact UserId and transfer identity.
- Profile lease acquisition is separate from arrival record mutation.
- Runtime startup waits for the durable roster barrier and profile readiness barrier.
- A stale startup worker MUST fail its generation check before any map load, role commit, or match start.
- Return routing is a new idempotent transfer operation; it does not erase the original match transfer record.

## 9. RecoveryCase contract

RecoveryCase is a rebuildable operational index. It MUST NOT be the domain authority.

A recovery action MUST:
1. re-read authoritative domain state;
2. validate policy and authorization;
3. claim the case with unique owner token and expected revision;
4. revalidate domain state immediately before mutation;
5. execute an idempotent domain command;
6. re-read and verify the result;
7. append an audit record;
8. close, reschedule, or escalate the case.

Stale or missing index entries cannot authorize mutation. No unbounded prefix-scan assumption is allowed. Recovery enumeration must have explicit partitioning, pagination, budget, and rebuild strategy.

## 10. Record-specific invariants

### PlayerProfile
- one logical writer: PlayerDataService;
- all writes require current lease token/generation;
- economy mutations require transaction identity + complete payload fingerprint;
- profile revision advances monotonically;
- unsupported schema is not silently downgraded;
- cache is not authoritative over durable state.

### TransferRecord
- one logical writer: MatchBackend;
- MatchId and roster snapshot are immutable after the defined preparation boundary;
- state transitions are monotonic or explicitly compensated;
- every launch attempt has an owned token/generation;
- ambiguous launch outcome enters reconciliation, not blind relaunch.

### RoleHistory
- one logical writer: RoleHistoryStore;
- selection/commit is compare-and-update;
- per-match assignment/finalization identity is stable;
- policy for aborted/cancelled match counting is explicit and versioned.

### Match and Objective runtime
- MatchService and ObjectiveService own separate live projections;
- client input is never the source of truth for objective progress or outcomes;
- if process-restart continuation is not approved, interruption must resolve under an explicit terminal/recovery policy;
- settlement requires verified terminal facts, not a process-local event alone.

### Monetization
- one ProcessReceipt owner per server;
- ProductId, receipt identity, catalog fingerprint, and grant payload are bound;
- profile grant is durable and idempotent;
- unknown catalog or incomplete profile state fails closed;
- support cannot fabricate receipt completion or directly grant purchase benefits.

## 11. Retention, deletion, and compaction

Retention and deletion MUST be domain-specific and owner-approved. Deleting a record that carries idempotency evidence can make a replay indistinguishable from a new operation. Before compaction, the design MUST preserve a stable tombstone/fingerprint or an authoritative archive sufficient to reject duplicate effects.

No numeric TTL, retention period, maximum ledger length, compaction schedule, or privacy retention policy is selected here.

## 12. Versioning and migration

Every durable schema has an explicit version. Migrations MUST:
- be deterministic and idempotent;
- preserve unknown/newer schema data or fail closed;
- avoid running under stale lease ownership;
- record prior/new schema version and migration identity;
- be compatible with rolling server versions or require a controlled version boundary;
- provide a recovery/rollback strategy that does not destructively downgrade user data.

Migration is a separate design and authorization item; this contract does not authorize a schema change.

## 13. Observability and privacy

Every durable operation SHOULD emit a redacted correlation envelope containing domain, operation, record reference, revision, result classification, and elapsed stage. Do not log full profile payloads, receipt secrets, raw remote payloads, or unnecessary personal data. Operational logs and support projections are not authoritative domain state.

## 14. Acceptance criteria

A future implementation/design is conformant when:
- each mutable fact has one documented authority;
- all cross-domain writes go through the owning service API;
- every lease/claim has fencing;
- all retried mutations have stable identity and payload fingerprint;
- ambiguous outcomes reconcile from authoritative records;
- settlement intent is immutable and effects are independently idempotent;
- recovery indexes are rebuildable and cannot authorize stale mutation;
- policy/content versions are bound to match-critical records;
- retention preserves replay protection;
- migrations preserve schema integrity and ownership;
- operational evidence distinguishes designed, integrated, configured, observed, recoverable, and release-accepted states.

## 15. Non-actions

No source, DataStore, schema, migration, key, index, or service was created or changed. No tests, Studio session, simulation, publishing, deployment, or playtesting occurred. This contract does not approve any unresolved owner decision or authorize implementation.

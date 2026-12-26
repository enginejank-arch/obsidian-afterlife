# V1 Production Operations, Observability, Recovery, and Support Architecture Review

Date: 2026-12-26
Wave: 38
Status: GitHub-only static architecture review
Scope: transfer, profiles, rewards, receipts, lobby/match runtime, player support, release operations
Related: [[MatchBackend Transfer Monotonicity, Attempt Ownership, and Restart Recovery Review]], [[PlayerDataService Lease Ownership, Profile Integrity, and Recovery Review]], [[Reward Settlement Identity and Player Profile Ledger Contract Review]], [[Monetization Catalog, Receipt Integrity, and Entitlement Architecture Review]]

## Executive summary

AFTERLIFE has several service-level logger injection points and sanitized client errors, but no coherent production operations layer is present in the reviewed source inventory. Recovery responsibilities are spread across process-local watchers and service methods. There is no unified operator work queue for ambiguous transfers, reward settlement conflicts, receipt backlog, profile quarantine, or unresolved shutdown releases.

A fully operational V1 requires more than authored gameplay modules. It needs privacy-safe observability, durable recovery ownership, operator runbooks, controlled administrative actions, release/rollback procedures, player support and refund handling, and a clear incident response model.

This wave is a production operations design, not an implementation or claim that current services are production-operational.

## 1. Source-backed operational baseline

- MatchBackend and MatchCoordinator accept optional Logger dependencies and emit selected sanitized events.
- MonetizationService accepts an optional Logger and logs unknown products, profile waiting, and pending grants.
- WaitingRoomServer sanitizes internal errors into a fixed client reason set.
- Both place bootstraps use cleanup functions that call service Destroy under pcall and discard individual outcomes.
- PlayerDataService and PlayerProfileSessionService do not return an aggregate per-user release report.
- MatchService/RewardService keep retry and pending state in memory.
- MatchCoordinator recovery watchers and MatchBackend active operation maps are process-local.
- No dedicated operator console, durable recovery queue, alerting/metrics service, or support case module appears in the current README source inventory.

## 2. Findings

### OPS-001 — Recovery work is not unified or durably assigned

Transfer, reward, receipt, profile, role-history, and cleanup failures have separate local handling. Some are durable in the canonical record; others exist only in memory or logs. There is no single durable recovery index with owner, age, state, attempt count, and terminal disposition.

Design: create a RecoveryWorkService contract with typed work items for Transfer, RewardSettlement, Receipt, ProfileQuarantine, RoleHistory, and ShutdownCleanup. Canonical service records remain the source of truth; the work queue is a discoverability/assignment layer, never a substitute for transaction evidence.

### OPS-002 — Operational events lack a common correlation envelope

Services log event names and partial details independently. There is no documented common schema linking LobbyId, StartToken, MatchId, AttemptId, UserId reference, profile revision, receipt reference, and service generation.

Design: standard event envelope with EventId, EventType, Severity, OccurredAt, Environment, PlaceId, JobId, ServiceName, OperationId, CorrelationId, EntityType/EntityId, Revision, Attempt, Outcome, and SanitizedReason. Use protected references for user/receipt identities and never expose lease tokens, purchase IDs, teleport secrets, or profile contents.

### OPS-003 — Critical failure states have no alert/age policy

A Pending transfer, reward settlement, receipt, profile lease release, or cleanup operation can remain unresolved without a defined age threshold, escalation route, or owner.

Design: every pending state has a class, retry policy, maximum automatic retry window, alert threshold, operator owner, and terminal disposition. Age alone must not authorize unsafe replay; it triggers reconciliation/escalation.

### OPS-004 — Shutdown status is not trustworthy

Bootstraps suppress Destroy errors and do not aggregate per-service cleanup results. A process can finish cleanup while durable leases or in-flight operations remain unresolved.

Design: bootstrap emits a ShutdownReport with deadline, services attempted, succeeded, retryable failures, unresolved operations, and recovery handoffs. Shutdown never reports clean completion if any required result is unknown.

### OPS-005 — Administrative recovery actions are not specified

There is no documented restricted operator action model for resolving transfer ambiguity, replaying durable settlement, releasing quarantined profiles, correcting catalog mismatches, or closing stuck lobbies.

Design: privileged actions require explicit capability, reason, target identity, expected revision, idempotency key, and immutable audit event. Operators cannot directly edit currency, role assignment, receipt ledger, or match outcome without a typed service-owned command. Destructive or economic actions should require stronger approval policy.

### OPS-006 — Player support and purchase dispute workflows are absent

MonetizationService can defer receipts, but no documented workflow exists for missing purchases, duplicate receipts, product catalog mistakes, refund requests, or purchase entitlement disputes.

Design: support case references connect to protected receipt/entitlement status, sanitized player-visible explanation, operator action history, and platform refund policy. Support tools must not expose raw receipt identifiers or allow manual grant without durable idempotency.

### OPS-007 — Production release and rollback ownership is incomplete

Place IDs remain zero sentinels, catalogs are empty, map assets are absent, and no release runbook defines environment configuration, schema compatibility, rollout, rollback, or post-release monitoring.

Design: release manifest records source commit, vault design revision, Rojo mappings, Lobby/Match PlaceIds, universe identity, map manifest versions, profile schema compatibility, catalog revision, config fingerprint, and rollback target. Publish gates are distinct from runtime readiness.

## 3. Operational event taxonomy

Required event families:
- Startup/Shutdown: ServiceStarted, ServiceStopping, ServiceStopped, ShutdownDeadlineReached.
- Profile: LeaseAcquired, LeaseRenewed, LeaseLost, LeaseReleasePending, ProfileQuarantined, MigrationCompleted.
- Transfer: Prepared, LaunchClaimed, Dispatching, Ambiguous, ArrivalRecorded, Completed, RetryExhausted.
- Match: MatchInitialized, PhaseChanged, ParticipantTransitioned, OutcomeCommitted, CleanupPending.
- Reward: ManifestCreated, GrantApplied, GrantConflict, SettlementPending, SettlementComplete.
- Monetization: ReceiptReceived, ReceiptPending, ReceiptGranted, CatalogMismatch, EntitlementUnavailable.
- Content: MapManifestValidated, MapLoadFailed, MapCleanupPending.
- Security: RemoteRejected, RateLimited, UnauthorizedCommand, SuspiciousReplay.

Events are structured and sanitized. Never emit full profile payloads, secrets, tokens, raw purchase IDs, or private-server access data.

## 4. Core metrics and dashboards

### Reliability
- Startup success/failure by place.
- Service initialization latency.
- Profile load and lease renewal outcomes.
- Transfer completion and partial-arrival rates.
- Match initialization and clean shutdown rates.
- Cleanup pending count and oldest age.

### Economy integrity
- Reward manifests pending/granted/conflict.
- Receipt pending/granted/catalog conflict.
- Idempotent replay and fingerprint conflict counts.
- Profile quarantine and migration counts.
- Currency/experience grant totals by catalog/policy revision, aggregated without player identifiers.

### Gameplay operations
- Match phase duration distribution.
- Objective completion/failure distribution by map/content version.
- Disconnect/rejoin outcomes by role and phase.
- Match abort/draw/invalid-match frequency.
- Server population and match admission failures.

### Acquisition/retention
- Qualified lobby entry.
- Match admission.
- Match start.
- Match completion.
- Return-to-lobby.
- Day 1/7/30 return cohorts using native platform analytics definitions.
- Separate paid/social/referral and organic platform discovery cohorts.

No target thresholds or conversion forecasts are approved by this document.

## 5. Recovery work item contract

Required fields:
- WorkId
- WorkType
- CanonicalEntityId
- CorrelationId
- CurrentRevision
- State
- FirstSeenAt
- LastAttemptAt
- AttemptCount
- RetryPolicyRevision
- AssignedOwner
- SanitizedFailureCode
- NextAction
- TerminalDisposition
- AuditTrailReference

States: Discovered, Claimed, Reconciling, RetryScheduled, OperatorRequired, Resolved, Quarantined.

A queue claim has its own token/generation. Lease expiry permits reinspection, not blind replay. The canonical transaction record always wins over queue state.

## 6. Operator access and audit

- Operator tools are server-side and access-controlled.
- No admin recovery command is exposed through public remotes.
- Every action requires operator identity, role/capability, reason, target, expected revision, and operation ID.
- High-impact economic or destructive actions require separate approval policy.
- Read-only diagnostics are the default.
- Raw player identifiers and purchase references are restricted.
- Every manual resolution creates an append-only audit record.
- Operators cannot force a reward twice, rewrite a receipt, or mark a transfer complete without canonical evidence.

## 7. Player support and trust operations

V1 operational plan must define:
- Missing purchase intake and receipt reconciliation.
- Profile load/lease conflict messaging.
- Lost progress escalation and data recovery boundaries.
- Report-player and moderation workflow.
- Exploit/abuse escalation and evidence retention.
- Privacy/data deletion request handling consistent with platform rules.
- Refund and chargeback handling.
- Service status messaging during known outages.

No custom player-to-player text chat is designed; platform-integrated chat and fixed gameplay callouts remain the communication boundary.

## 8. Release and rollback gates

Before publishing:
- Both place IDs and universe identity are verified.
- Rojo mappings include approved client/server/shared layers.
- Map manifest fingerprints and content versions are frozen.
- Profile schema migration is backward-compatible or has an explicit rollback strategy.
- Transfer/reward/receipt recovery indexes are durable and operator-visible.
- RewardPolicy, DisconnectPolicy, and MonetizationCatalog are approved.
- Admin access and audit policies are configured.
- Support/refund runbooks exist.
- Privacy-safe telemetry and alerts are enabled.
- Release manifest and rollback target are recorded.

After publishing, monitor startup, profile lease, transfer, match completion, reward, receipt, and return-flow metrics before widening rollout. Human playtesting remains deferred until the owner-defined V1 gate is met.

## 9. Explicit non-actions

No game source changed. No telemetry, admin tools, dashboards, recovery queues, support systems, or release automation were implemented. No tests, Studio, runtime execution, publishing, deployment, or playtesting occurred. This is an operational design review only.

# AFTERLIFE Production Operations and Recovery Contract

Version: 1.0
Status: Proposed architecture — implementation not authorized
Scope: all Roblox places and durable services
Related: [[V1 Production Operations, Observability, Recovery, and Support Architecture Review]], [[MatchBackend - Transfer Attempt Ownership and Monotonic Recovery Contract]], [[PlayerDataService - Lease Ownership and Profile Integrity Contract]], [[Reward Settlement and Profile Ledger Contract]]

## 1. Canonical ownership

Every durable domain service owns its canonical record. RecoveryWorkService indexes work but cannot override canonical truth. Bootstrap owns service lifecycle and shutdown reporting. Operator tooling issues typed service commands only.

## 2. Structured event envelope

EventId, EventType, Severity, OccurredAt, Environment, PlaceId, JobId, ServiceName, OperationId, CorrelationId, EntityType, EntityId reference, Revision, Attempt, Outcome, SanitizedReason.

Never log secrets, lease tokens, raw receipt IDs, profile contents, or reserved-server credentials.

## 3. Recovery work item

WorkId, WorkType, CanonicalEntityId, CorrelationId, CurrentRevision, State, FirstSeenAt, LastAttemptAt, AttemptCount, RetryPolicyRevision, AssignedOwner, SanitizedFailureCode, NextAction, TerminalDisposition, AuditTrailReference.

States: Discovered, Claimed, Reconciling, RetryScheduled, OperatorRequired, Resolved, Quarantined.

Lease expiry permits reconciliation, not blind replay.

## 4. Shutdown report

- ShutdownGeneration
- Deadline
- ServicesAttempted
- ServicesSucceeded
- RetryableFailures
- UnresolvedOperations
- DurableRecoveryHandoffs
- SanitizedFailureCodes

A service Destroy success does not imply durable work is complete.

## 5. Operator authorization

All privileged actions require operator identity, capability, reason, target, expected revision, and idempotency key. High-impact economic/destructive actions require additional approval. No public client remote exposes operator recovery.

## 6. Player support

Document workflows for missing purchases, profile conflicts, lost progress, reports/moderation, privacy requests, refunds, and outage messaging. Manual grants require durable idempotency and audit.

## 7. Release manifest

Record source commit, vault revision, Rojo mappings, place/universe IDs, map manifest versions, profile schema, catalog revision, config fingerprint, and rollback target.

## 8. Readiness metrics

Track startup, profile, transfer, match, objective, disconnect, reward, receipt, return, and retention funnel states. Use native platform metric definitions and separate acquisition cohorts. No target thresholds are approved.

## 9. Status

No unified ops service, durable recovery queue, operator console, telemetry dashboard, support case flow, or release runbook is implemented. Design only.

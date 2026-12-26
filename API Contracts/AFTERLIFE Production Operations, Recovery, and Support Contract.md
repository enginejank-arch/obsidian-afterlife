# AFTERLIFE Production Operations, Recovery, and Support Contract

Version: 1.0
Status: Proposed architecture — implementation not authorized
Wave: 47
Related:
- [[AFTERLIFE Production Operations and Recovery Contract]]
- [[AFTERLIFE Security and Remote Authorization Contract]]
- [[AFTERLIFE Lobby-to-Match Journey and Runtime Integration Contract]]
- [[AFTERLIFE Progression, Achievement, and Retention Event Contract]]
- [[MatchBackend - Transfer Attempt Ownership and Monotonic Recovery Contract]]
- [[PlayerDataService - Lease Ownership and Profile Integrity Contract]]

## 1. Purpose and non-goals

Define a safe production operations boundary for durable recovery, incident ownership, support diagnosis, shutdown, and privileged administration.

This contract does not authorize implementation or live operations. It does not create a generic admin remote, grant support staff direct economy authority, replace Roblox receipt processing, or permit operators to force match outcomes.

## 2. Shared operational event envelope

Required fields:
- SchemaVersion
- EventId
- CorrelationId
- OperationId
- DomainRecordId
- Service and ServiceRevision
- EventName and Severity
- Environment, PlaceId, JobId
- OccurredAt
- RedactedDetails

Optional fields include UserId (restricted/pseudonymized), MatchId, LobbyId, PurchaseId, and IncidentId where relevant.

Never log secrets, raw profile documents, chat text, private messages, teleport credentials, or complete platform receipt payloads.

## 3. RecoveryCase

Required fields:
- CaseId
- DomainType and DomainRecordId
- CorrelationId and OperationId
- Current authoritative state and expected revision
- DetectedAt / LastTransitionAt
- Age and retry history
- Evidence references
- Assigned owner
- Proposed next action and preconditions
- Case status and terminal reason

The case index is a rebuildable projection. The domain store remains authoritative. Discovery must use a bounded, paginated index; no unbounded DataStore scan is assumed.

## 4. Recovery lifecycle

Candidate states:
Detected, Classified, AwaitingEvidence, AwaitingOwner, SafeAutomaticRetry, ManualApprovalRequired, InProgress, Reconciled, Compensated, Escalated, Closed.

Every domain defines its own legal transitions. Unknown or conflicting states fail closed and escalate. A recovery action must specify:
- Allowed source states.
- Expected domain revision.
- Fencing token/generation.
- Required evidence.
- Idempotency identity.
- Side effects and compensation.
- Actor/approval requirements.
- Terminal outcome and audit event.

A late authoritative arrival must not be overwritten by an earlier timeout. A receipt must not be manually acknowledged or granted. An outcome cannot be forced by support tooling.

## 5. Incident lifecycle

Incident fields:
- IncidentId, category, severity, detected time.
- Affected service/domain and cohort.
- Correlation IDs and evidence references.
- Acknowledged owner and escalation state.
- Mitigation and recovery actions.
- Player communication state.
- Resolution code and post-incident follow-up.

Incident severity and response-time targets are owner/operator decisions. Detection, acknowledgement, mitigation, and closure are separate states.

## 6. SupportCase

Required fields:
- CaseId
- Category
- Player reference (restricted)
- Related MatchId, PurchaseId, or OperationId when available
- Minimal evidence references
- Consent/notice state
- Assigned owner and status
- Confirmed facts, pending facts, and unavailable evidence
- Resolution code and retention deadline

Support views are read-only by default. They cannot mutate profile balances, grant products, acknowledge receipts, change role assignments, alter match outcomes, or reveal another player's private data.

## 7. ReceiptCase

A read-only projection binds:
- PurchaseId
- PlayerId
- ProductId
- CatalogRevision and grant fingerprint
- Last processing attempt
- Current processing status
- Last error category
- Related support/incident case

The platform ProcessReceipt path remains the only grant authority. Unknown products and failed grants remain pending until the authoritative catalog/receipt path can process them. Corrections/refunds follow platform rules and require audited owner-approved workflow; no fabricated receipt or manual grant is permitted.

## 8. ShutdownCoordinator

Ordered shutdown phases:
1. Stop new admission and new privileged commands.
2. Stop accepting new domain work.
3. Drain in-flight operations within a bounded shared deadline.
4. Persist recoverable pending state.
5. Release profile leases and ownership.
6. Detach platform callbacks safely.
7. Destroy services in reverse dependency order.
8. Emit ShutdownReport with each phase's result.

ShutdownReport includes StartedAt, DeadlineAt, CompletedAt, per-service status, pending operation references, errors, and recovery case IDs. A failed or timed-out phase is reported as Pending/Failed, never success. Exact deadline and notification-drain policy require owner approval.

## 9. Administrative authorization

Separate capabilities:
- ReadOnlyDiagnostics
- SupportCaseRead
- IncidentAcknowledge
- RecoveryPreview
- RecoveryCommit for individually allowlisted operations
- HighImpactCorrection requiring additional approval

All actions require actor identity, scope, reason, expected revision, operation ID, and audit record. High-impact actions require two-person approval by default. If platform capabilities cannot enforce the policy, the action remains unavailable. No generic arbitrary code/remote execution surface is allowed.

## 10. Audit ledger

Append-only record:
- AuditId
- Actor and role
- Action and target domain record
- Reason
- Approval identities
- Before/after revision and redacted values
- CorrelationId / OperationId
- Timestamp
- Result and failure reason

Audit records are not edited in place. Corrections append a superseding record with a reference to the original.

## 11. Observability and dashboards

Candidate dashboard domains:
- Transfer state/age/arrival roster.
- Profile lease/persistence state.
- Match startup/admission/runtime state.
- Settlement per-player pending state.
- Receipt processing and catalog mismatch.
- Shutdown reports.
- Incident age/owner/impact.
- Configuration and release-gate readiness.

Each alert declares source, severity, threshold, deduplication, owner, and runbook. Thresholds are not approved by this contract.

## 12. Privacy and security invariants

- Least privilege and read-only by default.
- No secrets or chat content in operational logs.
- Redact personal identifiers in broad dashboards.
- Fenced, revision-checked commits only.
- No generic admin remotes.
- No direct receipt acknowledgement or fabricated purchases.
- No forced match outcomes or role manipulation.
- All high-impact operations are audited and recoverable where possible.
- Evidence retention and deletion policy must be approved before collection.

## 13. Unresolved owner decisions

- Staff roles, identity provider, and approval quorum.
- Incident severity and response targets.
- Recovery action allowlist.
- Recovery case and audit retention periods.
- Shared shutdown timeout and queued notification semantics.
- Profile correction and refund escalation policy.
- Support categories and player-facing disclosures.
- Alert thresholds and SLOs.
- External operations tooling/platform choice.

## 14. Implementation gate

Design only. Implementation requires approved owner decisions, complete domain-specific recovery contracts, least-privilege identity enforcement, audit retention policy, and V1 readiness evidence. Human playtesting remains deferred until the full V1 is functional, operational, and monetized, with explicit owner authorization.

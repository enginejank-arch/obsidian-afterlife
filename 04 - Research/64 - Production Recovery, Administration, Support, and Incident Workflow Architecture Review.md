# AFTERLIFE Production Recovery, Administration, Support, and Incident Workflow Architecture Review

Date: 2026-12-26
Wave: 47
Status: GitHub-only static source and operations design review
Reviewed source:
- `src/server/Services/MatchBackend.lua` — blob `d4d8e581b1ebe3cde596a06b159c9cc747c73732`
- `src/server/Services/MatchCoordinator.lua` — current main branch source
- `src/server/Services/MonetizationService.lua` — blob `0b28a7635a68b47e08b1a06be74638eefd1d7eec`
- `src/server/WaitingRoomBootstrap.server.lua` — blob `4c62d1f01f605fed2f431e532476ab82460f7cc8`
- `src/match/MatchPlaceBootstrap.server.lua` — blob `8aee581b83a69bb0595d82bdfaa2f8f2ffb87f15`
- `README.md` — current implementation inventory
Related vault work:
- Waves 32–33 profile and transfer recovery
- Wave 38 production operations
- Wave 39 V1 release gates
- Wave 43 security and authorization
- Wave 44 player journey
- Wave 46 progression/settlement

## Executive summary

AFTERLIFE has useful production-oriented primitives: durable transfer records, verified reserved-server arrivals, structured logger injection in selected services, a single ProcessReceipt owner, profile session ownership, and bootstrap-owned service lifecycles. Those primitives do not yet constitute an operator-ready production system.

README explicitly states that process-restart transfer recovery and operator tooling remain incomplete. Current MatchBackend can persist LaunchRequested before TeleportAsync, and source comments correctly identify that a process crash in this interval is ambiguous. The current MatchPlace bootstrap's cleanup suppresses individual Destroy failures with pcall; WaitingRoom cleanup also suppresses failures while iterating owned services. MonetizationService defers unacknowledged receipts when profiles are unavailable or grants fail, which is fail-closed, but there is no project-defined support case/reconciliation workflow or customer-visible entitlement diagnosis path.

Wave 47 defines safe operational ownership without creating privileged shortcuts that bypass gameplay authority or platform receipt semantics. It distinguishes observation, diagnosis, recovery recommendation, and approved mutation. No admin commands, dashboards, support tools, refund promises, or production actions are implemented here.

## 1. Source-backed baseline

### 1.1 Transfer records and recovery

MatchBackend persists match transfer state in `AFTERLIFE_MatchTransfers_v1`. It records roster, MatchId, reserved server identity, arrivals, failures, retry attempts, launch attempts, and state. LaunchTransfer writes LaunchRequested before calling TeleportAsync. Its comments explicitly acknowledge that LaunchRequested can mean either another server claimed launch or a previous process crashed between claim and teleport. It avoids blindly relaunching an ambiguous record.

ReconcileStart and ReconcileTransfer provide record-oriented reconciliation, while MatchCoordinator has process-local watchers and RecoverTransfer. README says live-server reconciliation and bounded missing-player retry exist, but process-restart recovery and operator tooling are incomplete. No durable global index/queue for discovering every unresolved record is established by the reviewed inventory.

### 1.2 Logging and diagnostics

MatchBackend accepts an injected Logger and emits selected events, including launch exceptions and pending teleport failure writes. MonetizationService also accepts Logger and records unknown products, invalid receipts, profile wait expiry, and pending grants. Logging is selective and does not yet define a shared correlation envelope, severity taxonomy, redaction policy, alert threshold, retention horizon, or operator-facing case identifier.

### 1.3 Shutdown and cleanup

WaitingRoomBootstrap owns services in an array and destroys them in reverse order, but wraps each Destroy in pcall and discards the result. MatchPlaceBootstrap similarly wraps each service Destroy in pcall and does not aggregate cleanup outcomes. Both use BindToClose, but no common shutdown budget, completion report, pending-work inventory, or post-shutdown reconciliation record is exposed by these bootstrap files.

### 1.4 Receipt handling and support

MonetizationService returns NotProcessedYet if the service is unavailable, the catalog entry is unknown, the player/profile is unavailable, or GrantPurchase fails. It returns PurchaseGranted only after the profile grant reports success. This is a useful fail-closed design. However, the product catalog is intentionally empty per README; there are no active verified SKUs. The reviewed source does not define a support workflow for a purchase that remains pending, a receipt identity conflict, a missing entitlement projection, or a customer request for refund. Roblox platform refund/payment authority must not be replaced by a game-side admin grant.

## 2. Findings

### OPS47-001 — No durable operator work queue for ambiguous transfer recovery

Evidence: README states process-restart recovery and operator tooling remain incomplete. MatchBackend documents ambiguous LaunchRequested state; MatchCoordinator watchers are process-local.

Impact: unresolved transfers may survive a server restart without a discoverable, owned next action. Operators cannot distinguish safe retry, wait-for-arrival, compensate, or manual escalation from a single process-local status.

Design: create a durable RecoveryCase projection keyed by domain record identity. Each case includes case type, record key, current durable state, last transition, age, correlation ID, owner, next safe action, evidence references, and status. A recovery index must support bounded enumeration and pagination; do not assume DataStore prefix scans. The authoritative record remains the domain store, and the case index is rebuildable/reconcilable.

### OPS47-002 — Operational logs lack a common correlation and redaction contract

Evidence: selected services accept Logger and emit service-specific event names/details; no common schema is present in the reviewed sources.

Impact: support cannot reliably correlate lobby, transfer, reserved-server admission, match settlement, profile, receipt, and player-facing reports. Ad hoc details risk exposing identifiers or sensitive payloads.

Design: every operational event carries CorrelationId, OperationId, DomainRecordId, Service, EventName, Severity, Environment, PlaceId, JobId, OccurredAt, SchemaVersion, and a redacted structured detail object. UserId is access-controlled and pseudonymized in broad telemetry. Never log authentication secrets, teleport credentials, chat content, full profile payloads, or raw receipt objects.

### OPS47-003 — Shutdown cleanup failures are suppressed

Evidence: both bootstrap cleanup paths pcall Destroy and discard return values/errors. MatchPlace cleanup proceeds service by service without a consolidated outcome.

Impact: a service may fail to release a profile lease, detach a receipt callback, stop an event worker, or preserve pending recovery state while shutdown appears successful.

Design: ShutdownCoordinator owns a monotonic deadline and ordered phases: stop new admission/commands, stop new work, drain bounded in-flight operations, persist recoverable pending work, release leases, detach platform callbacks, destroy dependencies in reverse order, and emit a final ShutdownReport. Each step returns structured success/pending/failure; no step is falsely reported complete. The precise timeout and whether queued BindableEvent notifications are awaited remain owner decisions from the lobby contract.

### OPS47-004 — Receipt pending states lack customer-support reconciliation

Evidence: ProcessReceipt intentionally returns NotProcessedYet when the profile or grant is unavailable. Unknown product IDs also remain unacknowledged. No support case model or operator view exists.

Impact: repeated receipt deferral may be difficult to diagnose. Support may be tempted to manually grant currency/items, creating duplicate or untraceable economic outcomes.

Design: create a read-only ReceiptCase projection keyed by PurchaseId and bound to PlayerId, ProductId, catalog revision, grant fingerprint, last attempt, and current status. Support may inspect status and evidence but cannot mark a receipt granted or fabricate a receipt. The platform receipt processor remains the sole grant authority. Any correction/refund follows platform policy and an audited approved workflow.

### OPS47-005 — No unified incident severity, ownership, or escalation lifecycle

Evidence: current source logs selected errors, but there is no shared incident taxonomy, acknowledgement owner, escalation timer, or resolution record in the reviewed project inventory.

Impact: a transient warning, player-impacting transfer stall, profile lease integrity issue, and economy duplication risk may be handled inconsistently.

Design: classify incidents by player impact, integrity risk, scope, and recoverability. Each incident has stable IncidentId, severity, affected domain, detected time, acknowledged owner, mitigation, evidence, recovery action, customer communication status, and post-incident review. Severity values and alert thresholds require operator approval; do not invent numerical SLOs.

### OPS47-006 — Admin capability and authorization boundaries are not defined

Evidence: Wave 43 establishes internal service methods must not be exposed through generic remotes; no production admin capability model is documented.

Impact: ad hoc admin commands can bypass role assignment, match outcome, profile lease, reward, receipt, or entitlement authority. Compromised accounts could cause irreversible economic or competitive harm.

Design: separate read-only diagnostics from mutation capabilities. Use least privilege, explicit role grants, short-lived scoped authorization, step-up approval for high-impact actions, two-person approval for economic adjustments, and immutable audit records. No general-purpose remote admin command. Every action is allowlisted and domain-specific.

### OPS47-007 — Recovery actions lack preconditions, fencing, and dry-run semantics

Evidence: existing transfer and settlement designs contain ambiguous states and retry ownership issues; a generic manual retry would risk racing live workers.

Impact: operator intervention can overwrite a valid late arrival, duplicate a launch, regrant a receipt, or finalize a partially settled match.

Design: every recovery action declares eligible states, evidence requirements, owner, idempotency key, fencing token/generation, expected revision, side effects, rollback/compensation, and terminal result. Default operator interface is preview-only. Commit actions require a fresh authoritative read and exact expected revision; stale actions fail closed. Some cases are inspect/escalate only and must never expose a force-complete button.

### OPS47-008 — Player support identity and evidence workflow is missing

Evidence: no support case domain is present in the reviewed source inventory.

Impact: player reports about missing progress, purchase delivery, disconnects, abuse, or match outcomes cannot be consistently routed to the owning system. Support may request excessive personal data or promise unsupported remedies.

Design: a SupportCase stores case ID, category, player reference, relevant match/purchase/operation IDs, minimal evidence, consent/notice state, status, owner, and resolution code. Support responses distinguish confirmed facts, pending reconciliation, and unavailable evidence. No chat transcript or unnecessary personal information is copied into cases.

### OPS47-009 — Operational readiness is not separated from source presence

Evidence: README lists service modules and bootstraps but also documents missing published PlaceIds, empty monetization catalog, absent maps, missing match runtime composition, and incomplete restart/operator recovery.

Impact: a repository can appear feature-rich while production operations are not ready. A green code inventory is not proof that a service is configured, observable, recoverable, or supportable.

Design: each production capability has explicit states: Designed, SourcePresent, Integrated, Configured, OperationallyObserved, Recoverable, SupportReady. Evidence must be linked to the state; source presence alone cannot advance readiness. No state is marked OperationallyObserved without authorized live operational evidence.

## 3. Proposed operations architecture

### 3.1 Domain services and projections

- RecoveryCoordinator: domain-specific recovery state machines and fenced actions.
- RecoveryCaseIndex: discoverable, rebuildable index of unresolved durable records.
- IncidentManager: severity, ownership, acknowledgement, escalation, mitigation, closure.
- SupportCaseService: player report intake and evidence routing.
- ReceiptCaseProjection: read-only view of platform receipt processing status.
- ShutdownCoordinator: bounded orderly stop and final report.
- AuditLedger: append-only actor/action/reason/before-after evidence.
- OperationsReadModel: redacted cross-domain case and service health projection.

The OperationsReadModel is not a new source of truth. It references MatchBackend, profile, settlement, receipt, and incident domain records.

### 3.2 Correlation model

A user journey can span lobby creation, map vote, transfer, admission, match, settlement, profile grant, and receipt processing. A single CorrelationId should bind the journey while each independently retryable operation has its own OperationId. Domain identity remains explicit (LobbyId, StartToken, MatchId, PurchaseId, UserId). Correlation must never replace authorization or durable ownership.

### 3.3 Recovery case lifecycle

Proposed states:
- Detected
- Classified
- AwaitingEvidence
- AwaitingOwner
- SafeAutomaticRetry
- ManualApprovalRequired
- InProgress
- Reconciled
- Compensated
- Escalated
- Closed

State transitions are domain-specific. For example, a transfer in ambiguous LaunchRequested is not automatically retryable; it first requires reserved-server arrival reconciliation and durable claim ownership. A receipt case is reconciled by the platform receipt path, not a manual grant.

### 3.4 Incident lifecycle

1. Detect from a durable state transition, bounded retry exhaustion, or operational signal.
2. Create IncidentId and correlate relevant operations.
3. Classify impact and integrity risk.
4. Assign owner and acknowledge.
5. Preserve minimal evidence and freeze unsafe automated retries if necessary.
6. Apply approved mitigation with fencing.
7. Verify durable domain state through authoritative records.
8. Communicate confirmed facts to affected players.
9. Close with reason, evidence, and follow-up.
10. Review systemic cause and link new research findings.

### 3.5 Support workflow

- Intake: player reports category and relevant in-game context; avoid requesting secrets.
- Triage: correlate MatchId, PurchaseId, or operation where available.
- Read-only diagnosis: inspect durable status and evidence.
- Resolution: explain confirmed outcome or pending platform/domain recovery.
- Escalation: integrity risk, unknown receipt/catalog mismatch, suspected exploit, or unresolved durable state.
- Closure: resolution code and minimal retention record.

Support cannot change match outcomes, role assignment, receipt acknowledgement, or profile currency through an unrestricted admin panel.

### 3.6 Administrative capability tiers

- Tier 0 — public/self-service: player-facing status and safe retry of user-owned presentation requests.
- Tier 1 — support read-only: inspect redacted cases and authoritative status.
- Tier 2 — operations recovery: execute preapproved, fenced, reversible domain recovery.
- Tier 3 — high-impact approval: audited multi-party approval for exceptional profile correction or irreversible operations.

Exact staff roles, identity provider, approval quorum, and Roblox platform affordances remain owner/platform decisions. If the platform cannot safely enforce the required approval, the action stays unavailable.

## 4. Operational dashboards and alert domains

Candidate panels:
- Transfer records by state/age and unresolved arrival roster.
- Profile load/lease/persistence pending counts.
- Match runtime startup/teardown and participant admission.
- Match settlement per-player pending/failed states.
- Receipt pending/unknown catalog/conflict cases.
- Shutdown reports and cleanup failures.
- Incident acknowledgement/age and affected cohort.
- Configuration readiness: PlaceIds, map manifest revisions, catalog IDs, feature gates.

Alerting should be based on state age, retry exhaustion, integrity conflicts, and player impact. Thresholds must be set from expected service behavior and platform constraints; no arbitrary thresholds or SLOs are invented here.

## 5. Security, privacy, and abuse controls

- No secret-bearing values in logs or support cases.
- Read-only roles cannot mutate.
- Every privileged action uses exact allowlisted action and schema.
- Require current record revision and fencing token at commit.
- Log actor, reason, approval, before/after, and operation identity.
- Do not reveal other players' private data in support views.
- Rate-limit case creation and privileged operations without blocking legitimate support.
- Preserve evidence with a defined retention/deletion policy.
- No operator tool can fabricate a Roblox receipt or bypass ProcessReceipt.
- No operator tool can force a survivor/threat victory or alter a live match outcome.

## 6. V1 operations gate

Before V1 can be called operationally ready, the project must have:
- Published and verified PlaceIds and correct universe configuration.
- Complete MatchPlace runtime composition and map content.
- Durable transfer restart recovery and operator reconciliation.
- Profile lease and transaction integrity with recovery ownership.
- Immutable reward/settlement manifests and per-player recovery.
- Real approved monetization catalog IDs and entitlement policy, if monetization is part of the release gate.
- Shared correlation/log schema and actionable alerts.
- Bounded shutdown report and unresolved-work reconciliation.
- Receipt support diagnosis and platform-compliant escalation.
- Least-privilege audited operator access.
- Support case lifecycle and player communication templates.
- Documented incident response and rollback ownership.

This is a readiness checklist, not evidence that any item is currently complete.

## 7. Deferred owner decisions

- Operator roles, identity, and approval quorum.
- Incident severity taxonomy and response targets.
- Recovery-case retention and evidence retention.
- Shutdown deadline and treatment of queued BindableEvent notifications.
- Which recovery actions may be automatic versus manual.
- Whether any profile correction is allowed and its approval requirements.
- Support categories, player-facing status detail, and escalation policy.
- Refund/support workflow consistent with Roblox platform rules.
- Alert thresholds and service-level objectives.
- Whether operations tooling is internal-only or requires an external service.

## 8. Cross-wave links

- OPS-001–OPS-007 (Wave 38): production operations and recovery baseline.
- TRANSFER findings (Waves 33, 45 and earlier): launch ambiguity, claim fencing, restart enumeration.
- DATA findings (Waves 32/42): profile lease, immutable grants, ledger bounds.
- SEC-001–SEC-009 (Wave 43): trust boundaries and privileged internal services.
- FLOW-001–FLOW-008 (Wave 44): player journey and incomplete MatchPlace composition.
- RET-010 (Wave 46): resumable settlement and support-visible pending grants.

## 9. Explicit non-actions

No game source changed. No admin panel, operator command, recovery worker, incident service, support system, dashboard, alert, refund workflow, or production action was implemented. No tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. This is a static source/design review only. V1 remains incomplete, operationally unverified, and not monetized.

# AFTERLIFE Owner Decision and Policy Versioning Contract

Date: 2026-12-26
Wave: 50
Status: Proposed API/design contract; no owner decisions approved by this document
Related research: `04 - Research/67 - V1 Owner Decision Docket and Policy Dependency Register.md`

## 1. Purpose

This contract defines how AFTERLIFE records product and operational decisions as versioned policy without allowing an undocumented assumption, source default, or assistant-authored proposal to become an approved rule.

The contract separates:
1. a decision question;
2. an owner selection;
3. formal approval;
4. a versioned policy revision;
5. design updates;
6. explicit authorization to implement;
7. evidence that implementation and operation actually occurred.

These are separate lifecycle events. Approval does not imply implementation authorization. Implementation authorization does not imply testing, deployment, or release acceptance.

## 2. Canonical decision record

A decision record MUST contain:

| Field | Meaning |
|---|---|
| DecisionId | Stable identifier such as OWNER-008 |
| Title | Short human-readable policy name |
| Domain | Product, roster, participant, map, economy, persistence, operations, release |
| Status | Unresolved, Discussed, Selected, Approved, Versioned, Designed, ImplementationAuthorized, Implemented, OperationallyObserved, ReleaseAccepted |
| SelectedOptionId | Stable option key; null while unresolved |
| SelectedOptionText | Exact approved policy text |
| Rationale | Owner-provided reason and trade-offs |
| Scope | V1, post-V1, map-specific, mode-specific, environment-specific |
| Approver | Explicit owner/authority identity or role |
| ApprovedAt | Timestamp supplied/confirmed in the approval record |
| PolicyVersion | Immutable semantic or monotonically increasing revision |
| EffectiveFrom | New match/session boundary or migration boundary |
| Supersedes | Previous decision/policy revision, if any |
| AffectedArtifacts | Contracts, modules, maps, UI, configuration, release gates |
| CompatibilityPlan | How in-flight and existing records are treated |
| MigrationPlan | Required data/content migration, or explicit none |
| RollbackPlan | Safe reversal/forward-fix strategy |
| ImplementationAuthorization | Separate explicit authorization reference; absent by default |
| EvidenceRefs | GitHub paths/commit references and operational evidence references |

A missing field MUST remain explicitly unknown or null. It MUST NOT be filled with a plausible guess.

## 3. Decision status semantics

- **Unresolved:** no selected option.
- **Discussed:** options and consequences documented.
- **Selected:** an owner preference is expressed, but approval metadata or impact reconciliation is incomplete.
- **Approved:** explicit authority, scope, rationale, and approval time are recorded.
- **Versioned:** approved text is frozen as a policy revision with effective boundary.
- **Designed:** dependent API/design artifacts are reconciled to that revision.
- **ImplementationAuthorized:** separate explicit authorization to modify source exists.
- **Implemented:** source changes exist and are linked to the decision; this status alone does not claim tests or runtime success.
- **OperationallyObserved:** approved operational evidence exists for the intended environment.
- **ReleaseAccepted:** owner accepts the release evidence and remaining risk.

Statuses are not inferred from GitHub commit existence. A document commit can update design without changing the decision status beyond Discussed.

## 4. Immutable policy snapshot

Every match-scoped operation that can affect gameplay fairness, terminal outcome, settlement, or player entitlement MUST be attributable to an immutable policy snapshot.

Proposed snapshot envelope:

| Field | Type / constraint |
|---|---|
| PolicySnapshotId | Stable unique identifier |
| MatchId | Durable match identity |
| DecisionSetRevision | Immutable revision of all applicable decisions |
| PolicyEntries | Sorted list of DecisionId + PolicyVersion + selected option |
| MapManifestId / Version | Exact map content revision |
| RewardPolicyId / Version | Exact reward policy, when applicable |
| OutcomePolicyId / Version | Exact outcome policy, when applicable |
| DisconnectPolicyId / Version | Exact participant policy, when applicable |
| RosterPolicyVersion | Exact roster rules |
| MonetizationCatalogVersion | Exact catalog revision for purchase entitlement context |
| CreatedAt | Server-authored timestamp |
| Fingerprint | Canonical digest of immutable snapshot payload |

The snapshot is captured before the match begins and remains immutable for the life of that match. A policy update MUST NOT silently rewrite an in-flight match's rules. New policy becomes effective only at the declared boundary. Emergency termination or migration requires an explicit separately versioned procedure.

The snapshot is an attribution mechanism, not a distributed transaction or proof that each downstream effect succeeded.

## 5. Versioning and compatibility rules

1. Policy revisions are append-only. Never overwrite the meaning of a prior version.
2. A change to semantics creates a new version even if the public label remains the same.
3. Corrective spelling or non-semantic editorial changes may be documented without a policy version bump only when explicitly classified as non-semantic.
4. Every persisted result that depends on policy records the relevant version(s).
5. Replay/reconciliation uses the original policy snapshot, not the newest global policy.
6. A missing historical policy version is an integrity/recovery case; do not substitute current defaults.
7. Version comparison must not imply that all policies share one global release cadence.
8. A policy may be scoped to a map, mode, place, environment, or match cohort only when that scope is explicit.
9. Conflicting applicable policy versions must fail closed or enter an owned reconciliation path; no arbitrary “latest wins” resolution.
10. A policy revision does not grant source implementation permission.

## 6. Selection and approval protocol

1. Present the decision question and neutral options.
2. Identify evidence, current behavior, unknowns, dependencies, reversibility, and release impact.
3. Capture the owner's explicit selection.
4. Confirm the selection if language is ambiguous or several policies are bundled.
5. Record approver, rationale, scope, approval date, and effective boundary.
6. Assign immutable PolicyVersion and update the affected-artifact index.
7. Reconcile dependent design contracts and identify conflicts.
8. Request separate implementation authorization if source changes are desired.
9. Do not mark Implemented, OperationallyObserved, or ReleaseAccepted without corresponding evidence.

One response may approve a clearly enumerated set of decisions only if each selection is unambiguous. An approval of one decision does not imply approval of adjacent decisions.

## 7. Policy conflict and supersession

When two artifacts disagree:
- preserve both source statements and identify their provenance;
- identify whether one is current source behavior, a historical design draft, a proposed contract, or an approved policy;
- do not silently resolve the conflict by recency alone;
- create or reference a DecisionId;
- keep runtime configuration guarded until an approved resolution exists;
- when approved, supersede the older policy explicitly and document effective boundaries.

A source constant or current behavior may be documented as a provisional default, never as an owner decision without explicit approval evidence.

## 8. Cross-system policy binding

| Policy domain | Must be bound to |
|---|---|
| Roster/readiness | Lobby admission, roster snapshot, MatchBackend transfer, MatchArrival, role assignment, objective thresholds |
| Threat model | Role assignment, Threat controller, fallback, disconnect, map balance |
| Participant lifecycle | Match phase, disconnect/rejoin, objective eligibility, settlement, return routing |
| Map/outcome | Map manifest, objective graph, escape records, outcome resolution, rewards |
| Reward/progression | Match settlement, profile transaction, XP/Level curve, achievements, statistics |
| Monetization | SKU catalog fingerprint, receipt grant, entitlement projection, support case |
| Transfer/recovery | Transfer attempt, launch claim, arrival, reconciliation, return |
| Operations | Shutdown deadline, cleanup report, recovery authority, audit and incident workflow |
| Release | Place configuration, catalog/assets, integration evidence, operational recovery, owner acceptance |

Every consumer MUST declare which policy version it reads. Hidden dependence on mutable global defaults is prohibited for match-critical policy.

## 9. Match settlement and receipt correlation

A final MatchSettlementManifest SHOULD reference:
- MatchId and PolicySnapshotId;
- immutable terminal outcome and per-player evidence;
- map manifest and outcome policy versions;
- each player's participant state and verified escape evidence;
- reward policy and progression policy versions;
- stable per-player transaction identities;
- payload fingerprints and expected effects;
- settlement status and reconciliation ownership.

Receipt processing SHOULD reference:
- receipt identity;
- product ID and immutable catalog fingerprint;
- expected entitlement/grant payload fingerprint;
- player profile lease identity/revision;
- grant transaction identity;
- processing status and reconciliation case, if needed.

These references bind a decision to an effect; they do not promise cross-DataStore atomicity. Every durable effect still requires independent idempotency and reconciliation semantics.

## 10. Audit, privacy, and support

Decision and policy audit records SHOULD include actor/approver role, action, timestamp, prior revision, new revision, rationale, and affected artifacts. Operational records must use the project's redaction and least-privilege rules from Wave 47. Do not copy raw player payloads, private support content, or unnecessary personal data into policy documents.

Support staff may inspect policy versions and read-only case projections only within authorized scope. Support tooling MUST NOT invent receipts, grant currency, force match outcomes, or rewrite historical policy.

## 11. Failure behavior

- Missing policy: fail closed before the affected operation begins, or route to an explicit recovery case if the operation is already in progress.
- Invalid version/fingerprint: reject the operation and preserve evidence.
- Conflicting policy: do not select one implicitly.
- Policy unavailable during replay: retain the durable intent and defer reconciliation; do not substitute current values.
- Policy change during a match: keep the match's immutable snapshot.
- Partial downstream application: use effect-level idempotency and owned reconciliation.
- Unauthorized implementation request: continue design only and leave source unchanged.

## 12. Acceptance criteria for this contract

A future design is conformant only when:
- every owner decision has a stable ID and explicit status;
- no unresolved policy is represented as approved;
- every approved policy has an immutable version and effective boundary;
- match-critical operations bind to a policy snapshot;
- settlement and receipt records retain policy/catalog fingerprints;
- replay uses the original policy revision;
- policy changes do not mutate in-flight matches;
- conflicts and missing versions fail closed or enter owned recovery;
- implementation authorization is distinct from policy approval;
- evidence claims distinguish source presence, integration, configuration, operational observation, and release acceptance.

## 13. Non-actions

This contract does not approve any owner decision, create a policy value, modify source, configure Creator Hub, run tests, or authorize playtesting.

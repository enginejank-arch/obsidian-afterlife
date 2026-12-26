# AFTERLIFE V1 Data Ownership and Persistence Topology Review

Date: 2026-12-26
Wave: 51
Status: GitHub-only static source and design review
Scope: Durable records, in-memory projections, source-of-truth boundaries, writer authority, leases, idempotency, retention, reconciliation, and cross-place handoff
Owner decisions: Wave 50 OWNER-001–OWNER-032 remain unresolved unless separately approved

## 1. Executive summary

Wave 51 translates the current source inventory and Waves 32–50 into a record-centric persistence topology. The key design principle is that every fact must have one authoritative owner, while derived views and recovery indexes remain rebuildable projections. A record's storage location does not automatically make it authoritative; authority comes from the contract that controls valid transitions and writes.

Current source contains three clear durable domains:
- `AFTERLIFE_PlayerProfiles_v1`: per-user profile aggregate, session lock, reward transaction ledger, and purchase receipt ledger, owned by PlayerDataService.
- `AFTERLIFE_MatchTransfers_v1`: lobby-keyed durable transfer/admission record, owned by MatchBackend.
- `AFTERLIFE_RoleHistory_v1`: per-user role history plus per-match assignment/finalization records, owned by RoleHistoryStore.

LobbyService is explicitly in-memory. ObjectiveService, MatchService, MatchRuntimeService, MapLoader, RewardService, participant state, escape evidence, and settlement orchestration do not yet form a complete durable match record topology. The existence of a match snapshot or a reward service does not prove that match outcomes and all effects can be reconstructed after a process restart.

The proposed target design separates:
1. durable domain authority;
2. ephemeral match execution state;
3. immutable match policy/content snapshots;
4. durable settlement intent and per-effect idempotency;
5. derived recovery/operations indexes;
6. privacy-minimized telemetry and support projections.

No store names, schemas, retention values, partitioning strategy, new DataStore, migration, or writer authority is implemented by this wave. New durable records below are design proposals pending owner approval and implementation authorization.

## 2. Reviewed source revisions

Game repository `enginejank-arch/Afterlife`, branch `main`:
- `README.md` — blob `e78af69e82a8ab760246ffa5a4b4bc7d7cc80345`
- `PlayerDataService.lua` — `39db028aaa85765a59c258b491f8d1ef3152cce1`
- `MatchBackend.lua` — `d4d8e581b1ebe3cde596a06b159c9cc747c73732`
- `LobbyService.lua` — `7a26d1dbfe7de81c324168119a7e824b07d2c2d9`
- `RoleHistoryStore.lua` — `7115464b6ed993e3a9017a5c3a8e4db6b6771857`
- `MonetizationService.lua` — `0b28a7635a68b47e08b1a06be74638eefd1d7eec`
- `MatchCoordinator.lua` — `f920868092cd3fde3b323773463f258792b4d814`
- `ObjectiveService.lua` — `6cf58331294e03b98fd484dea1b0fa542c2a438e`
- `RewardService.lua` — `e0ff47e3291d6496f44963cdd706b6e1a11c5de7`

Vault baseline: Waves 32–50, especially 32–34, 36, 38–39, 42–49, and Wave 50 OWNER decision docket.

## 3. Current persistence inventory

### 3.1 Player profile aggregate

**Source fact:** PlayerDataService opens `AFTERLIFE_PlayerProfiles_v1` and addresses a user key. Profile fields include SchemaVersion, Revision, Currency, Experience, Level, Stats, OwnedCosmetics, EquippedCosmetics, RewardTransactions, Receipts, SessionLock, and LastUpdatedAt. UpdateAsync is used for lease and grant operations.

**Authority:** PlayerDataService is the only reviewed service that mutates this aggregate. PlayerProfileSessionService coordinates when a Player has a loaded session but is not itself the durable data authority.

**Current limitations carried forward:**
- profile schema version is 1;
- lease ownership uses JobId and expiry; Wave 32 already identifies need for stronger per-session token/generation fencing and stale-worker protection;
- reward replay metadata records Type/AppliedAt but does not yet bind the complete immutable grant payload fingerprint;
- receipt metadata records product identity, but Wave 35/48 identify need for complete catalog/grant fingerprint and reconciliation;
- Experience grants do not derive Level;
- dynamic maps and ledgers need growth/bounds policy;
- corrupt/unsupported schema and migration/quarantine behavior remain design concerns.

**Target boundary:** Keep one per-user authoritative profile aggregate unless a later measured platform constraint justifies a split. All persistent economy/progression mutations require the current profile lease and a stable idempotency key plus canonical payload fingerprint. No other service writes profile fields directly.

### 3.2 Match transfer record

**Source fact:** MatchBackend opens `AFTERLIFE_MatchTransfers_v1`, with a key derived from LobbyId. It uses GetAsync/UpdateAsync for durable transfer records. The record includes match identity, reserved server routing, roster, arrivals/failures, attempts, and transfer state.

**Authority:** MatchBackend owns transfer state and transfer transition monotonicity. MatchCoordinator owns orchestration/watchers, not the durable record itself. LobbyService owns lobby membership/state in memory; it must not become a competing transfer authority.

**Current limitations carried forward:** LaunchRequested can be ambiguous across process crash; process-local watchers cannot discover all unresolved records after restart; durable retry claims and lifecycle fencing need explicit attempt ownership; a durable enumeration/index/recovery queue is not established by reviewed source.

**Target boundary:** Preserve the MatchBackend record as transfer/admission source of truth. Any recovery index is a derived, rebuildable work-discovery projection. Recovery must re-read and conditionally claim the authoritative record before action. The owner decision for missing arrivals and cancellation remains unresolved.

### 3.3 Role history and match assignment record

**Source fact:** RoleHistoryStore opens `AFTERLIFE_RoleHistory_v1`, with per-user keys and per-match keys. It uses UpdateAsync compare/commit for role selection and stores version, threat count, last Threat timestamp/match, and waiting-since metadata. It exposes per-match assignment/finalization operations.

**Authority:** RoleHistoryStore owns durable fairness history and match assignment commitment. RoleService owns assignment decision orchestration and must not write its own shadow copy.

**Target boundary:** Keep per-user fairness history and per-match assignment/finalization record under one contract. The policy deciding whether cancelled/aborted matches count remains OWNER-023. MatchId must be stable across retries. Assignment and finalization must be idempotent and revision-fenced.

### 3.4 Lobby state

**Source fact:** LobbyService explicitly documents authoritative in-memory Waiting Room lobby state. It creates snapshots with membership, host, privacy, capacity, map, state, revision, timestamps. It does not use DataStore.

**Authority:** LobbyService owns live lobby state in the process. MatchBackend owns durable transfer state after transfer preparation. Do not describe the in-memory lobby as a durable lobby record.

**Target boundary:** A durable lobby store is not automatically required for V1. The owner must decide retention/recovery requirements (OWNER-004/005). Transfer record remains the authoritative durable handoff. If durable lobby history is later added, it must be a separate append-only/audit projection or explicit authority—not a second mutable copy of live lobby state.

### 3.5 Match execution and objective state

**Source fact:** MatchService and ObjectiveService maintain match runtime snapshots/state in memory. ObjectiveService tracks objective progress, contributors, and interaction identifiers with bounded in-memory idempotency. MatchService currently derives a SurvivorVictory outcome from a global FinalEscapeComplete flag (Wave 45 finding). MatchPlace runtime composition is still absent from the bootstrap.

**Authority:** During a live server session, MatchService should own the authoritative match lifecycle projection; ObjectiveService owns objective execution state; trusted map adapters own validation of physical interactions before progress is submitted. None of these currently establishes a durable, restart-recoverable match execution ledger.

**Target boundary:** Match execution may remain ephemeral if a durable settlement intent is committed before any irreversible persistent effects and if interruption policy is explicit. If restart continuation is a product requirement, it requires a separate owner-approved durable checkpoint design. Do not assume a DataStore write on every objective progress update is required or desirable.

### 3.6 Settlement and player progression

**Source fact:** RewardService requires an injected RewardPolicy and calls PlayerDataService to grant rewards. It is not fully composed in MatchPlace. No authoritative ProgressionService/AchievementService or durable MatchSettlementManifest is present in the reviewed baseline.

**Authority proposal:** MatchService produces verified terminal facts; a settlement coordinator freezes them into an immutable MatchSettlementManifest; RewardService calculates effects under the referenced RewardPolicy; PlayerDataService commits each player effect under the current profile lease. The manifest is the durable settlement intent, not a substitute for the profile's authoritative balance.

**Open dependency:** OWNER-016 escape aggregation, OWNER-020 profile/receipt ownership, OWNER-021 settlement authority, OWNER-022 RewardPolicy/progression, OWNER-023 role-history finalization.

### 3.7 Monetization receipts and entitlements

**Source fact:** MonetizationService owns MarketplaceService.ProcessReceipt for each server process, delegates persistent grants to PlayerDataService, and checks gamepass ownership server-side. The catalog is intentionally empty. Receipt identities are stored inside the player profile aggregate.

**Authority:** MonetizationService owns receipt callback processing semantics; PlayerDataService owns the durable receipt/grant effect. A catalog revision/fingerprint must be bound to the grant. Entitlement projections may be cached but cannot become purchase authority.

**Target boundary:** Maintain one ProcessReceipt callback owner per server. Never create a separate service that can independently grant the same receipt. Reconciliation must compare receipt identity, ProductId, immutable catalog/grant fingerprint, profile transaction, and resulting entitlement. OWNER-024–026 and OWNER-030 remain unresolved.

## 4. Target record ownership matrix

| Record / projection | Proposed source of truth | Authorized writer | Readers | Durability | Reconciliation owner |
|---|---|---|---|---|---|
| Live Lobby | LobbyService in-memory state | LobbyService | Lobby UI, MatchCoordinator | Ephemeral | LobbyService lifecycle; no durable replay implied |
| TransferRecord | MatchBackend DataStore record | MatchBackend transition API | MatchCoordinator, MatchArrivalService, recovery | Durable | MatchBackend + authorized recovery owner |
| PlayerProfile | PlayerDataService profile aggregate | PlayerDataService under lease | profile session, rewards, progression, monetization | Durable | PlayerDataService + recovery workflow |
| RoleHistory | RoleHistoryStore per-user record | RoleHistoryStore compare/commit API | RoleService | Durable | RoleHistoryStore |
| RoleMatchRecord | RoleHistoryStore per-match record | RoleHistoryStore | RoleService, MatchService, recovery | Durable | RoleHistoryStore |
| MatchRuntimeSnapshot | MatchService | MatchService only | ObjectiveService, presentation, settlement producer | Ephemeral | Match runtime owner; restart continuation unresolved |
| ObjectiveRuntime | ObjectiveService | ObjectiveService via trusted adapter calls | MatchService, UI projection | Ephemeral | Match runtime owner; no persistent source currently |
| EscapeEvidence | Proposed MatchService/EscapeSession authority | Server-owned escape adjudicator | OutcomePolicy, settlement | Match-lifetime authoritative; durability policy unresolved | Match settlement/recovery owner |
| PolicySnapshot | Proposed immutable match-scoped record | Match bootstrap/snapshot authority | All match-critical services | Durable or recoverably retained; storage placement unresolved | Policy registry owner |
| MapManifest | Versioned content artifact | Content/release owner | MapLoader, objective validators, operators | Versioned content source | Content/release owner |
| MatchSettlementManifest | Proposed durable immutable intent | Settlement coordinator | RewardService, progression, operations | Durable | Settlement/recovery owner |
| PlayerRewardEffect | PlayerDataService ledger entry | PlayerDataService under lease | RewardService, support | Durable | PlayerDataService |
| PurchaseReceiptEffect | PlayerDataService Receipts ledger | PlayerDataService under lease, invoked by MonetizationService | MonetizationService, support | Durable | Monetization/receipt owner |
| EntitlementProjection | Derived from profile + verified platform ownership | Entitlement projection service | UI/gameplay gates | Rebuildable/cacheable | MonetizationService |
| RecoveryCase | Proposed derived operational index | Recovery indexer; authorized case action owner | Operators/support | Durable index, rebuildable | Domain owner validates source record |
| Incident/AuditRecord | Proposed append-only operations ledger | Authorized operations services | Authorized operators | Durable | Operations owner |
| Progression/Achievement projection | Profile fields or explicitly separated authoritative store (decision pending) | ProgressionService after settlement verification | UI, profile | Durable | Progression owner |

This matrix is a target contract proposal. It does not assert that proposed records or services exist.

## 5. Record envelope and concurrency model

### 5.1 Common identity envelope

Durable domain records SHOULD carry:
- RecordType and SchemaVersion;
- RecordId and PartitionKey;
- AggregateId (UserId, MatchId, LobbyId, or ReceiptId as appropriate);
- Revision (monotonic within that record);
- CreatedAt / UpdatedAt (server-authored);
- OwnerGeneration or LeaseToken where a live owner exists;
- CorrelationId and OperationId;
- PolicySnapshotId / PolicyVersion references when applicable;
- PayloadFingerprint for immutable command/intent;
- State and LastTransitionId;
- RecoveryStatus or a discoverable recovery reference where needed.

Only fields meaningful to that domain should be included. Do not create a giant shared object with mutable copies of every domain fact.

### 5.2 Single-writer and fencing principles

- Every mutable durable aggregate has one logical writer authority.
- Physical retries may invoke UpdateAsync transform multiple times; transforms must be deterministic, non-yielding, and free of external side effects.
- Every claim/lease has a unique token or generation, not only a process JobId.
- Every worker captures the exact record revision and owner token it is authorized to advance.
- After every yield, re-read/revalidate current ownership before side effects.
- A stale worker must become a no-op; it must never release or overwrite a newer owner's lease.
- Revision comparison and state transition validation occur inside the authoritative atomic update.
- A failed write with unknown final outcome is reconciled by re-reading the record and comparing identity/fingerprint/revision, not by blindly retrying a non-idempotent action.
- In-memory caches are projections; a cache revision lower than durable revision cannot be committed.

### 5.3 Idempotency keys and fingerprints

Every externally retried durable command needs:
- stable operation/transaction identity;
- canonical payload fingerprint;
- expected aggregate and policy version;
- explicit result state (Applied, AlreadyAppliedSamePayload, ConflictDifferentPayload, Retryable, TerminalFailure);
- reconciliation owner.

A repeated identity with the same fingerprint is a replay. The same identity with a different fingerprint is an integrity conflict, not a successful duplicate.

Candidate identity patterns (proposals, not current implementation):
- reward effect: MatchId + UserId + RewardEffectType + PolicyVersion;
- receipt effect: platform ReceiptId + catalog fingerprint;
- settlement intent: MatchId + settlement schema/policy revision;
- role finalization: MatchId + finalization operation ID;
- transfer attempt: LobbyId + MatchId + attempt token;
- objective interaction: MatchId + UserId + ObjectiveId + interaction nonce.

The canonical key encoding and retention bounds remain design details to reconcile with the relevant service contracts.

## 6. Cross-place handoff and ownership transfer

A place transition is not an atomic transaction across LobbyPlace and MatchPlace. The design must treat it as a protocol:
1. Lobby owner freezes an immutable roster and policy/config snapshot reference.
2. MatchBackend commits a durable transfer intent with unique MatchId and attempt ownership.
3. Teleport is attempted; result may be ambiguous.
4. MatchPlace validates place/source/reserved-server/MatchId/roster authority against the durable record.
5. MatchArrival records each player admission idempotently.
6. Profile session ownership is acquired by the destination server only under lease/fencing rules.
7. Runtime starts only after durable roster and profile readiness barriers.
8. Terminal match facts are frozen into settlement intent before profile effects.
9. Profile effects commit independently and idempotently.
10. Return routing is a separate idempotent transfer intent.

No server may infer that a player is admitted merely because TeleportAsync returned, or that a match completed because a process-local callback fired. Transfer and profile leases are distinct ownership domains; one does not imply the other.

## 7. Recovery topology

RecoveryCase is a discovery and work ownership projection, not a new source of truth.

A RecoveryCase should contain:
- CaseId, case type, domain record reference;
- current source record revision/state;
- first observed and last observed timestamps;
- correlation/operation identity;
- risk/severity classification (policy pending);
- safe next-action candidates;
- assigned owner/claim token;
- evidence references and redacted diagnostic context;
- status: Open, Claimed, Waiting, Resolved, Escalated, Closed;
- resolution record and audit reference.

Recovery algorithm:
1. Discover candidate record or index entry.
2. Read authoritative domain record.
3. Re-evaluate whether recovery is still required.
4. Claim recovery work with unique token and expected revision.
5. Revalidate source record and policy snapshot.
6. Execute only a permitted idempotent transition.
7. Re-read source record and verify resulting state/fingerprint.
8. Close or reschedule the case; preserve ambiguous outcomes for reconciliation.
9. Record operator action and evidence.

No prefix-scan assumption is allowed. Indexes must be bounded, partitioned, paginated, and rebuildable using an explicit discovery strategy. Index staleness cannot authorize a mutation.

## 8. Retention and growth policy

Retention is unresolved. The design separates:
- **Operationally required durable state:** active transfer records, profiles, receipts, role history, settlement intents, unresolved recovery cases.
- **Audit/support evidence:** append-only or tamper-evident records with owner-approved retention.
- **Derived caches/indexes:** rebuildable and eligible for shorter retention.
- **Ephemeral runtime state:** in-memory match/lobby/objective state, discarded only under lifecycle rules.
- **Historical analytics:** privacy-minimized aggregate data under a separately approved policy.

No numeric TTL, maximum ledger size, profile compaction interval, case retention, audit retention, or deletion schedule is selected. OWNER-005 and OWNER-029 must be resolved before retention configuration. Ledger growth and compaction must preserve replay protection; deleting idempotency history without an alternate tombstone/archive design can re-enable duplicate grants.

## 9. Unresolved architecture questions

1. Should a MatchSettlementManifest be stored in a dedicated match settlement store or a durable partitioned journal? The owner must approve operational/recovery constraints before choosing a platform layout.
2. Does V1 require match restart continuation, or only durable settlement/reconciliation after process loss?
3. Should RecoveryCase index be DataStore-backed, external operator storage, or another bounded platform-supported mechanism?
4. Are profile progression/achievement facts kept in the profile aggregate or split after measured size/consistency needs?
5. What is the policy snapshot retention horizon needed to explain historical matches, receipts, and support cases?
6. What durable lobby history is required, if any, beyond the transfer record?
7. Which objective/escape facts must survive process loss versus only be included in a settlement manifest?
8. Which role-history finalization states require operator reconciliation?
9. How are schema migrations rolled forward/back safely with live leases?
10. Which store partitions and request budgets are required for the eventual recovery index and settlement journal?

These questions remain unresolved. The current evidence is insufficient to pick storage names, keys, retention, or migration strategy.

## 10. Decision dependencies

- OWNER-004/005: lobby lifecycle persistence and retention.
- OWNER-007/008/009/010/011/012: transfer/participant/return state transitions.
- OWNER-016/017: escape/objective evidence and terminal outcomes.
- OWNER-020: profile and receipt ownership.
- OWNER-021/022/023: settlement, progression, and role finalization.
- OWNER-027/028/029/030: shutdown, recovery authority, alerting, support, and retention.
- OWNER-031/032: production configuration and release evidence.

## 11. Deferred ideas

- A machine-readable record catalog generated from the domain ownership matrix.
- A policy snapshot diff view linked to each match's support case.
- A recovery case timeline showing source revisions and claims.
- Profile ledger compaction using stable tombstones and archived fingerprints.
- A bounded append-only match event journal for post-incident reconstruction.
- Separate read models for lobby discovery, leaderboards, cosmetics, and player history.
- Privacy-minimized aggregate telemetry with explicit event schema versions.
- DataStore budget-aware recovery scheduler and per-domain backpressure.
- Operator dry-run plans that explain proposed state transitions without mutating records.
- Schema compatibility matrix across old/new server versions during rolling deployment.

## 12. Explicit non-actions

No DataStore, schema, key, index, migration, service, or source file was added or changed. No retention value or owner decision was invented. No tests, Studio session, runtime simulation, publishing, deployment, or playtesting occurred. The proposed topology is a design artifact only.

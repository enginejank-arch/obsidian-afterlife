# AFTERLIFE — Role-History Saga Ownership, Recovery, and Retention Design

Date: 2026-12-26  
Review mode: GitHub-only static source/design review  
Game source: `enginejank-arch/Afterlife`, `main` at `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`  
Reviewed source blobs: RoleHistoryStore `7115464b6ed993e3a9017a5c3a8e4db6b6771857`; RoleService `4066f18cebda284f7454a3d0e035ac3d2450052f`  
Status: Design findings and recovery contract only; no implementation or runtime verification.

## 1. Executive summary

RoleService and RoleHistoryStore implement a durable two-key selection saga:
1. reserve a match key as Pending;
2. compare-and-commit the selected user's history using an expected version;
3. mark the match key Committed;
4. later clear the match key during FinalizeMatch.

The design correctly recognizes that DataStore cannot atomically update two keys together and uses per-user versioning plus LastThreatMatchId for idempotency. The remaining risk is not the basic happy path; it is ownership ambiguity across retries, process restarts, finalization, malformed records, and service teardown.

This document adds a unique claim-generation requirement, an independently discoverable recovery record, terminal retention semantics, schema validation, and post-yield lifecycle fencing. It does not alter source.

## 2. Source behavior reviewed

### Existing positive controls
- Candidate UserIds are validated, deduplicated, and sorted.
- RoleService ranks never-threatened players first, then older LastThreatAt, then WaitingSince, with randomized tie-breaking.
- RoleHistoryStore stores per-user Version and LastThreatMatchId.
- A match-scoped Pending/Committed record reserves the candidate before per-user history mutation.
- A repeated per-user update for the same MatchId does not increment ThreatCount again while LastThreatMatchId still matches.
- RoleService publishes in-memory assignments only after CommitSelection succeeds.
- DataStore calls are protected with pcall and bounded retry attempts.

### Existing protocol gaps

**ROLE-005 refinement — Retryable claim replacement has no unique ownership token.**  
The match-key UpdateAsync allows a new candidate to replace a record whose State is Retryable. The per-user history update may be yielding while another attempt claims the same MatchId. Finalization currently checks the selected UserId and state, but does not compare a unique claim generation/token. If a successor claim reuses the same UserId, a stale predecessor can potentially finalize the successor's claim. UserId equality is not sufficient to prove worker ownership.

**ROLE-006 refinement — no independent durable Pending-claim enumerator/reconciler.**  
Pending state is discovered only when AssignRoles is called again for the same MatchId. There is no standalone durable queue/index or recovery owner that guarantees abandoned claims are revisited. A process stop after Pending can leave the claim indefinitely unresolved if no caller repeats the same operation.

**ROLE-002 refinement — immediate RemoveAsync destroys the terminal match reservation.**  
FinalizeMatch calls ClearMatchSelection, which removes the match key. This removes durable proof that the MatchId was assigned/finalized. In-memory RoleService guards do not survive process restart. The wider match lifecycle may prevent reuse, but that invariant is not represented in this store contract.

**ROLE-001 refinement — the per-user idempotency marker is a single latest-match field.**  
LastThreatMatchId is overwritten by a later role assignment. It is useful for retrying the current saga, but it is not a durable history of all finalized MatchIds. Correctness therefore depends on preventing old claims from reopening after later assignments and on retaining match-scoped terminal evidence.

**ROLE-008 (new) — record schema is normalized permissively instead of validated/quarantined.**  
copyRecord silently replaces malformed numeric fields with defaults and ignores unsupported structure. This may mask corruption or incompatible schema changes as a valid zero-history record. GetMatchSelection also returns selected fields without a complete versioned schema check. A corrupt or old record needs an explicit quarantine/recovery disposition, not silent fairness-state reset.

**ROLE-009 (new) — yielding store operations are not fenced against service destruction.**  
GetSnapshot retries after task.wait and then continues its loop without rechecking _destroyed. A store operation already in flight can resume after Destroy and continue DataStore work or return a result to a caller whose lifecycle has ended. The match owner needs an operation generation/token and post-yield validation.

## 3. Required durable record model

### Match selection record

Proposed logical fields:

| Field | Meaning |
|---|---|
| SchemaVersion | Record schema version. |
| MatchId | Immutable match identity, checked against key. |
| State | Pending, Retryable, Committed, Finalized, or Expired. |
| SelectedUserId | Candidate reserved by this claim. |
| ClaimToken | Unique opaque ownership token for one claim attempt. |
| ClaimGeneration | Monotonic generation incremented for each successor claim. |
| CreatedAt / UpdatedAt | Server-side timestamps for diagnostics and policy. |
| UserHistoryApplied | Explicit saga step marker; informational, reconciled against per-user record. |
| HistoryVersionBefore / After | Expected and resulting user-history versions where known. |
| CommittedAt | Durable commit timestamp. |
| FinalizedAt | Durable terminal timestamp. |
| RetainUntil | Owner-approved terminal retention deadline; not inferred from code. |
| LastFailureCode | Bounded non-sensitive failure classification. |

ClaimToken must be generated by the server-side operation before the claim. It must not be derived from UserId or MatchId alone. Every transition must compare MatchId, SelectedUserId, ClaimToken, ClaimGeneration, and expected State inside UpdateAsync. A stale worker whose token/generation no longer matches must be unable to modify or finalize the successor record.

Retryable is not a global permission to overwrite blindly. A successor may claim only through a compare-and-swap transition that advances ClaimGeneration and records a new token. The predecessor's token becomes permanently stale.

### Per-user history record

Proposed logical fields:
- SchemaVersion;
- Version;
- ThreatCount;
- LastThreatAt;
- LastThreatMatchId;
- WaitingSince;
- optional bounded migration metadata.

Per-user update must carry the active MatchId and ClaimToken/Generation context in the operation's decision record, even if the durable user record only needs MatchId for idempotency. The match record remains the authoritative saga ownership proof. A per-user record must never be mutated by an operation that has lost its match claim.

## 4. Saga state machine and crash-point recovery

| State / crash point | Durable evidence | Recovery action |
|---|---|---|
| No claim | No match record | A new assignment attempt may select and claim. |
| Pending, before user mutation | Claim token/generation | Reconciler verifies match is still eligible and resumes only this claim. |
| Pending, user mutation may have committed | Match claim plus per-user LastThreatMatchId/version | Reconcile user record; do not increment twice. |
| User mutation applied, before match Committed | Per-user LastThreatMatchId equals MatchId; match claim still Pending | Token-fenced finalization to Committed. |
| Retryable after version conflict | Explicit Retryable with prior generation | New attempt advances generation and uses a new token; stale worker is fenced. |
| Committed | SelectedUserId and claim identity retained | Return the same selection on duplicate calls; never select a different candidate. |
| Finalized | Terminal marker retained | Reject all duplicate AssignRoles for the same MatchId. |
| Expired | Terminal/archival disposition | Reject reuse; any data compaction must preserve a tombstone or equivalent uniqueness proof. |

The reconciler must use the authoritative match lifecycle record to determine whether a Pending claim is still eligible. It must not invent a new candidate merely because a claim is old. Age alone is not proof that the old worker stopped; only token/generation fencing permits safe successor ownership.

### Recovery ownership

One durable owner must be named:
- MatchBackend / transfer coordinator owns the durable match identity and can enumerate resumable match records; or
- a dedicated role-history reconciliation coordinator consumes a durable pending index linked to authoritative match records.

RoleService's next AssignRoles call is a useful idempotent retry path but is not a complete recovery system by itself.

A pending index is only a discovery aid. The match selection record remains authoritative. Index writes may be duplicated or delayed and must be repairable by reconciliation.

## 5. Finalization and retention

Do not immediately RemoveAsync the only durable MatchId reservation after a successful assignment. Prefer Finalized state with a terminal marker and an owner-approved retention/compaction policy.

Required invariants:
1. A MatchId is never assigned to a second candidate after Committed, Finalized, or Expired.
2. Duplicate AssignRoles for a terminal MatchId returns a stable terminal result, not a new selection.
3. A match cannot be marked Finalized while a Pending claim or unresolved history mutation exists.
4. Cleanup failure remains visible and retryable; local assignment cleanup and durable selection finalization are separate operations.
5. Retention/compaction preserves uniqueness evidence for at least the maximum possible replay/recovery horizon. The exact interval is an owner decision and must not be guessed.
6. If tombstones are compacted, the system needs a separate durable uniqueness authority that prevents old MatchIds from being reused.

## 6. Schema, migration, and corruption handling

- Add SchemaVersion to both record families.
- Validate field types, numeric bounds, state enum, key/record identity, timestamps, and required fields before using a record.
- Do not silently coerce malformed history to zero and continue selection.
- Distinguish absent record (valid new user) from malformed record (quarantine/repair required).
- Migration must be idempotent and preserve ThreatCount, LastThreatMatchId, Version, and waiting fairness semantics.
- Unknown future schema versions fail closed and surface a non-sensitive operator disposition.
- Never log raw tokens or unnecessary player data. Diagnostics may include MatchId, schema version, state, generation, failure code, and non-secret timestamps.
- A repair process must preserve the original record for audit and require explicit rules for whether fairness history is reconstructed, frozen, or reset.

## 7. Lifecycle fencing and shutdown

Each RoleHistoryStore instance should have a service generation. Each public operation captures the current generation before its first yield. After every task.wait, DataStore yield, or retry boundary, it must verify:
- service is not destroyed;
- operation generation still matches;
- caller/match owner still owns the operation;
- claim token/generation remains current before a write or state transition.

Destroy should prevent new work and invalidate outstanding local operations. It cannot cancel a DataStore call already in flight, so every continuation must revalidate before issuing another write or returning a success disposition.

Shutdown must distinguish:
- operation completed;
- operation still in flight;
- operation fenced/cancelled locally;
- durable state pending reconciliation.

Do not claim durable cancellation when an UpdateAsync call may already have committed.

## 8. API contract additions

Proposed contract operations:
- ClaimSelection(matchId, selectedUserId, expectedUserVersion, claimToken, claimGeneration)
- ApplyUserHistory(matchId, selectedUserId, expectedVersion, claimToken, claimGeneration)
- FinalizeSelection(matchId, selectedUserId, claimToken, claimGeneration)
- MarkRetryable(matchId, selectedUserId, claimToken, claimGeneration, reasonCode)
- GetSelection(matchId)
- ReconcileSelection(matchId, authoritativeMatchState)
- FinalizeMatch(matchId) — terminal marker, not immediate deletion.
- GetHistory(userId)

All mutating methods must be token/generation-fenced inside their DataStore UpdateAsync transforms. These names describe the desired contract, not existing methods.

## 9. Acceptance criteria for a future authorized implementation

- Every crash point in Section 4 has one deterministic recovery disposition.
- A stale worker cannot advance or finalize a successor claim, including when both attempts select the same UserId.
- Duplicate MatchId assignment cannot create a second candidate after finalization or restart.
- A per-user history increment occurs at most once for the active MatchId claim.
- Malformed/unknown-version records fail closed into a visible repair path.
- Service destruction prevents post-yield continuations from initiating new durable writes.
- Pending claims are discoverable independently of another AssignRoles call.
- Terminal retention and compaction preserve MatchId uniqueness for the approved replay horizon.
- Diagnostics reveal pending work without exposing ClaimToken or private player data.

These are design acceptance criteria only. They do not authorize test creation or execution.

## 10. Status

No game source was edited. No DataStore, Studio, runtime, test, simulation, publishing, deployment, or playtesting operation occurred. RoleHistoryStore and RoleService remain source-authored but not integrated into MatchPlace and not operationally verified. V1 remains incomplete and not monetized.

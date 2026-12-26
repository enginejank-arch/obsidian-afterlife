# AFTERLIFE — Profile Worker and Role Selection Fencing Static Review

Audit date: 2026-12-26
Source: `enginejank-arch/Afterlife`, branch `main`.
Reviewed: PlayerDataService.lua, PlayerProfileSessionService.lua, RoleHistoryStore.lua, RoleService.lua.
Method: GitHub-only static source review. No tests, Studio, runtime simulation, playtesting, deployment, or source edits.

## Findings

### SESSION-003 — Profile loader worker ownership is not tied to a Player instance generation

Evidence: PlayerProfileSessionService stores one boolean-like entry in `_loading[userId]`. PlayerRemoving clears it immediately. A reconnect can start a second worker for the same UserId while the first worker is still yielded in LoadProfile or task.wait. When the old worker resumes, it unconditionally clears `_loading[userId]`, potentially erasing the new worker's marker. The old worker can also reach failure handling while a newer Player instance is active; its local Player check protects the old instance's Kick, but the shared loading marker is still corrupted.

Design: Store a unique worker token/generation and exact Player instance per UserId. Every post-yield branch must verify that token and instance before publishing attributes, firing ProfileLoaded, clearing the loading slot, or kicking. PlayerRemoving invalidates only the matching instance's worker. Destroy invalidates all generations before disconnecting and closing events.

### DATA-005 — Profile renew/release operations are fenced only by JobId, not by exact local or durable lease ownership

Evidence: PlayerDataService:RenewSession accepts any Player instance, then updates the profile when SessionLock.JobId matches this server's JobId. It does not require that `_playersByUserId[userId]` is that exact Player, that a profile is currently loaded for it, or that a durable lease token matches. ReleaseProfile increments a local generation but its DataStore transform clears any lock with the same JobId; it does not compare the captured generation, exact Player instance, or durable lease identity. The generation currently fences the heartbeat loop, not the UpdateAsync transform already in flight.

Impact: A stale reconnect worker or old heartbeat can renew or release a newer same-server session. In particular, an old release can clear a lock acquired by the newer Player instance, and a late renewal can extend a lock after the old worker was invalidated. This deepens DATA-002 and SESSION-002 rather than replacing them.

Design: Persist a cryptographically unpredictable or collision-resistant lease token plus monotonically increasing generation at acquisition. Capture the exact token/generation/Player instance for every operation. Renew and release must compare JobId + token + generation + unexpired lease inside every UpdateAsync transform invocation. A release may clear only its exact lease. After each yield, local publication must recheck exact Player instance and generation. Never let a stale operation mutate the new local profile cache.

### ROLE-005 — Retryable role-selection claims are not fenced against the original pending worker

Evidence: RoleHistoryStore:CommitSelection permits a match record in State `Retryable` to be replaced with a new `Pending` record. The record has no claim token, generation, or lease owner. The previous worker can still be yielding in the per-user history UpdateAsync or in finalization when another worker reclaims Retryable. The previous worker's later finalization checks only UserId and State Pending, so it can commit a record now owned by the successor. Likewise, the version-conflict cleanup can mark any matching Pending record Retryable without proving that it belongs to that worker.

Impact: Two workers for the same MatchId can overlap across the multi-key claim/history/finalize sequence. A stale worker can finalize a successor's claim or reset it to Retryable, making the match selection state disagree with the per-user fairness history and permitting conflicting recovery.

Design: Each match claim must have an immutable attempt token/generation. Every transition Pending → Retryable and Pending → Committed must compare MatchId, selected UserId, and exact claim token/generation. A claim is reclaimable only after an explicit lease expires and a reconciler has determined that no durable user-history commit is awaiting finalization. Keep the per-user LastThreatMatchId idempotency marker until a durable match-selection tombstone/reconciliation record proves it is safe to compact.

### ROLE-006 — Role selection recovery spans two DataStore keys without a durable reconciliation owner

Evidence: CommitSelection writes the match-scoped M_ record, then the user-scoped U_ record, then finalizes M_. If the process stops after updating U_ but before committing M_, the method returns PersistencePending. A later same-match retry can complete if it still observes the Pending match record, but there is no startup enumeration or independent reconciler for abandoned Pending records. RoleService only resumes selection when AssignRoles is called again for the same MatchId; a new match cannot safely infer the unresolved prior operation.

Design: Specify a durable reconciliation queue/index or another queryable recovery mechanism. Record the exact phase, selected UserId, expected/committed user-history version, claim token, and timestamps. Recovery must distinguish claim-only, user-history-committed, finalization-pending, and conflict/quarantine states. Do not claim exactly-once multi-key atomicity; design an idempotent saga with explicit operator visibility.

## Existing findings deepened

- SESSION-002: boolean `_loading[userId]` can be cleared by a stale worker after reconnect; SESSION-003 defines token/Player-instance fencing.
- DATA-002: JobId-only durable session lock; DATA-005 details stale renew/release races even within one server.
- ROLE-001 / ROLE-003 / ROLE-004: two-key crash recovery, pending-claim recovery, and best-effort cleanup; ROLE-005/006 specify ownership fencing and a durable reconciliation owner.
- ROLE-002: removing the match selection record on finalization erases the durable duplicate-selection guard; preserve a compact tombstone or an independently verifiable match outcome reference.

## Status and non-claims

All findings are static source observations and design requirements, not implemented fixes. No game source changed. No tests, Studio, runtime execution, playtesting, deployment, or publishing occurred. V1 remains incomplete, operationally unverified, and not monetized.

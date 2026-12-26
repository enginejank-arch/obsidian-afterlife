# AFTERLIFE — Reward Settlement Recovery Design Contract

Status: Proposed design. No runtime changes made. Derived from static review of MatchService, RewardService, and PlayerDataService.

## Problem

MatchService currently retries reward delivery a bounded number of times. When the retry limit is reached, it emits RewardRecoveryExhausted while retaining a pending outcome and stopped phase timer. Gameplay can remain stuck, and the server has no durable settlement queue to recover after shutdown.

## Separation of concerns

- Match outcome: immutable gameplay decision, committed once per MatchId.
- Reward settlement: durable per-player delivery of grants derived from the immutable outcome.
- Match lifecycle: gameplay may close even while one or more reward grants remain pending.
- PlayerDataService: authoritative idempotent grant transaction owner.
- RewardPolicy: deterministic calculation owner, versioned and approved before use.

## Required invariants

1. A MatchId has at most one committed outcome.
2. Outcome commit is independent from reward delivery success.
3. Reward calculation is deterministic for MatchId, UserId, policy version, role, outcome, and immutable match snapshot.
4. Each player grant has a stable transaction ID derived from MatchId and UserId.
5. Replaying settlement cannot duplicate currency, XP, stats, or cosmetics.
6. A player leaving after match completion does not erase their reward entitlement.
7. Invalid/cancelled matches follow explicit policy; no default win/loss grant is inferred.
8. A missing or unapproved RewardPolicy never produces an invented grant.
9. Receipt purchases and match rewards remain distinct transaction classes.

## Proposed durable records

### MatchOutcomeRecord
- MatchId, schema version, outcome, map ID, final phase, roster UserIds and roles.
- Immutable server-authored result snapshot and finalization timestamp.
- RewardPolicyVersion used for calculation.
- Outcome state: PendingCommit, Committed, Invalidated.

### RewardSettlementRecord
- MatchId, UserId, Role, Outcome, PolicyVersion.
- Deterministic grant payload or immutable inputs sufficient to recalculate exactly.
- TransactionId, status, attempt count, last attempt time, last allowlisted reason.
- Status: Pending, Granted, PermanentlyRejected, OperatorReview.

## Settlement sequence

1. MatchService decides the outcome from authoritative server state.
2. Persist MatchOutcomeRecord exactly once before cleanup removes in-memory match state.
3. Derive one settlement record per eligible roster member using the approved RewardPolicy.
4. Persist all settlement intents before attempting player grants.
5. Call PlayerDataService GrantRewardTransaction using stable MatchId:UserId transaction ID.
6. Mark each settlement Granted only after durable PlayerDataService success.
7. Keep pending records for unavailable profiles and retry outside the active match lifecycle.
8. Mark the match's gameplay lifecycle closed independently of reward queue completion.
9. Provide operator review for policy/data corruption or exhausted retry age; never silently drop pending grants.

## Disconnect and eligibility

- The finalized roster and role assignment are immutable evidence.
- Participation eligibility is decided by approved policy using server-owned participation records, not client claims.
- Disconnect timing, rejoin grace, and role-specific eligibility must be explicit.
- If the match is InvalidMatch, use the approved invalid-match policy and no normal win bonus.

## Retry and retention

- Use bounded exponential backoff with jitter for transient persistence failures.
- Retry state is durable and survives server shutdown.
- Distinguish transient DataStore failure, profile session not loaded, lost lease, invalid policy output, transaction conflict, and corrupt record.
- Retain transaction receipts according to an explicit storage/compaction policy; never delete idempotency evidence while a retry can still arrive.
- Operator tools may replay only the same immutable transaction, never recalculate with a new policy version.

## Economy integrity

- No Robux purchase may increase competitive power, threat strength, survival chance, or objective speed.
- Do not sell essential survival tools or match-winning abilities.
- Reward and purchase grants use separate IDs and ledger types.
- Catalog values and product IDs are configuration inputs verified against Creator Hub before activation.

## Owner approvals still required

- Reward formulas, amounts, XP curve, level thresholds, and caps.
- Minimum meaningful participation and AFK handling.
- Survivor/Threat parity and objective contribution rules.
- Disconnect/rejoin eligibility.
- InvalidMatch treatment.
- Cosmetic unlock policy and catalog boundaries.
- Retention/compaction duration for durable settlement records.

## No-testing / no-implementation boundary

This is a design artifact only. No source code, runtime behavior, tests, Studio settings, or deployment were changed.
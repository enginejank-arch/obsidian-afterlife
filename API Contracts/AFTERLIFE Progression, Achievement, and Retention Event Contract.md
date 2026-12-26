# AFTERLIFE Progression, Achievement, and Retention Event Contract

Version: 1.0
Status: Proposed architecture — implementation not authorized
Wave: 46
Related:
- [[Progression, Reward Policy, and Cosmetic Economy Architecture Review]]
- [[AFTERLIFE Lobby-to-Match Journey and Runtime Integration Contract]]
- [[AFTERLIFE Map Objective, Escape, and Outcome Policy Contract]]
- [[AFTERLIFE Security and Remote Authorization Contract]]
- [[PlayerDataService - Lease Ownership and Profile Integrity Contract]]
- [[Reward Settlement and Profile Ledger Contract]]

## 1. Contract purpose

Define the authoritative boundary by which verified gameplay facts become persistent XP, Level, statistics, achievements, optional challenge progress, and privacy-minimized analytics.

This contract does not approve balance values, implement a service, or authorize testing. Client requests are never progression evidence.

## 2. Service ownership

| Component | Authority |
|---|---|
| MatchService / map outcome policy | Commits one immutable match outcome |
| Objective / escape / participant systems | Produce server-verified contribution and participant evidence |
| MatchSettlementManifest | Freezes per-player match facts and exact policy revisions |
| ProgressionEventLedger | Deduplicates and records accepted event identities |
| ProgressionService | XP, derived Level, lifetime/season projections |
| AchievementService | Achievement definitions, progress, awards and migration |
| ChallengeService (optional) | Windowed challenge progress and settlement |
| RewardService / RewardPolicy | Exact immutable currency/XP/item grant manifest |
| PlayerDataService | Profile lease and durable mutation boundary |
| AnalyticsAdapter | Non-authoritative privacy-minimized telemetry |

No service may independently write profile totals outside the approved durable profile transaction boundary.

## 3. Canonical event envelope

Required fields:
- EventId: stable unique event identity.
- EventType: allowlisted event enum.
- UserId: derived from authenticated server participant context.
- MatchId: required for match-scoped events.
- SourceService and SourceRevision.
- Scope: Lifetime, Season, or Event.
- PolicyRevision.
- OccurredAt and AcceptedAt, with server-defined semantics.
- PayloadFingerprint: canonical immutable payload identity.
- EvidenceRef: server-owned evidence reference.

Conditional fields:
- MapId and ManifestRevision for map-scoped facts.
- OutcomePolicyRevision for outcome-dependent facts.
- SeasonId / ChallengeId and their catalog revisions for scoped progress.
- RoleAtEvent for role-dependent facts, sourced from committed role history.

The client cannot submit a trusted envelope, EventId, UserId, policy revision, evidence reference, progress amount, or accepted timestamp. The source service constructs the envelope after validating and committing the underlying action.

## 4. Event acceptance and idempotency

1. Validate source service, event type, schema, user/match relationship, policy revision, and evidence reference.
2. Canonicalize the payload and calculate/verify its fingerprint in trusted server code.
3. Check EventId:
   - Same ID + same fingerprint: return the prior accepted result.
   - Same ID + different fingerprint: return EventIdentityConflict and emit an operator-visible integrity signal.
   - New ID: continue.
4. Apply stat/progression/achievement projections and event ledger identity atomically where supported, or use a durable resumable transaction with explicit per-stage status.
5. Persist the exact policy revision and projection revision.
6. Publish a read-only snapshot/update only after durable commit.

Retries must not recalculate the event payload from mutable current balance or catalog state.

## 5. Canonical event categories

Initial candidate event types:
- MatchParticipationSettled
- MatchOutcomeCommitted
- RoleAssignmentCommitted
- ObjectiveCompletionVerified
- RescueCompletionVerified
- EscapeVerified
- ChallengeWindowOpened
- ChallengeProgressAccepted
- ChallengeCompleted
- SeasonSettlementCommitted
- AchievementAwarded

These are design names, not approved source enum values. Every event requires an explicit producer, evidence schema, eligibility policy, deduplication key, and invalidation/correction rule before implementation.

## 6. Match settlement boundary

MatchSettlementManifest is immutable and includes:
- MatchId and settlement revision.
- Match outcome and outcome-policy revision.
- MapId and manifest revision.
- Match start/end and terminal reason.
- Eligible participant set and committed role per participant.
- Per-player verified participation/contribution facts.
- Per-player EscapeSession result where applicable.
- Invalid/cancelled/disconnect/rejoin dispositions.
- RewardPolicy revision and exact per-user grant payload/fingerprint.
- Progression event IDs and manifest fingerprint.

A match cannot emit a verified Escape event from a global objective-complete flag. It requires a per-player verified escape record from the map's EscapeSession policy. Contributor counts, objective completion, and escape success remain distinct facts.

## 7. Progression and Level

- Total Experience is the canonical durable quantity.
- Level is derived using a versioned immutable LevelCurve.
- XP and Level projection must commit atomically or use a deterministic rebuildable projection with explicit migration semantics.
- LevelCurve includes revision, max level, thresholds, cap/overflow, migration, and display rules.
- No numeric XP values or thresholds are approved in this contract.

## 8. Statistics

Stats are projections of accepted event types, not arbitrary caller-provided increments.

Candidate mapping:
- MatchesPlayed ← eligible MatchParticipationSettled.
- SurvivorWins / ThreatWins ← MatchOutcomeCommitted with matching committed role.
- ThreatAssignments ← RoleAssignmentCommitted.
- Escapes ← EscapeVerified for that UserId.
- Rescues ← RescueCompletionVerified with approved attribution.
- ObjectivesCompleted ← ObjectiveCompletionVerified with approved attribution.

The event taxonomy must explicitly decide treatment of invalid/cancelled matches, rejoin, partial escape, and shared contribution. The same EventId cannot increment a stat twice.

## 9. Achievement definition and award

Achievement catalog entries require:
- AchievementId and DefinitionRevision.
- Scope and category.
- Predicate and allowed event types.
- Aggregation semantics.
- Eligibility, invalid-match, and anti-farming rules.
- Retroactivity/replay policy.
- Display/localization metadata.
- Award identity and grant policy.
- Retirement/replacement mapping.

Award identity is deterministic from achievement, user, scope, and qualifying completion revision. Replaying the same qualifying evidence cannot award twice. A changed definition cannot silently revoke a permanent award.

## 10. Challenge and season scope

- Lifetime progress is permanent and independent of season resets.
- Season/event progress is namespaced by immutable scope ID and catalog revision.
- Reset operations affect only explicitly scoped fields.
- Window close freezes eligibility and creates a resumable settlement manifest.
- Claim/auto-grant/expiry behavior is explicit and idempotent.
- Unclaimed rewards and interrupted season-close work remain operator-visible.
- Daily streak loss, paid progress gates, coercive login requirements, and paid competitive advantage are prohibited by default.

## 11. ProgressionSnapshot read model

Server-authored snapshot includes:
- ProfileRevision and ProgressionRevision.
- Total Experience, derived Level, progress-to-next-level projection.
- Lifetime stats and scoped progress.
- Achievement states and award timestamps.
- Active challenge/season identifiers and revisions.
- Pending settlement/claim status when safe to disclose.

The client renders this snapshot and may request allowed actions (for example, cosmetic equip or reward claim). The client never submits replacement totals or achievement state.

## 12. Analytics contract

Analytics is strictly non-authoritative. Candidate events include session start/end, first meaningful action, match start/end, match completion/abandonment, map/role exposure, disconnect category, challenge participation, and purchase funnel stages after monetization is real.

Each metric definition specifies numerator, denominator, cohort timestamp, timezone, observation window, version, acquisition cohort, and exclusions. Prefer aggregate reporting and pseudonymous identifiers. Do not collect chat text, private messages, unnecessary device identifiers, or sensitive personal data. Analytics records cannot grant rewards or determine match outcomes.

## 13. Failure and recovery

- Event identity conflict: fail closed and record evidence.
- Profile persistence unavailable: retain durable pending settlement state; do not acknowledge a grant as complete.
- Partial multi-user settlement: track per-user durable state and retry exact immutable grants.
- Definition/catalog revision missing: reject new award and surface operator diagnosis; do not substitute a newer catalog silently.
- Season close interrupted: resume from frozen manifest.
- Duplicate award/claim: return prior result only when identity and payload fingerprint match.
- Profile ledger growth: use an explicitly approved bounded replay/retention strategy without losing the ability to detect duplicate economic grants.

## 14. Security and privacy invariants

- No client-authored XP, Level, stat, achievement, escape, or challenge totals.
- No reward from unverified client telemetry.
- All match facts are bound to MatchId, committed participant identity, source revision, and evidence.
- All grants are bound to immutable policy and payload fingerprints.
- Analytics cannot influence authority.
- No chat content or unnecessary personal data in progression events.
- Operator adjustments require actor, reason, operation ID, before/after values, and audit record.

## 15. Unresolved owner approvals

- LevelCurve and max level.
- XP and currency sources/formulas.
- Invalid/cancelled/partial match eligibility.
- Achievement list, thresholds, scope, and retroactivity.
- Season/challenge inclusion and schedule.
- Unclaimed reward handling and season rollover.
- Leaderboard scope, privacy, anti-abuse and tie policy.
- Analytics collection, access, retention, and privacy controls.
- Whether group achievements exist and their anti-collusion rules.
- Which achievement rewards, if any, unlock cosmetics.

## 16. Implementation gate

This contract is design-only. No implementation is authorized by its existence. Before implementation is considered, Wave 32 profile transaction integrity, Wave 42 reward policy, Wave 44 runtime composition, Wave 45 escape evidence, and the owner decisions above must be resolved. Human playtesting remains deferred until the full V1 is functional, operational, and monetized, and the owner explicitly authorizes it.

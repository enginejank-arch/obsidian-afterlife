# Progression, Achievement, Retention, and Long-Term Reward Architecture Review

Date: 2026-12-26
Wave: 46
Status: GitHub-only static source and design review
Reviewed game source:
- `src/server/Services/PlayerDataService.lua` — blob `39db028aaa85765a59c258b491f8d1ef3152cce1`
- `src/server/Services/RewardService.lua` — blob `e0ff47e3291d6496f44963cdd706b6e1a11c5de7`
- `src/server/Services/MonetizationService.lua` — blob `38c9c189dd198b6190bc68a8b7802328eb05a166` (Wave 42 source record)
- `README.md` — source inventory and integration status
Reviewed vault design:
- Wave 42 progression/reward/cosmetic review and contract
- Wave 43 security and authorization contract
- Wave 44 lobby-to-match journey contract
- Wave 45 map objective/escape/outcome review
- `Research/03 - Roblox Retention and Player Psychology.md` in game repository

## Executive summary

AFTERLIFE has durable profile fields for Currency, Experience, Level, a fixed set of statistics, cosmetics, reward transactions, and receipts. That storage is not yet a complete progression or retention product. The source still has no authoritative progression/achievement service, no approved LevelCurve or RewardPolicy, no canonical achievement event definitions, and no implemented long-term challenge/season system. README continues to state that the full MatchPlace runtime is not integrated and progression/level rules remain outstanding.

Wave 42 identified the underlying progression and economy gaps. Wave 46 extends that work from individual grant correctness into a coherent player-lifecycle system: how match facts become durable milestones, how achievements are earned once, how players understand progress, how long-term goals remain fair, and how retention is measured without manipulative design.

The proposed architecture deliberately avoids invented XP curves, reward amounts, achievement thresholds, streak rules, season lengths, retention targets, or leaderboard rewards. Those require product-owner approval and, where appropriate, observed player data after the V1 gate. Human playtesting remains deferred until V1 is fully functional, operational, and monetized.

## 1. Source-backed baseline

### 1.1 Profile persistence

The current `PlayerDataService` default profile includes:
- `Currency`, `Experience`, and `Level`.
- Fixed Stats keys: MatchesPlayed, SurvivorWins, ThreatWins, ThreatAssignments, Escapes, Rescues, ObjectivesCompleted.
- OwnedCosmetics and EquippedCosmetics.
- RewardTransactions and Receipts.
- Profile schema/revision and a session lock.

Normalization restores the fixed Stats allowlist and clones the dynamic cosmetic/transaction maps. The profile schema is currently version 1.

### 1.2 Grant path

`GrantRewardTransaction` adds Currency and Experience, applies supplied allowlisted stat deltas, and may add one cosmetic. It does not derive Level from Experience. Its replay check distinguishes transaction Type but does not compare the original grant payload fingerprint; this is already tracked by the Wave 42 and Wave 32/43 integrity reviews and must be resolved in the canonical settlement design, not duplicated as a new source fix here.

`GrantPurchase` adds Currency/Experience/cosmetic ownership and records ProductId. It likewise does not update Level. Receipt identity/payload binding remains covered by monetization research.

`RewardService` requires an injected RewardPolicy. The policy is not present in the current source inventory, and README says reward formulas remain missing. The current MatchPlace bootstrap does not compose RewardService into a full match runtime.

### 1.3 Achievement/event ownership

No dedicated AchievementService or ProgressionService appears in the reviewed source inventory. The persisted Stats allowlist does not define:
- Which authoritative match event increments each stat.
- Which event qualifies as an achievement milestone.
- How event identity survives retries and duplicate delivery.
- Whether an event is eligible after a cancelled, invalid, or partially completed match.
- How map-specific evidence maps to shared achievement categories.

Wave 45 also establishes that objective contributor count is not verified escape count. Therefore, achievements such as successful escapes must consume the future per-player EscapeSession evidence, not ObjectiveService's global final-escape boolean.

### 1.4 Retention and analytics design baseline

The existing research file recommends cohort segmentation (first-play date, acquisition source, platform/device, party size, new/returning, and version) and tracks D1/D7/D30 retention, sessions, play days, completion, time-to-first-fun, reliability, and payer metrics. These are measurement proposals, not current telemetry capabilities or observed AFTERLIFE results. No retention performance claim is made.

## 2. Findings

### RET-001 — Profile fields exist without a canonical progression owner

Evidence: PlayerDataService persists Experience and Level separately; reward and purchase grant paths increment Experience but do not update Level. No ProgressionService or approved curve is in the source inventory.

Impact: displayed Level can diverge from total Experience. Different callers could derive or cache progress differently.

Design: ProgressionService owns a versioned immutable LevelCurve. XP mutation and derived Level projection are committed atomically through the profile transaction boundary, or Level is explicitly treated as a rebuildable projection with a deterministic migration contract. The UI reads a single server-authored progression snapshot.

### RET-002 — Stats are storage keys, not verified achievement facts

Evidence: a fixed Stats allowlist exists, but there is no canonical event-to-stat mapping or dedicated achievement engine.

Impact: future gameplay services may independently increment totals, double-count retries, or award milestones from untrusted client claims.

Design: one authoritative event taxonomy maps validated event types to stats and achievements. Events carry stable EventId, MatchId, UserId, source service/revision, map manifest revision, outcome-policy revision, and evidence reference. A single idempotent consumer applies each event once.

### RET-003 — Match facts are not yet a safe persistent progression feed

Evidence: Wave 44 shows the MatchPlace runtime dependency graph is not composed. Wave 45 shows individual escape verification and map outcome policies are not implemented. RewardService is not integrated into the MatchPlace runtime.

Impact: there is no complete, trusted source for match completion, individual participation, verified escape, rescue, objective contribution, or threat-role outcomes to feed long-term progression.

Design: define a MatchSettlementManifest as the only match-to-profile bridge. It is created after an immutable outcome snapshot, contains per-player verified facts, and references the exact map and policy revisions. Invalid/cancelled matches follow explicit policy and cannot silently emit normal achievement events.

### RET-004 — Achievement identity, versioning, and retroactivity are undefined

Evidence: no achievement catalog/service or migration policy exists.

Impact: achievement definitions can change after release, causing retroactive awards, inconsistent progress, or loss of historical credit.

Design: each achievement has stable AchievementId, DefinitionRevision, scope, event predicate, aggregation rule, eligibility policy, display metadata, and retirement/migration policy. Award records are immutable and idempotent. Progress is a server-owned projection from accepted events. Definition changes explicitly state whether prior events are replayed, preserved as grandfathered progress, or excluded.

### RET-005 — Lifetime, seasonal, and rotating progress scopes are not separated

Evidence: current profile Stats are lifetime counters; no seasonal progression subsystem or reset contract is present.

Impact: a future seasonal feature could overwrite lifetime records, duplicate grants, or make players lose earned permanent progress.

Design: separate Lifetime, Season, and Event scopes by namespace and policy revision. Seasonal resets may reset only explicitly scoped progress; permanent achievements, purchases, and lifetime stats are never erased by season rollover. Every season has immutable start/end identity, catalog revision, reward manifest, and settlement close policy.

### RET-006 — Retention loops could become grind or pay-pressure without explicit guardrails

Evidence: existing retention research recommends medium-term goals, social play, mastery, collections, rotating challenges, and a consistent content cadence, while warning against coercive streak loss, intentionally frustrating waits, fake scarcity, pay-to-win, and monetization before players experience the core loop.

Impact: a progression system designed solely to increase session count can harm fairness, trust, and long-term cohort quality.

Design: goals reward meaningful participation, mastery, cooperation, and varied play. No mandatory daily login, punitive streak reset, paid progress gate, forced wait, or artificial scarcity is part of the default architecture. A missed day must not destroy earned progress. Monetization must not sell competitive power or pressure players to continue a session.

### RET-007 — Retention measurement lacks a shared event and cohort contract

Evidence: the research file names useful cohort and retention metrics, but no project-owned analytics event schema, consent/privacy boundary, or dashboard ownership is defined in the reviewed source.

Impact: metrics from different systems may use inconsistent definitions; acquisition cohorts, session starts, round completion, and payer conversion could be incomparable. Small samples may be overinterpreted.

Design: define a privacy-minimized analytics taxonomy and metric dictionary. Every metric records its denominator, time window, cohort assignment rule, timezone convention, and excluded populations. Distinguish platform-provided aggregate analytics from game-authored telemetry. Do not collect chat content, unnecessary personal data, or sensitive player profiles.

### RET-008 — Achievement and leaderboard fairness rules are undefined

Evidence: no achievement catalog, leaderboard scope, anti-abuse rules, or competitive ranking policy appears in the reviewed implementation inventory.

Impact: players could farm easy objectives, exploit matchmaking, collude, or manipulate leaderboards; map asymmetry may make raw totals incomparable.

Design: achievements are primarily noncompetitive milestones. Any leaderboard requires a separately approved metric, season/window, eligibility, tie handling, anti-abuse review, privacy display rules, and moderation path. Do not compare raw Survivor and Threat totals where opportunity structures differ. No tradeable achievement proof or reward transfer is assumed.

### RET-009 — Progress presentation and re-entry UX are not specified

Evidence: Wave 37/44 records no complete tracked client presentation/controller layer and no complete client match/return journey.

Impact: even correct backend progress can be invisible, confusing, or appear lost after a match or reconnect.

Design: a server-authored ProgressionSnapshot feeds profile, post-match, achievement toast, challenge, and re-entry surfaces. Each display includes current value, target, source event category, earned/claimable/claimed state where relevant, and a stable revision. UI is a projection, never authority. Offline grants reconcile through the profile snapshot on next authenticated load.

### RET-010 — Long-term reward settlement and reset recovery are not fully specified

Evidence: Wave 38/42 identifies settlement recovery and operator visibility gaps; Wave 42 says RewardService retries can recalculate without a frozen grant manifest. Current profile ledgers have boundedness/retention concerns already covered by DATA-004.

Impact: a season close, achievement award, or multi-player match settlement can be partially applied, repeated, or become permanently ambiguous after a crash.

Design: immutable event/settlement manifests, per-player durable grant status, idempotent award IDs, bounded replay indexes with a defined retention horizon, and operator-visible unresolved states. Season close is resumable and cannot depend on a live match timer or one process-local worker.

## 3. Proposed architecture

### 3.1 Domain ownership

- **ProgressionService:** authoritative XP events, LevelCurve derivation, lifetime/season projections, progression revision.
- **AchievementService:** immutable catalog, event predicates, progress aggregation, award identity, retirement/migration.
- **ChallengeService (deferred optional):** rotating/weekly/event challenge definitions and progress; no mandatory daily streak dependency.
- **ProgressionEventLedger:** accepted event identities and replay/conflict decisions; persistence strategy and retention horizon must be approved.
- **MatchSettlementManifest:** verified match facts and exact reward/achievement inputs.
- **RewardPolicy / RewardService:** immutable reward policy revision and exact grant manifest; no recalculation during retry.
- **PlayerDataService:** profile lease, durable profile mutation, revision and persistence authority.
- **AnalyticsAdapter:** privacy-minimized event projection; cannot be an authority for rewards or outcomes.
- **Client presentation:** read-only projections and user intent for claim/equip actions; no client-authored progress totals.

### 3.2 Canonical progression event envelope

Required fields:
- EventId — globally unique, stable across retries.
- EventType — allowlisted enum.
- UserId — server-derived participant identity.
- MatchId — required for match-scoped events.
- SourceService and SourceRevision.
- MapId and ManifestRevision when map-specific.
- OutcomePolicyRevision for outcome-dependent events.
- EvidenceRef — durable or reproducible server evidence reference.
- OccurredAt and AcceptedAt — server timestamps with clear semantics.
- Scope — Lifetime, Season, or Event.
- PolicyRevision — exact evaluator/reward policy revision.
- PayloadFingerprint — immutable canonical event payload identity.

The client cannot submit accepted event envelopes. A client may request an action, but a trusted server system derives and emits the event after authorization and commit.

### 3.3 Event-to-stat mapping

The initial mapping is a design placeholder to be completed with approved source events:
- MatchesPlayed ← valid settled participation, once per eligible participant.
- SurvivorWins / ThreatWins ← committed MatchOutcome for the corresponding role.
- ThreatAssignments ← committed role assignment, not a client display event.
- Escapes ← per-player VerifiedEscaped record, not global escape objective completion.
- Rescues ← server-verified rescue completion and target eligibility.
- ObjectivesCompleted ← accepted objective completion evidence, with contribution attribution policy.
- Achievements ← AchievementService predicates over the same accepted event ledger.

No event increments a stat merely because a client UI reports success. A match invalidation policy must define whether any participation-only statistics survive; this is an owner decision.

### 3.4 LevelCurve

A LevelCurve revision defines:
- CurveRevision and schema.
- MaxLevel and overflow behavior.
- RequiredTotalExperienceByLevel.
- Level derivation and boundary semantics.
- Migration rule for existing Experience/Level pairs.
- UI progress-to-next-level calculation.
- Effective date and rollback/forward migration constraints.

Total Experience is the durable canonical quantity. Level and progress-to-next-level are deterministic projections. The exact curve, max level, XP amounts, and migration behavior are unapproved.

### 3.5 Achievement definition

Each achievement definition contains:
- AchievementId and DefinitionRevision.
- Category and display/localization keys.
- Scope (Lifetime, Season, Event).
- Predicate over allowlisted event types and evidence.
- Aggregation semantics (count, distinct matches, role-specific, map-specific, sequence, or threshold).
- Eligibility and invalid-match handling.
- Retroactivity/replay policy.
- Award identity and grant policy reference.
- Hidden/secret display policy, if any.
- Retirement and replacement mapping.

Achievement completion is monotonic by default: once permanently awarded, a later catalog change does not revoke it absent a documented fraud/correction process. Corrections are audited and never silently erase legitimate earned records.

### 3.6 Challenge and season lifecycle

Optional future challenge model:
1. Catalog revision is published before its effective window.
2. Challenge scope and event predicate are immutable for that window.
3. Progress consumes accepted events only.
4. Completion/claim status is durable and idempotent.
5. Window close freezes eligibility and creates a resumable settlement manifest.
6. Unclaimed rewards follow an explicit expiry/auto-grant policy.
7. Lifetime progress is unaffected.

No daily streak loss, paid rerolls, randomized paid reward, or compulsory login cadence is proposed.

### 3.7 Player-facing progression surfaces

- Profile: lifetime level, total XP, earned achievements, cosmetic identity.
- Post-match: outcome, verified contributions, XP/currency grant manifest summary, achievement awards, next meaningful goal.
- Challenge board: clear scope, expiry, rules, progress and reward.
- Re-entry: resume the same active challenge/season state; no surprise reset.
- Settings/privacy: leaderboard visibility and optional analytics controls where applicable.

All views consume a versioned ProgressionSnapshot. Client requests never write totals.

## 4. Retention measurement design

### 4.1 Metric dictionary

Each metric must declare:
- Exact numerator and denominator.
- Cohort assignment timestamp and timezone convention.
- Observation window and return window.
- Treatment of deleted/banned/test/internal accounts (if applicable).
- Platform data versus game-authored source.
- Minimum sample/uncertainty policy.
- Version and acquisition segmentation.

Candidate metrics:
- D1/D7/D30 cohort return.
- New-player first-session completion and first-match completion.
- Time from join to first meaningful decision/action.
- Match completion and abandonment rate.
- Sessions per active user and active days per cohort.
- Party versus solo return.
- Map and role variety.
- Disconnect/crash/matchmaking failure rate.
- Challenge participation and completion.
- Cosmetic ownership/equip engagement.
- Payer conversion and revenue cohort metrics, only after real monetization exists.

Metrics are diagnostic, not player-level targets. No arbitrary target numbers are set in this design.

### 4.2 Interpretation guardrails

- Retention is not a substitute for player satisfaction or fair play.
- A longer session is not automatically better.
- Compare like-for-like acquisition cohorts and versions.
- Separate technical failure from voluntary exit.
- Avoid causal claims from simple before/after comparisons.
- Do not optimize a metric by adding friction, fear of missing out, coercive streaks, or pay-to-win.
- A small sample is directional only; publish uncertainty and sample context.

### 4.3 Privacy and security

- Do not log chat text, private messages, raw device identifiers, or unnecessary personal data.
- Prefer aggregate cohort reporting and short-lived pseudonymous event identifiers.
- Restrict access to raw operational telemetry.
- Define retention and deletion windows before collection.
- Analytics events never grant currency, XP, achievements, entitlements, or match outcomes.
- Abuse flags require reviewable evidence and proportional handling; telemetry alone is not a punishment verdict.

## 5. Dependencies and integration sequence

1. Resolve Wave 32 profile lease/fingerprint and ledger-retention design.
2. Resolve Wave 42 RewardPolicy, LevelCurve, CosmeticCatalog, and settlement manifest.
3. Resolve Wave 45 per-player escape evidence and map outcome policy.
4. Resolve Wave 44 MatchPlace runtime composition and verified participant lifecycle.
5. Define canonical match settlement event taxonomy and durable event identity.
6. Design ProgressionService and AchievementService against the approved event contract.
7. Define client presentation and reconnect reconciliation.
8. Define privacy-minimized analytics and metric dictionary.
9. Only after the complete V1 operational/monetization gate and owner authorization, consider human playtesting and live balancing.

This sequence is architectural dependency ordering, not authorization to implement or test.

## 6. Deferred product-owner decisions

- LevelCurve, maximum level, XP display and overflow behavior.
- Whether any XP is granted for invalid/cancelled/partial matches.
- Which stats are lifetime-only versus seasonal.
- Achievement catalog, thresholds, hidden achievements, and retroactivity.
- Whether challenges/seasons are in V1 or post-V1.
- Season length, reward catalog, rollover and unclaimed reward policy.
- Leaderboard existence, scope, visibility, anti-abuse, and tie policy.
- Analytics event collection, retention, access, and privacy settings.
- Player-facing progress surfaces and localization priorities.
- Cosmetic reward categories and whether any achievement awards unlock cosmetics.
- Whether group/party achievements exist and how collusion is prevented.

## 7. Cross-wave decision and finding links

- PROG-001 through PROG-006 (Wave 42): base progression/economy contract.
- SEC-001 through SEC-009 (Wave 43): trusted event identity, authorization, rate limits, and privacy.
- FLOW-001 through FLOW-008 (Wave 44): match journey and absent runtime composition.
- MAPOBJ-001 through MAPOBJ-009 (Wave 45): verified individual escape and map-specific outcomes.
- DATA-004 and reward-ledger findings (Waves 32/42): schema bounds, idempotency, and retention.

Wave 46 extends rather than supersedes these records.

## 8. Explicit non-actions

No game source changed. No ProgressionService, AchievementService, ChallengeService, analytics adapter, UI, reward formula, level curve, achievement threshold, season, or monetization feature was implemented. No tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. This is a static source/design review only. V1 remains incomplete, operationally unverified, and not monetized.

# 93 - AFTERLIFE Analytics Event Dictionary, Privacy/Retention, Feature Kill Switches and Incident Runbook

**Date:** 2026-12-26  
**Phase:** Operations and analytics design only.  
**Source baseline:** Research/61/72, Retention Data Dictionary, current server-only source tree.  
**No analytics code, feature-flag implementation, tests, Studio/runtime execution or publishing.**

## 1. Executive decisions

- Use Roblox Creator Analytics for D1/D7/D30 retention, acquisition, engagement and monetization dashboards.
- Use a small server-only custom event dictionary; do not create a unique event name for each map/objective/item/player.
- Keep custom event names under Roblox's 100-event maximum, custom fields to three per event and field values low-cardinality.
- Use server-only AnalyticsService events in published experiences; custom events are not sent from client or Studio.
- Current Roblox custom-event data automatically rolls off after 90 days from the last data received. Do not treat this as a long-term analytics archive.
- Separate analytics from transactional ledgers. Analytics is never authoritative for currency, purchase receipts, rewards, results, returns or moderation case evidence.
- Feature kill switches stop new exposure/actions, but must not disable receipt resolution, reward recovery, profile release, result recovery or return obligations.
- Every operational incident uses stable ResultId/GrantId/PurchaseId/ReturnId and correlation IDs; no manual grant with a new operation ID.

## 2. Current Roblox Analytics platform constraints

Current Creator Hub docs:
- Custom events are server-only and can only be sent from published games; they cannot be sent from the client or Studio.
- Up to 100 custom event names.
- Up to 3 custom fields per event.
- Custom field values have high but finite combined cardinality; after 8,000 combined values, values are grouped as Other.
- AnalyticsService global request limit is 120 + (20 × CCU) per minute.
- Custom-event data remains visible for 90 days after the last data received, then rolls off.
- Events are aggregated daily and can take up to 24 hours to appear.
- Roblox retention analytics uses first-play cohorts and exposes D1, D7 and D30 return metrics.
- Creator Analytics dashboards cover retention, engagement, acquisition, monetization and feedback.
- Experiments can use custom metrics built from custom, economy and funnel events.

Sources:
- https://create.roblox.com/docs/production/analytics/custom-events
- https://create.roblox.com/docs/production/analytics/event-types
- https://create.roblox.com/docs/production/analytics/retention
- https://create.roblox.com/docs/production/analytics/get-started
- https://create.roblox.com/docs/production/experiments
- https://create.roblox.com/docs/production/analytics/acquisition

## 3. Event schema rules

All events:
- originate from server-confirmed state transitions;
- use a stable event name and schema version;
- use at most three low-cardinality custom fields;
- optionally attach a bounded numeric value such as duration or count;
- avoid user IDs, display names, PurchaseIds, GrantIds, ReturnIds, lease tokens, exact coordinates, raw inventory, chat or free-text reports;
- never include hidden survivor/threat positions or sensitive player information;
- never drive gameplay state or serve as a transaction ledger.

Use Roblox's automatic player context rather than copying persistent identifiers into custom fields. Use field values from fixed enums. Do not include arbitrary ItemId, ObjectiveId, Instance path or user-provided strings as custom fields if cardinality can grow.

Do not log every frame, heartbeat, resource tick or repeated prompt. Aggregate at meaningful state transitions and rate-limit server events. The global AnalyticsService rate limit is shared across event types.

## 4. Proposed custom event dictionary

Thirteen stable event names are proposed; all are well below the 100-name ceiling.

| Event name | When emitted | Custom field 1 | Custom field 2 | Custom field 3 | Numeric value |
|---|---|---|---|---|---|
| SessionLifecycle | Session start/end and first meaningful action | Transition | Device | AcquisitionSource | Session seconds or seconds to first action |
| OnboardingLifecycle | Tutorial/onboarding step | Step | MapId | Device | Step duration |
| MatchLifecycle | Transfer/start/abort/finalize | Transition | MapId | Role | Match duration or transfer seconds |
| ObjectiveLifecycle | Objective unlock/progress/complete/fail | Transition | MapId | Role | Progress delta or elapsed seconds |
| GameplayAction | Committed resource/craft/shelter/ping/ability/escape | ActionType | MapId | Role | Count or duration |
| ParticipantLifecycle | Downed/revived/escaped/eliminated/disconnected | Transition | Role | ReasonCategory | Optional duration |
| ResultLifecycle | Immutable result finalization | Outcome | MapId | Role | Match duration |
| RewardLifecycle | Plan durable/grant applied/pending/conflict | Transition | GrantCategory | Role | Optional reward quantity only if approved |
| ReturnLifecycle | Return requested/teleport/arrival/failure | Transition | ReturnReason | DestinationType | Return latency |
| MonetizationLifecycle | Shop view/prompt/cancel/grant/recovery | Transition | ProductCategory | CatalogVersion | Robux value only if approved |
| ReliabilityLifecycle | Load/queue/save/teleport/client error category | Subsystem | FailureClass | Device | Duration/retry count |
| SafetyLifecycle | Moderation report or support case state | ReportCategory | Surface | Outcome | No free text |
| AccessibilityLifecycle | Setting category changed | SettingCategory | Device | Mode | None |

Allowed enum values are defined in Design/Operations/AnalyticsEventSchema.yaml. New values require schema review; no dynamic player-supplied values.

### Recommended funnels
1. First Session: SessionStarted → FirstMeaningfulAction → FirstMatchJoined → FirstMatchCompleted.
2. Match Reliability: MatchTransferStarted → MatchArrivalVerified → MatchStartCommitted → MatchResultFinalized → ReturnArrivalVerified.
3. Cooperative Loop: ObjectiveStarted → FirstContribution → TeamObjectiveCompleted → IndividualEscapeOrTerminal.
4. Shop: ShopViewed → PromptOpened → PurchaseResolved; do not use client PromptProductPurchaseFinished as purchase success.

Use Roblox funnel analytics where supported; avoid custom event explosion. The funnel is diagnostic, not a target to manipulate.

## 5. KPI definitions and guardrails

### North-star candidate
Weekly returning players who complete at least one match with a valid result and no unresolved reliability/safety incident. This is a candidate product-health measure, not an approved north star.

### Core
- D1/D7/D30 cohort retention from Creator Analytics.
- First meaningful action time.
- First match start/completion rate.
- Match transfer success and pre-start abort.
- Match completion and individual escape distribution.
- Queue wait, profile load and return latency.
- Objective completion/drop-off by map/role.
- Party/friend co-play and rematch.
- Crash/disconnect and client performance.
- Accessibility setting usage and complaint rate.
- Payer conversion, ARPPU/ARPDAU and revenue only after monetization exists.

### Guardrails
- Reports/moderation incidents.
- Match abandonment and pre-start abort.
- Pending profile/result/reward/return backlog.
- Duplicate/conflicting receipt/grant.
- DataStore error and queue overflow.
- Client error/crash and low-end device performance.
- Accessibility barriers and unfair role imbalance.

Do not optimize average session length in isolation. Do not add forced waits, idle rewards or manipulative attendance loops to inflate engagement.

## 6. Privacy, retention and access

Never collect in custom analytics:
- raw chat or free-text support text;
- precise location, coordinates or IP;
- passwords, security answers or credentials;
- sensitive personal data;
- raw profile snapshots or inventory;
- lease tokens, transfer secrets or reserved-server credentials;
- hidden player positions or detailed movement traces;
- raw PurchaseId/GrantId/ReturnId.

Operational transaction records are separate from analytics:
- PurchaseId and grant fingerprint belong in the restricted receipt ledger.
- ResultId/GrantId belong in the restricted result/reward repository.
- ReturnId belongs in the restricted return ledger.
- Support logs contain safe reason codes and limited correlation references, not profile dumps.

Retention:
- Roblox custom events currently roll off after 90 days from last data received.
- Long-term aggregate export/retention is an owner/privacy decision and must use approved platform features and applicable law.
- Define retention separately for analytics, support cases, receipts, result records, reward tombstones, moderation and operational logs.
- Do not assume all data shares the same retention horizon.
- Restrict raw operational logs to authorized support/operations roles and audit access.

## 7. Feature flag and kill-switch registry

Server-authoritative flags, versioned and default-safe:
- MatchmakingEnabled
- NewMatchAdmissionEnabled
- MapForgottenValleyEnabled
- MapHollowForestEnabled
- ResourceCollectionEnabled
- CraftingEnabled
- ShelterPlacementEnabled
- DownedReviveEnabled
- ThreatAbilityEnabled per AbilityId
- ReconnectEnabled
- MonetizationPromptsEnabled
- ProductPromptEnabled per ProductKey
- EventContentEnabled per EventId
- ClientFeatureEnabled per feature

Safety invariants:
- Disabling a product prompt does not disable old receipt processing.
- Disabling crafting does not discard committed/pending inventory transactions.
- Disabling a map stops new matches on that map; existing matches retain pinned MapVersion and can finish/recover.
- Disabling a threat ability prevents new activations; in-flight effects reconcile to terminal state.
- Disabling matchmaking does not disable return-to-hub or result recovery.
- Disabling reconnect does not delete pending participant/outbox state; use the approved terminal-disconnect fallback.
- No client can toggle a server feature flag.
- Every flag change records operator, reason, previous/new value, config version and timestamp.

## 8. Rollback manifest

Every release candidate records:
- Source commit and Rojo project version;
- profile schema and LeaseProtocolVersion;
- MatchBackend/MatchRecord schema version;
- result/reward/return schema versions;
- RewardDefinitionVersion, DisconnectPolicyVersion, SurvivorVictoryPolicyVersion;
- MapId/MapVersion and objective graph version;
- client remote protocol version;
- monetization CatalogVersion and legacy ProductKey mapping;
- feature flag config version;
- migration state and rollback compatibility.

Rollback must not roll back durable schema in a way that allows old writers to mutate new records. Code rollback is blocked until schema/lease compatibility is confirmed.

## 9. Support/refund incident runbook

### Purchase/receipt issue
1. Capture issue category and approximate time; never ask for password or security answers.
2. Authorized operator locates receipt by PurchaseId in restricted ledger.
3. Verify PlayerId, ProductId, CatalogVersion, GrantDefinitionVersion and payload fingerprint.
4. Check profile grant tombstone and outbox status.
5. If Pending/unknown, reconcile same PurchaseId; do not create a new grant ID.
6. If Applied, confirm entitlement without exposing profile data.
7. If Conflict, quarantine and escalate; never overwrite fingerprint.
8. Refund/revocation/compensation follows approved Roblox/Creator Hub and owner policy; do not promise an automatic refund.
9. Any compensation is a new audited versioned operation with linked original PurchaseId/GrantId.

### Match/reward/return issue
1. Locate ResultId/MatchId and participant record.
2. Check immutable result fingerprint and participant outcome.
3. Check GrantId and profile tombstone status.
4. Check ReturnId and latest attempt.
5. Reconcile same IDs; do not invent new operations.
6. If result fingerprint conflicts, quarantine and require owner-authorized correction.
7. Never manually set a player Escaped, Victorious or rewarded without audited correction record.

### Reliability incident
1. Classify severity: DataIntegrity, Transfer, MatchStart, Gameplay, Monetization, Safety, ClientPerformance.
2. Use kill switches to stop new exposure only.
3. Preserve pending results/receipts/returns and profile leases.
4. Roll back only to a schema-compatible build.
5. Record timeline, affected MatchIds/ResultIds and sanitized reason codes.
6. Close only after backlog reconciliation and owner review.

## 10. Owner decisions

- Analytics event approval and event value definitions.
- Whether to use Roblox custom events only or approved external aggregation.
- Long-term analytics retention and access policy.
- Support case retention and audit access.
- Feature flag owner and emergency authority.
- Rollback approval authority.
- Refund/revocation/compensation policy.
- Incident severity and escalation contacts.
- Whether any monetization event should include Robux value.
- Privacy/legal review.

## 11. Acceptance criteria (not executed)

- Custom event names <=100; <=3 fields; low-cardinality values.
- Event rate remains below current platform limit with batching/aggregation.
- Events originate server-side only.
- Custom event schema contains no prohibited personal/secret data.
- Transaction ledgers remain authoritative and separate from analytics.
- Pending receipts/rewards/returns survive feature kill switches.
- Rollback is schema/lease compatible.
- Support can reconcile same stable IDs without manual duplicate grants.
- Retention/access rules exist for each data class.
- No analytics target rewards idle time or manipulative friction.

## 12. Status

- [x] Official custom-event limits, rate limit and retention researched.
- [x] Event dictionary and funnel definitions drafted.
- [x] Privacy/minimization and transaction/analytics separation defined.
- [x] Feature kill switches and invariants specified.
- [x] Rollback manifest and support/refund runbook drafted.
- [ ] Owner/privacy review.
- [ ] Analytics/operations implementation separately authorized.
- [ ] Testing/verification separately authorized.

No implementation, testing or publishing occurred.

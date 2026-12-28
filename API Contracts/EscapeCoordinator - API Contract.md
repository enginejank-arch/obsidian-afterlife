# Ruined Season — EscapeCoordinator API Contract

**Version:** 0.1  
**Status:** Proposed design contract — implementation pending  
**Owner:** EscapeCoordinator validates individual extraction interactions. ObjectiveService owns extraction readiness; SurvivorStateService owns individual participant outcomes; MatchService owns the final winner.

## 1. Responsibilities

EscapeCoordinator is the only public path from an in-world extraction interaction to an individual Escaped participant state. It does not own objective graph progress, combat health, participant state storage or match winner selection.

## 2. Dependencies

- Players
- pinned MatchId/MapId/MapVersion context
- server-owned extraction marker registry
- ObjectiveService
- SurvivorStateService
- RoleService
- MatchService phase/readiness provider
- server clock and rate limiter

## 3. API

- EscapeCoordinator.new(dependencies)
- Initialize(matchContext, mapContext, objectiveService, survivorStateService) -> success, readinessSnapshotOrNil, reason
- AttemptEscape(player, extractionMarkerId, clientRequestId) -> status, escapeSnapshotOrNil, serverEscapeOperationIdOrReason
- GetEscapeStatus(matchId, userId, escapeOperationId) -> status, escapeSnapshotOrNil, reason
- GetReadiness(matchId) -> readinessSnapshotOrNil, reason
- DestroyMatch(matchId, reason) -> success, reason
- Destroy() -> success

Mutation statuses: Succeeded, AlreadyApplied, Rejected, Conflict, Pending, Unavailable.

## 4. Validation

The server validates exact Player identity, roster membership, Survivor role, current phase, Active participant state, ExtractionReady, pinned marker identity, server-derived distance/region/line-of-sight, required conditions/items, cooldown and rate limit. Client position, UserId, distance, escape success and objective completion are never trusted.

The server creates EscapeOperationId and canonical payload fingerprint. Same request/payload returns original result; same ID with changed marker or participant context returns Conflict.

## 5. Commit

After validation, call SurvivorStateService.MarkEscaped with the stable EscapeOperationId. Only the participant state owner commits Escaped. ObjectiveService remains at ExtractionReady; it does not mark all roster members escaped.

MatchService reads the canonical participant snapshot and applies the approved SurvivorVictoryPolicy. A team victory does not rewrite other participants' individual outcomes.

## 6. Failure and recovery

- Pending/Unavailable does not trigger a second escape operation.
- Duplicate requests return AlreadyApplied.
- Escaped and Eliminated are terminal.
- A disconnected/terminal participant cannot use a stale extraction request after rejoin.
- Match shutdown preserves any unresolved operation identity until resolved or safely handed off.

## 7. Future ideas

- Extraction progress UI with voice-independent cooperative cues.
- Individual escape recap and contribution summary.
- Multiple map-specific extraction markers compiled from the manifest.
- Accessible visual/audio equivalents for extraction-ready and escape-committed states.

## 8. Owner decisions

- Required items/conditions by map.
- Extraction interaction duration and cancellation semantics.
- Survivor victory threshold and match timeout.
- Whether downed players may be carried/rescued to extraction.
- Numeric interaction range and rate limits.

No source implementation, tests, Studio/runtime execution, publishing or deployment occurred.


---

## Individual escape exactness — proposed revision 1.1 — 2026-12-26

Source Research/90 defines AttemptEscape(player, extractionMarkerId, clientRequestId) -> status, escapeSnapshotOrNil, serverEscapeOperationIdOrReason. Validation includes exact Player, roster, Survivor role, Active participant state, phase, ExtractionReady, pinned MapId/MapVersion, server-owned marker, range/region/LOS, required conditions and cooldown. EscapeCoordinator generates EscapeOperationId; only SurvivorStateService commits Escaped. ObjectiveService remains at extraction readiness.


---

## Canonical individual escape tuple — proposed revision 1.2

**Status:** Proposed; owner approval pending.

- AttemptEscape(player, extractionMarkerId, clientRequestId) -> status, escapeSnapshotOrNil, reason.
- GetEscapeStatus(matchId, userId, escapeOperationId) -> status, escapeSnapshotOrNil, reason.

The snapshot contains server-generated EscapeOperationId; the third field is always reason/nil. Validation includes exact Player/roster, Survivor role, Active participant state, MatchId/MapId/MapVersion/PhaseRevision, ObjectiveService ExtractionReady, server-owned marker, server-derived region/range/LOS and approved prerequisites. EscapeCoordinator calls SurvivorStateService.MarkEscaped; it never mutates participant state directly.

Same ID/same fingerprint returns original outcome; same ID/different marker/context returns Conflict. Pending/Unavailable reuses the same EscapeOperationId. Final objective completion does not mark any participant escaped.

See [[../Architecture/2026-12-26 P1 Threat Combat Survivor State and Escape Exact Contract Reconciliation]].


## Escape event and recipient projection follow-on

See [[Match Event and Presentation Delivery - API Contract]] and [[../Research/2026-12-27 Ruined Season Gameplay-to-Presentation Event Contract Deep Research]].

ExtractionReady is an objective aggregate fact; ParticipantEscaped is a distinct SurvivorStateService participant transition. Publish the latter only after MarkEscaped commits with the stable EscapeOperationId and ParticipantRevision. Client escape animation, extraction sound or final-objective cue cannot establish escape success. Build per-recipient safe projections and reconcile reconnect from participant/outcome snapshots.

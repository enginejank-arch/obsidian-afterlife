# Match Participant State, Disconnect Resolution, and Rejoin Architecture Review

Date: 2026-12-26
Wave: 36
Status: GitHub-only static source/design review
Game source: enginejank-arch/Afterlife main
Reviewed MatchService blob: 81c9bb8f67cd159eed530d6d357f818d2c0f76f6
Related: [[MatchService Lifecycle, Settlement, and Runtime Ownership Review]], [[Shared Gameplay Domain API Contract v1]], [[MatchService - API Contract..]], [[ObjectiveService and Map Content - Runtime Authority Contract]]

## Executive summary

The current MatchService represents participant lifecycle using assignments, a mutable ActiveSurvivorCount, and a DisconnectedUserIds boolean map. ObjectiveService tracks roster membership and objective contributors but does not own participant condition. There is no canonical participant-state aggregate for Connected, Downed, Escaped, Eliminated, Disconnected, Rejoining, or Spectating.

The current disconnect behavior is asymmetric:
- Survivor departure immediately decrements ActiveSurvivorCount.
- Threat departure calls an injected DisconnectPolicy.
- The Threat disconnect marker is set before policy success; if policy fails, a later duplicate removal event is treated as already handled.
- No explicit rejoin grace or re-admission state transition exists in MatchService.
- Outcome snapshots do not include an authoritative participant-state projection.

Wave 36 defines the missing participant-state authority and refines MATCH-001/MATCH-015 rather than duplicating them.

## 1. Current source behavior

MatchService stores:
- Assignments by UserId.
- ThreatUserId.
- ActiveSurvivorCount.
- DisconnectedUserIds.
- Phase and Outcome.

HandlePlayerRemoving:
1. Ignores players not in the match assignment map.
2. Returns success if UserId is already marked disconnected.
3. Marks UserId disconnected before role-specific resolution.
4. For Threat, invokes injected DisconnectPolicy with MatchId, UserId, and current Phase.
5. If the policy errors or returns an invalid outcome, returns ThreatDisconnectPolicyFailed but leaves the disconnected marker set.
6. For Survivor, decrements ActiveSurvivorCount immediately and evaluates match outcome.

There is no explicit state transition for downed, escaped, eliminated, rejoining, spectator, or grace-period participants. The disconnect policy module is not present/approved.

## 2. Findings

### MATCH-019 — Disconnect handling is not a participant state machine

The boolean DisconnectedUserIds map cannot distinguish transient disconnect, permanent forfeiture, rejoin grace, elimination, escaped, or spectator states.

Design: one match-scoped ParticipantStateService owns a versioned participant record for every admitted roster identity. MatchService consumes participant-state transitions and derives outcomes from the authoritative participant snapshot.

### MATCH-020 — Threat disconnect failure is marked handled before policy success

HandlePlayerRemoving writes DisconnectedUserIds[userId] = true before calling DisconnectPolicy. If policy throws or returns an invalid outcome, subsequent calls return early and cannot retry the unresolved decision.

Design: separate event receipt from decision completion. Use DisconnectOperationId and states Received, Resolving, Resolved, RetryPending, and Escalated. Mark the participant transition committed only after the approved policy outcome is durably/authoritatively accepted. Duplicate event delivery returns the same operation result.

### MATCH-021 — Survivor disconnect semantics are hard-coded to immediate elimination

Every Survivor PlayerRemoving decrements ActiveSurvivorCount immediately. No rejoin grace, network interruption distinction, or phase-specific policy exists.

Design: DisconnectPolicy explicitly defines per-role/per-phase behavior. Possible policies include immediate forfeiture, bounded rejoin grace, or match abort/draw. Do not silently choose one. The owner must approve the V1 rule.

### MATCH-022 — Rejoin has no canonical identity/state restoration contract

The match runtime has no participant-state transition that changes Disconnected/Grace to Rejoining/Connected. The MatchService disconnected marker is not cleared by an explicit rejoin protocol.

Design: rejoin requires exact MatchId, original roster membership, current server admission verification, exact Player instance, profile lease ownership, unexpired grace token, and a single-use rejoin claim. Rejoin must not restore a role or inventory from client-provided data.

### MATCH-023 — ActiveSurvivorCount is a mutable projection, not a derived invariant

The count is decremented imperatively on disconnect. ObjectiveService outcome snapshot currently exposes only SurvivorEscapeComplete. No single source reconciles Connected, Downed, Escaped, Eliminated, Disconnected, or Rejoining participants.

Design: derive all role counts from a versioned participant snapshot. Store explicit terminal and active statuses; never independently mutate a second count without a revisioned source transition. Match outcome evaluation consumes one coherent snapshot revision.

### MATCH-024 — Match outcome policy is not bound to participant-state revision

ResolveMatch accepts an outcome string, while EvaluateMatchOutcome reads ObjectiveService and MatchService state separately. No expected participant revision or immutable outcome snapshot is supplied by a single aggregate owner.

Design: CommitOutcome accepts MatchId, expected MatchRevision, participant snapshot revision, objective graph revision, phase revision, cause, and canonical outcome envelope. Reject stale snapshots and duplicate conflicting terminal commits.

## 3. Proposed participant state model

Participant states:
- Admitted — roster identity verified, profile not necessarily ready.
- Ready — profile session and role assignment are available.
- Active — eligible to participate in current gameplay.
- Downed — incapacitated but potentially recoverable.
- Escaped — terminal survivor state for the match.
- Eliminated — terminal non-escaped survivor state.
- DisconnectedGrace — temporarily absent under an approved grace policy.
- Rejoining — a single-use rejoin claim is being validated.
- Forfeited — terminal departure under the approved policy.
- Spectating — nonparticipating presentation state, if approved for V1.

Threat-specific state:
- ActiveThreat.
- ThreatDisconnectedGrace.
- ThreatForfeited.
- ThreatReplacementPending (only if a replacement/AI fallback is explicitly approved).

The model must define legal transitions by role and phase. These labels are proposals, not current source states.

## 4. Count and outcome semantics proposal

The participant snapshot should provide:
- RosterCount.
- ConnectedSurvivors.
- DownedSurvivors.
- EscapedSurvivors.
- EliminatedSurvivors.
- DisconnectedGraceSurvivors.
- RejoiningSurvivors.
- ActiveThreatCount.
- ThreatAvailability.
- SnapshotRevision.

The owner must decide whether Downed and DisconnectedGrace count as active survivors, whether Rejoining pauses or resumes timers, and which statuses satisfy the final escape or threat victory conditions.

Outcome computation must be deterministic from one immutable snapshot. The same snapshot revision and policy revision must always produce the same result.

## 5. Disconnect operation protocol

1. Receive PlayerRemoving for exact Player instance.
2. Resolve roster assignment and current participant revision.
3. Create idempotent DisconnectOperationId.
4. Transition participant to DisconnectPending/DisconnectedGrace according to approved policy.
5. Run phase/role policy through one authority.
6. If policy requires a terminal outcome, submit the canonical outcome envelope to MatchService.
7. If persistence/policy operation fails, retain RetryPending state and expose a sanitized diagnostic.
8. Duplicate event deliveries return the existing operation status.
9. Rejoin or grace expiry resolves the same operation; it does not create a second participant identity.

## 6. Rejoin protocol proposal

- The player must belong to the immutable match roster.
- MatchId and reserved server identity must match the live match.
- The grace policy must still be open.
- A single-use RejoinClaimToken and generation are created by the server.
- Profile session ownership must be valid before role/inventory projection is restored.
- Only server-held participant, role, and inventory snapshots may restore state.
- A stale rejoin worker cannot overwrite a newer Player instance.
- Rejoin expiry and timer behavior are explicit owner decisions.

No rejoin behavior is implemented by this design.

## 7. Threat disconnect policy matrix

The owner must explicitly define:
- Lobby.
- Preparation.
- Active.
- Escalation.
- FinalObjective.
- Results/Returning.

Possible outcomes include ThreatVictory, SurvivorVictory, Draw, InvalidMatch, bounded grace, or a separately approved replacement. No AI fallback is assumed. A policy failure must remain retryable and cannot be treated as a resolved disconnect.

## 8. Cross-service ownership

- ParticipantStateService: canonical roster participant status and revision.
- MatchService: phase, outcome commit, and match revision.
- ObjectiveService: objective graph/progress and objective revision.
- RoleService: role assignment and role projection.
- PlayerProfileSessionService: profile readiness and lease owner.
- MatchRuntimeService: admission and rejoin orchestration.
- DisconnectPolicy: approved role/phase policy.
- Bootstrap: construction and shutdown ordering.

## 9. Deferred owner decisions

- Survivor disconnect grace duration.
- Threat disconnect grace duration and phase-specific result.
- Whether downed survivors count as active.
- Rejoin eligibility, grace, and timer pause behavior.
- Whether a replacement threat or AI fallback is permitted.
- Spectator mode in V1.
- Draw/InvalidMatch rewards and progression.
- Whether disconnected players can receive end-of-match rewards.

No policy or numeric value is approved here.

## 10. Explicit non-actions

No game source changed. No implementation, tests, Studio execution, runtime simulation, publishing, deployment, or playtesting occurred. V1 remains incomplete, operationally unverified, and not monetized.

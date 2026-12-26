# ParticipantStateService and DisconnectPolicy Contract

Version: 1.0
Status: Proposed architecture — implementation not authorized
Proposed module: ParticipantStateService
Related: [[Match Participant State, Disconnect Resolution, and Rejoin Architecture Review]], [[MatchService - API Contract..]], [[Shared Gameplay Domain API Contract v1]]

## 1. Authority

ParticipantStateService owns canonical match-scoped participant state. MatchService owns match phase and terminal outcome. DisconnectPolicy is a server-only approved policy. Client state is presentation only.

## 2. Participant record

- MatchId
- UserId
- Role
- ParticipantState
- ParticipantRevision
- LastTransitionId
- DisconnectedAt
- GraceExpiresAt
- RejoinGeneration
- TerminalReason
- UpdatedAt

No player display name or client-supplied status is authoritative.

## 3. State vocabulary

Proposed: Admitted, Ready, Active, Downed, Escaped, Eliminated, DisconnectedGrace, Rejoining, Forfeited, Spectating. Threat-specific statuses are ActiveThreat, ThreatDisconnectedGrace, ThreatForfeited, and optional ThreatReplacementPending only if approved.

Legal transitions are role- and phase-specific. Terminal statuses cannot silently return to Active.

## 4. Transition command

- MatchId
- UserId
- TransitionId
- ExpectedParticipantRevision
- ExpectedMatchRevision
- CommandKind
- ServerAuthorityId
- CanonicalPayload
- PayloadFingerprint

Duplicate TransitionId with identical payload is idempotent. Reuse with a different payload is a conflict. A stale expected revision is rejected.

## 5. Disconnect lifecycle

Received → Resolving → Resolved, RetryPending, or Escalated.

A disconnect marker is not terminal until the approved policy succeeds. Duplicate PlayerRemoving delivery returns the existing operation result. A failed policy remains visible and retryable.

## 6. Rejoin

Rejoin requires original roster membership, exact MatchId/server identity, open grace policy, single-use server claim, exact current Player instance, and valid profile lease. No client-supplied role, inventory, or participant status is accepted.

## 7. Snapshot and outcome

A versioned snapshot derives all participant counts from canonical states. MatchService commits outcomes against expected match, participant, objective, and phase revisions. One terminal outcome envelope is allowed per MatchId.

## 8. Owner approvals

Survivor/Threat grace periods, phase-specific disconnect result, downed count semantics, rejoin/timer behavior, AI fallback, spectator support, and rewards for disconnected participants require explicit approval.

## 9. Current status

The current MatchService uses DisconnectedUserIds and ActiveSurvivorCount; no canonical participant state service or rejoin protocol is implemented. DisconnectPolicy remains an unresolved dependency. Design only.

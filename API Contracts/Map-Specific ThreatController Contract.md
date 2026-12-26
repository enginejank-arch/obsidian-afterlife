# Map-Specific ThreatController Contract

Version: 1.0
Status: Proposed architecture — implementation not authorized
Related: [[Map-Specific Threat Controller Architecture and Competitive Fairness Review]], [[ParticipantStateService and DisconnectPolicy Contract]], [[ObjectiveService and Map Content - Runtime Authority Contract]]

## 1. Shared interface

- Initialize(matchContext, mapManifest, threatUserId)
- Start()
- OnPhaseChanged(phaseSnapshot)
- OnParticipantChanged(participantSnapshot)
- OnObjectiveChanged(objectiveSnapshot)
- HandleAbilityIntent(player, commandEnvelope)
- GetThreatSnapshot(forUserId, visibilityPolicy)
- Stop(reason)
- Destroy()

## 2. Authority

The server derives identity, role, phase, participant state, position, target eligibility, cooldown, resource balance, and time. Clients send intent only. No client hit, damage, hazard, survival, or outcome claim is authoritative.

## 3. Command envelope

ProtocolVersion, MatchId, CommandId, ExpectedThreatRevision, AbilityId, TargetReference, ClientInputSequence, ClientTimestamp (diagnostic only).

Idempotency key plus payload fingerprint is mandatory. A conflicting replay is rejected.

## 4. Phase policy

Every ability declares allowed phases, participant prerequisites, resource/cooldown costs, target rules, telegraph/counterplay, effect bounds, and cleanup owner. Results/Returning/Closed reject gameplay mutations.

## 5. Forgotten Valley

DisasterController owns bounded hazard fields, weather/environment state, terrain event activation, shelter mitigation, and evacuation pressure. High-impact hazards require readable warning and survivor counterplay. Effects are match-scoped and server-authoritative.

## 6. Hollow Forest

WardenController owns movement authority, perception, attack resolution, traps, capture/condition integration, and cooldown/resource rules. Server validates position, range, line of sight, cooldown, target state, and movement. Client hit claims are ignored.

## 7. Fairness

No paid competitive advantage. High-impact effects require readable counterplay. Role-specific information is deliberate. Accessibility cues must communicate equivalent critical danger. No unrestricted private survivor data is exposed to Threat.

## 8. Cleanup

All effects are tagged by MatchId, ControllerGeneration, AbilityId, and CommandId. Shutdown invalidates generation before cleanup. Every effect reports cleanup outcome. Only ParticipantStateService commits participant terminal state; only MatchService commits match outcome.

## 9. Status

Design only. No map-specific Threat controller source, abilities, balance, assets, or UI controls exist in the current source tree. AI fallback and gameplay policies require owner approval.

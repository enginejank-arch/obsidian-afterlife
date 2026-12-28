# Ruined Season — Match Outcome V1 Implementation Clarification

**Date:** 28 December 2026  
**Authority:** Explicit project-owner instruction in the Agent 2 Threat Systems & Complete Match Experience execution brief, including permission to make creative decisions where the existing approved direction leaves an implementation choice.  
**Record type:** Owner-directed implementation clarification; **not a numbered OD decision**. The consolidated register remains 0 Pending / 69 Approved / 0 Rejected.

## Selected V1 team victory rule

Use **AtLeastOneEscaped** as the V1 team Survivor victory rule.

- An individual Survivor is Escaped only after the trusted EscapeCoordinator validates the exact map-version-pinned extraction marker and SurvivorStateService commits that participant's terminal state as Escaped.
- One or more individually Escaped Survivors produce team-level SurvivorVictory.
- Other participants keep their own individual states. A Survivor who did not escape is never rewritten to Escaped merely because the team won.
- ExtractionReady, objective completion, entering an extraction area or a client claim is not an individual escape.
- If the terminal extraction deadline is reached with no individual escape, the outcome is ThreatVictory.
- If every Survivor is terminal and none escaped, the outcome is ThreatVictory.
- A pending downed transition, reconnect, disconnect grace interval or infrastructure recovery blocks finalization until reconciled.
- A verified Threat forfeit produces SurvivorVictory. A pre-start roster/initialization abort is AbortedNoContest, not a normal win/loss.
- Infrastructure terminal failure may produce AbortedNoContest; uncertain infrastructure state remains Pending and is reconciled.

This chooses one of the options already documented under OD-020 while preserving the approved ownership boundary: MatchService owns the final winner; SurvivorStateService owns individual participant states; EscapeCoordinator owns individual extraction; ObjectiveService owns extraction readiness only.

## Disconnect and pause contract

- Survivor disconnect transitions to DisconnectedPending. It does not count as an escape or immediate elimination.
- The match continues while the Survivor reconnect policy is unresolved; the participant remains pending for outcome purposes.
- Threat disconnect pauses the match simulation and preserves the remaining phase time. The Threat's configured grace window is authoritative.
- A verified rejoin requires exact MatchId, TransferId, MapVersion and RosterRevision, dedicated MatchReconnect admission and a fresh profile lease. A successful Threat rejoin resumes the same phase with its remaining time.
- On configured grace expiry, Threat forfeit yields SurvivorVictory. Survivor grace expiry terminalizes only that individual participant, then the canonical outcome policy is reevaluated.
- No AI takeover or replacement Threat is introduced in V1.

## Numeric and economy boundaries remain closed

This clarification does not set a duration, grace interval, cooldown, range, damage amount, resource amount, reward amount, contribution weight, grant cap, retry count, retention period or asset ID. Those values continue to come from explicitly versioned, approved server configuration. Missing configuration remains fail-closed.

Ordinary rewards still require complete immutable result facts, authoritative reward eligibility and validated contribution metrics. AFK/meaningful-participation eligibility is not inferred from match presence or elapsed time. If those facts or the approved RewardPolicy configuration are unavailable, result/reward finalization remains Pending and is retried through the canonical durable lifecycle; no incomplete RewardPlan is committed.

## Ownership and integration

- **MatchService:** sole phase and final outcome authority; calls MatchOutcomeCoordinator and commits only a policy decision.
- **MatchOutcomeCoordinator:** obtains one canonical participant/objective snapshot and applies versioned outcome/disconnect policies.
- **SurvivorStateService:** canonical per-participant state and revisions.
- **EscapeCoordinator:** individual escape validation/commit.
- **ThreatService:** server-authoritative ability lifecycle only; does not write outcomes.
- **MatchResultsService / MatchResultsRepository:** immutable result, RewardPlan, grant-delivery and return ledgers.
- **RewardService:** delivers persisted grant obligations; it does not calculate or invent reward values.
- **Agent 1 MatchPlace composition:** constructs/injects services and approved policy/config providers.
- **Agent 3 map production:** authors exact extraction, hazard, spawn/anchor and ability-region references.
- **Agent 4 Survivor client:** presents warnings, counterplay, escape and final outcomes.

## Verification truth

This is an implementation policy clarification, not proof of runtime readiness. The five maps remain individually gated by map assets, canonical references, versioned profiles and Studio verification. Tests must separately prove 1v1 on every map, full 1v11 Survivor rosters, individual escape states, timeout, both disconnect paths, uncertain result persistence, rewards and return. Source tests authored or registered are not considered executed until run; Studio and multiplayer status require actual Roblox evidence.

# MatchService Lifecycle, Settlement, and Runtime Ownership Review

Date: 2026-12-26
Wave: 29
Status: Static source/design review only
Game repository: `enginejank-arch/Afterlife` — `main`
Vault branch: `research/phase-1-foundation`
Related designs: [[V1 Runtime Composition and Release Dependency Design]], [[Lobby Lifecycle Retention and Shutdown Notification Design]]
Related contract: [[MatchService - API Contract..]]

---

## 1. Purpose and checkpoint

Wave 28 identified the missing MatchPlace composition root. Wave 29 moves one layer deeper: reconcile the existing MatchService and its collaborators against the MatchService contract, and define the lifecycle, outcome, settlement, and teardown invariants required before integration.

This review is based on committed source, not runtime behavior. No tests, Studio, runtime simulation, implementation, publishing, deployment, or playtesting were performed.

## 2. Source inventory

| Module | Reviewed blob | Architectural responsibility |
|---|---|---|
| MatchService | `81c9bb8f67cd159eed530d6d357f818d2c0f76f6` | Match aggregate, phases, timers, outcome orchestration |
| MatchRuntimeService | `f5f758f3478aa0b71145fe420d28b94d79080246` | Roster/profile readiness and startup orchestration |
| RoleService | `4066f18cebda284f7454a3d0e035ac3d2450052f` | Fair threat assignment and local role ownership |
| RoleHistoryStore | `7115464b6ed993e3a9017a5c3a8e4db6b6771857` | Persistent role-history selection |
| MapLoader | `2fa886737fa2f2d3658de8d5389171ae3b9bcc10` | Server-owned map template loading |
| ObjectiveService | `6cf58331294e03b98fd484dea1b0fa542c2a438e` | Objective graph and progress authority |
| RewardService | `e0ff47e3291d6496f44963cdd706b6e1a11c5de7` | Per-player reward grant orchestration |
| PlayerDataService | `39db028aaa85765a59c258b491f8d1ef3152cce1` | Profile persistence and idempotent grant ledger |
| MultiplayerConfig | `3cacff933d2cc41a58e73092adb052ab102d9a58` | Player limits, phase timings, retry/config gates |

## 3. Current lifecycle as source-authored

1. MatchArrivalService produces a durable, backend-verified completed roster.
2. MatchRuntimeService waits until every roster player has a loaded profile session.
3. MatchRuntimeService calls MatchService:InitializeMatch.
4. MatchService validates the record, roster, player presence, map ID, and roster bounds.
5. MapLoader loads the server-owned template.
6. ObjectiveService creates the objective graph.
7. RoleService selects and commits the threat through RoleHistoryStore.
8. ObjectiveService receives the roster.
9. MatchService stores its in-memory match aggregate and MatchRuntimeService calls StartMatch.
10. Phase timers advance Preparation → Active → Escalation → FinalObjective.
11. Objective completion or survivor-count exhaustion can resolve an outcome; final-objective timeout resolves ThreatVictory.
12. RewardService grants per-user transactions; after all grants report success, MatchService enters Results.
13. Results and Returning timers eventually enter Closed and trigger cleanup.

Important: this is the current code path's intended sequence, not a claim that the sequence is composed in MatchPlaceBootstrap or operationally observed.

## 4. Findings

### MATCH-008 — Initialization continuation after Destroy

RoleService:AssignRoles calls persistent history reads/updates and may yield. MatchService checks _destroyed only at InitializeMatch entry. Destroy can run during the yield, after which the continuation can still write the match aggregate. A destroyed service can therefore be resurrected by stale initialization work.

### MATCH-009 — Reward settlement continuation after Destroy

ResolveMatch yields while RewardService grants per-user transactions. It does not capture/revalidate a service generation and exact match aggregate after the yield before writing Outcome and changing phase. Destroy clears _match. This is a concrete stale-continuation hazard and refines MATCH-005.

### MATCH-010 / MATCH-018 — Public phase bypass and missing terminal cause

SetPhase is public. The transition table allows direct transitions into Results from multiple nonterminal phases, while SetPhase accepts only a phase string. Such a call can bypass ResolveMatch and RewardService, leaving no committed outcome or settlement envelope. Terminal transitions need a single owner and a typed reason/outcome contract.

### MATCH-011 / MATCH-017 — Cleanup false-completion

_cleanupMatch sets _cleaned before it knows whether objective clear, local role clear, durable role-selection finalization, and map destruction succeeded. Each operation is pcall-wrapped but its result is discarded. A failed durable finalization cannot be distinguished from successful cleanup and the aggregate refuses later cleanup attempts. Cleanup needs per-resource idempotent outcomes and retry ownership.

### MATCH-012 — Runtime startup worker outlives Destroy

MatchRuntimeService spawns an asynchronous startup worker. Destroy disconnects event subscriptions but does not invalidate the worker. After a yielding InitializeMatch/StartMatch call, the worker may still set _initialized/_started, schedule retries, or reject the roster. A runtime generation fence is required after every yield and before every state write or player action.

### MATCH-013 — Setup-time roster disconnect gap

MatchRuntimeService forwards PlayerRemoving only after _started. During initialization, RoleService may be awaiting DataStore work. RoleService validates Player instances before the yield but does not revalidate exact Player identity and parent membership after the yield before committing local assignments. The roster needs a setup lease/fence and a documented abort/rejoin policy.

### MATCH-014 — Objective mutations lack a phase gate

ObjectiveService.UpdateProgress validates the player, roster, role, objective state, interaction ID, and progress amount, but it does not enforce MatchService phase. The trusted interaction adapter is not yet integrated. Phase legality must be enforced by server-side service ownership, not by UI visibility.

### MATCH-015 — Outcome participant-state contract is incomplete

MatchService optionally reads ActiveSurvivorCount from ObjectiveService:GetOutcomeSnapshot, but ObjectiveService currently returns only SurvivorEscapeComplete. MatchService's own count changes on Survivor PlayerRemoving, but no integrated PlayerCondition/incapacitation service updates it. Define one authoritative participant-state model for Connected, Disconnected, Downed, Eliminated, Escaped, and Rejoining states.

### MATCH-016 — Reward retry exhaustion has no durable owner

Reward failures stop the phase timer and retry in memory. At MaxAttempts, the service emits RewardRecoveryExhausted but leaves the pending outcome unresolved. Process shutdown loses the retry owner. Persist immutable outcome/settlement manifests and make pending per-user grants discoverable by a recovery worker.

## 5. Cross-service invariants

1. A stale operation may never mutate a destroyed or superseded match aggregate.
2. A reserved MatchPlace accepts one match identity; every dependency operation is fenced by MatchId and generation.
3. Only one terminal outcome envelope can be committed for a MatchId.
4. Reward settlement is separate from outcome determination and separate from match-phase timers.
5. Every per-user grant is idempotent and bound to a canonical immutable grant payload/revision.
6. A pending settlement remains discoverable after process restart.
7. Cleanup reports local resource release separately from durable finalization.
8. Objective progress is legal only in phases explicitly allowed by the authoritative match policy.
9. Player departure during setup is resolved before Preparation begins.
10. Role-history selection finalization must not be inferred from clearing in-memory role maps.
11. Shutdown reports pending settlement and cleanup obligations; it does not silently claim success.
12. Client notifications and snapshots are projections, never authority.

## 6. Proposed aggregate state model

```mermaid
stateDiagram-v2
  [*] --> Admitting
  Admitting --> Initializing: roster + profiles complete
  Initializing --> Ready: map + objectives + roles committed
  Initializing --> Aborting: setup failure or roster invalidated
  Ready --> Preparation: StartMatch
  Preparation --> Active
  Active --> Escalation
  Escalation --> FinalObjective
  FinalObjective --> OutcomePending
  Active --> OutcomePending: terminal condition
  Escalation --> OutcomePending: terminal condition
  OutcomePending --> Settling
  Settling --> Results: all required grants confirmed
  Settling --> SettlementPending: retry/deadline exhausted
  SettlementPending --> Settling: recovery worker resumes
  Results --> Returning
  Returning --> Closed
  Aborting --> CleanupPending
  Closed --> CleanupPending
  CleanupPending --> Cleaned
```

This is a proposed architecture state model, not current implementation. Owner policy is still required for draw/invalid match, disconnect/rejoin, shutdown during active play, reward deadline, and return-to-lobby failure.

## 7. Proposed API/ownership split

- MatchRuntimeService: admission, profile readiness, startup orchestration, setup roster invalidation, and startup worker generation.
- MatchService: one match aggregate, legal phase transitions, immutable outcome envelope, participant-state projection, and lifecycle status.
- RoleService: local assignment ownership and role attributes.
- RoleHistoryStore: durable selection claim/commit/finalize semantics.
- MapLoader: validated map content version, loaded instance ownership, and idempotent cleanup.
- ObjectiveService: objective graph, interaction ledger, and objective state; phase legality comes from a server-owned policy contract.
- RewardService: immutable grant manifest and per-user settlement orchestration.
- PlayerDataService: profile lease-checked durable grant ledger.
- Bootstrap: dependency construction, one shutdown budget, and per-service cleanup outcome reporting.

## 8. Deferred policy decisions

- Survivor disconnect: immediate elimination or bounded rejoin grace.
- Threat disconnect: current injected policy must be explicitly defined for each phase.
- Draw/InvalidMatch: eligible rewards, no rewards, or partial compensation.
- Shutdown during active match: abort, preserve for recovery, or terminal outcome.
- Settlement deadline: whether results UI waits for all grants or shows pending settlement.
- Cleanup failure: retry locally, hand off to operator recovery, or keep server alive.
- Objective phase matrix: which objective types are active in each phase.
- Match end/return failure: player routing, retry, and durable completion semantics.

No recommendation here silently approves these policies.

## 9. V1 readiness implications

MatchService is source-authored and has source-level integration with its direct collaborators. It is not wired into MatchPlaceBootstrap. MatchRuntimeService has no generation fence for in-flight startup. RewardPolicy remains absent. Match maps and world interaction adapters are not production-authored. Client presentation and return flow remain incomplete. Monetization catalog and published PlaceIds remain blockers.

## 10. Explicit non-actions

No game source was changed. No implementation, testing, Studio execution, runtime simulation, publishing, deployment, or playtesting occurred. This is a design and static-review artifact only. Human playtesting remains gated until the user-defined V1 operational and monetization conditions are met and separately authorized.

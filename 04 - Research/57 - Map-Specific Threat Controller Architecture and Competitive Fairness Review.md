# Map-Specific Threat Controller Architecture and Competitive Fairness Review

Date: 2026-12-26
Wave: 40
Status: Design-only architecture expansion
Project: AFTERLIFE — asymmetric multiplayer survival horror
Reference population: 8–12 players; one player-controlled Threat; 7–11 Survivors.
Related: [[Shared Survivor and map-specific Threat architecture]], [[Objective Graph Runtime Authority and Map Content Manifest Review]], [[Match Participant State, Disconnect Resolution, and Rejoin Architecture Review]], [[V1 Readiness Dependency Graph, Critical Path, and Release Gate Register]]

## Executive summary

AFTERLIFE's defining promise is that another real player controls the danger. The two maps must therefore deliver different Threat fantasies rather than reskinning one generic monster controller:

- The Forgotten Valley: one player controls a catastrophic environmental disaster through a Disaster Controller.
- The Hollow Forest: one player controls a physical monster through a Warden Controller.

The shared contract should standardize authority, lifecycle, phase integration, participant eligibility, objective interaction, telemetry, and fair counterplay. It should not force both Threats into the same ability/resource model.

No Threat gameplay modules, abilities, balance values, assets, or client controls are implemented by this document.

## 1. Shared ThreatController boundary

Proposed match-scoped interface:
- Initialize(matchContext, mapManifest, threatUserId)
- Start()
- OnPhaseChanged(phaseSnapshot)
- OnParticipantChanged(participantSnapshot)
- OnObjectiveChanged(objectiveSnapshot)
- HandleAbilityIntent(player, commandEnvelope)
- GetThreatSnapshot(forUserId, visibilityPolicy)
- Stop(reason)
- Destroy()

The shared controller owns:
- Threat player identity and authorization.
- MatchId and controller generation.
- Phase/action policy.
- Ability command idempotency.
- Cooldown and resource accounting.
- Server-side effect creation and cleanup.
- Sanitized public/private presentation projections.
- Match telemetry and outcome handoff.

Map-specific controllers own their unique verbs, world interactions, threat state, counters, and counterplay.

## 2. Threat command envelope

Every ability intent includes:
- ProtocolVersion
- MatchId
- CommandId
- ExpectedThreatRevision
- AbilityId
- TargetReference (server-resolvable, not trusted raw instance)
- ClientInputSequence
- ClientTimestamp (diagnostic only)

The server derives Player.UserId, role, phase, participant state, location, cooldown, resource balance, target eligibility, and authoritative time. Client timestamps and claimed hit results never establish authority.

The command is accepted only when:
1. Exact player instance is the assigned Threat.
2. MatchId/controller generation is current.
3. Phase policy permits the ability.
4. Threat participant state is ActiveThreat.
5. Cooldown and resource requirements are satisfied.
6. Target and world context are server-validated.
7. CommandId is not a conflicting replay.
8. Ability revision is current.
9. The effect can be applied without violating map/participant state invariants.

## 3. Forgotten Valley — Disaster Controller

### Player fantasy

The Threat is a disaster conductor shaping escalating environmental danger. The controller should create pressure, force route changes, challenge shelter/resource planning, and disrupt objectives without becoming an invisible arbitrary kill switch.

### Proposed subsystems

- DisasterDirector: match-scoped phase and escalation orchestration.
- HazardFieldService: server-owned hazard regions, intensity, exposure, and expiry.
- WeatherStateService: approved weather/visibility/temperature/precipitation state.
- TerrainEventService: bounded map event activation; no arbitrary destruction.
- ShelterMitigationService: shelter protection and failure-state integration.
- EvacuationPressureService: route pressure and objective timing.
- DisasterAbilityPolicy: allowed abilities, target contexts, cooldown/resource rules.
- DisasterPresentationProjector: public environmental cues and private Threat controls.

### Ability categories (design concepts)

- Forecast: reveal or telegraph a future hazard region.
- Shift: redirect or intensify an existing hazard within bounded rules.
- Surge: temporarily increase environmental pressure in a region.
- Disrupt: interfere with a resource/route/objective through a defined server action.
- Recede: trade current pressure for a later strategic advantage.

These are concept categories, not approved abilities or final names.

### Survivor counterplay

- Read clear environmental telegraphs.
- Gather and spend resources to prepare shelters.
- Reinforce or repair safe structures.
- Choose routes based on changing hazard forecasts.
- Complete mitigation/evacuation objectives.
- Coordinate rescue of downed or exposed players.
- Trade time, resources, and exposure through explicit decisions.

### Fairness invariants

- Every lethal or high-impact hazard has readable warning and an approved response window.
- Hazard effects have bounded spatial extent, duration, and stacking.
- Shelters and mitigation have predictable, documented protection rules.
- No client decides hazard exposure, damage, or survival.
- Threat abilities cannot bypass final objective/outcome authority.
- A failed hazard command cannot partially spend resources or apply effects.
- Environmental events are match-scoped and fully cleaned up.

## 4. Hollow Forest — Warden Controller

### Player fantasy

The Threat is a physical hunter controlling space, pursuit, ambush, and pressure. The Warden should feel responsive and skillful while Survivors have meaningful information, stealth, escape, and rescue options.

### Proposed subsystems

- WardenStateService: server-owned Warden state and revision.
- WardenMovementAuthority: movement intent validation and world collision policy.
- PerceptionService: server-derived visibility, sound/noise, and tracking cues.
- AttackResolutionService: range, line-of-sight, cooldown, target state, and hit validation.
- AbilityCooldownService: ability-specific cooldown and resource budget.
- TrapService: placement, arming, detection, disarm, and expiry.
- CaptureConditionService: downed/captured/eliminated transitions integrated with ParticipantStateService.
- WardenPresentationProjector: private Warden controls and approved public warning cues.

### Ability categories (design concepts)

- Hunt: follow an authorized trail or noise cue.
- Lunge: short bounded traversal/attack with a clear wind-up.
- Trap: place a detectable or contextually discoverable obstacle.
- Roar: create a temporary information or pressure effect.
- Recover: trade tempo for recovery from a counterplay action.

These are concept categories, not approved abilities or balance values.

### Survivor counterplay

- Manage noise and visibility.
- Use terrain and shelter to break pursuit.
- Detect, avoid, or disarm traps.
- Rescue teammates and protect objective progress.
- Use map resources to create temporary escape opportunities.
- Read attack wind-ups and use movement/positioning to evade.

### Fairness invariants

- Server validates Warden position, target, line-of-sight, attack range, cooldown, and participant eligibility.
- Client hit claims are never authoritative.
- High-impact attacks have readable wind-up/counterplay windows.
- Traps have consistent placement, visibility/discovery, trigger, and disarm rules.
- No paid Warden damage, tracking, speed, or cooldown advantage.
- Movement/physics ownership and correction policy are explicit before implementation.

## 5. Shared phase and outcome integration

ThreatController subscribes to authoritative MatchService phase snapshots and ParticipantStateService revisions. It never advances match phases or commits outcomes directly.

- Preparation: briefing/setup abilities only if explicitly approved.
- Active: standard ability set.
- Escalation: additional pressure only under approved phase policy.
- FinalObjective: only abilities compatible with the final escape/capture rules.
- Results/Returning/Closed: no gameplay mutation; effects are stopped and cleaned.

Every effect is match-scoped and tagged with MatchId, ControllerGeneration, AbilityId, and CommandId. Terminal match transitions invalidate all outstanding effects.

## 6. Competitive information policy

Information asymmetry is intentional, but must be designed rather than accidental:
- Threat receives strategic map-wide controls appropriate to its map fantasy.
- Survivors receive actionable local danger cues and objective context.
- Threat does not receive unrestricted private survivor profile or inventory data.
- Survivor UI does not reveal hidden Threat location unless a mechanic explicitly grants it.
- Audio, visual, and accessibility cues must communicate equivalent gameplay-critical information.
- Platform-integrated chat is used; fixed callouts/pings may support coordination.

## 7. Balance and telemetry model

Track by map/content revision and phase:
- Threat ability usage and success.
- Survivor response/mitigation success.
- Objective completion and failure.
- Escape/capture/elimination outcomes.
- Time under hazard/pursuit.
- Downed/rescue/recovery rates.
- Resource/shelter utilization.
- Disconnect and rejoin outcomes.
- Per-role contribution distribution.

Do not choose numerical targets until actual play patterns are observed in an authorized future playtesting phase. No balance numbers are approved here.

## 8. Failure and cleanup contract

- Controller initialization is transactional; failed startup leaves no partial world effects.
- Ability command processing is idempotent by CommandId + payload fingerprint.
- A failed ability must not partially spend resources.
- Controller generation fences all delayed effects and callbacks.
- Match shutdown invalidates outstanding commands before cleanup.
- Each effect/resource reports cleanup outcome.
- Participant terminal state is committed by ParticipantStateService.
- Match outcome is committed only by MatchService.
- No controller silently falls back to AI; AI fallback requires explicit owner approval.

## 9. Owner decisions

- Whether AI fallback exists in either map.
- Exact map-specific victory/capture/elimination conditions.
- Threat resource model and cooldown philosophy.
- Hazard lethality, warning windows, and shelter protection.
- Warden movement, attack, trap, and capture rules.
- Survivor counterplay resource costs and crafting recipes.
- Information revealed to each role.
- Phase-specific ability matrix.
- Disconnect/rejoin behavior for Threat and Survivors.

## 10. Explicit non-actions

No game source changed. No Threat abilities, modules, maps, assets, balance values, or client controls were implemented. No tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. This is design-only architecture.

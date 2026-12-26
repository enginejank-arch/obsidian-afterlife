# AFTERLIFE Map Objective, Escape, and Outcome Policy Contract

Version: 1.0
Wave: 45
Status: Proposed design contract — implementation not authorized
Related: [[Map-Specific Objective Graph, Escape, and Victory Architecture Review]], [[ObjectiveService and Map Content - Runtime Authority Contract]], [[Map-Specific ThreatController Contract]], [[Survivor Inventory, Resource, Crafting, and Shelter API Contract]], [[AFTERLIFE Security and Remote Authorization Contract]], [[AFTERLIFE Lobby-to-Match Journey and Runtime Integration Contract]]

## 1. Authority

- ObjectiveService owns objective runtime state and dependency transitions.
- MapContentManifest owns immutable map-specific definitions and interaction registry references.
- Trusted map adapters own world interaction verification and derive progress amounts.
- Inventory/resource transaction services own item reservation and consumption.
- EnvironmentEventService (proposed) owns day/night and Blackout state.
- Map-specific ThreatController owns threat actions within server policy.
- EscapeController (proposed) owns per-player escape eligibility and verified escape records.
- MatchService owns final outcome commitment.
- RewardPolicy consumes verified match facts; it does not decide gameplay outcomes.

## 2. Versioned map content manifest

Each map must publish:
- MapId, ManifestVersion, ContentFingerprint.
- ObjectiveDefinitions with unique IDs and validated dependency graph.
- InteractableRegistry entries mapped to server-owned world objects.
- Spawn groups and role spawn requirements.
- ResourceNode, shelter, and crafting registry references.
- Threat ability zones and contest rules.
- Environment event compatibility.
- EscapeSession definition and extraction registry.
- OutcomePolicy revision and terminal predicates.
- Localization/presentation keys.
- Fallback behavior for failed required dependencies.

The manifest is immutable for a running MatchId. A missing or inconsistent manifest blocks initialization.

## 3. Objective lifecycle

States: Locked, Available, InProgress, Completed, Failed.

Allowed transitions:
- Locked → Available when all required dependencies complete.
- Available → InProgress on a valid server-accepted interaction.
- Available/InProgress → Failed only through a declared failure policy.
- InProgress → Completed only after server-derived progress and all required conditions are met.
- Terminal states cannot reopen unless a future explicit reset policy is approved.

Every dependency declares one failure policy:
- Block (only if the whole match has an explicit recovery/terminal path).
- FailDependent.
- UnlockAlternate.
- ReplaceWithFallback.
- IgnoreOptional.

Required objective paths must have a valid route to the escape policy under all permitted threat and environment actions.

## 4. Trusted interaction contract

A client submits intent with a known interaction ID and bounded request identity. Server adapter must:
1. Resolve the interaction ID in the immutable map registry.
2. Derive player identity from the engine Player argument.
3. Verify current match roster, role, alive/eligible state, and match phase.
4. Verify target object class, ancestry, match ownership, and active registry state.
5. Validate server-observed distance, line of sight where required, and relevant physics/network ownership risk.
6. Enforce cooldown, minimum interaction duration, action cadence, and concurrency budgets.
7. Reserve required inventory/resources through the transaction coordinator.
8. Derive progress amount and operation ID server-side.
9. Commit objective progress and resource consumption atomically or compensate on failure.
10. Publish a revisioned authoritative snapshot.

Client-supplied amount, position, inventory, resource balance, completion state, or escape status is never authoritative.

## 5. Escape session

EscapeSession states:
- Unavailable
- Preparing
- Open
- Contested
- Closed

Per-player escape states:
- Ineligible
- Eligible
- Entering
- VerifiedEscaped
- Denied
- Disconnected

Each map policy defines:
- Required prerequisite objective set.
- Escape interaction and spatial validation.
- Capacity and concurrency.
- Whether escaped players leave active play or remain observers.
- Per-player escape verification evidence.
- Aggregate survivor victory predicate.
- Threat contest and interruption policy.
- Timeout and fallback outcome.

A global objective completion flag is not sufficient proof of per-player escape. MatchService receives a verified escape result snapshot and applies the map's versioned OutcomePolicy.

## 6. Map-specific design anchors

### Forgotten Valley
- Primary threat: Disaster Controller.
- Theme: abandoned mountain town; catastrophic storm/flooding.
- Survivor objective families: resources, infrastructure repair, flood mitigation, shelter/defense, emergency evacuation.
- Map outcome: evacuation policy must be explicit and versioned.
- Threat influence changes environmental pressure and route availability within fairness constraints.

### Hollow Forest
- Primary threat: Warden creature.
- Theme: dense forest and abandoned research facility.
- Survivor objective families: exploration/clues, supplies, protection, research/escape mechanism, forest escape.
- Map outcome: escape policy must be explicit and versioned.
- Warden influence uses hunting, tracking, attacks, and environmental traps under readable counterplay constraints.

These are design anchors from the project GDD, not final objective names, layouts, quantities, or balance values.

## 7. Shared event policy

- Day/night is server-owned and phase-aware.
- Blackout is available on both maps and can affect power, visibility, emergency lighting, and electronic interactions.
- Blackout cannot remove the only valid survivor completion route.
- Event start/end, affected registry IDs, alternate interaction paths, and threat interactions are recorded in match state.
- Event policy revisions are captured in the match result.

## 8. Outcome policy

Each map declares predicates for:
- Survivor victory.
- Threat victory.
- Timeout.
- Draw.
- Invalid match.
- Cancellation/recovery.

Outcome commitment includes MatchId, MapId, OutcomePolicyRevision, manifest fingerprint, terminal evidence, and one immutable outcome. Stale events cannot replace a committed outcome.

## 9. Reward evidence

RewardService may consume:
- Match outcome and policy revision.
- Verified per-player escaped/active/disconnected status.
- Objective contribution events.
- Resource/repair/rescue contribution events.
- Threat actions accepted by server policy.
- Match duration/participation evidence.

It may not consume client-reported completion or infer rewards from raw UI interactions. Numeric reward values remain in owner-approved RewardPolicy.

## 10. Required owner approvals

- Production roster bounds.
- Per-map survivor victory aggregate rule.
- Escape capacity and whether all survivors must escape.
- Exact objective chains and fallback paths.
- Threat victory conditions and capture/elimination semantics.
- Day/night and Blackout policy.
- AI threat fallback for V1.
- Required objective contribution semantics and reward categories.

No values are approved by this contract.

## 11. Integration evidence

A map is not considered playable until its manifest, assets, interaction registry, objective graph, escape policy, threat counterplay, phase/event rules, and outcome policy are integrated and operationally verified. This contract itself does not claim such integration.

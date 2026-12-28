# Match Outcome Policy — Implementation Log

**Project:** 001 — Ruined Season  
**Date:** 27 December 2026  
**Status:** Draft source implementation in a dependent GitHub PR; not merged, not runtime-integrated, and not Studio-verified.

## Source implementation

Repository: [enginejank-arch/Afterlife](https://github.com/enginejank-arch/Afterlife)  
Implementation PR: [#38 — versioned disconnect and survivor victory policy foundations](https://github.com/enginejank-arch/Afterlife/pull/46)  
Branch: `codex/rs-policy-results-stack-on-threat-orchestrator`  
Stack: [PR #36 — canonical Survivor participant state service](https://github.com/enginejank-arch/Afterlife/pull/36) → [PR #37 — server-authoritative combat effects and revive lifecycle](https://github.com/enginejank-arch/Afterlife/pull/37) → [PR #40 — full five-map ThreatService and ThreatAbilityCatalog](https://github.com/enginejank-arch/Afterlife/pull/40) → [PR #46 — consolidated result, policy, reward and recovery integration](https://github.com/enginejank-arch/Afterlife/pull/46)

The draft is stacked after PR #37 so its test-project changes preserve the combat test registration. It adds:

- `DisconnectPolicy.lua`: pure decisions for disconnect, verified rejoin, grace expiry, pre-start disconnect and infrastructure failure.
- `SurvivorVictoryPolicy.lua`: evaluates canonical individual participant states; it does not treat team extraction readiness as an individual escape.
- `SurvivorStateService.lua`: explicit `DisconnectedPending` and `DisconnectedTerminal` transitions; preserves pre-disconnect state, disconnect identity and grace deadline; supports reconnect validation for either role when admission/profile lease verification is provided.
- Deterministic policy tests registered in `test.project.json`.
- A source-level policy ownership and integration note under `Design/MatchOutcomePolicies.md`.

## Policy and owner-decision boundary

The implementation preserves the approved separation of responsibilities:

- MatchService remains the sole owner of match phase and final result commitment.
- SurvivorStateService owns canonical per-participant state.
- DisconnectPolicy returns decisions; it does not own timers or mutate the match.
- Infrastructure failures enter recovery and are never classified as player forfeits.
- Survivor reconnect and Threat reconnect require verified admission and a fresh profile lease.
- No AI replacement, numeric grace duration, combat balance or reward value is introduced.

The AtLeastOneEscaped rule is represented only as the versioned candidate `RS_SVP_AT_LEAST_ONE_ESCAPED_CANDIDATE_V1`. The approved register requires individual escape state to be distinct, but does not approve the victory threshold. The candidate is not wired into MatchService and must not be treated as active product policy without a separate owner approval.

## Known integration gaps

This PR is a policy/state foundation, not the complete match lifecycle:

1. Current MatchService still uses the ObjectiveService team-escape boolean and mutable ActiveSurvivorCount path.
2. Current MatchPlaceBootstrap does not construct/start MatchRuntimeService or the full gameplay/result/return dependency graph.
3. The required CombatService, ThreatService, inventory/resource/crafting/shelter systems and durable results/reward/return composition remain incomplete.
4. Runtime grace-deadline creation, scheduling and cancellation need a server-owned lifecycle adapter.
5. A verified reconnect transport/admission path must be integrated before reconnect can be enabled.
6. The five map templates, production-ready map bundles, full shop catalog and external Roblox configuration remain independent launch blockers.

## Verification status

- Policy test cases are authored and registered; they have **not** been executed in Roblox Studio.
- No Luau parser/build, live DataStore/TeleportService test, target-place runtime test, asset validation, publish or deployment is claimed.
- PR #46 is a draft and remains unmerged.
- Static source additions are not evidence that any match can currently be played.

## Next implementation dependencies

1. Complete MatchPlace composition from the current exact constructor matrix; start MatchRuntimeService before opening MatchArrivalService.
2. Replace MatchService's legacy outcome path with canonical SurvivorStateService snapshots and the finalized versioned policy interface.
3. Implement CombatService and ThreatService against the server-owned effect catalogs, without inventing unapproved numerical tuning.
4. Complete durable result/reward/return integration and shutdown reconciliation.
5. Validate all five production maps, then run Studio multiplayer and failure-recovery acceptance tests.

Related authorities: [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]], [[Games/Project 001 - Ruined Season/Architecture/README - Project 001 Architecture Index]], and the canonical owner register in [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]].


## Consolidated implementation checkpoint — 27 December 2026

The active source review target is now [Afterlife PR #46](https://github.com/enginejank-arch/Afterlife/pull/46), branch `codex/rs-policy-results-stack-on-threat-orchestrator`. It is based on the fuller Threat orchestration in PR #40, not the superseded thin facade. Dependency chain: PR #36 → #37 → #40 → #46. The earlier duplicate/sibling source PRs #38 and #39, and #41–#45, were closed as superseded with their intended non-duplicate changes consolidated into #46.

### Additional implementation on PR #46

- MatchResultsStoreProvider: explicit DataStore identity/scope/key prefix/schema/claim lease; unavailable unless configured.
- ReturnFailurePolicy: pure versioned failure-class rules; unknown classes remain unclassified/Pending.
- BoundedRetryScheduler with result, per-grant reward and return adapters; explicit policy version, interval and ceiling.
- RewardPolicy: versioned per-role base/outcome/contribution/cap rules, immutable GrantId payloads and injected canonical fingerprints. It does not invent reward values or AFK eligibility.
- MatchResultsService preserves Pending/Unavailable reward-policy status without persisting an incomplete final aggregate.
- RewardService: durable per-GrantId dispatcher using repository claim, idempotent PlayerDataService profile transaction and claim completion; transient failures release only the matching claim and schedule a bounded retry.
- MatchResultsRepository: claim-identity/revision-guarded ReleaseGrantClaim.
- MatchRuntimeService forwards ProfileLoaded to RewardService when the service is injected.
- The MatchPlaceReadinessGate's current module-presence check is 43/43 on the consolidated branch. This is structural presence only.

### Still blocked

- MatchPlaceBootstrap still does not construct/start MatchRuntimeService or the full match/results/reward/return dependency graph.
- MatchService still uses its legacy team escape flag and mutable ActiveSurvivorCount outcome/disconnect path. The pure disconnect policy and canonical per-participant state work is not yet integrated into the match owner. The candidate AtLeastOneEscaped threshold is not approved or activated.
- RewardService is implemented but not yet constructed/injected by MatchPlaceBootstrap.
- Production store identity, reward definition and canonical fingerprint, reward eligibility/contribution producers, return failure classes and retry policies are not configured.
- All five maps remain DesignOnly / RuntimeReady=false pending complete playable production templates, assets, version bundles and Studio verification.
- Full launch shop catalog and end-to-end purchase/ownership/equip/receipt recovery remain incomplete.
- No Roblox Studio run, automated test execution, live DataStore/Profile/Teleport test, publishing, deployment or multiplayer acceptance is claimed.

The release verdict remains **not launch ready** despite 43/43 module presence.


### Durable reward ambiguity hardening — latest source update

The consolidated PR #46 RewardService now distinguishes known retryable profile failures from unclassified outcomes:

- Only explicitly recognized transient profile failures release the matching durable claim to Pending.
- An unclassified/ambiguous profile transaction outcome retains its claim until the configured lease expires.
- The retry interval must cover the claim lease; after expiry the same immutable GrantId and PayloadFingerprint are replayed through PlayerDataService's idempotent grant path.
- A regression test advances a deterministic fake clock past the lease and proves the same reward becomes Applied after replay. The RewardService suite now contains ten authored cases; none has been run in Studio.

This avoids falsely declaring an ambiguous profile operation unapplied and releasing it while the write may already have committed.

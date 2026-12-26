# AFTERLIFE — Map Template Capacity and Settlement Diagnostics Static Review

Date: 2026-12-26  
Review mode: GitHub-only static source/design review  
Game source baseline: `main` at `5f756b938e37bebaab95fc9e590323c38f7ff552`  
Implementation status: Static-reviewed; design follow-up only.

## Scope

Reviewed the current source for:

- `MapLoader.lua` — map template structure and server-only metadata extraction.
- `MatchService.lua` — match initialization, outcome resolution, disconnect handling, and cleanup.
- `RewardService.lua` — policy calculation and per-player grant orchestration.
- `PlayerDataService.lua` — durable reward transaction identity and profile mutation.
- `ObjectiveService.lua` — graph initialization, objective transitions, and outcome snapshot.

This pass deepens existing reward findings and records one distinct map-content validation gap. No runtime behavior was inferred or reproduced.

## MAP-002 — MapLoader accepts map templates without proving roster-capable spawn/content capacity

**Status:** Static-reviewed; authored-content contract required.

### Evidence

`MapLoader:LoadMap` validates that the map has a `SurvivorSpawns` Folder containing at least one direct-child BasePart, one direct-child `ThreatSpawn` BasePart, and folders named `ObjectiveDefinitions`, `ResourceSpawns`, and `ShelterZones`.

The current multiplayer design permits 8–12 players, including one threat and up to eleven survivors. The loader's minimum of one survivor spawn marker does not establish that an 11-survivor roster has enough distinct valid spawn locations. The loader also checks only the existence/type of the resource and shelter folders; it does not validate that they contain usable marker definitions. Its spawn count helper inspects direct children only, so nested marker layouts are not counted by the current rule.

This is a static mismatch between the map loader's acceptance criteria and the roster/content contract. It does not prove any currently authored map is invalid; the map assets are not present in the reviewed source tree.

### Design requirements

1. Define a versioned per-map content manifest as the source of truth for marker names, marker types, cardinalities, and supported gameplay features.
2. Require enough distinct survivor spawn points for the approved maximum survivor count (currently 11) or document and approve a safe deterministic spawn-allocation strategy that prevents overlap.
3. Define whether spawn markers must be direct children or may be nested; make validation and content-authoring rules agree.
4. Validate marker identity uniqueness, expected classes, transform validity, map bounds, and safe separation/overlap constraints through an editor/content-authoring process.
5. Validate resource and shelter marker contents against explicit schemas and minimum counts for each map. Folder existence alone must not imply playable resource/shelter content.
6. Record map content version and validator result in release metadata so a match cannot silently load an incompatible map definition.
7. Keep all validation server-authoritative at match admission; client-visible map presentation must not become a source of trusted spawn or objective data.

## REWARD-003 — Additional replay and transaction evidence

The previous review identified that RewardService recalculates each player's grant on every call while PlayerDataService treats a repeated transaction ID as duplicate success based on `Type == "Reward"` only. This pass confirms the exact boundary:

- RewardService calculates each grant inside the participant loop on every invocation.
- The transaction ID is only `MatchId:UserId`.
- PlayerDataService persists only `Type` and `AppliedAt` for reward transactions.
- An existing Reward transaction does not compare Currency, Experience, Stats, CosmeticId, outcome, role, or policy revision.
- The RewardService continues iterating after an individual grant failure, but retains only one mutable `_lastFailure` reason and returns a generic `RewardPending`; it does not return a per-user settlement result.

The first four points reinforce REWARD-003 / DATA-003. The last point deepens REWARD-002: a caller cannot identify which users were applied, pending, or conflicting from the RewardService result. It should not be represented as a separate independent root-cause finding.

### Design refinement

Persist an immutable per-match manifest and per-user grant fingerprint before the first mutation. Track a durable participant status and expose a secret-free reconciliation summary containing MatchId, policy version, manifest fingerprint, and per-user state. A retry must replay the exact grant and must hard-fail on a transaction-ID/fingerprint mismatch. Do not use current policy to recalculate pending participants.

## MATCH-004 — Survivor disconnect is currently an immediate irreversible roster decrement

**Status:** Source behavior statically observed; owner policy unresolved.

### Evidence

In `MatchService:HandlePlayerRemoving`, a Threat disconnect invokes the injected disconnect policy. A Survivor disconnect instead marks the UserId in `DisconnectedUserIds`, decrements `ActiveSurvivorCount` immediately, and evaluates the outcome. No survivor-specific grace/rejoin policy is consulted in this path.

This may be an intentional elimination rule, but the vault's disconnect/rejoin policy remains unresolved. The source behavior therefore must not be mistaken for approved design.

### Design requirements

1. Explicitly decide whether Survivor disconnect means immediate elimination, a bounded rejoin grace, or a role-specific policy.
2. If grace is approved, represent Disconnected, RejoinEligible, Rejoined, and Eliminated as explicit states with a durable or otherwise authoritative deadline and exact Player-instance/session ownership.
3. Prevent duplicate disconnect decrements and stale reconnects from restoring a player after match outcome commitment.
4. Define whether objectives pause, continue, or adjust quorum during grace.
5. Define what happens when the grace deadline expires while reward settlement or outcome resolution is pending.
6. Keep Threat and Survivor disconnect rules symmetrical only where the game design explicitly requires it.

## Existing findings reconfirmed, not duplicated

- REWARD-001 / DATA-003: transaction identity is not bound to immutable grant payload.
- REWARD-002: partial settlement lacks durable per-player recovery status.
- REWARD-003: retries can span policy revisions without a frozen manifest.
- OBJ-005: objective graph capacity budgets remain required.
- OBJ-002 / OBJ-003 / OBJ-004: roster feasibility, failed dependency propagation, and final escape cardinality remain open.
- MATCH-001: disconnect handling can suppress policy retry after failure.
- MATCH-002: cleanup can hide durable finalization failure.
- CONTENT-001: map assets and authored definitions are not established by the source repository.

## Status and constraints

- Game source files were not changed.
- No tests, Studio sessions, runtime simulations, playtesting, publishing, or deployment were performed.
- This document records source-level observations and design requirements only.
- V1 remains incomplete, operationally unverified, and not monetized.

# AFTERLIFE — Objective Graph Capacity and Reward Policy Replay Static Review

Date: 2026-12-26  
Review mode: GitHub-only static source review  
Implementation status: Design findings only; no game source changed.

## Scope

Reviewed the current `main` branch at `5f756b938e37bebaab95fc9e590323c38f7ff552`:

- `src/server/Services/ObjectiveService.lua` (blob `6cf58331294e03b98fd484dea1b0fa542c2a438e`)
- `src/server/Services/RewardService.lua` (blob `e0ff47e3291d6496f44963cdd706b6e1a11c5de7`)
- `src/server/Services/PlayerDataService.lua` (blob `39db028aaa85765a59c258b491f8d1ef3152cce1`)
- `src/server/Services/MapLoader.lua` (blob `2fa886737fa2f2d3658de8d5389171ae3b9bcc10`)
- `src/server/Services/MatchRuntimeService.lua` (blob `f5f758f3478aa0b71145fe420d28b94d79080246`)
- `src/server/Services/LobbyService.lua` (blob `7a26d1dbfe7de81c324168119a7e824b07d2c2d9`)
- `src/server/Services/MapVoteService.lua` (blob `5827da1724bfe8287262e477e420a7c53d8434e2`)

This review deepens existing reward and objective findings and adds one new bounded-content requirement. It does not claim runtime reproduction.

## OBJ-005 — Objective graph has no explicit capacity or traversal-depth budget

**Status:** Static-reviewed; design required.

### Evidence

`ObjectiveService:InitializeObjectives` iterates every child in the authored `ObjectiveDefinitions` folder and constructs an in-memory node for each valid definition. Dependency strings are individually limited to 512 characters and IDs to 64 characters, but the graph has no explicit maximum objective count, total edge count, per-node dependency count, or maximum dependency depth. Cycle validation uses recursive DFS (`visit`), so an unusually deep authored graph can create excessive recursion and initialization work. The service later traverses the objective collection to unlock dependents and produce snapshots.

The current two maps are trusted authored content, so this is primarily a content-integrity and availability boundary, not evidence of a client exploit.

### Design requirements

1. Define approved per-map maximums for objective nodes, total dependency edges, per-node fan-in, and graph depth.
2. Reject the complete map definition before publishing any match objective state when any budget is exceeded.
3. Prefer iterative topological validation or enforce a conservative depth bound before recursive traversal.
4. Validate required objective-type cardinalities (including the already-recorded final-escape uniqueness decision) and ensure every required objective is reachable from an initially available node.
5. Add an editor/content-validation report that names the offending map, objective ID, and violated budget. This is a design requirement; do not add or run a validator under the current no-testing/no-implementation directive.
6. Keep runtime objective state server-owned; authored definitions are configuration, not client authority.

### Related findings

- OBJ-002: RequiredPlayers must be feasible for the admitted roster.
- OBJ-003: failed prerequisites need explicit dependent-objective resolution.
- OBJ-004: final-escape objective cardinality must be decided per map.
- CONTENT-001: committed map assets and definitions remain missing/unverified.

## REWARD-003 — Reward policy recalculation can split one match across policy versions

**Status:** Static-reviewed; high-priority design requirement.

### Evidence

`RewardService:AwardMatchRewards` calculates each player's grant by calling the injected `RewardPolicy:CalculateMatchReward` during each invocation, then submits the result to `PlayerDataService:GrantRewardTransaction` with transaction ID `MatchId:UserId`.

The current `RewardTransactions` record stores only `Type = "Reward"` and `AppliedAt`. A replay with the same transaction ID is treated as an existing reward unless its type differs; the exact grant payload, outcome, role, and policy/catalog revision are not compared. The existing REWARD-001 / DATA-003 finding covers missing immutable grant identity. This review makes the cross-player consequence explicit: if a match partially settles and the policy changes before retry, already-settled players retain the old grant while unsettled players can receive a newly calculated grant. The transaction key alone does not prevent that split.

### Design requirements

1. Freeze one immutable match reward manifest before the first grant: MatchId, terminal outcome, roster/assignment snapshot, policy version, catalog revision, and exact per-user grant payload.
2. Canonicalize and fingerprint each grant payload; persist the fingerprint with the idempotency record and compare it on every replay.
3. A repeated transaction ID with a different fingerprint must return a hard conflict and enter operator reconciliation, never duplicate-success.
4. Retries must consume the stored manifest and must not call a newly changed policy to recalculate a pending player's grant.
5. Track per-player states (Pending, Applied, Conflict, PermanentlyRejected) and preserve the immutable match outcome independently of match cleanup.
6. Define how a policy defect is corrected: explicit compensating ledger entry or operator-approved remediation, never silent mutation of a prior grant.
7. Include policy version and manifest fingerprint in secret-free operational diagnostics.

### Related findings

- REWARD-001: transaction identity is not bound to immutable outcome/policy/grant fingerprint.
- REWARD-002: partial participant settlement lacks durable per-player status and operator queue.
- DATA-003: profile reward replay checks only transaction type.
- MON-003: purchase replay needs immutable grant/catalog identity as well.

## Additional observations — existing findings reconfirmed

- `MapVoteService` retains finalized vote state until explicit `CancelVote` or service destruction; the lobby-close cleanup hook remains absent (LOBBY-002).
- A no-vote finalization marks the vote finalized but returns `NoVotes` and leaves the lobby without a selected map (CONFIG-005); owner-approved fallback remains required.
- `MatchRuntimeService` uses an in-flight startup worker that is not invalidated after `Destroy`; this reconfirms RUNTIME-002 / MATCH-003 rather than creating a duplicate finding.
- `LobbyService` closes empty Open lobbies but retains their records in its in-memory collection; closed-record retention remains owner decision LOBBY-001.
- `MapLoader` expects authored map templates and metadata folders; repository source review does not establish that those platform assets exist or are configured.

## Status and constraints

- Game source files were not edited.
- No tests, Studio sessions, runtime simulations, playtesting, publishing, or deployment were performed.
- This document is a static design review, not proof of runtime behavior.
- V1 remains incomplete, not operationally verified, and not monetized.

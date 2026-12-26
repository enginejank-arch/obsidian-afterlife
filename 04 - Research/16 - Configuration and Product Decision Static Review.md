# AFTERLIFE — Configuration and Product Decision Static Review

Review date: 2026-12-26
Source: `enginejank-arch/Afterlife`, branch `main`.
Vault: `enginejank-arch/obsidian-afterlife`, branch `research/phase-1-foundation`.
Method: GitHub-only static source/design review. No tests, implementation, runtime execution, Studio use, publishing, or deployment.

## Executive finding

The source configuration contains several values explicitly labeled PROVISIONAL, but some are enforced by validation and therefore act as real runtime policy if the relevant bootstrap is configured to use them. A comment saying "provisional" does not prevent a value from becoming behavior. Product decisions and configuration status need to be reconciled before dependent runtime integration.

## CONFIG-001 — Readiness policy is provisional in config but mandatory in lobby start

Source:
- `src/server/Services/MultiplayerConfig.lua`
- `src/server/Services/LobbyPolicy.lua`
- `src/server/Services/LobbyService.lua`

Observed source:
- MultiplayerConfig sets `ReadinessPolicy = "AllReady"` and `ReadinessPolicyStatus = "Provisional"`.
- Config.Validate accepts only `ReadinessPolicy == "AllReady"`.
- LobbyPolicy.CanStart rejects every other readiness policy with `ReadinessPolicyRequired`.
- With AllReady, every member must have Ready=true before the lobby can start.
- LobbyService passes its injected readiness policy to LobbyPolicy.CanStart.

Impact:
- All-ready is not merely a future idea; it is the only currently accepted start policy in the source configuration.
- The design/product register does not record an owner-approved readiness rule.
- This can surprise players if a single unready member blocks the entire group.

Decision required:
- Approve AllReady, choose host-only readiness, majority/threshold, or remove individual readiness as a start gate.
- Define whether the host can start after a countdown when some players remain unready.
- Define how disconnects during the countdown affect the ready quorum.
- Update configuration status to Approved only after an explicit owner decision.

Do not change the source or infer approval.

## CONFIG-002 — Match phase durations are active provisional defaults while product timing remains open

Source: `src/server/Services/MultiplayerConfig.lua`.

Current source values:
- Preparation: 75 seconds.
- Active: 720 seconds.
- Escalation: 180 seconds.
- Final objective: 180 seconds.
- Results: 15 seconds.
- Returning: 10 seconds.

These total 1,180 seconds (19 minutes 40 seconds) if phases are sequential and non-overlapping. The source comments mark them provisional. The product decision register leaves match duration and phase timings open. The actual MatchService phase transition behavior must be reconciled with these values before treating them as the V1 schedule.

Decision required:
- Approve or replace each phase duration per map.
- Decide whether the maps share the same schedule.
- Define timer behavior during pause, server interruption, disconnect, or objective completion.
- Specify which phases are mandatory and which can end early.

## CONFIG-003 — Private invite TTL and rate limits are provisional but active configuration

Source: `MultiplayerConfig.lua`, `LobbyService.lua`, `WaitingRoomServer.lua`.

Observed:
- Invite TTL defaults to 120 seconds.
- Per-action token-bucket limits are defined for lobby creation, joining, readiness, invitations, map voting, snapshots, start, and cancellation.
- The source labels these settings provisional and says tuning should use production telemetry.
- There is no production telemetry baseline because V1 is not operational.

Decision/design requirements:
- Keep limits centralized and document their abuse-prevention purpose.
- Define expected UX for rate-limited actions, retry timing, and invite expiry.
- Avoid tuning values from invented usage assumptions.
- Revisit only after approved operational evidence exists; no tests or simulated traffic are authorized now.

## CONFIG-004 — Reward and transfer retry budgets are active defaults, but terminal recovery policy is incomplete

Source: `MultiplayerConfig.lua`, `MatchService.lua`, `MatchCoordinator.lua`, `MatchBackend.lua`.

Observed source defaults:
- Reward retry: 12 attempts at 5-second intervals.
- Start reconciliation: 12 attempts at 5-second intervals.
- Transfer reconciliation: 24 attempts at 5-second intervals.
- Per-player transfer retries: 3.
- Full launch attempts: 2.
- Retry lease: 90 seconds.

These are active technical controls, but terminal behavior is not fully specified. The existing review documents ambiguous launch claims, reward exhaustion, and missing operator recovery queue. Retry count is not a substitute for a final disposition or durable operator workflow.

Decision/design requirements:
- Keep transient retries separate from terminal RecoveryRequired.
- Define escalation ownership and maximum unresolved age.
- Keep idempotency evidence until every possible retry is closed.
- No retry-limit change should be made without a design revision.

## CONFIG-005 — No-vote result blocks match start with no documented fallback

Source:
- `MapVoteService.lua`: FinalizeVote marks a no-vote state finalized and returns NoVotes without selecting a map.
- `LobbyService.lua`: StartLobby rejects when MapId is nil.

Result:
- A lobby with no valid votes cannot start until another map selection is committed.
- Current source does not provide a host-selection fallback or default map.

Decision required:
- Require a new vote, permit host selection, or approve a deterministic default.
- Define what happens if every player abstains or disconnects before the vote closes.
- Keep tie handling separate: current tie behavior is random selection among tied maps.

## CONFIG-006 — Place IDs intentionally prevent normal configured startup until platform setup

Source: `MultiplayerConfig.lua`.

LobbyPlaceId and MatchPlaceId are zero sentinels. Config.Validate rejects non-positive IDs and equal place IDs. This is an intentional configuration gate, not a code defect. The real published place IDs and universe configuration remain platform setup blockers and must not be invented in source.

## Owner decision queue update

Add these unresolved choices to the central decision register:
1. Readiness policy (AllReady vs approved alternative).
2. Per-map match phase durations and timer interruption semantics.
3. Invite expiry UX and rate-limit behavior.
4. Retry exhaustion ownership, escalation, and retention.
5. No-vote map selection fallback.
6. Closed-lobby retention and map-vote cleanup.
7. Last-member departure and shutdown notification semantics.

## No-testing / no-implementation boundary

This review documents current source behavior and owner decisions only. No source code was changed. No tests, simulations, Studio sessions, deployment, or publishing occurred.

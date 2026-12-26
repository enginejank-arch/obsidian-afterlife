# AFTERLIFE — Immutable Result, Reward Fingerprint and Roster Recovery Handoff

**Date:** 2026-12-26  
**Lifecycle:** Historical handoff; use [[Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]] for the canonical V1 result/reward/return authority.  
**Mode:** Static source review and contract design only.

## Updated vault contracts

- `API Contracts/RewardService - API Contract.md`: versioned GrantId and payload-fingerprint requirements; the authoritative delivery ledger is now proposed inside MatchResultsRepository.
- `API Contracts/PlayerDataService - API Contract.md`: ApplyDurableRewardGrant under exact Player + lease + ordered queue.
- `API Contracts/MatchPlaceBootstrap.md`: pre-start roster-loss state and safe fallback.
- `API Contracts/MatchResults and ReturnToHub - API Contract.md`: locked-roster result completeness and durable reward ordering.

Source companion: [Research/59 — Immutable Results, Reward Fingerprints and Pre-Start Roster Recovery](https://github.com/enginejank-arch/Afterlife/blob/main/Research/59%20-%20AFTERLIFE%20Immutable%20Results%20Reward%20Fingerprints%20and%20Pre-Start%20Roster%20Recovery.md).

## Confirmed static source gaps

- RewardService currently accepts mutable match snapshots and calls session-bound PlayerDataService grants.
- Reward transaction tombstones store Type/AppliedAt only; no canonical payload fingerprint is compared.
- Grant transaction identity is MatchId + UserId, not versioned by RewardDefinitionVersion.
- MatchRuntimeService can wait indefinitely if a locked roster member leaves after RosterCompleted but before all profiles load; its PlayerRemoving handling begins only after match start.
- MatchPlaceBootstrap still does not compose the full gameplay/result/reward/return graph.

## Required architecture

Terminal outcome → immutable Result + RewardPlan + GrantDeliveryLedger + ReturnLedger in MatchResultsRepository → profile application under current fenced lease → per-player return reconciliation → cleanup.

Pre-start roster loss freezes startup. Conservative proposed default is abort-to-return for the locked roster. A reduced roster requires a new durable roster revision; never silently drop the departed member.

No Lua implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting occurred. V1 remains incomplete and not monetized.


---

## Provisional V1 policy recommendation addendum — 2026-12-26

Source Research/68 now proposes versioned, deterministic policy contracts for RewardPolicy, DisconnectPolicy and SurvivorVictoryPolicy without inventing numeric reward values or grace durations.

Provisional recommendations:
- Reward grants derive only from immutable result and validated contribution snapshots; no raw damage/down farming or AFK rewards.
- Disconnected participants remain eligible when their immutable result meets the same criteria; durable outbox delivery waits for a valid profile lease.
- Survivor and threat disconnects enter explicit grace/recovery states; infrastructure failure is not player elimination.
- Initial SurvivorVictoryPolicy recommendation is AtLeastOneEscaped, with cooperative extraction prerequisites and distinct individual outcomes.
- Threat disconnect after the approved grace period resolves by forfeit; no AI replacement is silently introduced.

All values and policy versions remain owner-approval gates. These are recommendations, not approved production rules.

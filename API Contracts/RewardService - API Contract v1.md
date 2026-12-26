# AFTERLIFE — RewardService API Contract v1

Status: Initial orchestrator committed; PlayerDataService dependency exists; reward policy remains unapproved/unimplemented.

## Ownership

RewardService calculates no hardcoded reward amounts. It delegates calculation to an injected server-only RewardPolicy and persistence to PlayerDataService.

## API

- AwardMatchRewards(matchId, outcome, matchSnapshot)
- Destroy()

## Rules

- Allowed outcomes: SurvivorVictory, ThreatVictory, Draw, InvalidMatch.
- Every participant receives a deterministic transaction ID: MatchId:UserId.
- RewardPolicy calculates currency, experience, stats, and optional cosmetic grant.
- PlayerDataService commits the transaction atomically and idempotently.
- If any participant grant is pending, return RewardPending; retry must not duplicate previously committed grants.
- MatchService does not enter Results until all reward transactions are durably acknowledged.
- No client can invoke RewardService or choose reward values.

## Current implementation

src/server/Services/RewardService.lua

## Remaining production work

- Approve reward amounts and contribution formulas.
- Implement RewardPolicy.
- Define role-specific and outcome-specific rewards.
- Define AFK, disconnect, partial-match, and invalid-match reward rules.
- Add anti-farming, duplicate match, and abuse protections.

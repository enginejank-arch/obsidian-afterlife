# AFTERLIFE — RewardPolicy Design Contract

Status: Proposed design only; no formula or grant amounts approved. No RewardPolicy source module exists.

## Purpose

Calculate one server-owned reward grant per match participant. RewardService owns orchestration and idempotent delivery; RewardPolicy owns the approved economy formula. PlayerDataService owns the durable grant transaction.

## Required API

`CalculateMatchReward(userId, role, outcome, matchSnapshot) -> grant`

Expected grant shape:
- Currency: finite non-negative number.
- Experience: finite non-negative number.
- Stats: optional allowlisted stat increments.
- CosmeticId: optional cosmetic unlock only when explicitly approved.

RewardService transaction key is `MatchId:UserId`; retries must return the same grant for the same immutable match result.

## Required policy dimensions

- Participation eligibility: player must be in the finalized roster and have an authoritative assignment.
- Role: Threat or Survivor.
- Outcome: SurvivorVictory, ThreatVictory, Draw, InvalidMatch.
- Match validity: invalid/cancelled matches must not pay win rewards.
- Participation: minimum meaningful participation rule must not reward AFK farming.
- Role parity: both roles need viable progression; no role should be economically punished solely for having fewer objectives.
- Anti-abuse: repeated objective events, self-farming, disconnect/rejoin, and match collusion cannot multiply grants.
- Cap: maximum reward per match and maximum daily progression must be explicit.
- Idempotency: one reward transaction per player per match.

## Current snapshot limitation

Current MatchService snapshot contains MatchId, MapId, Phase, Outcome, roster IDs, ThreatUserId, active survivor count, and assignments. It does not yet include a trusted per-player contribution ledger or verified objective contribution summary.

Therefore:
- V1 initial reward policy should not invent contribution multipliers.
- Do not reward based on client-submitted values.
- If contribution rewards are desired, first design a server-owned MatchContributionLedger with bounded, typed events and immutable finalization.
- RewardPolicy should consume only a finalized snapshot produced by server-owned systems.

## Recommended formula structure — amounts intentionally blank

`Grant = ParticipationBase + OutcomeBonus + RoleCompletionBonus + ApprovedProgressionMilestones`

Each term needs owner-approved values, eligibility, caps, and exclusions. InvalidMatch should use an explicit cancellation policy, not automatically inherit a normal loss grant.

## Economy safeguards

- Match materials never convert into persistent currency without an explicit conversion rule.
- Reward grant and transaction ledger are one atomic PlayerDataService mutation.
- A transaction replay must not increment currency, XP, stats, or cosmetics twice.
- Reward formulas are versioned so a future balance change cannot alter an already committed match grant.
- RewardPolicy must be deterministic for a given MatchId, UserId, policy version, role, outcome, and immutable snapshot.
- No paid purchase can increase match reward multipliers or affect role/gameplay balance.

## Owner decisions required

1. Participation eligibility threshold.
2. Survivor and Threat base rewards.
3. Win/draw/invalid-match reward treatment.
4. Role parity and objective milestone policy.
5. XP curve and level progression.
6. Per-match and daily caps.
7. Disconnect/rejoin and early-leave reward eligibility.
8. Cosmetic unlock vs currency-only rewards.
9. Policy versioning and retroactive correction behavior.

## Integration gate

Do not instantiate RewardService in MatchPlaceBootstrap until RewardPolicy is authored and approved. RewardService already requires the dependency and intentionally does not invent reward amounts.

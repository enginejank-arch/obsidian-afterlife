# AFTERLIFE — DisconnectPolicy Design Contract

Status: Unresolved owner decision; no production policy module exists.

## Current API

MatchService calls:

`DisconnectPolicy(matchId, userId, phase) -> outcome`

The current call is only used for a Threat disconnect. Survivor disconnects immediately reduce ActiveSurvivorCount and re-evaluate outcome.

## Problem

A Threat disconnect can decide the entire match. Immediate loss, automatic replacement, and indefinite waiting all have materially different fairness, social, and operational effects. The current service requires an injected policy but no policy is approved.

## Candidate policies

### A. Rejoin grace
- Freeze or safely pause match progression for a bounded grace interval.
- Allow the same UserId to rejoin the same reserved match if the server and roster remain valid.
- Keep the role assignment and match identity stable.
- If grace expires, apply the approved fallback.
- Requires reconnect ticket, arrival re-admission, and profile session handoff design.

### B. AI takeover
- AI temporarily assumes the Threat role after disconnect.
- Human can rejoin and resume if the policy allows.
- Requires AI behavior parity, difficulty limits, ability budgets, reward rules, and anti-exploit constraints.
- Older GDD mentions AI fallback; newer architecture does not confirm it for V1.

### C. Match invalidation
- Resolve as InvalidMatch if the Threat cannot return.
- Define whether survivors receive participation compensation and whether Threat role history is committed.
- Simple to explain, but can be abused to deny a likely loss.

### D. Immediate opposing-side victory
- SurvivorVictory when Threat leaves.
- Fast and simple but may reward rage-quitting and undermine competitive integrity.
- Not recommended without explicit owner approval.

## Recommended V1 design direction

Prefer a short, bounded same-UserId rejoin grace period, then an explicit deterministic fallback chosen by the owner. Do not silently substitute an AI or award a win by default.

This is a recommendation, not an approved decision. If reconnect is too large for V1, Match invalidation with transparent reward handling is the simpler fallback candidate.

## Required rules

- Exact same MatchId and UserId required for rejoin.
- Rejoin must not create a second character or duplicate role assignment.
- Profile session lease must be safely transferred/renewed.
- Match phase/timer behavior during grace must be explicit.
- Multiple disconnects and simultaneous disconnects must be deterministic.
- Rejoin deadline uses server time.
- A disconnected Survivor must not remain counted as active indefinitely.
- A Threat disconnect must not leave match stuck in an unresolved state if policy execution fails.
- Reward settlement and role history finalization must occur exactly once.
- A late rejoin after finalization must be rejected.

## Owner decisions required

1. Threat grace duration.
2. Pause vs continue match clock.
3. Same-server rejoin vs reserved-server recovery.
4. AI takeover in V1 or defer.
5. Threat grace expiry outcome.
6. Survivor disconnect/capture treatment.
7. Reward eligibility after disconnect.
8. Whether a match can continue below minimum player count.

## Integration gate

Do not wire MatchRuntimeService until the chosen policy has a concrete module contract and deterministic outcomes for every disconnect phase. Keep the blocker isolated; continue map, economy, and interaction design in parallel.

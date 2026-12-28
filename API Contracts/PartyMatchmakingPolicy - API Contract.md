# Ruined Season — PartyMatchmakingPolicy API Contract

**Module:** PartyMatchmakingPolicy.lua  
**System:** Party-aware public matchmaking  
**Version:** 1.1  
**Status:** Pure policy module authored on the OD-067 branch; service integration pending  
**Authority:** OD-067 / OD-068 / OD-070 and [[Architecture/Ruined Season Party-Aware Matchmaking and Session Continuity]]

## 1. Responsibility

Pure, side-effect-free eligibility checks for placing a complete solo/party roster into an already-active public match through Survivor-only backfill. This policy does not govern initial match roster formation or Threat selection; OD-070 makes party identity irrelevant to role eligibility after an initial roster is locked. The module does not own parties, queue tickets, persistence, cross-server arbitration, role assignment, teleport, match results or player notifications.

## 2. Constants

- Maximum premade party size: 3.
- Supported premade party sizes: 2 or 3.
- A one-player queue ticket remains valid for solo role matching.
- Maximum match population: 12.
- Exactly one Threat Controller per started/active match.

## 3. Data shapes

Party:
- **UserIds**: dense ordered array of unique positive integer UserIds.
- Length 1–3. Length 2–3 represents a premade party; length 1 represents a solo queue unit.

Match candidate:
- **Privacy**: Public or Private.
- **State**: Forming, Open, Preparing or Active.
- **BackfillOpen**: server-authored boolean.
- **PlayerUserIds**: dense array of unique positive integer UserIds; may be empty while forming.
- **ThreatCount**: 0 or 1.
- **ThreatUserId**: required and present in PlayerUserIds when ThreatCount=1; nil when ThreatCount=0.

For Active state, ThreatCount must equal 1. A forming match with ThreatCount=0 reserves one of twelve slots for the future Threat Controller.

## 4. Public methods

### ValidateParty(party)
Returns (valid, reason). Rejects missing/empty/duplicate/invalid UserIds and groups larger than 3.

### GetAvailableSurvivorSlots(match)
Returns (slots, reason). Requires a public, explicitly backfill-open, joinable match. Validates roster uniqueness and Threat consistency. Reserves one of twelve slots when no Threat has been assigned.

### CanAcceptParty(match, party)
Returns (accepted, reason, remainingSlots). Checks whole-party fit, duplicate membership, public visibility, backfill state, match bounds and Threat reservation. A successful result means every party member can be added as Survivors; it does not perform the addition.

### FindFirstCompatibleMatch(matches, party)
Returns (match, reason). Scans the supplied candidate list in its existing authoritative priority order and returns the first candidate accepted by CanAcceptParty. It does not define or mutate queue priority.

## 5. Error reasons

PartyRequired, UserIdsRequired, InvalidUserId, DuplicateUserId, EmptyUserIds, PartyTooLarge, MatchRequired, PublicMatchRequired, BackfillClosed, MatchNotJoinable, InvalidThreatCount, ActiveMatchRequiresThreat, ThreatNotInRoster, UnexpectedThreatUser, MatchRosterExceedsCapacity, InvalidPartyRoster, PlayerAlreadyInMatch, PartyDoesNotFit, MatchesRequired, NoCompatiblePublicMatch.

## 6. Invariants

- The policy never splits a party.
- Premade parties are Survivor-only for this active-match backfill policy only. Initial match formation uses the complete committed roster and independent OD-070 role assignment.
- A missing Threat slot is reserved before advertising party capacity.
- No accepted placement may exceed 12 total players including the reserved Threat slot.
- Active matches must already have exactly one Threat Controller.
- A private match is never returned as a public candidate.
- BackfillOpen is server-authored; clients cannot set it.
- The policy performs no writes and makes no asynchronous calls.

## 7. Required tests

Boundary tests for party sizes 1, 2, 3 and 4; 9/12 + 3 accepted; 10/12 + 3 rejected; 10/12 + 2 accepted; 11/12 + 2 rejected; forming match reserves Threat slot; active match requires exactly one Threat; duplicate IDs; private/closed/backfill-disabled candidates; party already present; ordered first-compatible selection.

## 8. Implementation status

- [x] Pure policy module authored.
- [ ] Luau parser/type check.
- [ ] Unit tests and race-condition tests.
- [ ] Durable queue repository and cross-server atomic claim.
- [ ] PartyService and PartyMatchmakingService.
- [ ] MatchAdmissionService and active-match backfill integration.
- [ ] Match continuation and results/return integration.
- [ ] Roblox Studio and live multi-server verification.

This contract does not claim a complete matchmaking service or production-ready behavior.

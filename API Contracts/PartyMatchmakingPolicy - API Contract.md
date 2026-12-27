# Ruined Season — PartyMatchmakingPolicy API Contract

**Module:** PartyMatchmakingPolicy.lua  
**System:** Public matchmaking eligibility and pure composition policy  
**Version:** 1.1  
**Status:** Pure policy module authored; parser/type validation and automated tests outstanding  
**Authority:** OD-067 and OD-069

## 1. Responsibility

PartyMatchmakingPolicy is a deterministic, side-effect-free policy kernel. It validates solo/party units, checks public match eligibility/capacity, orders candidate tiers and proposes valid new-match compositions.

It does not own queue tickets, persist data, claim placements, create MatchIds, reserve servers, mutate match rosters, teleport players or orchestrate continuation.

## 2. Binding constants

- Maximum party size: 3.
- Party size: 2 or 3 when Kind=Party.
- Maximum match population: 12.
- Exactly one Threat Controller.
- Maximum Survivor population: 11.
- Parties are Survivor-only.
- A solo ticket may request Survivor or ThreatController.

## 3. Queue unit shape

The policy accepts caller-supplied queue units with:
- TicketId: non-empty stable ticket identity.
- Kind: Solo or Party.
- RoleIntent: Survivor or ThreatController.
- UserIds: dense ordered array of positive unique integer UserIds.

Validation:
- Solo units contain exactly one UserId.
- Party units contain 2–3 UserIds and RoleIntent=Survivor.
- Duplicate TicketId or UserId values reject the composition input.
- Sparse arrays, dictionary-shaped arrays and malformed UserIds reject.
- Queue state, ticket revision, party revision, connection state and authorization must be validated by PartyMatchmakingService before calling the policy.

## 4. Public match candidate eligibility

GetAvailableSurvivorSlots(match):
- requires Privacy=Public;
- requires BackfillOpen=true;
- permits Forming/Open/Preparing/Active only;
- requires ThreatCount 0 or 1;
- requires Active matches to have exactly one Threat Controller present in the roster;
- reserves one of 12 slots when a forming match has no Threat assigned;
- returns available Survivor slots after the reservation.

CanAcceptParty(match, party) validates the complete party, rejects duplicate roster membership and requires the whole party to fit.

CanAcceptSolo(match, userId) validates one solo Survivor against the same capacity/eligibility rules.

## 5. Candidate priority

GetCandidatePriorityTier(match):
1. Active Public match with BackfillOpen=true: tier 1.
2. Forming/Open/Preparing Public match with BackfillOpen=true: tier 2.
3. Everything else: not a candidate.

FindFirstCompatibleMatch(matches, group):
- searches tier 1 before tier 2;
- preserves caller/provider order within each tier;
- returns the first compatible match;
- does not add MMR, skill, map, region, latency or paid-priority ranking.

Active matches are Survivor-only because the eligibility check requires exactly one existing Threat Controller.

## 6. New-match composition

BuildNewMatchComposition(queueUnits):
- validates all supplied queue units and dense-array shape;
- chooses the first solo ThreatController ticket in caller order;
- selects complete Survivor solo/party units in caller order;
- includes a Survivor unit only if the entire unit fits within the remaining 11 Survivor places;
- never splits a party;
- leaves additional Threat tickets and unselected/overflow Survivor units for the caller to keep queued;
- rejects duplicate TicketId/UserId identities;
- returns no composition without one Threat ticket and at least one Survivor unit;
- returns a roster proposal containing ThreatTicketId, ThreatUserId, SurvivorTicketIds, SurvivorUserIds, PlayerUserIds, ThreatCount=1 and TotalPlayers.

The helper does not create a MatchId or claim tickets. The queue service must atomically claim every selected ticket and create the durable placement before acting on the returned proposal.

## 7. Error semantics

Expected policy errors include:
- InvalidUserIdsShape / InvalidQueueUnitsShape
- InvalidUserId / DuplicateUserId / DuplicateTicketId
- InvalidQueueUnitKind / InvalidRoleIntent
- PartyMustQueueAsSurvivors / InvalidPartySize
- ThreatTicketRequired / SurvivorTicketRequired
- BackfillClosed / MatchNotJoinable / InvalidThreatCount
- ActiveMatchRequiresThreat / ThreatNotInRoster
- MatchRosterExceedsCapacity / PartyDoesNotFit / PlayerAlreadyInMatch

Callers must not translate a policy rejection into partial party admission or an invalid match launch.

## 8. Required tests

- Solo Survivor + solo Threat produces a two-player composition.
- Lone Survivor or lone Threat produces no composition.
- Party-as-Threat rejects.
- 2- and 3-player Survivor parties remain whole.
- A party that does not fit is not partially selected.
- Maximum composition is one Threat + eleven Survivors.
- Duplicate UserIds and TicketIds reject.
- Sparse/malformed UserIds or queue-unit arrays reject.
- Active safe-backfill candidate precedes forming candidate.
- Provider order is stable within each candidate tier.
- Full/private/closed/backfill-disabled matches reject.
- Forming match reserves the Threat slot.

## 9. Implementation status

- [x] Pure policy module authored.
- [x] Candidate-tier ordering authored.
- [x] Solo eligibility and new-match composition helpers authored.
- [ ] Luau parser/type check.
- [ ] Unit/property tests and race-condition tests.
- [ ] Durable queue repository and cross-server atomic claim.
- [ ] PartyService and PartyMatchmakingService runtime.
- [ ] MatchPlacementService and MatchAdmissionService runtime.
- [ ] Match continuation and results/return integration.
- [ ] Roblox Studio and live multi-server verification.

This contract does not claim a complete matchmaking service or production-ready behavior.

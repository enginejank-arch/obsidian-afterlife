# AFTERLIFE — Design Contradictions and V1 Decisions Required

Status: Research findings. No disputed design choice is silently resolved by code.

## Source documents reviewed in GitHub

- 02 - Game Design/Untitled.md — Game Design Document v1.0.
- 02 - Game Design/Untitled 1.md — Asymmetric Multiplayer Mechanics and Technical Architecture v1.0.
- 03 - Architecture/Untitled.md — Multiplayer Foundation Architecture v1.1.
- Current Project Dashboard and API contracts.

## Material contradictions and gaps

### 1. Player count

- GDD v1.0: initial proposed server size 5–9 players, 4–8 survivors and one threat.
- Asymmetric spec v1.0: 8–12 total, 7–11 survivors, one threat.
- Architecture v1.1: minimum 8, preferred 10, maximum 12.
- Current Config and implementation use 8–12.

Current code follows the newer 8–12 architecture direction. The older GDD's 5–9 range is superseded for implementation, but the product owner should confirm this is final.

### 2. AI threat fallback

GDD v1.0 explicitly says an AI-controlled threat should be available when a human threat controller is unavailable. The newer architecture focuses on a player-controlled threat and does not define AI behavior.

Current RoleService only assigns a human threat. AI fallback is not implemented.

Decision required: Is AI threat fallback part of V1, a later phase, or removed? If V1, define AI capability parity, difficulty, reward eligibility, and behavior when the threat disconnects.

### 3. Match state machine

Architecture v1.1 proposes:
Lobby → Forming → Voting → Locking → AssigningRoles → LoadingMap → Preparing → Active → Resolving → Results → Returning → Lobby.

Current MatchService implements:
Lobby → Preparation → Active → Escalation → FinalObjective → Results → Returning → Closed.

These can be reconciled as different lifecycle layers, but the authoritative shared state vocabulary is not yet finalized. In particular, LobbyPlace map voting/locking and MatchPlace loading/role assignment need explicit ownership boundaries.

### 4. Map voting and private-group continuity

Architecture v1.1 requires:
- Public map voting before roster lock.
- Private initial map voting.
- Private next-map voting after results and return to the hub.
- Persistent private-group identity across matches.

Current MapVoteService implements one server-authoritative lobby vote and commits MapId before start. It does not yet implement private-group persistence, between-match voting, or a coordinated return-to-hub loop.

Decision required: define whether private lobbies remain in LobbyPlace while members vote again, and whether group identity persists if the original host leaves.

### 5. Map-specific win conditions

GDD v1.0:
- Forgotten Valley: survivors win by completing evacuation; threat wins if evacuation is prevented until the match ends.
- Hollow Forest: survivors escape; threat wins if all survivors are eliminated or captured before escape.

Current MatchService uses shared SurvivorVictory/ThreatVictory/Draw/InvalidMatch outcomes and a shared final-objective timeout. Map-specific outcome rules are not yet implemented.

Decision required: define the exact Forgotten Valley evacuation state, Hollow Forest capture/elimination state, rescue rules, and how disconnects affect each map.

### 6. Day/night and Blackout

GDD v1.0 marks day/night as required and Blackout as proposed. The asymmetric spec describes Blackout on both maps. Neither system is implemented.

Decision required: confirm Blackout is a V1 event or deferred. Define cycle duration, event warning, recovery, map-specific effects, and interaction with the threat player's abilities.

### 7. Housing

GDD v1.0 requires both:
- Temporary match shelters.
- Persistent personal homes that can be decorated and upgraded between matches.

Current code only establishes a MapLoader shelter-zone asset folder and profile cosmetic storage. It does not implement shelter construction or persistent personal homes.

Personal homes must be added to V1 scope or explicitly deferred by the owner. If included, define whether homes are private instances, shared plots, or hub spaces.

### 8. Resource, inventory, crafting, and shelter systems

GDD v1.0 and the asymmetric spec require resource gathering, inventory, item stacking, dropping, storage, crafting, equipment slots, temporary shelters, defenses, and map-specific protection.

These gameplay services are not implemented. ObjectiveService only provides a server-owned objective graph/progress core; it is not an inventory or interaction system.

### 9. Reward policy and monetization

GDD v1.0 requires rewards for both roles and lists monetization integration as a later development phase. Current RewardService is only an idempotent orchestrator; RewardPolicy is missing. MonetizationService is wired, but the catalog is empty pending real Creator Hub IDs.

Decision required: approve reward formulas, cosmetic catalog, prices, developer products, gamepasses, and any optional housing purchases. Do not invent product IDs or reward values.

### 10. Role fairness and disconnect policy

Current RoleService implements server-authoritative fair rotation with persistent per-user history and per-match idempotency. Threat disconnect policy remains injected and unresolved. GDD says players should not be automatically replaced in a disruptive way, but does not define a precise grace/rejoin outcome.

Decision required: choose grace/rejoin, AI replacement, match invalidation, or another explicit policy.

## Current implementation alignment

- 8–12 player structure follows Architecture v1.1.
- Both maps share the same backend foundation.
- RoleService assigns one Threat and remaining Survivors; map-specific threat identity is stored separately.
- MapVoteService commits a finalized MapId before lobby start.
- MatchService phase machine is an initial implementation, not a final approved phase vocabulary.
- ObjectiveService supports server-owned definitions and progress, but not world interaction validation.
- MapLoader defines a provisional asset schema; no actual map assets exist.
- PlayerDataService and MonetizationService are present, but the monetization catalog is empty.
- MatchRuntimeService is present but not wired because map assets, RewardPolicy, and disconnect policy are unresolved.

## Owner decisions that block full V1

1. Confirm 8–12 players and preferred 10.
2. Confirm AI threat fallback in V1.
3. Approve the canonical match state machine.
4. Approve public/private map voting and between-match group behavior.
5. Finalize map-specific win/escape/capture conditions.
6. Confirm day/night and Blackout scope.
7. Confirm personal homes in V1.
8. Approve threat disconnect/rejoin policy.
9. Approve reward formulas and progression.
10. Approve cosmetic monetization catalog and actual published IDs.

These are product decisions, not testing tasks. No tests are run or created while implementation proceeds.

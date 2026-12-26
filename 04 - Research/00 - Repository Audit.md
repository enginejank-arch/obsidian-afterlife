# AFTERLIFE — Repository Audit and Source-of-Truth Map

Audit date: 2026-12-26  
Evidence source: GitHub only  
Status: Initial audit completed; implementation not started.

## Repositories
- Game source: https://github.com/enginejank-arch/Afterlife — private and empty at audit time.
- Obsidian vault: https://github.com/enginejank-arch/obsidian-afterlife — private, with existing design and API-contract documents.

The vault is the current product and architecture source of truth. The game repository is the intended source-code home. API contracts are proposed specifications, not proof that modules exist.

## Existing vault inventory
- Project dashboard and overview.
- Game Design Document v1.0.
- Asymmetric Multiplayer Mechanics and Technical Architecture v1.0.
- Architecture notes.
- Contracts for Bootstrap, InventoryService, LobbyPolicy, LobbyService, MatchBackend, MatchCoordinator, MatchService, MultiplayerConfig, ObjectiveService, RoleService, and WaitingRoomServer.

## Approved game premise
AFTERLIFE is a Roblox asymmetric multiplayer survival-horror game with two initial maps:

1. The Forgotten Valley: an abandoned mountain town facing catastrophic storm and flooding. One player is the Disaster Controller. Survivors gather resources, repair infrastructure, build defenses and shelter, then evacuate.
2. The Hollow Forest: a dangerous forest around an abandoned research facility. One player controls the Warden monster. Survivors gather supplies, protect themselves, complete escape objectives, and avoid the creature.

Shared systems include lobby/match management, role selection, resource gathering, inventory, crafting, shelter construction, day/night, dangerous events, objectives, win/loss, rewards, persistence, mobile/PC controls, security, and monetization.

## Source-of-truth hierarchy
1. Latest explicit owner direction.
2. Approved dashboard and design documents.
3. Proposed API contracts, as design input only.
4. Research notes linked to primary GitHub sources.
5. New proposals clearly labeled until approved.

## Conflicts found
- Early GDD says 5–9 players; dashboard and later asymmetric specification say 8–12, preferred 10. Current baseline: 8–12, preferred 10.
- Project overview says one or more disaster players; dashboard and later specs say exactly one threat. Current baseline: exactly one.
- Early GDD mentions AI threat fallback; later contracts do not define it. V1 inclusion remains open.
- Blackout has detailed behavior but is marked proposed.
- Hollow Forest defeat/capture rules are not fully specified.
- Legacy contracts contain testing checklists; latest owner direction prohibits testing during development.

## Current delivery state
- Product premise: documented.
- Two-map concept: approved in vault.
- Multiplayer target: 8–12, preferred 10.
- Architecture: proposed contracts exist.
- Roblox source: absent from game repository at audit time.
- Deployment and monetization configuration: not performed.
- Operational status: not established.

## Next work
Expand research, reconcile product specifications, establish a source tree, convert proposed contracts into a consistent V1 implementation plan, and keep source and vault synchronized.
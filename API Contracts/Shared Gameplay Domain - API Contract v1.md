# AFTERLIFE — Shared Gameplay Domain API Contract v1

Status: Proposed architecture only. No implementation is present or authorized by this document.

## Match context
All match-scoped systems receive an immutable context containing MatchId, MapId, ContentVersion, roster generation, phase policy revision, and exact participant identity/session generation.

## Domain boundaries
- PlayerCondition: health, injury, incapacitation, rescue, elimination, disconnect state.
- Inventory: match-scoped item counts, capacity, equipment, and versioned item catalog.
- ResourceNodes: map node identity, stock, depletion, reservation, and refresh.
- Crafting: versioned recipe inputs/outputs, input reservation, completion, cancellation.
- Shelter: zones, construction placement, integrity, repair, protection, and bounded structure budgets.
- Environment: server match clock, phases, day/night, weather/Blackout schedule.
- ThreatController: map-specific Disaster Controller or Warden capabilities.
- Objective adapters: trusted server actions that advance ObjectiveService only after domain transactions commit.

These may be separate modules or cohesive subsystems; the ownership boundaries are required, the file/module count is not.

## Core invariants
1. Gameplay-critical state is server-owned.
2. Match resources, inventory, health, shelters, and objective progress are ephemeral and are not written into persistent profile data by default.
3. Resource spend/grant, crafting, and construction are idempotent logical transactions.
4. A domain action must commit before its objective contribution is recorded.
5. If a domain action commits but objective progress does not, reconciliation must not charge or consume the player twice.
6. Client messages express intent only; the server derives quantity, range, role, phase, cooldown, target validity, and result.
7. All entities, ledgers, structures, and active effects have explicit bounds.
8. Map-specific Threat controllers share a narrow lifecycle interface but retain distinct mechanics and balance.
9. Reward settlement freezes outcome and per-user grants separately from mutable match state.
10. Persistent cosmetics/identity never grant combat, resource, shelter, escape, or role-selection advantage.

## Decisions required
Health/rescue model; inventory capacity; item taxonomy; resource types and refresh; recipe catalog; shelter construction/integrity; environment phases; threat abilities; disconnect policy; progression and persistence; accessibility/input grammar; moderation/exploit response.

## Integration order
Verified roster/profile admission → immutable MatchContext → map manifest/spawns → roles → PlayerCondition/Inventory/ResourceNodes/Crafting/Shelter/Environment → ObjectiveService/adapters → map ThreatController → phase start → frozen outcome/reward manifest → durable settlement → reverse-order cleanup.

See `04 - Research/43 - Shared Survivor Systems and Map-Specific Threat Capability Architecture.md`.

# Asymmetric Gameplay Systems Architecture

Status: Proposed architecture based on approved design.

## Shared match foundation
- MatchService: phases, timers, roster, outcome resolution, disconnect policy.
- RoleService: exactly one threat and remaining survivors; fair rotation.
- PlayerDataService: persistent profile ownership and durable progression.
- InventoryService: server-owned item stacks, capacity, use, and consumption.
- ResourceService: world nodes, gathering validation, respawn policy.
- CraftingService: recipe validation and atomic ingredient/output mutation.
- ConstructionService: placement validation, costs, limits, ownership, durability.
- ObjectiveService: objective state, progress, eligibility, completion.
- HealthService: health, downed/captured states, damage adjudication.
- RewardService: outcome and contribution rewards.
- DayNightService: server-authoritative world clock.
- EventDirector: scheduled/triggered events, including Blackout only if approved.
- TelemetryService: server-authored analytics and operational signals.

## The Forgotten Valley — Disaster Controller
The threat is an abstract controller, not a physical monster. It operates a bounded disaster ability set.

Proposed threat resource model:
- Disaster Pressure: regenerating or phase-based ability budget.
- Ability cooldowns and global intensity limits.
- Server-validated target regions and environmental objects.
- Clear warnings before high-impact hazards.
- Survivor counterplay through repairs, barriers, elevated routes, shelter, generators, and evacuation preparation.

Required boundaries:
- DisasterControllerService owns threat commands and ability state.
- HazardService owns active hazards and world effects.
- FloodService owns water-level/zone state if flooding is core.
- WeatherService owns storm intensity, wind, rain, visibility, and storm phases.
- InfrastructureService owns repairable generators, pumps, bridges, alarms, and evacuation systems.
- ObjectiveService owns evacuation prerequisites and completion.
- ConstructionService owns survivor-built defenses.

Fairness:
- Threat abilities have explicit cost, cooldown, target constraints, and duration.
- Hazards cannot create unavoidable spawn kills.
- Critical routes retain counterplay.
- Threat cannot directly edit survivor inventory, objective completion, or player data.
- Evacuation progress is server-calculated.

## The Hollow Forest — Warden
The threat is a player-controlled physical character with custom rig/controller, animation, and camera.

Proposed systems:
- WardenCharacterService: role character lifecycle and rig ownership.
- WardenMovementService: movement modes, traversal permissions, energy.
- WardenAbilityService: ability catalog, cooldowns, energy cost, validation.
- WardenSenseService: bounded information abilities; no permanent wallhacks.
- WardenAttackService: attack windows, range, target validation, hit adjudication.
- TrapService: placement, capacity, lifetime, trigger rules, disarm/counterplay.
- SurvivorStealthService: noise/light/trace signals and stealth interactions.

Existing ability concepts:
- Hunting: Scent Trace, Echo Sense, Predator Rush, Territorial Awareness.
- Attacks: Claw Strike, Ambush, Pounce, Roar.
- Environment: Trap Placement, False Trail, Power Disruption, Tree Disturbance, Nest Creation, Noise Lure.
- Predator Energy is server-authoritative, capped, regenerated, and consumed server-side.
- Traps have cost, lifetime, counterplay, maximum active count, and protected placement zones.

These are examples in the design document; final V1 ability count and tuning remain open.

## Shared survivor loop
1. Spawn and receive preparation period.
2. Explore and gather map resources.
3. Carry resources in server-owned inventory.
4. Repair infrastructure and craft tools.
5. Construct or reinforce temporary shelter.
6. Manage day/night and event pressure.
7. Complete map-specific escape objectives.
8. Escape or be defeated.
9. Resolve rewards and persist eligible progression.

## Map-specific objective contracts

### Forgotten Valley
- Repair infrastructure required for evacuation.
- Prepare/activate evacuation route or rescue system.
- Survive storm/flooding escalation.
- Complete evacuation before deadline.
- Threat victory: prevent valid evacuation until deadline.

### Hollow Forest
- Explore and collect objective materials.
- Activate/repair required research-facility or forest escape systems.
- Survive Warden pursuit and environmental hazards.
- Complete final escape.
- Threat victory: eliminate/capture all survivors before escape, subject to finalized downed/capture rules.

## Personal homes versus match shelters
- Match shelters are temporary, match-scoped, reset after match resolution, and use match resources.
- Personal homes are persistent and player-owned, using durable profile/home records.
- Match loot does not automatically become permanent home inventory unless a reward conversion rule explicitly allows it.
- Home decoration purchases grant durable entitlements or placement rights, not temporary match power.

## Dependency order
1. Configuration and shared domain types.
2. Player profile/session ownership.
3. Match lifecycle and role selection.
4. Inventory and resource nodes.
5. Crafting and construction.
6. Objective and health/downed state.
7. Map-specific threat controllers.
8. Day/night and event director.
9. Reward settlement and persistent home progression.
10. Client presentation and input adapters.
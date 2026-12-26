AFTERLIFE
Asymmetric Multiplayer Mechanics and Technical Architecture
Document: 01A_ASYMMETRIC_MULTIPLAYER_SPEC.md
Version: 1.0
Status: Design specification — ready for prototyping
Project: AFTERLIFE

───

1. Core Multiplayer Structure
AFTERLIFE will feature two fully playable multiplayer maps with different player-controlled threats.
Each match has:
• 8–12 total players.
• 1 player-controlled threat.
• 7–11 survivor players.
• Team-based survivor objectives.
• A match timer and defined victory conditions.
• Resource gathering, inventory, crafting, protection, and shelter mechanics.
• A role-selection system that fairly rotates threat control among eligible players.
The two maps will share the same underlying multiplayer systems but have different gameplay mechanics.
Map 1 — The Forgotten Valley
Primary threat: A player-controlled disaster.
One player becomes the Disaster Controller. They influence the environment, trigger dangerous conditions, manipulate hazards, and attempt to prevent survivors from completing their objectives.
Survivors must gather resources, protect their shelter, repair essential systems, and eventually escape.
Map 2 — The Hollow Forest
Primary threat: A player-controlled monster.
One player physically becomes the monster. They move through the world, track survivors, hunt them, activate abilities, place environmental traps, and manipulate the environment.
Survivors must gather supplies, construct protection, avoid detection, and complete an escape objective.

───

2. Player Roles and Matchmaking
Survivor role
Survivors cooperate to:
• Explore the map.
• Gather resources.
• Manage inventory.
• Build and reinforce shelters.
• Craft tools and defensive equipment.
• Complete map-specific objectives.
• Protect teammates.
• Survive the day/night cycle.
• Escape before the match ends.
Threat role
The threat player has a separate interface, abilities, progression, and victory conditions.
The threat must:
• Make strategic decisions.
• Monitor survivor activity.
• Use abilities at appropriate moments.
• Control the map's dangers.
• Stop survivors from completing their objectives.
The threat should feel powerful, but not unstoppable.
Player-count configuration

Total players
Threat
Survivors

8
1
7

9
1
8

10
1
9

11
1
10

12
1
11


The first production target should be 10 players per match. The system should support scaling up and down to the other configurations.

───

3. Threat Role Selection — Random Fair Rotation
The threat role will be assigned randomly, with a fairness system that prevents the same player from repeatedly receiving the role.
Proposed selection process
4. The match lobby fills.
5. The server identifies eligible players.
6. Players who have recently controlled the threat receive lower priority.
7. Players who have waited the longest receive higher priority.
8. The server randomly selects from the highest-priority eligible group.
9. The selected player receives the threat role.
10. The result is recorded for future rotation.
The system should remain random while reducing repeated assignments.
Fairness rules
• A player should not repeatedly receive the threat role while other eligible players have been waiting.
• Players who have never controlled the threat should receive priority over players who have controlled it recently.
• Players who leave before the role is finalized should be removed from selection.
• A player who disconnects during a match should not automatically be replaced in a way that disrupts the game.
• The system should remember recent threat assignments across matches in the current server session.
• A longer-term rotation record can be maintained through persistent player data.
Important: Random selection should happen on the server, never through a client-side script.

───

4. Map 2 — The Hollow Forest: Direct Monster Control
This map is built around one player physically becoming a monster.
The monster is a playable character with its own movement, animations, abilities, sound design, and environmental interactions.
The monster player should feel like they are actually hunting the survivors.
4.1 Monster possession
When selected:
• The player enters the monster role.
• Their survivor character is replaced by the monster character.
• Their camera changes to a monster-specific camera.
• Their movement controls change.
• Their abilities become available.
• The monster receives its own health, energy, and cooldown systems.
The monster is not simply a normal Roblox avatar with a different appearance. It should have its own carefully designed character controller.
Monster movement
The monster should support:
• Walking.
• Sprinting.
• Crouching or stalking.
• Turning and tracking.
• Climbing selected surfaces.
• Moving through designated environmental passages.
• Attacking.
• Using special movement abilities.
Movement must be responsive and consistent across different devices.
The monster's movement should be powerful but readable. Survivors need a fair opportunity to recognize danger and respond.
4.2 Monster abilities
The monster has three ability categories.
A. Hunting abilities
These help the monster find and pursue survivors.
Examples:
• Scent Trace: Briefly reveals the direction of recent survivor movement.
• Echo Sense: Detects nearby movement or loud actions.
• Predator Rush: A short burst of speed with a cooldown.
• Territorial Awareness: Highlights activity around selected parts of the map.
These abilities should provide information, not permanent wallhacks.
B. Attack abilities
These allow the monster to threaten survivors.
Examples:
• Claw Strike: A close-range attack.
• Ambush: A short attack from a concealed position.
• Pounce: A limited-range leap.
• Roar: Temporarily disrupts survivor actions or creates panic.
Attacks should have visible tells, appropriate cooldowns, and server-validated hit detection.
C. Environmental influence abilities
This is a major part of the monster's identity.
The monster player can influence the forest while hunting.
Examples:
• Trap Placement: Place a limited number of traps in valid locations.
• False Trail: Create misleading environmental signs.
• Power Disruption: Disable a nearby generator or light source temporarily.
• Tree Disturbance: Cause nearby foliage or environmental objects to move.
• Nest Creation: Establish a temporary monster-controlled territory.
• Noise Lure: Generate a sound that attracts or misdirects survivors.
The monster should be able to choose between hunting directly and preparing the environment for future encounters.
Environmental powers must have costs, cooldowns, and clear limits.
4.3 Monster energy system
Monster abilities consume a resource called Predator Energy.
Predator Energy:
• Regenerates gradually.
• Can be spent on hunting and environmental abilities.
• Has a maximum capacity.
• Cannot be bypassed by repeatedly activating the same ability.
• Must be validated by the server.
This creates decisions: spend energy now to chase a survivor, or save it to prepare a trap.
4.4 Monster traps
The monster can place traps at approved locations.
Examples:
• Root snares that briefly slow survivors.
• Noise traps that alert the monster.
• Temporary darkness zones.
• Decoy sounds.
• Environmental obstacles that make certain routes more dangerous.
Trap rules:
• Each trap has a placement cost.
• Each trap has a maximum lifetime.
• Each trap has a detection or counterplay method.
• The monster has a maximum active trap limit.
• Survivors can disarm or avoid certain traps.
• Traps cannot be placed inside protected spawn areas or directly on top of players.
The monster should not be able to permanently seal every route or make survival impossible.

───

5. Map 1 — The Forgotten Valley: Player-Controlled Disaster
One player becomes the Disaster Controller.
Instead of controlling a physical monster, this player controls the disaster system and its environmental threats.
The disaster player should feel like they are directing a living, dangerous environment.
5.1 Disaster Controller interface
The controller receives a dedicated interface showing:
• Disaster intensity.
• Available environmental abilities.
• Ability cooldowns.
• Threat energy.
• General survivor activity indicators.
• Active disaster zones.
• Match progression.
The interface should not reveal every survivor's exact position.
5.2 Disaster abilities
Possible abilities include:
• Flood Surge: Increase flooding in a selected area.
• Ground Break: Damage selected structures or block a route temporarily.
• Storm Burst: Intensify wind and rain in a region.
• Power Failure: Temporarily disrupt selected electrical systems.
• Debris Fall: Trigger a controlled environmental obstruction.
• Danger Zone: Make a selected area temporarily more hazardous.
The controller selects where and when to apply pressure.
These abilities should not simply destroy everything instantly. Survivors need time to respond, repair, relocate, or protect themselves.
5.3 Disaster energy
The Disaster Controller uses a resource called Catastrophe Energy.
It regenerates over time and is spent on environmental abilities.
A more powerful disaster effect should generally:
• Cost more energy.
• Have a longer cooldown.
• Provide survivors with a warning.
• Be restricted to valid map locations.
This creates a strategic contest between disaster timing and survivor preparation.

───

6. Shared Dangerous Event — The Blackout
Both maps can feature a shared environmental event called THE BLACKOUT.
This event is separate from the primary threat.
When it begins:
• Certain lights shut off.
• Visibility becomes reduced.
• Some electronic systems stop functioning.
• Generators become important.
• Survivors must decide whether to repair power or remain hidden.
On The Hollow Forest, the monster can take advantage of the darkness.
On The Forgotten Valley, the Disaster Controller can use the event to pressure survivors while they are already dealing with the disaster.
The Blackout should be an event with a warning and recovery process, not a permanent condition.

───

7. Survivor Resource and Inventory Systems
Both maps use the same underlying inventory architecture.
Resource categories
• Wood.
• Scrap.
• Metal.
• Cloth.
• Food.
• Medical supplies.
• Electrical components.
• Special map-specific materials.
Inventory requirements
The inventory must support:
• Picking up items.
• Stacking compatible items.
• Dropping items.
• Moving items between inventory slots.
• Using consumables.
• Crafting.
• Equipping tools.
• Storing resources in shelters.
• Server-side item validation.
Each resource should have:
• A unique item identifier.
• A display name.
• An icon.
• A category.
• A stack limit.
• A weight or capacity cost, if used.
• Crafting and usage data.
Inventory changes must be validated by the server. The client should never be trusted to award itself resources.
Starting inventory
Survivors should begin with a small amount of basic equipment.
They should have to explore and gather materials to become better protected.
The monster or Disaster Controller should not be able to directly delete survivor inventory.

───

8. Shelter, Housing, and Protection
AFTERLIFE has two separate housing systems.
Temporary match shelters
These are constructed during the match.
They provide:
• Protection from environmental danger.
• Places to store resources.
• Limited recovery opportunities.
• Defensive upgrades.
• Team coordination points.
Persistent personal housing
Players can eventually own and customize a home between matches.
This is a longer-term progression system and should not give one player an unfair advantage in competitive matches.
Persistent housing can support:
• Decoration.
• Furniture.
• Display collections.
• Cosmetic trophies.
• Companion displays.
• Personal achievements.
Protection on The Forgotten Valley
Survivors can construct:
• Flood barriers.
• Reinforced doors.
• Elevated platforms.
• Emergency generators.
• Temporary bridges.
• Reinforced shelter walls.
Protection on The Hollow Forest
Survivors can construct:
• Reinforced doors.
• Noise alarms.
• Hidden entrances.
• Camouflage.
• Temporary barricades.
• Detection devices.
The monster should have ways to pressure defenses, but not instantly destroy every shelter.

───

9. Match Flow
The following is the proposed shared match structure.
Phase 1 — Lobby
• Players join.
• The server checks the player count.
• The map is selected.
• The threat role is assigned.
• Players are moved into the match.
Phase 2 — Preparation
• Survivors receive a short preparation period.
• Survivors begin gathering basic supplies.
• The threat player receives their role-specific setup.
• The map begins in a relatively safe state.
Phase 3 — Active survival
• Survivors explore.
• Resources become available.
• The threat begins applying pressure.
• Players build and reinforce shelters.
• Objectives become available.
• The day/night cycle advances.
Phase 4 — Escalation
• Threat abilities become more important.
• Environmental danger increases.
• Survivors must complete the final objectives.
• The threat receives opportunities to disrupt progress.
Phase 5 — Final objective
Survivors attempt to complete their escape or rescue objective.
The threat attempts to prevent them.
Phase 6 — Results
The server determines:
• Which team won.
• Which players survived.
• Which objectives were completed.
• Individual contributions.
• Rewards and progression.

───

10. Victory and Defeat Conditions
Survivor victory
Survivors win by completing the map-specific final objective and escaping.
Examples:
• Repair and activate the evacuation system.
• Reach the evacuation area.
• Complete the escape sequence.
• Keep enough survivors alive to meet the objective requirements.
Threat victory
The threat wins by preventing the survivors from completing their objective before the match timer expires.
The threat can also win if all survivors become incapacitated or otherwise unable to complete the objective.
Important fairness rule
The game must not rely on eliminating every survivor as the only way to win.
Survivors should have objectives that reward teamwork, preparation, and smart decisions.

───

11. Balancing Framework
The threat must feel powerful, but survivors must have meaningful counterplay.
Initial balancing targets
These are prototype starting points, not final values.

System
Starting target

Total players
8–12

Threat players
1

Survivors
7–11

Preparation period
60–90 seconds

Match duration
15–22 minutes

Ability cooldowns
Vary by ability

Monster active traps
Limited, initially 3

Survivor inventory
Limited slots and stack sizes

Escape objective
Multi-step


Balancing rules
1. The threat must have meaningful decisions throughout the match.
2. Survivors must be able to recover from mistakes.
3. A single ability must not decide the entire match.
4. Every major threat ability needs a counterplay option.
5. Survivors should be rewarded for cooperating.
6. The threat should be rewarded for smart timing, not simply waiting.
7. Match outcomes should be measured across many matches, not adjusted based on one result.
Playtest metrics
Track:
• Survivor win rate.
• Threat win rate.
• Average survivor survival time.
• Average match duration.
• Escape objective completion rate.
• Monster attack success rate.
• Trap effectiveness.
• Disaster ability effectiveness.
• Resource collection rates.
• Disconnect rates.
• Player return rates.
The initial goal is to approach a balanced win rate, then adjust based on player experience and match quality.

───

12. Technical Architecture — Roblox
The server must own the authoritative game state.
Clients handle input and presentation. The server decides whether an action is valid and what actually happens.
Recommended service structure
ServerScriptService
text
ServerScriptService
└── AFTERLIFE_Server
    ├── Bootstrap.server.lua
    ├── MatchService.lua
    ├── RoleService.lua
    ├── PlayerDataService.lua
    ├── InventoryService.lua
    ├── ResourceService.lua
    ├── ShelterService.lua
    ├── CraftingService.lua
    ├── ObjectiveService.lua
    ├── DayNightService.lua
    ├── ThreatService.lua
    ├── MonsterService.lua
    ├── DisasterService.lua
    ├── TrapService.lua
    ├── CombatService.lua
    ├── RewardService.lua
    └── AntiExploitService.lua

ReplicatedStorage
text
ReplicatedStorage
└── AFTERLIFE_Shared
    ├── Config
    │   ├── GameConfig.lua
    │   ├── MapConfig.lua
    │   ├── MonsterConfig.lua
    │   ├── DisasterConfig.lua
    │   ├── ItemConfig.lua
    │   └── AbilityConfig.lua
    ├── Remotes
    │   ├── MatchRemote
    │   ├── RoleRemote
    │   ├── InventoryRemote
    │   ├── AbilityRemote
    │   ├── ObjectiveRemote
    │   └── UIUpdateRemote
    └── SharedModules
        ├── ItemDefinitions.lua
        ├── AbilityDefinitions.lua
        └── Utility.lua

StarterPlayer
text
StarterPlayer
└── StarterPlayerScripts
    └── AFTERLIFE_Client
        ├── ClientBootstrap.client.lua
        ├── InputController.lua
        ├── CameraController.lua
        ├── InventoryController.lua
        ├── InteractionController.lua
        ├── SurvivorUIController.lua
        ├── ThreatUIController.lua
        ├── MonsterController.lua
        └── AudioController.lua

Workspace
text
Workspace
└── AFTERLIFE_World
    ├── Maps
    │   ├── ForgottenValley
    │   └── HollowForest
    ├── SpawnLocations
    ├── ResourceNodes
    ├── ShelterLocations
    ├── TrapLocations
    ├── ObjectiveLocations
    └── EnvironmentalSystems


───

13. Technical Responsibilities
MatchService
Owns:
• Lobby state.
• Match phases.
• Player enrollment.
• Map loading.
• Match timers.
• Match completion.
• Disconnect handling.
RoleService
Owns:
• Threat eligibility.
• Random fair rotation.
• Role assignment.
• Role history.
• Role-specific permissions.
MonsterService
Owns:
• Monster character spawning.
• Monster health and movement state.
• Monster abilities.
• Attack validation.
• Monster energy.
• Monster-specific interactions.
DisasterService
Owns:
• Disaster intensity.
• Disaster energy.
• Environmental ability validation.
• Hazard activation.
• Environmental recovery.
• Disaster-specific objectives and events.
TrapService
Owns:
• Trap placement validation.
• Trap limits.
• Trap activation.
• Trap expiration.
• Survivor detection and disarming.
InventoryService
Owns:
• Item ownership.
• Item stacking.
• Item transfers.
• Item consumption.
• Item drops.
• Inventory capacity.
ShelterService
Owns:
• Building placement.
• Construction costs.
• Structure health.
• Shelter upgrades.
• Protection calculations.
• Destruction and repair rules.
ObjectiveService
Owns:
• Objective availability.
• Objective progress.
• Team contribution.
• Escape conditions.
• Victory validation.
AntiExploitService
Owns:
• Remote request validation.
• Cooldown enforcement.
• Distance checks.
• Item ownership checks.
• Ability resource checks.
• Rate limits.
• Suspicious action logging.

───

14. Networking and Server Authority
The monster must feel responsive without allowing the client to decide whether attacks hit.
Recommended approach:
• The client sends movement input.
• The server validates movement and gameplay state.
• The server validates attack requests.
• The server determines valid attack hits.
• The server owns monster health and ability cooldowns.
• The server owns trap placement and activation.
• The server owns disaster effects.
• The server owns survivor inventory and resources.
For responsive monster movement, Roblox network ownership and character replication must be tested carefully. Do not give the monster client unrestricted authority over attacks, damage, teleportation, or other gameplay-critical state.
Remote events should carry requests, not unquestioned results.

───

15. Disconnects and Match Reliability
The system must handle:
• Threat player leaving.
• Survivor leaving.
• Player joining during a match.
• Server shutdown.
• Temporary network interruption.
• Match cancellation.
If the threat player leaves:
16. Pause or safely transition the match.
17. Check whether an eligible replacement can be selected.
18. If a replacement is unavailable, end the match cleanly or use a documented fallback.
19. Never leave survivors trapped in a match that can no longer finish.
AI fallback is optional for a later version. The primary design remains player-controlled threats.

───

16. Data and Persistence
Persistent data should include:
• Player progression.
• Cosmetic unlocks.
• Currency.
• Personal housing.
• Achievements.
• Recent threat-role history.
• Statistics.
Match-only data should include:
• Current inventory.
• Current shelter.
• Current match resources.
• Current threat energy.
• Current objectives.
• Current match results.
Match-only state should be reset appropriately after the match.
Use server-side DataStore access with safe retries, versioning, and failure handling. Do not save every tiny action independently; batch appropriate updates and protect against duplicate rewards.

───

17. Development Order
Build and test in this order:
18. Multiplayer lobby and player-count handling.
19. Match state machine.
20. Random fair threat-role rotation.
21. Survivor spawning and movement.
22. Direct monster character spawning and movement.
23. Monster camera and input.
24. Monster energy and first ability.
25. Monster attacks and server-side hit validation.
26. Environmental trap placement.
27. Resource collection and inventory.
28. Shelter construction and protection.
29. Day/night cycle.
30. Disaster Controller and first disaster ability.
31. Objectives and escape conditions.
32. Match results and rewards.
33. Disconnect handling and exploit testing.
34. Performance testing with 8–12 players.
35. Visual polish, sound, animations, and final balancing.
Do not build both complete maps before the core multiplayer loop works. First prove that one threat player and multiple survivors can finish a complete match reliably.

───

18. Definition of a Successful First Multiplayer Prototype
The prototype is not complete until:
• 8 players can enter a match.
• One player is selected as the threat.
• The other 7 players become survivors.
• The monster player can physically control the monster.
• The monster can move, hunt, and use an ability.
• The monster can place at least one environmental trap.
• Survivors can gather resources.
• Survivors have a functioning inventory.
• Survivors can construct basic protection.
• The match has a working objective.
• The server correctly determines victory or defeat.
• Players receive results without duplicate rewards.
• The match can safely handle a player disconnecting.
The same underlying match framework must then support The Forgotten Valley and its Disaster Controller.

───

19. Important Design Principles
AFTERLIFE must not feel like a generic survival game with a monster added to it.
The threat player should feel like a genuine playable role with its own strategy and identity.
The survivors should feel like a team trying to outthink an intelligent opponent.
The two maps must offer distinctly different experiences:
• The Forgotten Valley: Survive a disaster controlled by another player.
• The Hollow Forest: Survive a monster controlled by another player.
Both experiences should be frightening, strategic, replayable, and fair.
The defining feature of AFTERLIFE is that the danger is being controlled by another real player.
AFTERLIFE — GAME DESIGN DOCUMENT
Version 1.0 — Initial Multiplayer Specification
PROJECT: AFTERLIFE
 PLATFORM: ROBLOX
 GENRE: ASYMMETRIC MULTIPLAYER SURVIVAL HORROR
 STATUS: DESIGN SPECIFICATION

───

1. GAME STRUCTURE
AFTERLIFE will initially contain two fully playable multiplayer maps.
Each map will feature a different primary threat.
The experience will support asymmetric multiplayer, where one player can control the threat while the remaining players attempt to survive.
Initial proposed server size: 5–9 players.
• 4–8 survivors.
• 1 threat controller.
An AI-controlled threat should be available when a human threat controller is unavailable.
2. MAP ONE — THE FORGOTTEN VALLEY
THEME: Abandoned mountain town after a catastrophic disaster.
VISUAL STYLE:
• Dark cinematic atmosphere.
• Abandoned residential buildings.
• Mountain scenery.
• Dense surrounding forest.
• Flooded streets.
• Damaged infrastructure.
• Underground shelter.
• Emergency facilities.
PRIMARY THREAT: Player-controlled environmental disaster.
INITIAL DISASTER: Catastrophic storm and flooding.
SURVIVOR OBJECTIVES:
• Gather resources.
• Repair infrastructure.
• Build defenses.
• Find safe shelter.
• Complete evacuation objectives.
• Survive until rescue.
THREAT CONTROLLER:
• Operates an environmental threat interface.
• Uses available disaster abilities.
• Controls hazard intensity within defined limits.
• Attempts to prevent survivor evacuation.
WIN CONDITION: Survivors complete the evacuation requirements and escape.
THREAT WIN CONDITION: The evacuation is prevented until the match ends.
3. MAP TWO — THE HOLLOW FOREST
THEME: Mysterious forest surrounding an abandoned research facility.
VISUAL STYLE:
• Dense forest.
• Atmospheric fog.
• Abandoned research buildings.
• Dark woodland paths.
• Hidden underground facilities.
• Ruined structures.
• Mysterious environmental clues.
PRIMARY THREAT: Player-controlled creature.
INITIAL CREATURE: THE WARDEN.
SURVIVOR OBJECTIVES:
• Explore the environment.
• Collect materials.
• Find useful equipment.
• Complete escape objectives.
• Protect their shelter.
• Avoid or evade the creature.
THREAT CONTROLLER:
• Controls the Warden.
• Tracks survivor activity.
• Uses special abilities.
• Manages an ability energy resource.
• Prevents survivor escape.
WIN CONDITION: Survivors complete objectives and escape.
THREAT WIN CONDITION: All survivors are eliminated or captured according to the match rules before escape.
4. SHARED DANGEROUS EVENT — THE BLACKOUT
The Blackout is an additional dangerous event available on both maps.
During the Blackout:
• Electrical systems fail.
• Visibility decreases.
• Emergency lighting becomes important.
• Some electronic devices stop functioning.
• Generators can be repaired.
• Survivors must use alternative protection.
The Blackout must create additional danger without making the game impossible to complete.
5. DAY AND NIGHT SYSTEM
The game will include a repeating day/night cycle.
MORNING: Exploration and resource gathering.
AFTERNOON: Construction, repairs, crafting, and preparation.
EVENING: Return to shelter and secure defenses.
NIGHT: Increased danger and stronger survival pressure.
DAWN: Survival evaluation and rewards where applicable.
Time progression must be configurable by the server.
6. SURVIVAL AND PROTECTION
Survivors can construct and maintain:
• Reinforced doors.
• Barricades.
• Window protection.
• Emergency lights.
• Alarm systems.
• Traps.
• Generators.
• Medical stations.
• Emergency storage.
Map-specific protection:
FORGOTTEN VALLEY:
• Flood barriers.
• Elevated platforms.
• Reinforced structures.
• Emergency power.
HOLLOW FOREST:
• Noise traps.
• Reinforced doors.
• Hidden entrances.
• Camouflage.
• Detection systems.
Shelters must offer protection without allowing indefinite hiding.
7. RESOURCE COLLECTION
Initial resources:
WOOD: Construction and barricades.
METAL: Reinforcement and repairs.
CLOTH: Bandages and basic supplies.
ELECTRONICS: Generators and alarm systems.
FOOD: Survival supplies.
MEDICAL SUPPLIES: Healing and rescue.
Resources must be validated by the server.
Players must be able to collect, store, consume, and use resources.
8. INVENTORY SYSTEM
The initial inventory must support:
• Item pickup.
• Item stacking.
• Item dropping.
• Storage.
• Crafting.
• Equipment slots.
• Resource consumption.
• Item validation.
• Persistent progression where appropriate.
The server must validate inventory changes.
Client-side inventory interfaces must never independently determine item ownership or currency balances.
9. HOUSING SYSTEM
Two separate housing systems are required.
TEMPORARY MATCH SHELTERS:
Built during a match to protect survivors.
PERSONAL HOMES:
Persistent player-owned shelters that can be decorated and upgraded between matches.
Personal home progression must be saved.
Housing purchases and decorations must be optional.
10. ASYMMETRIC MULTIPLAYER
The initial multiplayer structure uses two opposing roles.
SURVIVORS: Work together to complete objectives and escape.
THREAT CONTROLLER: Controls the disaster or creature and attempts to defeat the survivors.
The system must include:
• Fair role selection.
• Role rotation.
• Threat ability cooldowns.
• Threat energy limits.
• Survivor preparation time.
• Match timers.
• Anti-stalling protections.
• Server-authoritative gameplay.
• AI fallback.
• Individual and team rewards.
Players should have opportunities to experience both roles.
11. REWARD SYSTEM
Survivors receive rewards for:
• Successful survival.
• Objective completion.
• Resource gathering.
• Repairs.
• Rescues.
• Team cooperation.
Threat controllers receive rewards for:
• Successful threat objectives.
• Effective use of abilities.
• Preventing escapes.
• Completing match objectives.
Rewards should encourage participation rather than exploiting other players.
12. CORE TECHNICAL SYSTEMS
Required systems:
13. Multiplayer match management.
14. Lobby system.
15. Map voting.
16. Role assignment.
17. Disaster controller.
18. Creature controller.
19. AI threat fallback.
20. Day/night cycle.
21. Blackout event.
22. Inventory.
23. Resource collection.
24. Crafting.
25. Shelter construction.
26. Housing.
27. Health and damage.
28. Match objectives.
29. Victory and defeat conditions.
30. Reward distribution.
31. Player data saving.
32. Mobile and PC controls.
33. SECURITY AND FAIRNESS
All important game decisions must be server-authoritative.
The server must validate:
• Resource collection.
• Inventory ownership.
• Construction.
• Damage.
• Creature abilities.
• Disaster abilities.
• Match outcomes.
• Rewards.
• Purchases.
The threat controller must not have unlimited powers.
Survivors must have reasonable opportunities to defend themselves.
Exploit prevention and multiplayer testing are mandatory.
34. DEVELOPMENT PRIORITIES
PHASE ONE:
• Both map environments.
• Multiplayer lobby.
• Role assignment.
• One disaster.
• One creature.
• Basic survival.
PHASE TWO:
• Resources.
• Inventory.
• Crafting.
• Shelters.
• Day/night.
• Blackout.
PHASE THREE:
• Personal housing.
• Escape objectives.
• Match outcomes.
• Threat abilities.
• Rewards.
PHASE FOUR:
• Data persistence.
• AI fallback.
• Performance optimization.
• Multiplayer security.
• Monetization integration.
35. DESIGN STATUS
Two-map concept: APPROVED.
Asymmetric multiplayer concept: APPROVED.
Disaster-controlled player role: APPROVED FOR DEVELOPMENT DESIGN.
Creature-controlled player role: APPROVED FOR DEVELOPMENT DESIGN.
Resource collection: REQUIRED.
Shelter construction: REQUIRED.
Personal housing: REQUIRED.
Day/night protection: REQUIRED.
Inventory: REQUIRED.
Blackout event: PROPOSED.
Exact player count, match duration, balancing, resource quantities, map dimensions, and final win conditions: TO BE VALIDATED.
Roblox implementation: NOT STARTED.
Playable prototype: NOT CREATED.

───

END OF DOCUMENT.
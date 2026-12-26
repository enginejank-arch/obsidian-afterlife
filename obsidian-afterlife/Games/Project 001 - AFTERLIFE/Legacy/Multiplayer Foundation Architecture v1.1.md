AFTERLIFE
Multiplayer Foundation Architecture
Filename: 02_MULTIPLAYER_FOUNDATION_ARCHITECTURE.md
Version: 1.1
Status: Approved design direction — prototype implementation pending
1. Core objective
Build a reliable multiplayer framework supporting:
• A centralized horror-themed waiting room.
• Public and private lobbies.
• Public map voting before matches.
• Private group map voting between matches.
• 8–12 total players per match.
• One player-controlled threat.
• Seven to eleven survivors.
• Fair random threat-role rotation.
• Two maps using one shared match framework.
• Match start, completion, results, and return to the hub.
• Safe handling of departures, teleport failures, and server problems.
2. Central hub — The Waiting Room
The Waiting Room is the central gathering location for AFTERLIFE.
Its visual direction is an abandoned psychiatric asylum, an abandoned prison in the woods, or a combination of both.
It is a thematic hub, not necessarily a location connected to either survival map's story.
The hub should contain:
• Public matchmaking entrance.
• Private lobby creation and joining.
• Map-voting display.
• Player gathering areas.
• Character customization.
• Cosmetic displays.
• Threat observation room.
• Match results and achievement displays.
• Social areas.
• Match preparation and briefing areas.
The environment should feel mysterious, dangerous, and cinematic while remaining safe for players to interact and socialize.
3. Public matchmaking
Public match flow:
4. Player enters The Waiting Room.
5. Player joins public matchmaking.
6. The system places the player into an available public lobby.
7. The lobby fills toward 8–12 players.
8. Players vote for the map.
9. The server closes voting and determines the winning map.
10. The server locks the roster.
11. The server assigns one threat player using fair random rotation.
12. The group is sent to a reserved match server.
13. The match begins.
Public map voting takes place before the match.
Map choices:
• The Forgotten Valley.
• The Hollow Forest.
Vote handling must be server-authoritative. Players cannot submit unlimited votes or manipulate the result from the client.
The voting system should include:
• Visible vote totals.
• A voting countdown.
• Tie resolution.
• A clear result announcement.
• A locked selection once the vote ends.
14. Private matchmaking
Private lobbies allow friends and invited players to organize their own matches.
Private lobby features:
• Create private lobby.
• Invite friends.
• Join through an invitation or supported private access mechanism.
• Display current players.
• Display ready status.
• Vote for the initial map.
• Keep the group together after the match.
Private match flow:
15. A player creates a private lobby.
16. Friends join.
17. The group votes for the initial map.
18. The roster is locked.
19. The threat role is assigned fairly.
20. The group enters the match.
21. The match concludes.
22. Results are displayed.
23. The group returns to The Waiting Room.
24. Players vote for the next map if they want to continue.
25. A new match begins if enough players remain and the group agrees.
The private group identity should persist between matches.
If a group does not have enough players for another match, it should remain in the hub rather than start an incomplete match.
26. Player-count rules
Minimum: 8 total players.
 Preferred: 10 total players.
 Maximum: 12 total players.
Threat: 1 player.
 Survivors: 7–11 players.
The system should not start a match below the minimum player count.
27. Map selection
Both maps use the same match framework.
The Forgotten Valley
• Primary threat: Player-controlled Disaster Controller.
• Map-specific environmental hazards.
• Survivor resource gathering.
• Shelter construction and protection.
• Escape objectives.
The Hollow Forest
• Primary threat: Directly player-controlled monster.
• Monster movement and hunting.
• Monster abilities and environmental traps.
• Survivor resource gathering.
• Shelter construction and protection.
• Escape objectives.
Public matches vote before the match.
Private groups vote before their first match and after each completed match to select the next map.
28. Threat role selection
Use server-side fair random rotation.
Selection considers:
• Eligibility.
• Recent threat assignments.
• Time since last threat assignment.
• Whether a player has previously controlled the threat.
Randomly select from the highest-priority eligible group.
The threat role is not automatically assigned to the private lobby owner or public lobby creator.
Role history should be persistent, while the current role decision belongs to the match server.
29. Match architecture
Use a two-place structure initially:
LobbyPlace
Owns:
• Waiting Room.
• Public matchmaking.
• Private lobbies.
• Parties and invitations.
• Map voting.
• Lobby readiness.
• Match coordination.
MatchPlace
Owns:
• Reserved match servers.
• Player arrival validation.
• Map loading.
• Role assignment.
• Match state machine.
• Match timers.
• Objectives and results.
• Return-to-hub coordination.
Both maps are loaded through the same MapLoader.
30. Match state machine
Lobby → Forming → Voting → Locking → AssigningRoles → LoadingMap → Preparing → Active → Resolving → Results → Returning → Lobby.
Recovery is available during loading, active gameplay, and return operations.
Only the server can change official match state.
Start and reward operations must be idempotent.
Public voting occurs before roster locking and match start.
Private next-map voting occurs after the previous match's results and return to the hub.
31. Platform services
• TeleportService: moves the locked roster into reserved match servers and returns players to the hub.
• MemoryStoreService: temporary cross-server matchmaking, party coordination, and reservations.
• DataStoreService: persistent progression, cosmetic ownership, and threat-role history.
• RemoteEvents: client requests and server-to-client notifications.
• Server scripts: authoritative match state, roles, results, and validation.
32. Security rules
• Client requests are never automatically trusted.
• Server validates role assignments.
• Server validates match membership.
• Server validates votes and voting eligibility.
• Server validates objective completion.
• Server validates rewards.
• Teleport metadata is not proof of permission.
• Current match state is owned by the match server.
• Persistent player data is modified through server-controlled operations.
33. Reliability requirements
• Handle lobby departures.
• Handle private party departures.
• Handle departures during teleport.
• Handle survivor departures during matches.
• Handle threat departures.
• Handle invalid map configuration.
• Handle failed map loading.
• Handle server shutdown.
• Prevent duplicate start operations.
• Prevent duplicate voting results.
• Prevent duplicate reward operations.
• Provide a documented recovery or cancellation outcome.
34. Development sequence
35. Create The Waiting Room.
36. Build lobby creation and joining.
37. Build public matchmaking.
38. Build private lobby and invitation flow.
39. Build player rosters and ready status.
40. Build public map voting.
41. Build private initial and between-match voting.
42. Build roster locking.
43. Build reserved match server creation.
44. Build teleport handling.
45. Build match state machine.
46. Build fair random threat selection.
47. Build MapLoader and both map definitions.
48. Build player spawning.
49. Build match timers and victory resolution.
50. Build results and rewards.
51. Build return-to-hub flow.
52. Test disconnects and recovery.
53. Test performance and exploit resistance.
54. Completion criteria
The foundation is complete only when:
• Public and private lobbies work.
• Public map voting works.
• Private groups can vote for the next map after a match.
• Private groups can return to the hub together.
• 8–12 players can enter a match.
• Exactly one threat is assigned.
• All other players become survivors.
• Both maps use the same match framework.
• The match starts and ends correctly.
• The server determines the result.
• Rewards cannot be duplicated.
• Players return safely to The Waiting Room.
• Failure cases are tested.
Monster abilities, disaster abilities, resource gathering, shelter construction, and map-specific gameplay will plug into this foundation after it passes reliability testing.
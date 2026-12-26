AFTERLIFE — Project Dashboard

«Project: AFTERLIFE
Platform: Roblox
Genre: Asymmetric Multiplayer Survival Horror
Project Status: Foundation implementation started — V1 incomplete
Current Phase: Multiplayer Foundation»

---

1. Project Vision

AFTERLIFE is a cinematic, atmospheric multiplayer survival horror game where real players control the dangers survivors must overcome.

Two distinct experiences share one multiplayer foundation:

- The Forgotten Valley: One player controls a catastrophic environmental disaster.
- The Hollow Forest: One player physically controls a dangerous monster.

The game emphasizes teamwork, strategy, resource management, shelter construction, suspense, and replayability.

2. Approved Design Documents

Document| Version| Status
Game Design Document| 1.0| Approved
Multiplayer Foundation Architecture| 1.1| Approved
Asymmetric Multiplayer Specification| 1.0| Approved
Art Direction Bible| 1.0| Approved

3. Core Multiplayer Configuration

- Minimum players: 8
- Preferred players: 10
- Maximum players: 12
- Threat players: 1
- Survivors: 7–11
- Threat selection: Server-authoritative random fair rotation
- Maps: The Forgotten Valley and The Hollow Forest

4. Project Folder Structure

- Project Overview
- Game Design
- Architecture
- Source Code
- API Contracts
- Bug Tracking
- Development Log
- Release History
- Backups

5. Development Priorities

6. Waiting Room and multiplayer lobby.
7. Match state machine.
8. Fair threat-role selection.
9. Survivor spawning and movement.
10. Warden monster spawning and movement.
11. Monster abilities and attacks.
12. Trap placement.
13. Resources and inventory.
14. Shelter construction.
15. Day/night cycle.
16. Disaster Controller.
17. Objectives and escape.
18. Match results and rewards.
19. Disconnect handling and security.

20. Official Visual Identity

Approved aesthetic: Premium cinematic stylized survival horror.

Visual pillars:

- Atmosphere.
- Beautiful environments.
- Memorable characters.
- Polished colors.
- Mystery and danger.

Primary palette: midnight blue, deep charcoal, storm grey, muted teal, weathered green, and ash grey.

Accent palette: ember orange, warm amber, muted red, and pale moonlight.

7. Development Rules

- Preserve working source before replacing it.
- Document every important module API.
- Keep server authority over gameplay-critical state.
- Validate every client request.
- Track bugs and release blockers.
- Do not create or run testing workflows under the current owner directive.
- Human playtesting is deferred until V1 is fully functional, operational, and monetized.
- Clearly label implementation status and unresolved decisions; commits are not proof of runtime readiness.
- Maintain backups before major changes.

8. Current Implementation Status

- [x] Initial project documentation structure created.
- [x] Core game design documented.
- [x] Multiplayer architecture documented.
- [x] Asymmetric threat specification documented.
- [x] Art direction approved.
- [x] Initial Rojo server project mapping created in the game repository.
- [x] MultiplayerConfig, LobbyPolicy, LobbyService, and MapVoteService initial implementations committed.
- [~] MatchBackend and MatchCoordinator committed; durable transfer path exists but partial-arrival retry and operations recovery remain incomplete.
- [~] WaitingRoomServer strict remote adapter and WaitingRoomBootstrap committed; startup intentionally blocked until published MatchPlace PlaceId is configured.
- [~] MatchArrivalService and MatchPlaceBootstrap committed; full match runtime is not yet wired.
- [~] RoleService committed; required atomic cross-server RoleHistoryStore is not implemented.
- [ ] MatchService state machine and MapLoader implemented.
- [ ] Threat gameplay, objectives, inventory, resources, shelters, persistence, rewards, and monetization implemented.
- [ ] First playable multiplayer prototype completed.

9. Current Development Phase

Phase 1 — Multiplayer Foundation

The immediate goal is to establish a reliable multiplayer foundation before building the complete maps or advanced gameplay systems.

Next milestone: implement the atomic RoleHistoryStore, finish partial-transfer recovery, and build MatchService/MapLoader. Then complete both map gameplay loops, player persistence, economy, and idempotent monetization. MatchPlaceId remains a hard startup gate until supplied from the published experience.

---

Implementation repository: https://github.com/enginejank-arch/Afterlife
Current code includes: MultiplayerConfig, LobbyPolicy, LobbyService, MapVoteService, MatchBackend, MatchCoordinator, WaitingRoomServer, MatchArrivalService, RoleService, WaitingRoomBootstrap, MatchPlaceBootstrap, and separate Rojo project mappings. See the implementation repository commit history for exact revisions.

AFTERLIFE — The danger is controlled by another player.
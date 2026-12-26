AFTERLIFE — Project Dashboard

«Project: AFTERLIFE
Platform: Roblox
Genre: Asymmetric Multiplayer Survival Horror
Project Status: Design approved — implementation pending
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
- Test before declaring systems complete.
- Clearly label reconstructed drafts.
- Never treat untested code as production-ready.
- Maintain backups before major changes.

8. Current Implementation Status

- [x] Initial project documentation structure created.
- [x] Core game design documented.
- [x] Multiplayer architecture documented.
- [x] Asymmetric threat specification documented.
- [x] Art direction approved.
- [ ] Roblox Studio project structure created.
- [ ] Lobby and matchmaking implemented.
- [ ] Match state machine implemented.
- [ ] Threat role selection implemented.
- [ ] First playable multiplayer prototype completed.

9. Current Development Phase

Phase 1 — Multiplayer Foundation

The immediate goal is to establish a reliable multiplayer foundation before building the complete maps or advanced gameplay systems.

Next milestone: Create the Roblox Studio project structure and begin the first server-side foundation module.

---

AFTERLIFE — The danger is controlled by another player.

## Repository review — 2026-12-26

See [[AFTERLIFE - Repository Review and Continuation Plan 2026-12-26]] for the current GitHub review, contract status, unresolved human decisions, architecture gaps, research queue and preserved future ideas.

Current execution boundary: design and documentation review only. No testing, playtesting, Studio execution or deployment. API contracts remain proposals until source modules are authored and later verified. The Source Code directory was not present in the root listing reviewed on this date.

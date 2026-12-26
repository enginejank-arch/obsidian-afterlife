AFTERLIFE — Project Dashboard

«Project: AFTERLIFE
Platform: Roblox
Genre: Asymmetric Multiplayer Survival Horror
Project Status: Design approved — implementation pending
Current Phase: Multiplayer Foundation design and contract reconciliation»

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

P0 — Multiplayer foundation coherence:
- Reconcile LobbyService, MatchBackend, MatchCoordinator, WaitingRoomServer and Bootstrap.
- Finalize destination arrival and partial-transfer policy.
- Define durable match, progression and receipt records.
- Keep all transfer credentials and gameplay authority server-side.

P1 — Production system designs:
- Progression and inventory.
- Economy and fair monetization.
- Match lifecycle, results and reward grants.
- Analytics, monitoring, recovery and privacy.

P2 — Experience design:
- Hollow Forest objectives and win/loss conditions.
- Forgotten Valley disaster phases and evacuation.
- Resource, shelter, crafting and day/night systems.
- UI/HUD, mobile interaction, accessibility, animation and audio.

P3 — Evidence and market intelligence:
- Complete dated Top 50 catalog, update and creator audit.
- Connect public activity proxies to dated events without claiming private retention.
- Convert research into AFTERLIFE proposals with explicit trade-offs.

6. Official Visual Identity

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
- Clearly label proposed, authored, reviewed, tested and production-approved states.
- Never treat untested code as production-ready.
- Maintain backups before major changes.
- Current owner directive: no testing, playtesting, Studio execution, implementation or deployment during this design-only phase.

8. Current Implementation Status

- [x] Initial project documentation structure created.
- [x] Core game documentation created.
- [x] Multiplayer architecture documented.
- [x] Asymmetric threat specification documented.
- [x] Art direction approved.
- [ ] Roblox Studio project structure created.
- [ ] Lobby and matchmaking implemented.
- [ ] Match state machine implemented.
- [ ] Threat role selection implemented.
- [ ] First playable multiplayer prototype completed.

9. Current Development Phase

Phase 1 — Multiplayer Foundation design and contract reconciliation.

New platform compatibility work:
- MatchBackend API Contract 1.1 specifies TeleportAsync and ReservedServerId rather than deprecated reserved-server APIs.
- MatchCoordinator and WaitingRoomServer contracts 1.1 now agree on the preparedMatch handoff and partial-transfer state.
- MatchArrivalService API Contract 1.0 specifies destination admission, server-side GetJoinData validation, reserved-server identity checks and durable roster verification.
- MatchRecordRepository API Contract 1.0 defines durable record ownership, idempotent attempt indexing, staged recovery and per-player arrival writes.
- MatchPlaceBootstrap defines destination startup and admission gating.
- MatchService 1.1 is aligned with the arrival flow; RoleService's circular dependency was removed.
- MapLoader defines the shared, manifest-driven two-map loading lifecycle.
- MatchBackend now depends on MatchRecordRepository rather than owning raw durable-store writes.
- Roblox Platform Services and Production Architecture documents storage boundaries, secure place access, purchase receipts, monetization and observability.

See:
- [[AFTERLIFE - Repository Review and Continuation Plan 2026-12-26]]
- [[Roblox Platform Services and Production Architecture]]
- [[MatchArrivalService - API Contract]]
- [[MatchRecordRepository - API Contract]]
- [[MatchPlaceBootstrap]]
- [[MapLoader - API Contract]]
- [[MatchService - API Contract..]]
- [[AFTERLIFE - Multiplayer Foundation Architecture]]
- [[AFTERLIFE - Art Direction Bible]]

Next design milestone: reconcile LobbyService's start-attempt identity with MatchRecordRepository, define map manifests and MapLoader readiness signals, then resolve the open partial-roster policy.

---

AFTERLIFE — The danger is controlled by another player.

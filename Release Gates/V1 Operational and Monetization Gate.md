# AFTERLIFE — V1 Operational and Monetization Gate

Status: Not achieved. This document defines the threshold before human playtesting may begin.

## Owner workflow rule

No testing workflows are to be created or run during implementation. Humans are playtesters only after the complete V1 is fully functional, operational, and monetized. Do not relabel internal code review, documentation, commits, or architecture inspection as testing.

## V1 product scope

The initial V1 includes both core experiences:
- The Forgotten Valley with the player-controlled Disaster Controller.
- The Hollow Forest with the player-controlled Warden.
- Shared 8–12 player asymmetric match foundation, one threat, and 7–11 survivors.
- Waiting Room, public/private lobby flow, map voting, reserved match transfer, role assignment, match lifecycle, results, and return flow.
- Survivor resource gathering, inventory, crafting, shelter protection, objectives, and escape.
- Day/night and approved Blackout behavior.
- Temporary match shelters and persistent personal homes, unless explicitly deferred by the product owner.
- Player persistence, progression, and rewards.
- Private-group continuity and between-match map voting, per Architecture v1.1.
- AI threat fallback, pending explicit reconciliation with the older GDD requirement.
- Mobile and PC interaction support.
- Monetization and purchase fulfillment.

## Operational gates

### Deployment and infrastructure
- Published LobbyPlace and MatchPlace exist in the same experience.
- Actual MatchPlace PlaceId is configured; no placeholder values.
- Rojo project mappings and server bootstraps are complete for both places.
- All required server services initialize once and fail closed on invalid dependencies.
- ReservedServerId transfer flow and durable transfer ledger are implemented.
- Match arrival validation checks the actual reserved-server identity and authoritative roster.
- Partial arrivals, player disconnects, uncertain launches, server shutdown, and recovery have defined handling.
- Cross-server matchmaking/party state has explicit persistence and expiration semantics.

### Gameplay completeness
- Lobby and matchmaking support public and private groups.
- Map voting is complete, server-authoritative, and has tie/no-vote rules.
- Role rotation is cross-server fair and persistent.
- Both threats are fully playable with defined abilities, limits, counters, and map-specific win conditions.
- AI threat fallback is implemented if confirmed as V1 scope.
- Both maps have complete objectives, map loading, hazards, escape, and loss states.
- Inventory, resource, crafting, construction, health, damage, and interaction systems are integrated.
- Temporary shelters and persistent personal homes are implemented if retained in V1 scope.
- Public/private voting and private-group continuation match the approved flow.
- Match phases, timers, disconnect policy, outcome resolution, results, and return flow are complete.
- Blackout, capture/incapacitation, rescue, and AI fallback scope decisions are finalized.

### Persistence and economy
- Player profile schema is versioned and migrated safely.
- Session ownership/locking prevents concurrent profile mutation.
- DataStore writes are ordered per key and have bounded recovery behavior.
- Earned rewards are idempotent and cannot be duplicated.
- Currency ledger is authoritative and auditable.
- Developer product receipt processing has one server-side ProcessReceipt owner.
- Each PurchaseId is recorded atomically with the durable grant.
- PurchaseGranted is returned only after the grant is persisted; otherwise NotProcessedYet.
- Gamepass ownership is checked server-side.
- Monetized products and passes have real Creator Hub IDs and accurate descriptions.
- Cosmetic-first monetization does not sell combat power, survival advantage, or threat strength.

### Operations and player protection
- Server-side error logging and operational health signals exist.
- Stuck transfer and data-store incident procedures are documented.
- Moderation/reporting and exploit response paths are implemented.
- Accessibility controls and mobile/PC usability are complete.
- Privacy and data retention practices are documented.

## Release status language

- **Implemented:** source code exists in GitHub.
- **Integrated:** required services are wired through the correct bootstrap and ownership boundaries.
- **Operational:** published experience configuration and real Roblox services are in place.
- **Monetized:** real products/passes exist and receipt/entitlement fulfillment is implemented.
- **V1 complete:** every required gate above is met.
- **Human playtesting eligible:** only after V1 complete.

Current status: Foundation source is committed, but multiple systems and operational gates remain incomplete. No claim of V1 completion or operational readiness is authorized.

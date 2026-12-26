# AFTERLIFE — Objective Interaction Adapter Design Contract

Status: Required gameplay boundary; no adapter source exists.

## Purpose

Translate validated world interactions into ObjectiveService progress without exposing ObjectiveService as a direct client-controlled progress endpoint.

## Required request path

Client sends intent → Remote schema validates shape → server resolves player/match/objective → interaction adapter validates world state → server issues one interaction ID → ObjectiveService applies progress → client receives safe objective snapshot.

## Required server checks

- Player belongs to the active match roster.
- Match is in a phase that allows this objective interaction.
- Player is alive and not in a disallowed downed/captured state.
- Objective exists, is active, and is eligible for the player's role.
- Player is within server-measured interaction range.
- Line of sight and obstruction policy are satisfied.
- Required tool/item is actually owned and equipped.
- Required resource cost is atomically consumed before progress is credited.
- Interaction duration, cancellation, cooldown, and concurrency are enforced server-side.
- Server generates interaction ID; client cannot choose it.
- One action cannot be credited to multiple objectives unless explicitly designed.
- Objective progress cannot exceed the definition's required amount.
- A successful interaction cannot be replayed after completion or phase transition.

## API boundary

Only trusted server adapters may call:
`ObjectiveService:UpdateProgress(player, objectiveId, amount, interactionId, matchId)`

Clients must never submit `amount`, `interactionId`, `matchId`, or an authoritative completion claim as trusted values.

## Resource transaction boundary

When an interaction consumes inventory:
- Reserve/consume item through the server-owned InventoryService transaction.
- If consumption fails, no objective progress is credited.
- If progress commit fails after consumption, use a durable or recoverable transaction record; do not silently eat the item.
- The transaction ID must bind item consumption and objective credit so retries cannot duplicate either side.

## Per-map adapters

Forgotten Valley:
- Repair pumps, generators, barriers, communication equipment, and evacuation machinery.
- Disaster Controller sabotage must be explicit and role-authorized.
- Flood/water state must gate interaction and route access.

Hollow Forest:
- Research facility power, signal, doors, extraction, and escape preparation.
- Warden interference may interrupt or fail an objective only through explicit server rules.
- Captured/downed survivors must have defined interaction permissions.

## Required outputs

- Accepted/Rejected.
- Stable public reason code.
- Current objective snapshot.
- Interaction cooldown/remaining duration if public.
- No internal service errors or private match data.

## Integration gate

ObjectiveService's current bounded per-player idempotency ledger is a state-layer safeguard, not a substitute for world validation. Keep all client-facing remotes in WaitingRoomServer or a dedicated MatchServer adapter with strict schemas and rate limits.

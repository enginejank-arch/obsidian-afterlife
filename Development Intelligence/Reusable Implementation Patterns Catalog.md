# Reusable Implementation Patterns Catalog

**Purpose:** preserve implementation knowledge from Ruined Season and future projects without promoting game-specific modules as shared production code.  
**Authority:** Development Intelligence. The source artifacts remain in their owning game's Source Code folder.  
**Status:** initial static-review catalog; every entry requires receiving-project validation.

## Promotion and evidence labels
- **Observed pattern:** structure exists in source and was statically inspected.
- **Validated pattern:** passed explicit tests and acceptance criteria.
- **Proposed correction:** a gap or improvement identified by review, not yet implemented.
- **Anti-pattern / caution:** an observed failure mode that future work should avoid.

A static source reference does not imply the code is runtime-verified or safe to copy. Every adopter must inspect current source, constraints, ownership, dependencies, platform behavior and licensing.

## Pattern catalog

### DI-IMP-0001 — Strict request envelope and allowlisted actions
- **Status:** Observed pattern.
- **Origin:** Ruined Season, Project 001.
- **Source:** [[Games/Project 001 - Ruined Season/Source Code/src/server/Services/WaitingRoomServer.lua]].
- **Transferability:** Directly reusable security principle; adaptable implementation.
- **Pattern:** define an explicit action allowlist and per-action field schema; reject unknown keys; validate value types/ranges, player identity, eligibility and current state; rate-limit by player/action; return normalized safe responses.
- **Why it matters:** prevents clients from expanding server capability by injecting unexpected fields or invoking state changes outside the intended context.
- **Receiving-project checks:** permission model, payload size, object class/location, distance, state transition, replay/idempotency and rate limits.
- **Not included:** Ruined Season's lobby action names, UI response schema, map IDs or exact rate values.

### DI-IMP-0002 — Thin transport adapter, authoritative domain service
- **Status:** Observed pattern.
- **Origin:** Ruined Season, Project 001.
- **Source:** WaitingRoomServer delegates to [[Games/Project 001 - Ruined Season/Source Code/src/server/Services/LobbyService.lua]], MatchCoordinator and MapVoteService.
- **Transferability:** Adaptable pattern.
- **Pattern:** the network adapter validates and translates requests; domain services own authoritative state and business invariants; the adapter does not mutate domain state directly.
- **Receiving-project checks:** module ownership boundaries, error translation, authorization placement and whether state requires persistence or cross-server coordination.

### DI-IMP-0003 — Per-player/per-action token-bucket rate limiting
- **Status:** Observed pattern.
- **Origin:** Ruined Season, Project 001.
- **Source:** WaitingRoomServer:_consumeRateLimit in [[Games/Project 001 - Ruined Season/Source Code/src/server/Services/WaitingRoomServer.lua]].
- **Transferability:** Directly reusable algorithm; configuration is game-specific.
- **Pattern:** maintain a token count and last-updated time per player/action; refill by elapsed time up to capacity; consume one token for each accepted request.
- **Receiving-project checks:** action cost, burst tolerance, refill rate, server memory lifecycle, abuse telemetry and fairness under network retries.
- **Do not copy:** Ruined Season's numeric thresholds without measurement.

### DI-IMP-0004 — Durable transfer state with server-side admission reconciliation
- **Status:** Observed pattern with architecture gaps.
- **Origin:** Ruined Season, Project 001.
- **Source:** [[Games/Project 001 - Ruined Season/Source Code/src/server/Services/MatchBackend.lua]], MatchCoordinator and MatchArrivalService.
- **Transferability:** Adaptable pattern.
- **Pattern:** persist a transfer record, assign a stable match/reserved-server identity, launch with TeleportAsync, pass only non-secret lookup hints, then validate source place/game, actual reserved server, match identity and roster against the durable record before admission.
- **Receiving-project checks:** datastore ownership, idempotent state transitions, partial roster behavior, teleport failure recovery, stale attempts, shutdown and record retention.
- **Caution:** current MatchBackend directly owns DataStore access while the vault MatchRecordRepository contract proposes a separate writer. Resolve that mismatch before reusing the implementation.

### DI-IMP-0005 — Explicit phase transition table with generation-guarded timers
- **Status:** Observed pattern.
- **Origin:** Ruined Season, Project 001.
- **Source:** [[Games/Project 001 - Ruined Season/Source Code/src/server/Services/MatchService.lua]].
- **Transferability:** Adaptable pattern.
- **Pattern:** represent legal state transitions explicitly; each scheduled timer captures a generation and verifies that the operation still owns the current state before applying delayed work.
- **Receiving-project checks:** terminal states, cancellation semantics, clock source, duplicate events, server shutdown and deterministic tests.
- **Companion caution:** MapVoteService/WaitingRoomServer should adopt an immutable VoteId or generation; current delayed vote finalization is keyed only by LobbyId.

### DI-IMP-0006 — Validate dependency graphs before activating content
- **Status:** Observed pattern.
- **Origin:** Ruined Season, Project 001.
- **Source:** [[Games/Project 001 - Ruined Season/Source Code/src/server/Services/ObjectiveService.lua]].
- **Transferability:** Adaptable pattern.
- **Pattern:** validate unique node IDs, dependency existence and cycles before accepting a directed objective graph.
- **Receiving-project checks:** graph size limits, unreachable nodes, multiple roots, optional nodes, runtime mutation and error reporting.
- **Not included:** Ruined Season objective types, map names or win conditions.

### DI-IMP-0007 — Idempotent per-entity reward and receipt transactions
- **Status:** Observed pattern; reliability tests pending.
- **Origin:** Ruined Season, Project 001.
- **Source:** [[Games/Project 001 - Ruined Season/Source Code/src/server/Services/PlayerDataService.lua]], RewardService and MonetizationService.
- **Transferability:** Adaptable pattern.
- **Pattern:** assign a stable transaction/receipt ID; atomically check whether it has been handled; apply the grant and record the ID as one durable state mutation; return the prior result for duplicates.
- **Receiving-project checks:** payload fingerprint, transaction retention, offline grants, concurrent callbacks, profile lease ownership, retry semantics and receipt acknowledgement.
- **Caution:** current match reward flow still requires an active profile session and does not have the complete durable disconnected-player outbox.

### DI-IMP-0008 — Validate server-owned map templates before cloning
- **Status:** Observed pattern.
- **Origin:** Ruined Season, Project 001.
- **Source:** [[Games/Project 001 - Ruined Season/Source Code/src/server/Services/MapLoader.lua]].
- **Transferability:** Adaptable content-pipeline pattern.
- **Pattern:** load only server-owned templates; validate required folders/parts before clone; strip server-only definition objects from the live map copy; track loaded maps by match identity.
- **Receiving-project checks:** asset manifest/version, unique IDs, bounds/streaming, spawn safety, collision/physics budgets, lifecycle cleanup and content validation.
- **Caution:** Ruined Season's map IDs and template schema are project-specific.

### DI-IMP-0009 — Profile leases require per-acquisition fencing
- **Status:** Proposed correction to observed anti-pattern; not implemented in the reviewed code.
- **Origin:** Ruined Season, Project 001.
- **Source:** [[Games/Project 001 - Ruined Season/Source Code/src/server/Services/PlayerDataService.lua]].
- **Transferability:** Directly reusable reliability requirement.
- **Observation:** the current lock uses JobId and expiry without a unique acquisition token/fence. Local generation tracking does not replace a persisted per-acquisition fence.
- **Proposed pattern:** acquire a unique token/fencing generation; require it for every mutation, renewal and release; serialize per-user operations; ensure stale actors cannot write after a newer lease is acquired.
- **Do not copy:** the existing JobId-only lock as a production lease design.

### DI-IMP-0010 — Composition roots must prove end-to-end service construction
- **Status:** Proposed correction / anti-pattern case study.
- **Origin:** Ruined Season, Project 001.
- **Source:** [[Games/Project 001 - Ruined Season/Source Code/src/match/MatchPlaceBootstrap.server.lua]], MatchRuntimeService and MatchService.
- **Transferability:** Directly reusable engineering discipline.
- **Observation:** modules exist but the MatchPlace bootstrap does not instantiate/start the gameplay composition graph.
- **Pattern:** maintain an explicit dependency graph and constructor table; startup should be gated on dependencies, event wiring, readiness and cleanup; add a composition integration test.
- **Lesson:** module presence is not end-to-end integration.

## Promotion rule
No pattern here is automatically a shared runtime system. A future project must document:
1. The specific use case.
2. The exact pattern or module it adopts.
3. Its project-specific adaptation and constraints.
4. Tests and runtime evidence.
5. Decision authority and adoption/decline record.

For reusable portfolio implementation, see [[Shared Systems/README - Shared Systems Registry]]. For cross-project lessons, see [[Development Intelligence/Transferability and Lessons Library]].

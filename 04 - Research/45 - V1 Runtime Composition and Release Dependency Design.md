# V1 Runtime Composition and Release Dependency Design

Date: 2026-12-26
Status: Design-only architecture plan; no integration or implementation authorized
Source: `enginejank-arch/Afterlife` main
Reviewed source blobs:
- MatchPlaceBootstrap: `8aee581b83a69bb0595d82bdfaa2f8f2ffb87f15`
- MatchRuntimeService: `f5f758f3478aa0b71145fe420d28b94d79080246`
- MonetizationCatalog: `38c9c189dd198b6190bc68a8b7802328eb05a166`
- RewardService: `e0ff47e3291d6496f44963cdd706b6e1a11c5de7`
Related: [[Lobby Lifecycle Retention and Shutdown Notification Design]], [[RoleHistoryStore - API Contract v1]], [[MapLoader - API Contract v1]]

---

## 1. Executive decision

Afterlife's MatchPlace source modules are not equivalent to an integrated match runtime. The current MatchPlace bootstrap composes transfer admission, profile data/session services, and monetization receipt handling. It does not construct or start the match gameplay services that consume the admitted roster.

V1 architecture must be treated as a dependency-composition problem, not a file-count problem. Source-authored modules are available, but their composition, configuration, content, and operational behavior remain incomplete.

No integration is performed in this document.

## 2. Source-backed composition inventory

### Currently constructed by MatchPlaceBootstrap

- MatchBackend
- PlayerDataService
- MatchArrivalService
- PlayerProfileSessionService in Match mode
- MonetizationService using the shared catalog
- Arrival service startup and reserved-server admission

### Existing source modules not composed by MatchPlaceBootstrap

- RoleHistoryStore
- RoleService
- MapLoader
- ObjectiveService
- MatchService
- MatchRuntimeService
- RewardService

The MatchRuntimeService source requires MatchArrivalService, ProfileSessionService, and MatchService, but the bootstrap does not construct it or MatchService. Consequently, the existing arrival/profile sequence does not start an authoritative match loop.

### Explicit configuration/content blockers

- MonetizationCatalog currently returns empty DeveloperProducts and GamePasses tables.
- RewardService requires an injected RewardPolicy; no approved reward formula is present.
- Match maps require server-owned templates and content assets; current tracked repository does not contain production map assets.
- Objective interactions require trusted server-side adapters and client presentation.
- Role history and role assignment require policy and durable ownership semantics already documented in Waves 24 and 26.
- Survivor/Threat systems require the shared domain modules and approved balance/behavior policies described in Wave 26.
- Published PlaceIds remain owner/platform configuration inputs and must not be fabricated.

## 3. Runtime dependency graph — proposed composition

```mermaid
flowchart TD
  A[MatchPlaceBootstrap] --> B[Validated Config + Runtime Lock]
  B --> C[MatchBackend]
  B --> D[PlayerDataService]
  C --> E[MatchArrivalService]
  D --> F[PlayerProfileSessionService]
  E --> F
  F --> G[MatchRuntimeService]
  E --> G
  G --> H[MatchService]
  H --> I[RoleHistoryStore]
  I --> J[RoleService]
  H --> K[MapLoader]
  H --> L[ObjectiveService]
  H --> M[Survivor Domain]
  H --> N[Threat Domain]
  H --> O[RewardService]
  O --> P[Approved RewardPolicy]
  P --> D
  B --> Q[MonetizationService]
  Q --> R[MonetizationCatalog]
```

This is a conceptual ownership map, not a finalized constructor signature. Exact dependency directions must be reconciled against each module's current constructor and public API before any implementation.

## 4. Composition gates

### Gate A — Admission and profile readiness

- MatchArrivalService must authenticate the durable transfer record and produce one complete authoritative roster.
- PlayerProfileSessionService must establish valid owned profile sessions for admitted players.
- MatchRuntimeService must receive the completed roster and wait for all required profile sessions.
- Admission failure and missing-player handling must not start a partial match unless an explicit policy authorizes it.

### Gate B — Match initialization

- MatchService must own the match lifecycle and outcome state.
- RoleHistoryStore and RoleService must assign roles under durable claim ownership and idempotent match identity.
- MapLoader must load validated, versioned server-owned content and enforce capacity, spawn, graph, and escape invariants.
- MatchRuntimeService must fence asynchronous initialization and start continuations against Destroy and match identity changes.

### Gate C — Gameplay composition

- ObjectiveService must receive a validated objective graph and server-authoritative interaction adapters.
- Survivor systems must share transaction and idempotency boundaries for condition, inventory, resources, crafting, shelter, and environment.
- ThreatController must be map-specific while consuming shared match lifecycle and objective interfaces.
- Disconnect/rejoin, role withdrawal, match abandonment, and outcome policies must be explicit inputs rather than implicit defaults.

### Gate D — Settlement and persistence

- MatchService must produce a terminal outcome snapshot with immutable participant/role attribution.
- RewardService must use an approved RewardPolicy and stable transaction IDs.
- PlayerDataService must accept grants only under the current persisted profile lease generation.
- Match completion must remain distinct from reward settlement completion; pending grants need durable reconciliation and operator visibility.

### Gate E — Monetization and progression

- MonetizationCatalog remains empty until real Creator Hub product IDs and product definitions are supplied.
- MonetizationService must remain the sole receipt owner across both place bootstraps.
- Product entitlements must be server-authoritative, idempotent, and tied to persistent receipts.
- Progression/level rules and all reward values require explicit design approval.
- Paid items must not create unfair competitive advantage or bypass gameplay gates.

## 5. Critical integration risks

| ID | Risk | Required design response |
|---|---|---|
| RUNTIME-COMP-001 | MatchRuntimeService and MatchService are not constructed by MatchPlaceBootstrap | Define one composition root and explicit startup/rollback order |
| RUNTIME-COMP-002 | Role, map, objective, survivor, and threat modules are not composed | Define constructor graph and single ownership per match |
| RUNTIME-COMP-003 | RewardService lacks approved RewardPolicy and bootstrap composition | Resolve policy before settlement integration |
| RUNTIME-COMP-004 | Catalog is intentionally empty | Do not claim monetization is operational; require real product IDs and entitlement definitions |
| RUNTIME-COMP-005 | Match content assets are absent | Define versioned asset manifest and server-owned content requirements |
| RUNTIME-COMP-006 | MatchRuntimeService starts asynchronously and retries selected errors | Add service-generation and match-reference fencing around post-yield continuations |
| RUNTIME-COMP-007 | Bootstraps suppress cleanup errors | Adopt shared shutdown budget and per-service cleanup outcome reporting |
| RUNTIME-COMP-008 | Platform configuration uses zero sentinels until published IDs exist | Keep startup fail-closed and validate distinct PlaceIds |

## 6. Proposed implementation sequencing — not authorization

1. Finalize API contracts and policy decisions for every service boundary.
2. Finalize configuration schema, map asset manifest, and published place configuration.
3. Finalize role-history, map-loading, objective, disconnect, reward, and transfer recovery ownership.
4. Define MatchService constructor and lifecycle contract as the central match aggregate.
5. Define the MatchPlace composition root and reverse-order shutdown ownership.
6. Define match-scoped Survivor and Threat service construction and cleanup.
7. Define settlement and monetization integration only after approved policy and product catalog inputs exist.
8. Record operational evidence and release-gate evidence separately from source-authored status.

Do not combine these stages into a single large bootstrap change. Each boundary must have a documented owner and failure contract before source integration.

## 7. V1 release truth

At this checkpoint:
- MatchPlace admission/profile/receipt source exists.
- Full match runtime composition is absent.
- MatchService and MatchRuntimeService are not bootstrapped.
- Role/map/objective/gameplay services are not composed.
- Production map assets are absent.
- RewardPolicy is not approved.
- Monetization catalog is empty.
- PlaceIds are external configuration blockers.
- Operational readiness, playability, and monetization are not established.

No testing, Studio execution, runtime simulation, implementation, publishing, deployment, or playtesting occurred. Human playtesting remains gated until complete, operational, monetized V1 and explicit owner authorization.

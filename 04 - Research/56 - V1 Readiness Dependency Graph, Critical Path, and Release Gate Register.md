# V1 Readiness Dependency Graph, Critical Path, and Release Gate Register

Date: 2026-12-26
Wave: 39
Status: Consolidated source/design readiness review
Repositories: enginejank-arch/Afterlife main; enginejank-arch/obsidian-afterlife research/phase-1-foundation
Inputs: dashboard and Waves 29–38, current README, both Rojo mappings, place bootstraps, core service source and API contracts.

## Executive summary

AFTERLIFE has a substantial server-side multiplayer foundation and a growing set of architecture contracts. It is not a complete V1. The current source is best described as foundation implementation started: lobby/transfer/profile/role primitives are authored, but the full match gameplay runtime is not composed, content and client layers are absent, key policies are unapproved, product catalogs are empty, and operational recovery/telemetry is incomplete.

This document consolidates the current readiness state and dependency order so future work does not treat a committed service, design document, or empty integration shell as a release milestone.

## 1. Readiness vocabulary

Every component must be tracked in separate states:
1. Designed — contract and decisions documented.
2. SourceAuthored — source exists in the game repository.
3. Integrated — constructed and connected in the correct place bootstrap.
4. PlatformConfigured — real PlaceIds, universe identity, products, permissions, and services are configured.
5. ContentComplete — maps, assets, objective definitions, UI, and interaction adapters exist.
6. OperationallyObserved — privacy-safe telemetry, recovery queues, alerts, and runbooks are active.
7. Monetized — published products/passes have verified IDs and durable fulfillment/entitlement workflows.
8. HumanPlaytestAuthorized — only after the owner-defined complete, operational, monetized V1 gate.

A checkbox or commit in one state does not imply any later state.

## 2. Current source and integration inventory

### Source-authored foundation

- LobbyService and LobbyPolicy.
- MapVoteService.
- MatchBackend and MatchCoordinator.
- WaitingRoomServer.
- MatchArrivalService.
- RoleHistoryStore and RoleService.
- MapLoader and ObjectiveService.
- MatchService and MatchRuntimeService.
- PlayerDataService and PlayerProfileSessionService.
- RewardService and MonetizationService.
- Lobby and MatchPlace server bootstraps.
- Multiplayer configuration and Rojo server mappings.

### Integrated today

- Lobby place: lobby, voting, coordinator/transfer, profile sessions, and receipt infrastructure are composed through the Waiting Room bootstrap.
- Match place: MatchBackend, MatchArrivalService, PlayerDataService, PlayerProfileSessionService, and MonetizationService are composed.
- Match place gameplay graph: not composed. RoleHistoryStore, RoleService, MapLoader, ObjectiveService, RewardService, MatchService, and MatchRuntimeService are not started by MatchPlaceBootstrap.
- Client layer: no tracked client project mapping, controllers, or UI.
- Production map content: no complete Forgotten Valley/Hollow Forest templates and manifests.
- Monetization: catalog empty; no verified Creator Hub product/pass IDs.

## 3. Critical blockers

### Foundation integrity
- Unique LeaseToken + LeaseGeneration across profile acquire/renew/mutate/release.
- Profile schema migration/quarantine and non-lossy normalization.
- Immutable reward/receipt fingerprints.
- Monotonic local profile cache revision.
- Bounded ledger/partition/archive strategy.
- Structured lease release and shutdown reporting.

### Transfer integrity
- Monotonic Completed state and exact per-attempt tokens.
- Per-player retry claim token/generation.
- Safe TeleportInitFailed correlation.
- Durable recovery discovery index and operator disposition.
- Backend/coordinator post-yield lifecycle fencing.

### Match composition and policy
- Approved RewardPolicy and DisconnectPolicy.
- MatchPlace dependency composition.
- Match/Runtime generation fencing and cleanup accounting.
- Canonical ParticipantStateService and rejoin/disconnect policy.
- Objective phase authority and terminal outcome envelope.
- Durable reward settlement manifest/recovery worker.

### Content and gameplay
- Versioned maps, spawn/objective/resource/shelter manifests.
- Trusted world interaction adapters.
- Survivor condition/downed/eliminated/escaped state.
- Inventory, resource nodes, crafting, shelters, environment.
- Warden and Disaster Controller systems.
- Map-specific win conditions and escape routes.

### Client experience
- Shared remote protocol types and versions.
- Lobby UI and public browser.
- Match HUD, role reveal, objective/inventory/threat presentation.
- Results, reward pending, return-to-lobby flow.
- Accessibility and mobile/controller/keyboard support.

### Monetization and operations
- Approved fairness and monetization policy.
- Published product/pass catalog and verified IDs.
- Immutable fulfillment schema and entitlement service.
- Receipt reconciliation and support/refund process.
- Recovery queue, operator tooling, audit, telemetry, alerts, and release/rollback runbook.

## 4. Dependency graph and critical path

```mermaid
flowchart TD
  A[Owner policy decisions] --> B[Profile lease/schema integrity]
  A --> C[Transfer attempt/recovery integrity]
  B --> D[Reward and receipt idempotency]
  C --> E[Match admission/runtime composition]
  D --> E
  E --> F[Participant state and disconnect policy]
  E --> G[Map manifests and objective authority]
  F --> H[Survivor and Threat gameplay domains]
  G --> H
  H --> I[Client protocol and full UI]
  I --> J[Results and return flow]
  D --> K[Monetization catalog and entitlements]
  K --> L[Support, telemetry, operator recovery]
  J --> L
  L --> M[Platform configuration and controlled release]
  M --> N[Operationally complete monetized V1]
  N --> O[Human playtesting authorization]
```

This is an ordering dependency, not an implementation authorization.

## 5. Recommended execution sequence

### Phase A — Close data and transfer integrity
1. Profile lease token/generation design.
2. Schema migration and quarantine plan.
3. Transaction and receipt fingerprints.
4. Transfer attempt ownership and monotonic terminal states.
5. Durable restart recovery discovery.
6. Structured shutdown outcomes.

### Phase B — Complete match composition
1. Approve RewardPolicy and DisconnectPolicy.
2. Implement generation fencing only after explicit authorization.
3. Compose MatchPlace services in dependency order.
4. Add ParticipantStateService and match outcome envelope.
5. Add durable reward manifest/recovery.
6. Integrate objective phase authority.

### Phase C — Author content and gameplay
1. Finalize map manifests and both maps.
2. Build trusted objective/world adapters.
3. Implement shared survivor domains.
4. Implement Warden and Disaster Controller.
5. Complete escape, rescue, elimination, shelter, and map win conditions.
6. Complete return-to-lobby and group continuity policy.

### Phase D — Player experience and monetization
1. Shared client protocol.
2. Lobby and match UI.
3. Inventory/objective/results/return presentation.
4. Accessibility and mobile/controller support.
5. Approve fair monetization catalog.
6. Publish and verify real products/passes.
7. Complete purchase/entitlement/support flows.

### Phase E — Production operations
1. Durable recovery work queues.
2. Privacy-safe telemetry and dashboards.
3. Operator access/audit and runbooks.
4. Release/rollback manifest.
5. Configure real PlaceIds and production settings.
6. Establish operational observation and support coverage.

Human playtesting remains deferred until all owner-defined V1 requirements are complete, operational, and monetized.

## 6. Owner decision register

The following must not be silently inferred:
- Survivor and Threat disconnect/rejoin grace behavior.
- AI threat fallback requirement versus player-only threat model.
- Draw/InvalidMatch rewards.
- Exact map-specific victory and final escape conditions.
- Objective dependency failure behavior.
- Phase timings and readiness policy.
- Product/pass benefits and competitive fairness.
- Persistent homes and between-match private group continuity.
- Retention, privacy, support, and operator access policy.
- Production release and rollback authority.

## 7. Release gate checklist

A V1 release cannot be described as ready until:
- [ ] All critical profile and transfer integrity contracts are implemented and operationally observed.
- [ ] MatchPlace runtime dependency graph is integrated.
- [ ] RewardPolicy and DisconnectPolicy are approved and implemented.
- [ ] Participant-state and objective authority are complete.
- [ ] Both maps and all required assets/manifests are complete.
- [ ] Survivor and both Threat gameplay loops are complete.
- [ ] Client UI and full return journey are complete.
- [ ] Progression and inventory/resource/crafting/shelter systems are complete.
- [ ] Real PlaceIds and production universe configuration are verified.
- [ ] Published monetization items and exact fulfillment are active.
- [ ] Support, refunds, telemetry, recovery, operator audit, and rollback are operational.
- [ ] V1 has an explicit operational readiness record.
- [ ] Owner authorizes human playtesting.

No tests were run or added under the current directive. The final release gate must later be evidenced through the verification/operations process when separately authorized.

## 8. Current truthful status

Source foundation: substantial and partially integrated.
Match gameplay: not integrated.
Content: incomplete.
Client experience: absent from tracked source.
Policy approvals: outstanding.
Monetization: inactive.
Production operations: design only.
V1: incomplete, not operationally verified, not monetized.
Human playtesting: not authorized.

## 9. Explicit non-actions

No game source changed. No implementation, tests, Studio, runtime simulation, publishing, deployment, or playtesting occurred. This document consolidates design and readiness evidence only.

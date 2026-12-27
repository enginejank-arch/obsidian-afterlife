# Ruined Season — Architecture Canonical Authority and Conflict Register

**Date:** 26 December 2026  
**Scope:** Project 001 — Ruined Season only  
**Status:** Curated architecture navigation and conflict-resolution register; not an owner approval  
**Vault:** `enginejank-arch/obsidian-afterlife`  
**Historical import evidence:** enginejank-arch/Afterlife · main @ c3ead1ce57277879550c4d96e1f05c16aef8cee3. Current canonical source is [[Games/Project 001 - Ruined Season/Source Code/README]].  
**Review boundary:** Static/documentary reconciliation. No tests, Studio execution, publishing, deployment or playtesting.

## 1. Why this register exists

The architecture folder contains successive audits, handoffs, synthesis notes, contracts and alternatives. They are not all equal authorities. Several earlier documents preserve valid source observations while carrying recommendations later narrowed or replaced by subsequent design work.

Use this register to determine which document is the current canonical *proposed target* for a domain, which records are source evidence or supporting analysis, which older recommendations have been superseded, and which owner decision remains pending.

**Canonical does not mean approved or implemented.** Every proposed target remains subject to the owner-decision register. Current committed source establishes what is authored; it does not prove runtime correctness.

## 2. Authority and reading order

1. **Owner-approved decisions** override all proposals. Check [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]] and [[Architecture/Design Reconciliation and Owner Decisions]].
2. **Current implementation facts** come from the canonical vault Source Code folder and its current static source reconciliation. The imported snapshot commit is provenance. The Cross-Repository Source of Truth Register is a historical import-baseline record, not a current authority.
3. **Canonical proposed architecture** is the domain target identified below. It is the preferred design route for continued work, not an approval.
4. **API contracts** define proposed module boundaries and tuples. Where a contract conflicts with this map, reconcile the conflict before implementation.
5. **Dated source audits and handoffs** are evidence snapshots. Preserve them, but do not treat detail or document recency alone as authority.
6. **Research and alternatives** inform decisions but do not become a second state owner or persistence writer.

## 3. Canonical domain map

| Domain | Canonical proposed target | Current source evidence | Status / unresolved boundary |
|---|---|---|---|
| Source provenance and implementation gaps | [[Architecture/2026-12-26 Ruined Season Static Source and Contract Reconciliation]] and [[Games/Project 001 - Ruined Season/Source Code/Import Manifest]] | Canonical vault Source Code files and blob IDs | Current static vault-source map; implementation gaps remain. The Cross-Repository Source of Truth Register is retained as historical import evidence only. |
| Owner-only product and policy choices | [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]] | Owner decisions are not inferred from code or research | Pending until explicitly approved. |
| Lobby membership and policy | [[Architecture/2026-12-26 P0 Lobby Foundation Map Vote and Config Source Reconciliation]] plus LobbyService/MultiplayerConfig contracts | LobbyService, LobbyPolicy, MapVoteService, WaitingRoomServer and MultiplayerConfig | Existing source foundation; provisional readiness/timing/rate limits remain unapproved. |
| Initial Lobby-to-Match transfer state machine | [[Architecture/2026-12-26 P0-A Exact Transfer Tuples and State Machine Reconciliation]] | MatchBackend, MatchCoordinator and MatchArrivalService | Proposed exact tuple/state machine; attempt-correlated transfer IDs and arrivals are absent in source. |
| Initial transfer persistence boundary | [[Architecture/2026-12-26 P0-A MatchBackend MatchRecordRepository and Transfer Contract Reconciliation]] and MatchRecordRepository contract | MatchBackend currently owns the DataStore directly | MatchBackend is the public facade; MatchRecordRepository is the proposed private sole writer. OD-001 pending. |
| MatchPlace admission/readiness/composition | [[Architecture/2026-12-26 P0-D MatchPlace Exact Constructor Dependency and Readiness Reconciliation]] and MatchRuntimeService contract | MatchPlaceBootstrap, MatchArrivalService, MatchRuntimeService | Current bootstrap does not compose gameplay; proposed event order starts profile/runtime/recovery consumers before MatchArrivalService. |
| Profile lease, mutation ordering and shutdown | [[Architecture/2026-12-26 P0-K Canonical Profile Lease Mutation Reward and Shutdown Lifecycle]] | P0-J source audit; PlayerDataService and PlayerProfileSessionService | Requires per-acquisition fencing, per-user ordered mutation and one shutdown drain owner; no complete implementation exists. |
| Role fairness persistence | [[Architecture/2026-12-26 P0-B Role History Persistence Ownership Reconciliation]] and RoleService contract | RoleHistoryStore and RoleService | Separate role-history store; do not move this into PlayerDataService without a new decision. |
| Gameplay transactions and trusted interactions | [[Architecture/2026-12-26 P0-C Exact Gameplay Transaction Tuples and Cross-Domain Saga Reconciliation]] | ObjectiveService and MapLoader only; Inventory/Resource/Crafting/Shelter/TrustedInteraction modules absent | Proposed atomic operation envelope; no runtime implementation. |
| Immutable result, reward plan, delivery and return | [[Architecture/2026-12-26 P0-E Immutable Result Reward Plan and Per-Player Return Aggregate Reconciliation]] and MatchResultsRepository contract | MatchService/RewardService/PlayerDataService primitives; no result repository or return coordinator | One proposed per-MatchId aggregate owns immutable Result + RewardPlan + GrantDeliveryLedger + ReturnLedger. Not implemented; owner approval pending. |
| Threat, combat, participant state and individual escape | [[Architecture/2026-12-26 P1 Threat Combat Survivor State and Escape Exact Contract Reconciliation]] | MatchService and ObjectiveService only | ThreatService, CombatService, SurvivorStateService and EscapeCoordinator absent. |
| Map content and catalogs | [[Architecture/2026-12-26 P1 Map Catalog Source Alignment and Authoring Crosswalk]] plus Map Manifest and Objective Graph Design | Source Design/Maps YAML drafts; MapLoader | Draft manifests are not runtime map templates; runtimeReady remains false and authored map assets are absent. |
| Client protocol, HUD and accessibility | [[Architecture/2026-12-26 P1 Client Remote Protocol Exact Envelope and Screen State Reconciliation]] and [[Architecture/2026-12-26 P1 Client Shared HUD and Accessibility Design Reconciliation]] | No src/client or src/shared production tree | Design only; client runtime and match remotes absent. |
| Monetization, analytics, privacy and operations | [[Architecture/2026-12-26 P1 Monetization Analytics Privacy and Operations Reconciliation]] | MonetizationService and intentionally empty MonetizationCatalog | Not monetized; no real product IDs, approved grants or complete operational system. |
| Visual, animation, model, audio and VFX production | [[Architecture/2026-12-26 P2 Visual Animation Model Audio and VFX Production Reconciliation]] and cross-modal production matrix | Prototypes and asset briefs only | Production requirements remain distinct from integrated, licensed and verified assets. |
| Release readiness | [[Architecture/2026-12-26 V1 Release Readiness and Human Playtest Gate Reconciliation]] and [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]] | Current V1 gate and canonical vault source/traceability evidence; [[Research/Legacy Source Archive/99 - AFTERLIFE Ordered V1 Readiness Gates Dependency Register and Human Playtest Entry Criteria]] is historical provenance only | No human playtest or release gate is open. V1 is not functional, operational or monetized. |

## 4. Explicit conflict resolutions

### 4.1 Initial transfer: one public facade

- MatchCoordinator and MatchArrivalService call MatchBackend.
- MatchBackend delegates durable record operations to its injected MatchRecordRepository.
- MatchArrivalService must not depend on or call MatchRecordRepository directly.
- MatchRecordRepository is the only proposed durable writer for initial Lobby-to-Match transfer records.
- Current source still has MatchBackend directly owning the DataStore; extraction is future work, not an accomplished change.

The MatchArrivalService and MatchRecordRepository base contracts are aligned to this boundary in the current pass. Owner approval remains pending.

### 4.2 Results and rewards: one authoritative per-match aggregate

The V1 proposal is one MatchResultsRepository aggregate keyed by MatchId: immutable Result, immutable RewardPlan, mutable per-participant GrantDeliveryLedger and mutable per-participant ReturnLedger.

MatchRecordRepository remains the owner of the *initial* Lobby-to-Match transfer record only. It is not a results/reward/return writer.

The separate RewardOutboxRepository is not a second V1 authority. It may be considered later only as a non-authoritative materialization of the immutable RewardPlan with a proven replay/acknowledgement protocol.

### 4.3 Profile persistence and reward application

- PlayerDataService remains the sole profile-key writer.
- A profile mutation and its GrantId/fingerprint tombstone commit atomically under the exact current lease.
- MatchResultsRepository acknowledges a grant only after profile-side Applied/AlreadyApplied confirmation.
- A departed participant's reward remains durable and pending; do not write to a profile merely by UserId after its lease is released.
- The per-user queue includes mutation, retry and cache-publication ordering.

### 4.4 Role history is separate

RoleService uses RoleHistoryStore for fairness history. PlayerDataService owns the general player profile. The old contract description that placed role history in PlayerDataService is superseded by the source-aligned Role History Persistence reconciliation.

## 5. Historical and supporting records

| Record | Lifecycle treatment |
|---|---|
| [[Architecture/2026-12-26 P0-B Profile Lease Receipt Reward Outbox and Shutdown Reconciliation]] | Historical P0-B synthesis. Retain source observations; use P0-J for later source findings, P0-K for canonical profile lifecycle, and P0-E for canonical result/reward/return aggregate. |
| [[Architecture/Profile Lease Fencing Ordered Persistence and Shutdown Design]] | Retain token-fencing, queue and shutdown analysis. Its separate Research/51 outbox recommendation is superseded by P0-E. |
| [[Architecture/Disconnected Reward Outbox and Profile Reconciliation Design]] | Future non-authoritative materialization/scaling alternative only; not the V1 authoritative store. |
| [[Architecture/Ruined Season Immutable Result Reward Fingerprint and Roster Recovery Handoff]] | Historical handoff. Its separate participant-complete outbox wording is superseded by P0-E; retain fingerprint and roster-recovery analysis. |
| [[Architecture/Ruined Season MatchBackend Persistence Ownership Launch Recovery and Inventory Contract Handoff]] | Historical handoff. Its repository-access recommendation is superseded: MatchArrivalService calls MatchBackend, not MatchRecordRepository. |
| [[Architecture/Ruined Season Cross-Repository Current State and V1 Design Handoff]] | Earlier external-repository source snapshot at d8a0e177; historical only. Use the canonical vault Source Code folder and current Static Source and Contract Reconciliation for present evidence. |
| [[Architecture/Ruined Season December 26 Source Re-Audit and V1 Design Handoff]] | Earlier source/vault checkpoint; superseded as a current baseline by the canonical vault Source Code folder and current vault main. |
| [[Architecture/2026-12-26 Ruined Season Static Source and Contract Reconciliation]] | Historical static audit at its recorded source baseline. Use the canonical vault Source Code folder and current static reconciliation for present facts. |
| P0-F through P0-J | Dated source-drift evidence snapshots; preserve findings and use Section 3 domain targets for current proposals. P0-J is the broad source finding used by P0-K. |

## 6. Owner decisions still required

OD-001 onward in the owner-decision register remain pending. This map does not approve transfer extraction, retry/partial-roster/retention policy, profile lease/queue/shutdown budgets, reward or disconnect policy, map balance, product scope, PlaceIds, monetization or release criteria.

Do not convert a recommendation into a runtime constant until the owner approves it and the relevant contract/source change is separately authorized.

## 7. Change control

When a later review changes a canonical proposal:
1. Update this map and the relevant domain contract in the same change.
2. Preserve the prior proposal as Historical/Superseded with a successor link.
3. Update Architecture README and Project 001 specification indexes.
4. Update owner-decision status if approval/options change.
5. Record exact source commit/blob evidence and review limitations.
6. Never claim runtime verification without test/Studio/playtest evidence.

Related: [[Architecture/README - Architecture]] · [[Architecture/2026-12-26 Ruined Season Cross-Repository Source of Truth Register]] · [[Architecture/2026-12-26 Ruined Season Consolidated Owner Decision Brief and Approval Register]] · [[Games/Project 001 - Ruined Season/Project 001 - Current Specification Index]]


## Owner authority addendum — 2026-12-26

The owner has confirmed that the Obsidian vault is the single source of truth, including Project 001 source code. This register remains a historical architecture review and proposed-target map. Re-audit current implementation facts from [[Games/Project 001 - Ruined Season/Source Code/README]]. The former project repository is import provenance/optional derived export, not an authority. No proposed architecture or pending decision in this register becomes approved through this authority change.

# 99 - AFTERLIFE Ordered V1 Readiness Gates, Dependency Register and Human Playtest Entry Criteria 

> **Historical archive notice — 26 December 2026:** This is the preserved original gate snapshot. It is not the current go/no-go authority. Use [[Architecture/2026-12-26 V1 Release Readiness and Human Playtest Gate Reconciliation]] and [[Games/Project 001 - Ruined Season/Implementation Traceability and Release Readiness Matrix]] for current Ruined Season status. The historical text below is retained for provenance.

**Date:** 2026-12-26  
**Purpose:** One authoritative ordered go/no-go checklist for design, implementation, operationalization and human playtest entry.  
**Current execution boundary:** No implementation, testing, Studio/runtime execution, publishing, deployment or human playtesting.

## 1. Executive status

Current source is a partial server-side foundation. The initial Top 50 title audit is complete, but deeper competitor creator/store sampling remains open. Architecture and design documents are substantially expanded through Research/98. The project has not reached a functional, operational or monetized V1.

| Gate | Required state | Current status |
|---|---|---|
| G0 Repository/source baseline | Vault/source reviewed, current inventory and blockers documented | <badge>Complete</badge> |
| G1 Design and owner decisions | API contracts, policies, numeric values, map/client/economy decisions approved | <badge color="warning">In progress</badge> |
| G2 Server gameplay systems | Missing gameplay services authored and integrated | <badge color="danger">Not started</badge> |
| G3 Client/shared experience | Client/shared modules, UI, input, camera/audio/animation integrated | <badge color="danger">Not started</badge> |
| G4 Maps/content assets | Map models, manifests, objective/resource/shelter/interaction assets integrated | <badge color="danger">Not started</badge> |
| G5 Persistence and recovery | Fenced profiles, ordered queues, immutable results, rewards and returns operational | <badge color="danger">Not started</badge> |
| G6 Platform production setup | Real PlaceIds, teleport/data-store configuration and published place setup | <badge color="danger">Not started</badge> |
| G7 Monetization | Approved live catalog, product IDs/prices, receipt grants and pass semantics | <badge color="danger">Not started</badge> |
| G8 Operations and compliance | Support/refund, kill switches, analytics, content rating, privacy and incident readiness | <badge color="warning">Design drafted</badge> |
| G9 Human playtest entry | Fully functional, operational and monetized V1; owner explicitly opens playtest | <badge color="danger">Blocked</badge> |

## 2. Gate G1 — Design and owner decisions

Required before implementation:
- approve profile LeaseToken/LeaseGeneration and migration/drain policy;
- approve per-UserId and per-key queue budgets, retry behavior, tombstone/outbox retention and shutdown deadline;
- approve MatchBackend/MatchRecordRepository sole-writer ownership and Phase A/Phase B migration;
- approve pre-start AbortLockedRoster, timeout and return policy;
- approve RewardPolicy, DisconnectPolicy, SurvivorVictoryPolicy and reconnect semantics;
- approve immutable MatchResultsRepository aggregate and return destination policy;
- approve exact Inventory/Resource/Crafting/Shelter/Combat/Threat/Escape tuples;
- approve objective graph, map identity and required/optional paths;
- approve numeric balance values and content assets;
- approve client screen flow, remote protocol and accessibility defaults;
- approve monetization philosophy, product benefits, pricing and support/refund policy;
- approve content maturity questionnaire and communication model.

Numeric values must be approved rather than silently defaulted. Any unresolved item remains TBD and blocks its dependent runtime asset.

## 3. Gate G2 — Server gameplay systems

Missing source modules:
- InventoryService
- ResourceService
- CraftingService
- ShelterService
- TrustedInteractionAdapter
- CombatService
- SurvivorStateService
- ThreatService
- MapHazardService
- EscapeCoordinator
- MatchResultsService / MatchResultsRepository
- ReturnToHubCoordinator / return admission
- MatchRecordRepository
- reconnect admission coordinator if grace-based reconnect is retained
- shutdown coordinator
- analytics/feature flag configuration owner

Existing modules must be reconciled to approved contracts. MatchPlaceBootstrap must construct and start the complete dependency graph. Do not claim a module is integrated merely because a contract or design document exists.

## 4. Gate G3 — Client/shared experience

Required:
- client/shared Rojo mapping and source ownership;
- ClientBootstrap, ScreenRouter, SnapshotStore, IntentGateway and InputRouter;
- all 17 screens in Research/95;
- MatchIntent/MatchSnapshot protocol and server validation;
- mobile, gamepad and keyboard semantic input parity;
- HUD, objective board, inventory/crafting/shelter/threat/extraction/results/return UI;
- camera/audio/animation and reduced-effects behavior;
- captions, visual equivalents, text scaling, contrast, reduced motion and localization.

No client or shared source tree exists currently.

## 5. Gate G4 — Maps and content

Required for each map:
- authored ServerStorage/AfterlifeMaps model;
- required runtime folders/parts matching MapLoader;
- compiled manifest pinned to MapVersion;
- objective DAG and trusted interaction registry;
- resource nodes and region definitions;
- shelter zones, footprints and protected corridors;
- extraction markers and per-player escape path;
- threat ability/effect catalog and counterplay telegraphs;
- map lighting/audio/animation/UX assets;
- manifest validation and owner-approved numeric tuning.

Forgotten Valley and Hollow Forest YAML are design drafts only; runtimeReady=false.

## 6. Gate G5 — Persistence, transfer and result integrity

Required:
- acquisition-scoped profile lease token/generation;
- per-UserId FIFO queue across retries and cache publication;
- receipt/reward operation fingerprints;
- durable reward obligations independent of Player lifetime;
- immutable result + reward plan + per-player grant/return ledger;
- MatchBackend facade with one MatchRecordRepository writer;
- attempt-correlated TeleportInitFailed and monotonic arrivals;
- LaunchUnknown recovery and no blind full relaunch;
- pre-start roster-loss abort and durable return;
- one shutdown coordinator and bounded drain.

Current source does not satisfy these requirements.

## 7. Gate G6 — Platform production setup

Required:
- actual LobbyPlaceId and MatchPlaceId from Creator Hub;
- published places and correct universe linkage;
- production teleport/private-server settings;
- DataStore names, access and version/migration plan;
- reserved-server and teleport-data validation;
- server-only remote authority and experience security settings;
- production config with no zero sentinels or provisional values.

Current PlaceIds are zero sentinels and Config.Validate rejects startup.

## 8. Gate G7 — Monetization

Required:
- approved ProductKey/PassKey catalog;
- actual Creator Hub ProductIds/PassIds and prices;
- immutable grant definition and catalog versions;
- one ProcessReceipt/BindReceiptHandler routing design;
- PurchaseId + payload fingerprint ledger;
- receipt retry/reconciliation and support lookup;
- permanent Owned vs temporary Active pass trial semantics;
- product kill switch that disables prompts but preserves old receipt resolution;
- approved refund/revocation/compensation policy.

Current product/pass catalogs are empty. No product IDs or prices may be invented.

## 9. Gate G8 — Operations, safety and compliance

Required:
- analytics event schema and approved retention/access;
- feature flags and emergency authority;
- schema-compatible rollback manifest;
- support/refund and incident runbooks;
- privacy/data minimization review;
- Roblox Content Ratings Questionnaire based on final assets;
- TextChatService-only player chat and preset ping rules;
- native block/report controls;
- moderation, accessibility and content safety sign-off.

Designs exist; no operational tooling is implemented.

## 10. Gate G9 — Human playtest entry

Human playtesting remains prohibited until every prior gate is complete and the owner explicitly authorizes the playtest.

Entry conditions:
- all gameplay/client/map systems are integrated;
- production places are configured and operational;
- persistence, transfer, result, reward and return obligations are recoverable;
- monetization catalog and receipt handling are live and operational;
- support/refund and incident procedures are ready;
- content maturity and privacy compliance are complete;
- no unresolved critical data-integrity or security blockers remain;
- V1 is fully functional, operational and monetized.

No human playtesting or testing is performed under the current instruction.

## 11. Ordered continuation queue

1. Owner decision/approval register for G1; no clarification is requested in this document.
2. Complete P0 persistence and transfer contract reconciliation.
3. Complete MatchPlace composition, pre-start abort and result/return contracts.
4. Complete gameplay transaction and trusted interaction contracts.
5. Complete Combat/Threat/individual escape and MapHazardService contracts.
6. Complete map manifest/content/asset specifications and numeric approval.
7. Complete client screen/input/accessibility specifications.
8. Complete monetization, analytics, privacy, safety and operations readiness.
9. Continue competitor creator/store evidence sampling.
10. Only after explicit authorization, begin implementation in dependency order.
11. No testing/playtesting before the owner's stated V1 threshold and authorization.

## 12. Current status truth

- G0 complete.
- G1 partially drafted; owner approvals and numeric values remain.
- G2, G3, G4, G5, G6, G7 not complete.
- G8 design drafted but not operational.
- G9 blocked.

No implementation, testing, Studio/runtime execution, publishing, deployment or human playtesting occurred.

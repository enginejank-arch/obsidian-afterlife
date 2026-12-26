# AFTERLIFE V1 Requirement-to-Source Traceability Matrix

Date: 2026-12-26
Wave: 52
Status: Static traceability artifact; not runtime evidence
Companion review: `04 - Research/69 - V1 Traceability, Coverage, and Evidence Matrix Review.md`

## 1. How to read this matrix

- **Present** means a source file exists, not that the capability is complete.
- **Partial** means only a portion of the requirement is represented.
- **Not integrated** means modules exist but are not composed into the intended runtime.
- **Provisional** means a source value exists without owner approval.
- **Designed** means the vault contains a contract or architecture proposal.
- **Blocked** means a required decision, asset, integration, configuration, or evidence is absent.
- All OWNER decisions remain Unresolved unless the owner explicitly approves them.
- Source SHAs and responsibilities are recorded in Wave 52 Research 69.
- No testing or implementation was performed.

## 2. Owner decision to source/contract matrix

| Owner ID | Decision domain | Primary source modules | Related vault artifacts | Client/content/operations surface | Current traceability status | Next dependency |
|---|---|---|---|---|---|---|
| OWNER-001 | Canonical roster size | MultiplayerConfig, LobbyPolicy, LobbyService, MatchBackend, MatchArrivalService, RoleService, ObjectiveService | Research 67, 68; MatchPlace composition contract; V1 integration contract | Lobby capacity UI, map capacity manifests, matchmaking | Provisional 8–12 source values; legacy 5–9 conflict remains unresolved | Owner selects canonical range; propagate policy version |
| OWNER-002 | Threat assignment/fallback | RoleService, RoleHistoryStore, MatchService, MatchRuntimeService | Research 57, 62, 66, 67; role/disconnect contract | Threat reveal, role HUD, AI fallback interface, map controllers | Human Threat path present; AI fallback unresolved; MatchPlace composition incomplete | Approve Threat availability/fallback policy |
| OWNER-003 | Party continuity | LobbyService, MatchCoordinator, MatchBackend, MatchArrivalService | Research 61, 67; lobby-to-match contract | Party UI, return routing, reconnect | Basic roster/transfer identity present; party continuity policy absent | Decide party guarantees and failure behavior |
| OWNER-004 | Empty lobby/host lifecycle | LobbyService, MatchCoordinator, MatchBackend | Research 67; lobby contract | Lobby roster/host UI | Existing empty Open closes; empty Transferring retained; behavior not owner-approved | Approve lifecycle and host semantics |
| OWNER-005 | Closed lobby retention | LobbyService (in-memory), MatchBackend (durable transfer) | Research 67, 68; durable record contract | Support/diagnostic history, retention policy | No durable closed-lobby history or approved retention horizon | Decide whether durable history exists and retention |
| OWNER-006 | Readiness/start authorization | MultiplayerConfig, LobbyPolicy, LobbyService, WaitingRoomServer, MatchCoordinator | Research 67; lobby-to-match contract | Ready controls, countdown, start-lock feedback | AllReady is provisional/injected; readiness server authority present | Approve readiness and start-lock policy |
| OWNER-007 | Missing arrival/partial roster | MatchBackend, MatchCoordinator, MatchArrivalService, MatchRuntimeService | Research 50, 61, 65, 66, 67; transfer contract | Waiting/failed-arrival/retry/cancel states | Durable roster and admission barriers present; final disposition unresolved | Approve quorum, wait, retry, replacement, cancellation |
| OWNER-008 | Disconnect by role/phase | MatchService, MatchRuntimeService, ObjectiveService, RoleService | Research 53, 66, 67; ParticipantState/DisconnectPolicy contract | Disconnect notice, pause/AI takeover/replacement/results | DisconnectPolicy is injected requirement; canonical participant policy absent | Approve phase/role policy and compose participant authority |
| OWNER-009 | Rejoin/grace | MatchArrivalService, MatchBackend, PlayerProfileSessionService, MatchRuntimeService | Research 53, 61, 67; admission contract | Rejoin UI, identity verification, role restoration | No complete rejoin state/contract in source inventory | Approve rejoin eligibility/window and design admission transition |
| OWNER-010 | Match cancellation/compensation | MatchService, MatchBackend, MatchCoordinator, RewardService, PlayerDataService | Research 56, 61, 65, 67; settlement contract | Cancellation/results/support/refund status | Terminal concepts partial; compensation policy absent | Approve cancellation authority and compensation rules |
| OWNER-011 | Canonical phase/terminal vocabulary | MatchService, MatchRuntimeService, MatchBackend, LobbyService | Research 61, 66, 67; journey and composition contracts | Journey state projection, HUD phase | Subsystem-local states exist; cross-system canonical model unresolved | Approve state ownership and correlated journey projection |
| OWNER-012 | Return destination | MatchService, MatchBackend, MatchArrivalService, PlayerProfileSessionService | Research 61, 67; return journey contract | Results, return/loading screens, party continuity | Return routing not fully represented in source inventory | Approve destination by terminal reason |
| OWNER-013 | Map roster capacity | MultiplayerConfig, LobbyPolicy, MapLoader, RoleService, ObjectiveService | Research 51, 62, 67; map manifest contract | Map spawn/role/objective capacity metadata | Map IDs exist; assets/manifests absent; roster conflict remains | Approve per-map capacity and roster policy |
| OWNER-014 | Forgotten Valley objective/outcome | MapLoader, ObjectiveService, MatchService, RoleService | Research 57, 62, 66, 67; Map Objective/Escape contract | Disaster Controller, map manifest, evacuation/escape UI | Map identity only; actual assets, graph, controller, outcomes absent | Approve objective chain, threat abilities, escape threshold |
| OWNER-015 | Hollow Forest objective/outcome | MapLoader, ObjectiveService, MatchService, RoleService | Research 57, 62, 66, 67; Map Objective/Escape contract | Warden, research facility, map manifest, escape UI | Map identity only; actual assets, graph, controller, outcomes absent | Approve objective chain, threat abilities, escape threshold |
| OWNER-016 | Per-player escape/aggregate victory | ObjectiveService, MatchService, RewardService | Research 62, 66, 67; EscapeSession/OutcomePolicy contract | Individual escape status, team outcome/results | Global FinalEscapeComplete signal is insufficient for per-player outcome | Approve aggregate policy; design verified per-player evidence |
| OWNER-017 | Objective failure/recovery | ObjectiveService, MapLoader, MatchService | Research 51, 62, 67; Objective graph contract | Alternate objective, blocked objective, failure feedback | Graph exists; complete failure strategy/reachability proof absent | Define required-node failure policy per manifest |
| OWNER-018 | Blackout/day-night | MatchService, ObjectiveService, MapLoader | Research 57, 62, 67; map phase policy contract | Lighting/audio/accessibility/phase HUD | No approved schedule/effects or complete map content | Approve V1 inclusion and phase semantics |
| OWNER-019 | AI Threat fallback | RoleService, MatchRuntimeService, MatchService | Research 57, 62, 67; ThreatController contract | AI controller and role-state presentation | Interface can be designed; AI implementation absent | Resolve OWNER-002/008 and approve AI scope |
| OWNER-020 | Profile/receipt ownership | PlayerDataService, PlayerProfileSessionService, MonetizationService, both bootstraps | Research 49, 52, 65, 68; durable record contract | Purchase state, loading/lease status, support | Durable profile and receipt path present; cross-place lifecycle needs composition evidence | Approve ownership boundaries and release sequencing |
| OWNER-021 | Settlement authority | MatchService, RewardService, PlayerDataService, RoleHistoryStore | Research 59, 63, 65, 68; settlement contract | Results/rewards/progression status | Reward orchestration exists; immutable settlement intent and full integration absent | Approve settlement authority and durable intent |
| OWNER-022 | RewardPolicy/progression | RewardService, PlayerDataService | Research 59, 63, 67; progression/reward contract | XP/level/achievement/currency UI | RewardPolicy missing; XP-to-level and progression event pipeline incomplete | Approve formulas/curves and versioned progression catalog |
| OWNER-023 | Role-history finalization | RoleService, RoleHistoryStore, MatchService | Research 57, 66, 67; role history contract | Threat fairness/support explanation | Assignment/finalization primitives present; abnormal termination policy unresolved | Approve which terminal categories count |
| OWNER-024 | Monetization scope/catalog | MonetizationService, MonetizationCatalog, PlayerDataService | Research 52, 65, 67; monetization contract | Storefront, entitlement, support | Receipt service present; catalog intentionally empty | Approve SKU categories/benefits and policy review |
| OWNER-025 | Product IDs/prices/benefits | MonetizationCatalog, MonetizationService | Research 52, 67; catalog contract | Published Creator Hub configuration, storefront | No real product IDs/prices/benefits; must not fabricate | Owner supplies published catalog details |
| OWNER-026 | Paid-power/fairness boundary | MonetizationService, RoleService, MatchService, RewardService | Research 52, 60, 63, 67; security/economy contracts | SKU disclosures, competitive fairness | Server-side checks exist; product fairness policy unresolved | Approve permitted benefit classes |
| OWNER-027 | Shutdown deadline/undelivered work | WaitingRoomBootstrap, MatchPlaceBootstrap, service lifecycle owners | Research 55, 65, 66, 67; lifecycle/teardown contract | Shutdown report, pending work inventory | Shutdown paths exist; deadline and undelivered work policy unresolved | Approve bounded drain and reporting policy |
| OWNER-028 | Recovery/operator authority | MatchBackend, PlayerDataService, RoleHistoryStore, MonetizationService | Research 55, 64, 67, 68; operations/recovery contract | Operator case inbox, permission matrix, audit | Recovery design only; no complete operator workflow/authority | Approve actor roles and dual-control requirements |
| OWNER-029 | Alerts/retention | All durable owners and operations projection | Research 55, 64, 68; observability contract | Alert dashboard, privacy/retention policy | Correlation design exists; thresholds/retention absent | Approve severity, age, alert recipients, retention |
| OWNER-030 | Support/refunds/reconciliation | MonetizationService, PlayerDataService, MatchBackend | Research 55, 64, 67; support/receipt contract | Support intake, purchase lookup, case status | No support/refund workflow; receipt source can be inspected by owner service | Approve support process and permitted actions |
| OWNER-031 | Production config/access | MultiplayerConfig, both bootstraps, MatchBackend, PlayerDataService | Research 56, 65, 67; release/config contract | Creator Hub, place IDs, permissions, environment | Place IDs zero; production environment evidence absent | Owner supplies/verifies environment and access evidence |
| OWNER-032 | V1 acceptance/playtest gate | All source modules and all release evidence owners | Research 56, 65, 67, 69; V1 release gate contract | Release evidence dashboard and explicit authorization | Not release accepted; human playtesting not authorized | Complete all mandatory gates; separate owner authorization |

## 3. Release gate to evidence matrix

| Gate | Required evidence | Primary source/design owners | Current state | Blocking gaps |
|---|---|---|---|---|
| G1 Product/policy closure | Approved roster, role, readiness, participant, map outcome, reward, monetization, support, retention, and operations policies | Owner docket; MultiplayerConfig; LobbyPolicy; MatchService; MapVoteService; contracts | Blocked / decisions unresolved | OWNER-001–032 clusters; no approved policy version set |
| G2 Durable multiplayer/profile integrity | Fenced profile leases, monotonic transfer, arrival authority, role history, replay-safe reward/receipt effects, recovery ownership | PlayerDataService; MatchBackend; MatchArrivalService; RoleHistoryStore; Wave 32–35/51 contracts | Partial source; recovery incomplete | Full fencing/reconciliation evidence; restart recovery/operator workflow |
| G3 MatchPlace integration architecture | Composition root, dependency order, readiness barriers, lifecycle generation, cleanup receipts, startup/teardown reports | MatchPlaceBootstrap; MatchRuntimeService; MatchService; MapLoader; ObjectiveService; RoleService; RewardService; Wave 49 | Not integrated | Gameplay service composition absent; required policies missing |
| G4 Map/gameplay content | Versioned map manifests, actual maps, spawns, objective graphs, trusted adapters, Threat abilities, resource/shelter loop, reachable outcomes | MapLoader; ObjectiveService; RoleService; Waves 40–45, 62 | Blocked | Assets and gameplay systems absent; map policies unresolved |
| G5 Complete client journey | Client controllers/views, remote contract, lobby and match HUD, role controls, objective feedback, results/rewards, reconnect/return | WaitingRoomServer (server adapter only); Waves 37, 44, 61 | Not present in reviewed source inventory | No tracked client UI/controller source or complete UI contract coverage |
| G6 Economy/monetization | Approved RewardPolicy, progression/level rules, receipt catalog with real IDs, entitlement, fairness and support | RewardService; PlayerDataService; MonetizationService; MonetizationCatalog; Waves 42, 46, 52 | Partial / inactive | RewardPolicy absent; catalog empty; no real product IDs/prices/benefits |
| G7 Production operations/recoverability | Production IDs/config, alerting, operator permissions, recovery cases, support/refunds, bounded shutdown, rollback | Both bootstraps; Waves 38, 47, 48, 51 | Designed/partial source | Zero PlaceIds; no complete operator/support/alert/production evidence |
| G8 Owner release acceptance | Evidence per gates G1–G7, monetized V1 operational evidence, explicit owner approval, separate playtesting authorization | Project owner; release contract; dashboard | Not accepted | Mandatory gates not met; no authorization to playtest |

## 4. Source module coverage matrix

| Module | Domain authority / role | Requirement links | Current state | Contract / follow-up |
|---|---|---|---|---|
| MultiplayerConfig | Central configuration and startup guards | OWNER-001, 006, 013, 031 | Present; provisional values and zero PlaceIds | Policy versioning and production config contract |
| LobbyPolicy | Pure lobby validation | OWNER-001, 006 | Present; 8–12 constants | Resolve canonical roster/readiness |
| LobbyService | Live in-memory lobby authority | OWNER-003–006, 011, 012 | Present; no durable lobby history | Preserve current behavior pending approval |
| MapVoteService | Server map voting/tie resolution | OWNER-006, 013–015 | Present; map IDs only | Owner-approved tie/no-vote policy and map catalog |
| MatchBackend | Durable transfer authority | OWNER-003, 007, 010, 012, 020, 027–031 | Present; restart/operator recovery incomplete | Transfer monotonicity and durable record contract |
| MatchCoordinator | Lobby-to-transfer orchestration | OWNER-003–007, 010–012 | Present; orchestration only | Journey/transfer ownership contract |
| WaitingRoomServer | Client remote adapter | OWNER-006, 011, 012, 031 | Present; no client presentation layer | Remote protocol and HUD blueprint |
| MatchArrivalService | Destination admission authority | OWNER-007–009, 020 | Present; rejoin policy unresolved | Admission/rejoin policy contract |
| RoleHistoryStore | Durable Threat fairness history | OWNER-002, 019, 023 | Present; terminal semantics unresolved | Finalization policy and fencing |
| RoleService | Role assignment | OWNER-001–002, 008, 013, 019, 023 | Present; human Threat path | Map-specific Threat controller design |
| MapLoader | Map template loading/validation | OWNER-013–019 | Present; actual assets absent | Versioned manifest/content validation |
| MatchService | Match phase/outcome authority | OWNER-008, 010–019, 021–023 | Present; required policy inputs unresolved | Canonical phase, EscapeSession, OutcomePolicy |
| MatchRuntimeService | Roster/profile readiness and start orchestration | OWNER-002, 007–012, 019–021, 027 | Present; not composed by bootstrap | Wave 49 composition/lifecycle contract |
| ObjectiveService | Objective runtime/progress authority | OWNER-014–018, 021–022 | Present; trusted adapters and per-player escape absent | Objective/escape contract |
| PlayerDataService | Profile/economy/receipt durable aggregate | OWNER-020–026, 028–030 | Present; lease/ledger hardening and policy dependencies | Wave 32, 42, 51 contracts |
| PlayerProfileSessionService | Profile lease lifecycle coordination | OWNER-007–009, 020, 027 | Present; cross-place lifecycle needs evidence | Profile ownership/lifecycle contract |
| RewardService | Per-player match reward orchestration | OWNER-010, 016, 021–026 | Present; RewardPolicy absent | Settlement and progression contract |
| MonetizationService | Receipt callback and entitlement checks | OWNER-020, 024–026, 030 | Present; catalog empty | Receipt reconciliation/support contract |
| MonetizationCatalog | Server SKU catalog | OWNER-024–026 | Present but intentionally empty | Owner-supplied real catalog |
| WaitingRoomBootstrap | Lobby composition and shutdown | OWNER-020, 027, 031 | Present | Bounded shutdown and config evidence |
| MatchPlaceBootstrap | MatchPlace composition and shutdown | OWNER-007–012, 020–023, 027, 031 | Present; gameplay services not composed | Wave 49 dependency composition |
| default.project.json | Lobby Rojo mapping | OWNER-031 | Present | Production provenance/config |
| match.project.json | Match Rojo mapping | OWNER-031 | Present | Production provenance/config |

## 5. Vault contract coverage by domain

| Domain | Principal vault documents | Coverage note |
|---|---|---|
| Profile and persistence | Research 49, 65, 68; PlayerDataService lease contract; Durable Record contract | Lease, ownership, fencing and reconciliation designed; not operationally proven |
| Transfer and admission | Research 50, 61, 65, 66; Transfer Attempt Ownership contract | Durable handoff modeled; process restart recovery and owner policies remain open |
| Lobby and matchmaking | Wave 31 lobby contract; Research 61, 67 | Live lobby lifecycle documented; retention and policy approvals open |
| Roles and Threat fairness | Research 57, 62, 66; role history contract | Assignment architecture exists; fallback/finalization policies open |
| Match runtime and lifecycle | Research 61, 66; MatchPlace Composition contract | Dependency order/readiness/cleanup designed; not integrated |
| Objectives and maps | Research 51, 62; Objective/Map Content contract; Map Objective/Escape contract | Graph/manifest/escape design; no real assets or trusted adapters |
| Participant/disconnect | Research 53; ParticipantState/DisconnectPolicy contract | Canonical state/policy remains unresolved |
| Security/remotes | Research 60; Remote Authorization contract; Research 54 | Server-side adapter exists; full client protocol/surfaces absent |
| Inventory/resources/crafting/shelter | Research 58; Survivor Inventory/Resource/Crafting/Shelter contract | Design domain; source modules absent |
| Progression/rewards | Research 59, 63; Progression/Reward contracts | Service primitive exists; policy and complete progression pipeline absent |
| Monetization | Research 52, 67; Monetization Catalog/Receipt contract | Receipt service present; sellable catalog absent |
| Operations/support | Research 55, 64; Production Operations/Recovery contract | Architecture only; operator and support execution absent |
| V1 readiness | Research 56, 65, 69; V1 Release Gate contract | Eight gates defined; none are accepted as a complete V1 |
| Policy decisions | Research 67; Owner Decision/Policy Versioning contract | 32 decisions docketed; none approved by this work |

## 6. Missing artifact register

| Artifact ID | Missing/unfinished artifact | Why it matters | Depends on | Design status |
|---|---|---|---|---|
| GAP-001 | MatchPlace composition dependency manifest | Gameplay modules are not composed into the runtime | OWNER-008, 011, 020–023, 027 | Wave 49 blueprint exists; source integration absent |
| GAP-002 | ParticipantStateService / DisconnectPolicy specification | Disconnect/rejoin/cancellation semantics lack one authority | OWNER-007–010 | Partial design in Research 53 |
| GAP-003 | Versioned MapContentManifest instances | Map IDs do not prove content completeness | OWNER-013–019 | Schema design exists; instances/assets absent |
| GAP-004 | Trusted map interaction adapters | Client/world input must not directly authorize objective progress | OWNER-014–017 | Interface/design gap |
| GAP-005 | EscapeSession and per-player verified escape ledger | Global completion flag cannot support individual escape attribution | OWNER-016 | Design-only |
| GAP-006 | Map-owned OutcomePolicy | Terminal result must follow approved map rules | OWNER-014–018 | Design-only |
| GAP-007 | Disaster Controller and Warden ability specifications | Map Threat roles have no complete playable controller system | OWNER-002, 014, 015, 019 | Design incomplete |
| GAP-008 | Inventory/resource/crafting/shelter service contracts and source modules | Survivor loop not complete | OWNER-014, 015, 022 | Design-only |
| GAP-009 | MatchSettlementManifest and settlement coordinator | No immutable durable terminal intent and effect reconciliation | OWNER-020–023 | Design-only |
| GAP-010 | ProgressionService/AchievementService and event contract | XP/Level/achievements lack complete authority | OWNER-021, 022 | Design-only |
| GAP-011 | RewardPolicy versioned data | RewardService constructor cannot be fully configured | OWNER-022 | Missing owner policy |
| GAP-012 | Monetization catalog entries and entitlement benefits | No active sellable products | OWNER-024–026 | Catalog intentionally empty |
| GAP-013 | Client UI/controller source and remote schema catalog | No complete player-facing experience | OWNER-006, 011, 012, 014–016, 024–026 | Not present in reviewed inventory |
| GAP-014 | Return/rejoin journey orchestration | End-to-end player journey is incomplete | OWNER-003, 008–012 | Design-only |
| GAP-015 | Durable recovery case index and operator tooling | Restart/incident recovery lacks operator execution path | OWNER-007, 010, 020, 027–030 | Design-only |
| GAP-016 | Support/refund workflow | Monetization lacks customer reconciliation workflow | OWNER-024, 025, 030 | Design-only |
| GAP-017 | Production place/configuration evidence | PlaceIds remain zero sentinels | OWNER-031 | Owner-supplied evidence required |
| GAP-018 | Approved retention/compaction policy | Replay protection and privacy retention cannot be configured | OWNER-005, 029 | Unresolved |
| GAP-019 | Shutdown drain/report policy | Cleanup and queued work disposition unresolved | OWNER-027 | Design-only |
| GAP-020 | V1 evidence index and owner acceptance record | Completion cannot be claimed without gate evidence | OWNER-032 | Design-only |

## 7. Deferred ideas backlog

- Obsidian dataview query grouping every OWNER ID by source module, release gate, and contract.
- Generated Mermaid dependency graphs for each domain and each map.
- Source module cards with exact constructor dependencies and cleanup ownership.
- Contract-to-remote schema code generation after client architecture is approved.
- Static map authoring linter specification and per-map manifest diff.
- Match settlement reconciliation viewer.
- Role fairness history explanation tool.
- Product catalog and entitlement audit view.
- Client HUD accessibility and mobile safe-area design system.
- Localization key inventory and fallback policy.
- Performance budget per device class/map phase.
- Release provenance index mapping Git SHAs, Rojo mappings, Creator Hub configuration, and accepted evidence.
- Policy drift detector comparing source defaults with immutable owner-approved policy versions.

## 8. Explicit non-actions

No game source or client code changed. No tests, Studio sessions, simulations, visual validation, publishing, deployment, monetization configuration, or playtesting occurred. No owner decision was approved. This matrix is a static design and evidence map only.

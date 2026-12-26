# Wave 53 — Client Surface and Remote Traceability Matrix

Date: 2026-12-26
Status: Proposed traceability artifact; source-observed facts separated from design-only targets
Related: [[Client Journey, Remote Protocol, and HUD Surface Coverage Blueprint]], [[V1 Requirement-to-Source Traceability Matrix]], [[AFTERLIFE Client Protocol and Presentation Contract]], [[AFTERLIFE Security and Remote Authorization Contract]]

## 1. Status vocabulary

- **Observed:** exact source behavior found in reviewed source.
- **Partial:** a server-side primitive exists but end-to-end journey is incomplete.
- **Design-only:** contract or blueprint exists; source implementation not evidenced.
- **Blocked:** missing owner policy, runtime integration, content, platform configuration, or upstream authority.
- **Deferred:** not required to claim initial V1 unless owner scope says otherwise; no approval implied.

## 2. Source-observed lobby remote matrix

Source: `src/server/Services/WaitingRoomServer.lua`, SHA `1d7f082c91527968638430ca6315ddcc763b6c0d`.

| Remote | Action/event | Required payload fields | Server authority | Existing guard | Result projection | Surface |
|---|---|---|---|---|---|---|
| LobbyRequest | CreateLobby | Action, Settings | LobbyService | Player/profile/schema/rate | Success, Snapshot, Reason | Create sheet |
| LobbyRequest | JoinLobby | Action, LobbyId | LobbyService | LobbyId string ≤48; profile/schema/rate | Success, Snapshot, Reason | Browser/list |
| LobbyRequest | JoinPrivateLobby | Action, LobbyId | LobbyService | LobbyId string ≤48; service invite checks | Success, Snapshot, Reason | Invite accept |
| LobbyRequest | LeaveLobby | Action | LobbyService | Player/profile/schema/rate | Success, Snapshot, Reason | Lobby room |
| LobbyRequest | UpdateLobbySettings | Action, Settings | LobbyService | Exact top-level keys; service validation | Success, Snapshot, Reason | Host settings |
| LobbyRequest | SetReady | Action, Ready | LobbyService | Exact top-level keys; service validation | Success, Snapshot, Reason | Roster/ready |
| LobbyRequest | GrantPrivateInvite | Action, TargetUserId | LobbyService + Players | Positive integer; online target; host/service checks | Success, Snapshot, Reason | Invite panel |
| LobbyRequest | StartMapVote | Action, VoteDurationSeconds | MapVoteService | Lobby membership; host check; rate | Success, Snapshot, Reason | Vote start |
| LobbyRequest | CastMapVote | Action, MapId | MapVoteService | Lobby membership; service validation | Success, Snapshot, Reason | Vote candidate |
| LobbyRequest | GetMapVote | Action | MapVoteService | Lobby membership | Success, Snapshot, Reason | Vote status |
| LobbyRequest | GetPublicLobbies | Action | LobbyService | Profile/schema/rate | Success, Snapshot, Reason | Lobby browser |
| LobbyRequest | GetLobbySnapshot | Action, LobbyId | LobbyService | LobbyId string ≤48; private/public visibility | Success, Snapshot, Reason | Room resync |
| LobbyRequest | StartLobby | Action | LobbyService + MatchCoordinator | Membership/host in owning service; start token | Success/Snapshot/Reason; pending reasons may accompany Success=true | Start overlay |
| LobbyRequest | CancelStart | Action, ExpectedRevision | LobbyService | Positive integer revision; service ownership | Success, Snapshot, Reason | Cancel start |

Adapter-level common guards:
- Player must be a connected Player instance.
- Profile must be loaded.
- Request must be a table with string Action.
- Action must be allowlisted and top-level keys exact.
- Per-action token-bucket rate limit must permit the request.
- Unknown internal reason values are mapped to `InternalError`.
- The adapter's response does not include RequestId, ProtocolVersion, OperationId, or a standalone revision field.

Notification:
- `LobbyNotification` fires `{Type = changeType, Snapshot = snapshot}` to members found by UserId in the current server.
- No EventId, ProtocolVersion, revision envelope, replay buffer, or client acknowledgement is added by this adapter.
- Notifications are emitted from a deferred task; do not assume a notification is an exactly-once durable event.

## 3. Target screen-to-authority matrix

| Screen/surface | Required projection | Primary authority | Input intent | Blocking dependency | Current coverage |
|---|---|---|---|---|---|
| Boot/loading | Service/profile readiness | Bootstrap + profile session | None / safe retry | Full client bootstrap | Design-only |
| Lobby browser | Public lobby cards | LobbyService | GetPublicLobbies, JoinLobby | Client UI | Server request partial |
| Create lobby | Approved settings and validation | LobbyService + LobbyPolicy | CreateLobby | Owner settings decisions | Server request partial |
| Lobby room | Roster, host, privacy, ready, revision | LobbyService | LeaveLobby, UpdateLobbySettings, SetReady | Client UI and snapshot semantics | Server partial |
| Invite panel | Invite target/status | LobbyService | GrantPrivateInvite, JoinPrivateLobby | Incoming invite delivery/projection | Partial |
| Map vote | Candidate list, tally/result state | MapVoteService | StartMapVote, CastMapVote, GetMapVote | Map catalog/content and finalization policy | Server partial |
| Start/transfer | Lock/pending/travel/admission | MatchCoordinator + MatchBackend + MatchArrivalService | StartLobby, CancelStart | Restart-safe recovery, client transition | Partial |
| Match loading | Admission/roster/profile barrier | MatchRuntimeService | None | MatchPlace composition | Blocked |
| Role reveal | Role and briefing | RoleService / MatchService | None | Match runtime and role UI | Blocked |
| Shared HUD | Phase/time/participants | MatchService | Settings/local preferences | Integrated runtime and projection | Blocked |
| Survivor HUD | Objective/inventory/resource/shelter/escape | Domain services | Trusted intent requests | Gameplay systems and map adapters | Blocked |
| Threat HUD | Ability/cooldown/target/effect | Threat controller | Ability intent | Warden/Disaster systems and policy | Blocked |
| Results | Terminal outcome and contribution | Outcome + settlement authority | None | Outcome policy and settlement manifest | Blocked |
| Progression | XP/level/achievement/currency | Progression + PlayerDataService | None / claim only if designed | RewardPolicy and event pipeline | Blocked |
| Shop | Catalog/owned/pending receipt | MonetizationService + platform | Purchase prompt | Real catalog/product IDs/benefit policy | Blocked |
| Reconnect | Current participant/match/transfer state | Participant/transfer/profile recovery | Rejoin/leave intent | DisconnectPolicy and durable recovery | Blocked |
| Return | Safe next-session state | Match lifecycle + lobby services | Return/create/join | Return orchestration | Design-only |

## 4. Release gate linkage

| Gate | Client/remote evidence needed | Current disposition |
|---|---|---|
| G1 Product/policy closure | Approved screen copy, actions, policy-driven visibility, unresolved decisions closed | Blocked by owner decisions |
| G2 Durable multiplayer/profile integrity | Reconnect/resync projections, transfer status, no stale client authority | Partial server foundation; recovery gaps remain |
| G3 MatchPlace integration | Admission/role/phase projections and complete startup barrier | Blocked; gameplay composition absent |
| G4 Map/gameplay content | Trusted interaction feedback, objective/escape HUD, map-specific controls | Blocked; content/adapters absent |
| G5 Complete client journey | Tracked client controllers/views for J00–J19 and all critical error states | Not present in reviewed source inventory |
| G6 Economy/monetization | Settlement status, progression display, catalog and receipt reconciliation UI | Blocked; policy/catalog absent |
| G7 Production operations/recoverability | Client-safe incident states, resync, support identifiers without secrets | Partial design; operator workflow incomplete |
| G8 Owner release acceptance | Evidence index, operational readiness and separate playtest authorization | Not accepted |

## 5. Contract gaps introduced by source comparison

| Gap ID | Gap | Source fact | Required design resolution |
|---|---|---|---|
| UI-001 | No tracked client implementation | README lists server-only mappings; client search yielded no matches | Define and later author client package/screens under explicit authorization |
| UI-002 | Protocol envelope mismatch | Existing wire response lacks ProtocolVersion/RequestId; notification lacks EventId | Version and migrate deliberately; never pretend fields exist |
| UI-003 | Snapshot ordering undefined at adapter boundary | Adapter forwards snapshots without explicit envelope revision | Define revision ownership and stale-snapshot rules per aggregate |
| UI-004 | Notification recovery undefined | RemoteEvent fire has no replay/ack mechanism in adapter | Define snapshot resync path and reconnect bootstrap |
| UI-005 | Incoming invitation presentation absent | GrantPrivateInvite exists; no matching invite consumer/event found | Specify invite delivery, expiry, privacy and accept/decline UX |
| UI-006 | Transfer client state absent | Server returns pending states; client transition not found | Define durable transfer status projection and bounded UI pending states |
| UI-007 | Match HUD data contracts incomplete | Match modules exist but runtime is not composed | Define projections only after authority graph is integrated |
| UI-008 | Objective feedback absent | ObjectiveService exists without trusted map adapters | Define intent/result UX and per-player escape evidence |
| UI-009 | Results/settlement pending semantics absent | RewardService exists; durable settlement manifest absent | Separate terminal result from durable grant status |
| UI-010 | Shop presentation cannot be truthful yet | MonetizationCatalog empty | Keep shop unavailable/hidden until real approved catalog and platform IDs |
| UI-011 | Rejoin presentation policy unresolved | Disconnect/rejoin owner decisions open | Preserve explicit pending/expired/terminal states; no invented grace period |
| UI-012 | Accessibility/localization evidence absent | No client package found | Maintain required design constraints and later artifact traceability |

## 6. Security and abuse traceability

| Surface | Mandatory server predicate | Client prohibition |
|---|---|---|
| Lobby membership | Player identity, capacity, privacy, host, state | Never locally add/remove members |
| Ready/start | Current membership, host/readiness, revision, start token | Never infer start success from click |
| Vote | Current lobby, candidate allowlist, vote state/deadline | Never choose winner or finalize |
| Transfer | Durable transfer/roster/arrival authority | Never trust TeleportData as proof |
| Objectives | Role/phase, trusted interaction, spatial evidence, idempotency | Never send completion/progress grant |
| Inventory/crafting | Catalog, stock, capacity, recipe, transaction owner | Never author inventory contents/costs |
| Threat abilities | Role, phase, cooldown, cost, range, target, effect owner | Never apply effect locally as authoritative |
| Rewards | Terminal facts, immutable reward manifest, current profile lease | Never grant currency/XP locally |
| Purchase | Platform receipt, catalog revision, durable receipt ledger | Never treat prompt completion as fulfillment |
| Operator/support | Restricted server-side authority and audit | No public client remote |

## 7. Open owner inputs (do not auto-resolve)

- Lobby capacity/readiness/privacy and map-vote/no-vote behavior.
- Empty/closed lobby retention and shutdown semantics.
- Disconnect/rejoin and participant terminal state.
- Map win conditions, escape attribution, Threat fallback and ability scope.
- Reward formulas, progression, achievement and settlement retention.
- Product SKUs, price points, entitlements, refund/support policy.
- Privacy/telemetry retention and production operational thresholds.
- Place IDs and release acceptance.

## 8. Deferred design backlog

- Protocol version migration and compatibility matrix.
- Full schema catalogue for every future gameplay remote.
- Screen wireframe pack and navigation graph.
- Event-to-screen mapping for all MatchService phases.
- Invite delivery/expiry lifecycle.
- Client resync and reconnect sequence diagram.
- Role-specific HUD layouts and map-specific interaction prompt catalog.
- Settlement and purchase reconciliation surfaces.
- Accessibility audit matrix, localization string registry and safe-area reference sheet.
- Performance budgets by device tier and screen family.

## 9. Explicit non-actions

No game source/client code, remote implementation, Rojo mapping, Studio asset, UI asset, product configuration, or platform setting changed. No tests, Studio, simulations, visual validation, publishing, deployment, monetization setup, or playtesting occurred. No owner decision was approved. All target protocol fields and screen surfaces are design-only.

# Ruined Season — Five-Map Social Lobby and Matchmaking Architecture

**Project:** Project 001 — Ruined Season  
**Document ID:** RS-LOBBY-MATCH-ARCH-001  
**Date:** 2026-12-27  
**Status:** Architecture specification — implementation handoff  
**Authority:** Obsidian vault is canonical. This document applies approved lobby, match, and five-map decisions; it does not certify runtime readiness.  
> **Identifier correction — 27 December 2026:** This architecture document was initially labeled “OD-067” as a design handoff. The owner-decision sequence now uses OD-067 for party-aware public matchmaking. This file is an architecture specification, not an owner decision; its canonical document identity is RS-LOBBY-MATCH-ARCH-001. The historical filename is retained for link compatibility.

**Related authority:** OD-060, OD-063 through OD-069; V1 Map Portfolio; LobbyService API Contract; Five-Map V1 Runtime Integration Requirements and Implementation Backlog; Implementation Traceability and Release Readiness Matrix.

## 1. Decision and intent

Ruined Season V1 uses one shared social-lobby system that can represent and route players to all five approved V1 map/threat experiences. The lobby is not a sixth gameplay map and does not load the five complete match environments into one place. It is a social staging space with five clearly identifiable destination presentations, party management, matchmaking, and return/rematch flows.

The lobby population and match population are separate limits:

- A social lobby is valid with **1–24 players**.
- A standard match contains **2–12 players**.
- A standard match has **exactly one human Threat Controller** and **1–11 Survivors**.
- A match cannot begin with fewer than one Survivor and one Threat Controller.
- A social lobby may contain multiple parties and players who are not entering the same match.
- A social lobby's 24 players must never be transferred wholesale as one match roster.

Matchmaking targets a full 12-player match with an approximately **30-second fill window**. If a valid 12-player roster is secured sooner, start immediately. At the end of the fill window, start with the available valid roster if it contains at least two eligible players and exactly one Threat Controller; otherwise do not launch an invalid match. This is the approved fill behavior, not permission to relax role validation.

The system must preserve party integrity. Do not silently split a party to fill a match. If a party cannot fit in the remaining match slots, keep it together for another compatible match or provide an explicit, visible choice; do not partially transfer it.

## 2. Five-map destination portfolio

The lobby must represent all five V1 map IDs, with the canonical map portfolio as the identity authority:

| Stable MapId | Display name | Pillar | Controller |
|---|---|---|---|
| `HollowForest` | The Hollow Forest | Monster survival | The Warden |
| `RookeryFairgrounds` | Rookery Fairgrounds | Monster survival | The Bellman |
| `AshglassFoundry` | Ashglass Foundry | Monster survival | The Breaker |
| `ForgottenValley` | The Forgotten Valley | Disaster survival | The Tempest |
| `CinderlineRidge` | Cinderline Ridge | Disaster survival | The Wildfire |

The three monster destinations and two disaster destinations must be visually grouped by pillar while remaining individually selectable and recognizable. Map IDs are stable machine identities. Display names, descriptions, art, and lore can evolve through approved content revisions without changing stable IDs.

The three additional map/threat concepts are working content identities in the canonical portfolio; their final narrative, visual assets, numerical tuning, and runtime readiness remain subject to their own gates. The lobby must not imply that a map is playable merely because its destination card or portal exists.

## 3. Social hub experience

### 3.1 Spatial composition

Use one compact, readable central gathering area with five destination presentations arranged around it. Recommended layout:

- **Central gathering plaza:** spawn, orientation, player presence, emotes/social interactions, party status.
- **Monster wing (three destinations):** Hollow Forest, Rookery Fairgrounds, Ashglass Foundry.
- **Disaster wing (two destinations):** Forgotten Valley, Cinderline Ridge.
- **Matchmaking console:** public queue, map preference/vote entry, role eligibility, queue status and cancellation.
- **Party console:** invite, join, leave, leader/host, party roster and readiness.
- **Match status / return point:** transfer state, match result, rematch/requeue and return to social hub.

The layout must remain legible on mobile, console/gamepad, and keyboard/mouse. The five map destinations should be reachable without traversing the full hub. Use a shared navigation panel or quick-access interaction as an equivalent to walking to a portal.

### 3.2 Destination presentation

Each destination card/portal must expose, when known and approved:

- Map display name and stable map identity (the latter may be debug-only).
- Pillar label: Monster Survival or Disaster Survival.
- Paired controller identity.
- Short map fantasy / survival problem.
- Availability state: available, in queue, temporarily unavailable, or not runtime-ready.
- Clear action to inspect, vote/prefer, or queue for the destination.

Do not display invented difficulty ratings, estimated win rates, population numbers, or content-completion percentages. Show unavailable maps as visible portfolio destinations with a truthful unavailable state rather than silently hiding them.

### 3.3 Shared hub population

The hub supports 1–24 connected members. A one-player hub is valid and must still provide orientation, party creation, map browsing and queue entry. Capacity applies to social membership, not match roster size. A hub at 24 members may contain several independent parties and ungrouped players.

The service must enforce capacity server-side. Client UI counts are informative only. A join racing with another join must not exceed 24. Rejected joins must return a stable reason and leave the existing roster unchanged.

## 4. Matchmaking and roster contract

### 4.1 Match roster

The standard V1 match roster is:

- Exactly one human Threat Controller.
- One to eleven Survivors.
- Two to twelve total participants.

No second controller, AI replacement, or alternate controller count is implied. A disconnected controller must not be silently replaced by AI. Disconnect and cancellation outcomes follow the separately approved match lifecycle policy.

### 4.2 Fill behavior

The matchmaking fill window is approximately 30 seconds.

1. A compatible queue cohort is formed from players/eligible intact parties. Players enter without a role choice or role ticket.
2. The server reserves the match context and selected map/pillar.
3. The queue attempts to fill to 12 total players.
4. If 12 eligible players are secured before the fill window expires, launch immediately.
5. If the window expires with fewer than 12, launch only if the roster is valid: exactly one Threat Controller and at least one Survivor, with no more than 11 Survivors.
6. If the roster is invalid or has fewer than two participants, do not launch. Keep eligible players queued or return them to the social hub under a clear state transition; never fabricate a missing role.

The timer is server-owned and monotonic. Client clocks do not determine launch. The fill window begins at a documented queue cohort start event and is not reset by individual UI refreshes. Reconnects, party changes, map preference changes, and late arrivals must use explicit queue-generation rules so stale timers cannot launch a newer cohort.

### 4.3 Party integrity

Party membership is an atomic matchmaking unit unless the user explicitly leaves or changes party before roster lock. The matchmaker must:

- Admit a party only when all members can fit.
- Keep party members together in the same match.
- Reject or defer a party that cannot fit remaining slots.
- Lock the chosen roster before transfer.
- Revalidate every member's connection, role eligibility, party generation and queue membership immediately before reservation/transfer.
- Never exceed 12 participants or exceed 11 Survivors.
- Provide a clear reason when a party is deferred or a queue cannot form a valid role composition.

The party maximum is not separately established by this document. It cannot exceed the 24-member social-lobby capacity, and it must be bounded by the 12-player match capacity for a single match cohort.

### 4.4 Server-assigned roles and fairness — OD-069

Players queue as participants and cannot choose, request, ticket, opt into, or opt out of Survivor or Threat Controller. Do not provide a role-selection UI, role-preference field, role ticket, or client-supplied role declaration in matchmaking requests or snapshots.

RoleService is the sole authority for assigning exactly one human Threat Controller. Every other participant in the frozen match roster is assigned Survivor. Matchmaking may request or consume the authoritative assignment but must not implement an independent role-selection or fairness algorithm. A party leader cannot select roles for party members, and a party remains an indivisible Survivor group under OD-067.

The assigned role may be shown to a player only after the server commits the assignment; this is read-only presentation. The frozen match context and destination admission must validate the same server-authored assignment. Client claims never establish role.

If RoleService cannot produce exactly one valid Threat Controller and at least one Survivor, the match is invalid and must not launch. Continue/re-evaluate within the approved queue lifecycle or fail closed; never fabricate a missing role. Detailed role eligibility, fairness-history weighting, repeat-role avoidance and assignment algorithm remain owned by RoleService and its separately approved policy. Do not invent new numeric weights or eligibility exceptions.

### 4.5 Map selection and queue compatibility

All five stable MapIds must be recognized by the lobby's destination catalog and map-vote/preference interface. Map selection must be validated against the same authoritative catalog used by match admission, MapLoader, ObjectiveService and role/controller context.

The public queue may use a five-map vote or preference model, but the existing vault reconciliation lists unresolved voting details: vote duration, eligible voters, tie-break, no-vote behavior, rejoin retention, and public/private/between-match contexts. OD-067 does not invent those policies. The implementation must expose the required contexts and revision-safe vote lifecycle, then use only owner-approved tie/no-vote/readiness rules.

A selected MapId is not sufficient to launch. The server must confirm the map is enabled and has a validated runtime manifest/template, paired controller definition, and compatible match configuration. If a selected map is not runtime-ready, fail closed with a stable unavailable reason; do not silently substitute a different map.

## 5. Party and social-lobby lifecycle

Required user flows:

1. **Solo arrival:** player enters an open social lobby; one-member lobby is valid. A solo queues as an unassigned participant, not as a requested Survivor or Threat Controller.
2. **Create party/lobby:** player creates a public or private social group within the 24-member capacity.
3. **Invite/join:** invited users join after server-side privacy, capacity and membership checks.
4. **Discover:** player inspects all five destinations and current truthful availability.
5. **Queue:** party leader or authorized member initiates the approved queue flow; all party members receive the same queue state. No member chooses or requests a match role.
6. **Fill:** server forms a valid roster within the 30-second target window.
7. **Roster lock:** server freezes the selected participants, party units, roles, map and versioned match context.
8. **Transfer:** trusted backend prepares the match and moves only the frozen roster.
9. **Match:** match runtime validates the same roster, MapId, controller mode and pinned content versions.
10. **Results:** each participant receives an authoritative result.
11. **Return/rematch:** players return to the social hub; parties may remain together and requeue without requiring a new invite.

The lobby remains a social environment, not a mandatory pre-match tutorial. A player must be able to inspect the five maps and manage a party without entering a queue.

## 6. Service boundaries

| Component | Owns | Must not own |
|---|---|---|
| LobbyService | Social lobby membership, host, privacy, capacity, readiness, revision and lifecycle | Match roster formation, role assignment, map runtime readiness |
| PartyService (new logical responsibility; may be integrated with LobbyService only through explicit contract) | Atomic party membership, leader and party generation | Durable match transfer or role fairness |
| MapCatalog (shared authoritative catalog) | Five stable MapIds, pillar, controller identity/mode, display keys, availability and catalog version | Runtime map loading or vote state |
| MapVoteService | Vote IDs/revisions, eligible voter snapshot, votes, finalization and selected MapId | Lobby membership or match roster |
| MatchmakingService (new) | Unified queue cohorts, population-first compatible Forming-match fill, 30-second fill window, 12-player cap and party integrity; consume the server-authored RoleService assignment | Mutating lobby internals, exposing player role choice/tickets, or independently assigning roles |
| RoleService | Exactly-one-controller assignment and role fairness | Client-side role selection |
| MatchCoordinator / MatchBackend | Start authorization, durable reservation, transfer, reconciliation | Recomputing the social party roster after lock |
| MatchArrivalService / MatchRuntime | Destination admission, roster validation, map/controller context and startup | Accepting client-asserted roster or map state |
| MapLoader / ObjectiveService | Validated map content and objective runtime | Lobby selection or queue policy |
| WaitingRoomServer | Validated client request boundary, rate limits and safe snapshots/events | Owning domain state |

A new MatchmakingService is the recommended separation because social membership, party integrity and match cohort formation have different capacity and lifecycle semantics. It may call public LobbyService/PartyService APIs but must not read or mutate their private tables.

## 7. Versioned contracts and snapshots

Every client-visible snapshot must be safe, versioned and free of Player instances, transfer tokens, private server identifiers, hidden vote data, or internal backend state.

Minimum public lobby snapshot:

- LobbyId (public alias of canonical LobbyService Id at the adapter boundary only).
- Revision.
- State.
- Privacy.
- Capacity (maximum 24).
- Member count and safe member summaries.
- Host/party leader identity as allowed by privacy rules.
- Party roster and party generation.
- Destination catalog version and five availability states.
- Queue state and queue generation when applicable. No player-selected role or role-ticket field.
- VoteId/VoteRevision and public counts when applicable.
- Server-authoritative queue elapsed/remaining time.

Minimum frozen match context:

- MatchId.
- LobbyId / originating party IDs as permitted.
- Roster user IDs and join order.
- Exactly one server-assigned Threat Controller and server-assigned Survivor roles; assignment source/version or authoritative reference as defined by RoleService.
- MapId and MapVersion.
- ThreatId / controller mode.
- ObjectiveGraphVersion.
- Catalog/config version references.
- QueueGeneration and roster revision.
- Start/transfer correlation identifier.

No secret transfer token or ReservedServerId is exposed to clients. The frozen match context is immutable once reservation begins. Any roster, map, role or version mismatch at destination admission fails closed and is reconciled through MatchBackend/MatchCoordinator.

## 8. Failure handling and abuse prevention

- **Lobby full:** reject join atomically; do not evict existing members.
- **Party does not fit:** defer the whole party; do not split it.
- **No eligible controller:** do not launch; continue queue or return with a clear reason.
- **No eligible Survivor:** do not launch.
- **Map disabled/not runtime-ready:** block that map from queue admission; do not substitute.
- **Vote has no votes:** follow approved no-vote policy; do not invent a default.
- **Vote timer stale:** VoteId/generation-bound finalization prevents an old timer finalizing a new vote.
- **Queue timer stale:** QueueGeneration-bound expiry prevents old cohort tasks from launching a replacement cohort.
- **Player disconnect before roster lock:** remove/re-evaluate through one serialized queue transition.
- **Player disconnect after roster lock:** follow transfer recovery and destination admission policy; never silently mutate the frozen roster.
- **Transfer uncertain:** reconcile against durable MatchBackend state; do not reopen or duplicate the start.
- **Duplicate request:** idempotent request/correlation behavior where a mutation can be retried.
- **Unauthorized map/role/party request:** reject server-side and rate-limit. Reject client attempts to choose/request a role or submit role tickets; role assignment is server-owned.
- **Capacity race:** serialize or atomically compare-and-set membership and capacity.
- **Client timer/count tampering:** ignore client-provided values for launch, roster or availability.
- **Cross-lobby contamination:** vote and queue records are scoped by stable IDs and generation/revision.

## 9. Accessibility, device support and performance

The same essential flows must work with touch, gamepad and keyboard/mouse. No essential action may depend only on proximity to a small physical button. Provide large interaction targets, clear focus order, readable labels, captions and non-color-only state cues. Portal visuals must have a text/UI equivalent. Queue state and timer must remain visible without requiring the player to stand at the matchmaking console.

Keep the hub lightweight. Do not preload or replicate all five complete match maps into the social hub. Use lightweight destination art/preview assets and load the selected match environment only in the destination match server. If Roblox StreamingEnabled is used, the hub's navigation and interaction must tolerate streamed content appearing/disappearing; authoritative state and IDs remain server-owned.

## 10. Telemetry and operational observability

Record privacy-conscious, server-authored events sufficient to diagnose the full path:

- lobby created/joined/left/full and member count;
- party created/changed/invited/accepted/deferred;
- destination inspected and map vote/preference lifecycle;
- queue entered/exited, QueueGeneration, queue wait duration and reason;
- roster composition and whether launch was full or underfilled;
- party deferral reason, RoleService assignment outcome and role eligibility failures; do not record or expose player role preferences because none are collected;
- selected MapId, map/catalog/content versions and runtime-ready result;
- roster lock, reservation, transfer attempt, arrival and reconciliation;
- disconnect stage, cancellation, match start and return-to-hub.

Track queue time distributions, 12-player fill rate, underfilled launch rate, invalid-role prevention, party deferrals, per-map queue demand and transfer success. Do not expose individual role history or sensitive player telemetry in public snapshots.

## 11. Acceptance criteria

### Social hub
- [ ] One-member social lobby is valid.
- [ ] 24 members can coexist; a 25th join is rejected without mutating the roster.
- [ ] Hub can present all five MapIds and their correct pillar/controller labels.
- [ ] All five destinations remain visible even when some are not runtime-ready.
- [ ] No map preview causes full match-map loading in the social hub.
- [ ] Public/private lobby and invite flows respect capacity and privacy.
- [ ] Mobile, gamepad and keyboard/mouse can complete all essential flows.

### Matchmaking
- [ ] A two-player roster (one server-assigned Survivor, one server-assigned Threat Controller) can start.
- [ ] A 12-player roster (one Threat Controller, eleven Survivors) can start.
- [ ] No match can exceed 12 participants.
- [ ] No match can contain more than one Threat Controller.
- [ ] No match can start without at least one server-assigned Survivor and exactly one server-assigned Threat Controller.
- [ ] No client or UI path can choose, request, ticket, opt into or opt out of either role.
- [ ] Role assignment is committed by RoleService and validated in the frozen roster and at destination admission.
- [ ] A valid 12-player roster launches immediately when secured before timeout.
- [ ] A valid underfilled roster launches at the approximately 30-second window expiry.
- [ ] An invalid or under-two-player roster does not launch at expiry.
- [ ] A party is never silently split.
- [ ] Queue-generation tests prove stale timers cannot launch a later cohort.
- [ ] Map and role are validated at queue, reservation, transfer, arrival and runtime start.
- [ ] Match transfer contains only the frozen roster.

### Five-map integration
- [ ] All five stable MapIds are represented in the shared catalog.
- [ ] Vote/preference, lobby validation, match admission, role context, MapLoader and ObjectiveService use the same catalog identity.
- [ ] A non-ready map is visible but cannot be launched.
- [ ] Each ready map loads its own validated versioned manifest and paired controller mode.
- [ ] Monster maps use embodied hunter controller context.
- [ ] Disaster maps use controller-only environment context, not a fabricated monster body.
- [ ] MapVersion and ObjectiveGraphVersion are pinned through the match result.

### End-to-end verification
- [ ] Test 1+1 on each of the five maps.
- [ ] Test 12-player maximum composition on each ready map.
- [ ] Test every intermediate population band required by balance/telemetry plan.
- [ ] Test mixed party sizes, party overflow, disconnects, rejoin, duplicate requests, queue expiry and transfer uncertainty.
- [ ] Verify no lobby-only or contract-only evidence is misreported as runtime proof.

## 12. Ordered implementation plan

**Phase A — canonical policy and contracts**
1. Reconcile LobbyService's social capacity (1–24) separately from match capacity (2–12).
2. Define PartyService/party-generation API and party snapshot privacy.
3. Define shared MapCatalog and all five stable IDs.
4. Define MapVoteService contract with VoteId, VoteRevision and generation-bound timers.
5. Define MatchmakingService contract for the 30-second fill behavior and 12-player roster.
6. Align WaitingRoomServer request schemas and safe snapshots.
7. Align LobbyService, MultiplayerConfig, MatchBackend, MatchArrivalService, RoleService and MatchRuntime contracts.

**Phase B — server implementation**
1. Implement/validate 24-member social capacity and one-member lobby support.
2. Implement shared five-map catalog and replace duplicated map allowlists with catalog validation.
3. Implement party integrity and atomic roster formation.
4. Implement MatchmakingService with bounded 30-second fill timer and queue generations.
5. Bind role assignment to RoleService and preserve exactly one controller.
6. Freeze versioned match context before MatchBackend reservation.
7. Validate exact frozen roster and map context at destination admission.

**Phase C — lobby client and physical hub**
1. Create the social hub layout and lightweight five-destination presentation.
2. Implement party panel, invites, roster, privacy and ready/queue state.
3. Implement five-map browse/vote/preference view with availability.
4. Implement queue status, cancellation, timer, roster lock and transfer feedback.
5. Implement return, rematch and requeue flows.
6. Validate touch, gamepad, keyboard/mouse, streaming and performance.

**Phase D — proof**
1. Unit-test lobby capacity races, party generation and map catalog.
2. Unit-test queue generation, 30-second expiry and immediate full-roster launch.
3. Integration-test transfer and exact destination roster.
4. Studio-test 1+1 and 12-player compositions on all five ready maps.
5. Fault-inject disconnects, stale timers, duplicate requests, unavailable maps and uncertain transfers.
6. Record evidence and update the canonical implementation traceability matrix.

## 13. Explicit non-goals and unresolved policy

This architecture does not approve:
- a social hub theme, final floor plan dimensions, final portal art or final map-preview assets;
- a maximum party size below the 24-member lobby limit;
- detailed RoleService eligibility and fairness algorithm parameters (player role choice, role tickets and role opt-in/opt-out are prohibited by OD-069);
- vote duration, tie-break, no-vote, rejoin-vote or private between-match vote behavior;
- a specific physical interaction method for each destination;
- public queue regional partitioning, skill-based matchmaking or latency thresholds;
- additional Threat Controllers, AI controller substitution or cross-match controller teams;
- final match duration, difficulty values, population scaling curves or map balance;
- map runtime readiness, production assets, platform publishing or release certification.

These remain separate owner decisions or implementation/verification gates.

## 14. OD-069 policy reconciliation

OD-069 is approved with modification by the Project Owner on 27 December 2026. Matchmaking is unified and population-first, but players have no role-selection agency: there are no Survivor/Threat Controller selectors, role tickets, role preferences, or role opt-in/opt-out controls. RoleService alone assigns exactly one human Threat Controller; all other roster members are Survivors. Party members remain an indivisible Survivor group. A match that cannot obtain a valid server-authored role composition must not launch. This policy does not define new RoleService weighting/eligibility values.

**Source and verification impact:** remove any client role-choice or role-ticket payloads, UI, telemetry, queue fields and tests if present; add negative tests proving such client inputs are rejected/ignored and positive tests proving RoleService assigns exactly one controller. Do not mark implementation complete until source, contracts, tests and runtime evidence are reconciled.

## 15. Source reconciliation snapshot

Static review of the canonical source on 2026-12-27 found:
- `LobbyPolicy.lua` and `MultiplayerConfig.lua` in the inspected GitHub main snapshot still showed 8/10/12 values and 8-player minimum/capacity; the current canonical vault traceability matrix records a later source addendum implementing the 2-player floor. Reconcile the exact current branch/head before changing these files.
- `LobbyPolicy.lua` validates only ForgottenValley and HollowForest.
- `MapVoteService.lua` has a fixed two-map allowlist and vote-count tables; its delayed finalization lacks a VoteId/generation argument.
- `LobbyService.lua` owns lobby membership and state, but should not own queue cohort selection.
- `MatchBackend.lua` validates roster count through shared config but does not itself establish role composition.
- `WaitingRoomBootstrap` composes the existing lobby services; no production client/shared tree was found in the reviewed source layout.
- The canonical map portfolio and runtime backlog say all five manifests remain design-only and runtime-ready=false until their content/compiler/runtime gates pass.

This is a static source snapshot, not a test report. The Obsidian vault remains the source of truth. Before any code patch, refresh the exact source branch and reconcile the later canonical source changes to avoid overwriting the approved 2-player floor.

## 16. Completion truth

This document establishes the target architecture and acceptance criteria. It does not mean the lobby UI, physical hub, five-map catalog, party integrity, matchmaking queue, transfer path, maps, or tests are implemented. Mark each phase complete only with source diff plus relevant automated/Studio/runtime evidence.


## Execution tracking

Implementation issue: https://github.com/enginejank-arch/Afterlife/issues/3 — Implement OD-067: five-map social lobby, party integrity and 30-second matchmaking. The issue tracks source reconciliation, shared catalog, matchmaking/party services, client UI and required verification evidence. It remains open; no source implementation or runtime verification is claimed by this architecture commit.


## Player-facing lobby design

The environment, experience, interaction and audiovisual design companion is [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Five-Map Social Lobby Design Document]]. It is a proposed design baseline, subordinate to OD-067 and the governing Ruined Season Art Direction Bible. The Junction is a working hub theme pending owner review; no implementation or playtest completion is implied.


## Shop integration reference — 27 December 2026

The player-facing lobby includes an Outfitter & Exchange shop as a permanent hub service. Its physical location, navigation, product families and UX are specified in [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Experience Design]] and the lobby design companion. The commercial/technical ownership boundary is specified in [[Architecture/Ruined Season Shop and Monetization Architecture]], with a proposed planning inventory in [[Games/Project 001 - Ruined Season/Design/Lobby/Ruined Season Shop Catalog Proposal]].

The shop does not alter OD-067 social-lobby capacity, match roster rules, queue policy or map selection. Shop UI access must remain optional and must not block party, destination browsing, matchmaking or the 24-member lobby circulation plan. Shop ownership and equip state are separate from lobby membership and must be server-authoritative.

Implementation tracker: https://github.com/enginejank-arch/Afterlife/issues/4. This is a design link only; no shop UI, real product catalog, purchase integration or runtime verification is claimed.


## Physical shop area source integration — 27 December 2026

The lobby source branch now adds `JunctionShopAreaService`, wired after `ShopService` startup in `WaitingRoomBootstrap`. It preserves an authored `Workspace.JunctionShopArea` or an already tagged `JunctionShopCounter`; otherwise it generates a lightweight open-front Outfitter & Exchange greybox and tags its counter for the existing ShopService prompt adapter. A designer-authored `JunctionShopAreaAnchor` BasePart is the exact placement override. Without it, placement is derived from the lobby spawn/SpawnLocation with a conservative offset (or a warned world-origin fallback if the project has no lobby spawn object).

This implements the physical shop-area scaffold only. It does not implement or modify the store catalog, items, prices, purchase logic or entitlement behavior. Final positioning/crowd-flow/art review remains gated on the actual Junction greybox. Source branch: https://github.com/enginejank-arch/Afterlife/tree/feature/ruined-season-junction-shop-area-sync. No Studio/runtime/device verification is claimed.


Stacked physical shop-area integration PR: https://github.com/enginejank-arch/Afterlife/pull/7 (draft; mergeable; based on the current store/shop source branch).


## Party-aware requeue source increment — 28 December 2026

Project source branch `enginejank-arch/Afterlife/codex/rs-results-reward-integration` now includes `RequeueCoordinator.lua` and an optional WaitingRoomServer `RequeueMatch` action. Current source head at this increment: `6185f5aac60101ca967b03d31b2ab85498b5ded3`; draft stacked PR [#19](https://github.com/enginejank-arch/Afterlife/pull/19).

The coordinator accepts an explicit post-return requeue request only when the caller belongs to the immutable result, every current party member is also in that result and has a Completed ReturnLedger entry, the caller is the current party leader, and an injected deterministic PartyContinuityPolicy validates the original party identity. It delegates the actual durable ticket to QueueAdmissionService/PartyService; duplicate requests replay the same queue ticket. It does not create invites, merge parties, split parties, automatically requeue, or choose a fallback destination.

The WaitingRoomServer action is optional and uses the existing QueueGroup rate-limit policy. WaitingRoomBootstrap does not yet construct/inject RequeueCoordinator, so the action currently fails closed with RequeueUnavailable. There is no production client requeue control. The new RequeueCoordinator test suite has eight deterministic service-double cases, authored/registered but not executed.

The source branch now registers 85 deterministic cases across ten server test scripts. Thirty cases are newly authored in the result/reward/return/requeue/readiness tranche and remain unexecuted. The 23 previously reported passing tests remain deterministic service-double contract/source evidence only, not live Roblox multiplayer evidence.

PartyContinuityPolicy, MatchResultsRepository StoreProvider/schema/key/lease, ReturnTransferBackend, ReturnArrivalService bootstrap wiring, ResultBuilder/Validator/RewardPolicy, destination/fallback/retry/grace/retention and map runtime readiness remain explicit gates. All five maps remain not runtime-ready. No live Roblox or cross-server party continuity verification is claimed.


## Requeue action source checkpoint — 28 December 2026

The current project source branch head is `697c0fadc99aaa58eaadc7aa050e5cb7668d76f3` on `codex/rs-results-reward-integration`; draft stacked PR #19 is open, clean/mergeable against PR #18. WaitingRoomServer now exposes the optional RequeueMatch request with MatchId/ResultId validation and reuses the existing QueueGroup rate-limit policy. Safe validation reasons are preserved for client responses.

The requeue coordinator and eight deterministic service-double cases are committed and registered, but WaitingRoomBootstrap does not inject the coordinator. RequeueMatch therefore remains fail-closed as RequeueUnavailable until the MatchResultsRepository store provider and deterministic PartyContinuityPolicy are supplied. There is no client requeue control. The durable queue ticket remains owned by the existing queue admission repository; no separate requeue ledger is invented.

Current source branch: 85 registered deterministic service-double cases across ten server test scripts. Thirty newly authored cases in the result/reward/return/requeue/readiness increment remain unexecuted. The 23 previously reported passing tests remain contract/source evidence only, not live Roblox multiplayer evidence.


## OD-069 existing-Forming-match source increment — 27 December 2026

**Source branch:** enginejank-arch/Afterlife/codex/rs-od069-existing-forming-fill  
**Draft PR:** [#56 — fill existing Forming matches for OD-069](https://github.com/enginejank-arch/Afterlife/pull/56), stacked on party-aware queue admission PR #15 and durable queue foundation PR #10. The earlier standalone main-based PR #55 was closed as superseded to avoid duplicating the advanced queue stack.

**Implemented source slice:**
- MatchmakingPolicy.SelectExistingFormingMatch chooses an existing compatible Forming reservation before the caller constructs a new roster. Candidate groups are considered by queue age; compatible Forming matches are ordered by creation time and stable MatchId.
- The policy validates map compatibility, whole-party fit, no duplicate users/groups, Forming state, queue generation, fill deadline, and the reserved solo Threat-candidate slot. It rejects client role-choice/preference/ticket/opt-in/opt-out fields.
- MatchmakingQueueRepository now supports an initial one-player reservation, OpenFormingReservation, atomic AppendReservationGroups, stable QueueGeneration, worker lease re-fencing, lock replay and acknowledgement while Forming, and deadline-aware commit.
- MatchmakingQueueMessagingAdapter and MatchmakingQueueWorker are authored and composed in WaitingRoomBootstrap. The worker holds a fenced single-writer lease, polls the durable ledger, publishes source-JobId lock/unlock requests, opens fully locked Forming reservations, fills compatible existing matches, starts new reservations and applies the 12-player / 30-second gate.
- A full 12-player roster may commit immediately. A valid underfilled 2–11 player roster may commit only after the original 30-second cohort deadline. Party groups remain indivisible; a Survivor-only party cannot consume the final slot when no solo Threat candidate exists.
- MatchRecordRepository Phase A is ported as the sole transfer-record writer, preserving AFTERLIFE_MatchTransfers_v1 / L_<LobbyId>; MatchBackend delegates persistence to it and both place bootstraps inject it. MatchBackend now correlates TeleportInitFailed through the fifth TeleportOptions parameter and persisted per-user attempt IDs; ambiguous transfer becomes LaunchUnknown, and only individually failed users may retry one at a time to the same ReservedServerId.
- Research/101 cross-references current Roblox DataStore, MessagingService, TeleportService, RemoteEvent and Luau contracts with the durable Q_GLOBAL and Phase A transfer boundaries.

**Verification truth:** 58 deterministic cases are authored and registered: 13 policy, 10 queue repository, 6 MessagingService adapter, 3 queue worker, 7 MatchRecordRepository, 8 MatchBackend transfer-attempt and 11 queue-admission cases. None have been executed in Roblox Studio or a Luau runtime. No Luau parser/type analysis, live DataStore, MessagingService, TeleportService, multi-server, published test-universe or human playtest result is claimed.

**Still not implemented end-to-end:** the worker commits reservations and writes per-group dispatch outbox work but does not consume dispatches or prepare composite MatchId transfers. Phase A MatchRecordRepository is present and injected, but Phase B composite MatchId / LobbyId pointer storage is deferred by OD-003 until Phase A is proven stable. Production client queue controls, actual PlaceIds, five-map runtime readiness and full MatchPlace gameplay composition remain incomplete. All five map catalog entries remain RuntimeReady=false.

This source increment is a partial implementation of OD-069, not approval to enable public matchmaking or a claim that live queueing is operational. See [[Research/101 - OD-069 Existing Forming Match Fill Roblox Cross-Reference]].


**Cross-branch authority warning:** source PR #32 claims OD-070 party-member Threat eligibility, but OD-070 is absent from the canonical owner-decision register and conflicts with OD-067's Survivor-only premade-party rule. This implementation branch follows canonical OD-067 until the Project Owner records/resolves OD-070. OD-069's prohibition on player role choice is independent and remains binding.


## Owner-authority correction — OD-070 and blanket V1 design ratification (28 December 2026)

The previous cross-branch authority warning below is superseded. OD-070 is now explicitly approved in the canonical owner decision register: party membership remains atomic for admission and continuity, but a party member may be selected as the match's sole human Threat Controller; other admitted party members play as Survivors in the same match. OD-069's no-player-role-choice rule, whole-group admission and 2–12 match composition remain binding. The former Survivor-only party-role restriction in OD-067 is superseded only to this extent.

The Project Owner has also ratified all authored current Ruined Season V1 design documentation, including previously proposed/provisional in-scope details. See [[Architecture/2026-12-28 Ruined Season Authored V1 Documentation Cross-Reference and Blanket Approval]]. This is design approval, not implementation or runtime verification.

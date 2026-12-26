# V1 Client Journey, Remote Protocol, and HUD Surface Coverage Blueprint

Date: 2026-12-26 | Wave 53 | Status: Design only

## Purpose and existing work

This blueprint follows Wave 52's next-step recommendation. It extends Research/54 (client experience), Research/60 (security), Research/61 (player journey), Research/69–70 (traceability), and the existing Client Protocol contract. Proposed labels below are not claims that remotes, screens, or controllers already exist.

## Journey coverage matrix

| Stage | Authority | Client surface | Intent | Safe projection | Failure states |
|---|---|---|---|---|---|
| Boot/profile | PlayerProfileSessionService / PlayerDataService | Bootstrap/loading/profile summary | Request safe profile view | Ready + safe fields + revision | Loading, retryable, unavailable |
| Lobby discovery | LobbyService | Browser/room/party | Create/join/leave/invite/privacy | Public/member-safe lobby snapshot | Full, closed, invalid invite, denied |
| Ready/vote | LobbyService / MapVoteService | Ready and vote controls | Set ready, cast/change/cancel vote | Eligible roster, options, deadline, result | Ineligible, closed, stale revision |
| Transfer | MatchBackend / MatchCoordinator | Loading/transfer status | No client dispatch authority | Pending/arrived/failed projection | Ambiguous, retryable, terminal/manual review |
| Admission | MatchArrivalService | Admission/loading | Optional local loading acknowledgement | Accepted/rejected after server checks | Wrong place/server, roster mismatch |
| Role reveal | RoleService / MatchService | Role card/briefing | Acknowledge only if approved | Own role + permitted public context | Role unavailable, stale phase |
| Preparation | MatchRuntimeService / MatchService / MapLoader | Spawn/preparation | Ready acknowledgement only if approved | Spawn/phase/objective projection | Content or spawn unavailable |
| Active match | MatchService / ParticipantStateService | Survivor or Threat HUD | Semantic gameplay intent | Role-safe phase/participant/objective state | Wrong role/phase, downed, cooldown |
| World interaction | Trusted adapter + domain service | Context prompt/progress | Interact/gather/craft/repair/rescue/ability | Committed result + new revision | Out of range, blocked, stale target |
| Rejoin | ParticipantStateService (proposed) | Rejoin/spectate/return | Rejoin only if policy allows | Eligibility and safe restored state | Grace expired, terminal, closed |
| Results/settlement | MatchService / RewardService / PlayerDataService | Results and reward status | Acknowledge/continue | Frozen outcome + own settlement state | Pending, retryable, conflict |
| Return | LobbyService / return coordinator | Return/regroup | Return/regroup intent | New lobby/party projection | Destination unavailable |
| Shop | Monetization/catalog/entitlement owner | Catalog/purchase | Platform purchase prompt only | Verified catalog/entitlement projection | Pending receipt, unavailable, pending fulfillment |

## Remote family registry

Remote families should be domain-specific: Lobby, Journey, Objective, Inventory/Resource, Shelter, Threat, Participant, Results, Monetization. Avoid generic remote dispatch that accepts arbitrary service or method names.

Each remote requires a registry entry: stable key, protocol version, direction, delivery semantics, schema, maximum payload, authority owner, authorization predicates, rate-limit class, idempotency/fingerprint, revision behavior, privacy classification, safe errors, correlation/logging, lifecycle and shutdown behavior.

RemoteEvent is the default asynchronous primitive. RemoteFunction yields and requires explicit timeout/lifecycle semantics. UnreliableRemoteEvent is only for disposable high-frequency presentation data where loss/reordering is harmless; never use it for durable commands or outcomes.

## Canonical command lifecycle

1. Validate protocol version and strict field allowlist.
2. Derive caller identity from the invoking Player.
3. Resolve current lobby/match and service generation.
4. Validate membership, participant state, role, and phase.
5. Resolve registered target/capability.
6. Validate range, line of sight, cooldown, resources, and action-specific rate budget.
7. Validate request identity, idempotency, and expected revision.
8. Commit through the owning server service.
9. Return sanitized result and authoritative revision.
10. Publish minimal role-safe snapshot.

Use RequestId for request correlation, IdempotencyKey for non-repeatable commands, EventId for notification deduplication, and SnapshotRevision for stale-state rejection. A revision gap requires a fresh snapshot; the client must not guess missing state.

## HUD coverage

Lobby: browser, party roster, host/ready, map vote, invite/privacy, transfer state.

Transfer/briefing: truthful pending/arrived/blocked status, own role, map/goal, device-specific controls. Never invent loading percentages without measurable evidence.

Survivor: current objective/next action first, danger cue, contextual prompt, only approved condition/resources/team data. No hidden Threat position.

Threat: own objective/phase/ability/cooldown/resource and approved target/hazard context. No private Survivor inventory.

Shared: phase transitions, alerts, settings/accessibility, results, settlement pending/confirmed, return/rejoin, safe error messages.

Shop: verified catalog only, clear price/benefit/ownership, cosmetics separated from power. Purchase prompt and fulfillment are separate states.

## Device, accessibility, privacy

Respect Roblox touch reserved zones and thumb reach. Define portrait and landscape separately. Gamepad needs focus order/default focus/confirm/cancel/back. Do not assume hover or pointer. Critical states use text + icon, never color alone; critical cues cannot be audio-only. Provide scalable text, localization-safe layouts, reduced motion/flashes, and captions for critical cues where feasible.

Client projections are allowlisted by audience: self, lobby/party, Survivor team, Threat, or public. Never replicate profile keys, lease/claim tokens, receipt references, reserved-server secrets, operator recovery data, hidden roles, or private inventory.

## Required design artifacts

- Remote catalog with schema/authority/rate/idempotency/privacy.
- Journey-state to controller/screen matrix.
- Role-visible snapshot catalog.
- Error/retry matrix for every stage.
- Device/action binding matrix.
- Survivor and Threat HUD hierarchy.
- Accessibility/localization component rules.
- Client lifecycle and teardown contract.
- Correlation map from RequestId/EventId to server operation/support case.

## Owner decisions

Role visibility, teammate status, map/compass help, spectator/rejoin, loading acknowledgements, action list, supported devices, shop placement, captions, and reduced-motion defaults remain unapproved.

## Sources

Roblox/creator-docs main: Remote events blob cf4e465033408fa66fe069d43f75130166f10f1e; UI/UX blob 35d45828d63590aca1b73c9a9677288aa269446b; UI position/size blob ceb0c9b81094315ff3802dbe4e2f244bb6da3afd; Input Action System blob 4e78467773c9b275e31d1296fce40451f0895d56; security tactics blob 114f0bd8430f9a13b178007ad70af15dada035f6.

## Status

Design only. No remotes, controllers, GUI, HUD, or input mapping were implemented. No tests, Studio, visual validation, runtime simulation, publishing, deployment, or playtesting occurred.

# MatchmakingPolicy — API Contract

**Project:** Project 001 — Ruined Season  
**Version:** 1.0  
**Status:** Owner-approved OD-060/065/066/067/070 behavior recorded; source implementation and config-schema alignment are on child PR #115 of #109; cross-stack integration and runtime verification pending.  
**Authority:** Canonical owner decision register and current owner-approved clarifications. This contract defines deterministic roster packing only; it does not replace the queue repository, reservation backend or MatchPlace readiness gate.

## 1. Responsibility

MatchmakingPolicy is a pure deterministic policy module that selects a maximum-size valid match roster from complete queued groups for one exact MapId.

It owns:
- validating the candidate group snapshots and relevant match-capacity configuration;
- selecting whole groups without splitting any group;
- applying the preferred/full roster and fill-window launch rules;
- returning selected and deferred group identities with an explicit launch decision.

It does not own:
- durable queue state, queue age persistence or cross-server locking;
- party membership, invitations or party generation;
- reservation creation, TeleportService, dispatch, retries or recovery;
- role assignment/history writes;
- map loading, map readiness or MatchPlace admission;
- active-match Survivor-only backfill;
- client-facing UI or notifications.

## 2. Public API

```lua
BuildRoster(groups, mapId, now, config)
  -> boolean, result?, reason?
```

The function is deterministic and side-effect-free. It must not yield, mutate inputs, access DataStoreService, MessagingService, TeleportService, Players, remotes or any other engine service.

### Inputs

**mapId**
- One exact known V1 MapId.
- Unknown MapIds fail with `InvalidMatchmakingInput`.
- The function never substitutes a default map.

**now**
- Integer monotonic server timestamp in the same time domain as each group's `QueuedAt`.

**config**
- Unified field names proposed for integration in issue #113 and implemented on child PR #115:
  - `MatchMinimumPlayers = 2`
  - `PreferredPlayers = 12`
  - `MatchMaximumPlayers = 12`
  - `MatchmakingFillSeconds = 30`
- Any missing, changed or invalid value fails closed with `InvalidMatchmakingInput`.
- The unified schema candidate is `LobbyMinimumPlayers = 1`, `LobbyMaximumPlayers = 24`, and `ThreatCount = 1`. This aligns the #102 consumers with the explicit lobby/match naming in #90. Cross-stack adoption is tracked by issue #113; do not add parallel aliases or silently rename fields.

**groups**
- Candidate queue-group snapshots for the requested MapId cohort. The queue worker should partition cohorts by MapId before calling the policy.
- Every group must contain valid GroupId, LobbyId, MapId, LobbyRevision, GroupRevision, GroupGeneration, GroupKind, RoleEligibility, QueuedAt, SourcePlaceId, SourceJobId and Members.
- GroupId and UserId values must be unique within the supplied candidate set.
- A Solo group contains exactly one member.
- A Party group contains 2–3 members under OD-067.
- A complete group is either selected or deferred; members are never split.

### RoleEligibility compatibility

- New Solo and Party queue groups use `ControllerOrSurvivor`.
- Legacy Party snapshots marked `SurvivorOnly` are accepted for in-flight compatibility and normalized to `ControllerOrSurvivor`.
- A Solo group marked `SurvivorOnly` is invalid.
- Under OD-070, PartyId/GroupId is not a Threat-role exclusion. Any member of any admitted group may be selected as the sole Threat Controller after the complete roster is locked.
- MatchmakingPolicy does not assign roles. RoleService receives the complete final roster and assigns exactly one human Threat Controller; every other participant is a Survivor.
- Active-match public backfill remains Survivor-only under OD-067 and uses its separate policy.

## 3. Output contract

Success returns `true, result, nil`, where result contains:

| Field | Meaning |
|---|---|
| `MapId` | Exact requested MapId |
| `CohortStartedAt` | Earliest QueuedAt among valid same-map groups considered |
| `QueueElapsedSeconds` | Non-negative elapsed time from cohort start |
| `WindowExpired` | Whether the 30-second fill window has expired |
| `SelectedGroups` | Complete selected group snapshots |
| `Roster` | Flattened player roster preserving GroupId and JoinOrder |
| `RosterSize` | Total selected participants |
| `DeferredGroups` | Complete same-map group snapshots not selected because of capacity/packing |
| `Launch` | True only for a full 12-player roster or an expired-window valid roster of at least 2 |
| `LaunchMode` | `Full`, `Underfilled`, `Waiting`, `InsufficientPlayers` or reserved `NoEligibleController` diagnostic |

Failure returns `false, nil, reason`. Invalid group shape, duplicate group IDs and duplicate queued users must fail closed.

## 4. Approved roster and launch rules

- Standard match capacity is 2–12 total players.
- Exactly one human Threat Controller is assigned after roster lock.
- The remaining 1–11 players are Survivors.
- Preferred roster is 12.
- Fill window is approximately 30 seconds.
- If a valid 12-player roster is secured before the window expires, launch immediately.
- If the window expires first, launch the maximum valid available whole-group roster if it contains at least 2 players.
- If fewer than 2 valid participants are available at expiry, do not launch.
- Social lobby capacity remains 1–24 and is not a match roster capacity.
- A 13–24 member lobby may contain multiple parties and solo players; MatchmakingPolicy selects at most 12 without splitting any admitted group.

## 5. Deterministic selection

- Candidate groups are ordered by QueuedAt, then GroupId.
- Packing maximizes roster size up to 12.
- Equal-size solutions use the documented deterministic lexicographic queue-age/index ordering; no random tie-break is introduced here.
- The policy may defer a whole group when it cannot fit the selected roster.
- The queue repository/worker owns the durable cohort generation and must ensure stale policy results cannot commit against a newer queue revision.

## 6. Map identity and readiness boundary

- The requested MapId is preserved in the result and each selected group.
- MapCatalog.IsKnown is a catalog identity check, not a RuntimeReady assertion.
- MatchService/MapLoader/MatchPlaceReadinessGate must separately fail closed unless the exact selected map's approved manifest, version pins, assets, objectives, controller mode and readiness requirements pass.
- This policy never substitutes a ready map when the selected map is not ready.

## 7. Security and data integrity

- All inputs are server-produced snapshots; client-provided queue groups are not trusted.
- Validate integer timestamps, positive UserIds, unique IDs, valid group generations/revisions, source place/job identity and exact map identity.
- Never mutate a queue snapshot or persistent record.
- Never split groups or transfer more than 12 players.
- The queue repository remains the sole durable queue authority; this policy is a pure planner.
- Reservation and dispatch must revalidate selected group revisions and user membership before commit.

## 8. Required tests

- 1-player lobby remains valid but cannot launch a match.
- Minimum valid 1v1 match launches only after the fill window expires unless the full roster is reached.
- Full 12-player roster launches immediately before the fill deadline.
- Underfilled valid roster of 2–11 launches at expiry.
- Zero/one-player roster does not launch at expiry.
- Four intact 3-player parties can form a 12-player roster.
- A party member can be selected as Threat while the other party members are Survivors.
- Legacy SurvivorOnly Party snapshots normalize to ControllerOrSurvivor.
- Party size 1, 4+ or malformed group snapshots fail closed.
- Duplicate GroupId/UserId, stale revisions and invalid source identity fail closed.
- A group is selected whole or deferred whole.
- MapId mismatch never causes fallback substitution.
- Config rejects non-approved 2/12/12/30 values.
- Deterministic tie cases produce the same selected groups.
- Queue revision changes between planning and reservation are rejected by the durable repository/worker.

## 9. Implementation status

- [x] Pure policy module exists on source-sync PR #102 branch.
- [x] OD-070 party eligibility correction is implemented on child PR #109.
- [x] MatchmakingPolicy tests include full party-only roster and legacy snapshot normalization.
- [x] Align source consumers to the proposed PR #90 lobby/match field names on PR #115; cross-stack integration remains issue #113.
- [ ] Execute Luau parsing/type checking and TestService suite.
- [ ] Verify durable queue worker, reservation and dispatch integration.
- [ ] Verify exact MapId through actual Lobby → MatchPlace transfer.
- [ ] Verify full and underfilled matchmaking in Studio multi-client/multiserver tests.

This contract and its tests do not mark any map RuntimeReady and do not certify V1 launch readiness.

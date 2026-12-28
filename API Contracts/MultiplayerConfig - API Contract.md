Ruined Season — MultiplayerConfig API Contract

Module: MultiplayerConfig.lua
System: Multiplayer Foundation
Version: 1.0
Status: OD-060/OD-065/OD-066 approved values recorded; fill-window config and cross-branch field-name integration pending; runtime-unverified

---

1. Purpose

"MultiplayerConfig" is the centralized configuration module for Ruined Season's multiplayer foundation.

It provides shared configuration values for:

- Lobby capacity.
- Player requirements.
- Threat and survivor counts.
- Lobby privacy.
- Matchmaking.
- Start validation.
- Invitation expiration.
- Rate limiting.
- Transfer reconciliation.
- Cleanup retries.
- Match destinations.

All dependent server modules must use the same approved configuration values.

---

2. Player Configuration

Setting| Value
MinimumPlayers| 2 (owner-approved floor)
PreferredPlayers| 10 (provisional; not owner-approved)
MaximumPlayers| 12 (provisional technical ceiling; final maximum TBD)
MinimumSurvivors| 1 (owner-approved floor)
MaximumSurvivors| TBD
ThreatCount| 1 (current runtime behavior; additional-controller policy TBD)

Rules:

- The minimum valid V1 composition is exactly one Survivor and one human-controlled Threat Controller.
- The current runtime assigns one Threat Controller and assigns remaining roster members as Survivors; additional-controller policy remains TBD.
- A V1 match must be able to start with exactly two players.
- The source retains a provisional 12-player technical ceiling; the approved maximum and role ratio remain TBD.
- Preferred match size 10 is a provisional legacy tuning target, not an owner-approved requirement.

Do not treat the provisional ceiling, preferred size or current one-controller implementation as final population policy.

---

3. Lobby Capacity

Allowed lobby capacities:

- Minimum: 2 (approved 1 Survivor + 1 human Threat Controller floor)
- Preferred: 10 (provisional)
- Maximum: 12 (provisional technical ceiling; final maximum TBD)

Capacity must be an integer.

Reject:

- Values below 2.
- Values above the configured provisional technical ceiling.
- Fractional numbers.
- Strings.
- NaN.
- Infinite values.

A lobby may exist before reaching its minimum start population.

Minimum player requirements apply to starting a match, not necessarily creating a lobby.

---

4. Lobby Privacy

Allowed privacy values:

- "Public"
- "Private"

Public lobbies may appear in public lobby listings.

Private lobbies require an authorized invitation.

Unknown privacy values must be rejected.

The client must not be allowed to bypass private invitation validation.

---

5. Lobby States

Supported lobby states:

- "Open"
- "Locked"
- "Transferring"
- "Closed"

The intended lifecycle is:

"Open → Locked → Transferring → Closed"

A definitively rejected start may be cancelled and returned to Open through the authorized cancellation operation.

A Transferring lobby must never automatically reopen because of a timeout or uncertain transfer result.

---

6. Readiness Configuration

The start policy must define whether all connected lobby members must be Ready before starting.

The current LobbyPolicy contract references readiness, but the exact readiness rule remains a pending decision.

Do not silently assume a readiness policy in implementation.

The selected rule must be documented and tested before matchmaking release.

---

7. Matchmaking Configuration

Matchmaking must support:

- Public lobbies.
- Private lobbies.
- Public map voting.
- Private group map voting.
- Authoritative roster locking.
- One threat assignment.
- At least one Survivor; upper population and role ratio remain TBD.
- Reserved match servers.

The system must not assign roles on the client.

Role assignment must occur through an authoritative server-side system.

---

8. Role Assignment Configuration

The initial role assignment must use fair random rotation.

Priority must consider:

1. Players who have never been assigned the threat role.
2. Players who have gone the longest without receiving the role.
3. Players with the longest waiting time.

The system must:

- Assign exactly one threat.
- Assign all remaining players as survivors.
- Remove disconnected players before finalization.
- Prevent duplicate role assignment.
- Maintain recent assignment history within the server session.
- Support longer-term persistent assignment history in a future implementation.

Role assignment policy belongs to RoleService, not LobbyService.

---

9. Invitation Configuration

Private invitations must:

- Expire after a configured duration.
- Be associated with the correct lobby.
- Be associated with the intended target player.
- Be invalidated when appropriate.
- Never be transferable to another UserId.

The invitation expiration duration must be centrally configured.

The final numeric duration remains subject to implementation and testing.

---

10. Rate Limiting Configuration

Rate limits must be centrally configured for client-requested operations.

Required operation categories:

- Create lobby.
- Join lobby.
- Leave lobby.
- Update settings.
- Set readiness.
- Invite player.
- Request public lobby listings.
- Start lobby.
- Cancel start.

Expensive operations must have stricter limits.

Exact numeric limits must be finalized during implementation and security testing.

---

11. Transfer Configuration

The configuration must support:

- Match destination PlaceId.
- Transfer reconciliation retry policy.
- Maximum retry limits.
- Retry delay.
- Transfer timeout monitoring.
- Recovery behavior.
- Cleanup retry policy.

Actual PlaceIds must come from the published Roblox experience.

Never invent production PlaceIds.

A timeout must never automatically authorize a duplicate transfer.

Only authoritative backend reconciliation may permit another launch attempt.

---

12. Server Authority

All configuration values affecting gameplay security must be enforced server-side.

Clients must never determine:

- Lobby capacity.
- Host ownership.
- Start authorization.
- Threat assignment.
- Survivor assignment.
- Match destination.
- Transfer completion.
- Resource ownership.
- Match outcomes.

Client UI may display relevant configuration values, but server logic remains authoritative.

---

13. Configuration Validation

The module must validate:

- Required configuration fields.
- Numeric ranges.
- Integer-only settings.
- Allowed string values.
- Required dependencies.
- PlaceId validity.
- Cross-field consistency.

Examples:

- MinimumPlayers cannot exceed MaximumPlayers.
- PreferredPlayers must be within the allowed player range.
- ThreatCount must equal 1.
- MinimumSurvivors must be consistent with MinimumPlayers.
- MaximumSurvivors must be consistent with MaximumPlayers.

Invalid configuration must prevent system initialization.

---

14. Module Ownership

"MultiplayerConfig" provides configuration only.

It must not:

- Create lobbies.
- Assign roles.
- Launch transfers.
- Create reserved servers.
- Store player data.
- Communicate with clients.
- Mutate service state.

Other modules consume its validated configuration.

---

15. Testing Requirements

Test at minimum:

- Default player configuration.
- Minimum capacity.
- Preferred capacity.
- Maximum capacity.
- Invalid capacity.
- Fractional capacity.
- Invalid privacy.
- Unknown lobby state.
- Threat count consistency.
- Survivor count consistency.
- Preferred player range.
- Invalid PlaceId.
- Missing configuration values.
- Cross-field validation.
- Invalid retry configuration.
- Invalid rate-limit configuration.
- Readiness policy consistency.
- Server-only enforcement.

---

16. Implementation Status

- [x] API contract documented.
- [ ] Configuration table authored.
- [ ] Configuration validation implemented.
- [ ] Numeric limits finalized.
- [ ] Readiness policy finalized.
- [ ] Invitation expiration finalized.
- [ ] Rate limits finalized.
- [ ] Retry policies finalized.
- [ ] Production PlaceIds supplied.
- [ ] Integration tests completed.
- [ ] Approved for production.

Important: This document defines the intended configuration interface. It does not claim that MultiplayerConfig.lua exists or has been implemented or tested.

---

Ruined Season — Multiplayer Foundation

---

## Provisional source values and readiness/PlaceId gate reconciliation — proposed revision 1.1

**Status:** Proposed; owner approval pending.

**Owner-decision boundary:** The legacy 8–12 bounds and preferred 10-player size remain unapproved historical/source values. OD-060 is approved: every V1 map must support exactly one Survivor plus one human-controlled Threat Controller at match start, and match population must scale up with more players. Maximum population, role ratio, additional human-controller policy and exact scaling rules remain unspecified; do not treat legacy config constants as approved bounds.

Current source includes ReadinessPolicy="AllReady" and ReadinessPolicyStatus="Provisional", zero LobbyPlaceId/MatchPlaceId sentinels, provisional MatchTimings, RewardRecovery, TransferRecovery and RateLimits. Config.Validate rejects zero/equal PlaceIds and invalid ranges. These values are committed source configuration but are not production-approved policy.

The contract and dashboard must distinguish:
- documented/committed value;
- provisional value;
- owner-approved value;
- production-configured value.

No production PlaceId, retry budget, lease duration, match timing or rate limit may be inferred from the current provisional constants. Actual PlaceIds must come from the published Roblox experience configuration.


## OD-060 configuration implications — 27 December 2026

Configuration must not enforce a minimum above two players for a V1 match. It must represent the one-Survivor/one-human-controller floor and leave room for an approved scale-up policy. Exact maximums, role ratios, additional controller count and balancing curves remain TBD. This owner decision does not validate the current config or authorize source changes; runtime enforcement and tests remain outstanding.


---

## OD-065 owner-approved lobby/match population amendment — 27 December 2026

**Status:** Owner-approved; this section supersedes conflicting population values and examples earlier in this contract.

The configuration must expose independent settings:

| Field | Value | Meaning |
|---|---:|---|
| `LobbyMinimumPlayers` | 1 | Minimum lobby occupancy |
| `LobbyMaximumPlayers` | 24 | Maximum waiting-room lobby capacity |
| `MatchMinimumPlayers` | 2 | Minimum total players to start a match |
| `MatchMaximumPlayers` | 24 | Maximum match roster inherited from the originating lobby ceiling |
| `ThreatCount` | 1 | Minimum/initial human-controlled Monster or Disaster controller |

Do not reuse one `MinimumPlayers` or `MaximumPlayers` field for both lobby and match validation.

A one-player lobby is valid as a social waiting-room hub but cannot start a match. Match admission requires at least one Monster/Disaster controller and one Survivor. Larger match rosters may scale above two players up to the 24-player originating-lobby ceiling. Exact role ratios and additional threat-controller policy remain separate design questions.

Configuration validation must enforce the approved fixed values and the relationship `MatchMaximumPlayers == LobbyMaximumPlayers`. Preferred size 10 is no longer a required or owner-approved setting and must not be used to constrain lobby or match admission.

Readiness policy, rate limits, retry budgets, timing values and production PlaceIds are unaffected by OD-065.


## OD-066 owner-approved match maximum amendment — 27 December 2026

This amendment supersedes OD-065's inferred `MatchMaximumPlayers = 24` while preserving the independent lobby ceiling.

| Field | Value | Meaning |
|---|---:|---|
| `LobbyMinimumPlayers` | 1 | Minimum waiting-room occupancy |
| `LobbyMaximumPlayers` | 24 | Maximum lobby population |
| `MatchMinimumPlayers` | 2 | Minimum match population |
| `MatchMaximumPlayers` | 12 | Maximum match population |
| `ThreatCount` | 1 | Exactly one human-controlled Monster or Disaster controller per match |

The valid match roster is 2–12 total players. Exactly one player is assigned the map's Monster or Disaster threat role; every remaining player is a Survivor. At maximum size, the roster is 1 threat controller + 11 Survivors. MatchMaximumPlayers is not equal to LobbyMaximumPlayers. A lobby may hold 13–24 people, but a single match roster may not exceed 12; do not invent an automatic party-splitting rule.


---

## OD-060/OD-065/OD-066 final population and fill configuration — 27 December 2026

This section supersedes the provisional population statements and the earlier OD-065 inferred 24-player match ceiling.

### Owner-approved values

| Setting | Approved value | Responsibility |
|---|---:|---|
| Social lobby minimum | 1 | Lobby capacity |
| Social lobby maximum | 24 | Lobby capacity |
| Match minimum | 2 | Match roster |
| Match maximum | 12 | Match roster |
| Human Threat controllers | Exactly 1 | RoleService/MatchService |
| Survivors | 1–11 | All remaining match participants |
| Preferred match roster | 12 | Matchmaking target |
| Fill window | Approximately 30 seconds | Matchmaking policy |

A one-player social lobby is valid but cannot start a match. A match cannot start with fewer than 2 total participants. A 13–24 member lobby is not a single match roster and must not be transferred wholesale.

If a valid 12-player roster is secured before the fill window expires, matchmaking starts immediately. If the approximately 30-second window expires first, matchmaking starts the available valid whole-group roster if it contains at least 2 players and can receive exactly one Threat plus the remaining Survivors. If fewer than 2 valid participants are available, do not launch.

### Configuration ownership

- Lobby minimum/maximum values govern lobby occupancy only.
- Match minimum/maximum values govern match roster validation only.
- `ThreatCount` is exactly 1, not a minimum or an invitation to add additional human controllers.
- PreferredPlayers=12 and MatchmakingFillSeconds=30 are matchmaking configuration, not lobby capacity.
- LobbyPolicy does not own the fill timer. MatchmakingPolicy/queue orchestration owns full-roster early start and underfilled expiry.
- All values are server-authoritative and validated before services initialize.

### Field-name integration

The PR #90 branch uses `LobbyMinimumPlayers`, `LobbyMaximumPlayers`, `MatchMinimumPlayers`, `MatchMaximumPlayers` and `ThreatCount`. PR #102 currently uses `LobbyMinimumMembers`, `LobbyMaximumMembers`, `MinimumPlayers`, `MaximumPlayers`, `PreferredPlayers` and `MatchmakingFillSeconds`. The approved numeric values agree, but the schemas are not yet integrated. See issue #113.

PR #115 aligns the #102 source consumers to the PR #90 lobby/match field names. PR #116 adds PreferredPlayers=12 and MatchmakingFillSeconds=30 to the #90 source config. Both are draft child PRs; the candidate schemas now match, but issue #113 remains open until the stacks are integrated and verified. Do not merge the branches independently or create duplicate values without strict equality validation.

### Required tests

- Lobby occupancy accepts 1 and 24; rejects 0 and 25.
- Match roster accepts 2 and 12; rejects 1 and 13.
- Exactly one Threat and 1–11 Survivors are enforced.
- Preferred roster is 12; fill window is approximately 30 seconds.
- A full 12 starts immediately before timeout.
- A valid 2–11 roster starts at timeout.
- Zero/one valid players never launch.
- A 13–24 member social lobby is partitioned into complete groups and no match exceeds 12.
- Invalid or conflicting configuration prevents service initialization.

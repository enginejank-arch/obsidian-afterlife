# AFTERLIFE — RoleService API Contract v1.1

Status: Initial implementation committed; MatchPlace runtime integration pending.

## Purpose

RoleService assigns exactly one player-controlled Threat and all remaining players as Survivors. It performs fair random rotation with persistent cross-server history and idempotent MatchId selection.

## Map-specific threat identities

- ForgottenValley → ThreatRole = DisasterController.
- HollowForest → ThreatRole = Warden.

The shared role remains "Threat"; map-specific gameplay identity is stored separately as ThreatRole.

## Dependencies

- Players
- MultiplayerConfig
- Atomic RoleHistoryStore
- Optional Clock and Random

No in-memory fallback is permitted when persistent role history is unavailable.

## API

- AssignRoles(players, mapId, matchId, waitingSinceByUserId?)
- GetPlayerRole(player)
- GetAssignments(matchId)
- IsThreat(player)
- IsSurvivor(player)
- ClearAssignments(matchId)
- GetAssignmentHistory(userId)
- FinalizeMatch(matchId)
- Destroy()

## Fairness order

1. Players who have never been assigned Threat.
2. Players with the oldest LastThreatAt.
3. Players with the oldest verified lobby JoinedAt.
4. Random selection among the highest-priority tied group.

Randomness is server-owned. The client cannot choose or modify roles.

## Persistent commit

RoleHistoryStore:
- Reads per-user Version and history.
- Uses per-user DataStore UpdateAsync compare-and-commit.
- Uses a per-MatchId selection record to recover the same selected UserId after server restart.
- Rejects conflicting selections and retries version conflicts.
- Keeps the selection record until match cleanup calls FinalizeMatch.
- Stores long-term ThreatCount, LastThreatAt, and LastThreatMatchId per user.

## Assignment rules

- Match size must be within configured minimum and maximum.
- UserIds must be unique and connected.
- MapId must be supported.
- A player cannot be assigned to two active matches in the same server.
- Exactly one Threat and all remaining Survivors are committed together in memory only after persistent selection succeeds.
- Safe snapshots contain no Player instances.
- MatchService owns disconnect behavior after assignment finalization.

## Current implementation

src/server/Services/RoleService.lua
src/server/Services/RoleHistoryStore.lua

RoleService and RoleHistoryStore are committed but not yet instantiated by MatchPlaceBootstrap. MatchRuntimeService is prepared to call MatchService once the complete dependency graph is approved and wired.

## Remaining production work

- Wire RoleHistoryStore and RoleService into MatchPlaceBootstrap.
- Approve threat disconnect/rejoin policy.
- Define AI threat fallback in V1 or explicitly defer it.
- Ensure MatchService cleanup calls FinalizeMatch only after the match is safely Closed.

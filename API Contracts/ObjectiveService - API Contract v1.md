# AFTERLIFE — ObjectiveService API Contract v1

Status: Initial objective graph/progress module committed; per-player bounded interaction ledger added 2026-12-26. Map definitions and interaction adapters pending.

## Ownership

ObjectiveService owns objective definitions loaded from server map templates, objective state, dependency unlocks, progress, contributors, and escape-completion state.

## Map asset definition attributes

Each Folder or Configuration under the map's ObjectiveDefinitions folder must define:
- ObjectiveId: unique string
- Name: string
- Description: optional string
- ObjectiveType: Primary, Secondary, Preparation, FinalEscape, or Threat
- RequiredProgress: positive finite number
- RequiredPlayers: positive integer, default 1
- Dependencies: optional comma-separated ObjectiveIds
- IsFinalEscape: optional boolean

Dependency graph must be valid and acyclic.

## Required operations

- InitializeObjectives(mapId, matchId)
- SetRoster(matchId, userIds)
- UpdateProgress(player, objectiveId, amount, interactionId, matchId)
- CompleteObjective(matchId, objectiveId)
- FailObjective(matchId, objectiveId, reasonCode)
- GetObjectiveSnapshot(matchId, objectiveId)
- GetAllObjectiveSnapshots(matchId)
- GetOutcomeSnapshot(matchId)
- ClearObjectives(matchId)
- Destroy()

## Security

- Objective definitions come only from server-owned map templates.
- UpdateProgress is server-only; the caller must already have validated proximity, tool requirements, line of sight, and interaction state.
- Only roster members can contribute.
- Survivor objective types require the Survivor role; Threat objectives require the Threat role.
- Interaction IDs are idempotent per player within an objective; one player's identifier cannot suppress another player's distinct action.
- Idempotency storage is bounded to 256 interaction IDs per player per objective and 1,024 total per objective. A full ledger rejects new progress with InteractionLedgerFull rather than growing without bound.
- Progress is finite, positive, and capped at RequiredProgress.
- RequiredPlayers counts distinct contributors.
- Clients cannot submit arbitrary progress amounts directly.

## Current implementation

src/server/Services/ObjectiveService.lua

## Remaining production work

- Author real objective definitions for both maps.
- Implement world interaction validation and anti-exploit adapters.
- Add progress decay, interruption, sabotage, and failure conditions where approved.
- Add phase gating and map-specific objective state machines.
- Define exact win/escape conditions and integrate rescue/capture rules.

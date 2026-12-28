# Ruined Season — verified project status

**Baseline:** canonical repository `enginejank-arch/obsidian-afterlife`, `main` at `4708b13408afeca81df7b5400bbcb4c058093a0c`.  
**Launch integration gate:** [issue #105](https://github.com/enginejank-arch/obsidian-afterlife/issues/105).  
**Evidence level:** repository/source inspection only unless a test run is linked below.

## Current state

- The canonical vault contains the source snapshot, architecture, API contracts, five design-only map manifests and project decisions.
- Source index records WaitingRoom and MatchPlace bootstraps plus service modules. Source presence is not runtime proof.
- `default.project.json` and `match.project.json` exist and map the current source tree. No Studio/Rojo build was demonstrated in the audit environment.
- Five map manifests exist. Their current canonical snapshot is `manifestStatus: design-only`, `runtimeReady: false`, and required version/content fields remain TBD. This is correct fail-closed status, not a release-ready state.
- MatchPlaceBootstrap currently constructs transfer/admission, profile and monetization services, then starts arrival. It does not compose the complete MatchRuntimeService/MatchService/RoleService/MapLoader/ObjectiveService gameplay graph.
- Issue #95 describes missing operational cross-server queue worker, Forming-match fill, composite record/dispatch integration and restart/recovery tests.
- Issue #96 describes the MatchPlace composition requirement and explicitly requires party membership not to block Threat selection.
- Issue #105 is the integrated V1 release gate. Its current body records the full five-map, lobby routing, gameplay transaction, results/return and complete shop requirements.
- Canonical open PRs #99, #101, #102, #103 and #104 are drafts/unmerged at the inspected baseline; #99 and #102 have overlapping/conflicting changes and must be reconciled before integration. Do not merge blindly.
- Derived repository Afterlife contains additional implementation stacks. PR #28 centralizes shutdown ownership but remains a derived, unmerged change; reconcile its patch into canonical source only after reviewing parent PR #27 and affected bootstraps.
- The store/catalog/purchase stream remains owned by the designated store agent.

## Verification ledger

| Area | Evidence | Status |
|---|---|---|
| Canonical repo and main baseline | GitHub ref/tree at the SHA above | Verified |
| Source and Rojo JSON mapping presence | Current tree and file inspection | Verified structurally |
| Map identity matrix | Five manifest headers | Verified structurally |
| Map runtime readiness | All five manifests explicitly false | Not ready |
| MatchPlace runtime composition | Bootstrap inspection + issue #96 | Incomplete |
| Cross-server matchmaking | Issue #95; open implementation stack | Incomplete |
| Shop catalog/purchase journey | Issue #105 + store gate; final approvals/config absent | Incomplete |
| Luau parse/type/tests | No Luau toolchain in inspected environment | Not run |
| Rojo builds | Rojo unavailable in inspected environment | Not run |
| Roblox Studio/TestService | Studio unavailable in inspected environment | Not run |
| Multiplayer/teleport/DataStore/commerce | No demonstrated connected test environment | Not run |

## Known blockers

1. No local Codex CLI/repository checkout, Rojo, Luau CLI/analyzer, Selene, StyLua, Wally, Aftman, Lune or Roblox Studio was detected in the audit environment.
2. Roblox PlaceIds, production asset approvals, Creator Hub identifiers, SKU/pricing/grant definitions and commercial policies are not to be invented.
3. Five maps remain design-only until production content, version pins, controller/objective runtime and Studio acceptance are complete.
4. MatchPlace composition, cross-server matchmaking and end-to-end returns remain critical integration paths.
5. Harness scripts are structural checks only; they do not execute Luau or Roblox engine behavior.

## Resume protocol

Start with the current `main` ref and open PR/issue state, then compare this ledger with fresh repository evidence. This status document is a snapshot, not authority over newer commits, decisions or verified test results.

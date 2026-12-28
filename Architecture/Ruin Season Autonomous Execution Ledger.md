# Ruin Season V1 Autonomous Execution Ledger

**Last checkpoint:** 2026-12-28  
**Authority:** Owner's `RUIN SEASON — FULL AUTONOMOUS PROJECT AUTHORITY` directive.  
**Executable source authority:** this vault, as defined by `Games/Project 001 - Ruined Season/Source Code/README.md`.

## Current state

- V1 is not launch-ready. The current derived source checkout is `D:\Downloads\ruined season\ruined season`, branch `codex/ruin-season-integration-20261228`, commit `68f0bd9b`.
- MatchPlace bootstrap still passes nil for MatchService, MatchRuntimeService, MatchSnapshotPublisher, MatchResultsService, RewardService, ReturnToHubCoordinator and GameplayRuntimeService. The coordinator correctly rejects that incomplete composition.
- LobbyPlaceId and MatchPlaceId remain invalid zero sentinels. Do not infer or invent production topology from the open Studio sessions.
- All five map identities/manifests are present and all remain `RuntimeReady=false` pending authored ServerStorage templates and complete runtime bindings.
- Hollow Forest's open Studio place contains `Hollow Forest Greybox R1` with 297 descendants. Its `ProductionArtApproved=false`, `InteractionSystemsOperational=false`, and `RuntimeReady=false` attributes are correct for a prototype.
- A remote branch contains a proposed MatchPlace composition factory, but it is not integrated with the current checkout and has not been validated against current module revisions. It is a review input, not an authoritative implementation.

## Checkpoint work and evidence

- Read the owner's master execution directive and inspected the source authority, integration checkpoint, MatchPlace bootstrap, readiness coordinator, and Hollow Forest place.
- `npm run qa:verify` passed: all project paths and 84 registered test scripts were present and matched.
- The three Rojo project builds passed with the installed Rojo 7.8.1 binary. The default Aftman shim failed to locate its home directory; setting process-local `ROJO_BIN` to the pinned installed binary resolved the environment issue without changing global settings.
- The Lune runner/binary and standalone Luau compiler are not installed in this checkout, so no test-suite or compiler result is claimed.
- No Luau source or Studio content was changed.

## Next implementation sequence

1. Reconcile one MatchPlace composition factory against current service constructors and contract versions; wire it into bootstrap while failing closed for missing actual place configuration and approved runtime bindings.
2. Verify service start and reverse cleanup order, then run available contract and static checks.
3. Author Hollow Forest's production template and complete balance/runtime binding bundle. Keep readiness false until template and structural validation pass.
4. Continue through the remaining maps, Survivor/Threat systems, client experience, persistence, economy, assets, and release gates.

The derived-source counterpart is `Design/AutonomousExecutionLedger.md`.

## Source-checkout reconciliation — 2026-12-28

This checkpoint records the source state visible in the current local workspace; it supersedes older claims above about the derived checkout branch and head where they conflict. No implementation was copied or promoted during this reconciliation.

- The canonical vault Git checkout is `D:\Downloads\afterlife`, remote `enginejank-arch/obsidian-afterlife`, branch `main`, commit `3a6a7ddd7a6d0a0c025257cad0cb183d429671e1`. Its tracked working tree is clean; `.obsidian/` is untracked and was left untouched.
- The separate derived source checkout is `D:\Downloads\ruined season\ruined season`, remote `enginejank-arch/Afterlife`, branch `main`, at the same local commit `3a6a7ddd7a6d0a0c025257cad0cb183d429671e1`. Its tracked working tree is clean; `.obsidian/` is untracked and was left untouched. The repository owner differs from the sandbox user, so Git inspection used a command-local `safe.directory` exception; no global Git configuration was changed.
- A read-only inventory found the derived checkout has a much larger runtime graph, including `MatchPlaceCompositionFactory`, `MatchPlaceStartupCoordinator`, `GameplayRuntimeService`, results/return services, and additional gameplay modules. The canonical vault source snapshot still has the smaller 22-runtime-module baseline and its MatchPlace bootstrap only constructs backend, profile, monetization, and arrival services. Presence in the derived checkout is not evidence of compatibility, approval, vault integration, or runtime readiness.
- A remote heads refresh was attempted with `git ls-remote` but failed because the environment could not connect to `github.com:443`. Therefore current remote branch heads, PR state, issues, and Actions results were not refreshed and must not be inferred from local `main` or older ledger entries.
- The derived checkout's composition factory and exact constructor graph have not yet been reconciled against canonical vault contracts, owner decisions, or source hashes. Bulk copying it would cross the documented vault-authority boundary and could import incompatible contracts. The source decision remains blocked pending a local exact API/dependency comparison and current remote evidence when network access is available.

### MatchPlace composition compatibility check

The first bounded comparison confirms the current composition factory is not a drop-in integration for the vault source:

| Evidence | Result | Integration meaning |
|---|---|---|
| Derived `MatchPlaceCompositionFactory.lua` static requires | 61 service modules | Factory construction spans gameplay, results/rewards, return, client publication, map compilation, and persistence. |
| Required modules present by filename in canonical vault runtime | 7 of 61 | 54 required modules are absent from the canonical vault runtime tree. Same-name files are only candidates for comparison, not proof of compatible APIs. |
| Same-name service files in the two source trees | 20 compared by SHA-256; 0 identical | All shared module paths have source drift. Generic `new(dependencies)` signatures in several modules do not establish compatible dependency fields or lifecycle behavior. |
| Composition-specific missing canonical modules | Includes `GameplayRuntimeService`, `MatchResultsService`, `ReturnToHubCoordinator`, `MatchPlaceStartupCoordinator`, and client publication services | The documented MatchPlace contract and current vault implementation do not yet contain the full factory graph. |
| `API Contracts/MatchPlaceBootstrap.md` | Version 1.0, marked Proposed | It documents required ownership/order but does not approve or define the factory's 61-module concrete constructor bindings. |

This was a static filename, require, and content-hash comparison only. Constructor field-by-field and event-order compatibility remains unverified. No module was copied, no code test was run, and no Studio/runtime claim is made. The earlier “same local commit” observation refers to repository commit identity; it does not make the separately stored canonical project snapshot byte-identical to the root derived `src/` files.

The public API comparison now establishes these concrete deltas:

| Module | Canonical vault API | Derived checkout API | Compatibility finding |
|---|---|---|---|
| `RoleHistoryStore` | `GetSnapshot`, `GetMatchSelection`, `CommitSelection`, `GetHistory`, `ClearMatchSelection`, `Destroy` | Same named public methods | Names/signatures align in static inspection; 0-byte-hash match still means internals require review. |
| `RoleService` | `AssignRoles(players, mapId, matchId, waitingSinceByUserId?)` | Adds `roleEligibilityByUserId?` | Canonical MatchService passes the complete final roster and canonical RoleService considers every member; this permits OD-070 initial assignment by static source review. No canonical regression test currently proves a party member can be the sole Threat. Derived eligibility metadata must be reconciled with future Survivor-only backfill separately. |
| `MapLoader` | `LoadMap`, `GetTemplate`, `GetLoadedMap`, `DestroyMap`, `Destroy` | Adds manifest compilation/readiness, `SpawnPlayers`, and `GetLoadedMapData` | Derived callers rely on map context and spawn behavior absent from the vault API. |
| `ObjectiveService` | `SetRoster(matchId, userIds)` | Adds pause state, objective dependency failure propagation, and `MarkEscaped` | Derived match lifecycle/outcome callers need methods the vault service does not expose. |
| `MatchService` | Requires `DisconnectPolicy`; owns basic phase, result/reward resolution and cleanup | Requires hazard/controller, survivor/combat/threat, results, return, outcome and retry dependencies; adds disconnect/rejoin recovery and pending-finalization methods | This is a different service boundary, not a constructor-only wrapper change. |
| `RewardService` | `PlayerDataService + RewardPolicy`; `AwardMatchRewards(...)` | Durable results repository claims, fenced grant delivery, profile-load retry and grant status APIs | The reward data model and persistence ownership differ; adapting by renaming calls would break durability semantics. |
| `MatchRuntimeService` | Requires arrival, profile session and `MatchService` | Also requires `GameplayRuntimeService` and start-retry scheduler; manages gameplay publication and unwind | Canonical runtime lacks the derived graph and pre-start lifecycle dependencies. |

Static startup review found an immediate defect in the derived checkout's bootstrap: its `MatchPlaceStartupCoordinator` `Services` table omits `MatchThreatControllers` and `ReturnTransferBackend`, while `RequiredServiceNames` includes both. `MatchPlaceStartupCoordinator:Start()` rejects any missing required service before starting the order, so this graph cannot pass its own readiness check as written. The factory does return both objects in `composition.Services`; the bootstrap simply does not forward them. This is source-reviewed only; no execution or test reproduction was run. Independently, its `Config.MatchPlaceId` startup guard and private binding/readiness gates still fail closed until real PlaceId and approved content/bindings exist.

### OD-070 source and test-path clarification

The canonical owner register explicitly approves OD-070 (28 December 2026): any member of an intact admitted party may receive the sole Threat role during initial assignment, with remaining party members staying in the match as Survivors; OD-069 still forbids player role choice. The canonical vault `MatchService:InitializeMatch` passes the entire final authoritative roster to `RoleService:AssignRoles`, and `RoleService` ranks every supplied player as a candidate. Static inspection therefore finds no Survivor-only party exclusion in this path, so the initial-role behavior is present at source level. This does not verify atomic party transfer, backfill behavior, or runtime assignment.

The older matrix sentence claiming a dedicated `Design/OD-070-PartyRoleEligibilityReconciliation.md` and regression coverage is stale: that file does not exist in the canonical vault. The canonical `Source Code/test.project.json` registers 12 test paths, but only `tests/MatchmakingQueueServiceTest.server.lua` exists in the canonical source folder (11 registered paths are absent, including `RoleServiceTest.server.lua` and `MatchBackendPartyRoleEligibilityTest.server.lua`). No source test was executed. The derived checkout has different tests, but they are not canonical or current verification evidence.

### Derived branch identity correction — 2026-12-28

A second explicit Git-root check corrected the earlier local-branch observation above. `D:\Downloads\ruined season\ruined season` is on `codex/ruin-season-integration-20261228` at `d8f6c2676ca036e63e78f22e14381b6494f0cebd`, tracking `origin/agent01/map-manifest-compiler-port-2026-12-28` and 141 local commits ahead; local `main` is separately at `3b3b3a2d` tracking `origin/main`. Tracked source is clean and `.obsidian/` is untracked. The prior statement that the derived checkout itself was on `main` at `3a6a7ddd...` is superseded. Remote refs still could not be refreshed in this environment, so “ahead” is relative to the local cached remote-tracking ref, not a current GitHub comparison. Current vault checkout is `main` at `4affe44250179376d1c74b861637161259c0dd42` following its local sync commit. No source code changed in either checkout.

### Next exact action

Use the source traceability matrix and MatchPlace contract to stage a canonical import plan for the incompatible seven-module core and its 54 missing factory dependencies. The derived coordinator omission is a contained candidate correction, but it must be made in the selected integration lineage and accompanied by a canonical equivalent only after that lineage is reconciled. Preserve provenance and keep PlaceId sentinels and map `RuntimeReady=false` gates intact. Recheck remote heads/PR/CI when GitHub access is restored.

## Active continuation checkpoint — 2026-12-28

- Reconfirmed the canonical vault source and derived checkout are different revisions. The derived checkout is `D:\Downloads\ruined season\ruined season`, branch `codex/ruin-season-integration-20261228`, based on `origin/agent01/map-manifest-compiler-port-2026-12-28`; it reports 17 local commits ahead. The inherited untracked `.obsidian/` directory was left untouched.
- Re-read the owner's authored V1 blanket approval and the Hollow Forest manifest/template contract. Hollow Forest still has unresolved version pins, runtime resource mappings, interaction tuning, approved controller/effect bindings, and production template evidence. The current map dossier remains `runtimeReady: false`; the Studio visual pass is explicitly prototype-only. No readiness flag was weakened.
- Current derived-checkout `npm run qa:verify` passes: both runtime mappings have no duplicate paths, all mapped paths exist, 84 test source scripts are registered, and required cross-agent coverage is present.
- Current derived-checkout `npm run qa:build` passes for `default.project.json`, `match.project.json`, and `test.project.json` using the installed Rojo 7.8.1 binary via process-local `ROJO_BIN`.
- `npm run qa:syntax` cannot run meaningfully because `luau-compile` is unavailable. The runner reports each file as failed when the compiler executable cannot be spawned; this is an environment/tooling limitation, not a set of Luau compiler diagnostics. Lune is also unavailable, so TestEZ suites were not executed.
- No runtime source or Studio content was changed during this checkpoint. A production Hollow Forest template was not created because the current design manifest and runtime content contract still contain unresolved values and the available map-place model is expressly a prototype, not the shared MatchPlace ServerStorage template.

### Next implementation increment

Reconcile the derived runtime graph against the canonical vault source and exact current contracts, then construct MatchPlace services through an explicit composition factory. Preserve fail-closed place configuration and map readiness. After composition is complete, author Hollow Forest's versioned template and balance/config bundle from the approved dossier, validate its marker/resource/objective crosswalk, and keep runtime readiness false until actual validation evidence exists.

### QA syntax-tool handling correction — 2026-12-28

The derived-checkout syntax runner now distinguishes an unavailable `luau-compile` executable from source diagnostics. It exits with status 2 and writes a single `status: blocked` artifact containing the executable lookup error; real compiler diagnostics still produce per-file failures. Verified the blocked result against all 231 scanned Lua/Luau files (`ENOENT`, zero compiler diagnostics), then reran `npm run qa:verify` successfully. All three Rojo builds remain successful. Lune and `luau-compile` are still absent, so syntax compilation and the registered test suite remain unverified.

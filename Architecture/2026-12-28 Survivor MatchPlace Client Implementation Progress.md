# Survivor MatchPlace Client — Implementation Progress

**Date:** 2026-12-28  
**Workstream:** Agent 4 — Survivor Gameplay and Client Experience  
**Status:** Client/transport foundation expanded in draft PR #62; runtime integration and Studio verification remain open.

## Current implementation

Game repository: `enginejank-arch/Afterlife`  
Implementation branch: `codex/rs-survivor-client-experience`  
Current implementation head: `c7d7615241a6179c0c320eb78bc4a87bb1044212`  
Draft PR: https://github.com/enginejank-arch/Afterlife/pull/62  
Parent stack: PR #37 (`codex/rs-combat-service`), itself stacked on PR #36.

### Client state and presentation

- `src/match/client/MatchClientState.lua`: validates the OD-071 snapshot, notification and response envelope baseline; rejects stale or mismatched identity/revision data; deduplicates notification EventIds; rejects future-phase notifications; accepts a same-revision snapshot after a notification when the stored snapshot is older; preserves numeric/string MapVersion values.
- `src/match/client/MatchClientController.client.lua`: responsive map/phase, server-assigned self role/participation, condition/health/status and read-only inventory/carry HUD, exact remote-folder discovery, preferred-input hints and an accessibility-preferences panel.
- `src/match/client/MatchClientSettings.lua`: local-only session settings for text scale, high contrast, captions, reduced motion, low effects and audio preferences. Settings are not persisted across sessions and are not yet connected to all downstream audio/effect/caption systems.

### Server transport and self-only providers

- `src/server/Services/SurvivorClientSnapshotProviders.lua`: provides service-owned self-only SurvivorState and Combat projections plus an optional read-only Inventory projection. Survivor state exposes self role/participation/revisions; Combat exposes self health/max health/status IDs/remaining time; Inventory exposes ItemId/Quantity/carry weight/revision only. Providers omit UserId, UniqueId, metadata, policy and internal effect IDs, and fail closed on phase-revision mismatch.
- `CombatService:GetParticipantCombatSnapshot(matchId, player)` validates the invoking player and omits internal UserId, PolicyVersion and SourceEffectId. Snapshot projection validates health bounds, participation state and active status presentation fields.
- `SurvivorStateService:ApplyMatchPhase` and `CombatService:ApplyMatchPhase` now reconcile monotonic phase revisions idempotently. Survivor participant state revisions advance with phase changes. Combat effects/new revives are gated to Active/Escalation/FinalObjective, and pending revives are cancelled on non-combat phase transitions. Effects, revives and self snapshots fail closed during Survivor/Combat phase fan-out drift. Previously committed effects and cancelled revive request IDs remain idempotent across phase changes.

### Server transport foundation

- `src/server/Services/MatchRemoteProvisioner.lua`: idempotently provisions the five OD-071 RemoteEvents under the protocol document's proposed `ReplicatedStorage/RuinedSeasonRemotes` folder. It validates all existing names/classes before creating missing instances and fails closed on collisions.
- `src/server/Services/MatchSnapshotPublisher.lua`: creates versioned snapshots from server-derived match context and registered domain providers. Notifications require a domain-owner `ProjectSafeNotification` projection; raw state cannot be forwarded directly. Notification envelopes now include complete pinned MatchId/MapId/MapVersion/MatchConfigVersion/PhaseRevision identity. `PublishAll` continues independent domains after a provider gap and reports all failures instead of starving later providers.
- The modules are reusable and mapped into MatchPlace through the existing services folder. They are **not yet composed by MatchPlaceBootstrap**.

### Screen crosswalk

- `Design/SurvivorClientScreenContract.md` maps all 17 planned screens to their authoritative service owners, privacy boundaries, map-specific presentation requirements and current blockers. It distinguishes proposed mechanics from approved runtime behavior.

### Registered tests

- `tests/SurvivorClientSnapshotProvidersTest.server.lua`: self-only projection, private-field omission, invalid caller and phase mismatch rejection.
- `tests/MatchClientStateTest.server.lua`: snapshot identity/revision fencing, duplicate snapshots/events, stale notification, map/protocol mismatch, phase conflict and response status validation.
- `tests/MatchSnapshotPublisherTest.server.lua`: server context, provider registration, safe snapshot projection, notification projection and unavailable domain behavior.
- `tests/MatchRemoteProvisionerTest.server.lua`: exact remote set, idempotence, class-collision fail-closed behavior and no partial provisioning.
- `tests/MatchClientSettingsTest.server.lua`: local preference defaults, accepted/rejected values, change notifications and destroyed-state behavior.\n- `tests/SurvivorObjectiveSnapshotProviderTest.server.lua`, `tests/SurvivorShelterSnapshotProviderTest.server.lua` and `tests/SurvivorClientPublicationBridgeTest.server.lua`: filtered objective/shelter read models, safe event routing, identity fencing and cleanup.
- Existing `SurvivorStateServiceTest` and `CombatServiceTest` now cover phase revision reconciliation, self-only combat projection, terminal-phase effect rejection and revive cancellation.
- `match.project.json` and `test.project.json` were updated. The test project contains 34 unique registered test entries. Registration is not evidence of test execution.

## Authority and safety boundaries

- Client never creates remotes or writes role, health, damage, inventory, item count, objective progress, resource yield, placement success, escape, winner, reward, profile, lease or transfer state.
- Client never sends a mutation intent in this increment.
- Only explicit service-owned self-only SurvivorState/Combat and read-only Inventory projections are rendered. The invoking player's server-assigned Role is displayed; Threat-role clients hide Survivor-only condition/inventory panels. All other domain payloads remain opaque until their owners provide safe schemas; no guessed objective, resource, crafting, shelter, hazard, extraction, result or reward fields are displayed.
- The publisher only accepts registered server-side domain providers. Each provider must return a safe projection; notification projection is domain-owner controlled.
- MatchIntent and MatchStatusRequest are provisioned but currently have no handlers. The client cannot yet request a recovery snapshot if its initial server push is missed; no request envelope or RequestId encoding has been guessed. They must not be treated as implemented request paths.
- Ping remains gated on PingService composition/readiness/policy. Generic ItemUse remains disabled pending an approved UseItemCoordinator and effect contract.
- No hidden positions, private transfer data, profile/lease tokens or arbitrary participant state may be published.
- The settings module is local session state only. It does not persist preferences. Text scale and contrast affect the current HUD; Music/SFX preferences apply when matching SoundGroups exist. Captions/reduced-motion/low-effects preferences are stored for downstream systems, but those full presentation pipelines are not yet integrated.

## Map-specific client research

The five map/threat experiences require distinct presentation rather than a generic reskin:

- Hollow Forest / Warden: stealth, tracking counterplay and facility restoration; preserve silhouette/telegraph readability against forest/outpost dressing.
- Rookery Fairgrounds / Bellman: misdirection and sound verification; use real landmark cues and never fake objective markers.
- Ashglass Foundry / Breaker: visible committed attack lanes, machinery and route restoration; smoke/glow cannot erase interaction or threat telegraphs.
- Forgotten Valley / Tempest: storm forecasts, power/flood-control mitigation and high-ground evacuation; controller is environmental, not a physical monster.
- Cinderline Ridge / Wildfire: firebreaks, water systems, smoke and evacuation; fire/smoke cues need reduced-effects and non-color-only equivalents.

These are design requirements/research findings, not proof that the maps or corresponding domain snapshot contracts are runtime-ready.

## Coordination and blockers

- PR #64 (Agent 1 forward runtime integration plan) is documentation-only at its current head. It confirms Agent 1 owns MatchPlace composition and that the service graph, results/return branches and several service schemas remain under reconciliation. The inspected MatchService changes Phase but does not yet increment or publish PhaseRevision; Agent 1 has been notified.
- Agent 4 posted implementation handoff comments on PRs #37, #59 and #64 asking Agent 1 to compose the remote/publisher modules and asking service owners for stable domain names, revision ownership and safe payload projections.
- PR #51/#59 both modify MatchRuntimeService; Agent 1's reconciliation plan identifies this as a shared-file conflict. Agent 4 has not edited that service.
- PR #54/#58 objective/resource transaction boundaries, #59/#60 catalog/recipe/MapVersion differences and #59/#61 shelter/buildable manifest differences remain owner-boundary conflicts. The read-only Inventory projection uses the byte-identical GetInventorySnapshot API present on #37/#59. Inventory starts at Revision=0; the snapshot protocol now accepts non-negative DomainRevision values, so the empty inventory is published at revision 0. InventoryService and its expectedRevision semantics are unchanged; notifications remain positive-revision committed events.
- Agent 3's PR #63 identifies unresolved physical resource-node to ResourceId mapping and Rookery ITEM_INCIDENT_LEDGER catalog meaning. Do not create resource/crafting UI around unresolved IDs.

## Verification status

- PR #62 is open draft and unmerged. Latest GitHub snapshot reports `mergeable=true`; this is a repository mergeability calculation, not test or runtime evidence.
- GitHub compare at the current head reports 268 commits ahead, 0 behind, and 25 changed files relative to the declared #37 parent. This is the complete stacked ancestry, not 268 Agent 4-only commits.
- GitHub Actions run #7 (`52267562567`) completed successfully on the current head. Its job steps all passed: pinned Luau CLI installation, pinned Rojo CLI installation, all three Rojo project builds, compilation of every source/test file, and registered test-path validation. The PR has no separate combined-status entries.
- No Luau execution, Rojo build, Studio run, multiplayer session, cross-device playtest or human playtest has been performed.
- The authored and registered contract tests have not been executed. No pass is claimed. `test.project.json` parses with 31 unique test entries and no duplicate test paths; all Agent 4 test scripts are registered.
- The remote/publisher modules and self-only Survivor/Combat/optional Inventory providers are not yet wired into MatchPlaceBootstrap; live snapshots will not arrive until Agent 1 composes them, adds the currently missing MatchService PhaseRevision, forwards committed phase transitions in SurvivorState → Combat → Threat order, registers the providers, and implements a safe initial/reconnect status recovery path.

## Re-evaluated next work order

1. Agent 1 composes MatchRemoteProvisioner and MatchSnapshotPublisher into the canonical MatchPlace root after confirming lifecycle and dependency ordering; register the self-only SurvivorState and Combat providers, plus Inventory when its service is ready.
2. Domain owners provide versioned safe snapshot and notification projections for Objectives, Resources, Crafting, Shelter, Hazards, Escape, Results and Rewards. SurvivorState, Combat and read-only Inventory projections are implemented; Role is included only for the invoking player.
3. Build Survivor HUD panels from those exact projections, preserving map-specific Monster/Disaster differences and privacy rules.
4. Add MatchIntent and MatchStatusRequest handlers only after payload, authorization, retry, idempotency, reason-code and rate-limit contracts are finalized.
5. Complete touch/gamepad/keyboard interaction, captions, audio, reduced-effects and focus navigation; connect session preferences to actual presentation systems.
6. Run the full registered test harness, Luau analysis and Rojo builds, then execute 1v1 and 1–11 Survivor Studio scenarios on all five maps.
7. Reconcile the final source stack and verify all test mappings before promoting PR #62 beyond draft.


## Latest implementation audit — 2026-12-28

The latest pass corrected three transport/state issues:
1. MatchNotification previously omitted MapId and MatchConfigVersion even though the client validates the pinned identity. Publisher now includes both fields; client also accepts numeric MapVersion notifications without coercion.
2. A notification could advance a domain revision before its corresponding snapshot arrived. The reducer now accepts the same revision snapshot if its stored snapshot is older, while preserving duplicate-snapshot idempotency and rejecting future-phase notifications.
3. MatchSnapshotPublisher:PublishAll previously stopped at the first unavailable provider. It now attempts every registered domain, aggregates failures, and does not claim full success when one provider is unavailable.

Additional safety:
- CombatService now rejects effects/revives while SurvivorState and Combat phase revisions are temporarily inconsistent. Self combat snapshots already fail closed on the same drift.
- Combat snapshot providers validate finite health bounds, known role/participation states, and active status presentation shape before projection. MatchRemoteProvisioner also rejects duplicate names for approved remotes, not just wrong classes.
- The client shows the invoking player's server-assigned role through a one-time reveal card (touch/keyboard/gamepad dismissible, auto-dismiss) and hides Survivor-only condition/inventory panels for Threat-role clients. A dedicated read-only Inventory screen lists ItemId/Quantity stacks and carry weight; no equip/use/drop mutations are exposed. Combat health/status is rendered only when its ParticipantStateRevision matches the self SurvivorState StateRevision and both domain phase revisions match the Match HUD. Cached snapshot/notification payloads are recursively frozen.
- Inventory's initial empty snapshot is now supported at DomainRevision=0 without changing InventoryService. The optional Inventory provider may be registered when its owning service is ready.

## Immediate blockers

- Agent 1 still owns MatchPlaceBootstrap and MatchService composition. PhaseRevision fan-out, provider registration, remote lifecycle and status recovery must be implemented in the canonical composition branch.
- OD-071 does not define an exact MatchStatusRequest envelope or RequestId encoding/retention. The client must not invent one. The composition owner must either implement a server push lifecycle that cannot race the client subscription or request an owner-approved request schema.
- No remaining initial Inventory revision blocker; the zero-based snapshot semantics are documented in the protocol contract.
- Objective/resource/crafting/shelter/hazard/escape/results/reward safe projections and domain revisions remain service-owner gates.
- No Luau test runner or Studio environment is available in this execution; authored/registered tests remain unexecuted.


Latest client integrity additions:
- Domain payloads are recursively frozen in the client cache; response/notification metadata is frozen as well.
- Combat presentation waits for matching self participant and phase revisions across the SurvivorState and Combat snapshots, avoiding mixed-revision health/status display.
- Remote provisioner fails closed on duplicate approved remote names before creating any missing remotes.
- Numeric MapVersion notification acceptance and notification→snapshot same-revision reconciliation are covered by registered tests.


Latest validation checkpoint:
- Current game branch head: `10dd8dd77fcde17bac34022e2551cd5593e3e8d2`; 176 commits ahead, 0 behind, 19 changed files relative to the #37 parent branch.
- `test.project.json` parses with 31 unique registered test entries; no duplicate paths; all ten Agent 4 test suites are registered.
- GitHub combined status has no entries and the pull-request workflow query has no runs for this head. No CI pass is claimed.
- No Luau execution, Rojo build or Roblox Studio test has been run.


Zero-based initial revision clarification:
- MatchSnapshot DomainRevision accepts non-negative integers; 0 is a valid initial snapshot before the first domain mutation.
- MatchNotification DomainRevision remains positive because notifications represent committed domain events.
- This resolves InventoryService's initial empty snapshot without changing its revision or transaction semantics.
- Regression tests cover state reducer acceptance, publisher delivery and the self-inventory provider at revision 0.


Read-only Inventory screen addition:
- The HUD inventory summary is now an accessible activation target that opens a dedicated inventory panel.
- The panel lists all server-projected ItemId/Quantity stacks in a scrolling view, shows carry weight/capacity, and labels the screen read-only.
- Touch-sized close control, keyboard/gamepad activation and text-scale/high-contrast styling are included.
- Equip, unequip, use and drop actions remain disabled until their owning transaction contracts are approved.


Role reveal screen addition:
- First self-role snapshot opens a server-authoritative role/map reveal card; it never offers role selection.
- The card auto-dismisses and supports a 44px Continue action plus keyboard/gamepad dismissal.
- Reduced Motion disables its entrance tween; high-contrast and text-scale settings affect the card.


## Cross-agent integration checkpoint — 2026-12-28

Agent 1 has opened draft PR #69 (GameplayRuntimeFactory) as a child of the #67 lifecycle stack. It constructs a per-match gameplay service graph and validates five-map readiness, but does not yet wire the factory or core MatchService/results/reward/return/publisher graph into MatchPlaceBootstrap.

Current Agent 1 P0 blockers surfaced in PR #69:
- MatchRecord/MatchBackend/TeleportData do not yet durably carry MapVersion, MapVersionBundle, RosterRevision and per-player transfer-attempt identity; the factory intentionally rejects incomplete records.
- ReturnToHubCoordinator requires missing ReturnTransferBackend.ReconcileReturnAttempt; ReturnArrivalService requires missing ReturnDestinationPolicy.ValidateArrival; the retry callback signature between ReturnArrivalService and ReturnRetryScheduler is incompatible.
- GameplayCatalog and ThreatAbilityCatalog remain DesignOnly; exact map versions, production PlaceIds and external store/policy configuration remain unresolved.
- Agent 3 physical map authoring still needs exact ProtectedVolumes and stable interaction marker/instance mappings.
- Agent 2 still owns final Threat/outcome coordinator integration.

Agent 4 supplied exact #62 transport/provider constructor and phase fan-out APIs in comments on PRs #65 and #69. The #65 publisher branch still uses an incompatible `AfterlifeRemotes` folder and nested EventType payload; it must be reconciled to OD-071 and #62's generic publisher/provisioner before final composition. No shared Agent 1 branch was modified by Agent 4.


## Survivor Objective Board implementation

Agent 4 added `SurvivorObjectiveSnapshotProvider` and a read-only Objective Board:
- Provider is optional in `SurvivorClientSnapshotProviders.new` when ObjectiveService and RoleService are supplied; it is scoped to one MatchId and subscribes to ObjectiveService.ObjectiveChanged.
- The board exposes only the invoking Survivor's visible Primary, Secondary, Preparation and FinalEscape objectives. Available/InProgress/Completed are visible; Failed remains visible only if previously visible. Locked and Threat objectives are omitted.
- Projected fields are ObjectiveId, Name, Description, ObjectiveType, State, CurrentProgress, RequiredProgress and RequiredPlayers, plus active/completed/failed aggregates.
- Dependencies, ContributorUserIds, timestamps, hidden graph state and EscapeUpdated user identities are never projected.
- Snapshot DomainRevision starts at zero and increments for visible objective events. The provider returns an empty ineligible snapshot to Threat clients at revision zero.
- Client screen is read-only, scrollable, supports high contrast/text scale/gamepad/touch, and is shown only during Preparation/Active/Escalation/FinalObjective. Objective interaction mutations remain disabled.
- Test suite `SurvivorObjectiveSnapshotProviderTest` covers hidden graph filtering, role gating, per-match revision isolation, visible failure retention, escape-event privacy, map fencing and cleanup.
- Agent 3 review is requested on PR #59. Agent 1 must register DomainType `Objectives`, publish it to admitted Survivors after ObjectiveChanged, and destroy the provider on match cleanup.


Latest objective-board validation checkpoint:
- Current #62 head: `54d0148ccacfc38f5fb5675fbaa14c4a565deb15`; compare is 223 commits ahead, 0 behind the declared #37 parent, 26 changed files.
- Test project JSON parses with 32 unique registered test entries, no duplicate paths; the Objective provider suite is registered.
- GitHub combined status contains no entries and the pull-request workflow query returns no runs. No CI pass is claimed.
- No Luau execution, Rojo build or Roblox Studio run has occurred.


Participation-state UI refinement:
- Active/Revived/Downed Survivors retain health/status and read-only inventory/objective panels.
- Eliminated/Escaped Survivors retain their server-confirmed state label but lose in-play inventory/objective/health panels.
- Objective Board is limited to Preparation/Active/Escalation/FinalObjective. No revive eligibility/progress overlay or escape-attempt UI is invented.

Combat branch reconciliation:
- #62 now requires contiguous PhaseRevision advancement (current + 1) in both SurvivorStateService and CombatService; skipped revisions return PhaseRevisionGap.
- CommitRevive re-reads both participants immediately before commit, checks matching phase revisions, Survivor roles and active reviver/downed target states; effects, BeginRevive, CommitRevive and self snapshots fail closed during Survivor-first fan-out.
- Agent 2's canonical Threat/results branch (#40, `codex/agent2-threat-runtime-match-completion`) has a newer CombatService/MatchService than #62 and does not yet contain these Agent 4 service deltas. A detailed port request is posted on PR #40. Do not merge the #62 CombatService copy over the newer Agent 2 branch.
- Agent 1 PR #69 also contains older divergent ThreatAbilityRuntime/ThreatMovementService/MatchService copies; Agent 2 requested final composition be based on the Agent 2 branch after service reconciliation. Agent 4 posted the publisher/provider integration API handoff on PR #69.

Latest checkpoint:
- #62 compare: 234 commits ahead, 0 behind its declared #37 parent, 21 changed files.
- Test project parses with 33 unique entries and no duplicate paths; all eight Agent 4 test suites are registered.
- Combined status has no entries and the pull-request workflow query returns no runs. No CI pass, Luau execution, Rojo build or Roblox Studio run is claimed.


Publisher live-update handoff:
- SurvivorStateService and CombatService expose no generic Changed BindableEvent in the current stack. Agent 1 must publish SurvivorState/Combat from authoritative successful mutation call sites and after phase fan-out.
- InventoryService exposes InventoryChanged; ObjectiveService exposes ObjectiveChanged. The provider must be constructed before the ObjectiveChanged publisher listener so its per-match DomainRevision advances before PublishDomain.
- PublishAll is required after full match admission/reconnect once server-derived context exists. Provisioning remotes alone does not deliver initial state.
- Agent 1 received this wiring contract in comments on PRs #65 and #69 and in Design/MatchClientProtocolIntegration.md.

Latest #62 checkpoint:
- Head `bd5e1c64a5b6f2cfd9d8926185f36c649d345417`; compare 237 ahead, 0 behind declared #37 parent; 21 changed files.
- PR mergeability latest reports false (flag has fluctuated).
- Test project parses with 32 unique entries, no duplicate paths. Combined status has no entries; no pull-request workflow runs found. No CI, Luau, Rojo or Roblox Studio execution is claimed.


## Publication bridge helper

Agent 4 added `SurvivorClientPublicationBridge` to reduce Agent 1's live update integration work:
- Constructor: `SurvivorClientPublicationBridge.new({ Publisher, InventoryService, ObjectiveService, GetPlayerMatchContext, GetPlayersForMatch, IsPlayer? })`.
- Subscribes to InventoryChanged and ObjectiveChanged. Inventory publishes only to the changed admitted player. Objective updates publish to admitted players in the matching MatchId after revalidating each player's current context.
- Exposes `PublishAll(player)` for initial admission/reconnect and `PublishParticipant(player, "SurvivorState"|"Combat")` for successful mutation call sites/phase fan-out.
- Disconnects both event subscriptions on `Destroy()`; explicit publication after destroy returns BridgeDestroyed.
- Registered `SurvivorClientPublicationBridgeTest` covers event routing, admission/match fences, allowed domain types and cleanup.
- Agent 1 must construct snapshot providers before the bridge, register provider domains with MatchSnapshotPublisher, call bridge:PublishAll after admission, call PublishParticipant after authoritative SurvivorState/Combat commits and phase fan-out, and destroy the bridge at runtime cleanup. This helper is not yet wired into MatchPlaceBootstrap.

Latest #62 checkpoint:
- Head `37a1fa938f908d35f53d88d73c0ddd577cfd75a8`; compare 243 ahead, 0 behind declared #37 parent; 23 changed files.
- PR mergeability latest reports true. Test project parses with 33 unique entries, no duplicate paths; all nine Agent 4 suites are registered.
- Combined status has no entries and no pull-request workflow runs found. No CI, Luau, Rojo or Roblox Studio execution is claimed.


Obsidian documentation synchronization:
- OD-071 and this Agent 4 progress record are carried on current-main draft PR #132: https://github.com/enginejank-arch/obsidian-afterlife/pull/132
- Earlier behind-main PR #129 was closed as superseded; no owner decision or progress record was dropped.


## Self-owned Shelter Board candidate

Agent 4 added `SurvivorShelterSnapshotProvider` and a read-only MY SHELTERS screen:
- Server-side provider queries map shelter regions through injected `GetShelterRegionIds(player, matchContext)`, then calls `ShelterService:GetStructuresInRegion(regionId)`.
- Only structures with `OwnerUserId == player.UserId` and matching MatchId are projected.
- Client receives BuildableId, RegionId, Health, MaximumHealth, State and per-structure Revision only. OwnerUserId, StructureId, Transform, CreatedAt, DefinitionVersion and Instance are omitted.
- Per-owner DomainRevision advances only on PlacementCommitted, StructureDamaged and StructureRepaired. PlacementReserved is ignored.
- SurvivorClientPublicationBridge optionally subscribes to the match-scoped ShelterService.StructureChanged event and publishes Shelters to admitted players in the match.
- Candidate is read-only; no placement/repair mutation is enabled. Agent 3 review is pending on PR #61, including canonical ShelterZones region-ID source and MapVersion type reconciliation.
- Added SurvivorShelterSnapshotProviderTest and composition/publication coverage; ten Agent 4 suites are registered.

## Static CI verification

- Added `.github/workflows/luau-validation.yml`, pinned to official Luau CLI 0.751 with a SHA-256-verified Linux archive.
- Current head passed GitHub Actions run #3 (`52267138562`): 105 Luau files compiled; `default.project.json`, `match.project.json` and `test.project.json` all built successfully with Rojo 7.8.1; 34 unique registered test paths were verified present.
- This is static syntax/project validation only. It does not execute Roblox server tests or replace Rojo build, Studio, multiplayer or human playtesting.

Latest #62 checkpoint:
- Head `b132e9a895a16be9a9dd0c2fc19acd665fa9c7d3`; compare 263 ahead, 0 behind declared #37 parent; 26 changed files.
- PR mergeability latest reports true. Combined status contains no separate status entries; the Luau validation workflow completed successfully.


Latest CI extension:
- Pinned Rojo CLI 7.8.1 and verified the official Linux archive SHA-256 before use.
- Run #3 successfully built all three project outputs: default 787 KB, MatchPlace 832 KB and test place 956 KB.
- The workflow still does not execute Roblox server test scripts or Studio playtests.


## Latest verified checkpoint — 2026-12-28 01:36 PST

This section supersedes the older status snapshots above where their head SHA, test count, CI or mergeability differs.

- Game PR #62: https://github.com/enginejank-arch/Afterlife/pull/62 — open, draft, unmerged; GitHub currently reports mergeable.
- Current game head: `c7d7615241a6179c0c320eb78bc4a87bb1044212`; declared base is `codex/rs-combat-service` at #37. Compare reports 268 commits ahead, 0 behind, 25 changed files across the complete stack.
- GitHub Actions run #7 (`52267562567`) passed. All job steps succeeded: pinned Luau CLI 0.751, pinned Rojo CLI 7.8.1, builds of all three Rojo projects, Luau compilation of 105 source/test files, and validation of 34 unique registered test paths. The test scripts themselves were not executed.
- Client now includes a server-authoritative role reveal; map/phase and self participation/condition HUD; read-only inventory, filtered objective and self-owned shelter boards; results/return placeholders; device hints; accessibility settings; and state gating so terminal participation states do not retain in-play panels.
- Server-side reusable modules include the five-remote provisioner, safe snapshot publisher, self-only Survivor/Combat/Inventory projections, filtered Objective/Shelter projections and a publication bridge. The publisher and bridge are not yet wired into `MatchPlaceBootstrap`.
- The 17-screen crosswalk and all five map-specific Survivor presentation briefs are documented. It explicitly marks physical resource-node mappings, shelter-region/MapVersion mismatches, objective interaction markers, threat cue payloads, extraction, results and rewards as incomplete or owner-gated. No map is certified runtime-ready by this client PR.
- PR #69 is the current Agent 1 composition workstream, but its latest comments identify service-version divergence with Agent 2's newer Threat/runtime branch. The Agent 4 publisher/provider integration contract is posted there; no claim is made that composition is complete.
- Shelter Board is still a candidate read-only projection. Agent 3 has not confirmed the canonical shelter-region resolver/field allowlist. The inspected ShelterService branch currently requires string MapVersion while the client protocol/provider tolerate numeric or string MapVersion; reconcile the canonical type before composing the shelter provider.
- PR #132 in the Obsidian vault carries OD-071 and this progress record: https://github.com/enginejank-arch/obsidian-afterlife/pull/132. It is open, draft and unmerged. Earlier PR #129 was closed as superseded by #132; no longer treat #129 as the active documentation PR.

### Remaining critical sequence

1. Agent 1 reconciles its MatchPlace composition against Agent 2's current Threat/results branch, then provisions remotes, constructs the publisher/providers/bridge, registers domains, sends initial safe snapshots after client subscription, publishes after committed state changes and destroys subscriptions on match cleanup.
2. Agent 1 supplies monotonic MatchService PhaseRevision and ordered SurvivorState → Combat → Threat phase fan-out before publication.
3. Agent 3 resolves and confirms shelter region identity, MapVersion scalar and safe field allowlist; do not elevate the Shelter Board candidate to production UI before that review.
4. Domain owners finalize safe resource, crafting, hazard/telegraph, extraction, results and reward projections and their revision/event contracts.
5. Implement recovery request handling only after exact OD-071 request payload, nonce retention and rate-limit details are approved; do not invent them.
6. Execute registered server tests in a real supported Roblox harness, then Studio 1v1 and 1–11 Survivor scenarios on each of the five maps, including touch/gamepad/keyboard/accessibility checks.
7. Reconcile the full stacked branch and promote PR #62 beyond draft only after composition, owner reviews and runtime verification are complete.

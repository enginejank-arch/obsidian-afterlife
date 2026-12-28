# Agent 4 — Client Experience and Presentation Crosswalk

**Date:** 2026-12-28  
**Implementation branch:** `codex/agent4-client-experience-completion-2026-12-28`  
**Base:** PR #65 (`codex/afterlife-match-snapshot-publisher-v1`), stacked after PR #62.  
**Owners:** Agent 4 client presentation; Agent 1 lobby/MatchPlace composition and publication; Agent 2 Threat gameplay/outcomes; Agent 3 physical maps and authored marker contracts.

## Scope and authority

The client is a presentation and input layer. It consumes server-projected state and submits only owner-approved intent. It does not decide role, target validity, damage, cooldown completion, objective progress, resource costs, inventory transactions, extraction, results, rewards or teleport completion.

Do not enable an interaction because a RemoteEvent exists. Each mutation requires an owner-approved request schema, validation path, idempotency identity, retry semantics and response contract.

## Screen/state crosswalk

| Player journey state | Current presentation / source | Owner and remaining gate |
|---|---|---|
| Junction entry | Existing lobby client architecture remains separate from MatchPlace HUD. | Agent 1: lobby screen composition and actual navigation wiring. |
| Party creation / party continuity | No MatchPlace client replacement. | Agent 1: party client and approved party membership/leader contracts. |
| Matchmaking / queue | No match HUD queue controls. PR #69 explicitly keeps queue admission fail-closed because dispatch has no consumer. | Agent 1: queue dispatch consumer and client request/response contract. |
| Transfer / loading | MatchPlace HUD begins in a truthful connecting/waiting state; local loading is not treated as admission. | Agent 1: durable transfer and admission lifecycle; explicit loading status projection remains needed. |
| Match arrival / recovery | Client discovers the canonical server-created remote folder; publisher/bridge are not yet composed in PR #69, so live arrival/reconnect is not verified. | Agent 1: instantiate MatchRemoteProvisioner, publisher and bridge before admission; add status-request handler and recovery response. |
| Role reveal | Dedicated one-time card; consumes recipient-projected Match.Payload.OwnRole with self SurvivorState.Role fallback. PR #71 adds MatchClientRoleSnapshotProvider, which validates the invoking player against the pinned roster/RoleService and emits only OwnRole at RosterRevision. | Agent 1: register the provider as the Match domain and publish it before role reveal; do not expose global roster roles. |
| Preparation | Phase label; Survivor panels appear only after self role/participant projection is present. | Agent 1/2: phase fan-out and domain providers. |
| Active gameplay | Read-only health/condition, combat, inventory, filtered objective and candidate self-owned shelter boards are implemented. They remain unavailable until the provider/bridge graph is composed in MatchPlace. | Agent 1/2/3: compose providers and confirm shelter/resource projections; mutation controls remain disabled until server contracts are approved. |
| Escalation | Phase label and in-play panels remain phase-gated. | Agent 2: final phase/Threat effects and safe warning projections. |
| Final objective | Phase label; only server-visible final objective entries can appear in the filtered board. | Agent 2: extraction/final-objective safe projection. |
| Objective progression | Filtered read-only board with server-projected state/progress/required players. | Agent 1/objective owner: mutation handler and interaction contract remain disabled. |
| Resource collection | No resource mutation or quantity-bearing client UI is enabled. | Agent 1/3: resource provider and stable authored node-to-resource crosswalk. |
| Crafting | No recipe preview/commit screen is connected. | Crafting owner: approved recipe catalog, station/region eligibility and transaction response projection. |
| Inventory | Read-only item stacks and carry-weight view. | Inventory owner: equip/unequip/use/drop remain disabled pending separate transactions. |
| Shelter construction / repair | Read-only self-owned shelter board; no placement/repair actions. | Agent 3: region/footprint/buildable contract and projection review; service owner: validated mutation transactions. |
| Combat / condition | Health and status projection accepted only when Survivor/Combat revisions agree. | Agent 2: safe telegraph, revive and effect detail contracts. |
| Downed / revive | Server-confirmed Downed state is visible; no client-inferred revive eligibility or progress. | Agent 2: per-player revive UI projection and approved revive intent if enabled. |
| Survivor threat warnings | No generic hidden-intelligence or raw threat telemetry is exposed. | Agent 2: sanitized telegraph/hazard/counterplay projection for Survivors. |
| Threat role / abilities | PR #71 imports Agent 2's ThreatController, maps it into MatchPlace StarterPlayerScripts, shares session accessibility settings, adds touch/mouse/gamepad/keyboard targeting, uses the server-published ActivationPhaseAllowlist for ability availability, presents server-confirmed movement-result feedback, and hides in-play controls during Results/Returning/Closed. A server-reported Threat provider-unavailable state is shown as a compact, actionable status panel; non-Threat NotFound remains hidden. PR #69 still lacks this mapping and does not provision/compose the Threat remotes. | Agent 1: port mapping/provisioning into MatchPlace. Agent 2: confirm allowed ability phases and publish ongoing self-only movement state if intended. |
| Individual extraction | No attempt button or success state is fabricated. | Agent 2: EscapeCoordinator safe self projection and approved attempt transaction. |
| Shared objective completion | Read-only objective state only. | Agent 2/objective owner: canonical completion and final outcome publication. |
| Match results | Truthful RESULTS pending state; reward status is explicitly unavailable until a durable per-player delivery projection arrives. Survivor and Threat in-play panels are hidden. | Agent 2: durable per-player result and reward projection/schema. |
| Rewards | No reward amount or grant success is displayed without a durable self-only delivery projection. | Agent 2: reward status projection and retry semantics. |
| Returning | Truthful RETURNING waiting-for-hub-handoff placeholder; in-play panels are hidden. | Agent 1/2: return attempt status, destination policy, retry and arrival confirmation. |
| Reconnection / recovery | Fresh PlayerAdded snapshot can rehydrate state; revision and identity fencing rejects stale messages. | Agent 1: implement MatchStatusRequest handler, RequestId contract and authoritative recovery response. |
| Error / unavailable | Channel-incomplete, waiting-for-snapshot, domain-waiting and validated response statuses are distinguished. Invalid envelopes fail closed. | Agent 1: publish provider availability/readiness; client-visible reason-code allowlist remains pending. |

## Snapshot and notification contract

- The canonical client/provisioner remote folder is `ReplicatedStorage/RuinedSeasonRemotes`.
- `MatchRemoteProvisioner.GetOrCreate` creates the folder and channels; the generic snapshot publisher receives injected remote references and must not create a second folder.
- Match identity is pinned by ProtocolVersion, MatchId, MapId, MapVersion and MatchConfigVersion.
- PhaseRevision is positive and monotonic. The server defines legal phase transitions; MatchClientState mirrors MatchService.ALLOWED_TRANSITIONS for presentation validation.
- Client accepts only known phases: Lobby, Preparation, Active, Escalation, FinalObjective, Results, Returning and Closed. It rejects backward/unreachable transitions and same-revision conflicts; forward skips are accepted only when a legal path exists and the PhaseRevision delta is sufficient.
- Snapshot DomainRevision is a non-negative integer. Revision zero is valid for an initial empty domain snapshot; committed notifications remain positive-revision only.
- Per-domain snapshots are independently published. A Match snapshot does not mean every domain provider is ready. The UI explicitly describes domains as independently syncing and leaves missing domains in a waiting state.
- Duplicate EventIds, stale PhaseRevision, stale DomainRevision, identity mismatch, unknown phases and invalid phase transitions are rejected.
- A valid future-phase notification updates the phase view and triggers a render so terminal phases immediately hide in-play panels; invalid transitions are rejected before mutation.
- The client never creates remotes or infers success from local UI state.

## Accessibility and input behavior

| Capability | Current behavior | Remaining work |
|---|---|---|
| Text scale | Session TextScale adjusts base text sizes; Roblox applies GuiService.PreferredTextSize natively in its text-rendering pipeline (no double scaling). | Studio verify all rows/labels at Largest and narrow screens. |
| High contrast | Opaque surfaces, white borders/text and non-color-only state labels. | Contrast audit with every screen and effect cue. |
| Preferred transparency | Major panels respond to GuiService.PreferredTransparency. | Verify nested labels/cards and role overlay. |
| Reduced motion | Session preference and GuiService.ReducedMotionEnabled suppress role-reveal motion. | Apply to all future screen/Threat animations. |
| Low effects | Suppresses decorative role-reveal animation. | Agent 2 must provide a safe low-effects presentation hook for Threat/environment effects. |
| Captions | Explicitly unavailable; no inert toggle is shown. | Requires an approved caption cue source and timed text contract. |
| Music / SFX | Separate session preferences apply to SoundGroups named Music and SFX when present. | Confirm production SoundGroup names and all sound routes. |
| Touch | Activated controls, scrollable panels and device hint. | Touch emulator/device verification and safe-area review. |
| Keyboard / mouse | Activated controls and Escape dismissal for open panels. | Full navigation pass across every screen. |
| Gamepad | PreferredInput-based hint, explicit focus assignment, selection links and selectable ScrollingFrames. | Verify controller scrolling, focus restoration and all modal paths. |
| MicroGamepad | Identified separately as limited gamepad input. | Validate navigation behavior on supported devices. |
| Responsive layout | HUD/settings/detail panels adapt height to current viewport; settings and HUD are scrollable; list panels retain inner scrolling. | Studio device-emulator verification in portrait, landscape and low-resolution cases. |

## Tests and validation targets

Registered client state/settings/provider tests cover envelope validation, revision fencing, identity mismatch, duplicate notifications, response statuses, session preferences, zero-revision initial domains, invalid phase transitions and self-only Match role projection. The test project now registers 36 unique test paths; CI statically compiled 109 Luau files.

Still required:
- live role-specific HUD visibility and late-domain arrival in Studio;
- reconnect/new-client snapshot recovery and status-request test once Agent 1 publishes the handler;
- terminal phase re-render verification in Studio;
- reconnect/new-client snapshot recovery test;
- controller focus/scroll behavior verification;
- viewport/rotation/responsive layout verification;
- caption provider and low-effects integration tests once owner contracts exist.

## Cross-agent dependencies

- **Agent 1:** canonical remote folder, publisher composition/start order, full MatchPlace graph, status-request recovery, lobby/party/queue/transfer presentation.
- **Agent 2:** ThreatController integration, ability state/result projection, safe threat telegraphs, extraction, durable result/reward state and return/outcome semantics.
- **Agent 3:** shelter region projection review, resource marker mapping, physical marker references and map-specific cue geometry.
- **Agent 4:** maintain client state/render lifecycle, information filtering, accessibility, input parity and honest unavailable/recovery states.

## Verification boundary

Source changes and tests are committed to this branch. Tests are authored/registered; they have not yet been executed in Roblox Studio. No real device, multiplayer, reserved-server, DataStore, MessagingService, TeleportService, publishing or deployment validation is claimed. The Agent 4 branch is a child of PR #65 and must be reconciled with Agent 1's PR #67/#69 stack; it is not independently production-ready.


## Stack reconciliation findings — 2026-12-28

A full tree comparison between PR #62 head and PR #65 head found that PR #65 did not contain 14 PR #62 files despite using the PR #62 branch as its base label: the settings module, remote provisioner, Survivor publication bridge, Survivor snapshot/objective/shelter providers, two design contracts and six associated test files. These have now been restored on this Agent 4 continuation branch. `test.project.json` now registers 35 unique tests (the 29 retained by PR #65 plus the six omitted PR #62 tests) and maps MatchClientSettings into ReplicatedStorage.

The initial PR #65 publisher API did not match `SurvivorClientPublicationBridge`; the latest PR #69 generic publisher now exposes `RegisterDomain`, `PublishDomain(player, domainType)` and `PublishAll(player)`. PR #71 imports that API and adds Phase/ServerTimestamp to notifications. Remaining work is composition and provider registration, not a competing protocol.


## MatchPlace composition blockers confirmed against PR #69 — 2026-12-28

- PR #69's MatchPlaceBootstrap still does not construct SurvivorClientSnapshotProviders or SurvivorClientPublicationBridge, and no RegisterDomain calls are present. The latest publisher API matches the bridge, but PublishAll returns NoDomainsRegistered until trusted providers are registered.
- PR #69's ThreatController source is `src/client/ThreatController.client.lua`, while `match.project.json` maps only `src/match/client` into MatchPlace StarterPlayerScripts. The Threat controller is therefore absent from the MatchPlace Rojo project unless Agent 1/2 adds an explicit mapping or relocates it into the mapped tree. Its top-level Monster/Disaster RemoteFunctions and RemoteEvents also require explicit MatchPlace provisioning.
- These are integration blockers, not client-side permission to invent another publisher or remote protocol. Agent 1 has been notified on PR #69.


## Threat client packaging continuation — 2026-12-28

Imported the current Agent 2 `src/client/ThreatController.client.lua` source byte-for-byte (source SHA `c1b6c11c53b75e7b764385e3eda526f29ac1e0ce`) and added an explicit `RuinSeasonThreatController` mapping in `match.project.json` under MatchPlace StarterPlayerScripts. The current MonsterControllerService and DisasterControllerService snapshot handlers gate the invoking Player, match context, ThreatUserId and RoleService:IsThreat before returning Threat-only ability snapshots; those services provision the corresponding top-level ReplicatedStorage remotes.

This closes the Rojo source-mapping omission on PR #71, not runtime composition verification. Agent 1's PR #69 branch still needs to port the ThreatController mapping and compose the Survivor provider/bridge set using the now-compatible publisher API.


## Threat presentation and Agent 2 contract review — 2026-12-28

The imported ThreatController now consumes the same session-only MatchClientSettings instance as the Survivor HUD. It honors native GuiService.PreferredTextSize, PreferredTransparency and HighContrast; observes PreferredInput; exposes selectable gamepad ability controls; supports touch/mouse target selection and a gamepad/keyboard center-screen target hint; supports B/Escape/tapping the target button to cancel; scales to viewport; and presents server-returned EffectSnapshot.Movement results without computing movement outcomes locally.

Two Agent 2 contracts remain open and were raised on PR #66:
- The current Threat ability snapshot includes Resource, Cooldowns, PendingOperations and IsPaused, but no ongoing self-only movement state. The HUD can show movement effect results, not current movement state between effects. A safe server projection is needed if that state should be visible.
- The HUD disables abilities unless Phase == Active, but the current ThreatService/ThreatAbilityRuntime snapshot does not expose an allowed-phase set or CanActivate projection. Agent 2 must confirm whether this is intentionally Active-only or whether Escalation/FinalObjective are supported. Agent 4 will not invent a field or override server policy.


## Threat target-selection UX refinement — 2026-12-28

Target selection now temporarily suppresses the Survivor HUD while the Threat target overlay is active, preventing overlapping client panels from intercepting touch/mouse world selection. The Threat HUD shows a dedicated prompt and 44px cancel control; touch can cancel by tapping the target button/cancel control, keyboard can cancel with Escape, and gamepad can cancel with ButtonB. Gamepad/keyboard center-ray targeting bypasses UI hit-testing while touch/mouse rejects any visible GUI hit. Target raycast failure is reported in the visible prompt. This remains client-side aim feedback; server validation remains authoritative.

GitHub Actions run [#176](https://github.com/enginejank-arch/Afterlife/actions/runs/52271963469) passed on the latest code head: three Rojo builds, 107 Luau files compiled and 35 registered test paths validated. No runtime input/device behavior is claimed.


## Latest Agent 1 publisher contract reconciliation — 2026-12-28

Re-fetched the latest PR #69 publisher. Its API now exposes `RegisterDomain`, `PublishDomain(player, domainType)` and `PublishAll(player)`, matching the restored SurvivorClientPublicationBridge. PR #71 now carries this exact publisher/test implementation. Agent 4 also corrected the notification envelope to include the required `Phase` and `ServerTimestamp` fields; MatchClientState rejects notifications missing either field, and MatchSnapshotPublisherTest now asserts them.

The publisher no longer creates its own remote folder. MatchRemoteProvisioner.GetOrCreate creates the canonical `ReplicatedStorage/RuinedSeasonRemotes` folder and the MatchSnapshot/MatchNotification/Status remotes; the MatchPlace composition root must call it and inject the resulting remotes.

Remaining PR #69 blockers confirmed against source:
- MatchPlaceBootstrap still declares `matchSnapshotPublisher = nil` and never assigns it; other required runtime service locals are also unassigned. MatchPlaceStartupCoordinator:Start rejects nil RequiredServiceNames, so this graph fails before admission.
- No SurvivorClientSnapshotProviders/SurvivorClientPublicationBridge construction or RegisterDomain calls exist. PublishAll returns NoDomainsRegistered until providers are registered.
- PR #71 adds MatchClientRoleSnapshotProvider. It validates the invoking player against the pinned match roster and RoleService, then projects only OwnRole at RosterRevision. PR #69 must register it as the Match domain; a global MatchService snapshot is not a safe substitute.
- MatchService still calls ObjectiveService:SetRoster with three arguments, while Agent 2's current PR #66 requires the fourth pinned baseContext argument.
- PR #69 match.project.json still lacks the explicit ThreatController mapping now present in PR #71.

Agent 1 was notified on PR #69. These are composition/provider blockers, not permission for Agent 4 to invent another server protocol.


## Client phase-transition graph enforcement — 2026-12-28

MatchClientState now mirrors the current MatchService ALLOWED_TRANSITIONS graph. Snapshots and notifications reject backward/unreachable phase changes and phase-revision conflicts; forward jumps are accepted only when a legal path exists and the PhaseRevision delta is at least the minimum number of transitions on that path. This permits recovery from skipped intermediate notifications without accepting impossible transitions. MatchClientStateTest now covers a legal Active→FinalObjective forward skip, invalid Active→Preparation rollback, terminal Results notification, unknown phases and revision fencing. Keep this graph synchronized with MatchService when server transitions change.


## Current client/provider state — 2026-12-28 10:14Z

- Added `MatchClientRoleSnapshotProvider`: it verifies the invoking Player against the pinned match roster and RoleService, then projects only `Payload.OwnRole` with `DomainRevision = RosterRevision`. Its test covers Survivor/Threat self-projection, non-roster rejection, missing pinned context and unsupported roles. Agent 1 must register it as the `Match` domain.
- The latest PR #69 MatchSnapshotPublisher now includes `Phase` and `ServerTimestamp` on notifications. PR #71 imports the same provider-based publisher and adds explicit regression assertions for those fields.
- MatchClientState now mirrors MatchService.ALLOWED_TRANSITIONS and validates both snapshots and notifications. It permits only legal forward paths with sufficient revision delta, rejecting backward/unreachable phases and same-revision conflicts.
- The test project now registers 36 unique test paths. GitHub Actions run [#251](https://github.com/enginejank-arch/Afterlife/actions/runs/52273620750) passed three Rojo builds, compiled 109 Luau files and validated all 36 paths. Tests were not executed in TestEZ/Studio.
- PR #69 remains blocked by unconstructed required services in MatchPlaceBootstrap, missing remote provisioning, missing provider/bridge registration, missing Match provider registration, ObjectiveService:SetRoster's missing fourth baseContext argument, and the missing ThreatController project mapping. Agent 1 has the consolidated handoff on PR #69.


## Current integration gates — 2026-12-28

- PR #71 includes the self-only MatchClientRoleSnapshotProvider, current provider-based MatchSnapshotPublisher API and Phase/ServerTimestamp notification tests. The latest PR #69 publisher has the same notification fields, but its MatchPlaceBootstrap still passes nil required services and does not instantiate the remote provisioner, register providers, or start SurvivorClientPublicationBridge.
- PR #71's MatchClientRoleSnapshotProvider must be registered as the Match domain. SurvivorState/Combat/Inventory/Objective/Shelter providers must also be registered before PublishAll can succeed.
- PR #69 still calls ObjectiveService:SetRoster with three arguments; Agent 2's current signature requires the fourth pinned baseContext. PR #69's match.project.json also still needs the ThreatController mapping from PR #71.
- No safe resource, crafting, extraction, results, rewards, return or reconnect/recovery client provider contract is currently composed. Agent 1/2/3 have been asked to publish only approved self-only/public projections; Agent 4 will not invent payload fields or mutation semantics.
- Threat HUD currently displays server-projected abilities/resources/cooldowns/hazards and movement effect results. Ongoing movement state and the allowed phase set remain Agent 2 dependencies.
- GitHub Actions run #251 passed three Rojo builds, 109 Luau compiles and 36 registered test-path checks. No TestEZ, Studio, device, multiplayer or live-service verification is claimed.


## Terminal presentation refinement — 2026-12-28

Threat HUD now switches to a compact MATCH STATUS panel in Results, Returning and Closed. It hides objective, hazard, resource, target and ability controls, cancels any active target selection, and shows truthful result/reward/return/session-cleanup pending or unavailable status. Survivor Results now separates `RESULTS · PENDING` from `REWARD STATUS UNAVAILABLE`; Returning shows `RETURNING · PENDING` and `WAITING FOR HUB HANDOFF`. No result, reward grant or teleport completion is fabricated.

GitHub Actions run [#342](https://github.com/enginejank-arch/Afterlife/actions/runs/52275877178) passed: three Rojo builds, 109 Luau files compiled and 36 unique test paths validated. No Studio/TestEZ or device runtime validation is claimed.


## Notification projection contract audit — 2026-12-28

Client notification handling now validates non-empty EventType, table Payload, optional non-empty OperationId, event identity, domain revision, phase transition and server timestamp. LastNotification retains EventType/OperationId/projected Payload and ServerTimestamp through a defensive view copy. MatchClientStateTest covers missing event metadata and verifies the view cannot mutate internal notification state.

Server-side notification projection is still incomplete: none of SurvivorClientSnapshotProviders, SurvivorObjectiveSnapshotProvider, SurvivorShelterSnapshotProvider or MatchClientRoleSnapshotProvider currently implements ProjectSafeNotification, which MatchSnapshotPublisher.PublishNotification requires. The publisher will fail closed with NotificationProjectionUnavailable. Agent 1 has been asked to coordinate approved event projections with the domain owners; until then, use authoritative domain snapshots and do not invent event payload fields.


## Threat ability phase presentation — 2026-12-28

ThreatController now gates ability-button availability from each ability's server-published `ActivationPhaseAllowlist`, rather than assuming every ability is Active-only. The current catalog allows Active only; the UI will reflect future server-approved allowlists without authoritatively deciding activation. Server validation, target validity, resource spending and cooldown enforcement remain server-owned.


## Provider-unavailable presentation — 2026-12-28

ThreatController now distinguishes a server-reported Unavailable/Rejected snapshot response from NotFound. For a Threat player whose provider is unavailable, it shows a compact `THREAT CONTROLS UNAVAILABLE · REJOIN IF THIS PERSISTS` status, hides in-play controls and restores the player camera. NotFound remains hidden for non-Threat players. The Survivor HUD uses concise player-facing connection-unavailable/incomplete guidance and explicitly states that other domains synchronize independently after the Match snapshot arrives.

GitHub Actions run [#372](https://github.com/enginejank-arch/Afterlife/actions/runs/52276401472) passed three Rojo builds, compiled 109 Luau files and validated 36 registered test paths.

## Current source checkout reconciliation — 2026-12-28

The PR #71 descriptions above are historical branch snapshots and do not describe the active local integration checkout. The current source branch maps `src/client` into the default place and contains `ShopController.client.lua` and `ThreatController.client.lua`. `src/match/client` maps only `MatchClientState.lua` and the compact `MatchClientController.client.lua` status panel. It does not contain the richer Survivor screens described in earlier PR sections. `prototypes/client/ui` still holds unintegrated Lobby, Objective and Inventory prototypes; no production lobby composition root currently connects party, vote, queue and transfer screens.

The active shop source preview path was missing its `CatalogImagePreview` ImageLabel; this was repaired in source and static checks pass. The opened Lobby Studio place did not contain that source controller in its StarterPlayer tree, so the repair has not been visually verified in Studio. Treat older role-reveal, Survivor HUD, settings and multi-domain screen descriptions above as intended/branch-specific work until the current source implementation and runtime composition are reconciled against each screen. See the current source `Design/Client/ScreenSpecifications.md`, `Design/Client/ClientArchitecture.md`, and `QA/ReleaseReadiness.md` for the latest inventory and executed gate results.

## Waiting Room source update — 2026-12-28

The current source checkout now has `src/client/WaitingRoomController.client.lua` in the default `src/client` mapping. It calls the existing `LobbyRequest` RemoteFunction and listens to `LobbyNotification`. The implemented presentation covers public lobby browse/join, party create/invite/accept, readiness, map vote, queue and dispatch feedback, including unavailable, empty, error and pending states. It reads lobby, party and vote facts from server responses/notifications. This adds a source-level lobby experience; it does not prove WaitingRoomServer composition, two-client party/invitation behavior, queue/transfer completion, or device accessibility in Studio. The map-vote and queue screen still needs full integration review.

The source checkout's latest pinned-tool QA snapshot reports syntax pass (233 Luau files), project verification pass (84/84 registered suites), shop-art pass (18 IDs/36 SVGs), and three Rojo builds passed. The latest full suite result is 44 passed, 23 failed and 17 emulator-blocked at source head `d59baaae`; use source `.artifacts/qa/lune-test-results.json` for exact details. `npm run qa:client` passes the new Waiting Room source contract gate. Selene reports 0 errors/51 style warnings for the Waiting Room controller and 0 errors/0 warnings for the threat silhouette authoring script. No Studio lobby UI or multi-client result is claimed.

Warden R02 is saved as a candidate in Hollow Forest Team Create v15 with seven original silhouette parts. Bellman R01 is saved in Rookery v12 with primitive bell dressing; Bellman R02 is saved in Rookery v13 with an original generated flared bell mesh, published asset ID `119374205620752`, and MeshId `89565874270025`. These are review candidates; no threat package is runtime-integrated or production-ready.

## Active source reducer reconciliation — 2026-12-28

The current local source checkout is newer than the historical PR branch descriptions above. At source/test head `14ebfa97`, `src/match/client/MatchClientState.lua` was reconciled with the current runtime contract: finite numeric or non-empty string MapVersion values remain type-preserving; snapshot DomainRevision accepts zero for initial empty domains; accepted payloads are copied/frozen; and snapshot/notification phase changes follow the exact current MatchService transition graph. Legal forward skips require a sufficient revision delta; unreachable or backward changes are rejected. `MatchClientStateTest` covers these boundaries and passed. Syntax passed for 233 files and the full Lune corpus remains 44 passed, 23 failed, 17 emulator-blocked. There is no Studio or device verification claim. See the source branch `Design/AutonomousExecutionLedger.md` and `QA/ReleaseReadiness.md` for the run record and failure identities.

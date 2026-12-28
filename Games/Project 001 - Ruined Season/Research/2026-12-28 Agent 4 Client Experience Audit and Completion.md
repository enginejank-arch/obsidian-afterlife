# 2026-12-28 Agent 4 Client Experience Audit and Completion

**Owner:** Agent 4 — Client Experience and Presentation Engineer  
**Implementation repository:** `enginejank-arch/Afterlife`  
**Implementation branch:** `codex/agent4-client-experience-completion-2026-12-28`  
**Base stack:** PR #62 → PR #65; Agent 1's runtime integration currently continues through PR #67/#69.  
**Status:** First client restoration and reliability tranche committed; full experience remains gated by runtime composition and service-owner projections.

## Executive result

The current source was re-fetched rather than trusting PR summaries. PR #62 contains the richer Survivor client controller, while PR #65 replaced it with a minimal map/phase/role display as it added the snapshot publisher. The Agent 4 continuation restores the richer controller on a child branch of PR #65 and corrects the contracts that prevented it from functioning reliably.

The client remains a read-only presentation consumer unless a specific owner-approved transaction contract exists. It never authoritatively decides roles, objective progress, damage, resource costs, inventory mutations, Threat ability results, extraction, rewards or transfer completion.

## Source changes committed

- Restored PR #62's Survivor client presentation controller over the simplified PR #65 version.
- Role reveal consumes recipient-only `Match.Payload.OwnRole`, with self SurvivorState.Role fallback; no other participant's role is exposed.
- Accepted phase notifications now trigger a full render, so Results/Returning/Closed phase changes immediately hide in-play panels.
- Notification presentation reads DomainType, matching the actual MatchClientState LastNotification structure rather than the nonexistent EventType field.
- Validated MatchStatusResponse values are surfaced as status text; no success is inferred.
- Snapshot DomainRevision now accepts non-negative integer values, including revision zero for initial empty Inventory. Notifications remain positive-revision only.
- Unknown match phases are rejected; known phases are Lobby, Preparation, Active, Escalation, FinalObjective, Results, Returning and Closed.
- MatchRemoteProvisioner.GetOrCreate creates `ReplicatedStorage/RuinedSeasonRemotes`; the current generic MatchSnapshotPublisher accepts injected remotes and does not create its own folder.
- Captions are no longer exposed as an inert toggle; the settings surface explicitly says captions are unavailable until an approved cue provider is connected.
- Session text scale combines with Roblox PreferredTextSize; major panel transparency follows PreferredTransparency; reduced motion honors the Roblox preference; low-effects/reduced-motion suppress role-reveal animation.
- MicroGamepad receives a distinct input hint.
- HUD, settings, inventory, objective and shelter panels adapt to viewport height; HUD/settings scroll and list panels retain nested scrolling.

## Player journey and state crosswalk

| Journey | Current client behavior | Dependency / owner |
|---|---|---|
| Junction entry, party, queue | Lobby remains separate; no client queue action enabled. | Agent 1; queue admission remains fail-closed until dispatch consumer exists (PR #69). |
| Transfer/loading/admission | Connecting/waiting presentation; local loading is not admission. | Agent 1; explicit transfer/admission projection and complete MatchPlace composition. |
| Match arrival / role reveal | Server snapshot identity and recipient-only OwnRole; one-time reveal. | Agent 1; publisher must start before admission. |
| Preparation / Active / Escalation / FinalObjective | Server phase label; Survivor panels gated by self role/state and phase. | Agent 1/2 phase fan-out and safe domain providers. |
| Objectives | Filtered, read-only Survivor objective board. | Objective owner; interaction transaction remains disabled. |
| Resources / crafting | No speculative resource count, recipe preview or mutation controls. | Agent 1/3 resource marker mapping; crafting catalog/transaction provider. |
| Inventory | Read-only item stacks and carry weight. | Inventory owner; equip/unequip/use/drop remain disabled. |
| Shelter | Read-only self-owned shelter board only. | Agent 3 review of region allowlist/marker references; placement/repair remain disabled. |
| Combat / Downed | Self health/status; Downed only when server-confirmed. | Agent 2; revive eligibility/progress contract not yet exposed. |
| Survivor threat warnings | No hidden controller intelligence or raw Threat telemetry. | Agent 2 sanitized telegraph/hazard/counterplay projection. |
| Threat abilities | Separate Agent 2 ThreatController exists on PR #69 branch. | Agent 2 owns behavior and request/result schema; final composition/reconciliation required. |
| Individual extraction | No client attempt or success claim. | Agent 2 EscapeCoordinator self-only status/transaction contract. |
| Results / rewards | Truthful waiting placeholders; no fabricated result or grant. | Agent 2 durable result/reward projections. |
| Returning | Truthful waiting-for-hub-handoff placeholder. | Agent 1/2 return attempt, destination, retry and arrival contract. |
| Recovery | Fresh PlayerAdded snapshot can rehydrate a new client; stale/duplicate messages fenced. | Agent 1 MatchStatusRequest handler and approved RequestId/reason/retry contract. |
| Errors / unavailable | Channel incomplete, waiting snapshot, per-domain waiting and validated responses distinguished. | Agent 1 provider readiness/availability projection and safe reason-code allowlist. |

The detailed companion crosswalk is [[Design/Agent4 Client Experience Crosswalk]].

## Snapshot and notification contract

- Canonical remote folder: `ReplicatedStorage/RuinedSeasonRemotes`.
- Match identity is fenced by ProtocolVersion, MatchId, MapId, MapVersion and MatchConfigVersion.
- PhaseRevision is positive and monotonic.
- Snapshot DomainRevision is non-negative; notification DomainRevision remains positive.
- The Match snapshot does not imply every domain provider is ready. Domain snapshots publish independently and missing domains remain in an honest waiting state.
- Duplicate EventIds, stale phase/domain revisions, identity mismatches and unknown phases fail closed.
- Snapshots may skip phase revisions during reconnect; requiring adjacent revisions would break valid recovery.
- The client does not create remotes and never treats a local animation/button click as authoritative success.

## Accessibility and input

- Session TextScale adjusts base sizes; Roblox PreferredTextSize is applied natively by the engine.
- High contrast changes surfaces and text; PreferredTransparency changes panel opacity.
- Reduced motion uses both session preference and GuiService.ReducedMotionEnabled.
- Low-effects currently suppresses role-reveal animation only. Threat/environment effect reductions require Agent 2's presentation hook.
- Music/SFX preferences apply to SoundGroups named Music/SFX when present.
- Captions remain unavailable until a real approved cue source exists; do not expose an inert control.
- PreferredInput is observed dynamically. Keyboard/mouse, touch, standard gamepad and MicroGamepad receive distinct hints.
- Gamepad focus is assigned for modal screens and ScrollingFrames are selectable.
- Viewport height controls panel height; scroll containers preserve access to content.

## Official Roblox platform references reviewed

- UserInputService / PreferredInput: https://create.roblox.com/docs/reference/engine/classes/UserInputService
- PreferredInput enum incl. MicroGamepad: https://create.roblox.com/docs/reference/engine/enums/PreferredInput
- GuiService / PreferredTextSize / PreferredTransparency / ReducedMotionEnabled: https://create.roblox.com/docs/reference/engine/classes/GuiService
- Accessibility guidelines: https://create.roblox.com/docs/production/publishing/accessibility
- GuiObject.Selectable: https://create.roblox.com/docs/reference/engine/classes/GuiObject
- RemoteEvent semantics: https://create.roblox.com/docs/reference/engine/classes/RemoteEvent
- Client-server security: https://create.roblox.com/docs/scripting/security/client-server-boundary
- Client-server runtime: https://create.roblox.com/docs/projects/client-server

## Verification and remaining work

| Verification | Status |
|---|---|
| Source edits and GitHub read-back | Committed to Agent 4 branch |
| Client state tests | Extended/registered; not executed |
| Accessibility settings tests | Existing/registered; not executed |
| Luau compile / Rojo build | Pending PR CI |
| Roblox Studio / TestEZ | Not run |
| Device emulator / physical touch/gamepad | Not run |
| Multiplayer / reserved server | Not run |
| Live DataStore / MessagingService / TeleportService | Not run |
| Publish / deployment | Not run |

Next work:
1. Reconcile this branch with Agent 1 PR #67/#69 and port the remote-folder fix.
2. Integrate Agent 2 ThreatController without duplicating server mutation behavior.
3. Add provider availability/readiness and MatchStatusRequest recovery after Agent 1 approves the exact protocol.
4. Add approved resource/crafting/extraction/results/reward/return projections as service owners publish them.
5. Connect captions and low-effects to real cue/effect pipelines.
6. Add role-visibility, partial-publication, reconnect, terminal phase, input/focus and viewport tests.
7. Run CI, then Studio/TestEZ, device and multiplayer verification when integrations are available.

No Studio, device, multiplayer or deployment success is claimed. GitHub vault repository updates are a version-controlled vault mirror; this does not independently verify a local Obsidian app sync.


## Additional stack reconciliation findings — 2026-12-28

A full tree comparison found that PR #65's head omitted 14 files present on PR #62's head, despite the branch relationship label: MatchClientSettings, MatchRemoteProvisioner, SurvivorClientPublicationBridge, SurvivorClientSnapshotProviders, SurvivorObjectiveSnapshotProvider, SurvivorShelterSnapshotProvider, two design contracts and six associated tests. These files are restored on the Agent 4 continuation branch. The test project now registers 35 unique tests (29 previously retained plus the six omitted client/provider tests) and maps MatchClientSettings into ReplicatedStorage.

The initial PR #65 publisher API did not match SurvivorClientPublicationBridge. The latest PR #69 publisher now exposes RegisterDomain, PublishDomain(player, domainType) and PublishAll(player), and PR #71 imports that API. PR #71 also adds Phase and ServerTimestamp to notification envelopes, which MatchClientState requires. Composition/provider registration remains blocked.


## Latest static validation — 2026-12-28

GitHub Actions run [#53](https://github.com/enginejank-arch/Afterlife/actions/runs/52270358261) completed successfully on the latest Agent 4 branch head. It built all three Rojo projects, compiled 106 Luau source/test files with pinned Luau CLI 0.751, and validated 35 unique registered test paths. Registered Roblox tests were not executed; this is not Studio/device/multiplayer/live-service validation.


## MatchPlace composition blockers confirmed against PR #69 — 2026-12-28

- PR #69's MatchPlaceBootstrap still does not construct SurvivorClientSnapshotProviders or SurvivorClientPublicationBridge, and no RegisterDomain calls are present. The latest publisher API matches the bridge, but PublishAll returns NoDomainsRegistered until trusted providers are registered.
- PR #69's ThreatController source is `src/client/ThreatController.client.lua`, while `match.project.json` maps only `src/match/client` into MatchPlace StarterPlayerScripts. The Threat controller is therefore not included in the MatchPlace Rojo project unless an explicit mapping is added or the source is relocated. Its top-level Monster/Disaster remotes also require MatchPlace provisioning.
- Agent 1 was notified on PR #69. No alternate publisher or Threat remote protocol was invented by Agent 4.


## Regression-test validation update — 2026-12-28

After restoring the six omitted PR #62 tests and adding partial-domain/terminal-notification cases, GitHub Actions run [#72](https://github.com/enginejank-arch/Afterlife/actions/runs/52270561985) passed on the updated source/test head. It built all three Rojo projects, compiled 106 Luau files, and validated 35 registered test paths. The workflow compiles and registers tests but does not execute them in Roblox Studio/TestEZ.


## Threat client packaging continuation — 2026-12-28

Imported the current Agent 2 `src/client/ThreatController.client.lua` source byte-for-byte (source SHA `c1b6c11c53b75e7b764385e3eda526f29ac1e0ce`) and added an explicit `RuinSeasonThreatController` mapping in `match.project.json` under MatchPlace StarterPlayerScripts. The current MonsterControllerService and DisasterControllerService snapshot handlers gate the invoking Player, match context, ThreatUserId and RoleService:IsThreat before returning Threat-only ability snapshots; those services provision their top-level ReplicatedStorage remotes.

This closes the Rojo source-mapping omission on Agent 4 PR #71, not runtime composition verification. Agent 1's PR #69 branch still needs to port the ThreatController mapping and compose the Survivor provider/bridge set using the compatible publisher API.


## Threat HUD static validation — 2026-12-28

After importing Agent 2's ThreatController and adding its MatchPlace Rojo mapping, GitHub Actions run [#84](https://github.com/enginejank-arch/Afterlife/actions/runs/52270791185) passed: all three Rojo projects built, 107 Luau source/test files compiled, and 35 registered test paths validated. This verifies source inclusion and static build only; Threat role flow and remotes have not been exercised in Studio or multiplayer.


## Threat presentation and Agent 2 contract review — 2026-12-28

The imported ThreatController now consumes the same session-only MatchClientSettings instance as the Survivor HUD. It honors native GuiService.PreferredTextSize, PreferredTransparency and HighContrast; observes PreferredInput; exposes selectable gamepad ability controls; supports touch/mouse target selection and gamepad/keyboard center-screen targeting; supports B/Escape/tapping the target button to cancel; scales to viewport; and presents server-returned EffectSnapshot.Movement results without computing movement outcomes locally.

Two Agent 2 contracts remain open and were raised on PR #66:
- Current Threat ability snapshots include Resource, Cooldowns, PendingOperations and IsPaused, but no ongoing self-only movement state. The HUD can show movement effect results, not current movement state between effects. A safe server projection is needed if that state should be visible.
- ThreatController disables abilities unless Phase == Active, but the current ThreatService/ThreatAbilityRuntime snapshot does not expose an allowed-phase set or CanActivate projection. Agent 2 must confirm whether this is intentionally Active-only or whether Escalation/FinalObjective are supported. Agent 4 will not invent a field or override server policy.


## Threat accessibility and movement-result validation — 2026-12-28

After shared settings, Threat HUD input/accessibility changes and server-confirmed movement-result presentation were added, GitHub Actions run [#147](https://github.com/enginejank-arch/Afterlife/actions/runs/52271574767) passed: all three Rojo projects built, 107 Luau files compiled, and 35 unique test paths validated. The workflow does not execute Roblox tests or verify actual controller/touch behavior.


## Threat target-selection UX refinement — 2026-12-28

Target selection now temporarily suppresses the Survivor HUD while the Threat target overlay is active, preventing overlapping client panels from intercepting touch/mouse world selection. The Threat HUD shows a dedicated prompt and 44px cancel control; touch can cancel by tapping the target button/cancel control, keyboard can cancel with Escape, and gamepad can cancel with ButtonB. Gamepad/keyboard center-ray targeting bypasses UI hit-testing while touch/mouse rejects any visible GUI hit. Target raycast failure is reported in the visible prompt. This remains client-side aim feedback; server validation remains authoritative.

GitHub Actions run [#176](https://github.com/enginejank-arch/Afterlife/actions/runs/52271963469) passed on the latest code head: three Rojo builds, 107 Luau files compiled and 35 registered test paths validated. No runtime input/device behavior is claimed.


## Latest Agent 1 publisher and MatchPlace composition review — 2026-12-28

The current PR #69 MatchSnapshotPublisher API now matches the restored SurvivorClientPublicationBridge: RegisterDomain, PublishDomain(player, domainType), PublishAll(player). PR #71 imports this implementation and adds Phase plus ServerTimestamp to notification envelopes; MatchClientState requires both and the publisher test asserts them. MatchRemoteProvisioner.GetOrCreate creates the canonical RuinedSeasonRemotes folder and channels; the composition root must inject those remotes.

Remaining PR #69 gates confirmed from source and raised to Agent 1:
- MatchPlaceBootstrap declares MatchSnapshotPublisher and other RequiredServiceNames as nil and does not construct them; MatchPlaceStartupCoordinator rejects nil services before admission.
- MatchRemoteProvisioner is not called/injected. No SurvivorClientSnapshotProviders or SurvivorClientPublicationBridge is constructed/started, and no RegisterDomain calls exist. PublishAll therefore returns NoDomainsRegistered.
- PR #69 has not registered a self-only Match domain provider. PR #71 now adds MatchClientRoleSnapshotProvider, which projects only the invoking player's OwnRole at RosterRevision; Agent 1 must register it. A global MatchService snapshot is not a safe substitute.
- The latest PR #69 MatchSnapshotPublisher includes Phase and ServerTimestamp in notification envelopes; PR #71 adds regression assertions for both fields.
- MatchService still calls ObjectiveService:SetRoster with three arguments, while Agent 2's current PR #66 requires the fourth pinned baseContext argument.
- PR #69 match.project.json still lacks the ThreatController mapping now included in PR #71.

MatchClientState now mirrors MatchService's ALLOWED_TRANSITIONS graph. It rejects impossible/backward transitions and revision conflicts, while permitting forward skips only when a legal graph path exists and the PhaseRevision delta covers the minimum path length. Tests cover legal Active-to-FinalObjective skipping, invalid rollback, and terminal notification handling.

Latest static validation: GitHub Actions run [#221](https://github.com/enginejank-arch/Afterlife/actions/runs/52273085184) passed all three Rojo builds, compiled 107 Luau files and validated 35 registered test paths. The workflow does not execute Roblox TestEZ or verify Studio/device/multiplayer/live-service behavior.


## Latest Match role provider and phase fencing — 2026-12-28

PR #71 now includes `MatchClientRoleSnapshotProvider`. It validates the invoking Player against the pinned match roster and RoleService, then emits only `Payload.OwnRole` with `DomainRevision = RosterRevision`. Its test covers Survivor and Threat self-projection, non-roster rejection, missing pinned context and unsupported roles. Agent 1 must register it as the `Match` domain; the provider is not yet composed in PR #69.

The latest PR #69 MatchSnapshotPublisher already includes `Phase` and `ServerTimestamp` in notification envelopes. PR #71 imports the provider-based publisher and adds regression assertions for those fields. MatchRemoteProvisioner creates the canonical `RuinedSeasonRemotes` folder and remotes.

MatchClientState mirrors MatchService.ALLOWED_TRANSITIONS for both snapshots and notifications. It rejects impossible/backward transitions and phase-revision conflicts, while accepting forward skips only when a legal graph path exists and the revision delta is sufficient.

The test project now registers 36 unique test paths. GitHub Actions run [#251](https://github.com/enginejank-arch/Afterlife/actions/runs/52273620750) passed all three Rojo builds, compiled 109 Luau files and validated all 36 paths. This is static/build validation only; Roblox TestEZ, Studio, device, multiplayer and live-service verification were not run.

Remaining PR #69 gates: MatchPlaceBootstrap still passes nil required services; MatchRemoteProvisioner is not called/injected; Survivor providers/bridge and MatchClientRoleSnapshotProvider are not registered; ObjectiveService:SetRoster still lacks Agent 2's fourth pinned baseContext argument; and match.project.json still omits the ThreatController mapping now present in PR #71.


## Full player journey dependency inventory — 2026-12-28

The current read-only client projections cover Match/OwnRole, SurvivorState, Combat, Inventory, Objectives and self-owned Shelters. No approved client providers are currently composed for resource collection feedback, crafting previews/results, shelter placement/repair operation status, personal extraction eligibility/progress, shared objective completion/escalation, Results, Rewards, Return transfer, or reconnect/recovery status. Agent 1, Agent 2 and Agent 3 have been asked on PRs #69, #66 and #70 to define the authorized self-only/public projections and operation status semantics. Agent 4 will build the corresponding screens after those contracts are available and will not invent payload fields or mutation behavior.

Threat presentation currently includes server-projected ability/resource/cooldown/hazard state and server-confirmed movement effect results. Ongoing self-only movement state and the allowed ability phase set remain Agent 2 dependencies.


## Terminal Results/Returning presentation — 2026-12-28

Threat HUD now switches to a compact MATCH STATUS panel during Results, Returning and Closed, hiding in-play objective/hazard/resource/target/ability controls and cancelling active target selection. Survivor Results separates `RESULTS · PENDING` from `REWARD STATUS UNAVAILABLE`; Returning separates `RETURNING · PENDING` from `WAITING FOR HUB HANDOFF`. No result, reward grant or teleport completion is inferred.

Latest static validation after the terminal presentation and test cleanup: GitHub Actions run [#372](https://github.com/enginejank-arch/Afterlife/actions/runs/52276401472) passed all three Rojo builds, compiled 109 Luau files and validated 36 registered test paths. This does not execute TestEZ or verify Studio/device/multiplayer behavior.


## Notification and recovery client contract audit — 2026-12-28

MatchClientState now validates notification EventType, table Payload, optional OperationId, EventId, DomainRevision, phase transition and ServerTimestamp. LastNotification retains EventType/OperationId/projected Payload/ServerTimestamp through a defensive view copy; tests reject missing event metadata and verify view mutation cannot change internal state.

The latest PR #69 publisher includes Phase and ServerTimestamp, but none of the current domain providers implements ProjectSafeNotification. MatchSnapshotPublisher.PublishNotification therefore fails closed with NotificationProjectionUnavailable until each service owner supplies an approved safe projector. Agent 1 has been notified.

The client listens for MatchStatusResponse but does not send MatchStatusRequest; the remote provisioner creates both channels, but the request schema and server handler are not composed in PR #69. Reconnect/status recovery remains incomplete until Agent 1 defines and wires that contract. The client must not send speculative request payloads.

Latest static validation: GitHub Actions run [#372](https://github.com/enginejank-arch/Afterlife/actions/runs/52276401472) passed all three Rojo builds, compiled 109 Luau files and validated 36 unique registered test paths. No TestEZ/Studio/device/multiplayer/live-service verification is claimed.


## Threat ability phase availability update — 2026-12-28

ThreatController now uses the server-published ActivationPhaseAllowlist on each ability definition to determine whether its button is available in the current phase. The current ThreatAbilityCatalog allows Active only; the client no longer hard-codes that policy and remains non-authoritative. Server validation still decides every activation, target, resource spend and cooldown.

Latest static validation for this code: GitHub Actions run [#372](https://github.com/enginejank-arch/Afterlife/actions/runs/52276401472) passed three Rojo builds, compiled 109 Luau files and validated 36 registered test paths. No Studio/TestEZ/device/multiplayer/live-service verification is claimed.


## Provider-unavailable and connection recovery UX — 2026-12-28

ThreatController now distinguishes server-reported Unavailable/Rejected from NotFound. A Threat player with an unavailable provider receives a compact actionable status, in-play controls are hidden and the player camera is restored; NotFound remains hidden for non-Threat players. Survivor connection failures use concise player-facing unavailable/incomplete guidance, and partial publication explicitly states that other domains synchronize independently.

Latest static validation: GitHub Actions run [#372](https://github.com/enginejank-arch/Afterlife/actions/runs/52276401472) passed three Rojo builds, compiled 109 Luau files and validated 36 registered test paths. No TestEZ/Studio/device/multiplayer/live-service verification is claimed.

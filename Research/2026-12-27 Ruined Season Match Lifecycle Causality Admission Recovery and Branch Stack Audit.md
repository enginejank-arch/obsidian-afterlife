# Ruined Season — Match Lifecycle Causality, Admission Recovery and Branch Stack Audit

**Document ID:** RS-MATCH-RESEARCH-007  
**Research date:** 27 December 2026  
**Status:** GitHub static source audit across default and draft implementation branches; official Roblox platform cross-check. No source changes, tests, Studio execution or runtime verification performed.

## Executive findings

This pass traced the full lifecycle from social lobby readiness through transfer, reserved-server arrival, profile admission, map initialization, role assignment, match phases, extraction, result/reward delivery and shutdown. The main issue is not the absence of design material. It is that the implementation has been split across multiple draft branches that do not share one integration base.

1. The default source branch still has an 8-player lobby floor and two-map lobby/vote allowlists. A separate matchmaking branch has the approved 1–24 social lobby / 2–12 match capacity separation and two-player match floor, but its map selection path still exposes only two maps.
2. Draft PR #14 adds a broad five-map MatchPlace gameplay composition, but it is based directly on main and has diverged from the newer matchmaking/client stack. Its five map definitions are all RuntimeReady=false with TBD version bundles, so its own MapLoader and MatchService correctly refuse to start a real match.
3. PR #14 starts MatchRuntimeService before MatchArrivalService, which is the correct consumer-before-producer order. However, it still uses the older MatchRuntimeService with pre-start roster-loss liveness gaps, fixed retry behavior, kick-only failure and no durable abort/return.
4. A different matchmaking branch improves pre-start roster-loss detection, but its RosterInvalidated signal has no durable abort/return consumer; it also lacks lifecycle-generation fencing and retains kick-only fatal handling.
5. Result/reward/return work is being developed in separate stacks. The old MatchService still waits for a whole-roster reward batch before committing Outcome/Results. Its phase timer is stopped during this period. A bounded retry exhaustion can leave the match without a durable result or return obligations.
6. A role-fairness selection is durably committed inside RoleService assignment, before the match has reached Active. Some later initialization-failure paths clear the in-memory assignments but do not call RoleService:FinalizeMatch, leaving the durable match-selection record and ThreatCount mutation unresolved.
7. PR #14's individual escape records live inside ObjectiveService, while MatchService keeps a second mutable ActiveSurvivorCount. This conflicts with the intended SurvivorStateService ownership boundary. The branch's current team completion rule waits for every Survivor to escape; alternative at-least-one victory is a separate unactivated policy candidate.
8. The disconnect idempotency marker is committed before Threat DisconnectPolicy succeeds. Draft PR #52 addresses this narrow retry-suppression bug, but it is still unmerged and stacked on a different admission-race branch.
9. A single ShutdownCoordinator and the durable result/reward/return aggregate exist in separate draft branches; they are not yet composed in the broad PR #14 gameplay bootstrap.
10. The primary implementation risk is branch integration and source/contract truth drift. Codex must not merge or cherry-pick these branches independently as if they formed one coherent release stack.

## 1. Audit scope and evidence identity

### Game source repository
Repository: enginejank-arch/Afterlife  
Default branch: main  
Source baseline inspected: e9ec79df57bec5ebbb8c4f5fac9fdc5cd8d31708

This report also inspects the following exact draft branches/PR heads:
- PR #14: implementation/five-map-runtime-registration — head a0fc30dbce309a6777d81dc5a095f4b3af7dfa17; base main; open, draft, mergeable; 23 changed files.
- PR #13: codex/rs-production-lobby-client-runtime — open, draft; base codex/rs-production-lobby-client-architecture.
- PR #20: codex/rs-five-map-catalog-contract — open, draft; based on PR #13's lobby-client runtime branch.
- PR #21: codex/rs-three-map-manifest-authoring — open, draft; based on implementation/five-map-greybox-authoring.
- PR #33: codex/rs-map-manifest-identity-parity — based on PR #21.
- PR #34: codex/rs-map-manifest-compiler — based on PR #33.
- PR #35: codex/rs-matchplace-manifest-compiler-integration — based on codex/rs-party-continuity-snapshot.
- PR #17: codex/rs-matchplace-runtime-composition — based on codex/rs-party-queue-admission.
- PR #18: codex/rs-durable-results-repository — based on PR #17.
- PR #26: codex/rs-matchplace-results-return-port — based on codex/rs-matchplace-gameplay-transaction-port.
- PR #27: codex/rs-matchplace-shutdown-coordinator — based on PR #26.
- PR #28: codex/rs-centralized-shutdown-wiring — based on PR #27.
- PR #40: codex/rs-threat-service — based on codex/rs-combat-service.
- PR #46: codex/rs-policy-results-stack-on-threat-orchestrator — based on PR #40.
- PR #52: codex/rs-disconnect-policy-commit-order — based on codex/rs-match-runtime-admission-race.
- Additional branch codex/rs-matchmaking-matchplace-implementation-v4 — a separate four-commit branch with pre-start admission handling and 1–24/2–12 capacity values.

All referenced PRs were observed as open draft work. A mergeable PR is not a merged PR or verified runtime implementation. Several of these are on incompatible bases.

## 2. Branch integration truth

### PR #14 five-map runtime branch

PR #14 makes useful progress:
- adds MapCatalog with all five approved map/threat/controller pairings;
- constructs MapLoader, MapHazardService, WildfireSpreadService, RoleService, ObjectiveService, RewardService, MatchService, objective interaction adapter, EscapeCoordinator and both controller services;
- attaches service dependencies and starts the runtime consumer before starting MatchArrivalService;
- adds map-template authoring contract, Studio greybox generator, semantic validator and traversal review checklist;
- adds version-bundle fields and fail-closed map readiness checks.

But PR #14 is 118 commits ahead and 6 behind main, with GitHub reporting a divergent comparison. It is not a fast-forward extension of the newer lobby-client/matchmaking branch. Comparing it directly with codex/rs-matchmaking-matchplace-implementation-v4 reports 120 ahead and 4 behind. Do not merge PR #14 directly into that branch without reconciling the full parent history and overlapping service files.

### Matchmaking branch

codex/rs-matchmaking-matchplace-implementation-v4 is 4 commits ahead and 8 behind main. It contains:
- LobbyMinimumMembers = 1 and LobbyMaximumMembers = 24;
- MinimumPlayers = 2 and MaximumPlayers = 12;
- LobbyPolicy bounds derived separately for social staging versus match roster;
- a MatchRuntimeService partial pre-start departure guard.

It still has only ForgottenValley and HollowForest in MapVoteService and LobbyService:SetMapSelection. Therefore the updated capacity rules are not five-map lobby support, nor are they integrated with PR #14's MatchPlace gameplay graph.

### Results / shutdown stacks

PR #17 → PR #18 is a linear stack for MatchPlace readiness and MatchResultsRepository. PR #26/#27/#28 belong to another results/return/shutdown port stack. PR #35 is based on a party-continuity branch; PR #21/#33/#34 form a separate manifest compiler stack. PR #40/#46 and PR #52 are based on Threat and admission-race stacks. Treat these as independent source candidates until one integration branch is selected and its base is reconciled.

## 3. Lobby admission and cross-place handoff

### Current default branch mismatch

The inspected default main source still has:
- LobbyPolicy.MIN_PLAYERS = 8 and MIN_CAPACITY = 8;
- MultiplayerConfig MinimumPlayers = 8, PreferredPlayers = 10, MaximumPlayers = 12;
- LobbyService.SetMapSelection restricted to ForgottenValley and HollowForest;
- MapVoteService MAPS/count/tie logic restricted to ForgottenValley and HollowForest.

This contradicts the approved OD-060/OD-064 two-player minimum and OD-063 five-map scope at the current default branch. It is a source gap, not an owner-decision gap.

### Separate matchmaking branch progress

The branch codex/rs-matchmaking-matchplace-implementation-v4 updates the config to:
- social lobby: 1–24 members;
- match roster: 2–12 players;
- two-player floor and one Threat Controller.

Its LobbyPolicy correctly separates these two bounds. But the corresponding LobbyService and MapVoteService code still only accepts ForgottenValley and HollowForest. The five-map catalog update in PR #20 only adds the canonical map registry and its self-test; it does not itself update LobbyService or MapVoteService. The all-five-map admission and voting change must be atomic across lobby validation, voting/tie resolution, start gating, MatchBackend transfer record, MapLoader, ObjectiveService, RoleService and MatchService.

### Arrival milestones must remain distinct

The current MatchArrivalService sequence matters:
- durable transfer record reaches Completed when the expected roster has arrived at the reserved server;
- RosterCompleted fires inside the final arrival handler before the Start wrapper emits PlayerAdmitted for that final player;
- ProfileSessionService observes PlayerAdmitted and separately emits ProfileLoaded.

Therefore:
- TransferCompleted does not mean gameplay initialized.
- RosterCompleted does not mean every profile is ready.
- PlayerAdmitted does not mean ProfileLoaded.
- ProfileLoaded does not mean map/controller/objective readiness.
- MatchRuntimeReady must not be inferred from any one of these events.

MatchBackend is an initial lobby-to-match transfer authority. It is not the durable owner of active match phases, results, rewards or returns.

## 4. Pre-start roster loss and lifecycle generation

### Older MatchRuntimeService

The MatchRuntimeService in PR #14's branch is the older source version:
- it subscribes to RosterCompleted/ProfileLoaded/PlayerRemoving when Start is called;
- it ignores PlayerRemoving until _started;
- a player leaving after RosterCompleted but before all profiles load can leave the all-profile barrier false indefinitely;
- asynchronous InitializeMatch may yield while a player departs;
- on a non-retryable error it kicks connected roster members;
- retries selected role-history/persistence errors on a fixed five-second delay;
- it has no lifecycle generation token or durable abort/return coordinator dependency.

### Partial correction on another branch

codex/rs-matchmaking-matchplace-implementation-v4 adds _preStartRosterLoss/_rosterInvalidated state and a RosterInvalidated BindableEvent. It subscribes to PlayerRemoving before arrival starts, detects a roster member already gone when RosterCompleted arrives, and rechecks the invalidation flag after asynchronous InitializeMatch before it proceeds to StartMatch.

This closes part of the indefinite-wait window but does not complete the recovery path:
- no durable abort/result record is written by the RosterInvalidated event;
- no ReturnToHubCoordinator consumes it;
- _rejectRoster remains a Kick-only path for fatal startup failure;
- no lifecycle generation/token fences every asynchronous continuation;
- no exact durable roster revision/profile lease is revalidated at each yielding boundary;
- no complete partial initialization rollback and restart/return evidence is recorded.

The target lifecycle remains: freeze the exact roster, detect any pre-Active loss/failure, invalidate the current initialization generation, clean partial resources, persist the approved abort/return obligations, and only then release players or their profile ownership. Never silently shrink the roster. The specific grace, timeout and user-facing fallback must use approved owner policy, not guessed constants.

## 5. Map readiness and role/controller initialization

PR #14's five MapCatalog entries all have RuntimeReady=false, ManifestStatus=DesignOnly and version fields set to TBD. MatchService checks MapCatalog.IsRuntimeReady before initialization; MapLoader also checks readiness, template version, required folders and controller marker shape. This is correct fail-closed behavior.

The associated Studio generator writes only Workspace.AfterlifeGreyboxMaps prototypes. It does not create production ServerStorage/AfterlifeMaps templates. Its validator covers semantic folders, IDs and objective graph metadata; it does not prove physical traversability, one-Survivor completion, hazard fairness, accessibility, mobile performance or streaming readiness. The greybox review checklist remains an additional manual acceptance gate.

PR #21/#33/#34 authored/validated design manifests and a compiler; PR #35 integrates the compiler into a separate MapLoader branch. Production compile remains blocked while maps are DesignOnly/RuntimeReady=false. None of these facts establishes that any map is loadable or playable.

### Controller presentation gap

MapLoader distinguishes EmbodiedHunter and EnvironmentController and requires ThreatSpawn only for the embodied Monster maps. Disaster maps require ControllerAnchor and do not require a monster character. However, MapLoader:SpawnPlayers does not place the disaster controller player at ControllerAnchor. A separate, explicit controller staging/camera/command presentation integration is required. Do not treat ControllerAnchor as a character spawn.

## 6. Role-history commit and aborted match fairness

RoleService selects a Threat candidate through RoleHistoryStore:CommitSelection. That call:
- creates/claims an M_<MatchId> selection record;
- updates the selected user's persistent history Version, ThreatCount and LastThreatMatchId;
- marks the match selection record Committed.

This is performed during MatchService.InitializeMatch, before MatchRuntimeService calls StartMatch and before the match enters Preparation/Active. It is therefore a durable fairness mutation before gameplay starts.

RoleService:ClearAssignments only clears in-memory assignment maps and Player attributes. RoleService:FinalizeMatch calls RoleHistoryStore:ClearMatchSelection to remove the per-match selection record; it does not reverse the per-user ThreatCount/LastThreatMatchId update.

Some PR #14 MatchService initialization failure paths call ClearAssignments/cleanup without calling FinalizeMatch. MatchService:Destroy also clears assignments but does not finalize the role-history selection. Only the normal _cleanupMatch path at Closed calls FinalizeMatch.

This creates a policy and recovery gap: an aborted pre-start attempt can leave a committed Threat selection in the fairness history, affecting future rotation even though the match never reached Active. Decide and implement the correct fairness commit point. Options require owner review:
- assignment itself counts as being selected Threat, even if launch later aborts; or
- selection is a reservation until Active, with an idempotent finalize/release path for pre-start abort.

Do not just call ClearMatchSelection without reconciling the already-incremented per-user history, or assume FinalizeMatch reverses it. The storage model currently separates match selection cleanup from per-user history mutation.

## 7. Phase machine, effects and objective/escape authority

PR #14 MatchService provides a phase timer sequence and checks match outcome through ObjectiveService. But:
- PhaseChanged snapshots have no PhaseRevision;
- the PhaseChanged BindableEvent is also used for RewardRecoveryExhausted, mixing recovery status into the phase channel;
- MatchService keeps mutable ActiveSurvivorCount while ObjectiveService also owns ActiveSurvivorCount after MarkEscaped/disconnect-related state, so two aggregates can diverge;
- ObjectiveService contains the escaped-user ledger instead of a dedicated SurvivorStateService;
- the branch has no CombatService/SurvivorStateService composition;
- downed/revive and a versioned participant transition contract remain unimplemented in this source branch, even though downed/revive is owner-approved V1 scope.

PR #14's ObjectiveService.MarkEscaped creates per-user EscapedUserIds and decrements its ActiveSurvivorCount. It marks SurvivorEscapeComplete only when EscapedCount reaches SurvivorCount. MatchService responds to ObjectiveChanged only when changeType == Completed; partial escape currently emits EscapeUpdated. The candidate AtLeastOne escaped team-victory policy on PR #46 is not activated and is not a release decision. Keep the current all-escape behavior labelled as branch code behavior; do not adopt it as the approved canonical victory policy without reconciliation.

Required ownership:
- ObjectiveService: objective readiness/progress and objective graph revision.
- EscapeCoordinator: validates extraction interaction and stable EscapeOperationId.
- SurvivorStateService: per-user Active/Downed/Revived/Escaped/Eliminated/Disconnected/reconnect state and ParticipantRevision.
- MatchService: phase and final outcome authority, consuming versioned policy over canonical participant snapshots.
- MatchResultsService/Repository: immutable final result and associated obligations.

No animation, prompt, EscapeUpdated notification or client countdown can commit an individual escape or team outcome.

## 8. Disconnect retry and policy ordering

PR #14 MatchService.HandlePlayerRemoving commits DisconnectedUserIds before calling Threat DisconnectPolicy. If that policy throws or returns an invalid result, the marker is already set. A subsequent PlayerRemoving delivery returns early as "already handled", permanently suppressing the policy decision.

Draft PR #52 changes the ordering so the idempotency marker is committed only after a valid policy result. This is a narrow useful fix, but remains open/draft and is based on the separate codex/rs-match-runtime-admission-race branch. It is not merged into PR #14 or main.

The full approved OD-022 lifecycle additionally requires a bounded Threat Controller grace state followed by explicit forfeit if the human controller does not return. It must not silently promote a bot or allow PlayerRemoving to immediately resolve an outcome without the approved policy lifecycle. Survivor disconnect and reconnect uses OD-023 fresh server-verified MatchReconnect and valid profile lease; disconnect is not automatically escape or elimination.

## 9. Result, reward and return causality

PR #14 retains the older sequence:
1. MatchService determines a candidate outcome.
2. It stops the phase timer and calls RewardService.AwardMatchRewards using a mutable MatchService snapshot.
3. RewardService attempts grants for each participant through PlayerDataService, which requires an active loaded profile session.
4. MatchService sets Outcome and enters Results only if the whole reward batch reports success.
5. If the attempt cap is reached, MatchService emits RewardRecoveryExhausted through PhaseChanged and has no durable result/return handoff.

This couples match finalization to every online profile grant. A disconnected participant or profile lease release can hold up the entire match's Results transition, despite the approved OD-013/014 design allowing independent per-player grant delivery and return progression once the Result + RewardPlan + ReturnLedger are durable.

Required sequence:
1. MatchService resolves one terminal decision from canonical participant state and approved policy.
2. MatchResultsService validates and freezes one immutable ResultId/ResultFingerprint and complete versioned RewardPlan.
3. MatchResultsRepository commits Result + RewardPlan + per-player GrantDeliveryLedger + independent ReturnLedger.
4. RewardService claims/delivers each participant's grant through a valid profile lease; Pending/Unavailable remains reconcilable and does not rewrite the immutable result.
5. ReturnToHubCoordinator processes each player's independent return obligation. A return does not need to wait for every grant to be Applied if the approved durable plan and return obligations exist.
6. LobbyPlace ReturnArrivalService verifies the return attempt and records idempotent arrival.
7. Requeue is allowed only after verified return and the approved party-continuity policy.

PR #18 contains the aggregate repository; PR #19/26 contain service ports and return pieces; PR #27/#28 contain shutdown work. These source candidates are not yet composed into PR #14's broad gameplay graph. Keep the readiness gate closed until the exact approved shared repository and adapters are constructed.

## 10. Shutdown, profile lease and return preservation

PR #14's MatchPlaceBootstrap registers one direct BindToClose(cleanup) callback and destroys services with pcall. It has no single ShutdownCoordinator instance and no explicit bounded drain/ledger handoff. The separate PR #27 adds a singleton coordinator with deterministic ordered drains and one global deadline; PR #28 wires shared shutdown ownership into both place bootstraps. These branches are not yet the same composition as PR #14.

Roblox permits multiple BindToClose callbacks and runs them in parallel; the server waits up to 30 seconds for them to finish. Independent callbacks can race over the same profile/receipt/reward/return state. Use one shutdown owner, one global monotonic deadline and explicit per-drain statuses. Pending or failed work remains unresolved; late completion must not be reported as success.

The shutdown owner must:
- stop new admission and new gameplay mutations;
- freeze or checkpoint the active lifecycle;
- preserve immutable result/reward/return obligations and receipt work;
- reconcile or safely hand off in-flight per-user operations;
- drain per-user mutation queues in order;
- release only the exact current profile LeaseToken/LeaseGeneration after critical operations are resolved or durably handed off;
- destroy dependent services in reverse dependency order.

Roblox DataStore guidance explicitly warns that retrying an older write after a newer write can overwrite newer state; retries for a key must preserve order, use bounded exponential backoff plus jitter, and treat failed writes as potentially unknown outcomes until reconciled.

## 11. New Codex acceptance gates

Add after R28–R34:

**R35 — Admission lifecycle and generation fencing**
- Distinguish durable transfer completion, RosterCompleted, PlayerAdmitted, ProfileLoaded, gameplay readiness and Active phase.
- Subscribe all consumers before arrival producer starts.
- On any pre-Active roster loss/profile failure, invalidate the lifecycle generation, cancel/ignore stale async continuations, clean partial map/service state and enter the approved durable abort/return flow.
- No indefinite AwaitingProfiles, silent roster shrink or Kick-only terminal path.

**R36 — Lobby/match policy parity**
- Validate OD-067 social lobby 1–24 separately from match roster 2–12 and OD-060/064's 1+1 minimum.
- Five MapIds accepted consistently by LobbyService, LobbyPolicy, MapVoteService, MatchBackend, MatchService, MapLoader, ObjectiveService, MapCatalog and manifest compiler.
- Map not ready means no vote/selection/start; no catalog-only launchability.

**R37 — Map version and production readiness**
- All map manifest/version bundles are non-TBD and match canonical template/content/graph/catalog/controller identities.
- ServerStorage runtime templates are authored; not Workspace greyboxes.
- Production manifest compile, exact template validation, streaming, spawn and required solo objective traversal pass before RuntimeReady can become true.

**R38 — Phase/effect causality**
- PhaseRevision increments once per valid phase transition; phase notifications contain only phase facts.
- RewardRecovery/StartupRecovery/ReturnPending are separate lifecycle events.
- Timers are derived from authoritative phase/deadline state and cannot be restarted or expired by client time.
- Match, map, phase, ability/effect and domain revisions fence stale state.

**R39 — Participant and escape authority**
- SurvivorStateService is canonical for participant state/revision; no competing ActiveSurvivorCount writers.
- ExtractionReady is distinct from each ParticipantEscaped event.
- Downed/revive, disconnect, grace, reconnect, terminal state and victory policy are explicit server contracts.
- No unapproved all-escape or at-least-one victory threshold.

**R40 — Role-history reservation and fairness**
- Define whether durable ThreatCount increments at selection or Active start.
- Pre-start failure must either preserve a selection under approved fairness policy or idempotently release/reconcile its reservation without double increment.
- MatchId selection record and per-user history outcome remain consistent across retry, startup abort and shutdown.

**R41 — Immutable result and independent obligations**
- Result + RewardPlan + GrantDeliveryLedger + ReturnLedger commit before Results presentation and before transient profile grants.
- RewardService only delivers persisted obligations; one player's Pending grant does not strand other returns.
- Return arrival is verified and idempotent; requeue waits for approved verified return/party policy.

**R42 — Disconnect retry and bounded shutdown**
- Do not commit disconnect idempotency before the owning policy has a valid durable decision.
- One ShutdownCoordinator owns BindToClose with one global bounded deadline.
- Persist/handoff unresolved receipts, results, grants, returns, transfer and profile operations; late work remains Pending/Failed, never retroactively Succeeded.

## 12. Required verification matrix

Before marking lifecycle gates closed, test:
- final arrival ordering: RosterCompleted before last PlayerAdmitted/ProfileLoaded;
- member departure before RosterCompleted, between RosterCompleted/ProfileLoaded, during InitializeMatch yield, during SpawnPlayers wait and just before StartMatch;
- all-profile success with a stale RosterInvalidated event and a changed roster generation;
- initialization rollback after map load, hazard initialization, role history commit, controller initialization, spawn and objective/escape adapter initialization;
- role fairness selection retry after unknown DataStore outcomes, aborted prestart, failed spawn and normal completed match;
- all five map selections through public/private lobby, vote tie/no-vote/disconnect and final start;
- MapVersion mismatch, missing template, PrototypeOnly template, missing ServerStorage marker and design-only manifest;
- phase transition at timer boundary, duplicate/out-of-order phase snapshot and RecoveryPending separate from PhaseChanged;
- single and multiple individual escapes, escape duplicate, escape while disconnecting, policy grace expiry, verified Survivor rejoin and Threat forfeit;
- RewardPlan persistence success with one/multiple profiles offline, one failed grant, duplicate GrantId, profile lease change, pending return and requeue;
- shutdown at each stage with long/yielding writes, unknown DataStore outcomes, overlapping profile/receipt/return drain, deadline expiry and a late callback;
- live DataStore/TeleportService behavior only in a separate authorized test environment with published valid place IDs.

Use TestService for deterministic pure/service cases, StudioTestService for multi-client role/roster cases, and separate Studio/physical-device evidence for teleport, network, camera/input and geometry. A passing service-double test is not a Studio/live multiplayer result.

## 13. Official Roblox Creator Hub references

Checked 27 December 2026:
- [Teleport between places — TeleportAsync server boundary, reserved server ID reuse, TeleportData privacy and TeleportInitFailed](https://create.roblox.com/docs/projects/teleport)
- [TeleportService API — TeleportAsync and TeleportInitFailed](https://create.roblox.com/docs/reference/engine/classes/TeleportService)
- [TeleportOptions — ReservedServerId](https://create.roblox.com/docs/reference/engine/classes/TeleportOptions)
- [Teleport to private servers — reserved server persistence/reuse](https://create.roblox.com/docs/projects/teleport-private-servers)
- [Data store best practices — ordered retry, backoff/jitter and unknown write outcomes](https://create.roblox.com/docs/cloud-services/data-stores/best-practices)
- [Data store errors and limits](https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits)
- [DataModel:BindToClose — parallel callback execution and 30-second server wait](https://create.roblox.com/docs/reference/engine/classes/DataModel)

## 14. Status

- [x] Default main and targeted draft source branches inspected.
- [x] PR/branch stack bases and merge states compared.
- [x] Lobby/Match admission and five-map selection gaps traced.
- [x] Roster/profile/event ordering and pre-start race compared.
- [x] Map readiness and prototype-versus-runtime distinction verified.
- [x] Role-history commit and abort cleanup boundary inspected.
- [x] Phase, escape, disconnect and reward sequencing audited.
- [x] Result/reward/return/shutdown branch separation recorded.
- [x] R35–R42 Codex gates and verification matrix added.
- [ ] One integrated implementation branch selected/rebased.
- [ ] Source/contracts reconciled on the same exact branch.
- [ ] All five production map bundles/templates validated.
- [ ] Result/reward/return/shutdown services composed.
- [ ] Automated tests executed.
- [ ] Studio, TeleportService, live DataStore and multiplayer verification.
- [ ] Owner production acceptance.

No game source files, assets, Roblox instances or tests were changed/created/executed by this audit.


## Direct draft review links

- [PR #14 — five-map runtime and threat effects](https://github.com/enginejank-arch/Afterlife/pull/14)
- [PR #13 — lobby client runtime](https://github.com/enginejank-arch/Afterlife/pull/13)
- [PR #20 — five-map catalog contract](https://github.com/enginejank-arch/Afterlife/pull/20)
- [PR #21 — five-map manifest authoring](https://github.com/enginejank-arch/Afterlife/pull/21)
- [PR #33 — manifest identity parity](https://github.com/enginejank-arch/Afterlife/pull/33)
- [PR #34 — manifest compiler](https://github.com/enginejank-arch/Afterlife/pull/34)
- [PR #35 — manifest compiler integration](https://github.com/enginejank-arch/Afterlife/pull/35)
- [PR #17 — MatchPlace readiness/runtime composition](https://github.com/enginejank-arch/Afterlife/pull/17)
- [PR #18 — durable MatchResultsRepository](https://github.com/enginejank-arch/Afterlife/pull/18)
- [PR #19 — results/reward/return integration](https://github.com/enginejank-arch/Afterlife/pull/19)
- [PR #26 — results/return port](https://github.com/enginejank-arch/Afterlife/pull/26)
- [PR #27 — MatchPlace ShutdownCoordinator](https://github.com/enginejank-arch/Afterlife/pull/27)
- [PR #28 — centralized shutdown wiring](https://github.com/enginejank-arch/Afterlife/pull/28)
- [PR #40 — ThreatService orchestration](https://github.com/enginejank-arch/Afterlife/pull/40)
- [PR #46 — policy/results stack](https://github.com/enginejank-arch/Afterlife/pull/46)
- [PR #52 — disconnect policy commit-order fix](https://github.com/enginejank-arch/Afterlife/pull/52)

These links are navigation to draft review surfaces only. They are not evidence that the branches are merged, integrated with each other or runtime-verified.

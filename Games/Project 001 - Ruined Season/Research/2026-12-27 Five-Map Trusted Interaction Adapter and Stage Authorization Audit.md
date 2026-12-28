# Five-Map Trusted Interaction Adapter and Stage Authorization Audit

**Date:** 27 December 2026  
**Project:** Project 001 — Ruined Season  
**Scope:** ProximityPrompt-bound ObjectiveInteractionAdapter, TrustedInteractionAdapter, MatchService wiring, MapManifestCompiler interaction projection and multi-stage objective semantics  
**Status:** Static source audit on open/draft branches; no code edits, Luau tests, Studio execution or runtime interaction testing performed  
**Game repo:** `enginejank-arch/Afterlife`  
**Inspected branch:** `codex/rs-matchplace-gameplay-transaction-port` (PR #25 lineage) and shared descendants #35/#40  
**Vault branch:** `production/ruined-season-map-gameplay-expansion`

## 1. Executive findings

The game repository contains **two distinct interaction adapters** with different trust and data contracts:

1. `ObjectiveInteractionAdapter` binds directly to ProximityPrompt.Triggered events and calls ObjectiveService with ObjectiveId and ProgressAmount read from server-authored marker attributes.
2. `TrustedInteractionAdapter` accepts a bounded intent envelope (RequestId, TargetStableId, IntentType plus limited intent-specific fields), resolves a server-owned target registry and routes to Objective/Resource/Crafting/Shelter services.

The newer TrustedInteractionAdapter is the better architectural fit for the proposed point/stage registry, but it is not wired into the inspected MatchService or MatchPlaceBootstrap:
- MatchService holds `dependencies.ObjectiveInteractionAdapter`;
- MatchService initializes and destroys `ObjectiveInteractionAdapter`;
- MatchPlaceReadinessGate lists both adapter ModuleScripts as required modules, but this is structural presence only;
- TrustedInteractionAdapter is not instantiated by MatchService or MatchPlaceBootstrap in the inspected branch;
- no injected `AllowRequest` / `GetMatchContext` policy implementation was found in the inspected service tree;
- MapManifestCompiler does not produce a `manifest.Interactions` registry, while TrustedInteractionAdapter.Initialize requires one.

The current multi-stage point/stage design cannot simply be added as documentation while leaving the older adapter in control. The old adapter accepts any bound non-FinalEscape ProximityPrompt for an available objective and sends its server-authored ProgressAmount to ObjectiveService. It has no per-stage prerequisite/sequence owner. Several stages for one objective could therefore be triggered out of order if their prompts were enabled at the same time.

**Production blocker:** Codex must choose one canonical interaction architecture, define and compile the interaction/point/stage registry, wire the policy and lifecycle owner, and prove server-side stage order/idempotency before any objective prompts are enabled.

## 2. Source evidence

### 2.1 ObjectiveInteractionAdapter

Repository: `enginejank-arch/Afterlife`  
Branch: `codex/rs-matchplace-gameplay-transaction-port`  
File: `src/server/Services/ObjectiveInteractionAdapter.lua`  
Blob SHA: `76403bda3230095917898774fe95d6148379a895`

Observed behavior:
- Requires ObjectiveService, RoleService, MatchService and HttpService.
- Initializes from MatchId/mapData and reads `ObjectivePoints` in mapData.Model plus `mapData.ObjectiveDefinitions`.
- Reads point attributes `ObjectiveId`, `ProgressAmount`, `InteractionCooldownSeconds`.
- Infers ObjectiveType from the template objective definitions folder.
- Finds a ProximityPrompt descendant and connects `prompt.Triggered`.
- Allows non-FinalEscape prompts only; final escape is delegated to EscapeCoordinator.
- Checks current MatchId and match phase (Active/Escalation/FinalObjective), Survivor role, living Humanoid, HumanoidRootPart, server-measured distance and server raycast LOS.
- Uses prompt.MaxActivationDistance as the configured range reference, then checks the player's actual server-observed distance.
- Applies one cooldown keyed by UserId + ObjectiveId.
- Generates a fresh server GUID for each prompt trigger and calls ObjectiveService:UpdateProgress with the point's server-authored ProgressAmount.
- Does not use a stable InteractionId from the manifest, stable InteractionPointId, TargetStableId, StageId, stage prerequisites or client request correlation.
- Does not accept MapVersion or a compiled Interaction manifest in Initialize.

This adapter is a server-side improvement over trusting raw client progress, but it is a relatively coarse prompt-to-objective-progress bridge, not a full typed interaction transaction system.

### 2.2 TrustedInteractionAdapter

File: `src/server/Services/TrustedInteractionAdapter.lua`  
Blob SHA: `08444f42bd05ca750ffb53249d58f1a799173cf5`

Observed behavior:
- Constructor requires Players, optional Workspace, Clock, AllowRequest and GetMatchContext; it stores RateConfig.
- `Initialize` requires MatchId, MapId, MapVersion, mapContext.Model and `manifest.Interactions`.
- Registry entries have InteractionId, TargetStableId, IntentType, Instance/ResourceNodeId, ObjectiveId, ProgressAmount, ResourceNodeId, RecipeId, BuildableId, AllowedPhases, AllowedRoles, MaxDistance, CooldownSeconds, Generation, StationContext and Placement.
- TargetStableId is the registry key; duplicate TargetStableId values are rejected.
- World validation checks Player membership, live target inside mapContext.Model, alive character/root, server-measured distance and server raycast LOS.
- Intent envelope is bounded: RequestId, TargetStableId, IntentType; only defined craft/shelter option fields are accepted and fingerprinted.
- Same RequestId/same payload returns the previous result; changed payload under the same RequestId returns Conflict.
- Server resolves the TargetStableId to its stored definition and supplies ObjectiveId/ProgressAmount/ResourceNodeId/RecipeId/BuildableId from the server definition.
- It checks current MatchId/MapVersion/InRoster through GetMatchContext, AllowedPhases, AllowedRoles, per-InteractionId cooldown and injected AllowRequest.
- Server generates OperationId and routes Objective/Resource/Craft/Shelter operations.
- It exposes local server ActionChanged and GetInteractionStatus; no prompt binding/remote gateway is implemented in this module itself.

**Integration dependencies not satisfied by static source presence**
- The adapter requires `AllowRequest` and `GetMatchContext` callbacks. No canonical policy module or composition injection for these dependencies was found in the inspected MatchPlace source.
- It needs `manifest.Interactions`, but the inspected MapManifestCompiler output does not include an Interactions field.
- No MatchService/MatchPlaceBootstrap construction or invocation of TrustedInteractionAdapter was found.
- MatchPlaceReadinessGate requires a ModuleScript named TrustedInteractionAdapter but only verifies structural presence/readiness; it does not prove construction or use.
- The adapter's `MAX_OPERATIONS = 512` is a match-local ledger cap. Capacity under 11 Survivors, repeated resource/craft/shelter/objective interactions and retries requires explicit test/load analysis and a bounded pruning/persistence policy.

### 2.3 Actual MatchService wiring

File: `src/server/Services/MatchService.lua`  
Branch: `codex/rs-matchplace-gameplay-transaction-port`  
Blob SHA: `31b99902331b91fe3aeba867526977e5d7c3c376`

Observed behavior:
- Constructor reads `dependencies.ObjectiveInteractionAdapter` into `self._objectiveInteractions`.
- Exposes `SetObjectiveInteractionAdapter`.
- During match initialization, after map load/objective init/role assignment/roster setup, it calls `self._objectiveInteractions:Initialize({MatchId, MapId}, mapData)`.
- On failure/cleanup, it calls `self._objectiveInteractions:DestroyMatch(matchId)`.
- It does not construct or invoke TrustedInteractionAdapter in the inspected path.

### 2.4 MatchPlaceReadinessGate and bootstrap

- `MatchPlaceReadinessGate.lua` SHA `8646b61a9967ca3e1e15e94c377edfa6c05d99af` lists both ObjectiveInteractionAdapter and TrustedInteractionAdapter among required ModuleScript names. It checks presence, not object construction or wiring.
- `MatchPlaceBootstrap.server.lua` SHA `6eedfb21bfae4c73b3477d96380c5a2d80e720fe` applies that readiness gate and constructs admission/profile/monetization services. It does not construct the full gameplay graph or the TrustedInteractionAdapter in the inspected file.

## 3. Compiler/manifest mismatch

The PR #35 MapManifestCompiler is a typed Luau compiler over MapManifestCatalog. It currently does not define or emit `manifest.Interactions` in the inspected source. The PR #25 TrustedInteractionAdapter expects that field and fails initialization if it is missing.

The YAML/Obsidian point-stage registries currently have:
- `InteractionPointId` (physical station);
- `InteractionId` (discrete action);
- `ObjectiveId`;
- `RegionId`;
- `TargetMarkerId`;
- `StageId` / StageOrder;
- tool and consumed-input semantics;
- cancel/retry/idempotency policies.

The compiled manifest must carry these exact fields through a versioned schema. It must bind each TargetStableId to a server-resolved instance/marker group. It must not take raw Instances or client coordinates from the manifest at runtime.

## 4. Multi-stage objective risk

The current `ObjectiveInteractionAdapter` binds a prompt to one objective and a ProgressAmount. It only checks whether the ObjectiveService will accept progress. It does not check the expected StageId. If an objective uses several prompts (e.g. generator diagnose/component/install/reset or firebreak segment A/B/confirm) and each prompt maps to the same active ObjectiveId, a Survivor may be able to trigger any enabled prompt in any order. The objective graph itself does not encode substage order.

The TrustedInteractionAdapter can store multiple definitions with unique TargetStableId values that reference the same physical station Instance, because it rejects duplicate TargetStableId but not duplicate Instances. However, its request envelope contains TargetStableId; if each stage has a distinct TargetStableId, the server must still reject an out-of-order stage through the injected AllowRequest/policy or an explicit stage-state owner. A stable target ID is not stage authorization by itself.

**Required rule:** point identity and physical Instance identity are not authorization. The server's current objective/interaction state chooses which stage is allowed; client visibility or a client-selected TargetStableId cannot skip the sequence.

## 5. Recommended canonical architecture

Prefer one authoritative interaction system, not two concurrent objective adapters.

### 5.1 Manifest and point registry
Compile:
- InteractionPointId → RegionId / TargetMarkerId / point geometry group;
- InteractionId → ObjectiveId / StageId / StageOrder / IntentType / expected state;
- AllowedRoles/Phases;
- RangeProfileId / server LOS requirement;
- required tools vs consumed input ItemIds;
- server progress/commit/cancel/retry/idempotency policy;
- client prompt verb / caption / input profile.

### 5.2 Server target resolution
- Client submits RequestId + TargetStableId + IntentType only.
- Server resolves target ID to registered definition and target marker group under the pinned MatchId/MapVersion.
- The same InteractionPointId may own several separate TargetStableIds/stage entries, possibly bound to the same station Model or distinct child marker BaseParts/Attachments.
- No raw Instance, ObjectiveId, StageId, ProgressAmount or world coordinate is accepted from client.

### 5.3 Stage state
- Objective/InteractionStage owner determines ExpectedStageId and allowed transitions.
- Only the current stage can commit. Other stage target requests reject with a stable reason code.
- Successful commit creates one server-generated OperationId and advances StageId atomically with required inventory consumption.
- Duplicate RequestId with same semantic payload replays the original result; payload mismatch conflicts.
- Retry does not consume a second item or advance another stage.
- Cancelling a hold/prompt follows a per-stage policy; already committed stages persist.
- Stage advancement is not based solely on the ProximityPrompt being Enabled/visible.

### 5.4 Adapter and lifecycle
- Choose TrustedInteractionAdapter or a versioned evolution of ObjectiveInteractionAdapter as the only mutation gateway.
- Remove the duplicate path from MatchService or make the legacy adapter a presentation bridge that cannot mutate objective progress directly.
- Provide an explicit server-owned AllowRequest/InteractionPolicy module that checks match, map version, phase, participant state, role, rate, cooldown, expected objective stage, resource/tool requirements, and any action-specific policy.
- Provide a GetMatchContext callback that returns the canonical per-user role/phase/MapVersion/roster state from approved owners.
- Construct adapter in one MatchPlace composition root, initialize it with the exact compiled manifest and loaded MatchData, bind server remotes, provide initial snapshot/reconnect status, and destroy it with the match.
- Readiness gate should validate the required policy module/adapter wiring or composition, not merely ModuleScript existence.

## 6. New Codex tests required

1. Trusted adapter rejects initialization if compiled manifest has no Interactions.
2. Every TargetStableId is unique; multiple stages can share an InteractionPointId and Instance only when their target IDs/stage definitions are distinct and approved.
3. Client cannot submit ObjectiveId, StageId, ProgressAmount, tool quantity, target Instance, or CFrame.
4. Request to Stage 2 before Stage 1 commit is rejected.
5. Stage 1 commit reveals/authorizes Stage 2 through server snapshot; client cannot force it.
6. Two prompts at one station map to separate TargetStableIds and both resolve to the intended physical point/target marker.
7. Duplicate RequestId with identical intent replays result; changed TargetStableId/IntentType conflicts.
8. Prompt disabled/locally changed/out-of-range/occluded requests reject with no progress/item mutation.
9. Wrong role, non-living state, wrong phase, wrong MapVersion, stale marker and out-of-match player reject.
10. Request-level rate-limit flood is blocked before per-interaction cooldown; 1v1 and 1v11 load tested.
11. Objective progress and consumed input commit atomically; duplicate retry cannot consume twice.
12. Adapter restart/rejoin resynchronizes current point/stage/objective state; stale prompts do not re-open committed stages.
13. The old ObjectiveInteractionAdapter path cannot advance objectives when the canonical TrustedInteractionAdapter is enabled (prevent dual-write).
14. FinalEscape remains owned by EscapeCoordinator, not a generic Objective Interaction intent.
15. Full tests across all five maps and every multi-stage point in the new point/stage registry.

## 7. Current source status

| Component | Static source status | Not proven |
|---|---|---|
| ObjectiveInteractionAdapter | Present and wired into MatchService | Exact stage sequencing, version pinning, operation retry semantics |
| TrustedInteractionAdapter | Present as standalone module | Policy callback implementation, composition, remotes/client gateway, manifest Interactions field |
| MapManifestCompiler | Compiles objective/map/hazard etc typed data | InteractionPoint/Interaction/Stage fields not present in inspected compiler |
| MatchPlaceReadinessGate | Requires both adapter module names | It does not check which one is active or whether either is instantiated |
| MatchPlaceBootstrap | Readiness gate and profile/admission/monetization | Full gameplay graph composition and adapter construction |
| Prompt/marker prototypes | Studio generator creates disabled prompts and objective markers | No runtime prompt activation/interaction test |

No adapter or test has been executed in Roblox Studio in this audit.

## 8. Related vault authorities

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Objective Interaction Point and Stage Registry]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Runtime Projection and Solo Completion Parity Research Delta]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Catalog and Manifest Projection Parity Research Delta]]
- [[Architecture/2026-12-27 Five-Map Code PR Stack and Source Reconciliation]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]]

**Limitations:** Static source review only. No source modifications, policy implementation, test runs, Roblox Studio execution, live interactions or multiplayer validation.

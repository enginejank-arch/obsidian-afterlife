# Five-Map Objective Interaction Adapter Integration and Stage Enforcement Research Delta

**Date:** 27 December 2026  
**Project:** Project 001 — Ruined Season  
**Scope:** Prompt-bound ObjectiveInteractionAdapter, TrustedInteractionAdapter, MatchService integration, manifest compiler fields, point/stage target identity, policy callbacks and sequential interaction enforcement  
**Status:** Static source and branch audit; no code edits, tests or Studio execution performed  
**Game repo:** `enginejank-arch/Afterlife`  
**Inspected code lineage:** PR #25 `codex/rs-matchplace-gameplay-transaction-port` and descendants #35/#40  
**Vault branch:** `production/ruined-season-map-gameplay-expansion`

## 1. Executive findings

The game repository contains two distinct server interaction systems, but only one is wired into the inspected MatchService:

- `ObjectiveInteractionAdapter` is connected directly to ProximityPrompt.Triggered and mutates ObjectiveService progress using server-authored ObjectiveId/ProgressAmount attributes.
- `TrustedInteractionAdapter` has a stronger generalized target/intent registry and transaction routing to Objective, Resource, Crafting and Shelter services, but the inspected MatchService and MatchPlaceBootstrap do not construct or invoke it.

The MatchPlaceReadinessGate requires both ModuleScripts to exist. That structural check does not prove which adapter is active, that either policy is wired, or that the runtime cannot accidentally enable both paths.

The newer TrustedInteractionAdapter expects:
- a compiled `manifest.Interactions` table, which the inspected MapManifestCompiler does not emit;
- injected `GetMatchContext` and `AllowRequest` callbacks, whose implementations are not present in the inspected composition;
- unique `TargetStableId` values.

The proposed five-map point/stage registry must therefore:
1. choose one canonical mutation gateway;
2. add interaction definitions to the versioned manifest/compiler;
3. assign one unique TargetStableId per discrete action stage;
4. bind multiple stage target IDs to one physical InteractionPointId/station where needed;
5. enforce expected stage on the server via an explicit policy/state owner;
6. prevent the client from bypassing stage order by submitting another valid-looking target ID.

## 2. Exact source audit

### 2.1 ObjectiveInteractionAdapter — active MatchService wiring on inspected branch

Game repo branch: `codex/rs-matchplace-gameplay-transaction-port`  
File: `src/server/Services/ObjectiveInteractionAdapter.lua`  
Blob SHA: `76403bda3230095917898774fe95d6148379a895`

Observed implementation:
- Requires ObjectiveService, RoleService, MatchService and HttpService.
- Initializes from `{MatchId, MapId}` plus `mapData`.
- Reads ObjectivePoints from the cloned map model and ObjectiveDefinitions from the server template data.
- Each marker carries ObjectiveId, ProgressAmount and InteractionCooldownSeconds.
- The adapter infers objective type from template ObjectiveDefinitions.
- It binds each non-FinalEscape ProximityPrompt.Triggered event.
- On trigger it checks current MatchId/phase, Survivor role, live Humanoid and root, server-observed distance and server raycast LOS.
- It rate-limits through one cooldown key per UserId + ObjectiveId.
- It generates a fresh GUID for each accepted trigger and calls ObjectiveService:UpdateProgress with server-authored ObjectiveId and ProgressAmount.
- It explicitly does not bind FinalEscape prompts; EscapeCoordinator owns individual escape.

**Limitations for the new five-map design**
- Does not use stable InteractionId or TargetStableId from a compiled manifest.
- Does not include MapVersion/InteractionGraphVersion in its initialization context.
- Does not enforce StageId/StageOrder or expected next stage.
- It treats a prompt trigger as one progress contribution for an ObjectiveId.
- Different stage prompts under the same available ObjectiveId can potentially be triggered out of order unless separate server prerequisites exist outside this adapter.
- Each prompt trigger creates a new GUID, so duplicate network/retry semantics are not stable across the same logical user request.
- Cooldown is per ObjectiveId, which can over-couple distinct stations/stages for one objective and does not provide a global request ingress budget.
- The adapter binds directly to prompt instances; it is not a typed general-purpose transaction boundary for resources, crafting and shelter placement.

This path is currently the one directly injected by MatchService.

### 2.2 TrustedInteractionAdapter — more capable module but not wired in inspected composition

File: `src/server/Services/TrustedInteractionAdapter.lua`  
Blob SHA: `08444f42bd05ca750ffb53249d58f1a799173cf5`

Constructor:
- Requires Players and a Clock; optionally accepts Workspace.
- Stores injected `AllowRequest` and `GetMatchContext` callbacks.
- Stores `RateConfig`, operation ledger and per-player cooldown state.

Initialize:
- Requires MatchId, MapId, MapVersion, mapContext.Model and `manifest.Interactions`.
- Builds a target registry keyed by `TargetStableId`.
- Each entry carries InteractionId, IntentType, target Instance/resource node, ObjectiveId/ProgressAmount, ResourceNodeId, RecipeId, BuildableId, AllowedPhases/Roles, MaxDistance, CooldownSeconds, generation and station/placement context.
- Rejects duplicate TargetStableId.
- Multiple entries may use the same underlying Instance if each has a different TargetStableId; the registry only rejects repeated TargetStableId keys.

HandleInteraction:
- Client request fields: RequestId, TargetStableId, IntentType plus limited intent-specific Placement/ReservationId/CraftRequestId/StructureId/RepairRequestId.
- Server resolves TargetStableId and validates IntentType.
- Same RequestId + semantic payload returns the previous operation; changed payload under the same RequestId conflicts.
- Enforces a bounded global operation ledger (`MAX_OPERATIONS=512`).
- Performs server-side Player/target/range/LOS validation.
- Calls injected `AllowRequest(player, definition, requestEnvelope)`.
- Calls injected `GetMatchContext(player)` and validates MatchId, MapVersion, roster membership.
- Validates AllowedPhases, AllowedRoles and per-InteractionId cooldown.
- Creates a server OperationId and routes to Objective, Resource, Crafting or Shelter services.
- Objective progress amount and ObjectiveId come from the server definition, not the client request.
- Local ActionChanged is a server BindableEvent; the module does not itself implement a client RemoteEvent gateway or prompt presentation.

**Limitations**
- No implementation of the injected AllowRequest / GetMatchContext policies was found in the inspected service tree; the dependency is required but its behavior is not proven.
- MapManifestCompiler in PR #35 does not emit `manifest.Interactions`.
- MatchService does not inject or initialize TrustedInteractionAdapter in the inspected branch.
- MatchPlaceBootstrap does not instantiate it.
- ReadinessGate merely requires the module's presence.
- The global 512-operation cap needs capacity/retention analysis for a full 1v11 match with objective, resource, crafting and shelter requests.

This module is a stronger architectural candidate, but not an active trusted interaction pipeline yet.

### 2.3 MatchService and bootstrap wiring

`src/server/Services/MatchService.lua` on PR #25 branch (blob `31b99902331b91fe3aeba867526977e5d7c3c376`) stores `dependencies.ObjectiveInteractionAdapter`, exposes `SetObjectiveInteractionAdapter`, calls its Initialize method after map/objective/role/roster setup, and destroys it during failures/cleanup.

The MatchPlaceReadinessGate (blob `8646b61a9967ca3e1e15e94c377edfa6c05d99af`) includes both `ObjectiveInteractionAdapter` and `TrustedInteractionAdapter` in its required ModuleScript list, but it does not validate which is wired or whether policy callbacks exist.

The inspected `MatchPlaceBootstrap.server.lua` (blob `6eedfb21bfae4c73b3477d96380c5a2d80e720fe`) validates the structural gate and constructs profile/admission/monetization services. It does not instantiate the complete gameplay graph or either objective adapter.

### 2.4 Compiler interaction schema gap

The PR #35 `MapManifestCompiler.lua` (blob `a800942d928b5d2eefe6496093cd48a417788b8b`) compiles objective/region/resource/shelter/hazard/ability data but the inspected compiler file does not define or emit an `Interactions` registry.

TrustedInteractionAdapter.Initialize explicitly fails if `manifest.Interactions` is missing or not a table.

The vault's point/stage registry is now more detailed than either runtime representation. It separates InteractionPointId, InteractionId, ObjectiveId, RegionId, TargetMarkerId and StageId/StageOrder, but that schema still requires a versioned compiler projection and target binding.

## 3. Multi-stage points and TargetStableId design

### 3.1 Why each action stage needs a distinct stable target key

TrustedInteractionAdapter uses `TargetStableId` as the registry key and rejects duplicate TargetStableId. Its request envelope contains TargetStableId, not StageId. That can support one physical station with several discrete stages if:
- each stage definition has a unique TargetStableId;
- each TargetStableId maps to the same InteractionPointId/station or its specific target part/attachment;
- the server AllowRequest/policy checks the current expected StageId before progress is committed;
- client cannot choose arbitrary next stage simply because it knows another TargetStableId.

### 3.2 Naming pattern proposal

Use a stable stage target identity independent from the physical point:
- Physical station: `AF_POINT_FURNACE_CONTROL`
- Action interaction: `AF_INT_FURNACE_DIAGNOSE`
- Target key: `AF_TARGET_FURNACE_DIAGNOSE`
- Objective: `AF_STABILIZE_FURNACE`
- Stage: `FURNACE_DIAGNOSE`, StageOrder=1

Subsequent stages:
- `AF_TARGET_FURNACE_ISOLATE`
- `AF_TARGET_FURNACE_COMPONENT`
- `AF_TARGET_FURNACE_COOLING`
- `AF_TARGET_FURNACE_CONFIRM`

Repeat across each map using unique IDs. A TargetStableId is a server registry key; it is not an entitlement to execute that stage.

### 3.3 Physical target binding options

Option A — one station model, multiple child target parts/Attachments:
- one InteractionPointId/station Model;
- one unique TargetStableId per stage;
- target Instance resolves to the exact BasePart/Attachment used for range/LOS;
- prompt display exposes only the currently valid stage.

Option B — one station Model shared by multiple stage definitions:
- each TargetStableId is unique;
- each definition resolves to same server-owned Model/point;
- the server policy checks ExpectedStageId before operation commit;
- range/LOS applies to the station anchor; avoid ambiguity from arbitrary first-descendant BasePart.

Option A is preferred when the panel contains spatially separate controls. Option B is acceptable for a single panel with sequential steps if each prompt/intent clearly reflects the expected stage and the server policy enforces it.

### 3.4 Server-owned stage enforcement

The client sends TargetStableId but never StageId. The server resolves target → definition → objective/stage. The policy checks:
- current MatchId/MapVersion;
- participant state/role/phase;
- objective state/prerequisite;
- ExpectedStageId for the owning InteractionPointId/ObjectiveId;
- whether previous stages are committed;
- whether tool/input resources are present;
- stage-specific cooldown and rate policy;
- operation idempotency.

If Stage 3 is requested before Stage 1/2, reject with a stable reason code. Only after server commit does the snapshot/prompt presentation expose the next stage. Hiding a prompt is UX, not security.

## 4. Recommended adapter ownership decision

The project should select one canonical objective/world-interaction mutation gateway. The newer TrustedInteractionAdapter is the better candidate for a unified objective/resource/crafting/shelter transaction boundary, but it requires schema and policy work before it can replace the older adapter.

Before migration:
1. Add `Interactions` and `InteractionPoints` to versioned manifest schema/compiler.
2. Add exact TargetStableId/InteractionPointId/InteractionId/ObjectiveId/RegionId/StageId relationships.
3. Implement AllowRequest and GetMatchContext policy owners with tests.
4. Integrate TrustedInteractionAdapter into the MatchPlace composition root, with an explicit server remote/prompt gateway.
5. Migrate MatchService away from direct ObjectiveInteractionAdapter mutation, or explicitly retain the old adapter only as a thin presentation/bridge that delegates to the canonical gateway.
6. Ensure only one path can mutate objective progress; add a dual-write prevention test.
7. Verify final escape remains owned by EscapeCoordinator, not generic Objective intent.
8. Remove the old adapter from required readiness list only after its path is retired; retain it only if there is an intentional documented use.

Do not enable both adapter pipelines simultaneously for the same target/ObjectiveId.

## 5. Operation ledger and rate-limit capacity

TrustedInteractionAdapter declares `MAX_OPERATIONS=512` for the entire initialized match adapter. It also stores a per-player last-action table and invokes injected AllowRequest. This raises two separate validation tasks:
- What is the request ingress/rate-limit policy implemented by AllowRequest? No implementation was found in the inspected branch.
- Is 512 sufficient for an eleven-Survivor match with objective multi-stage work, many resource collections, craft begin/commit, shelter placement/repair and retries?

Do not change the cap by guess. Derive a worst-case interaction budget from the map interaction/resource catalogs and expected match duration; test a sustained full-roster scenario, duplicate retries, disconnect/rejoin and ledger exhaustion. Define when records may be safely pruned or persisted after durable commit. A server restart/match teardown must not make an accepted but unresolved operation duplicate a mutation.

## 6. Required tests

- Exactly one adapter path can commit objective progress for a MatchId.
- Readiness checks adapter construction and policy dependencies, not just ModuleScript presence.
- Every compiled manifest has InteractionPoints and Interactions and all marker target IDs resolve.
- Every physical InteractionPointId maps to one or more unique TargetStableIds.
- TargetStableIds unique; multiple stages may share one station only by explicit registry definition.
- Stage N requested before N−1 committed rejects; prompt hidden/visible state cannot bypass.
- Same RequestId/payload replays result; changed payload conflicts.
- Client cannot send ObjectiveId, StageId, ProgressAmount, target Instance, item quantity or world coordinate.
- Wrong role, phase, participant state, MapVersion, range, LOS or cooldown rejects.
- Rate policy rejects flood before inventory/objective mutations.
- 1v1 and 1v11 full encounter operation volume stays within policy/ledger budget.
- Objective input consumption + progress commit atomic; retry never double-consumes.
- Target streams out/in; server registry/stage persists and UI resyncs.
- Disabled or modified ProximityPrompt settings do not grant or deny authority by themselves.
- FinalEscape prompts cannot advance generic ObjectiveService progress.
- All tests run against all five maps and every multi-stage task.

## 7. Current implementation classification

| Claim | Evidence-based status |
|---|---|
| ObjectiveInteractionAdapter source exists | Yes |
| ObjectiveInteractionAdapter wired into MatchService | Yes, in inspected PR #25/#35 descendant branch |
| TrustedInteractionAdapter source exists | Yes |
| TrustedInteractionAdapter wired into MatchService or bootstrap | Not found in inspected source |
| MatchPlaceReadinessGate lists both adapters | Yes; module-presence check only |
| ManifestCompiler emits manifest.Interactions | Not found in inspected compiler |
| Trusted AllowRequest/GetMatchContext policies implemented and injected | Not found in inspected service tree |
| StageId/ExpectedStage enforcement implemented | Not found |
| Stage-specific TargetStableId registry present in five maps | Not found; proposed by vault point/stage registry |
| Any adapter tested in Roblox Studio | No evidence in inspected PR/source |
| Complete MatchPlace interaction runtime | Not proven |

## 8. Related authorities

- [[Games/Project 001 - Ruined Season/Design/Maps/Five-Map Objective Interaction Point and Stage Registry]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Runtime Projection and Solo Completion Parity Research Delta]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Objective Point and Interaction Region Parity Audit]]
- [[Games/Project 001 - Ruined Season/Research/2026-12-27 Five-Map Trusted Interaction Adapter and Stage Authorization Audit]]
- [[Architecture/2026-12-27 Five-Map Code PR Stack and Source Reconciliation]]
- [[Games/Project 001 - Ruined Season/Design/Maps/Codex Five-Map Gameplay Systems and Implementation Prompt Pack]]

**Limitations:** Static branch/file inspection only. No policy callback, gateway remote, adapter, compiler or MatchPlace runtime was executed. No Roblox Studio or multiplayer behavior is claimed.


## 9. Adapter request ingress, operation-key and teardown findings

A second static pass over `TrustedInteractionAdapter.lua` (same PR #25 branch/blob `08444f42bd05ca750ffb53249d58f1a799173cf5`) found additional implementation details:

### Request ingress
- `RateConfig` is stored by the constructor, but the inspected source does not directly read it in the request path.
- The adapter calls its injected `AllowRequest(player, definition, requestEnvelope)` callback before MatchContext validation and before the transaction.
- Therefore, request ingress/rate limiting is delegated to that callback. Since no implementation/injection was found, no operational global/per-player rate policy can be claimed.
- Per-InteractionId cooldown exists, but it does not replace ingress flood protection or stage authorization.
- `GetMatchContext` is also injected and required, but no concrete provider/wiring was found in the inspected composition.

### Request operation key
The current request ledger key is built as:
`UserId .. "|" .. RequestId`
rather than including MatchId/MapVersion in the key. The canonical request fingerprint includes TargetStableId, IntentType and limited intent-specific fields. It does not include MatchId because that is derived from adapter context.

If one TrustedInteractionAdapter instance is reused across more than one match:
- the same UserId + RequestId in a later match can collide with the earlier operation key;
- the previous operation can be returned before GetMatchContext is checked;
- request IDs should either include MatchId/MapVersion in the ledger key or be guaranteed unique across the adapter lifetime;
- the server must clear/prune per-match records on teardown.

### DestroyMatch cleanup
The inspected `DestroyMatch(matchId, reason)` clears `_registry` and sets `_initialized=false`, but does not clear `_operations` or `_lastAction`. The final `Destroy()` clears both. If the adapter is match-scoped and always destroyed immediately after DestroyMatch, this may be harmless; if the service is reused, it can retain stale operation/cooldown records and cross-match request-key collisions.

**Required decision:** declare whether TrustedInteractionAdapter is one instance per match or a reusable long-lived service. If reusable, include MatchId/MapVersion in operation keys and clear per-match operation/cooldown records on DestroyMatch. Add lifecycle/reinitialization tests either way.

### Source contract compatibility
The vault's legacy trusted-interaction transaction design describes an InteractionInstance/ClientRequestId style entry point, while this draft module uses a bounded RequestEnvelope with RequestId, TargetStableId and IntentType. Treat the module source as a newer candidate API shape, not as proof that the existing API contract has been amended. Version the protocol and reconcile API Contracts/RemoteProtocol/MatchService before client implementation.


## 10. Legacy prompt adapter MapVersion and cooldown scope

A focused source reread of `ObjectiveInteractionAdapter.lua` (blob `76403bda3230095917898774fe95d6148379a895`) highlights two additional compatibility issues:

- Its Initialize context uses MatchId and MapId and reads `mapData.Model` / `mapData.ObjectiveDefinitions`; it does not explicitly pin or compare MapVersion / ObjectiveGraphVersion when binding target prompts. The new compiler/loader branch pins MapVersion in MapData, but the legacy adapter does not prove that the prompt registry matches that version.
- Its cooldown key is `UserId + ObjectiveId`, not InteractionId/TargetStableId/StageId. All stations under one objective share the cooldown. A legitimate next stage at a different station may be blocked by the previous stage's cooldown. Conversely, once the cooldown expires, the same prior stage can contribute progress again if ObjectiveService still accepts the objective and no stage-state owner rejects it.

**Required design correction**
- Cooldown key and rate policy should be scoped to the discrete InteractionId/TargetStableId/StageId and server participant, with any objective-wide budget separately explicit.
- The stage state owner is the primary guard against repeat/out-of-order progress; cooldown is abuse protection, not stage authorization.
- The compiled interaction registry must be pinned to MatchId + MapVersion + InteractionGraphVersion. Adapter initialization must receive and compare these versions to MapData.
- Prompt/marker callbacks must resolve to that exact pinned registry entry; stale target/prompt references after map reload or stream-out cannot commit.

Do not lengthen the objective-level cooldown merely to hide the stage-order defect. Define a correct stage transition policy.

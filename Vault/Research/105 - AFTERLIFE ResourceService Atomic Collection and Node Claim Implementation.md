# 105 — AFTERLIFE ResourceService Atomic Collection and Node Claim Implementation

**Date:** 2026-12-27  
**Status:** Source implementation authored; manifest, composition and runtime verification remain blocked.  
**Code branch:** `codex/afterlife-resource-service-f3`  
**Upstream:** PR #57 branch `codex/afterlife-movement-validator-b3`.

## 1. Cross-reference and source findings

This slice reconciles the current source and the following project contracts:
- Research/57: resource node claim → inventory transaction → commit/deplete, with uncertain outcome reconciliation.
- Research/63: candidate shared/map-specific item and node IDs; all numeric yield, node count, respawn, risk and economy tuning remains unapproved.
- Research/69: exact ResourceService API, stable CollectionGeneration identity, client request dedupe and transaction result semantics.
- Research/89: common transaction fingerprints, Pending/Unavailable uncertainty and no speculative compensation.
- PR #54 InventoryService: match-local atomic no-yield `ApplyInventoryTransaction`, revision precondition, operation fingerprint, per-player idempotency ledger and `GetTransactionStatus`.
- PR #54 MapLoader: `GetLoadedMap(matchId)` exposes the active cloned Model, but the template's `ResourceSpawns` folder is removed from the clone and separately returned. A live node cannot safely be assumed to be inside that stripped folder.

The approved resource/item catalog is candidate identity data only. It does not establish production grants or numeric balance. Therefore the service requires a versioned manifest to supply each node instance, region, item outputs, allowed phases and interaction radius. Missing values fail closed.

### Manifest mismatch that blocks direct integration

The separate five-map authoring stack was inspected rather than assumed compatible:

- PR #21 YAML uses `resources.nodes[]` entries with `nodeId`, `itemId`, `regionId`, `yield: TBD_POSITIVE_INTEGER` and `respawn: TBD_POLICY`.
- PR #34's compiler emits `Regions` and `Resources[]` records with `ResourceId`, `RegionId` and `ItemIds`. It does not emit concrete node-instance IDs, output quantities, allowed phases or interaction radii.
- The current greybox generator emits only `PrototypeOnly` resource candidate markers with `ResourceKind: TBD` and `Yield: TBD`; it does not supply runtime node identities or grants.
- PR #34's compiler uses a string MapVersion, while the PR #54 InventoryService and this ResourceService runtime context use an integer MapVersion.

ResourceService therefore consumes a *normalized, enriched production resource manifest*, not either raw YAML or the current MapManifestCompiler output directly. The adapter/compiler work must reconcile IDs, yields, output quantities and version types; it must not fill TBD values by guesswork. Initialization now requires `ManifestStatus=Approved`, `RuntimeReady=true`, `NumericTuningApproved=true`, `Purpose=Production`, exact MapId/MapVersion identity and a version bundle. Current manifests intentionally fail this gate.

## 2. Source added

`src/server/Services/ResourceService.lua` implements:

- Match/map/version-pinned initialization from `mapManifest.ResourceRegions` and `mapManifest.ResourceNodes`.
- An explicit `ResolveNodePart(matchId, mapVersion, mapModel, nodeDefinition)` injection. It must locate the live server-owned BasePart in the active Workspace clone.
- Node markers must be anchored, queryable, descendant of the active cloned map, and match authored `AfterlifeNodeInstanceId`, `AfterlifeResourceNodeId`, `AfterlifeResourceRegionId` and positive `AfterlifeCollectionGeneration` attributes.
- No invented item yields, interaction radii, cooldowns, respawn periods, coordinates or item definitions.
- Server-only context provider and `CanCollect` authorization; MovementValidator trust, phase, health, server-observed range and raycast line of sight are checked.
- Injected rate limiting; no hidden hard-coded collection rate.
- Stable server-generated CollectionOperationId and per-player ClientRequestId deduplication. Reuse of a request ID for a different node/generation conflicts.
- Claim-before-inventory mutation; a per-node generation can only be committed once.
- Inventory snapshot + atomic no-input/output `ApplyInventoryTransaction`; revision conflicts refresh the snapshot and retry the exact same operation ID/fingerprint under an injected retry ceiling.
- Pending/Unavailable/thrown inventory outcomes retain the node claim. `GetCollectionStatus` polls the same transaction identity; a NotFound status retries the same operation ID, never a new grant.
- Successful inventory mutation depletes the node; a stable EventId is sent to an injected idempotent ResourceCollected event sink. If event delivery is uncertain, the node stays depleted and status remains Pending until the same event is acknowledged.
- Readiness and region/node snapshots; shutdown refuses to discard pending collection obligations.

## 3. Exact injected interfaces and remaining blockers

ResourceService is intentionally not self-composing. The MatchPlace composition root must provide:
- `GetPlayerContext(player)` → exact UserId, InMatch, MatchId, MapId, MapVersion, Phase and Role.
- `CanCollect(player, context, nodeDefinition)` → approved role, tool and game-state authorization.
- `ConsumeRateLimit(player, context, now)` → server-owned token-bucket/rate policy.
- `ResolveNodePart(matchId, mapVersion, activeMapModel, nodeDefinition)` → live BasePart in the active cloned map.
- `EmitResourceCollected(event)` → idempotent event ingestion using EventId.
- Versioned ResourceManifest node definitions with all required approved values.

Current project blockers:
1. No production resource manifest or actual resource-node models/markers for any of the five maps.
2. Current MapLoader only allows Forgotten Valley and Hollow Forest in this PR stack; the five-map catalog/compiler branch is still separately stacked and not integrated.
3. ItemCatalog and InventoryRules remain unapproved and are required by InventoryService.
4. MovementValidator and ObjectiveInteractionAdapter are not yet constructed by MatchPlaceBootstrap; MovementValidator itself still requires an approved state-aware movement policy.
5. MatchPlaceBootstrap still lacks the complete MatchRuntime/gameplay composition graph.
6. ResourceService is not integrated into ObjectiveService or domain-event ingestion; only the injected event contract is provided.
7. Respawn scheduling/eligibility is not implemented because no approved respawn policy/timing exists.
8. Fifteen schema cases are authored but not registered in an automated test runner or executed.

## 4. Verification status

- Source, test and documentation were committed and fetched back from GitHub.
- No Luau parser/type analysis, TestEZ or standalone test execution was performed.
- No Roblox Studio, staging multiplayer, live inventory/item grant, map asset or human playtest verification was performed.
- PR is a draft child of PR #57. No merge or deployment is claimed.

## 5. Re-evaluated next workorder

1. Implement CraftingService using preview-only BeginCraft and one atomic InventoryService input/output transaction with stable operation identity; no timed crafting until reservations/expiry/recovery are approved.
2. Define versioned ItemCatalog/InventoryRules and starter inventory ownership without inventing numeric stack/weight/capacity/grant values.
3. Continue B3 trust propagation into crafting, shelter, combat and escape when those modules exist.
4. Reconcile PR #54/#57/#58 and the wider F0 stack before shared bootstrap edits.
5. Continue B0 terminal result/reward/return acceptance and B2 client journey audit.
6. Do not set a map RuntimeReady until real templates, resource/objective/shelter markers, full traversal and Studio verification are complete.

## 6. Official platform grounding already recorded

See Research/104 for Roblox Creator Hub security references. The service follows the server/client security boundary, treats proximity/prompt activation as untrusted, verifies server-observed world context and uses stable idempotent operation identities. No DataStore or MemoryStore write is introduced by this match-local service; persistent player data remains outside resource-node ownership.


## 7. Parallel resource/compiler stack reconciliation — 2026-12-27

Open PR #59 introduces a second ResourceService/ObjectiveInteractionAdapter implementation on a separate MatchPlace composition stack. That ResourceService consumes `MapResourceDefinitionCompiler` output via `Initialize(matchContext,mapContext,definitions)`, clones source node Parts into `ResourceNodes`, and exposes a different snapshot/event API than PR #58's stricter manifest + live-node resolver + transaction reconciliation contract. PR #59 preserves ResourceId/RegionId and adds a candidate GameplayCatalog/compiler, but its resource flow still has a different claim/retry/MovementValidator integration contract.

The two service files must not be overlaid or merged blindly. Build one reconciled ResourceService implementation with the map compiler's identity bridge, the stricter operation reconciliation/idempotency semantics from PR #58, the explicit MovementValidator gate from PR #57, and the final composition root. Resolve MapVersion's string-vs-integer mismatch and retain ResourceId/RegionId through snapshots/events. Current GameplayCatalog is OwnerReviewRequired/RuntimeReady=false and production yields/tuning remain TBD, so neither stack makes resources production-ready.

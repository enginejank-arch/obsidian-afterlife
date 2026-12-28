# 106 — AFTERLIFE CraftingService Atomic Preview and Commit Implementation

**Date:** 2026-12-27  
**Status:** Source implementation authored; recipe catalog, composition and runtime verification remain blocked.  
**Code branch:** `codex/afterlife-crafting-service-f3`  
**Upstream:** PR #58 branch `codex/afterlife-resource-service-f3`.

## 1. Cross-reference and source findings

This slice reconciles:
- Research/57: BeginCraft is a preview/validation stage and never consumes; CommitCraft is one all-or-nothing input/output transaction; pre-commit cancellation costs nothing; post-commit cancellation cannot revoke the result.
- Research/63: the named recipes and item identities are candidates, while all quantities, weights, stack limits, capacities, station requirements and craft timing remain unapproved/TBD. V1 default is atomic immediate crafting; animation is presentation after commit.
- Research/69: exact BeginCraft/CommitCraft/GetCraftStatus/CancelCraft state model and stable CraftOperationId.
- Research/89: stable operation fingerprint, inventory revision and uncertain-outcome reconciliation.
- PR #54 InventoryService: no-yield atomic transaction, match-local revision, same-operation replay and shared item validation.
- PR #58 ResourceService: same server-derived match context and injected MovementValidator/role/rate policy pattern.

## 2. Source added

`src/server/Services/InventoryService.lua` now includes `PreviewInventoryTransaction`:

- Reuses the exact item-line normalizer and `_buildCandidate` path used by atomic commits.
- Checks an expected inventory revision.
- Validates all input removals, output additions, item map allowlists, stack limits, total weight and slot capacity.
- Returns current/projected snapshots, weight delta and slot delta.
- Performs no inventory, revision or operation-ledger mutation.

`src/server/Services/CraftingService.lua` provides:

- Production-approved, map/version-pinned RecipeManifest admission.
- Unique recipe identity/version, catalog version, operation schema, InstantAtomic mode, allowed maps/roles/phases, station type and normalized input/output lines.
- BeginCraft preview with stable ClientRequestId dedupe, read-only InventoryService preview, role/phase/level/game policy callback, MovementValidator trust, server-owned station resolver, anchored/queryable station marker, approved range, server-observed distance, line of sight and injected rate limiting.
- CommitCraft revalidation and one stable-ID InventoryService transaction with complete inputs and outputs.
- Revision-conflict refresh under the same CraftOperationId and semantic payload.
- Pending/Unavailable/thrown-result reconciliation through GetTransactionStatus; NotFound retry reuses the same operation ID.
- Pre-commit CancelCraft with no item mutation. Pending or committed operations cannot be canceled/refunded by this method.
- CraftCommitted event delivery with EventId = CraftOperationId; uncertain event delivery retains Pending state and replays the same idempotency key.
- Match shutdown refuses to discard pending inventory or event obligations and cancels ready previews without consuming ingredients.

## 3. Explicit manifest and tuning gates

The service consumes an enriched production RecipeManifest, not the current design-only SharedCatalog. The manifest must explicitly supply:
- `CatalogStatus=Approved`, `RuntimeReady=true`, `NumericTuningApproved=true`, `Purpose=Production`.
- exact MapId and integer MapVersion matching the active InventoryService/MatchContext.
- SchemaVersion, CatalogVersion and VersionBundle.
- Each recipe's version, operation schema, `CraftMode=InstantAtomic`, explicit station type, allowed maps/roles/phases, input quantities and output quantities.

The existing SharedCatalog still marks stack limits, weights, capacity, ingredient/output quantities, station requirements and craft duration TBD. This service does not invent any of them. Timed crafting, inventory reservations, expiry, cancellation compensation and asynchronous craft jobs are not implemented.

## 4. Remaining integration blockers

1. No approved RecipeManifest/SharedCatalog runtime projection or production item catalog exists.
2. InventoryService ItemCatalog and InventoryRules still lack approved stack/weight/capacity values.
3. The current map manifest/compiler stack does not emit approved craft station definitions or station markers.
4. MatchPlaceBootstrap still does not construct InventoryService, MovementValidator or CraftingService.
5. MovementValidator still needs approved role/movement state policy.
6. CraftCommitted needs an idempotent server-owned domain-event consumer and ObjectiveService integration where relevant.
7. The test file has fourteen schema cases authored but is not registered in an automated runner or executed.

## 5. Verification status

- Source and documentation were committed and fetched back from GitHub.
- No Luau parser/type analysis, TestEZ/automated test run, Roblox Studio, staging multiplayer or live craft transaction was executed.
- No production recipe catalog or economy approval is claimed.
- This is a draft child of PR #58; no merge or deployment is claimed.

## 6. Re-evaluated next workorder

1. Implement ShelterService read-only CanPlace preview and idempotent ReservePlacement/CommitPlacement/CancelPlacement using BuildableKit consumption only once.
2. Extend ItemCatalog/InventoryRules only after owner-approved quantities/weights/stack limits exist; no invented economy.
3. Continue B3 trust propagation into shelter, combat and escape.
4. Continue F2 MatchPlace composition with explicit dependency construction and teardown.
5. Continue B0 terminal results/rewards/return and B2 client HUD/player journey acceptance in parallel.
6. Reconcile PR #54 → #57 → #58 → #59 with the map/matchmaking branches before shared bootstrap integration.


## 7. Code-review corrections before PR

A second source review found and corrected three state/contract issues before publishing this slice:

1. **Ready status safety:** `GetCraftStatus` now returns the stored Ready preview directly. A status query cannot interpret InventoryService NotFound as permission to apply ingredients/outputs. The pure status classifier `GetNonReconcileStatus` is used by reconciliation and has four focused cases.
2. **Request-ID concurrency:** after injected authorization and inventory preview, BeginCraft rechecks the per-player client request key and operation budget immediately before generating/persisting a new operation. Two concurrent retries using the same request key cannot create two CraftOperationIds.
3. **Readiness tuple:** Initialize now explicitly unpacks GetReadiness status/snapshot/reason; it does not accidentally return the status string in the snapshot position. Failed readiness clears the provisional active record.

The authoritative MatchService phase transition table was cross-checked. V1 gameplay phases are Lobby → Preparation → Active → Escalation → FinalObjective → Results → Returning/Closed. RecipeAllowedPhases intentionally admits only Preparation, Active, Escalation and FinalObjective; crafting in Lobby/Results/Returning is excluded.

The test inventory now contains eighteen schema/state-classifier cases. These remain authored source only, not executed tests. These corrections reduce source-level hazards but do not replace Luau analysis or Studio fault-injection testing.
 

## 8. Concurrent map/catalog implementation reconciliation

A separate open implementation PR, [#59](https://github.com/enginejank-arch/Afterlife/pull/59), adds `GameplayCatalog`, `MapResourceDefinitionCompiler` and resource/catalog test suites on branch `codex/implementation-objective-interaction-matchplace-v1`. Its exact source outputs were inspected to prevent inventing an assumed integration:

- `GameplayCatalog.CompileRecipeCatalog` returns a dictionary keyed by RecipeId. The recipe values carry RecipeVersion, Inputs, Outputs, AllowedPhases as a boolean set, and optional RequiredStationTag.
- The current CraftingService runtime manifest expects an array of recipe definitions and additionally requires OperationSchemaVersion, CraftMode, StationType, AllowedRoles and AllowedMaps.
- The catalog compiler does not yet emit the required role policy, station type, or operation schema/runtime policy tuple. RequiredStationTag must not be silently reinterpreted as a StationType without an explicit map station adapter.
- The new `GameplayCatalog` remains `OwnerReviewRequired`, `RuntimeReady=false`, `NumericTuningApproved=false`; its compiler blocks production output until owner approval.
- The map compiler uses string MapVersion values. The present PR #54 InventoryService/CraftingService branch uses integer MapVersion in match context. The integration branch must choose and consistently migrate one version representation; do not stringify/parse or coerce without a schema/version migration.
- PR #59 also replaces ObjectiveInteractionAdapter and ResourceService on a separate MatchPlace composition stack. Its ResourceService contract is `Initialize(matchContext,mapContext,definitions)`, whereas this branch's resource service has the manifest/resolver API documented in Research/105. They are competing implementations, not safe file-level additive changes.

Therefore PR #60 remains stacked on PR #58 and does not import PR #59's catalog/compiler source. Before a single integration PR is made, reconcile one canonical InventoryService, ResourceService, ObjectiveInteractionAdapter and MapVersion schema; then add an explicit `GameplayCatalog` → `RecipeManifest` adapter which requires owner-approved role and station policy. The parallel compiler branch is valuable research and code, but its catalog is not production-ready or directly plug-compatible today.



## 9. Shelter dependency follow-through

PR #61 now uses CraftingService.GetCraftStatus as the proof that one BuildableKit was committed before ShelterService consumes it for a placement reservation. ShelterService also consumes RepairTokenItemId under its own stable repair transaction; it does not make the CraftingService refund or reverse an already committed kit/craft. All buildable recipes and token quantities remain gated by the owner-approved catalog.

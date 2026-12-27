# 56 - AFTERLIFE ObjectiveService Source Alignment Trusted Interaction Adapter and Candidate Map Graphs

**Date:** 2026-12-26  
**Mode:** Static source and contract review, map design, official Roblox security research.  
**Execution boundary:** No Lua implementation, tests, Studio/runtime execution, publishing, deployment or human playtesting.

## 1. Work advanced

This continuation advances the next gameplay design dependency after persistence and inventory transactions:
- map manifest and objective graph specificity;
- ObjectiveService source/API alignment;
- trusted world interaction authorization;
- candidate graph definitions for both maps.

Vault documents updated:
- `Architecture/Map Manifest and Objective Graph Design.md`
- `API Contracts/ObjectiveService - API Contract..md`

No source Lua files were changed. Map graphs remain candidate content, not approved final objectives or authored map assets.

## 2. Static ObjectiveService findings

Inspected `src/server/Services/ObjectiveService.lua`.

### 2.1 API mismatch

The source currently exposes:
`UpdateProgress(player, objectiveId, amount, interactionId, matchId)`.

The vault API contract describes `InteractWithObjective` as a public method that validates interaction context. The current source method does not provide that interaction API. The contract now explicitly assigns world interaction authorization to a missing trusted server adapter.

### 2.2 Server authorization boundary

UpdateProgress validates:
- live Player instance and Players parent;
- match roster admission;
- objective existence and Available/InProgress state;
- survivor/threat role eligibility;
- positive finite progress amount;
- duplicate interaction ID;
- fixed interaction-ledger capacity.

It does not validate:
- current MatchService phase;
- player alive/downed/stunned/action state;
- world marker identity or server-owned instance binding;
- distance or line of sight;
- ProximityPrompt/ClickDetector provenance;
- interaction-specific cooldown or server rate limit;
- required item consumption;
- MapVersion or ObjectiveGraphVersion.

This is acceptable only if the module remains inaccessible to clients and a trusted server adapter performs those checks before calling UpdateProgress. A ProximityPrompt is not itself a trusted authorization boundary.

### 2.3 Fixed interaction-ledger ceilings

Current source constants:
- `MAX_INTERACTIONS_PER_PLAYER = 256`
- `MAX_INTERACTIONS_PER_OBJECTIVE = 1024`

Each accepted interaction ID is retained for the match objective. Once a cap is reached, further legitimate progress calls are rejected with InteractionLedgerFull. The current objective definitions do not enforce a corresponding maximum RequiredProgress, and the limits are not map-configurable.

This is a potential liveness/design defect if content requires more accepted progress events than the cap. It is not evidence that an existing shipped map is blocked, because no authored map templates were found in the source baseline.

Design alternatives:
1. Explicit per-objective interaction budget in the manifest, with validation that the objective can complete within that budget and a clear player-facing failure state.
2. Bounded idempotency window using server-issued operation sequence/generation and an approved maximum replay horizon.
3. Aggregate repeatable actions into coarser server-validated operations so one objective does not require an unbounded number of unique IDs.

Do not simply delete duplicate protection or evict IDs without a replay policy.

### 2.4 Duplicate outcome semantics

A duplicate interaction currently returns a failure-style DuplicateInteraction reason, even though the earlier interaction may have successfully committed. The adapter/UI should map a duplicate request to AlreadyApplied/original snapshot semantics rather than encouraging a retry under a new ID.

### 2.5 Manifest version pinning

The current objective state stores MatchId and MapId but no MapVersion or ObjectiveGraphVersion. The match preparation record also does not currently pin a versioned map manifest in the inspected source. A future match context must bind to immutable MapId + MapVersion + ObjectiveGraphVersion so map updates cannot change the meaning of an in-progress match.

## 3. Trusted server interaction adapter contract

The missing adapter should be the only caller that converts world/client intent into ObjectiveService progress.

### Request surface

Client may submit only:
- stable objective/marker identifier from the currently replicated manifest;
- bounded action identifier;
- opaque client nonce for request correlation.

Client must not submit:
- progress amount;
- completion state;
- role or permission;
- inventory truth;
- target winner or survivor escape status;
- arbitrary Instance references as authoritative targets;
- arbitrary resource/item/reward definitions.

### Validation sequence

1. Validate current Player instance and exact MatchId membership.
2. Validate alive/admitted state and action-state eligibility.
3. Validate current MatchService phase against manifest AllowedPhases.
4. Resolve ObjectiveId and marker ID from server-owned map context and pinned map/graph version.
5. Validate server-side position, distance, line of sight and obstruction.
6. Validate action-specific cooldown, token-bucket rate limit and minimum interaction duration.
7. Validate role and map-specific interaction permission.
8. Validate required item/resource state; consume through InventoryService atomic transaction if the action requires a cost.
9. Derive progress amount and a server-namespaced InteractionId.
10. Call ObjectiveService.UpdateProgress.
11. Return the committed safe snapshot/status and emit notifications only after commit.

For critical interactions, anchored server-owned markers or explicit network ownership/position checks are required. Do not trust ProximityPrompt.Enabled, MaxActivationDistance or client-side HoldDuration.

### Final escape is a distinct action

A generic progress call must never be sufficient to award an escape. A dedicated EscapeCoordinator/adapter verifies:
- the final objective graph is complete;
- the extraction system is active and not failed;
- the player is an eligible survivor in the authoritative roster;
- the player is physically at the correct server-owned extraction region;
- the player's current state permits escape;
- the same EscapeOperationId has not already been committed.

ObjectiveService records the individual escape state; MatchService evaluates the terminal winner under an approved survivor-count/partial-escape policy.

## 4. Candidate map graphs

The vault map design now records stable candidate IDs and dependency edges.

### Forgotten Valley

- `FV_RESTORE_POWER` — required root.
- `FV_RESTORE_COMMS` — depends on power.
- `FV_CLEAR_EVAC_ROUTE` — required root parallel to power.
- `FV_STAGE_EVACUATION` — depends on communications and route.
- `FV_FINAL_EVAC` — final escape; depends on staging.
- `FV_RESCUE_SURVIVORS` — optional branch.
- `FV_RESTORE_BEACONS` — optional branch after power.

This creates two concurrent required work streams that converge before final evacuation. Blackout must have an alternate recovery path.

### Hollow Forest

- `HF_DISCOVER_ACCESS` — required root.
- `HF_RESTORE_FACILITY` — depends on access.
- `HF_PREPARE_EXTRACTION` — depends on facility systems.
- `HF_ACTIVATE_EXTRACTION` — depends on preparation.
- `HF_FINAL_ESCAPE` — final escape.
- `HF_RECOVER_RESEARCH` — optional branch.
- `HF_ESTABLISH_SAFE_ROUTE` — optional branch after access.

The actual extraction mechanism remains intentionally abstract. No vehicle, gate, lift, signal or prop is assumed.

### Runtime compatibility

Current ObjectiveService reads Folder/Configuration attributes ObjectiveId, Name, Description, ObjectiveType, RequiredProgress, RequiredPlayers, Dependencies and IsFinalEscape. Current accepted ObjectiveType values are Primary, Secondary, Preparation, FinalEscape and Threat. MapLoader requires the ObjectiveDefinitions folder alongside SurvivorSpawns, ThreatSpawn, ResourceSpawns and ShelterZones.

Candidate RequiredProgress quantities remain TBD positive integers. No final balance, map coordinates, asset IDs, phase timings or narrative content are approved.

## 5. Official platform security research

Roblox's client-server security guidance says every client-triggered action needs server-side context/permission, type/structure and value validation, and server rate limiting. It specifically warns that ProximityPrompt and ClickDetector events can be triggered at invalid distances or frequencies and that client-visible properties cannot be trusted. Network ownership of unanchored assemblies can also invalidate naive distance assumptions.

Sources:
- https://create.roblox.com/docs/scripting/security/client-server-boundary
- https://create.roblox.com/docs/scripting/security/security-tactics

## 6. Updated continuation queue

P0 remains persistence integrity and match transfer/result/reward lifecycle.

P1 gameplay design order:
1. Finish InventoryService exact tuple alignment with ResourceService/CraftingService/ShelterService.
2. Finalize trusted interaction adapter and objective version pinning.
3. Finalize both map manifests and objective progress budgets.
4. Define ResourceService node lifecycle and respawn identity.
5. Define CraftingService recipe transaction contract and item use handoff.
6. Define ShelterService placement reservation/compensation.
7. Define ThreatService ability catalogs, effect ownership and counterplay.
8. Complete client UI/input/camera/audio/animation/accessibility specifications.

## 7. Later ideas

- Objective board that shows prerequisites, parallel workstreams and optional branches.
- Voice-independent ping wheel tied to server-owned marker IDs.
- Progress contribution recap that reports meaningful actions without revealing hidden threat information.
- Per-objective interaction budget and telemetry visible only to operations/support.
- Objective recovery state for a required system interrupted by Blackout.
- Map-specific interaction verbs and consistent animation/audio feedback.
- Accessibility-equivalent visual/audio telegraphs for all critical interactions.
- Creator authoring manifest with graph, marker, phase, item and service dependency validation metadata.

## 8. Status truth

- Vault map graph design and ObjectiveService API contract updated.
- Source Research/56 records current static source findings and candidate graph design.
- No Lua source implementation changed.
- No tests, Studio/runtime execution, publishing, deployment or human playtesting occurred.
- The source still has no authored map templates or trusted world interaction adapter.
- AFTERLIFE remains incomplete, non-operational and not monetized.

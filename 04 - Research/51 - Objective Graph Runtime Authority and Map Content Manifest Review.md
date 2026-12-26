# Objective Graph Runtime Authority and Map Content Manifest Review

Date: 2026-12-26
Wave: 34
Status: GitHub-only static source/design review
Game repository: `enginejank-arch/Afterlife` — `main`
Vault branch: `research/phase-1-foundation`
Reviewed source:
- ObjectiveService blob `6cf58331294e03e98fd484dea1b0fa542c2a438e`
- MapLoader blob `2fa886737fa2f2d3658de8d5389171ae3b9bcc10`
- MatchService blob `81c9bb8f67cd159eed530d6d357f818d2c0f76f6`
Related: [[Map Content and Trusted Interaction Design]], [[MapLoader - API Contract v1]], [[Shared Gameplay Domain API Contract v1]], [[MatchService Lifecycle, Settlement, and Runtime Ownership Review]]

---

## 1. Executive summary

ObjectiveService and MapLoader are source-authored, but neither has production map content or trusted world interaction adapters to operate against. ObjectiveService supplies an in-memory graph and progress ledger; MapLoader clones map models and returns server-only definition/spawn references. The current code does not yet enforce the full content-manifest, phase-authority, terminal-outcome, or resource lifecycle contract required by the V1 maps.

Wave 34 refines earlier OBJ/MAP/INTERACTION findings rather than duplicating them. New focus:
- OBJ-006: objective completion/failure APIs have no explicit caller capability or phase authority contract.
- OBJ-007: failed prerequisite propagation is not resolved by the runtime graph.
- OBJ-008: objective graph content is not tied to a validated immutable map manifest/version.
- MAP-004: map clone cleanup removes the ownership mapping before destruction is confirmed.
- MAP-005: spawn/content structure validation is shallow and does not produce a complete asset manifest.
- MAP-006: map load/teardown has no match-generation fencing or structured cleanup report.
- CONTENT-002: the source contract requires map folders but no production map templates/definitions are tracked in the current source tree.

Existing OBJ-002/003/004/005, MAP-002/003, and INTERACTION-001 remain parent findings where applicable.

## 2. Current ObjectiveService behavior

- Supports Primary, Secondary, Preparation, FinalEscape, and Threat objective types.
- Parses comma-separated dependency IDs from definition attributes.
- Validates objective IDs, names, descriptions, types, positive RequiredProgress, positive integer RequiredPlayers, unique IDs, dependency references, and dependency cycles.
- Creates objectives with Available or Locked state.
- Maintains per-match objective state, roster membership, contributors, progress, and interaction-idempotency maps.
- Accepts progress only from roster players with the role expected by the objective type.
- Caps interaction IDs at 256 per player/objective and 1,024 per objective.
- Marks objective complete when both progress and contributor-count requirements are met.
- Unlocks dependents whose dependencies are all Completed.
- Exposes snapshots and a limited outcome snapshot containing SurvivorEscapeComplete.

This is source behavior, not an assertion that adapters or maps are authored or operational.

## 3. Current MapLoader behavior

- Supports ForgottenValley and HollowForest.
- Requires ServerStorage.AfterlifeMaps templates.
- Requires SurvivorSpawns, ThreatSpawn, ObjectiveDefinitions, ResourceSpawns, and ShelterZones.
- Counts only direct BasePart children in SurvivorSpawns and requires at least one.
- Clones the template into Workspace under a match-specific name.
- Removes server-only definition/spawn folders from the public clone.
- Retains references to the original server-only template folders in the returned MapData.
- Tracks loaded map clones by MatchId.
- DestroyMap removes the local map entry before calling Instance:Destroy.

No map model, objective definitions, resource spawn set, shelter zones, or trusted world adapters are present as production-authored content in the current source tree inventory.

## 4. Findings

### OBJ-006 — Objective terminal mutation lacks explicit authority capability

**Evidence:** CompleteObjective and FailObjective accept MatchId/ObjectiveId and state requirements but no actor, owner capability, expected revision, or phase-authority context. They are server-side module methods, not client remotes, but any server consumer with the service reference can invoke them. UpdateProgress similarly has no match phase parameter.

**Impact:** The module API does not express which server subsystem is authorized to complete/fail a given objective or when the operation is legal. This is an architectural trust-boundary gap, especially as threat abilities, resource systems, environmental hazards, and objective adapters are added.

**Design:** Define a server-only ObjectiveCommand envelope with MatchId, ObjectiveId, CommandId, ExpectedObjectiveRevision, CommandKind, AuthorityId, and phase policy context. Only registered server adapters/controllers receive the capability for their objective class. MatchService remains authoritative for phase legality. No client-provided outcome, role, amount, or completion reason is trusted.

### OBJ-007 — Failed prerequisites leave dependent objectives permanently Locked

**Evidence:** _unlockDependents only changes Locked to Available when every dependency is Completed. FailObjective marks the selected objective Failed but does not propagate failure, select an alternate branch, unlock a fallback, or mark dependents impossible.

**Impact:** A graph containing a failed required dependency can leave downstream objectives locked indefinitely. The match can then reach FinalObjective with no legal path to escape, unless an external timeout policy resolves it.

**Design:** Every map graph must declare one explicit dependency failure policy per objective/edge: CascadeFail, AlternateBranch, OptionalDependency, or RecoveryObjective. Runtime transitions should compute the affected dependent closure deterministically and publish a versioned graph snapshot. A map manifest must prove at least one valid path to the final escape objective under each supported failure policy.

### OBJ-008 — Objective graph is not bound to an immutable content manifest

**Evidence:** InitializeObjectives reads Folder attributes directly from the template and validates a graph at load time, but no manifest revision, content hash, approved schema version, authoring revision, or graph fingerprint is captured in the match state.

**Impact:** Two servers can load different content revisions for the same MapId without the match record or diagnostics identifying which objective graph was used. Outcome/reward audit trails cannot reproduce the exact map graph that governed a match.

**Design:** Each map release has an immutable manifest with MapId, ContentVersion, ManifestSchemaVersion, objective graph fingerprint, spawn manifest fingerprint, resource/shelter manifest fingerprints, and approved compatibility revision. Match initialization captures the manifest identity in the immutable match snapshot. Never hot-edit a live match's definitions.

### MAP-004 — Map ownership is cleared before clone destruction is confirmed

**Evidence:** DestroyMap removes _loaded[matchId] before calling map:Destroy. If destruction errors, the service has lost its reference and cannot retry or report the orphan. Destroy loops through all maps and returns true without per-map outcomes.

**Impact:** A failed cleanup can leave an orphaned Workspace model while the service reports successful destruction. This compounds MATCH-011 cleanup false-completion.

**Design:** Track map lifecycle as Loaded, DestroyPending, Destroyed, or CleanupFailed. Keep the reference until Destroy is confirmed or ownership is handed to a recovery/diagnostic registry. Destroy returns a structured per-MatchId result. Repeated cleanup is idempotent.

### MAP-005 — Template validation is structural but not a complete manifest validation

**Evidence:** MapLoader checks required folders and one direct BasePart in SurvivorSpawns. It does not validate a versioned spawn manifest, unique spawn IDs, spawn capacity for the configured maximum survivor roster, threat spawn metadata, objective-definition counts/budgets, resource node identifiers, shelter identifiers, or references among content components.

**Impact:** A structurally present map can still be unusable: insufficient survivor spawn capacity, duplicate IDs, missing objective references, invalid resource/shelter bindings, or unsupported content versions are not rejected as one coherent content package.

**Design:** Add a pure manifest validator before cloning. Validate exact IDs, types, counts, uniqueness, cross-references, content schema, maximum roster capacity, objective graph reachability, final-escape cardinality, resource/shelter declarations, and explicit budgets. Produce a canonical manifest fingerprint and a sanitized validation report. A map cannot enter a release package unless all required sections pass static content validation.

### MAP-006 — Map load and teardown lack lifecycle generation and structured ownership outcomes

**Evidence:** LoadMap checks _destroyed at entry, clones/parents the model, and then writes _loaded[matchId]. There is no operation generation or post-yield fence if future asset retrieval/validation becomes yielding. GetLoadedMap does not check _destroyed. DestroyMap and Destroy do not return per-resource cleanup statuses.

**Impact:** Current Clone/Parent operations are synchronous, but future streaming/content fetch/validation changes could introduce stale publication after teardown. The existing API has no result contract for partial cleanup and is not aligned with the shared bootstrap shutdown report.

**Design:** Give each map load a MatchId + service generation + operation token. Publish ownership only after all required validation and clone acquisition succeed. Teardown invalidates generation first, tracks each owned instance until confirmed destroyed, and reports unresolved resources.

### CONTENT-002 — Production map templates and content manifests are absent

**Evidence:** MapLoader requires AfterlifeMaps/ForgottenValley and AfterlifeMaps/HollowForest models with five required child sections. The current source tree inventory contains service modules and research documents, but no production map model templates or complete authored content manifests.

**Impact:** MapLoader source existence is not evidence that a match can load a map. MatchService initialization remains blocked by missing content.

**Design:** Treat map content as versioned source-controlled release assets. Each map package includes model, server-only definitions, spawn manifest, objective graph, resource/shelter declarations, trusted interaction adapter bindings, thumbnail/preview references, and a manifest fingerprint. Content review and asset approval are separate from service source review.

## 5. Proposed map package manifest

```lua
MapManifest = {
  SchemaVersion = number,
  MapId = string,
  ContentVersion = string,
  CompatibilityRevision = number,
  MaxPlayers = number,
  SpawnManifest = {
    SurvivorSpawns = {},
    ThreatSpawn = {},
  },
  ObjectiveManifest = {
    Objectives = {},
    DependencyFailurePolicies = {},
    FinalEscapeObjectiveId = string,
    GraphFingerprint = string,
  },
  ResourceManifest = {},
  ShelterManifest = {},
  InteractionManifest = {},
  AssetFingerprint = string,
}
```

The exact fields are design proposals. No map IDs, balance values, or asset content is approved by this document.

## 6. Objective command lifecycle proposal

States:
- Locked
- Available
- InProgress
- Completed
- Failed
- Superseded (only for explicit alternate-branch policy)

Every command:
1. Validates the match identity and current objective revision.
2. Validates registered server authority for the command type.
3. Validates MatchService phase/action policy.
4. Validates roster/role/contributor eligibility.
5. Validates stable CommandId and immutable payload fingerprint.
6. Applies one deterministic state transition.
7. Increments ObjectiveRevision.
8. Emits one sanitized change event after commit.
9. Updates dependent graph nodes under an explicit failure policy.

## 7. Map-specific content expectations

### The Forgotten Valley — environmental disaster experience
- One authoritative Disaster Controller objective graph.
- Shelter and evacuation dependencies must be represented explicitly.
- Resource nodes and crafting recipes must reference stable content IDs.
- Evacuation/final escape path must remain reachable under approved failure branches.
- Disaster phases/conditions must be phase-gated by MatchService.

### The Hollow Forest — player-controlled monster experience
- One authoritative Warden objective graph and capture/elimination policy.
- Threat actions and survivor tasks must use server-owned interaction adapters.
- Trap, resource, shelter, and escape interactions must reference stable map content IDs.
- Final escape objective must be uniquely declared and linked to the approved outcome rule.

These are architecture requirements, not implemented features.

## 8. Cross-service ownership

- MatchService: match phase, terminal outcome, participant state, and phase policy.
- ObjectiveService: objective graph, progress, contributors, command idempotency, and objective revisions.
- MapLoader: map asset acquisition, validation, clone ownership, and cleanup outcomes.
- Map content package: immutable definitions, IDs, manifests, and fingerprints.
- Trusted map adapters: server-side physical interaction validation.
- Resource/Shelter/Threat controllers: domain mutations through explicit objective commands.
- Bootstrap: composition, lifecycle generation, and aggregate cleanup report.

## 9. Deferred decisions

- Objective graph maximum nodes/edges and per-objective limits.
- Whether failed objectives cascade, branch, or unlock recovery objectives by map.
- Final escape objective cardinality and per-map win condition.
- Exact spawn capacity and content budgets.
- Resource/shelter map-specific schemas.
- Objective command capability registry design.
- Content version compatibility and hotfix policy.
- Map release review and asset ownership.

No numeric budgets or gameplay outcomes are approved here.

## 10. V1 implications

ObjectiveService and MapLoader are source-authored but lack production map content and trusted world interaction adapters. Objective phase gating, participant-state integration, dependency-failure resolution, map manifest validation, and cleanup accounting remain incomplete. MatchPlace runtime composition is still blocked by RewardPolicy, DisconnectPolicy, and map assets.

## 11. Explicit non-actions

No game source changed. No implementation, tests, Studio execution, runtime simulation, publishing, deployment, or playtesting occurred. This is static source review and architecture design only.

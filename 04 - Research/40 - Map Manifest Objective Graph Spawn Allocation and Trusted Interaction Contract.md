# AFTERLIFE — Map Manifest, Objective Graph, Spawn Allocation, and Trusted Interaction Contract v1

Date: 2026-12-26  
Review mode: GitHub-only static source/design review  
Game source: `enginejank-arch/Afterlife`, `main` at `f35faf6f6b5dda50278cda1ff324f2f659c45b1b`  
Reviewed source blobs: MapLoader `2fa886737fa2f2d3658de8d5389171ae3b9bcc10`; ObjectiveService `6cf58331294e03b98fd484dea1b0fa542c2a438e`  
Status: Proposed design contract; not implemented, platform-configured, or runtime-verified.

## 1. Purpose and boundaries

This document turns the existing map-template and objective-engine assumptions into a versioned content contract for Forgotten Valley and Hollow Forest. It covers authored map metadata, spawn capacity, objective graph constraints, resource/shelter content, trusted interaction adapters, and release evidence.

This is design-only. It does not authorize Studio work, test execution, runtime simulation, map construction, code edits, publishing, deployment, telemetry rollout, or playtesting. The current user directive remains no testing and no implementation.

The contract is deliberately split into:
- **Authored content contract:** what a map package must declare.
- **Static/content review contract:** what a future authorized reviewer must inspect before integration.
- **Runtime trust contract:** what server-owned gameplay adapters must guarantee if/when implementation is separately authorized.

No map asset or manifest is claimed to exist. The two map packages remain unverified.

## 2. Source observations

### MAP-002 — current map acceptance is weaker than roster/content requirements

`MapLoader:LoadMap` accepts only the two hard-coded IDs, checks for a Model under ServerStorage/AfterlifeMaps, and requires:
- `SurvivorSpawns` Folder with at least one direct-child BasePart;
- `ThreatSpawn` BasePart;
- `ObjectiveDefinitions`, `ResourceSpawns`, and `ShelterZones` Folders.

The current roster allows up to eleven survivors plus one threat. One survivor marker therefore does not prove capacity. Resource and shelter folders are accepted based on existence/type alone. The spawn counter inspects direct children only; nested markers do not count. The source does not currently prove unique marker identities, non-overlap, map bounds, safe spawn separation, or version compatibility.

The loader clones the map for Workspace, removes the five metadata containers from the clone, and returns references to the original ServerStorage template metadata. This is a deliberate-looking split between runtime presentation and server-only definitions, but it needs to be an explicit contract: gameplay systems must read trusted metadata from the original template reference and world geometry from the active clone, never assume the metadata folders exist in the clone.

### OBJ-005 — objective graph has no explicit capacity or traversal-depth budget

`ObjectiveService:InitializeObjectives` parses every child definition, validates IDs and direct dependencies, and uses recursive depth-first traversal to reject cycles. It does not cap node count, total edges, fan-in, or graph depth. A large or deeply nested authored graph can create excessive initialization/traversal work. No all-node reachability or required-objective path check is present.

### OBJ-002 / OBJ-003 / OBJ-004 — roster, failure, and escape semantics remain open

- `RequiredPlayers` is validated as a positive integer but not compared with the eventual admitted roster in `SetRoster`.
- A failed prerequisite is not completed, so dependents remain Locked; `FailObjective` does not propagate failure or select an alternate/recovery branch.
- The service permits zero or multiple final-escape objectives. The outcome flag becomes true when any objective marked final escape completes; this is not an explicit per-map cardinality contract.
- `CompleteObjective` is an internal server API; its authorization boundary must remain trusted-server-only and must not be exposed as a client remote.

### Trusted interaction boundary

The ObjectiveService header explicitly assigns world validation to trusted map/gameplay adapters. `UpdateProgress` validates Player instance membership, roster membership, role, active objective state, positive finite amount, and bounded per-player/per-objective interaction IDs. It does not itself validate proximity, line of sight, tool ownership, phase, resource availability, or whether an interaction is physically/semantically valid. Those are adapter responsibilities and must not be delegated to client claims.

## 3. Versioned map package manifest

Each map package should have one immutable manifest with these logical fields. The concrete Roblox representation (ModuleScript, attributes, or another server-owned format) is a later implementation decision.

| Field | Requirement |
|---|---|
| SchemaVersion | Required integer; incompatible major versions fail closed. |
| MapId | Exactly `ForgottenValley` or `HollowForest`; must match the selected map and template name. |
| ContentVersion | Monotonic authored version, separate from schema version. |
| ContentFingerprint | Canonical digest over manifest plus referenced objective/resource/shelter definitions; generated by an authorized content pipeline, not trusted from clients. |
| DisplayName / Theme | Presentation metadata only; never authority. |
| SupportedRoster | Min/max total players and survivor capacity; must agree with approved MultiplayerConfig. |
| SpawnManifest | Named survivor and threat spawn marker IDs, required classes, capacity, and allocation policy. |
| ObjectiveManifest | Definition IDs, type cardinalities, graph budgets, required/optional classification, and failure policy. |
| ResourceManifest | Resource type IDs, marker IDs, capacities, respawn/consumption policy, and required/optional flags. |
| ShelterManifest | Zone IDs, bounds/volume references, construction capabilities, integrity model reference, and required/optional flags. |
| InteractionManifest | Server adapter IDs, target IDs, permitted roles, required tools/items, phase gates, and validation profile. |
| WorldBounds | Authored playable bounds and out-of-bounds policy. |
| Dependencies | Explicit shared system and map-specific ability dependencies. |
| Readiness | Authored status and static-review evidence references; never a self-asserted runtime-ready boolean. |

Manifest rules:
1. Unknown required fields, duplicate IDs, unsupported schema versions, missing referenced definitions, or fingerprint mismatch reject the entire map package before match state is published.
2. Optional content must be explicitly marked optional; missing required content must not silently degrade into a partially playable map.
3. Every referenced ID is stable within a ContentVersion. Renames are versioned migrations, not silent substitutions.
4. ServerStorage remains the trusted source. Workspace clones are presentation/runtime geometry, not authoritative configuration.
5. No client-supplied MapId, ContentVersion, marker ID, capacity, objective definition, or fingerprint can override the server-selected package.

## 4. Spawn allocation and roster capacity

### Capacity invariant

Approved baseline roster is 8–12 total players, with one threat and 7–11 survivors. The map contract must declare capacity against the actual configured maximum, not a historical default.

For each map:
- Threat spawn cardinality must equal one unless a future approved mode explicitly changes threat count.
- Survivor spawn allocation must support eleven admitted survivors.
- Preferred policy: at least eleven distinct, valid survivor spawn markers.
- Alternative policy requires explicit design approval and a deterministic allocation algorithm with collision/separation guarantees; “reuse any marker” is not acceptable.
- Every marker has a stable unique ID, expected BasePart class, transform, team/role eligibility, and enabled state.
- No marker may be both a survivor and threat spawn unless an explicit authored policy allows it (default: reject).
- Markers must be inside playable bounds, above valid ground, outside forbidden volumes, and separated from other spawn positions by an authored minimum distance. Exact distances are map-specific authored values, not invented here.
- Spawn selection must be deterministic from the server's match seed and roster ordering, with a documented fallback if a marker becomes unavailable.
- Allocation is all-or-nothing: if the complete admitted roster cannot be assigned safely, initialization fails before players are moved.

### Static allocation review record

A future design/content review should record MapId, ContentVersion, configured max survivors, marker IDs/count, threat marker ID, marker class, world-bound inclusion, separation review, duplicate/overlap disposition, allocation policy, and reviewer disposition. This is a documentation requirement only; no validator is to be created or run now.

## 5. Objective graph contract

### Definition schema

Each objective definition must include:
- stable ObjectiveId;
- Name and player-facing Description;
- ObjectiveType from the current supported set;
- positive finite RequiredProgress;
- RequiredPlayers (default 1) and an explicit quorum policy;
- dependency IDs;
- Required/Optional classification;
- explicit failure policy;
- phase availability;
- role eligibility;
- interaction adapter ID(s);
- completion effect and terminal/outcome contribution;
- optionality and fallback branch metadata.

### Graph constraints

Proposed initial authoring ceilings (design proposal, not approved tuning values):
- Maximum nodes per map: 64.
- Maximum dependency edges per map: 128.
- Maximum direct dependencies per node: 8.
- Maximum dependency depth: 16.

The limits are conservative content-complexity guardrails, not measured performance limits. They must be reviewed against the intended match design before approval. If a map needs more, the owner must approve a documented exception rather than silently increasing limits.

Validation requirements:
1. Every dependency exists, is unique, and is not self-referential.
2. The graph is acyclic and within node/edge/fan-in/depth budgets.
3. Every required objective is reachable from at least one initially Available objective.
4. No required objective is permanently unreachable under any declared failure branch.
5. RequiredPlayers is feasible for the minimum admitted survivor roster and the objective's eligible role set. If the intended quorum depends on dynamic roster size, the quorum rule must be explicit and bounded.
6. Objective types have map-level cardinality rules. Recommended default: exactly one FinalEscape per map; no map may declare zero or multiple final escapes unless an approved mode-specific outcome contract supersedes it.
7. A FinalEscape objective must be downstream of the required preparation/objective chain and must not become Available before its prerequisites.
8. Required and optional branches must be distinguishable. Optional branch failure cannot deadlock required progression.
9. Duplicate objective IDs, unknown type values, malformed dependency strings, non-finite progress, or unresolved adapter references reject the whole package.

### Failure propagation policy

Every node must declare one of:
- **CascadeFail:** dependent required nodes become Failed with DependencyFailed; cascade proceeds in deterministic topological order.
- **AlternateBranch:** the graph declares an explicit alternate prerequisite set; the alternate must be reachable and satisfy the same outcome intent.
- **Recoverable:** the node enters a named recoverable state/phase with a defined server-owned recovery action and terminal deadline.
- **OptionalSkip:** only permitted for optional nodes; dependents must explicitly allow skip semantics.

A failed prerequisite must never leave a required downstream objective indefinitely Locked. Failure transitions must be monotonic and idempotent. Repeated failure or completion callbacks cannot reopen a terminal objective. The map-level policy must define whether a failed required objective causes match failure, alternate route, or recovery phase.

### Roster binding and quorum

Initialization may parse definitions before roster admission, but no objective state becomes active until the admitted roster is bound. At roster binding:
- reject duplicate/invalid UserIds;
- verify all RequiredPlayers values against the eligible roster count;
- freeze the roster generation used by the match;
- define whether disconnect/rejoin grace preserves contribution identity;
- do not reduce quorum silently when players disconnect;
- any approved dynamic quorum adjustment must be explicit, deterministic, and recorded as a match policy revision.

Contributor count is not a substitute for eligibility: only distinct eligible roster members in the required role can satisfy quorum. A player who changes role or is removed from the roster must not retain eligibility unless policy explicitly says so.

## 6. Resource and shelter manifest requirements

Folder presence alone is not content readiness.

### Resources

Each resource marker must declare stable ResourceNodeId, ResourceTypeId, capacity, interaction adapter, eligible roles, phase gate, respawn/refresh rule, and whether it is required for a critical objective. Resource types must map to a versioned server-owned item/economy schema. Resource quantity is never accepted from a client.

Resource interaction contract:
- server validates current character and marker identity;
- server derives distance from server-observed character root and trusted marker position;
- server validates role, phase, tool/item prerequisites, node availability, capacity, and cooldown;
- server reserves/consumes the node and applies inventory change atomically or through an idempotent transaction;
- retry identity is server-scoped and bound to player, match, node, action, and content version;
- duplicate or stale actions return the prior disposition without granting twice.

### Shelters

Each shelter zone must declare stable ShelterZoneId, geometry/bounds reference, allowed construction classes, initial integrity/state, build limits, repair/decay rules, and protected objective/escape links. A shelter zone must not imply that construction, integrity, repair, or protection systems already exist.

The shelter manifest must define:
- how safe-zone membership is determined server-side;
- whether shelter protection is continuous or sampled and how edge cases are resolved;
- damage source eligibility and damage ordering;
- maximum structures/parts and per-player contribution limits;
- destruction/repair state transitions;
- what happens if a required objective or escape marker is inside a destroyed/blocked shelter.

Exact resource rates, shelter health, costs, and build caps remain balance decisions and are not invented by this contract.

## 7. Trusted interaction adapter contract

A map interaction adapter is a server-owned boundary between a world object and ObjectiveService. It is not a RemoteEvent endpoint that trusts a client-supplied progress amount.

Before calling `ObjectiveService:UpdateProgress`, the adapter must establish:
1. The Player instance is the current admitted instance for the match and roster generation.
2. The character and required root part are current, alive/eligible, and server-observed.
3. The target instance is registered in the active map package and matches the expected stable target ID.
4. The objective is active, role-eligible, and phase-eligible.
5. Distance and any line-of-sight rule are calculated by the server from current world state.
6. Tool ownership, item quantity, cooldown, interaction duration, and prerequisite state are verified from server-owned state.
7. The action's resource reservation and objective progress cannot be double-applied across retries.
8. Progress amount is derived from server policy, never copied from a client argument.
9. The interaction idempotency identity is scoped to match, user, target, action, and content version; the adapter rejects stale generation tokens.
10. All rejection paths are side-effect-free, except for explicitly bounded abuse/rate-limit accounting.

Client messages may express intent (for example, “interact with target X”). They may not assert success, distance, role, amount, resource balance, tool ownership, objective state, shelter safety, or completion. The server returns a minimal disposition; it does not expose private roster/session/anti-abuse metadata.

Server authority does not mean trusting every server script equally: only registered adapters with narrow capabilities should call progress/complete/fail methods. Remote handlers must not call ObjectiveService directly.

## 8. Map-specific content design checklist

### Forgotten Valley — Disaster Controller
- Versioned manifest and unique marker registry.
- Eleven-survivor allocation plus one threat spawn.
- Disaster Controller role kit and server-authoritative hazard sources.
- Objective graph tied to evacuation/preparation and one terminal escape path.
- Resource nodes and shelter zones with explicit hazard exposure semantics.
- Trusted interaction adapters for repair, supply, shelter, and escape interactions.
- Disaster/hazard phases and failure/recovery semantics.
- No unapproved damage, weather, or hazard tuning values.

### Hollow Forest — Warden
- Versioned manifest and unique marker registry.
- Eleven-survivor allocation plus one threat spawn.
- Warden role kit and server-authoritative movement/ability hit validation.
- Objective graph tied to exploration/preparation and one terminal escape path.
- Resource nodes and shelter zones with explicit threat-access and protection semantics.
- Trusted interaction adapters for objective, resource, and escape interactions.
- Warden/survivor phase and disconnect semantics.
- No unapproved ability, damage, or movement tuning values.

The two maps may share schemas and interaction primitives, but must not be forced into identical objective graphs or hazard/monster rules.

## 9. Readiness and acceptance evidence

A map package can be labeled **Designed** only when its manifest and graph contract are authored. It becomes **Source-authored** only when the corresponding code/content exists in the repository or platform project. It becomes **Static-reviewed** only when the exact source/content revision is inspected. None of these labels implies platform integration or operational readiness.

Before any future V1 integration decision, the evidence record must include:
- MapId, SchemaVersion, ContentVersion, ContentFingerprint;
- source revision and authored-content revision;
- spawn capacity and allocation policy;
- objective node/edge/depth counts and reachability disposition;
- final-escape cardinality and dependency path;
- failure propagation policy;
- resource/shelter schema coverage;
- trusted adapter inventory and authority owner;
- unresolved dependencies, exceptions, and owner approvals;
- explicit status for Designed, Source-authored, Static-reviewed, Integrated, Platform-configured, Operationally observed, and Unverified.

This is a future evidence contract, not an instruction to execute tests or run a validator.

## 10. New and refined findings

- **MAP-003 (new):** map templates have no versioned manifest/fingerprint or explicit schema compatibility boundary. Required content is inferred from folder names, so content revisions cannot be tied to a match's immutable ruleset.
- **MAP-002 (refined):** minimum one-spawn acceptance does not satisfy the 7–11 survivor roster; resource/shelter folder existence does not prove usable content; direct-child-only counting must match authoring rules.
- **OBJ-005 (refined):** no node/edge/fan-in/depth limits or all-required-node reachability contract; recursive graph traversal is unbounded by authored content limits.
- **OBJ-002 (refined):** RequiredPlayers is not checked against admitted eligible roster at roster binding.
- **OBJ-003 (refined):** failed prerequisites leave dependent nodes Locked; failure propagation/alternate/recovery must be authored.
- **OBJ-004 (refined):** final escape cardinality and exact outcome semantics must be map-level explicit.
- **INTERACTION-001 (new design finding):** ObjectiveService is not a world interaction security boundary; no trusted adapters are present in the tracked game source tree. Direct caller trust, proximity, line of sight, tool/resource ownership, cooldown, and phase validation remain an integration requirement.

## 11. Deferred future ideas

These ideas are recorded, not approved or implemented:
- Content manifest generator and immutable fingerprinting pipeline.
- Static map package review report with spawn, graph, resource, and shelter coverage.
- Map-specific objective graph editor/authoring conventions.
- Server-owned interaction adapter registry with narrow capabilities.
- Spawn allocation policy with deterministic seeded assignment and documented fallback.
- Resource reservation ledger bound to match/content generation.
- Shelter integrity/construction model with bounded part budgets.
- Objective recovery branch templates and explicit dependency failure visual language.
- Map content migration/compatibility policy and rollback-safe version pinning.
- Per-map design sheets connecting threat kit, survivor loop, objectives, resources, shelter, and escape.

## 12. Status

No game source was edited. No map assets were created. No code was implemented. No tests, Studio sessions, runtime simulations, telemetry rollout, human playtesting, publishing, or deployment occurred.

V1 remains incomplete, not integrated as a full gameplay runtime, operationally unverified, and not monetized. Human playtesting remains closed until the user's full functional, operational, monetized V1 condition is met and explicit authorization is given.

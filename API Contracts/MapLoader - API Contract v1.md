# AFTERLIFE — MapLoader API Contract v1

Status: Source-authored MapLoader exists; this is a proposed design extension. No implementation or platform content is included.

## Ownership
MapLoader selects and loads server-owned map packages from ServerStorage. The selected package consists of:
- immutable server-authored manifest and definitions;
- server-only marker/definition folders;
- an active cloned world model in Workspace.

The active clone is presentation/runtime geometry. Server-only metadata must remain sourced from the original trusted template, not be assumed to exist in the clone.

## Current operations
- `LoadMap(mapId, matchId)`
- `GetTemplate(mapId)`
- `GetLoadedMap(matchId)`
- `DestroyMap(matchId)`
- `Destroy()`

Current IDs: `ForgottenValley`, `HollowForest`.

## Proposed manifest contract
Required logical fields:
- SchemaVersion, MapId, ContentVersion, ContentFingerprint;
- SupportedRoster and survivor/threat capacity;
- SpawnManifest with unique stable marker IDs and allocation policy;
- ObjectiveManifest with graph budgets, required/optional nodes, failure policy, and final-escape cardinality;
- ResourceManifest and ShelterManifest with explicit schemas and cardinalities;
- InteractionManifest with trusted server adapter IDs;
- WorldBounds, dependencies, and readiness evidence.

Unknown schema, incompatible version, duplicate IDs, missing required content, or fingerprint mismatch must fail closed before publishing match state.

## Spawn requirements
- Current roster baseline: 8–12 total, one threat, 7–11 survivors.
- Prefer eleven distinct survivor spawn markers and exactly one threat marker.
- Any marker reuse policy requires explicit approval and a deterministic non-overlap allocation guarantee.
- Marker identity, class, bounds inclusion, separation, role eligibility, and enabled state are part of the manifest.
- Allocation is all-or-nothing; insufficient safe capacity rejects initialization.

## Content requirements
Folder existence alone does not establish readiness. Objective, resource, shelter, and interaction definitions must be schema-validated as one package. Objective graph node/edge/fan-in/depth budgets and reachability are defined in Research/40. Proposed ceilings are not approved tuning or measured performance limits.

## Error semantics
Map package failures are fail-closed and distinguish at least:
- invalid/unsupported map identity;
- missing template or manifest;
- schema/content version mismatch;
- fingerprint mismatch;
- invalid spawn capacity/allocation;
- invalid objective graph/cardinality/reachability;
- missing required resource/shelter/adapter definition;
- active map already loaded;
- service unavailable.

No partially accepted map should be returned on a package validation failure.

## Evidence and status
A manifest can be Designed without being Source-authored, Integrated, Platform-configured, Operationally observed, or Verified. Record exact content version/fingerprint and review evidence. No validator, Studio session, test, or runtime operation is authorized by this contract.

See `04 - Research/40 - Map Manifest Objective Graph Spawn Allocation and Trusted Interaction Contract.md`.

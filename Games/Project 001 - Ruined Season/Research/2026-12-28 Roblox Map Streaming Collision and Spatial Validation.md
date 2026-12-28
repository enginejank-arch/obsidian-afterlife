# Roblox Map Streaming, Collision, Spatial Validation and Server-Authoritative World State

**Research date:** 2026-12-28  
**Scope:** Ruined Season V1 five-map implementation  
**Evidence class:** Official Roblox Creator Hub documentation, cross-referenced against current Afterlife source.  
**Approval boundary:** Engineering guidance only. This research does not approve map geometry, gameplay tuning, asset imports, Workspace settings or production readiness.

## Findings applied to Afterlife

### 1. Instance streaming and map ownership

Roblox instance streaming dynamically loads and unloads Workspace descendants. The official documentation identifies join-time, memory and performance benefits, but warns that client scripts cannot assume Workspace instances are present at all times. Workspace.StreamingEnabled is a Studio property and cannot be set from an ordinary Script.

Afterlife's current ownership split is compatible with this model:
- Immutable map templates and private definitions remain in ServerStorage.
- MapLoader clones the selected map into Workspace for the active match.
- Server-only folders (SurvivorSpawns, ThreatSpawn/ControllerAnchor, ObjectiveDefinitions, ThreatAbilityDefinitions, ResourceSpawns, ShelterZones and ProtectedVolumes) remain referenced by server context and are removed from the active clone where appropriate.
- Clients send stable intent identifiers; the server resolves the world target and owns the state transition.

**Implementation consequence:** enable and verify streaming in the actual place through Studio. Do not make client gameplay correctness depend on a world marker remaining streamed. Client UI should tolerate missing streamed descendants and request state through server-owned snapshots/remotes.

Sources:
- https://create.roblox.com/docs/workspace/streaming
- https://create.roblox.com/docs/workspace/streaming/techniques
- https://create.roblox.com/docs/reference/engine/classes/Workspace

### 2. Model organization and streaming modes

Roblox distinguishes Default/Nonatomic, Atomic, Persistent and PersistentPerPlayer model streaming. Atomic models stream as a complete unit when spatially eligible; Persistent models remain present and are intended for rare always-present content. The streaming techniques guide recommends spatially and logically related model groups, smaller spatial extents, and decomposition of large container models. Persistent models should be minimized.

**Implementation consequence for the five maps:**
- Keep the overall map root and large static environment content streamable; do not mark an entire map Persistent.
- Group close, logically coupled mechanisms or authored props into small models. Consider Atomic only where a client feature genuinely requires the complete model as one unit.
- Keep server-authoritative marker registries and server-only folders independent of client streaming.
- Avoid one monolithic persistent container for a complete environment.
- Profile the actual maps on low-memory/mobile devices before selecting model-level streaming settings.

Sources:
- https://create.roblox.com/docs/reference/engine/enums/ModelStreamingMode
- https://create.roblox.com/docs/reference/engine/enums/ModelStreamingBehavior
- https://create.roblox.com/docs/parts/models

### 3. Collision and query semantics

CanCollide controls physical collision; CanTouch controls touch events; CanQuery controls participation in spatial queries. Roblox notes that CanQuery=false takes effect for non-collidable parts. Collision groups are configured through Workspace/Studio and can make otherwise collidable parts non-colliding for selected groups.

**Cross-reference:** the current Agent 3 prototype ProtectedVolumes use CanCollide=false, CanTouch=false, and CanQuery=false. Agent 2's ThreatMovementService does not depend on a spatial query for these volumes: it transforms candidate positions into each volume's object space and performs point/segment-versus-oriented-box checks using CFrame and Size. Therefore CanQuery=false does not disable this server-side protection test. It does mean those parts will not be returned by ordinary raycast/overlap queries.

**Implementation consequence:** retain explicit collision-group and CanQuery audits for all world categories. Do not assume a transparent marker is harmless: queryability, touch behavior, physical collision, and server-side eligibility are separate contracts. Use collision groups for Survivor/Threat/world interaction only after Studio verification.

Sources:
- https://create.roblox.com/docs/workspace/collisions
- https://create.roblox.com/docs/reference/engine/classes/BasePart
- https://create.roblox.com/docs/reference/engine/datatypes/RaycastParams

### 4. Spatial validation

Roblox documents GetPartBoundsInBox() as an efficient bounding-box overlap query, but it tests part bounding boxes rather than exact occupied geometry. For higher precision, the documentation recommends GetPartsInPart() or additional filtering.

**Implementation consequence:** marker spacing and region-bound checks are useful static preflight checks, not proof of collision clearance or traversability. The current greybox generator's bounds-checked marker allocator must remain classified as prototype authoring. Physical clearance, door widths, jump/step access, occlusion, LOS, nav paths, and route continuity require actual geometry inspection and playtesting.

Source:
- https://create.roblox.com/docs/reference/engine/classes/WorldRoot

### 5. Replication and authoritative environmental state

Roblox's client-server documentation describes the server as the ultimate authority for shared experience state. With streaming enabled, clients initially receive only nearby Workspace content.

**Implementation consequence:** environmental state transitions (flood, wildfire, smoke, power, destructible routes, Threat effects, objective state and extraction) must be committed on the server. Clients receive replicated presentation/state and may submit intent, but must not determine effect eligibility, map identity, target geometry, or world restoration. Reversible world modifications must record their owning match/map version and restore or destroy state during match cleanup.

Source:
- https://create.roblox.com/docs/projects/client-server

## Source reconciliation

Current Afterlife source evidence:
- MapLoader clones the selected ServerStorage template into Workspace and retains selected server-only references in mapData.
- ThreatMovementService checks ProtectedVolumes using server-side oriented-box point and segment intersection; no client query result is trusted.
- TrustedInteractionAdapter resolves stable target identity on the server and checks that the target remains under the active map clone.
- Agent 3's MapInteractionManifestResolver uses authored MarkerId attributes rather than instance-name fallback and fences MapId/MapVersion.
- The prototype generator's ProtectedVolumes are explicitly tagged PrototypeOnly=true and GameplayProtectionImplemented=false; they are not live safe zones.

## Open verification work

- [ ] Inspect Workspace.StreamingEnabled and ModelStreamingBehavior in the actual MatchPlace Studio place.
- [ ] Profile all five maps under target mobile/low-memory device budgets.
- [ ] Review model decomposition, LOD and streaming boundaries for each production asset pack.
- [ ] Verify collision groups and CanCollide/CanTouch/CanQuery on floors, walls, props, triggers, hazards, markers and protection volumes.
- [ ] Execute server-side spatial tests for rotated ProtectedVolumes, boundary crossing, false positives and false negatives.
- [ ] Verify streamed-out client presentation does not break interaction UI or match snapshots.
- [ ] Verify server environmental modifications restore correctly on pause, abort, match completion and cleanup.

No Studio inspection, Luau execution, device profiling, publish or deployment is claimed by this research update.


### 6. Network ownership and server-side interaction validation

Roblox automatically assigns network ownership of unanchored assemblies to nearby clients in common cases. A client that owns a part can influence its physics simulation and may manipulate Touched behavior. Roblox security guidance also warns that clients can invoke RemoteEvents/RemoteFunctions with arbitrary arguments and trigger prompts/events at arbitrary ranges or frequencies.

**Implementation consequence for Ruined Season:**
- Keep gameplay-critical world state server-owned. Anchor static map geometry, resource identity markers, objective markers, extraction anchors, hazard region volumes and ProtectedVolumes.
- For any intentionally movable gameplay structure, explicitly decide its network-ownership policy; do not leave it to proximity defaults without threat analysis.
- Treat ProximityPrompt, Touched, client-supplied Instance references, position claims and effect requests as untrusted signals.
- Resolve stable IDs on the server, verify active MapId/MapVersion, role, phase, distance, target ancestry, cooldown, eligibility and current authoritative state before mutation.
- Use server-side overlap/raycast queries with explicit filters. Bound query result sizes with OverlapParams.MaxParts and select CollisionGroup/IncludeInstances/ExcludeInstances intentionally.
- Do not use OverlapParams.BruteForceAllSlow in live map loops; Roblox documents that it checks every part and negatively affects performance.
- Set CanTouch=false on static map objects that do not require touch events; retain CanQuery only where spatial queries need those parts. Collision, touch and query eligibility must be reviewed independently.

Sources:
- https://create.roblox.com/docs/scripting/security/network-ownership
- https://create.roblox.com/docs/scripting/security/security-tactics
- https://create.roblox.com/docs/scripting/security/access-control
- https://create.roblox.com/docs/reference/engine/datatypes/OverlapParams
- https://create.roblox.com/docs/workspace/collisions
- https://create.roblox.com/docs/projects/server-authority


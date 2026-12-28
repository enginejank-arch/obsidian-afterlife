# AFTERLIFE Implementation Record — Server-Validated Objective Interaction Adapter

**Date:** 27 December 2026  
**Scope:** First executable gameplay implementation slice in `enginejank-arch/Afterlife`.  
**Status:** Source committed to a feature branch; not integrated into the MatchPlace bootstrap, not Studio-tested, and not production-ready.

## 1. Source change

A new module was added:

- Repository: [enginejank-arch/Afterlife](https://github.com/enginejank-arch/Afterlife)
- Branch: `codex/implementation-objective-interaction-adapter`
- File: `src/server/Services/ObjectiveInteractionAdapter.lua`
- Initial implementation commit: `a83b73a46d0fcb97395c7931345a1ff7dc83ed4a`
- README integration-status commit: `dad57f0c4cabf224fc82d1b7426c0797e048f049`

The adapter is deliberately a server-side module. It listens to server-observed `ProximityPrompt.Triggered` events on authored map markers and calls the existing `ObjectiveService:UpdateProgress` only after validating:

1. The exact Player is still in the server's Players service.
2. The marker and prompt are descendants of the active server-loaded map.
3. The current MatchService snapshot belongs to the active MatchId.
4. The current match phase is in the marker's server-authored allowed-phase list.
5. The character has a living Humanoid and HumanoidRootPart.
6. The player is within the marker's server-configured distance.
7. A server raycast has line of sight to the anchored, queryable marker.
8. Per-marker cooldown and per-player token-bucket limits permit the interaction.
9. Progress amount, objective ID, marker ID and action ID are read from server-authored attributes, never from client arguments.

Interaction IDs are generated server-side. The adapter rejects markers that specify a required item because InventoryService now exists as a separate source module but is not yet composed with an approved item catalog or a resource/crafting action flow. A required-item action must not grant progress without consuming its cost.


## 2. Atomic match-local inventory implementation

A second source module has now been added to the same game-source feature branch:

- File: `src/server/Services/InventoryService.lua`
- Initial commit: `d8ae86b567b07814c728c7bd524f51d9b3e78a7b`
- Subsequent correctness hardening: length-prefixed canonical fingerprints, deterministic related-context encoding, transfer status lookup, transfer rejection tombstones, and safe snapshot minimization.

The module implements the Research/69 and Research/89 transaction boundary:

- Match-local inventories keyed by the verified match roster.
- Injected item catalog and capacity/ledger rules; no item weights, stack limits, slot capacities, starting kits or balance values are invented.
- Safe sorted snapshots, item checks and server-only item definition validation.
- Atomic input/output transaction planning followed by a non-yielding commit.
- Expected-revision conflicts, stable OperationId payload fingerprints, idempotent replay and terminal rejection records.
- Atomic two-player transfer: both candidate inventories are validated before either is mutated; both revisions advance together.
- Read-only transaction/transfer status lookup.
- Bounded operation ledgers with no unsafe eviction; when full, new operations fail closed.
- Explicit stop-mutations lifecycle for shutdown coordination.

Persistent currency, XP, profile state and permanent rewards remain owned by PlayerDataService/RewardService. This service is deliberately match-local and does not call DataStoreService.

### Inventory implementation limits

- No canonical ItemCatalog module or approved numeric item definitions currently exists in runtime source.
- InventoryRules must be injected with owner-approved MaxSlots, MaxWeight, MaxOperationsPerPlayer and MaxTransferOperations.
- No starting loadout is authored.
- No ResourceService, CraftingService or ShelterService currently calls the transaction API.
- The MatchPlace bootstrap does not construct InventoryService.
- No Luau typecheck, unit test or Roblox Studio runtime test has been run.

### Platform cross-reference

Roblox recommends server authority for critical gameplay decisions and validates all client inputs. The inventory module follows that model by exposing server-side methods and never accepting client-supplied item definitions or costs. Persistent profile/economy work must additionally follow Roblox's DataStore guidance: use UpdateAsync for multi-server state transitions, keep transformation callbacks non-yielding, process same-key mutations in order, and reconcile unknown write outcomes rather than blindly retrying a different operation.

References:
- [Roblox server authority](https://create.roblox.com/docs/projects/server-authority)
- [Roblox client-server security](https://create.roblox.com/docs/scripting/security/client-server-boundary)
- [Roblox DataStore best practices](https://create.roblox.com/docs/cloud-services/data-stores/best-practices)
- [Roblox player data and purchasing implementation](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing)

## 3. Marker authoring contract

A map's cloned runtime model must contain anchored, queryable BaseParts with a ProximityPrompt descendant and these attributes:

| Attribute | Type | Constraint |
|---|---|---|
| `AfterlifeObjectiveId` | string | 1–64 characters; must exist in ObjectiveService |
| `AfterlifeMarkerId` | string | 1–64 characters; unique within the map |
| `AfterlifeActionId` | string | 1–64 characters; stable semantic action label |
| `AfterlifeProgress` | number | finite, greater than 0, at most 1,000 per activation |
| `AfterlifeAllowedPhases` | string | comma-separated supported phases |
| `AfterlifeInteractionRadius` | number | 1–18 studs |
| `AfterlifeCooldownSeconds` | number | 0.5–30 seconds |

Supported phases: `Preparation`, `Active`, `Escalation`, `FinalObjective`.

These values are implementation guardrails, not approved balance values. The marker's prompt presentation (text, icon, hold duration) is not authorization. Server-side distance, visibility, phase, role and objective checks remain authoritative.

## 4. Research cross-reference

The implementation follows and narrows the existing project contract:

- Research/56 identifies that ObjectiveService accepts progress from an internal caller but does not validate world-instance identity, distance, line of sight, phase, cooldown or prompt provenance. It specifies the trusted adapter as the only bridge from world intent to objective progress.
- Research/89 establishes the transaction envelope and requires required-item actions to use an atomic InventoryService transaction; this implementation therefore fails closed for required-item markers.
- Research/67 requires consumer-before-producer startup and MatchPlace composition ordering. The adapter is designed to start before match gameplay begins and bind when MatchService enters Preparation.
- Research/68 explicitly keeps numeric reward values and reconnect/disconnect grace durations owner-pending. This implementation does not invent those values or policies.
- Research/100 says client audio/UI presentation must consume server-confirmed semantic events and that AudioController remains a vault-only prototype. This adapter does not emit client presentation events or assume audio assets exist.

## 5. Official Roblox platform references

- [Securing the client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary): validate all client-triggered actions on the server; verify context, permissions, values, and instance structure; ProximityPrompt is not a trust boundary.
- [Remote events and callbacks](https://create.roblox.com/docs/scripting/events/remote): RemoteEvents are communication primitives, not authorization; server must remain authoritative.
- [Server authority model](https://create.roblox.com/docs/projects/server-authority): server is the source of truth for gameplay state.
- [Luau documentation](https://create.roblox.com/docs/luau): strict typing and runtime type checks are appropriate for critical boundaries.\n- [Network ownership, movement validation, and physics](https://create.roblox.com/docs/scripting/security/network-ownership): client network ownership can allow a player to manipulate character physics/position; the adapter's position checks must be paired with a movement-integrity policy.

## 6. Integration and verification status

| Gate | Status | Evidence / remaining work |
|---|---|---|
| Objective interaction adapter authored | Complete | Feature-branch file exists |\n| Match-local inventory service authored | Complete | Feature-branch file exists |
| Existing ObjectiveService API matched | Static match | Calls existing `UpdateProgress(player, objectiveId, amount, interactionId, matchId)` |
| MatchService API matched | Static match | Uses `PhaseChanged` and `GetMatchSnapshot()` |
| MapLoader API matched | Static match | Uses `GetLoadedMap(matchId)` |
| MatchPlace bootstrap composition | Not done | Bootstrap still lacks MatchService, ObjectiveService, MapLoader, RoleService, RewardService and policy construction |
| Authored map markers | Missing | No authored runtime map templates/assets are present in the inspected source tree |
| Required-item interactions | Blocked | InventoryService source exists, but approved item catalog, service composition and resource/crafting flows remain incomplete |
| Individual escape | Not implemented | Requires EscapeCoordinator and SurvivorStateService |
| Luau typecheck / runtime tests | Not run | No Roblox Studio MCP session was available in this implementation pass |
| Movement-integrity validation | Missing | Character network ownership means server-observed position is not automatically cheat-proof; define and implement movement validation or approved server authority before release |\n| Studio multiplayer verification | Not run | Requires the connected Roblox Studio workflow and authored map assets |

Do not describe this module as an integrated feature or playable gameplay loop yet. It is the first source implementation slice and a dependency for later map interaction work.

## 7. Next implementation order

1. Reconcile MatchPlace bootstrap with the exact constructors and startup event order.
2. Implement versioned RewardPolicy, DisconnectPolicy and SurvivorVictoryPolicy behind explicit owner-approval gates; do not silently approve provisional values.
3. Add immutable match result and durable reward outbox ownership before profile release.
4. Implement individual survivor state and trusted extraction/escape flow.
5. Integrate and verify the new InventoryService against approved item definitions and capacity rules; then implement ResourceService, CraftingService and ShelterService against Research/89.
6. Add authored map marker sets and versioned objective graph manifests for Forgotten Valley and Hollow Forest.
7. Add client/shared source, remote snapshots and UI/input/accessibility systems from the current vault contracts.
8. Integrate and verify the full graph in Roblox Studio; do not equate GitHub source commits with Studio verification.

## 8. Evidence boundary

This record is an implementation delta, not a claim of completion. The GitHub feature-branch write confirms source synchronization only. It does not prove successful Luau compilation, Roblox runtime behavior, Studio place connectivity, asset availability, or game readiness. Roblox Studio's built-in MCP server runs locally and exposes place inspection, script editing, Luau execution and playtesting; the current ChatGPT Android session does not expose a Roblox Studio connector. Roblox documents quick-connect support for the ChatGPT desktop app and Codex CLI, not the mobile app. See [Roblox Studio MCP setup](https://create.roblox.com/docs/studio/mcp).

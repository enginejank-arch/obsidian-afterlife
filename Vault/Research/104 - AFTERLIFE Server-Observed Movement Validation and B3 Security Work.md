# 104 — AFTERLIFE Server-Observed Movement Validation and B3 Security Work

**Date:** 2026-12-27  
**Status:** First source implementation authored; integration and execution remain blocked.  
**Scope:** Backward security lane B3, prerequisite for trusted gameplay interactions.  
**Code branch:** `codex/afterlife-movement-validator-b3`  
**Draft PR:** [#57](https://github.com/enginejank-arch/Afterlife/pull/57)  
**Upstream:** PR #54 head `19ecc92682764a1573bbdc2dd1c9cfa6f857736d`.

## 1. Research findings cross-referenced with project source

Roblox's current Creator Hub security guidance establishes that character physics may be client-owned. A client with network ownership can manipulate position, velocity, physics and movement; client-side changes to `Humanoid.WalkSpeed` are not a security boundary. The engine also allows client-triggered ProximityPrompt activation at arbitrary range/frequency, so server checks must not trust the character's reported location without a movement-integrity layer.

Roblox does not prescribe one universal movement validator. Its movement-security guidance specifically warns that simple distance/time thresholds can produce false positives in complex movement games, advises accounting for latency, and describes leaky-bucket accumulation as a useful pattern. It recommends considering horizontal-plane projection so legitimate vertical movement is not misclassified. Roblox's server-side detection guidance recommends neutralizing exploit impact (such as server-correcting a speed exploit) before punitive action; this implementation does not kick or ban.

AFTERLIFE already has a partial trusted interaction boundary in PR #54: the ObjectiveInteractionAdapter checks server-observed character-to-marker distance and raycast line of sight, marker anchoring, phase/role, cooldown and rate limits. However, those checks operate on the replicated character root. Until movement integrity is established, an exploiter who manipulates client-owned character physics may still spoof proximity. The adapter is not yet composed by MatchPlaceBootstrap, and no MovementValidator existed in the source tree.

Research/56, /69, /89 and the PR #54 source were cross-checked. Research/57 and /89 require server-derived player/world context before resource collection, crafting, shelter placement and objective interaction. This makes movement trust a shared precondition rather than a local-only anti-cheat feature.

## 2. Source added

`src/server/Services/MovementValidator.lua` provides:

- Server-only construction; `RunService:IsServer()` is required.
- A required server-owned `PolicyProvider(player, character)`; no default WalkSpeed or gameplay tuning is invented.
- A horizontal-plane leaky-bucket evaluator with injected `MaxHorizontalSpeed`, `BurstAllowanceStuds` and `BurstRefillStudsPerSecond`.
- Configured server sampling interval, fail-closed maximum observation gap and maximum exemption duration.
- Finite-number/vector checks; invalid policy or samples fail closed.
- `IsTrusted` and `GetTrustSnapshot` for gameplay authorization.
- `GrantExemption` for explicitly authorized, bounded teleports/movement abilities. It must never be exposed through a client remote.
- ObjectiveInteractionAdapter now requires the validator and gates objective progress on `IsTrusted(player)`; validator errors and unavailable samples reject the interaction.
- `ResetPlayer` for server-owned recovery/respawn/teleport completion only.
- A synchronous `OnViolation` hook. The hook may neutralize movement, but trust remains false until the authorized recovery path explicitly resets the player.
- Cleanup of player state and RunService connections.

The pure `EvaluateSample` function is covered by eight authored deterministic cases in `tests/MovementValidatorTest.server.lua`.

## 3. Explicit limitations and tuning gates

The implementation intentionally does not:

- Read `Humanoid.WalkSpeed` as proof of legitimate speed.
- Validate vertical flight/fall/jump/ladder movement; it records vertical delta for a future movement model but only gates horizontal displacement.
- Assume Roblox server authority is enabled.
- Guess walk/sprint/crouch/slow/injury/knockback values or ping tolerance.
- Teleport, kick or ban automatically.
- Make itself authoritative until constructed and queried by the runtime composition root.

Before production use, the project must author a server-owned policy provider for every movement state (Survivor/Threat, sprint, crouch, downed, carried, slowed, knockback, ability travel, respawn and spectator), define latency/physics tolerances from measured staging data, and decide which movement actions receive explicit exemptions versus server-authoritative displacement. Vertical flight/hover/fall detection requires its own state-aware policy.

The OnViolation handler must be non-yielding and neutralize impact. It must call `ResetPlayer` only after server-side recovery is verified. A gameplay caller must fail closed when `IsTrusted` is false or the sample is unavailable.

## 4. Integration blockers discovered

1. MatchPlaceBootstrap still does not construct the full MatchRuntime/gameplay graph.
2. ObjectiveInteractionAdapter now requires MovementValidator trust, but the runtime composition root does not yet construct/inject either service.
3. ResourceService, CraftingService and ShelterService source modules remain absent.
4. CombatService/ThreatService/SurvivorStateService and the map traversal movement matrix still need movement-state policy coverage.
5. No test-place or test-runner mapping automatically executes the authored movement test source.
6. No Luau analyzer, TestEZ, Roblox Studio, staging multiplayer or live network-ownership test was run here.
7. PR #54 remains open and draft; this work is a child slice based on its exact head SHA and must be reconciled with the wider stacked implementation branch.

## 5. Next workorder after this slice

Re-evaluate the B3/ F3 dependency graph in this order:

1. Add a reviewed server-side movement-policy catalog with no guessed numeric values; source all movement states from approved gameplay mechanics.
2. Carry the same `MovementValidator:IsTrusted` precondition into collection, crafting, placement, combat and escape actions; objective interaction is now gated at source level.
3. Implement ResourceService using the Research/57 and /89 node-claim → stable inventory operation → uncertain-outcome reconciliation flow.
4. Implement CraftingService with preview-only BeginCraft and one atomic InventoryService commit. Defer timed crafting unless reservation/expiry/recovery is specified.
5. Continue B0 backward acceptance: individual escape and terminal result/reward/return invariants.
6. Continue B1 map traversal acceptance; no map may be marked RuntimeReady from a manifest or generated greybox alone.

## 6. Roblox official references

- Network ownership, movement validation and physics: https://create.roblox.com/docs/scripting/security/network-ownership
- Client-server boundary and prompt validation: https://create.roblox.com/docs/scripting/security/client-server-boundary
- Security and cheat mitigation tactics: https://create.roblox.com/docs/scripting/security/security-tactics
- Server-side detection and consequencing: https://create.roblox.com/docs/scripting/security/server-side-detection
- Humanoid WalkSpeed caveat: https://create.roblox.com/docs/reference/engine/classes/Humanoid
- RunService heartbeat/runtime context: https://create.roblox.com/docs/reference/engine/classes/RunService
- Server authority model: https://create.roblox.com/docs/projects/server-authority


## 7. Follow-on implementation status — 2026-12-27

Draft PR [#58](https://github.com/enginejank-arch/Afterlife/pull/58) now consumes `MovementValidator:IsTrusted(player)` before resource collection. It also validates server-derived match/map context, health, anchored live map marker identity/generation, range, line of sight, role/tool policy and injected rate limiting. This is a source-level trust propagation slice only; the services are not yet constructed by MatchPlaceBootstrap, and no approved movement policy is injected.

PR #58 is a child of PR #57, which is a child of PR #54. Neither child is merged. The ResourceService requires a normalized approved production resource manifest, live node model resolver, item catalog, inventory rules and idempotent event consumer. The existing five-map YAML/compiler/greybox artifacts do not yet supply those runtime values; yields, respawn and node tuning remain TBD. See Research/105.

# Ruined Season — Gameplay Transactions Foundation

**Status:** Initial runtime implementation on a review branch; not production-ready.  
**Source authority:** Canonical Obsidian vault root.  
**Scope:** Match-local inventory, resource collection, crafting, shelter state and trusted interaction boundary.  
**Owner decisions:** OD-028, OD-032–OD-038 and current multiplayer/lifecycle decisions remain controlling.  
**Execution note:** No owner balance values, item catalog, recipe catalog, map manifests, place assets or live runtime assumptions are fabricated here.

## Implemented source modules

- `InventoryService.lua`: match-scoped authoritative inventory, server-owned item definitions, stack/weight validation, revisioned all-or-nothing transaction candidate, namespaced operation ledger, payload-mismatch conflict detection, replay result retrieval and safe snapshots.
- `ResourceService.lua`: map-version-scoped resource node state, generation-bound collection operation identity, node claim before inventory grant, exactly-once depletion after confirmed grant, and retained claim for uncertain outcomes.
- `CraftingService.lua`: versioned server recipe catalog, phase/player/station validation hooks, a non-consuming `BeginCraft` Ready preview followed by one atomic `CommitCraft` transaction, request replay protection and status reconciliation.
- `ShelterService.lua`: server-owned placement reservations and structure state, injected geometry/spawn adapters, crafting-token handoff, registered damage-source boundary, repair recipe handoff and match-scoped cleanup.
- `TrustedInteractionAdapter.lua`: client request-envelope validation, server registry resolution, player admission/phase/role/range/LOS/cooldown checks, server-generated operation IDs and domain routing. Clients do not supply authoritative Instances, progress, quantities, roles, costs or outcomes.

## Ownership and transaction invariants

1. InventoryService is the only owner of match-local item quantities and inventory revisions.
2. ResourceService is the only owner of node availability, collection claims, generations and depletion.
3. CraftingService is the only owner of recipe eligibility and craft request outcomes.
4. ShelterService is the only owner of structure/reservation/health state.
5. TrustedInteractionAdapter owns request validation and dispatch only; it never mutates domain state.
6. Match-local inventory is not PlayerDataService profile state and is discarded with the match.
7. Multi-item crafts use one InventoryService transaction. No sequential RemoveItem/AddItem approximation is allowed.
8. A same-key/same-payload retry returns the recorded result. A same-key/different-payload request conflicts.
9. Pending/Unavailable outcomes are not treated as definitive failure. A resource node remains claimed until the inventory result is known.
10. No numeric gameplay balance is invented. Max weight, stack limits, item weights, recipe costs, resource quantities, shelter health, protection, cooldowns, ranges and respawn values are injected from approved server-owned config/manifests.

## Explicit integration requirements

The current MatchPlace composition work is tracked separately. Before these modules can be operational:
- MatchPlaceBootstrap must construct and initialize the services after verified arrival and map load, and destroy them in reverse dependency order.
- Item definitions, inventory capacity, recipe catalog, resource-node registry, shelter buildable catalog, interaction registry and damage-source allowlist must be authored and version-pinned.
- The map manifest compiler must bind stable interaction/resource/shelter IDs to server-owned Instances and MapVersion.
- ObjectiveService currently exposes UpdateProgress, not the proposed ApplyTrustedProgress/IngestDomainEvent APIs. The adapter uses only UpdateProgress with server-derived values; a future objective API migration must be coordinated, not duplicated.
- Shelter geometry and structure creation are injected callbacks. No generic fallback geometry or unsafe client CFrame is accepted.
- Player profile persistence is intentionally untouched; match inventory and structures are transient.

## Known limitations and next tranche

- InventoryService has no approved persistent transfer feature. Two-player item transfer remains disabled under OD-028.
- Generic item effects are not implemented; UseItem fails closed until an effect owner is injected.
- Resource node spawn/respawn scheduling is not synthesized; definitions must supply nodes and any approved respawn policy. Uncertain collection claims do not expire automatically.
- Crafting is synchronous and atomic. Timed crafting, cancellation after reservation and asynchronous station capacity need an approved reservation protocol.
- Shelter placement requires a server geometry validator, structure spawner and map ShelterZones. Placement requests and commits are fenced against concurrent duplicate calls. An uncertain spawn remains CompensationRequired/Pending; a server-side structure lookup/compensation reconciler is still required.
- Repair uses a versioned recipe that grants one repair token, consumes that token atomically, and applies the configured `RepairAmount`; no default repair amount is invented. A pending repair is fenced against duplicate health application.
- The trusted adapter's interaction registry must be created by trusted server manifest code after ResourceService has cloned resource nodes into the active map. It requires injected match-context and rate-policy callbacks. The current source does not create remotes or a client UI.
- No production Item/Recipe/Buildable/Resource/Interaction catalogs are included. Numeric balance remains TBD under owner decisions. Resource node definitions are cloned from MapLoader's server-only ResourceSpawns folder into the active map; the trusted interaction registry must resolve those active clones.
- No automated tests, Luau parser/type checker, Roblox Studio run, live multi-server test or playtest has been executed in this tranche.

## Verification checklist

- [ ] Luau parse/type check.
- [ ] Inventory candidate atomicity, stack/weight bounds, idempotency and ledger saturation.
- [ ] Concurrent/duplicate resource collection and uncertain inventory grant.
- [ ] Recipe replay, stale revision and station/phase/role rejection.
- [ ] Placement overlap/reservation races, spawn uncertainty, compensation and repair replay.
- [ ] Forged target IDs, stale map instance, range/LOS, role/phase and request replay.
- [ ] MatchPlace constructor order, readiness barrier and reverse cleanup.
- [ ] Roblox Studio integration and multiplayer server verification.

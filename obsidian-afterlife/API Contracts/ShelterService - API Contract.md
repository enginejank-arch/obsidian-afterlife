# AFTERLIFE — ShelterService API Contract

**Module:** ShelterService.lua  
**System:** Survivor Gameplay / Match Gameplay  
**Version:** 1.0  
**Status:** Proposed design contract — implementation pending  
**Owner:** ShelterService owns match-local shelter placement, structure state, damage, repair and protection evaluation.  
**Dependencies:** Immutable MatchContext, map manifest, InventoryService, server-owned clock; optional ObjectiveService event adapter.

---

## 1. Purpose

ShelterService defines the authoritative construction and protection layer shared by The Forgotten Valley and The Hollow Forest. It turns map-specific shelter regions and build definitions into a consistent match-local system.

Shelter is a strategic survival choice, not a guaranteed safe zone. It must create trade-offs between protection, resource cost, location, visibility, capacity, repair effort and threat counterplay.

ShelterService does not own player inventory, crafting recipes, threat abilities, objective completion, match phases, permanent progression or final match results.

## 2. Ownership boundaries

- MatchService owns match phase and terminal outcome.
- MapLoader owns map instances and the versioned map context.
- ShelterService owns structure instances created for the current MatchId, their health/state, placement reservations, repair state and protection snapshots.
- InventoryService owns item quantities and item consumption.
- CraftingService owns recipe validation and crafting transactions; it does not place shelters.
- Threat/effect services own the effects that damage or alter a shelter, using ShelterService's public API.
- ObjectiveService owns objective state and consumes shelter events through a public adapter.
- PlayerDataService owns permanent player profile data; match shelter state is never written into a permanent profile.

No service may mutate ShelterService's private state or another service's internal tables.

## 3. Immutable match and map context

Initialize only after MatchPlaceBootstrap has validated the admitted roster and MapLoader has supplied a validated map context.

Required context:
- MatchId, MapId, MapVersion.
- ConfigVersion and RosterRevision.
- Match phase/revision provider.
- Server-owned shelter-region definitions.
- Server-owned buildable definitions and schema versions.
- InventoryService public API.
- Server clock and structured logger.

A context mismatch, unsupported map version, missing required region or duplicate initialization must fail closed. Every structure is scoped to one MatchId and removed during that match's cleanup.

## 4. Definitions

Each buildable definition is server-authored and versioned:
- BuildableId and DefinitionVersion.
- DisplayName and category.
- Required recipe key (CraftingService owns recipe contents).
- Footprint/placement bounds and allowed orientation rules.
- Maximum health and material profile.
- Repair recipe key and repair policy.
- Protection tags and environmental resistance profile.
- Placement restrictions and allowed shelter-region tags.
- Maximum count per match, region and player, where configured.
- Threat interaction tags and destruction policy.
- Client presentation asset key; never a client-supplied asset or cost.

Numeric costs, health, durability, structure limits and protection coefficients are balance data and remain unapproved until authored in a versioned map/config manifest.

## 5. Structure state model

Proposed states:
- Reserved — placement location is temporarily claimed while a transaction is resolved.
- Constructing — placement has committed but construction completion is pending.
- Active — structure is usable.
- Damaged — structure remains usable but has reduced integrity.
- Disabled — no protection is provided until repaired or restored.
- Destroyed — terminal for this structure instance.
- Removing — cleanup is in progress.

Allowed transitions must be explicit and revisioned. Destroyed structures cannot return to Active. A new structure requires a new StructureId.

Each structure snapshot includes MatchId, StructureId, BuildableId, DefinitionVersion, owner UserId, region ID, transform, health, state, revision, creation time and approved protection summary. Do not expose internal reservations or server-only threat calculations to clients.

## 6. Placement transaction

Proposed API:
- CanPlace(player, buildableId, placementRequest) -> result.
- ReservePlacement(player, buildableId, placementRequest, requestId) -> status, reservation.
- CommitPlacement(player, reservationId, craftOperationId) -> status, structureSnapshot.
- CancelPlacement(player, reservationId, reason) -> status.
- GetPlacementStatus(matchId, requestId) -> status, result.

Server validation must include:
- Player is an admitted survivor and eligible in the current phase.
- Buildable definition exists and is allowed by the current map manifest.
- Transform values are finite, bounded and normalized.
- Player position, distance, line of sight and placement surface are independently validated server-side.
- Footprint does not overlap blocked geometry, objective volumes, spawn/escape routes or another reserved/active structure beyond approved adjacency rules.
- Region, slope, vertical bounds, count limits and threat-state restrictions are satisfied.
- The request is rate-limited and idempotent.

The client submits intent only. It never supplies authoritative cost, health, ownership, collision result or final transform.

Placement must not consume ingredients before a valid location is reserved. The reservation must have a bounded lifecycle, but its timeout is a design/config value not approved here. An uncertain inventory/crafting commit must reconcile by request ID before a second charge or placement is attempted.

## 7. Damage, repair and protection

Proposed API:
- ApplyDamage(structureId, effectId, amount, damageType, context) -> status, snapshot.
- RepairStructure(player, structureId, requestId) -> status, snapshot.
- GetStructureSnapshot(structureId).
- GetStructuresInRegion(regionId).
- GetProtectionSnapshot(playerOrRegionContext).
- GetReadiness(matchId).
- DestroyMatch(matchId, reason).
- Destroy().

Damage requirements:
- Only registered server-owned effect services may apply gameplay damage.
- Validate MatchId, source/effect identity, finite bounded amount, damage type and current structure revision.
- Duplicate effect IDs return the prior outcome.
- Apply resistance and vulnerability only from server-owned definitions.
- Record state/revision changes once.
- Destruction is idempotent and emits one terminal event.

Repair requirements:
- Player is eligible and within valid interaction range.
- Structure is repairable and not terminal.
- Repair recipe/cost is resolved through CraftingService/InventoryService; ShelterService never edits inventory tables.
- A failed or uncertain ingredient transaction must not produce free repairs or duplicate consumption.
- Repair cannot exceed the approved health cap.

Protection is a query, not a permanent player buff. It must be derived from active structures, their current state, approved coverage geometry, relevant damage/environment tags and match phase. No structure may grant invulnerability or silently override a map hazard. Multiple structures must have a deterministic stacking/priority policy in the manifest.

## 8. Events and integration

Immutable events may include:
- PlacementReserved, PlacementCommitted, PlacementRejected.
- StructureDamaged, StructureDisabled, StructureDestroyed, StructureRepaired.
- ProtectionChanged, RegionCapacityChanged.

Events include MatchId, MapId, StructureId, BuildableId, actor/source UserId where appropriate, operation/effect ID, structure revision, config version and server timestamp.

ObjectiveService may consume validated structure events. Threat/effect services may request damage only through the public API. MatchService consumes readiness and terminal summaries, not internal structure tables.

## 9. Failure, recovery and cleanup

- A duplicate request returns its original outcome.
- Stale structure revisions are rejected or reconciled; they never overwrite newer state.
- If placement commit is uncertain, query the same request ID before retrying.
- If inventory consumption succeeded but the world placement could not be finalized, use a documented compensating transaction through the inventory/crafting owner.
- Player departure does not automatically destroy an owned structure unless a map policy explicitly says so.
- Match abort/end cancels reservations, stops repair work, removes only instances owned by this MatchId and releases subscriptions.
- Cleanup is idempotent and does not destroy authored map geometry.

## 10. Performance, accessibility and security

- Bound structure counts and active damage/repair operations by manifest configuration.
- Use spatial region queries and compact snapshots; do not broadcast full structure state on every frame.
- Keep server authority over collision, placement, health, protection and damage.
- Client visuals may predict placement previews but must reconcile to the server result.
- Provide readable damaged/disabled states without relying on color alone.
- Threat telegraphs and environmental audio must remain legible around shelters.
- Mobile placement uses simplified orientation controls and forgiving but explicit placement feedback.
- Do not allow shelter placement to permanently block objectives, exits or required player navigation.

## 11. Future verification requirements — not authorized now

When separately authorized: overlapping placement requests, duplicate request IDs, stale reservations, inventory timeout after reservation, repair races, duplicate effect IDs, structure destruction during repair, match cleanup with pending reservations, mobile placement readability, streaming behavior and protection stacking edge cases.

No tests or Studio execution are authorized or performed under the current design-only directive.

## 12. Future ideas register

- Modular shelter kits with cosmetic variants that preserve identical protection values.
- Region-level shelter identity and player/team attribution.
- Environmental wear states with clear audio/visual language.
- Shared shelter upgrades requiring team contribution rather than a single owner.
- Map-specific shelter traits: flood barriers/evacuation cover in Forgotten Valley; noise/light discipline and concealment trade-offs in Hollow Forest.
- Shelter history in a match incident timeline for post-match explanation.
- Accessibility options for structure damage cues, high-contrast outlines and reduced camera shake.
- A map-authoring preview specification for validating buildable footprints and protected objective corridors.

## 13. Status

- [x] Ownership boundary proposed.
- [x] Structure state model proposed.
- [x] Placement, damage, repair and protection APIs proposed.
- [x] Inventory/Crafting integration boundaries documented.
- [x] Security, performance and cleanup requirements documented.
- [ ] Buildable catalog and map shelter regions authored.
- [ ] Recipe and inventory transaction tuples reconciled.
- [ ] Numeric balance approved.
- [ ] Implementation and verification authorized.
- [ ] Production approval.

AFTERLIFE — Shelter buys time, not certainty.

 
---

## InventoryService/CraftingService transaction handoff — proposed revision 1.1

### Canonical buildable flow

1. CraftingService atomically converts recipe ingredients into one or more server-defined BuildableKit inventory items.
2. ShelterService validates placement geometry, region, map version, structure limits and protected objective/spawn/escape corridors.
3. ShelterService reserves the placement request and transform under a stable PlacementRequestId.
4. ShelterService consumes exactly one matching BuildableKit through InventoryService atomic transaction; it must not charge the original recipe ingredients again.
5. ShelterService creates the server-owned structure and commits PlacementRequestId → StructureId.
6. Duplicate requests return the same StructureId and never consume another kit.

### Compensation

If the kit consumption is definitively committed but structure creation definitively fails, ShelterService records a compensation obligation and requests a linked InventoryService transaction that returns one matching kit. The compensation OperationId is new and references the original placement and consume operation. Never compensate while the original consumption or placement outcome remains Pending/Unavailable.

If structure creation succeeded but the response was lost, GetPlacementStatus returns the original StructureId and no compensation is issued.

### Repair

Repair cost is one atomic InventoryService transaction. ShelterService applies the health/revision mutation once under RepairOperationId. If item consumption commits but the health mutation is definitively rejected, use a linked compensation obligation; if the health mutation outcome is uncertain, reconcile the same RepairOperationId before refunding or retrying.

### V1 scope recommendation

Keep placement and repair operations bounded and synchronous at the service boundary. Client-side previews/animations may be asynchronous, but authoritative commit must have a stable request ID, explicit Pending state and bounded reservation lifecycle. Numeric reservation TTL, buildable catalog and protection values remain unapproved.


---

## Exact placement and repair tuple reconciliation — proposed revision 1.2

- CanPlace(player, buildableId, placementIntent) -> Allowed/Rejected, normalizedPlacementPreviewOrNil, reason.
- ReservePlacement(player, buildableId, placementIntent, clientRequestId) -> status, reservationSnapshotOrNil, reason. Status: Reserved, AlreadyReserved, Rejected, Conflict, Pending or Unavailable.
- CommitPlacement(player, reservationId, buildableKitOperationId) -> status, structureSnapshotOrNil, reason. Status: Committed, AlreadyApplied, Rejected, Conflict, Pending or Unavailable.
- CancelPlacement(player, reservationId, reason) -> status, reservationSnapshotOrNil, reason.
- GetPlacementStatus(matchId, userId, placementRequestId) -> status, reservationOrStructureSnapshotOrNil, reason.
- RepairStructure(player, structureId, requestId) -> status, structureSnapshotOrNil, reason.
- ApplyDamage(structureId, effectId, amount, damageType, context) -> status, structureSnapshotOrNil, reason.

All mutation IDs are stable and payload-fingerprinted. A placement consumes one BuildableKit, never the raw ingredients already consumed by CraftingService. Compensation is issued only after the original consumption is definitively committed and structure creation definitively failed; uncertain outcomes are reconciled, never refunded speculatively.


---

## Placement/repair and trusted structure-effect boundary — proposed revision 1.3 — 2026-12-26

Research/89 clarifies that ShelterService owns structure health/protection and CombatService owns character health/damage. ThreatService requests structure effects through server-owned ShelterService.ApplyStructureDamage; client damage amounts are never trusted. Placement consumes exactly one BuildableKit; uncertain placement is reconciled before compensation. Repair cost is atomic and structure revision commits once. ObjectiveService receives only committed ShelterPlaced/ShelterRepaired events.


---

## Canonical placement/repair tuple and kit identity correction — proposed revision 1.4

**Status:** Proposed; owner approval pending.

- CanPlace(player, buildableId, placementIntent) -> Allowed/Rejected, normalizedPlacementPreviewOrNil, reason (read-only).
- ReservePlacement(player, buildableId, placementIntent, clientRequestId) -> status, reservationSnapshotOrNil, reason. Succeeded/AlreadyApplied snapshots carry ReservationId and PlacementRequestId.
- CommitPlacement(player, reservationId) -> status, structureSnapshotOrNil, reason. This replaces earlier sketches that passed craftOperationId/buildableKitOperationId.
- ShelterService resolves BuildableDefinition.KitItemId and generates a separate stable KitConsumeOperationId derived from PlacementRequestId. It consumes exactly one existing BuildableKit item through InventoryService, then creates the world structure.
- CraftOperationId belongs to the earlier recipe transaction and is not reused as the placement/kit-consumption operation identity.
- RepairStructure(player, structureId, clientRequestId) -> status, structureSnapshotOrNil, reason. Server generates RepairOperationId and linked inventory transaction identity.
- ApplyStructureDamage(structureId, effectId, damageDescriptor, sourceContext) -> status, structureSnapshotOrNil, reason.
- All mutations use Succeeded, AlreadyApplied, Rejected, Conflict, Pending and Unavailable; domain state is in the returned snapshot.

Compensation is a linked new operation only after original kit consumption is definitively committed and structure creation definitively failed. Pending/Unavailable is reconciled before any compensation.

See [[../Architecture/2026-12-26 P0-C Exact Gameplay Transaction Tuples and Cross-Domain Saga Reconciliation]].


## Exact BuildableKit inventory transaction handoff — proposed revision 1.5

During CommitPlacement, ShelterService resolves the approved BuildableDefinition.KitItemId and uses the stable server-generated KitConsumeOperationId derived from PlacementRequestId. After reading the safe inventory snapshot for ExpectedRevision, it submits exactly one kit input through the canonical seven-argument InventoryService API:

`ApplyInventoryTransaction(player, kitConsumeOperationId, expectedRevision, kitConsumeInputs, {}, "ShelterService", {PlacementRequestId, ReservationId, BuildableId, KitItemId})`

`kitConsumeInputs` contains exactly one unit of the resolved KitItemId. The same KitConsumeOperationId and semantic payload are reused for every retry. A definitive revision Conflict refreshes ExpectedRevision without changing the operation identity or payload. Pending/Unavailable is reconciled with GetTransactionStatus before any structure creation or compensation. Only Succeeded/AlreadyApplied permits the idempotent PlacementRequestId → StructureId commit. No second kit may be consumed for a duplicate placement. Compensation is permitted only after the kit commit is confirmed and structure creation is definitively failed; uncertain outcomes are never refunded speculatively.

This makes the ShelterService consumer tuple explicit against InventoryService revision 1.4; it does not claim source implementation or owner approval.

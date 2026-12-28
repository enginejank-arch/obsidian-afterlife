# Ruined Season — P1 Map, Threat, Combat, Survivor and Escape Design Reconciliation

**Date:** 26 December 2026  
**Status:** Cross-repository content/runtime design synthesis; proposed, owner approval pending  
**Execution boundary:** Vault design/documentation only. No source implementation, map assets, tests, Studio/runtime execution or playtesting.

## 1. Source truth and design gap

The current source contains MapLoader and ObjectiveService, but the source audits record no authored map templates/assets, no versioned manifest loader/pinning, and no complete ThreatService, CombatService, SurvivorStateService or EscapeCoordinator. The current ObjectiveService stores a team-level final escape completion boolean and does not record individual escaped UserIds or EscapeOperationIds. MatchService's current active/disconnected survivor tracking is not yet a canonical participant state model.

The Vault already contains:
- Map Manifest and Objective Graph Design;
- Research/91 versioned map manifest drafts;
- Research/98 encounter beat sheets and threat counterplay;
- Research/70 combat, individual escape, threat-effect and runtime contract reconciliation;
- exact Inventory/Resource/Crafting/Shelter/TrustedInteraction contracts.

This note reconciles those artifacts into one ordered content/runtime design boundary. It does not create a competing map schema or duplicate idea catalog.

## 2. Canonical domain ownership

| Domain | Owner | Responsibility |
|---|---|---|
| Match phase and terminal winner | MatchService | Sole state-machine and team-outcome authority |
| Objective graph/progress | ObjectiveService | Prerequisites, progress, dependency failure and extraction readiness |
| World interaction trust | TrustedObjectiveInteractionAdapter | Server validates real mapped interactions and derives progress |
| Character health/damage/effects | CombatService (missing) | Health, damage, status effects, down/revive and effect idempotency |
| Per-player participation | SurvivorStateService (missing) | Active, downed, escaped, eliminated, disconnected/rejoin and canonical counts |
| Individual extraction | EscapeCoordinator (missing) | Validates each player's escape and commits one individual transition |
| Threat ability lifecycle | ThreatService (missing) | Catalog, role/phase checks, resources, cooldown, telegraph and activation |
| Environmental effects | MapHazardService (missing) | Routes disaster effects through domain owners |
| Warden effects | WardenEffectAdapter (missing) | Routes creature effects through CombatService and trusted movement/character systems |
| Structure health/protection | ShelterService (missing) | Structure damage, repair, protection and destruction |

ThreatService orchestrates; it does not directly mutate player health, shelter internals or objective progress. MatchService consumes one canonical SurvivorStateService snapshot and does not maintain competing active/escaped counters.

## 3. Individual escape is not objective completion

The map's final objective means extraction readiness only. It must never be interpreted as proof that any particular survivor escaped.

Required sequence:
1. ObjectiveService completes the final system-readiness node through a dedicated trusted extraction activation path.
2. EscapeCoordinator validates an individual survivor's exact extraction action, marker, map version, role, participant state, prerequisites, range/LOS and active phase.
3. EscapeCoordinator creates a server-generated EscapeOperationId.
4. SurvivorStateService commits that participant to Escaped exactly once.
5. Duplicate requests return the original outcome; a changed payload under the same operation ID conflicts.
6. MatchService evaluates the team result from the canonical participant snapshot and approved SurvivorVictoryPolicy.

Terminal participant states Escaped and Eliminated cannot return to Active. Disconnected remains pending until an approved reconnect/disconnect policy resolves it. Rejoin must preserve MatchId/TransferId and participant revision; it cannot reset health, cooldowns, inventory, escape or elimination.

Team victory and individual outcome are separate facts. A team win does not imply all survivors escaped.

## 4. Current ObjectiveService contract reconciliation

The current source accepts progress amount and interaction ID from its caller but does not itself prove the world interaction occurred. The trusted adapter must validate:
- exact connected/admitted Player instance and roster/role;
- MatchId, MapId and MapVersion;
- exact server-authored map descendant and InteractionId/Generation;
- server-derived range and line-of-sight/occlusion;
- current phase, objective prerequisites, cooldown and rate limit;
- required tool/item/structure through the owning domain service.

Only then may it call ObjectiveService with a server-derived action envelope. Clients cannot provide authoritative UserId, progress amount, distance, final position, objective completion or escape success.

Final-escape objectives must reject generic UpdateProgress/CompleteObjective with a dedicated-path reason. ObjectiveService records ExtractionReady; SurvivorStateService records individual Escaped state.

Required objective dependency failure must propagate to dependent required nodes as DependencyFailed; optional objective failure remains isolated and cannot gate extraction. A required objective must not remain Locked forever behind a failed prerequisite.

The current fixed 256-per-player/per-objective and 1,024-per-objective interaction ceilings are not approved content budgets. Reconcile them with meaningful discrete interactions, bounded idempotency and replay retention; never silently block legitimate progress after a hard cap.

## 5. Map manifest and runtime projection

Use the existing Research/91 YAML drafts and Map Manifest and Objective Graph Design. Every manifest pins:
- SchemaVersion, MapId, MapVersion and ContentRevision;
- ObjectiveGraphVersion, ResourceNodeSetVersion, ShelterRegionSetVersion;
- RecipeCatalogVersion and ThreatAbilityCatalogVersion;
- required service IDs, asset/model/marker IDs and server-only interaction definitions;
- objective nodes/edges and failure policy;
- resource nodes, item outputs and respawn profiles;
- shelter zones/buildable tags and blocked corridors;
- extraction markers and individual escape prerequisites;
- threat ability catalog bindings and telegraph/counterplay cues;
- audio/lighting/localization profiles, streaming classes, mobile budgets and accessibility cues.

Current MapLoader runtime projection requires:
- ServerStorage/AfterlifeMaps/ForgottenValley and ServerStorage/AfterlifeMaps/HollowForest;
- direct SurvivorSpawns Folder with at least one direct BasePart;
- direct ThreatSpawn BasePart;
- direct ObjectiveDefinitions Folder;
- direct ResourceSpawns Folder;
- direct ShelterZones Folder.

ObjectiveDefinitions must project to the current source attributes: ObjectiveId, Name, Description, ObjectiveType, RequiredProgress, RequiredPlayers, Dependencies (comma-separated AND IDs) and IsFinalEscape. Rich manifest fields require an explicit compiler/validator; unsupported semantics must not be silently discarded.

Manifest validation rejects duplicate IDs, missing references, graph cycles, invalid marker classes, missing required assets, unmapped domain events and shelter footprints that block spawn/objective/resource/extraction routes. Match records pin exact MapId/MapVersion; no hot swap during a match.

## 6. Candidate V1 objective graphs

These are the existing Research/91 candidates, not owner-approved final story or graph decisions.

### The Forgotten Valley

Required path:
1. FV_RESTORE_POWER.
2. FV_RESTORE_COMMS (candidate dependency on power; owner/content review needed).
3. FV_CLEAR_EVAC_ROUTE (can progress in parallel with power/communications).
4. FV_STAGE_EVACUATION.
5. FV_FINAL_EVAC — extraction readiness only.

Optional families: FV_RESCUE_SURVIVORS and FV_RESTORE_BEACONS. Optional objectives never gate the main evacuation path.

Encounter beats:
- Arrival/orientation: teach map regions, resource markers, pings and warning grammar.
- Cooperative split: parallel repairs, resource choices and optional rescue.
- Restore/prepare: communications, route clearing and supply staging.
- Environmental escalation: telegraphed flood/structural hazards with time to relocate, reinforce or use alternate routes.
- Evacuation readiness: stage the system, then validate each survivor individually at the approved extraction marker.

Threat counterplay principles:
- Pressure Front: forecast band/wind cue; cover, shelter and alternate route.
- Flash Flood: visible waterline/direction; high ground, flood barrier and alternate path.
- Grid Blackout: flicker/status warning; backup battery, emergency light and accessible UI state.
- Structural Shock: crack/dust/creak zone; evacuate or reinforce.
No ability may permanently remove every required route or objective path.

### The Hollow Forest

Required path:
1. HF_DISCOVER_ACCESS.
2. HF_RESTORE_FACILITY.
3. HF_PREPARE_EXTRACTION.
4. HF_ACTIVATE_EXTRACTION.
5. HF_FINAL_ESCAPE — extraction readiness only.

Optional families: research evidence, rescue/medical discovery and secondary route preparation. Optional content never gates the main escape path.

Encounter beats:
- Forest orientation: teach landmarks, safe clearing, facility exterior and voice-independent pings.
- Discovery/entry: explore and manage noise/information.
- Facility restoration: repair systems while the Warden pressures predictable routes.
- Extraction preparation: gather earnable components and preserve alternate routes.
- Extraction activation: activate the system, then validate individual escape at the approved marker.

Threat counterplay principles:
- Scent Trace: recent-trail sector, not permanent exact survivor location.
- Echo Howl: directional cue and broad activity sector; quiet movement/decoy counterplay.
- Root Snare: visible/discoverable zone; spot, disarm or route around.
- Pounce: readable wind-up and recovery; sidestep/cover.
- Shadow/Veil concealment: distinct exit cue; no invulnerable attack during concealment.
No ability may create an unavoidable instant hit or permanently lock the extraction route.

## 7. Threat/combat effect contract

ThreatService validates role, phase revision, catalog/map version, cooldown, ability resource, target, range, occlusion, effect cap and request idempotency. It creates a server-owned EffectId and payload fingerprint. Client aim is only a hint; server derives target and effect result.

Effect routing:
- Forgotten Valley environmental pressure routes through MapHazardAdapter; character damage/status through CombatService; shelter impact through ShelterService.
- Hollow Forest Warden attacks route character damage/status through CombatService and trusted movement/character adapters.
- Threat effects never mutate ObjectiveService directly. Objective progress comes from trusted actions or committed domain events.
- Every ability defines telegraph, effect window, counterplay, recovery, accessibility equivalent and cleanup owner.

CombatService owns character health, damage, status, down/revive and effect idempotency. ShelterService owns structure health/protection. These must never share a mutable health table or effect owner.

## 8. Fairness, accessibility and resilience invariants

- Voice chat is optional; pings and objective board communicate all critical coordination.
- No paid item/ability is required for any objective or counterplay.
- No threat effect permanently blocks a required objective, spawn, shelter zone or extraction route.
- Every required objective has at least one viable completion path if optional resources are depleted or a player disconnects.
- Sound and lighting never hide objective status or critical player silhouettes.
- Essential audio information has a visual/caption equivalent.
- Reduced-effects/mobile tiers may lower particles, fog, shadows and distant props, but not warning readability, contrast or counterplay.
- Spawn points must not enable immediate threat spawn camping.
- Critical recipes have fallback resource nodes; no single random node is required.
- Match result waits for participant terminal states, approved deadline resolution or a confirmed threat-forfeit condition; infrastructure uncertainty is not player elimination.

## 9. Numeric/content values intentionally not selected

RequiredProgress, RequiredPlayers, objective timers, match length, phase timing, resource node count/yield/respawn, recipe costs, item weights/stack limits, shelter health/protection/limits, placement bounds, interaction range/LOS/cooldowns, threat energy/damage/cooldown/duration, extraction threshold/deadline, map dimensions/coordinates, asset IDs, lighting/audio values and performance budgets remain owner/content inputs.

No placeholder is interpreted as zero, one, free, unlimited or disabled.

## 10. Research work packages and future ideas

Parallel review lenses:
1. Map graph correctness and failure propagation.
2. MapLoader compatibility and manifest compilation.
3. Resource/shelter route safety and obstruction rules.
4. Threat telegraph/counterplay and fairness.
5. Individual escape and canonical participant-state lifecycle.
6. Combat/effect idempotency and damage ownership.
7. Mobile streaming/performance and accessibility parity.
8. Art/audio/animation synchronization with authoritative state.

Future ideas:
- Map manifest compiler/linter and reference visualizer.
- Objective graph visualization with dependency failure and optional branches.
- Threat telegraph timeline joining animation, audio, VFX and HUD.
- Per-player escape recap and rescue contribution summary.
- Participant timeline for downed/revived/escaped/eliminated/disconnected states.
- Automated route-obstruction report for shelters and hazards.
- Asset budget validator tied to MapVersion and mobile tier.

## 11. Owner decisions still required

- Final map narrative, names, objective order and optional content.
- Exact extraction fiction and individual escape conditions.
- Team victory threshold and timeout.
- Survivor/threat reconnect grace and disconnect outcomes.
- Objective dependency/failure and RequiredPlayers semantics.
- Resource, recipe, shelter and ability numeric values.
- Map dimensions, coordinates, marker IDs, assets and performance budgets.
- Whether AI threat fallback is V1 scope.

## 12. Status

- [x] Existing map drafts and encounter beat sheets consolidated.
- [x] MapLoader runtime projection and missing assets recorded.
- [x] Objective readiness vs individual escape separated.
- [x] Threat, combat, survivor and shelter ownership mapped.
- [x] Fairness, accessibility and counterplay invariants recorded.
- [x] Numeric/content unknowns preserved.
- [ ] Owner approval of map graphs, narrative and escape policy.
- [ ] Catalog/numeric/content values authored and approved.
- [ ] Manifest compiler and source modules implemented under separate authorization.
- [ ] Verification separately authorized.

**No source code, maps or assets were modified or created. No tests or playtests were run.**


## Manifest/catalog source alignment follow-on

See [[2026-12-26 P1 Map Catalog Source Alignment and Authoring Crosswalk]] and [[../API Contracts/MapManifestCompiler and Catalog Registry - API Contract]] for the exact Research/91 YAML crosswalk, compiler/runtime projection boundary and ItemId/KitItemId/BuildableId/RecipeId separation. The current source does not consume the richer manifest or pin MapVersion.


## Environmental hazard owner reconciliation — 26 December 2026

[[../API Contracts/MapHazardService - API Contract]] is the canonical proposed owner for weather regions, water levels, temporary route hazards, power/lighting interruptions and cleanup. ThreatService orchestrates an ability and routes environmental effects through MapHazardService.ApplyHazard; character effects route to CombatService and structure damage to ShelterService. Do not create a second MapHazardAdapter that owns environmental state. A thin adapter may translate an ability effect envelope, but MapHazardService remains the sole state owner.


## Exact effect and participant tuple follow-on

See [[2026-12-26 P1 Threat Combat Survivor State and Escape Exact Contract Reconciliation]] for exact ThreatService, CombatService, SurvivorStateService and EscapeCoordinator tuples and MatchService policy ownership. MapHazardService and ShelterService remain the environmental/structure effect owners.


## ObjectiveService source audit cross-reference

See [[../API Contracts/ObjectiveService - API Contract.]] revision 1.2 for current source trust/failure findings and the required changes to trusted progress, dependency failure propagation, ExtractionReady naming and MapVersion binding.


## Current draft source reconciliation — 27 December 2026

This document's earlier source audit is retained as a historical source snapshot. Newer PR #24/#35 loader code is mode-aware:
- EmbodiedHunter requires ThreatSpawn and rejects ControllerAnchor.
- EnvironmentController requires ControllerAnchor and rejects ThreatSpawn.
- Exactly eleven distinct Survivor spawn parts are required.
- MapVersion and full version bundle are validated.
- PR #35 also calls the typed manifest compiler before map cloning.

The PR #35 ObjectiveService source exposes per-UserId escaped records and EscapeOperationIds; the newer SurvivorStateService branch provides a broader canonical participant state model. Do not state that the newer branches still lack all per-user escape records. Their composition and canonical ownership are not yet complete.

See [[Architecture/2026-12-27 Five-Map Code PR Stack and Source Reconciliation]] for branch-specific SHAs, lineage and remaining gaps. All PR changes remain draft and map RuntimeReady remains false.

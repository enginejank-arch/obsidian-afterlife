# 91 - AFTERLIFE Forgotten Valley and Hollow Forest Versioned Map Manifest Drafts

**Date:** 2026-12-26  
**Phase:** Content design only. Draft YAML manifests are non-runtime specifications; no Roblox assets, models, scripts or map folders were created.  
**Source alignment:** MapLoader current runtime schema, ObjectiveService current attributes, Research/56/63/89/90.

## 1. Purpose

Create explicit, versioned map content drafts for the two V1 map concepts. These manifests stabilize IDs, objective graph references, resource regions, shelter zones, interactions, extraction markers and threat catalog bindings without inventing coordinates, assets, quantities, costs, timing or balance.

Source drafts:
- Design/Maps/ForgottenValley.manifest.yaml
- Design/Maps/HollowForest.manifest.yaml
- Design/Maps/SharedCatalog.manifest.yaml

All are marked design-only and runtimeReady=false. Their TBD values are intentional blockers, not executable defaults.

## 2. Runtime compatibility contract

Current MapLoader requires ServerStorage/AfterlifeMaps/{MapId} Model with:
- SurvivorSpawns Folder containing at least one direct BasePart;
- ThreatSpawn BasePart;
- ObjectiveDefinitions Folder;
- ResourceSpawns Folder;
- ShelterZones Folder.

Current ObjectiveService reads direct Folder/Configuration children with ObjectiveId, Name, Description, ObjectiveType, RequiredProgress, RequiredPlayers, Dependencies and IsFinalEscape attributes. Dependencies are comma-separated AND prerequisites.

The draft manifests describe richer InteractionDefinitions and ExtractionMarkers for TrustedInteractionAdapter/EscapeCoordinator. Current MapLoader does not yet read those fields. A future manifest compiler must project the draft to the existing runtime hierarchy and reject unresolved IDs. Do not claim this is integrated.

## 3. Forgotten Valley graph and content

Required chain:
- FV_RESTORE_POWER
- FV_RESTORE_COMMS depends on FV_RESTORE_POWER
- FV_CLEAR_EVAC_ROUTE can proceed in parallel
- FV_STAGE_EVACUATION depends on FV_RESTORE_COMMS and FV_CLEAR_EVAC_ROUTE
- FV_FINAL_EVAC depends on FV_STAGE_EVACUATION and is the final escape readiness node

Optional objectives:
- FV_RESCUE_SURVIVORS
- FV_RESTORE_BEACONS (optional dependency on power)

Resource regions:
- ResidentialDistrict
- CivicEmergencyDistrict
- UtilityDistrict
- FloodCorridor
- MountainEvacuationRoute
- HighGroundShelterZones

Candidate materials/supplies:
MAT_WOOD, MAT_SCRAP, MAT_METAL, MAT_CLOTH, SUPPLY_FOOD, SUPPLY_MEDICAL, MAT_ELECTRICAL, MAT_FUEL, TOOL_REPAIR_KIT, SUPPLY_MEDKIT, POWER_BACKUP_BATTERY.

Candidate buildable kits:
KIT_FLOOD_BARRIER, KIT_SIGNAL_BEACON, KIT_EMERGENCY_LIGHT, KIT_REINFORCED_SHELTER.

Candidate recipes:
RECIPE_FV_REPAIR_KIT, RECIPE_FV_BACKUP_BATTERY, RECIPE_FV_FLOOD_BARRIER, RECIPE_FV_SIGNAL_BEACON, RECIPE_FV_EMERGENCY_LIGHT, RECIPE_FV_REINFORCED_SHELTER.

## 4. Hollow Forest graph and content

Required chain:
- HF_DISCOVER_ACCESS
- HF_RESTORE_FACILITY depends on HF_DISCOVER_ACCESS
- HF_PREPARE_EXTRACTION depends on HF_RESTORE_FACILITY
- HF_ACTIVATE_EXTRACTION depends on HF_PREPARE_EXTRACTION
- HF_FINAL_ESCAPE depends on HF_ACTIVATE_EXTRACTION and is the final escape readiness node

Optional objectives:
- HF_RECOVER_RESEARCH
- HF_ESTABLISH_SAFE_ROUTE depends on HF_DISCOVER_ACCESS

Resource regions:
- ForestEdge
- DeepWoodland
- FacilityExterior
- FacilityInterior
- UndergroundFacility
- ShelterClearings
- ExtractionCorridor

Candidate materials/supplies:
MAT_WOOD, MAT_SCRAP, MAT_METAL, MAT_CLOTH, SUPPLY_FOOD, SUPPLY_MEDICAL, MAT_ELECTRICAL, MAT_FUEL, ITEM_RESEARCH_SAMPLE, ITEM_NOISE_DECOY, KIT_NOISE_DAMPENER, SUPPLY_MEDKIT, KIT_FACILITY_COMPONENT.

Candidate buildable kits:
KIT_FACILITY_COMPONENT, KIT_NOISE_DECOY, KIT_NOISE_DAMPENER, KIT_CONCEALED_SHELTER.

Candidate recipes:
RECIPE_HF_FACILITY_COMPONENT, RECIPE_HF_NOISE_DECOY, RECIPE_HF_NOISE_DAMPENER, RECIPE_HF_CONCEALED_SHELTER.

The exact extraction fiction remains unspecified; no vehicle, gate, lift or other mechanism is assumed.

## 5. Shared interaction rules

- All InteractionIds are stable and map-version scoped.
- Client sends only a bounded interaction intent and correlation nonce.
- TrustedInteractionAdapter resolves server-owned world instance and derives progress amount from manifest.
- Final extraction never uses generic ObjectiveService progress; EscapeCoordinator records each player individually.
- ResourceCollected, CraftCommitted, ShelterPlaced and ShelterRepaired are immutable domain events with stable IDs/fingerprints.
- Optional objectives never gate the main escape chain.
- Required objective routes cannot be permanently blocked by weather, Warden traps, shelter placement or missing random drops.
- No paid item or paid ability is required for a map objective or counterplay.

## 6. Numeric and asset decisions intentionally left open

RequiredProgress, RequiredPlayers, resource node counts/yields, respawn, stack limits, recipe quantities/costs, weights, craft times, structure limits/health, placement bounds, interaction range, LOS tolerance, cooldowns, map dimensions, coordinates, spawn counts, threat resource/cooldown/damage values, audio/VFX asset IDs, lighting values and match timings remain TBD.

No placeholder is to be interpreted as zero, one, free, unlimited or disabled. Owner/content approval is required before compilation into runtime assets.

## 7. Validation checklist

- Unique MapId/MapVersion and all stable IDs.
- Runtime folder names and class types match MapLoader.
- Every objective dependency resolves; no cycles/self-reference.
- Required objective graph has one reachable final extraction readiness node.
- Optional objectives do not block required path.
- Every interaction maps to an approved action and source service.
- Every resource node has a valid item definition and region.
- Every recipe input/output item exists.
- Every BuildableKit maps to one shelter structure definition.
- Every shelter zone preserves spawn/objective/resource/extraction corridors.
- Every final extraction marker maps to EscapeCoordinator.
- Every threat ability has telegraph, counterplay, recovery and accessibility equivalents.
- No unresolved TBD values are compiled into production.
- Manifest version is pinned to MatchId and never hot-swapped during a match.

## 8. Status

- [x] Stable candidate objective IDs and graph edges authored.
- [x] Map-specific regions and candidate item/recipe/buildable IDs authored.
- [x] Runtime folder/schema projection documented.
- [x] Trusted interaction and escape boundaries mapped.
- [x] Numeric and asset unknowns explicitly preserved.
- [ ] Owner approval of story, graph and map identity.
- [ ] Numeric tuning and content balancing.
- [ ] Roblox assets/models/markers authored.
- [ ] Manifest compiler implemented in a separately authorized phase.
- [ ] Runtime verification/testing separately authorized.

No implementation, assets, tests or runtime work occurred.


---

## Manifest semantics correction — 2026-12-26

Both YAML drafts now explicitly state that the final objective represents extraction readiness only. Individual escape is owned by EscapeCoordinator and committed to SurvivorStateService. The legacy ObjectiveService IsFinalEscape attribute is a compatibility projection and must not be treated as proof that any specific player escaped. Current source still exposes a single final-escape boolean; this is a known source/contract mismatch and the drafts remain runtimeReady=false.

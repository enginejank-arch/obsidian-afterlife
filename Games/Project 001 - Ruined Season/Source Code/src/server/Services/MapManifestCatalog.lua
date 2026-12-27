--!strict
-- RUINED_SEASON | MapManifestCatalog
-- Draft V1 objective/region manifests transcribed from the canonical vault
-- YAML manifests. They are deliberately not runtime-ready: all map/content
-- version pins, numeric tuning and approved asset roots remain unresolved.

local MapManifestCatalog = {}

local function node(id: string, name: string, dependencies: {string}?, objectiveType: string?)
	return table.freeze({
		ObjectiveId = id,
		Name = name,
		ObjectiveType = objectiveType or "Primary",
		Dependencies = table.freeze(dependencies or {}),
		RequiredPlayers = 1,
		Status = "Proposed",
	})
end

local function manifest(data: any)
	data.Status = "DesignDraft"
	data.ManifestComplete = false
	data.RuntimeReady = false
	data.SchemaVersion = 1
	data.DraftRevision = 1
	-- These values intentionally remain nil until the source YAML is approved
	-- and the versioned catalogs/assets have been built and validated.
	data.MapVersion = nil
	data.ContentRevision = nil
	data.ObjectiveGraphVersion = nil
	data.ItemCatalogVersion = nil
	data.ResourceNodeSetVersion = nil
	data.RecipeCatalogVersion = nil
	data.ShelterRegionSetVersion = nil
	data.ThreatAbilityCatalogVersion = nil
	data.AccessibilityProfileVersion = nil
	data.MatchConfigVersion = nil
	return table.freeze(data)
end

local MANIFESTS = table.freeze({
	HollowForest = manifest({
		MapId = "HollowForest",
		SourceManifestPath = "Games/Project 001 - Ruined Season/Design/Maps/Manifests/HollowForest.manifest.yaml",
		SourceManifestBlobSha = "a6d4059ecf9b5eb8331521f5fba8c51edb5055b1",
		DisplayName = "The Hollow Forest",
		ThreatRole = "Warden",
		ControllerMode = "EmbodiedHunter",
		SurvivorSpawnCandidates = table.freeze({"HF_SURVIVOR_SPAWN_EDGE_A", "HF_SURVIVOR_SPAWN_EDGE_B"}),
		ThreatStartMarkerId = "HF_WARDEN_START_DEN",
		ProtectedVolumes = table.freeze({"HF_SPAWN_PROTECTION_VOLUME", "HF_FIRST_OBJECTIVE_PROTECTION_VOLUME"}),
		ExtractionMarkerId = "HF_EXTRACTION_MARKER_01",
		Regions = table.freeze({"HF_FOREST_EDGE", "HF_DEEP_WOODLAND", "HF_FACILITY_EXTERIOR", "HF_FACILITY_INTERIOR", "HF_UNDERGROUND_FACILITY", "HF_SHELTER_CLEARINGS", "HF_EXTRACTION_CORRIDOR"}),
		RequiredObjectives = table.freeze({
			node("HF_DISCOVER_ACCESS", "Discover facility access"),
			node("HF_RESTORE_FACILITY", "Restore facility systems", {"HF_DISCOVER_ACCESS"}),
			node("HF_PREPARE_EXTRACTION", "Prepare extraction", {"HF_RESTORE_FACILITY"}),
			node("HF_ACTIVATE_EXTRACTION", "Activate extraction", {"HF_PREPARE_EXTRACTION"}),
			node("HF_FINAL_ESCAPE", "Extraction readiness", {"HF_ACTIVATE_EXTRACTION"}, "FinalEscape"),
		}),
		OptionalObjectiveIds = table.freeze({"HF_RECOVER_RESEARCH", "HF_ESTABLISH_SAFE_ROUTE"}),
	}),
	ForgottenValley = manifest({
		MapId = "ForgottenValley",
		SourceManifestPath = "Games/Project 001 - Ruined Season/Design/Maps/Manifests/ForgottenValley.manifest.yaml",
		SourceManifestBlobSha = "f5c917f2e5e8b19ca69f1a9b6ecbb93c8ca663c1",
		DisplayName = "The Forgotten Valley",
		ThreatRole = "Tempest",
		ControllerMode = "EnvironmentController",
		SurvivorSpawnCandidates = table.freeze({"FV_SURVIVOR_SPAWN_TOWN_A", "FV_SURVIVOR_SPAWN_TOWN_B"}),
		ControllerAnchorMarkerId = "FV_CONTROLLER_ANCHOR",
		HazardRegionFolder = "HazardRegions",
		ProtectedVolumes = table.freeze({"FV_SPAWN_PROTECTION_VOLUME", "FV_FIRST_OBJECTIVE_PROTECTION_VOLUME"}),
		ExtractionMarkerId = "FV_EXTRACTION_MARKER_01",
		Regions = table.freeze({"FV_RESIDENTIAL_DISTRICT", "FV_CIVIC_EMERGENCY_DISTRICT", "FV_UTILITY_DISTRICT", "FV_FLOOD_CORRIDOR", "FV_MOUNTAIN_EVAC_ROUTE", "FV_HIGH_GROUND_SHELTER_ZONES", "FV_UNDERGROUND_SHELTER"}),
		RequiredObjectives = table.freeze({
			node("FV_RESTORE_POWER", "Restore emergency power"),
			node("FV_RESTORE_COMMS", "Restore emergency communications", {"FV_RESTORE_POWER"}),
			node("FV_CLEAR_EVAC_ROUTE", "Clear evacuation route"),
			node("FV_STAGE_EVACUATION", "Stage evacuation", {"FV_RESTORE_COMMS", "FV_CLEAR_EVAC_ROUTE"}),
			node("FV_FINAL_EVAC", "Extraction readiness", {"FV_STAGE_EVACUATION"}, "FinalEscape"),
		}),
		OptionalObjectiveIds = table.freeze({"FV_RESCUE_SURVIVORS", "FV_RESTORE_BEACONS"}),
	}),
	RookeryFairgrounds = manifest({
		MapId = "RookeryFairgrounds",
		SourceManifestPath = "Games/Project 001 - Ruined Season/Design/Maps/Manifests/RookeryFairgrounds.manifest.yaml",
		SourceManifestBlobSha = "ec953da01b2a29fac34508913e6a17ec62f4fb7d",
		DisplayName = "Rookery Fairgrounds",
		ThreatRole = "Bellman",
		ControllerMode = "EmbodiedHunter",
		SurvivorSpawnCandidates = table.freeze({"RF_SURVIVOR_SPAWN_GATE_A", "RF_SURVIVOR_SPAWN_GATE_B"}),
		ThreatStartMarkerId = "RF_BELLMAN_START_SERVICE",
		ProtectedVolumes = table.freeze({"RF_SPAWN_PROTECTION_VOLUME", "RF_FIRST_OBJECTIVE_PROTECTION_VOLUME"}),
		ExtractionMarkerId = "RF_EXTRACTION_MARKER_01",
		Regions = table.freeze({"RF_MAIN_GATE", "RF_MIDWAY", "RF_MIRROR_PAVILION", "RF_CAROUSEL_GRANDSTAND", "RF_SERVICE_YARD", "RF_MAINTENANCE_TUNNEL", "RF_FIRST_AID_PAVILION", "RF_PERIMETER_GATE"}),
		RequiredObjectives = table.freeze({
			node("RF_FIND_MAINTENANCE_ACCESS", "Find maintenance access"),
			node("RF_RESTORE_FAIR_POWER", "Restore fairground power", {"RF_FIND_MAINTENANCE_ACCESS"}),
			node("RF_RELEASE_PERIMETER_GATE", "Release perimeter gate", {"RF_RESTORE_FAIR_POWER"}),
			node("RF_ACTIVATE_RESCUE_SIGNAL", "Activate rescue signal", {"RF_RELEASE_PERIMETER_GATE"}),
			node("RF_EXTRACTION_READY", "Extraction readiness", {"RF_ACTIVATE_RESCUE_SIGNAL"}, "FinalEscape"),
		}),
		OptionalObjectiveIds = table.freeze({"RF_RECOVER_INCIDENT_LEDGER", "RF_RESTORE_PUBLIC_LIGHTS"}),
	}),
	AshglassFoundry = manifest({
		MapId = "AshglassFoundry",
		SourceManifestPath = "Games/Project 001 - Ruined Season/Design/Maps/Manifests/AshglassFoundry.manifest.yaml",
		SourceManifestBlobSha = "5cb2cee82061368d3f664404d5341d208321c239",
		DisplayName = "Ashglass Foundry",
		ThreatRole = "Breaker",
		ControllerMode = "EmbodiedHunter",
		SurvivorSpawnCandidates = table.freeze({"AF_SURVIVOR_SPAWN_RECEIVING_A", "AF_SURVIVOR_SPAWN_RECEIVING_B"}),
		ThreatStartMarkerId = "AF_BREAKER_START_FURNACE",
		ProtectedVolumes = table.freeze({"AF_SPAWN_PROTECTION_VOLUME", "AF_FIRST_OBJECTIVE_PROTECTION_VOLUME"}),
		ExtractionMarkerId = "AF_EXTRACTION_MARKER_01",
		Regions = table.freeze({"AF_RECEIVING_YARD", "AF_FURNACE_HALL", "AF_CASTING_FLOOR", "AF_PUMP_COOLING_PLANT", "AF_MAINTENANCE_TUNNEL", "AF_CONTROL_LOFT", "AF_SHIPPING_BAY", "AF_BREAK_ROOM_SHELTER"}),
		RequiredObjectives = table.freeze({
			node("AF_LOCATE_CONTROL_STATION", "Locate control station"),
			node("AF_STABILIZE_FURNACE", "Stabilize furnace", {"AF_LOCATE_CONTROL_STATION"}),
			node("AF_CLEAR_SHIPPING_ROUTE", "Clear shipping route", {"AF_LOCATE_CONTROL_STATION"}),
			node("AF_RELEASE_SHIPPING_GATE", "Release shipping gate", {"AF_STABILIZE_FURNACE", "AF_CLEAR_SHIPPING_ROUTE"}),
			node("AF_EXTRACTION_READY", "Extraction readiness", {"AF_RELEASE_SHIPPING_GATE"}, "FinalEscape"),
		}),
		OptionalObjectiveIds = table.freeze({"AF_RESTORE_SAFETY_LIGHTS", "AF_RECOVER_SHIFT_RECORDS"}),
	}),
	CinderlineRidge = manifest({
		MapId = "CinderlineRidge",
		SourceManifestPath = "Games/Project 001 - Ruined Season/Design/Maps/Manifests/CinderlineRidge.manifest.yaml",
		SourceManifestBlobSha = "cfa0623cf78ca2f11b162b27ab4bdc3df887d3a2",
		DisplayName = "Cinderline Ridge",
		ThreatRole = "Wildfire",
		ControllerMode = "EnvironmentController",
		SurvivorSpawnCandidates = table.freeze({"CR_SURVIVOR_SPAWN_RANGER_A", "CR_SURVIVOR_SPAWN_RANGER_B"}),
		ControllerAnchorMarkerId = "CR_CONTROLLER_ANCHOR",
		HazardRegionFolder = "HazardRegions",
		ProtectedVolumes = table.freeze({"CR_SPAWN_PROTECTION_VOLUME", "CR_FIRST_OBJECTIVE_PROTECTION_VOLUME"}),
		ExtractionMarkerId = "CR_EXTRACTION_MARKER_01",
		Regions = table.freeze({"CR_RANGER_STATION", "CR_WATER_TANK_CREEK", "CR_NORTH_FIREBREAK", "CR_QUARRY", "CR_RIDGE_ROAD", "CR_LOOKOUT", "CR_CAMPGROUND_SHELTER", "CR_EVAC_STAGING"}),
		RequiredObjectives = table.freeze({
			node("CR_RESTORE_WATER_PUMP", "Restore water pump"),
			node("CR_ESTABLISH_FIREBREAK", "Establish firebreak", {"CR_RESTORE_WATER_PUMP"}),
			node("CR_CLEAR_RIDGE_ROUTE", "Clear ridge route", {"CR_RESTORE_WATER_PUMP"}),
			node("CR_SIGNAL_EVACUATION", "Signal evacuation", {"CR_ESTABLISH_FIREBREAK", "CR_CLEAR_RIDGE_ROUTE"}),
			node("CR_EXTRACTION_READY", "Extraction readiness", {"CR_SIGNAL_EVACUATION"}, "FinalEscape"),
		}),
		OptionalObjectiveIds = table.freeze({"CR_RESCUE_CAMPERS", "CR_ACTIVATE_LOOKOUT_BEACON"}),
	}),
})

function MapManifestCatalog.Get(mapId: string)
	return MANIFESTS[mapId]
end

function MapManifestCatalog.GetIds(): {string}
	return {"HollowForest", "ForgottenValley", "RookeryFairgrounds", "AshglassFoundry", "CinderlineRidge"}
end

return table.freeze(MapManifestCatalog)

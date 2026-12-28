--!strict
-- RUINED_SEASON | MapManifestCatalog
-- Minimal deterministic projection inputs for Studio greybox generation only.
-- These are NOT production manifests: all five authored YAML manifests remain
-- design-only with unresolved versions, balance values and asset approvals.
-- Never use this table to mark a map RuntimeReady or to ship a production map.

local function objective(id: string, dependencies: {string}, final: boolean?)
	local readable = string.gsub(id, "^[A-Z]+_", "")
	readable = string.gsub(readable, "_", " ")
	return table.freeze({
		ObjectiveId = id,
		Name = string.gsub(string.lower(readable), "(%a)([%w]*)", function(first, rest)
			return string.upper(first) .. rest
		end),
		ObjectiveType = if final then "ExtractionReady" else "Primary",
		Dependencies = table.freeze(dependencies),
	})
end

local MANIFESTS = {
	HollowForest = table.freeze({
		Status = "DesignOnly",
		SurvivorSpawnCandidates = table.freeze({"HF_SURVIVOR_SPAWN_EDGE_A", "HF_SURVIVOR_SPAWN_EDGE_B"}),
		ProtectedVolumes = table.freeze({"HF_SPAWN_PROTECTION_VOLUME", "HF_FIRST_OBJECTIVE_PROTECTION_VOLUME"}),
		ExtractionMarkerId = "HF_EXTRACTION_MARKER_01",
		ThreatStartMarkerId = "HF_WARDEN_START_DEN",
		RequiredObjectives = table.freeze({
			objective("HF_DISCOVER_ACCESS", {}),
			objective("HF_RESTORE_FACILITY", {"HF_DISCOVER_ACCESS"}),
			objective("HF_PREPARE_EXTRACTION", {"HF_RESTORE_FACILITY"}),
			objective("HF_ACTIVATE_EXTRACTION", {"HF_PREPARE_EXTRACTION"}),
			objective("HF_FINAL_ESCAPE", {"HF_ACTIVATE_EXTRACTION"}, true),
		}),
	}),
	ForgottenValley = table.freeze({
		Status = "DesignOnly",
		SurvivorSpawnCandidates = table.freeze({"FV_SURVIVOR_SPAWN_TOWN_A", "FV_SURVIVOR_SPAWN_TOWN_B"}),
		ProtectedVolumes = table.freeze({"FV_SPAWN_PROTECTION_VOLUME", "FV_FIRST_OBJECTIVE_PROTECTION_VOLUME"}),
		ExtractionMarkerId = "FV_EXTRACTION_MARKER_01",
		ControllerAnchorMarkerId = "FV_CONTROLLER_ANCHOR",
		HazardRegionFolder = "HazardRegions",
		RequiredObjectives = table.freeze({
			objective("FV_RESTORE_POWER", {}),
			objective("FV_RESTORE_COMMS", {"FV_RESTORE_POWER"}),
			objective("FV_CLEAR_EVAC_ROUTE", {}),
			objective("FV_STAGE_EVACUATION", {"FV_RESTORE_COMMS", "FV_CLEAR_EVAC_ROUTE"}),
			objective("FV_FINAL_EVAC", {"FV_STAGE_EVACUATION"}, true),
		}),
	}),
	RookeryFairgrounds = table.freeze({
		Status = "DesignOnly",
		SurvivorSpawnCandidates = table.freeze({"RF_SURVIVOR_SPAWN_GATE_A", "RF_SURVIVOR_SPAWN_GATE_B"}),
		ProtectedVolumes = table.freeze({"RF_SPAWN_PROTECTION_VOLUME", "RF_FIRST_OBJECTIVE_PROTECTION_VOLUME"}),
		ExtractionMarkerId = "RF_EXTRACTION_MARKER_01",
		ThreatStartMarkerId = "RF_BELLMAN_START_SERVICE",
		RequiredObjectives = table.freeze({
			objective("RF_FIND_MAINTENANCE_ACCESS", {}),
			objective("RF_RESTORE_FAIR_POWER", {"RF_FIND_MAINTENANCE_ACCESS"}),
			objective("RF_RELEASE_PERIMETER_GATE", {"RF_RESTORE_FAIR_POWER"}),
			objective("RF_ACTIVATE_RESCUE_SIGNAL", {"RF_RELEASE_PERIMETER_GATE"}),
			objective("RF_EXTRACTION_READY", {"RF_ACTIVATE_RESCUE_SIGNAL"}, true),
		}),
	}),
	AshglassFoundry = table.freeze({
		Status = "DesignOnly",
		SurvivorSpawnCandidates = table.freeze({"AF_SURVIVOR_SPAWN_RECEIVING_A", "AF_SURVIVOR_SPAWN_RECEIVING_B"}),
		ProtectedVolumes = table.freeze({"AF_SPAWN_PROTECTION_VOLUME", "AF_FIRST_OBJECTIVE_PROTECTION_VOLUME"}),
		ExtractionMarkerId = "AF_EXTRACTION_MARKER_01",
		ThreatStartMarkerId = "AF_BREAKER_START_FURNACE",
		RequiredObjectives = table.freeze({
			objective("AF_LOCATE_CONTROL_STATION", {}),
			objective("AF_STABILIZE_FURNACE", {"AF_LOCATE_CONTROL_STATION"}),
			objective("AF_CLEAR_SHIPPING_ROUTE", {"AF_LOCATE_CONTROL_STATION"}),
			objective("AF_RELEASE_SHIPPING_GATE", {"AF_STABILIZE_FURNACE", "AF_CLEAR_SHIPPING_ROUTE"}),
			objective("AF_EXTRACTION_READY", {"AF_RELEASE_SHIPPING_GATE"}, true),
		}),
	}),
	CinderlineRidge = table.freeze({
		Status = "DesignOnly",
		SurvivorSpawnCandidates = table.freeze({"CR_SURVIVOR_SPAWN_RANGER_A", "CR_SURVIVOR_SPAWN_RANGER_B"}),
		ProtectedVolumes = table.freeze({"CR_SPAWN_PROTECTION_VOLUME", "CR_FIRST_OBJECTIVE_PROTECTION_VOLUME"}),
		ExtractionMarkerId = "CR_EXTRACTION_MARKER_01",
		ControllerAnchorMarkerId = "CR_CONTROLLER_ANCHOR",
		HazardRegionFolder = "HazardRegions",
		RequiredObjectives = table.freeze({
			objective("CR_RESTORE_WATER_PUMP", {}),
			objective("CR_ESTABLISH_FIREBREAK", {"CR_RESTORE_WATER_PUMP"}),
			objective("CR_CLEAR_RIDGE_ROUTE", {"CR_RESTORE_WATER_PUMP"}),
			objective("CR_SIGNAL_EVACUATION", {"CR_ESTABLISH_FIREBREAK", "CR_CLEAR_RIDGE_ROUTE"}),
			objective("CR_EXTRACTION_READY", {"CR_SIGNAL_EVACUATION"}, true),
		}),
	}),
}

local MapManifestCatalog = {}

function MapManifestCatalog.Get(mapId: string)
	return MANIFESTS[mapId]
end

return table.freeze(MapManifestCatalog)

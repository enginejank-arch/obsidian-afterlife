--!strict
-- RUINED_SEASON | MapManifestCatalog
-- Draft V1 objective/region manifests transcribed from the canonical vault map
-- specifications. These are design data, not runtime-ready asset manifests:
-- MapVersion, objective timings, resource schemas and authored Instance IDs
-- remain unresolved. MapLoader continues to fail closed without real templates.

local MapManifestCatalog = {}

local function node(id: string, name: string, dependencies: {string}?)
	return table.freeze({
		ObjectiveId = id,
		Name = name,
		Dependencies = table.freeze(dependencies or {}),
		RequiredPlayers = 1,
		RequiredProgress = nil,
		Status = "Proposed",
	})
end

local MANIFESTS = table.freeze({
	HollowForest = table.freeze({
		MapId = "HollowForest", Status = "DesignDraft", RuntimeReady = false,
		SchemaVersion = 1, DraftRevision = 1, MapVersion = nil, ObjectiveGraphVersion = nil,
		ThreatRole = "Warden", ControllerMode = "EmbodiedHunter",
		Regions = table.freeze({"HF_FOREST_EDGE","HF_DEEP_WOODLAND","HF_FACILITY_EXTERIOR","HF_FACILITY_INTERIOR","HF_UNDERGROUND_FACILITY","HF_SHELTER_CLEARINGS","HF_EXTRACTION_CORRIDOR"}),
		RequiredObjectives = table.freeze({
			node("HF_DISCOVER_ACCESS","Discover facility access"),
			node("HF_RESTORE_FACILITY","Restore facility systems",{"HF_DISCOVER_ACCESS"}),
			node("HF_PREPARE_EXTRACTION","Prepare extraction",{"HF_RESTORE_FACILITY"}),
			node("HF_ACTIVATE_EXTRACTION","Activate extraction",{"HF_PREPARE_EXTRACTION"}),
			node("HF_FINAL_ESCAPE","Extraction readiness",{"HF_ACTIVATE_EXTRACTION"}),
		}),
		OptionalObjectiveIds = table.freeze({"HF_RECOVER_RESEARCH","HF_ESTABLISH_SAFE_ROUTE"}),
		ExtractionMarkerId = "HF_EXTRACTION_MARKER_01",
	}),
	ForgottenValley = table.freeze({
		MapId = "ForgottenValley", Status = "DesignDraft", RuntimeReady = false,
		SchemaVersion = 1, DraftRevision = 1, MapVersion = nil, ObjectiveGraphVersion = nil,
		ThreatRole = "Tempest", ControllerMode = "EnvironmentController",
		Regions = table.freeze({"FV_RESIDENTIAL_DISTRICT","FV_CIVIC_EMERGENCY_DISTRICT","FV_UTILITY_DISTRICT","FV_FLOOD_CORRIDOR","FV_MOUNTAIN_EVAC_ROUTE","FV_HIGH_GROUND_SHELTER_ZONES","FV_UNDERGROUND_SHELTER"}),
		RequiredObjectives = table.freeze({
			node("FV_RESTORE_POWER","Restore emergency power"),
			node("FV_RESTORE_COMMS","Restore emergency communications",{"FV_RESTORE_POWER"}),
			node("FV_CLEAR_EVAC_ROUTE","Clear evacuation route"),
			node("FV_STAGE_EVACUATION","Stage evacuation",{"FV_RESTORE_COMMS","FV_CLEAR_EVAC_ROUTE"}),
			node("FV_FINAL_EVAC","Extraction readiness",{"FV_STAGE_EVACUATION"}),
		}),
		OptionalObjectiveIds = table.freeze({"FV_RESCUE_SURVIVORS","FV_RESTORE_BEACONS"}),
		ExtractionMarkerId = "FV_EXTRACTION_MARKER_01",
	}),
	RookeryFairgrounds = table.freeze({
		MapId = "RookeryFairgrounds", Status = "DesignDraft", RuntimeReady = false,
		SchemaVersion = 1, DraftRevision = 1, MapVersion = nil, ObjectiveGraphVersion = nil,
		ThreatRole = "Bellman", ControllerMode = "EmbodiedHunter",
		Regions = table.freeze({"RF_MAIN_GATE","RF_MIDWAY","RF_MIRROR_PAVILION","RF_CAROUSEL_GRANDSTAND","RF_SERVICE_YARD","RF_MAINTENANCE_TUNNEL","RF_FIRST_AID_PAVILION","RF_PERIMETER_GATE"}),
		RequiredObjectives = table.freeze({
			node("RF_FIND_MAINTENANCE_ACCESS","Find maintenance access"),
			node("RF_RESTORE_FAIR_POWER","Restore fairground power",{"RF_FIND_MAINTENANCE_ACCESS"}),
			node("RF_RELEASE_PERIMETER_GATE","Release perimeter gate",{"RF_RESTORE_FAIR_POWER"}),
			node("RF_ACTIVATE_RESCUE_SIGNAL","Activate rescue signal",{"RF_RELEASE_PERIMETER_GATE"}),
			node("RF_EXTRACTION_READY","Extraction readiness",{"RF_ACTIVATE_RESCUE_SIGNAL"}),
		}),
		OptionalObjectiveIds = table.freeze({"RF_RECOVER_INCIDENT_LEDGER","RF_RESTORE_PUBLIC_LIGHTS"}),
		ExtractionMarkerId = "RF_EXTRACTION_MARKER_01",
	}),
	AshglassFoundry = table.freeze({
		MapId = "AshglassFoundry", Status = "DesignDraft", RuntimeReady = false,
		SchemaVersion = 1, DraftRevision = 1, MapVersion = nil, ObjectiveGraphVersion = nil,
		ThreatRole = "Breaker", ControllerMode = "EmbodiedHunter",
		Regions = table.freeze({"AF_RECEIVING_YARD","AF_FURNACE_HALL","AF_CASTING_FLOOR","AF_PUMP_COOLING_PLANT","AF_MAINTENANCE_TUNNEL","AF_CONTROL_LOFT","AF_SHIPPING_BAY","AF_BREAK_ROOM_SHELTER"}),
		RequiredObjectives = table.freeze({
			node("AF_LOCATE_CONTROL_STATION","Locate control station"),
			node("AF_STABILIZE_FURNACE","Stabilize furnace",{"AF_LOCATE_CONTROL_STATION"}),
			node("AF_CLEAR_SHIPPING_ROUTE","Clear shipping route",{"AF_LOCATE_CONTROL_STATION"}),
			node("AF_RELEASE_SHIPPING_GATE","Release shipping gate",{"AF_STABILIZE_FURNACE","AF_CLEAR_SHIPPING_ROUTE"}),
			node("AF_EXTRACTION_READY","Extraction readiness",{"AF_RELEASE_SHIPPING_GATE"}),
		}),
		OptionalObjectiveIds = table.freeze({"AF_RESTORE_SAFETY_LIGHTS","AF_RECOVER_SHIFT_RECORDS"}),
		ExtractionMarkerId = "AF_EXTRACTION_MARKER_01",
	}),
	CinderlineRidge = table.freeze({
		MapId = "CinderlineRidge", Status = "DesignDraft", RuntimeReady = false,
		SchemaVersion = 1, DraftRevision = 1, MapVersion = nil, ObjectiveGraphVersion = nil,
		ThreatRole = "Wildfire", ControllerMode = "EnvironmentController",
		Regions = table.freeze({"CR_RANGER_STATION","CR_WATER_TANK_CREEK","CR_NORTH_FIREBREAK","CR_QUARRY","CR_RIDGE_ROAD","CR_LOOKOUT","CR_CAMPGROUND_SHELTER","CR_EVAC_STAGING"}),
		RequiredObjectives = table.freeze({
			node("CR_RESTORE_WATER_PUMP","Restore water pump"),
			node("CR_ESTABLISH_FIREBREAK","Establish firebreak",{"CR_RESTORE_WATER_PUMP"}),
			node("CR_CLEAR_RIDGE_ROUTE","Clear ridge route",{"CR_RESTORE_WATER_PUMP"}),
			node("CR_SIGNAL_EVACUATION","Signal evacuation",{"CR_ESTABLISH_FIREBREAK","CR_CLEAR_RIDGE_ROUTE"}),
			node("CR_EXTRACTION_READY","Extraction readiness",{"CR_SIGNAL_EVACUATION"}),
		}),
		OptionalObjectiveIds = table.freeze({"CR_RESCUE_CAMPERS","CR_ACTIVATE_LOOKOUT_BEACON"}),
		ExtractionMarkerId = "CR_EXTRACTION_MARKER_01",
	}),
})

function MapManifestCatalog.Get(mapId: string)
	return MANIFESTS[mapId]
end

function MapManifestCatalog.GetIds(): {string}
	return {"HollowForest","ForgottenValley","RookeryFairgrounds","AshglassFoundry","CinderlineRidge"}
end

return table.freeze(MapManifestCatalog)

--!strict
-- RUINED_SEASON | MapCatalog
-- Single registry for map identity and controller mode.
-- Design-only maps remain unavailable to production until their manifests,
-- content catalogs, assets and runtime verification are approved.

local MapManifestCatalog = require(script.Parent:WaitForChild("MapManifestCatalog"))

local MapCatalog = {}

local DEFINITIONS = {
	HollowForest = table.freeze({
		MapId = "HollowForest",
		TemplateName = "HollowForest",
		DisplayName = "The Hollow Forest",
		Pillar = "MonsterSurvival",
		ThreatArchetypeId = "WARDEN",
		ThreatRole = "Warden",
		ControllerMode = "EmbodiedHunter",
		ThreatStartMarkerId = "HF_WARDEN_START_DEN",
		ManifestPath = "Design/Maps/Manifests/HollowForest.manifest.yaml",
		RuntimeReady = false,
	}),
	ForgottenValley = table.freeze({
		MapId = "ForgottenValley",
		TemplateName = "ForgottenValley",
		DisplayName = "The Forgotten Valley",
		Pillar = "DisasterSurvival",
		ThreatArchetypeId = "TEMPEST",
		ThreatRole = "DisasterController",
		ControllerMode = "EnvironmentalSystem",
		ControllerAnchorMarkerId = "FV_CONTROLLER_ANCHOR",
		ManifestPath = "Design/Maps/Manifests/ForgottenValley.manifest.yaml",
		RuntimeReady = false,
	}),
	RookeryFairgrounds = table.freeze({
		MapId = "RookeryFairgrounds",
		TemplateName = "RookeryFairgrounds",
		DisplayName = "Rookery Fairgrounds",
		Pillar = "MonsterSurvival",
		ThreatArchetypeId = "BELLMAN",
		ThreatRole = "Bellman",
		ControllerMode = "EmbodiedHunter",
		ThreatStartMarkerId = "RF_BELLMAN_START_SERVICE",
		ManifestPath = "Design/Maps/Manifests/RookeryFairgrounds.manifest.yaml",
		RuntimeReady = false,
	}),
	AshglassFoundry = table.freeze({
		MapId = "AshglassFoundry",
		TemplateName = "AshglassFoundry",
		DisplayName = "Ashglass Foundry",
		Pillar = "MonsterSurvival",
		ThreatArchetypeId = "BREAKER",
		ThreatRole = "Breaker",
		ControllerMode = "EmbodiedHunter",
		ThreatStartMarkerId = "AF_BREAKER_START_FURNACE",
		ManifestPath = "Design/Maps/Manifests/AshglassFoundry.manifest.yaml",
		RuntimeReady = false,
	}),
	CinderlineRidge = table.freeze({
		MapId = "CinderlineRidge",
		TemplateName = "CinderlineRidge",
		DisplayName = "Cinderline Ridge",
		Pillar = "DisasterSurvival",
		ThreatArchetypeId = "WILDFIRE",
		ThreatRole = "DisasterController",
		ControllerMode = "EnvironmentalSystem",
		ControllerAnchorMarkerId = "CR_CONTROLLER_ANCHOR",
		ManifestPath = "Design/Maps/Manifests/CinderlineRidge.manifest.yaml",
		RuntimeReady = false,
	}),
}

function MapCatalog.Get(mapId: string)
	return DEFINITIONS[mapId]
end

function MapCatalog.IsKnown(mapId: string): boolean
	return DEFINITIONS[mapId] ~= nil
end

function MapCatalog.IsRuntimeReady(mapId: string): boolean
	local definition = DEFINITIONS[mapId]
	local manifest = MapManifestCatalog.Get(mapId)
	if definition == nil or definition.RuntimeReady ~= true or manifest == nil or manifest.Status ~= "Approved" then
		return false
	end
	for _, versionKey in ipairs({
		"MapVersion",
		"ContentRevision",
		"ObjectiveGraphVersion",
		"ItemCatalogVersion",
		"ResourceNodeSetVersion",
		"RecipeCatalogVersion",
		"ShelterRegionSetVersion",
		"ThreatAbilityCatalogVersion",
		"MatchConfigVersion",
	}) do
		if typeof(manifest[versionKey]) ~= "string" or manifest[versionKey] == "" then
			return false
		end
	end
	return true
end

function MapCatalog.IsSelectable(mapId: string, allowGreybox: boolean?): boolean
	return MapCatalog.IsRuntimeReady(mapId) or allowGreybox == true and MapCatalog.IsKnown(mapId)
end

function MapCatalog.GetThreatRole(mapId: string): string?
	local definition = DEFINITIONS[mapId]
	return definition and definition.ThreatRole or nil
end

function MapCatalog.GetAll()
	local result = {}
	for mapId, definition in pairs(DEFINITIONS) do
		result[mapId] = definition
	end
	return table.freeze(result)
end

function MapCatalog.GetIds(allowGreybox: boolean?): {string}
	local result = {}
	for mapId in pairs(DEFINITIONS) do
		if MapCatalog.IsSelectable(mapId, allowGreybox) then
			table.insert(result, mapId)
		end
	end
	table.sort(result)
	return result
end

return table.freeze(MapCatalog)

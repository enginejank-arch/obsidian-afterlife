--!strict
-- Ruined Season | V1 MapCatalog
-- Canonical source-side registry for the owner-approved five-map V1 roster.
-- This registry describes role/pillar identity only; it does not make map assets
-- or gameplay runtime-ready. Map templates and manifests must validate separately.

local MapCatalog = {}

local MAPS = {
	HollowForest = table.freeze({
		MapId = "HollowForest",
		DisplayName = "The Hollow Forest",
		Pillar = "Monster",
		ThreatArchetypeId = "Warden",
		ThreatRole = "Warden",
		ControllerMode = "EmbodiedHunter",
		ManifestPath = "Design/Maps/HollowForest.manifest.yaml",
		RuntimeReady = false,
	}),
	RookeryFairgrounds = table.freeze({
		MapId = "RookeryFairgrounds",
		DisplayName = "Rookery Fairgrounds",
		Pillar = "Monster",
		ThreatArchetypeId = "Bellman",
		ThreatRole = "Bellman",
		ControllerMode = "EmbodiedHunter",
		ManifestPath = "Design/Maps/RookeryFairgrounds.manifest.yaml",
		RuntimeReady = false,
	}),
	AshglassFoundry = table.freeze({
		MapId = "AshglassFoundry",
		DisplayName = "Ashglass Foundry",
		Pillar = "Monster",
		ThreatArchetypeId = "Breaker",
		ThreatRole = "Breaker",
		ControllerMode = "EmbodiedHunter",
		ManifestPath = "Design/Maps/AshglassFoundry.manifest.yaml",
		RuntimeReady = false,
	}),
	ForgottenValley = table.freeze({
		MapId = "ForgottenValley",
		DisplayName = "The Forgotten Valley",
		Pillar = "Disaster",
		ThreatArchetypeId = "Tempest",
		ThreatRole = "DisasterController",
		ControllerMode = "EnvironmentalSystem",
		ManifestPath = "Design/Maps/ForgottenValley.manifest.yaml",
		RuntimeReady = false,
	}),
	CinderlineRidge = table.freeze({
		MapId = "CinderlineRidge",
		DisplayName = "Cinderline Ridge",
		Pillar = "Disaster",
		ThreatArchetypeId = "Wildfire",
		ThreatRole = "DisasterController",
		ControllerMode = "EnvironmentalSystem",
		ManifestPath = "Design/Maps/CinderlineRidge.manifest.yaml",
		RuntimeReady = false,
	}),
}

function MapCatalog.Get(mapId: string)
	return MAPS[mapId]
end

function MapCatalog.IsKnown(mapId: string): boolean
	return MAPS[mapId] ~= nil
end

function MapCatalog.IsRuntimeReady(mapId: string): boolean
	local definition = MAPS[mapId]
	return definition ~= nil and definition.RuntimeReady == true
end

function MapCatalog.GetThreatRole(mapId: string): string?
	local definition = MAPS[mapId]
	return definition and definition.ThreatRole or nil
end

function MapCatalog.GetAll()
	local result = {}
	for mapId, definition in pairs(MAPS) do
		result[mapId] = definition
	end
	return table.freeze(result)
end

return table.freeze(MapCatalog)

--!strict
-- RUINED_SEASON | MapCatalog
-- Canonical runtime identity for the five V1 map/threat pairings.
-- Template availability is validated by MapLoader; catalog membership alone
-- never marks a map as built or runtime-ready.

local MapCatalog = {}

local DEFINITIONS = table.freeze({
	HollowForest = table.freeze({
		MapId = "HollowForest",
		DisplayName = "The Hollow Forest",
		Pillar = "Monster",
		ThreatRole = "Warden",
		ControllerMode = "EmbodiedHunter",
		TemplateName = "HollowForest",
		CatalogVersion = 1,
	}),
	ForgottenValley = table.freeze({
		MapId = "ForgottenValley",
		DisplayName = "The Forgotten Valley",
		Pillar = "Disaster",
		ThreatRole = "Tempest",
		ControllerMode = "EnvironmentController",
		TemplateName = "ForgottenValley",
		CatalogVersion = 1,
	}),
	RookeryFairgrounds = table.freeze({
		MapId = "RookeryFairgrounds",
		DisplayName = "Rookery Fairgrounds",
		Pillar = "Monster",
		ThreatRole = "Bellman",
		ControllerMode = "EmbodiedHunter",
		TemplateName = "RookeryFairgrounds",
		CatalogVersion = 1,
	}),
	AshglassFoundry = table.freeze({
		MapId = "AshglassFoundry",
		DisplayName = "Ashglass Foundry",
		Pillar = "Monster",
		ThreatRole = "Breaker",
		ControllerMode = "EmbodiedHunter",
		TemplateName = "AshglassFoundry",
		CatalogVersion = 1,
	}),
	CinderlineRidge = table.freeze({
		MapId = "CinderlineRidge",
		DisplayName = "Cinderline Ridge",
		Pillar = "Disaster",
		ThreatRole = "Wildfire",
		ControllerMode = "EnvironmentController",
		TemplateName = "CinderlineRidge",
		CatalogVersion = 1,
	}),
})

local ORDERED_MAP_IDS = table.freeze({
	"HollowForest",
	"ForgottenValley",
	"RookeryFairgrounds",
	"AshglassFoundry",
	"CinderlineRidge",
})

function MapCatalog.Get(mapId: string)
	return DEFINITIONS[mapId]
end

function MapCatalog.IsValid(mapId: any): boolean
	return typeof(mapId) == "string" and DEFINITIONS[mapId] ~= nil
end

function MapCatalog.GetIds(): {string}
	return table.clone(ORDERED_MAP_IDS)
end

function MapCatalog.GetVoteCounts(): {[string]: number}
	local counts = {}
	for _, mapId in ipairs(ORDERED_MAP_IDS) do
		counts[mapId] = 0
	end
	return counts
end

return table.freeze(MapCatalog)

--!strict
-- RUINED_SEASON | MapLoader
-- Clones server-authored map templates into the match server.

local PerformanceDiagnostics = require(script.Parent:WaitForChild("PerformanceDiagnostics"))

local MapLoader = {}
MapLoader.__index = MapLoader

local MAP_IDS = table.freeze({
	ForgottenValley = true,
	HollowForest = true,
})

local function isFolder(parent: Instance, name: string): boolean
	local child = parent:FindFirstChild(name)
	return child ~= nil and child:IsA("Folder")
end

local SERVER_ONLY_CONTENT_NAMES = table.freeze({
	"SurvivorSpawns",
	"ThreatSpawn",
	"ObjectiveDefinitions",
	"ResourceSpawns",
	"ShelterZones",
})

local function countBaseParts(folder: Instance): number
	local count = 0
	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("BasePart") then count += 1 end
	end
	return count
end

local function stripServerOnlyFolders(model: Model)
	for _, serverOnlyName in ipairs(SERVER_ONLY_CONTENT_NAMES) do
		local serverOnlyChild = model:FindFirstChild(serverOnlyName)
		if serverOnlyChild ~= nil then serverOnlyChild:Destroy() end
	end
end

local function safeMatchSuffix(matchId: string): string?
	if typeof(matchId) ~= "string" or #matchId < 1 or #matchId > 64 then return nil end
	if string.match(matchId, "^[%w%-]+$") == nil then return nil end
	return matchId
end

function MapLoader.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.ServerStorage ~= nil, "ServerStorageRequired")
	assert(dependencies.Workspace ~= nil, "WorkspaceRequired")
	local self = setmetatable({}, MapLoader)
	self._serverStorage = dependencies.ServerStorage
	self._workspace = dependencies.Workspace
	self._templateFolderName = dependencies.TemplateFolderName or "RuinedSeasonMaps"
	self._loaded = {}
	self._destroyed = false
	return self
end

function MapLoader:LoadMap(mapId: string, matchId: string)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if not MAP_IDS[mapId] then return false, nil, "InvalidMap" end
	local suffix = safeMatchSuffix(matchId)
	if suffix == nil then return false, nil, "InvalidMatchId" end
	if self._loaded[matchId] ~= nil then return false, nil, "MapAlreadyLoaded" end

	local templates = self._serverStorage:FindFirstChild(self._templateFolderName)
	if templates == nil and self._templateFolderName == "RuinedSeasonMaps" then
		-- Compatibility fallback for pre-rename Studio place assets; migrate to RuinedSeasonMaps.
		templates = self._serverStorage:FindFirstChild("AfterlifeMaps")
	end
	if templates == nil or not templates:IsA("Folder") then
		return false, nil, "MapTemplatesMissing"
	end
	local template = templates:FindFirstChild(mapId)
	if template == nil or not template:IsA("Model") then
		return false, nil, "MapTemplateMissing"
	end

	local survivorSpawns = template:FindFirstChild("SurvivorSpawns")
	local threatSpawn = template:FindFirstChild("ThreatSpawn")
	local objectiveDefinitions = template:FindFirstChild("ObjectiveDefinitions")
	local resourceSpawns = template:FindFirstChild("ResourceSpawns")
	local shelterZones = template:FindFirstChild("ShelterZones")
	if survivorSpawns == nil or not survivorSpawns:IsA("Folder")
		or countBaseParts(survivorSpawns) < 1
		or threatSpawn == nil or not threatSpawn:IsA("BasePart")
		or objectiveDefinitions == nil or not objectiveDefinitions:IsA("Folder")
		or resourceSpawns == nil or not resourceSpawns:IsA("Folder")
		or shelterZones == nil or not shelterZones:IsA("Folder") then
		return false, nil, "InvalidMapTemplate"
	end

	local clone
	if PerformanceDiagnostics.Enabled then
		clone = PerformanceDiagnostics.Measure("MapLoader.CloneTemplate", function()
			return template:Clone()
		end)
	else
		clone = template:Clone()
	end
	clone.Name = "RUINED_SEASON_ACTIVE_MAP_" .. suffix
	if PerformanceDiagnostics.Enabled then
		PerformanceDiagnostics.Measure("MapLoader.StripServerOnlyFolders", function()
			stripServerOnlyFolders(clone)
		end)
	else
		stripServerOnlyFolders(clone)
	end
	if PerformanceDiagnostics.Enabled then
		PerformanceDiagnostics.Measure("MapLoader.PublishToWorkspace", function()
			clone.Parent = self._workspace
		end)
	else
		clone.Parent = self._workspace
	end
	if PerformanceDiagnostics.Enabled then PerformanceDiagnostics.Increment("MapLoader.MapsCloned") end
	self._loaded[matchId] = clone
	return true, {
		MatchId = matchId,
		MapId = mapId,
		Model = clone,
		SurvivorSpawns = survivorSpawns,
		ThreatSpawn = threatSpawn,
		ObjectiveDefinitions = objectiveDefinitions,
		ResourceSpawns = resourceSpawns,
		ShelterZones = shelterZones,
	}, nil
end

function MapLoader:GetTemplate(mapId: string)
	if self._destroyed then return nil, "ServiceUnavailable" end
	if not MAP_IDS[mapId] then return nil, "InvalidMap" end
	local templates = self._serverStorage:FindFirstChild(self._templateFolderName)
	if templates == nil or not templates:IsA("Folder") then return nil, "MapTemplatesMissing" end
	local template = templates:FindFirstChild(mapId)
	if template == nil or not template:IsA("Model") then return nil, "MapTemplateMissing" end
	return template, nil
end

function MapLoader:GetLoadedMap(matchId: string)
	local map = self._loaded[matchId]
	if map == nil then return nil, "MapNotLoaded" end
	return map, nil
end

function MapLoader:DestroyMap(matchId: string)
	local map = self._loaded[matchId]
	if map == nil then return true, nil end
	self._loaded[matchId] = nil
	if map.Parent ~= nil then
		if PerformanceDiagnostics.Enabled then
			PerformanceDiagnostics.Measure("MapLoader.DestroyMap", function()
				map:Destroy()
			end)
		else
			map:Destroy()
		end
	end
	if PerformanceDiagnostics.Enabled then PerformanceDiagnostics.Increment("MapLoader.MapsDestroyed") end
	return true, nil
end

function MapLoader:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	for matchId in pairs(self._loaded) do
		self:DestroyMap(matchId)
	end
	return true
end

return MapLoader

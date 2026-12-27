--!strict
-- RUINED_SEASON | MapLoader
-- Clones server-authored map templates and validates the correct controller
-- contract for embodied hunters versus environment-only disaster controllers.

local MapCatalog = require(script.Parent.MapCatalog)
local MapManifestCatalog = require(script.Parent.MapManifestCatalog)

local MapLoader = {}
MapLoader.__index = MapLoader

local function countBaseParts(folder: Instance): number
	local count = 0
	for _, child in ipairs(folder:GetChildren()) do
		if child:IsA("BasePart") then count += 1 end
	end
	return count
end

local function safeMatchSuffix(matchId: string): string?
	if typeof(matchId) ~= "string" or #matchId < 1 or #matchId > 64 then return nil end
	if string.match(matchId, "^[%w%-]+$") == nil then return nil end
	return matchId
end

local function findFolder(parent: Instance, name: string): Folder?
	local child = parent:FindFirstChild(name)
	if child ~= nil and child:IsA("Folder") then return child end
	return nil
end

local function resolveTemplateFolder(self: any): Folder?
	local templates = self._serverStorage:FindFirstChild(self._templateFolderName)
	if templates == nil and self._templateFolderName == "RuinedSeasonMaps" then
		-- Compatibility fallback for existing Studio place assets during migration.
		templates = self._serverStorage:FindFirstChild("AfterlifeMaps")
	end
	if templates ~= nil and templates:IsA("Folder") then return templates end
	return nil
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
	self._contexts = {}
	self._destroyed = false
	return self
end

function MapLoader:GetTemplate(mapId: string)
	if self._destroyed then return nil, "ServiceUnavailable" end
	local definition = MapCatalog.Get(mapId)
	if definition == nil then return nil, "InvalidMap" end
	local templates = resolveTemplateFolder(self)
	if templates == nil then return nil, "MapTemplatesMissing" end
	local template = templates:FindFirstChild(definition.TemplateName)
	if template == nil or not template:IsA("Model") then return nil, "MapTemplateMissing" end
	return template, nil
end

function MapLoader:LoadMap(mapId: string, matchId: string)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	local definition = MapCatalog.Get(mapId)
	if definition == nil then return false, nil, "InvalidMap" end
	local manifest = MapManifestCatalog.Get(mapId)
	if manifest == nil or manifest.RuntimeReady ~= true
		or typeof(manifest.MapVersion) ~= "string" or manifest.MapVersion == ""
		or typeof(manifest.ObjectiveGraphVersion) ~= "string" or manifest.ObjectiveGraphVersion == "" then
		return false, nil, "MapManifestNotRuntimeReady"
	end
	local suffix = safeMatchSuffix(matchId)
	if suffix == nil then return false, nil, "InvalidMatchId" end
	if self._loaded[matchId] ~= nil then return false, nil, "MapAlreadyLoaded" end

	local template, templateReason = self:GetTemplate(mapId)
	if template == nil then return false, nil, templateReason end

	local survivorSpawns = findFolder(template, "SurvivorSpawns")
	local objectiveDefinitions = findFolder(template, "ObjectiveDefinitions")
	local resourceSpawns = findFolder(template, "ResourceSpawns")
	local shelterZones = findFolder(template, "ShelterZones")
	if survivorSpawns == nil or countBaseParts(survivorSpawns) < 1
		or objectiveDefinitions == nil or resourceSpawns == nil or shelterZones == nil then
		return false, nil, "InvalidMapTemplate"
	end

	local threatSpawn = nil
	local controllerAnchor = nil
	local controllerRegions = nil
	if definition.ControllerMode == "EmbodiedHunter" then
		local marker = template:FindFirstChild("ThreatSpawn")
		if marker == nil or not marker:IsA("BasePart") then
			return false, nil, "EmbodiedThreatSpawnMissing"
		end
		threatSpawn = marker
	elseif definition.ControllerMode == "EnvironmentController" then
		local anchor = template:FindFirstChild("ControllerAnchor")
		local regions = findFolder(template, "ControllerRegions")
		if anchor == nil or not anchor:IsA("BasePart")
			or regions == nil or countBaseParts(regions) < 1 then
			return false, nil, "EnvironmentControllerContextMissing"
		end
		controllerAnchor = anchor
		controllerRegions = regions
	else
		return false, nil, "UnsupportedControllerMode"
	end

	local clone = template:Clone()
	clone.Name = "RUINED_SEASON_ACTIVE_MAP_" .. suffix
	for _, serverOnlyName in ipairs({
		"SurvivorSpawns",
		"ThreatSpawn",
		"ControllerAnchor",
		"ControllerRegions",
		"ObjectiveDefinitions",
		"ResourceSpawns",
		"ShelterZones",
	}) do
		local serverOnlyChild = clone:FindFirstChild(serverOnlyName)
		if serverOnlyChild ~= nil then serverOnlyChild:Destroy() end
	end
	clone.Parent = self._workspace

	local context = {
		MatchId = matchId,
		MapId = mapId,
		MapCatalogVersion = definition.CatalogVersion,
		MapVersion = manifest.MapVersion,
		ObjectiveGraphVersion = manifest.ObjectiveGraphVersion,
		Manifest = manifest,
		ThreatRole = definition.ThreatRole,
		Pillar = definition.Pillar,
		ControllerMode = definition.ControllerMode,
		Model = clone,
		SurvivorSpawns = survivorSpawns,
		ThreatSpawn = threatSpawn,
		ControllerAnchor = controllerAnchor,
		ControllerRegions = controllerRegions,
		ObjectiveDefinitions = objectiveDefinitions,
		ResourceSpawns = resourceSpawns,
		ShelterZones = shelterZones,
	}
	self._loaded[matchId] = clone
	self._contexts[matchId] = context
	return true, table.clone(context), nil
end

function MapLoader:GetLoadedMap(matchId: string)
	local map = self._loaded[matchId]
	if map == nil then return nil, "MapNotLoaded" end
	return map, nil
end

function MapLoader:GetMapContext(matchId: string)
	local context = self._contexts[matchId]
	if context == nil then return nil, "MapNotLoaded" end
	return table.clone(context), nil
end

function MapLoader:DestroyMap(matchId: string)
	local map = self._loaded[matchId]
	self._loaded[matchId] = nil
	self._contexts[matchId] = nil
	if map ~= nil and map.Parent ~= nil then map:Destroy() end
	return true, nil
end

function MapLoader:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	local matchIds = {}
	for matchId in pairs(self._loaded) do table.insert(matchIds, matchId) end
	for _, matchId in ipairs(matchIds) do self:DestroyMap(matchId) end
	return true
end

return MapLoader

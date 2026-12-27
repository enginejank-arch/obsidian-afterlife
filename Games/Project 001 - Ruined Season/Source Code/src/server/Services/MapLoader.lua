--!strict
-- RUINED_SEASON | MapLoader
-- Loads only version-pinned, runtime-ready map packages. Monster maps require
-- an embodied hunter start marker; disaster maps require a controller anchor
-- and server-authored hazard regions, never a monster ThreatSpawn.

local MapCatalog = require(script.Parent.MapCatalog)
local MapManifestCatalog = require(script.Parent.MapManifestCatalog)
local MapManifestCompiler = require(script.Parent.MapManifestCompiler)
local MapGreyboxFactory = require(script.Parent.MapGreyboxFactory)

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

local function findNamedPart(folder: Folder, markerId: string): BasePart?
	local marker = folder:FindFirstChild(markerId)
	if marker ~= nil and marker:IsA("BasePart") then return marker end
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
	self._manifestCompiler = MapManifestCompiler.new()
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
	if templates == nil then
		local built, buildReason = MapGreyboxFactory.EnsureTemplates(self._serverStorage)
		if not built then return nil, buildReason or "MapTemplatesMissing" end
		templates = resolveTemplateFolder(self)
	end
	if templates == nil then return nil, "MapTemplatesMissing" end
	local template = templates:FindFirstChild(definition.TemplateName)
	if template == nil then
		local generated, generateReason = MapGreyboxFactory.Build(mapId)
		if generated == nil then return nil, generateReason or "MapTemplateMissing" end
		generated.Parent = templates
		template = generated
	end
	if not template:IsA("Model") then return nil, "MapTemplateMissing" end
	return template, nil
end

function MapLoader:LoadMap(mapId: string, matchId: string)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	local definition = MapCatalog.Get(mapId)
	if definition == nil then return false, nil, "InvalidMap" end
	local compileStatus, projection, compileReason = self._manifestCompiler:CompileRuntimeProjection(mapId)
	if compileStatus ~= "Compiled" or projection == nil then
		if compileStatus == "Pending" then return false, nil, "MapManifestNotRuntimeReady" end
		return false, nil, compileReason or "MapManifestCompileFailed"
	end
	local manifest = MapManifestCatalog.Get(mapId)
	if manifest == nil or manifest.MapId ~= mapId
		or manifest.ThreatRole ~= definition.ThreatRole
		or manifest.ControllerMode ~= definition.ControllerMode then
		return false, nil, "MapManifestCatalogMismatch"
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
	local protectedVolumes = findFolder(template, "ProtectedVolumes")
	local extractionMarkers = findFolder(template, "ExtractionMarkers")
	if survivorSpawns == nil or objectiveDefinitions == nil or resourceSpawns == nil
		or shelterZones == nil or protectedVolumes == nil or extractionMarkers == nil
		or countBaseParts(survivorSpawns) < 1 then
		return false, nil, "InvalidMapTemplate"
	end

	for _, markerId in ipairs(projection.SurvivorSpawnCandidates) do
		if findNamedPart(survivorSpawns, markerId) == nil then
			return false, nil, "SurvivorSpawnMarkerMissing"
		end
	end
	for _, markerId in ipairs(projection.ProtectedVolumes) do
		if findNamedPart(protectedVolumes, markerId) == nil then
			return false, nil, "ProtectedVolumeMissing"
		end
	end
	local extractionMarker = findNamedPart(extractionMarkers, projection.ExtractionMarkerId)
	if extractionMarker == nil then return false, nil, "ExtractionMarkerMissing" end

	local threatSpawn = nil
	local controllerAnchor = nil
	local hazardRegions = nil
	if definition.ControllerMode == "EmbodiedHunter" then
		local threatSpawnMarkers = findFolder(template, "ThreatSpawnMarkers")
		local markerId = projection.ThreatStartMarkerId
		if threatSpawnMarkers == nil or typeof(markerId) ~= "string" then
			return false, nil, "EmbodiedThreatSpawnMissing"
		end
		threatSpawn = findNamedPart(threatSpawnMarkers, markerId)
		if threatSpawn == nil then return false, nil, "EmbodiedThreatSpawnMissing" end
	elseif definition.ControllerMode == "EnvironmentController" then
		local markerId = projection.ControllerAnchorMarkerId
		local anchor = if typeof(markerId) == "string" then template:FindFirstChild(markerId) else nil
		hazardRegions = findFolder(template, projection.HazardRegionFolder or "HazardRegions")
		if anchor == nil or not anchor:IsA("BasePart")
			or hazardRegions == nil or countBaseParts(hazardRegions) < 1 then
			return false, nil, "EnvironmentControllerContextMissing"
		end
		controllerAnchor = anchor
	else
		return false, nil, "UnsupportedControllerMode"
	end

	local clone = template:Clone()
	clone.Name = "RUINED_SEASON_ACTIVE_MAP_" .. suffix
	for _, serverOnlyName in ipairs({
		"SurvivorSpawns",
		"ThreatSpawnMarkers",
		"ProtectedVolumes",
		"ExtractionMarkers",
		"ObjectiveDefinitions",
		"ResourceSpawns",
		"ShelterZones",
		"HazardRegions",
	}) do
		local serverOnlyChild = clone:FindFirstChild(serverOnlyName)
		if serverOnlyChild ~= nil then serverOnlyChild:Destroy() end
	end
	if controllerAnchor ~= nil then
		local anchorCopy = clone:FindFirstChild(projection.ControllerAnchorMarkerId)
		if anchorCopy ~= nil then anchorCopy:Destroy() end
	end
	clone.Parent = self._workspace

	local context = {
		MatchId = matchId,
		MapId = mapId,
		MapCatalogVersion = definition.CatalogVersion,
		MapVersion = projection.MapVersion,
		ContentRevision = projection.ContentRevision,
		ObjectiveGraphVersion = projection.ObjectiveGraphVersion,
		ItemCatalogVersion = projection.ItemCatalogVersion,
		ResourceNodeSetVersion = projection.ResourceNodeSetVersion,
		RecipeCatalogVersion = projection.RecipeCatalogVersion,
		ShelterRegionSetVersion = projection.ShelterRegionSetVersion,
		ThreatAbilityCatalogVersion = projection.ThreatAbilityCatalogVersion,
		AccessibilityProfileVersion = projection.AccessibilityProfileVersion,
		MatchConfigVersion = projection.MatchConfigVersion,
		ThreatRole = definition.ThreatRole,
		Pillar = definition.Pillar,
		ControllerMode = definition.ControllerMode,
		Model = clone,
		SurvivorSpawns = survivorSpawns,
		ThreatSpawn = threatSpawn,
		ControllerAnchor = controllerAnchor,
		HazardRegions = hazardRegions,
		ProtectedVolumes = protectedVolumes,
		ExtractionMarker = extractionMarker,
		ManifestProjection = projection,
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
	self._manifestCompiler:Destroy()
	return true
end

return MapLoader

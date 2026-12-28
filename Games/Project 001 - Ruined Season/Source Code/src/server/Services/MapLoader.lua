--!strict
-- RUINED_SEASON | MapLoader
-- Clones server-authored templates and enforces controller-mode-specific markers.
-- Greybox maps are Studio-only unless a future approved manifest marks them ready.

local MapLoader = {}
MapLoader.__index = MapLoader

local MapCatalog = require(script.Parent:WaitForChild("MapCatalog"))
local MapManifestCatalog = require(script.Parent:WaitForChild("MapManifestCatalog"))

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

local function findBasePart(parent: Instance, name: string?): BasePart?
	if name == nil then return nil end
	local child = parent:FindFirstChild(name)
	if child ~= nil and child:IsA("BasePart") then return child end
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
	local runService = dependencies.RunService or game:GetService("RunService")
	self._allowGreybox = dependencies.AllowGreybox == true or runService:IsStudio()
	self._loaded = {}
	self._destroyed = false
	return self
end

function MapLoader:_getTemplates()
	local templates = self._serverStorage:FindFirstChild(self._templateFolderName)
	if templates == nil and self._templateFolderName == "RuinedSeasonMaps" then
		-- Compatibility fallback for pre-rename Studio place assets; migrate before removal.
		templates = self._serverStorage:FindFirstChild("AfterlifeMaps")
	end
	if templates == nil or not templates:IsA("Folder") then return nil end
	return templates
end

function MapLoader:_resolveTemplate(mapId: string)
	local definition = MapCatalog.Get(mapId)
	if definition == nil then return nil, nil, "InvalidMap" end
	if not MapCatalog.IsRuntimeReady(mapId) and not self._allowGreybox then
		return nil, nil, "MapNotRuntimeReady"
	end
	local templates = self:_getTemplates()
	if templates == nil then return nil, nil, "MapTemplatesMissing" end
	local template = templates:FindFirstChild(definition.TemplateName)
	if template == nil or not template:IsA("Model") then
		return nil, nil, "MapTemplateMissing"
	end
	if template:GetAttribute("GreyboxOnly") == true and not self._allowGreybox then
		return nil, nil, "GreyboxTemplateNotProduction"
	end
	if definition.RuntimeReady == true and template:GetAttribute("ProductionArtApproved") ~= true and not self._allowGreybox then
		return nil, nil, "ProductionTemplateNotApproved"
	end
	return template, definition, nil
end

function MapLoader:LoadMap(mapId: string, matchId: string)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	local suffix = safeMatchSuffix(matchId)
	if suffix == nil then return false, nil, "InvalidMatchId" end
	if self._loaded[matchId] ~= nil then return false, nil, "MapAlreadyLoaded" end

	local template, definition, templateReason = self:_resolveTemplate(mapId)
	if template == nil then return false, nil, templateReason end
	local manifest = MapManifestCatalog.Get(mapId)
	if manifest == nil then return false, nil, "MapManifestProjectionMissing" end

	local survivorSpawns = template:FindFirstChild("SurvivorSpawns")
	local objectiveDefinitions = template:FindFirstChild("ObjectiveDefinitions")
	local resourceSpawns = template:FindFirstChild("ResourceSpawns")
	local shelterZones = template:FindFirstChild("ShelterZones")
	local objectiveInteractionMarkers = template:FindFirstChild("ObjectiveInteractionMarkers")
	local protectedVolumes = template:FindFirstChild("ProtectedVolumes")
	local extractionMarkers = template:FindFirstChild("ExtractionMarkers")
	if survivorSpawns == nil or not survivorSpawns:IsA("Folder")
		or countBaseParts(survivorSpawns) < 1
		or objectiveDefinitions == nil or not objectiveDefinitions:IsA("Folder")
		or resourceSpawns == nil or not resourceSpawns:IsA("Folder")
		or shelterZones == nil or not shelterZones:IsA("Folder")
		or objectiveInteractionMarkers == nil or not objectiveInteractionMarkers:IsA("Folder") or countBaseParts(objectiveInteractionMarkers) < 1
		or protectedVolumes == nil or not protectedVolumes:IsA("Folder") or countBaseParts(protectedVolumes) < 1
		or extractionMarkers == nil or not extractionMarkers:IsA("Folder") then
		return false, nil, "InvalidMapTemplate"
	end

	local extractionMarker = findBasePart(extractionMarkers, manifest.ExtractionMarkerId)
	if extractionMarker == nil then return false, nil, "ExtractionMarkerMissing" end

	local threatSpawn = nil
	local controllerAnchor = nil
	local hazardRegions = nil
	if definition.ControllerMode == "EmbodiedHunter" then
		if definition.ThreatStartMarkerId ~= manifest.ThreatStartMarkerId then
			return false, nil, "MapControllerCatalogMismatch"
		end
		local directSpawn = findBasePart(template, "ThreatSpawn")
		local spawnFolder = template:FindFirstChild("ThreatSpawnMarkers")
		local markerSpawn = if spawnFolder ~= nil and spawnFolder:IsA("Folder")
			then findBasePart(spawnFolder, definition.ThreatStartMarkerId)
			else nil
		threatSpawn = directSpawn or markerSpawn
		if threatSpawn == nil then return false, nil, "ThreatSpawnMarkerMissing" end
	elseif definition.ControllerMode == "EnvironmentalSystem" then
		if definition.ControllerAnchorMarkerId ~= manifest.ControllerAnchorMarkerId then
			return false, nil, "MapControllerCatalogMismatch"
		end
		controllerAnchor = findBasePart(template, definition.ControllerAnchorMarkerId)
		if controllerAnchor == nil then return false, nil, "ControllerAnchorMissing" end
		local hazardFolderName = manifest.HazardRegionFolder or "HazardRegions"
		hazardRegions = template:FindFirstChild(hazardFolderName)
		if hazardRegions == nil or not hazardRegions:IsA("Folder") or countBaseParts(hazardRegions) < 1 then
			return false, nil, "HazardRegionsMissing"
		end
	else
		return false, nil, "InvalidControllerMode"
	end

	local clone = template:Clone()
	clone.Name = "RUINED_SEASON_ACTIVE_MAP_" .. suffix
	for _, serverOnlyName in ipairs({
		"SurvivorSpawns",
		"ThreatSpawn",
		"ThreatSpawnMarkers",
		"ObjectiveDefinitions",
		"ResourceSpawns",
		"ShelterZones",
	}) do
		local serverOnlyChild = clone:FindFirstChild(serverOnlyName)
		if serverOnlyChild ~= nil then serverOnlyChild:Destroy() end
	end
	if definition.ControllerAnchorMarkerId ~= nil then
		local anchor = clone:FindFirstChild(definition.ControllerAnchorMarkerId)
		if anchor ~= nil then anchor:Destroy() end
	end
	local loadedProtectedVolumes = clone:FindFirstChild("ProtectedVolumes")
	local loadedExtractionMarkers = clone:FindFirstChild("ExtractionMarkers")
	if loadedProtectedVolumes == nil or not loadedProtectedVolumes:IsA("Folder")
		or loadedExtractionMarkers == nil or not loadedExtractionMarkers:IsA("Folder") then
		clone:Destroy()
		return false, nil, "ClonedMapMarkerContextMissing"
	end
	local loadedExtractionMarker = findBasePart(loadedExtractionMarkers, manifest.ExtractionMarkerId)
	local loadedHazardRegions = if hazardRegions ~= nil
		then clone:FindFirstChild(manifest.HazardRegionFolder or "HazardRegions")
		else nil
	if loadedExtractionMarker == nil or (hazardRegions ~= nil and (loadedHazardRegions == nil or not loadedHazardRegions:IsA("Folder"))) then
		clone:Destroy()
		return false, nil, "ClonedMapMarkerContextMissing"
	end
	clone.Parent = self._workspace
	self._loaded[matchId] = clone

	return true, {
		MatchId = matchId,
		MapId = mapId,
		ManifestStatus = manifest.Status,
		MapVersion = manifest.MapVersion, -- nil for Studio greyboxes; approved production maps must be version-pinned.
		ContentRevision = manifest.ContentRevision,
		ObjectiveGraphVersion = manifest.ObjectiveGraphVersion,
		ItemCatalogVersion = manifest.ItemCatalogVersion,
		ResourceNodeSetVersion = manifest.ResourceNodeSetVersion,
		RecipeCatalogVersion = manifest.RecipeCatalogVersion,
		ShelterRegionSetVersion = manifest.ShelterRegionSetVersion,
		ThreatAbilityCatalogVersion = manifest.ThreatAbilityCatalogVersion,
		MatchConfigVersion = manifest.MatchConfigVersion,
		ControllerMode = definition.ControllerMode,
		ThreatRole = definition.ThreatRole,
		Model = clone,
		SurvivorSpawns = survivorSpawns,
		ThreatSpawn = threatSpawn,
		ControllerAnchor = controllerAnchor,
		ProtectedVolumes = loadedProtectedVolumes,
		ExtractionMarkers = loadedExtractionMarkers,
		ExtractionMarker = loadedExtractionMarker,
		HazardRegions = loadedHazardRegions,
		ObjectiveDefinitions = objectiveDefinitions,
		ResourceSpawns = resourceSpawns,
		ShelterZones = shelterZones,
	}, nil
end

function MapLoader:GetTemplate(mapId: string)
	if self._destroyed then return nil, "ServiceUnavailable" end
	local template, _, reason = self:_resolveTemplate(mapId)
	return template, reason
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
	if map.Parent ~= nil then map:Destroy() end
	return true, nil
end

function MapLoader:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	for matchId in pairs(self._loaded) do self:DestroyMap(matchId) end
	return true
end

return MapLoader

--!strict
-- RUINED_SEASON | MapManifestCompiler
-- Validates the generated Lua projection of the canonical vault YAML manifests.
-- It never executes manifest content or creates Roblox Instances. Design drafts
-- remain Pending until all required content/catalog versions and approvals exist.

local MapCatalog = require(script.Parent.MapCatalog)
local MapManifestCatalog = require(script.Parent.MapManifestCatalog)
local ThreatAbilityCatalog = require(script.Parent.ThreatAbilityCatalog)

local MapManifestCompiler = {}
MapManifestCompiler.__index = MapManifestCompiler

local VERSION_FIELDS = table.freeze({
	"MapVersion",
	"ContentRevision",
	"ObjectiveGraphVersion",
	"ItemCatalogVersion",
	"ResourceNodeSetVersion",
	"RecipeCatalogVersion",
	"ShelterRegionSetVersion",
	"ThreatAbilityCatalogVersion",
	"AccessibilityProfileVersion",
	"MatchConfigVersion",
})

local OBJECTIVE_TYPES = table.freeze({
	Primary = true,
	Secondary = true,
	Preparation = true,
	FinalEscape = true,
	Threat = true,
})

local function isNonEmptyString(value: any): boolean
	return typeof(value) == "string" and value ~= ""
end

local function validateUniqueStrings(values: any): (boolean, string?)
	if typeof(values) ~= "table" or #values == 0 then return false, "RequiredListMissing" end
	local seen = {}
	for _, value in ipairs(values) do
		if not isNonEmptyString(value) or seen[value] then return false, "InvalidOrDuplicateId" end
		seen[value] = true
	end
	return true, nil
end

function MapManifestCompiler.new(dependencies: any?)
	if dependencies ~= nil and typeof(dependencies) ~= "table" then
		error("InvalidDependencies")
	end
	local self = setmetatable({}, MapManifestCompiler)
	self._mapCatalog = if dependencies and dependencies.MapCatalog then dependencies.MapCatalog else MapCatalog
	self._manifestCatalog = if dependencies and dependencies.MapManifestCatalog then dependencies.MapManifestCatalog else MapManifestCatalog
	self._abilityCatalog = if dependencies and dependencies.ThreatAbilityCatalog then dependencies.ThreatAbilityCatalog else ThreatAbilityCatalog
	self._compiled = {}
	self._destroyed = false
	return self
end

function MapManifestCompiler:ValidateManifest(mapId: string)
	if self._destroyed then return "Unavailable", nil, "CompilerDestroyed" end
	local definition = self._mapCatalog.Get(mapId)
	local manifest = self._manifestCatalog.Get(mapId)
	if definition == nil or manifest == nil then return "Invalid", nil, "UnknownMap" end
	if manifest.SchemaVersion ~= 1 then return "UnsupportedSchema", nil, "UnsupportedSchemaVersion" end
	if manifest.MapId ~= mapId or manifest.ThreatRole ~= definition.ThreatRole
		or manifest.ControllerMode ~= definition.ControllerMode
		or not isNonEmptyString(manifest.SourceManifestPath)
		or not isNonEmptyString(manifest.SourceManifestBlobSha) then
		return "Invalid", nil, "MapCatalogMismatch"
	end

	local regionsOk, regionsReason = validateUniqueStrings(manifest.Regions)
	if not regionsOk then return "Invalid", nil, regionsReason end
	local spawnOk, spawnReason = validateUniqueStrings(manifest.SurvivorSpawnCandidates)
	if not spawnOk then return "Invalid", nil, spawnReason end
	local protectedOk, protectedReason = validateUniqueStrings(manifest.ProtectedVolumes)
	if not protectedOk then return "Invalid", nil, protectedReason end
	if not isNonEmptyString(manifest.ExtractionMarkerId) then
		return "Invalid", nil, "ExtractionMarkerMissing"
	end

	if definition.ControllerMode == "EmbodiedHunter" then
		if not isNonEmptyString(manifest.ThreatStartMarkerId) or manifest.ControllerAnchorMarkerId ~= nil then
			return "Invalid", nil, "InvalidEmbodiedHunterMarkers"
		end
	elseif definition.ControllerMode == "EnvironmentController" then
		if not isNonEmptyString(manifest.ControllerAnchorMarkerId) or manifest.ThreatStartMarkerId ~= nil
			or not isNonEmptyString(manifest.HazardRegionFolder) then
			return "Invalid", nil, "InvalidEnvironmentControllerMarkers"
		end
	else
		return "Invalid", nil, "UnsupportedControllerMode"
	end

	local requiredNodes = manifest.RequiredObjectives
	if typeof(requiredNodes) ~= "table" or #requiredNodes == 0 then
		return "Invalid", nil, "RequiredObjectiveGraphMissing"
	end
	local nodesById = {}
	for _, node in ipairs(requiredNodes) do
		if typeof(node) ~= "table" or not isNonEmptyString(node.ObjectiveId)
			or not isNonEmptyString(node.Name) or not OBJECTIVE_TYPES[node.ObjectiveType]
			or node.RequiredPlayers ~= 1 or nodesById[node.ObjectiveId] ~= nil
			or typeof(node.Dependencies) ~= "table" then
			return "Invalid", nil, "InvalidObjectiveNode"
		end
		nodesById[node.ObjectiveId] = node
	end

	for objectiveId, node in pairs(nodesById) do
		local seenDependencies = {}
		for _, dependencyId in ipairs(node.Dependencies) do
			if not isNonEmptyString(dependencyId) or dependencyId == objectiveId
				or nodesById[dependencyId] == nil or seenDependencies[dependencyId] then
				return "Invalid", nil, "InvalidObjectiveDependency"
			end
			seenDependencies[dependencyId] = true
		end
	end

	local visiting = {}
	local visited = {}
	local function visit(objectiveId: string): boolean
		if visiting[objectiveId] then return false end
		if visited[objectiveId] then return true end
		visiting[objectiveId] = true
		for _, dependencyId in ipairs(nodesById[objectiveId].Dependencies) do
			if not visit(dependencyId) then return false end
		end
		visiting[objectiveId] = nil
		visited[objectiveId] = true
		return true
	end
	for objectiveId in pairs(nodesById) do
		if not visit(objectiveId) then return "Invalid", nil, "ObjectiveDependencyCycle" end
	end

	local optionalOk, optionalReason = validateUniqueStrings(manifest.OptionalObjectiveIds)
	if not optionalOk then return "Invalid", nil, optionalReason end
	for _, optionalId in ipairs(manifest.OptionalObjectiveIds) do
		if nodesById[optionalId] ~= nil then return "Invalid", nil, "ObjectiveIdCollision" end
	end

	return "Valid", {
		MapId = mapId,
		RequiredObjectiveCount = #requiredNodes,
		OptionalObjectiveCount = #manifest.OptionalObjectiveIds,
		RegionCount = #manifest.Regions,
		ControllerMode = definition.ControllerMode,
		ThreatRole = definition.ThreatRole,
	}, nil
end

function MapManifestCompiler:ValidateCatalogs(mapId: string)
	local status, report, reason = self:ValidateManifest(mapId)
	if status ~= "Valid" then return status, report, reason end
	local manifest = self._manifestCatalog.Get(mapId)
	local abilities = self._abilityCatalog.GetForThreat(manifest.ThreatRole)
	if typeof(abilities) ~= "table" or #abilities == 0 then
		return "Invalid", nil, "ThreatAbilityCatalogMissing"
	end
	for _, ability in ipairs(abilities) do
		if ability.ControllerMode ~= manifest.ControllerMode then
			return "Invalid", nil, "ThreatAbilityControllerModeMismatch"
		end
	end
	local missingVersions = {}
	for _, fieldName in ipairs(VERSION_FIELDS) do
		if not isNonEmptyString(manifest[fieldName]) then
			table.insert(missingVersions, fieldName)
		end
	end
	if #missingVersions > 0 then
		return "Pending", {
			MapId = mapId,
			MissingVersionFields = missingVersions,
			AbilityCount = #abilities,
		}, "RequiredVersionPinsMissing"
	end
	return "Valid", {
		MapId = mapId,
		AbilityCount = #abilities,
	}, nil
end

function MapManifestCompiler:CompileRuntimeProjection(mapId: string)
	if self._destroyed then return "Unavailable", nil, "CompilerDestroyed" end
	local status, report, reason = self:ValidateManifest(mapId)
	if status ~= "Valid" then return status, nil, reason end
	local catalogStatus, catalogReport, catalogReason = self:ValidateCatalogs(mapId)
	if catalogStatus ~= "Valid" then return catalogStatus, nil, catalogReason end

	local manifest = self._manifestCatalog.Get(mapId)
	if manifest.ManifestComplete ~= true then return "Pending", nil, "ManifestProjectionIncomplete" end
	if manifest.RuntimeReady ~= true then return "Pending", nil, "ManifestNotRuntimeReady" end
	local definition = self._mapCatalog.Get(mapId)
	local projection = {
		MapId = mapId,
		SourceManifestPath = manifest.SourceManifestPath,
		SourceManifestBlobSha = manifest.SourceManifestBlobSha,
		DisplayName = manifest.DisplayName,
		ThreatRole = manifest.ThreatRole,
		ControllerMode = manifest.ControllerMode,
		MapCatalogVersion = definition.CatalogVersion,
		SurvivorSpawnCandidates = table.freeze(table.clone(manifest.SurvivorSpawnCandidates)),
		ThreatStartMarkerId = manifest.ThreatStartMarkerId,
		ControllerAnchorMarkerId = manifest.ControllerAnchorMarkerId,
		HazardRegionFolder = manifest.HazardRegionFolder,
		ProtectedVolumes = table.freeze(table.clone(manifest.ProtectedVolumes)),
		ExtractionMarkerId = manifest.ExtractionMarkerId,
		Regions = table.freeze(table.clone(manifest.Regions)),
		RequiredObjectives = table.freeze(table.clone(manifest.RequiredObjectives)),
		OptionalObjectiveIds = table.freeze(table.clone(manifest.OptionalObjectiveIds)),
		Abilities = table.freeze(self._abilityCatalog.GetForThreat(manifest.ThreatRole)),
	}
	for _, fieldName in ipairs(VERSION_FIELDS) do
		projection[fieldName] = manifest[fieldName]
	end
	self._compiled[mapId] = table.freeze(projection)
	return "Compiled", self._compiled[mapId], nil
end

function MapManifestCompiler:GetCompiledSnapshot(mapId: string)
	if self._destroyed then return "Unavailable", nil, "CompilerDestroyed" end
	local projection = self._compiled[mapId]
	if projection == nil then return "NotFound", nil, "ProjectionNotCompiled" end
	return "Found", projection, nil
end

function MapManifestCompiler:GetReadiness(mapId: string)
	if self._destroyed then return "Unavailable", nil, "CompilerDestroyed" end
	local status, report, reason = self:ValidateCatalogs(mapId)
	if status ~= "Valid" then return status, report, reason end
	local manifest = self._manifestCatalog.Get(mapId)
	if manifest.ManifestComplete ~= true then return "Pending", report, "ManifestProjectionIncomplete" end
	if manifest.RuntimeReady ~= true then return "Pending", report, "ManifestNotRuntimeReady" end
	return "Ready", report, nil
end

function MapManifestCompiler:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	table.clear(self._compiled)
	return true
end

return MapManifestCompiler

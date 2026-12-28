--!strict
-- RUINED_SEASON | ObjectiveService
-- Server-owned objective graph and progress state. World interaction validation
-- belongs to trusted map/gameplay adapters before they call UpdateProgress.

local PerformanceDiagnostics = require(script.Parent:WaitForChild("PerformanceDiagnostics"))

local ObjectiveService = {}
ObjectiveService.__index = ObjectiveService

local OBJECTIVE_TYPES = table.freeze({
	Primary = true,
	Secondary = true,
	Preparation = true,
	FinalEscape = true,
	Threat = true,
})

local MAX_INTERACTIONS_PER_PLAYER = 256
local MAX_INTERACTIONS_PER_OBJECTIVE = 1024

local OBJECTIVE_STATES = table.freeze({
	Locked = true,
	Available = true,
	InProgress = true,
	Completed = true,
	Failed = true,
})

local function isFiniteNumber(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
end

local function parseDependencies(value: any): {string}?
	if value == nil or value == "" then return {} end
	if typeof(value) ~= "string" or #value > 512 then return nil end
	local result = {}
	local seen = {}
	for part in string.gmatch(value, "[^,]+") do
		local id = string.gsub(part, "^%s*(.-)%s*$", "%1")
		if id == "" or #id > 64 or seen[id] then return nil end
		seen[id] = true
		table.insert(result, id)
	end
	return result
end

local function safeCopy(objective: any): any
	local contributors = {}
	for userId in pairs(objective.Contributors) do table.insert(contributors, userId) end
	table.sort(contributors)
	return {
		ObjectiveId = objective.ObjectiveId,
		MapId = objective.MapId,
		Name = objective.Name,
		Description = objective.Description,
		ObjectiveType = objective.ObjectiveType,
		State = objective.State,
		RequiredProgress = objective.RequiredProgress,
		CurrentProgress = objective.CurrentProgress,
		RequiredPlayers = objective.RequiredPlayers,
		ContributorUserIds = contributors,
		Dependencies = table.clone(objective.Dependencies),
		CreatedAt = objective.CreatedAt,
		CompletedAt = objective.CompletedAt,
		FailedAt = objective.FailedAt,
	}
end

function ObjectiveService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.MapLoader ~= nil, "MapLoaderRequired")
	assert(dependencies.RoleService ~= nil, "RoleServiceRequired")
	local self = setmetatable({}, ObjectiveService)
	self._players = dependencies.Players
	self._mapLoader = dependencies.MapLoader
	self._roles = dependencies.RoleService
	self._clock = dependencies.Clock or os.time
	self._matches = {}
	self._destroyed = false
	self.ObjectiveChanged = Instance.new("BindableEvent")
	assert(typeof(self._clock) == "function", "InvalidClock")
	return self
end

function ObjectiveService:_now(): number
	return self._clock()
end

function ObjectiveService:_getMatch(matchId: string)
	local match = self._matches[matchId]
	if match == nil then return nil, "ObjectivesNotInitialized" end
	return match, nil
end

function ObjectiveService:_unlockDependents(match: any, completedObjectiveId: string)
	if not PerformanceDiagnostics.Enabled then
		return self:_unlockDependentsCore(match, completedObjectiveId)
	end
	return PerformanceDiagnostics.Measure("ObjectiveService.UnlockDependents", function()
		return self:_unlockDependentsCore(match, completedObjectiveId)
	end)
end

function ObjectiveService:_unlockDependentsCore(match: any, completedObjectiveId: string)
	local dependentIds = match.Dependents[completedObjectiveId]
	if dependentIds == nil then return end
	for _, dependentId in ipairs(dependentIds) do
		local objective = match.Objectives[dependentId]
		if objective ~= nil and objective.State == "Locked" then
			objective.RemainingDependencyCount -= 1
			if objective.RemainingDependencyCount == 0 then
				objective.State = "Available"
				self.ObjectiveChanged:Fire("Unlocked", match.MatchId, safeCopy(objective))
			end
		end
	end
end

function ObjectiveService:InitializeObjectives(mapId: string, matchId: string)
	if self._destroyed then return false, "ServiceUnavailable" end
	if typeof(mapId) ~= "string" or (mapId ~= "ForgottenValley" and mapId ~= "HollowForest")
		or typeof(matchId) ~= "string" or matchId == "" then
		return false, "InvalidMatchIdentity"
	end
	if self._matches[matchId] ~= nil then return false, "ObjectivesAlreadyInitialized" end
	local loadedMap, loadedReason = self._mapLoader:GetLoadedMap(matchId)
	if loadedMap == nil then return false, loadedReason end
	local template, mapReason = self._mapLoader:GetTemplate(mapId)
	if template == nil then return false, mapReason end
	local definitionFolder = template:FindFirstChild("ObjectiveDefinitions")
	if definitionFolder == nil or not definitionFolder:IsA("Folder") then
		return false, "ObjectiveDefinitionsMissing"
	end

	local objectives = {}
	for _, definition in ipairs(definitionFolder:GetChildren()) do
		if not definition:IsA("Folder") and not definition:IsA("Configuration") then
			return false, "InvalidObjectiveDefinition"
		end
		local objectiveId = definition:GetAttribute("ObjectiveId")
		local name = definition:GetAttribute("Name")
		local description = definition:GetAttribute("Description") or ""
		local objectiveType = definition:GetAttribute("ObjectiveType")
		local requiredProgress = definition:GetAttribute("RequiredProgress")
		local requiredPlayers = definition:GetAttribute("RequiredPlayers") or 1
		local dependencies = parseDependencies(definition:GetAttribute("Dependencies"))
		local isFinalEscape = definition:GetAttribute("IsFinalEscape") == true

		if typeof(objectiveId) ~= "string" or objectiveId == "" or #objectiveId > 64
			or typeof(name) ~= "string" or name == "" or #name > 96
			or typeof(description) ~= "string" or #description > 512
			or not OBJECTIVE_TYPES[objectiveType]
			or not isFiniteNumber(requiredProgress) or requiredProgress <= 0
			or not isFiniteNumber(requiredPlayers) or requiredPlayers < 1 or requiredPlayers % 1 ~= 0
			or dependencies == nil or objectives[objectiveId] ~= nil then
			return false, "InvalidObjectiveDefinition"
		end
		objectives[objectiveId] = {
			ObjectiveId = objectiveId,
			MapId = mapId,
			Name = name,
			Description = description,
			ObjectiveType = objectiveType,
			State = if #dependencies == 0 then "Available" else "Locked",
			RequiredProgress = requiredProgress,
			CurrentProgress = 0,
			RequiredPlayers = requiredPlayers,
			Dependencies = dependencies,
			Contributors = {},
			ProcessedInteractionIds = {},
			ProcessedInteractionCounts = {},
			ProcessedInteractionCount = 0,
			ContributorCount = 0,
			RemainingDependencyCount = #dependencies,
			IsFinalEscape = isFinalEscape or objectiveType == "FinalEscape",
			CreatedAt = self:_now(),
			CompletedAt = nil,
			FailedAt = nil,
		}
	end
	if next(objectives) == nil then return false, "NoObjectivesDefined" end

	local dependents = {}
	for objectiveId in pairs(objectives) do
		dependents[objectiveId] = {}
	end
	for objectiveId, objective in pairs(objectives) do
		for _, dependencyId in ipairs(objective.Dependencies) do
			if dependencyId == objectiveId or objectives[dependencyId] == nil then
				return false, "InvalidObjectiveDependency"
			end
			table.insert(dependents[dependencyId], objectiveId)
		end
	end
	for _, dependentIds in pairs(dependents) do
		table.sort(dependentIds)
	end

	local visiting = {}
	local visited = {}
	local function visit(objectiveId: string): boolean
		if visiting[objectiveId] then return false end
		if visited[objectiveId] then return true end
		visiting[objectiveId] = true
		for _, dependencyId in ipairs(objectives[objectiveId].Dependencies) do
			if not visit(dependencyId) then return false end
		end
		visiting[objectiveId] = nil
		visited[objectiveId] = true
		return true
	end
	for objectiveId in pairs(objectives) do
		if not visit(objectiveId) then return false, "ObjectiveDependencyCycle" end
	end

	self._matches[matchId] = {
		MatchId = matchId,
		MapId = mapId,
		Objectives = objectives,
		Dependents = dependents,
		RosterUserIds = {},
		FinalEscapeComplete = false,
	}
	return true, nil
end

function ObjectiveService:SetRoster(matchId: string, userIds: {number})
	local match, reason = self:_getMatch(matchId)
	if match == nil then return false, reason end
	local roster = {}
	local seen = {}
	for _, userId in ipairs(userIds) do
		if typeof(userId) ~= "number" or userId <= 0 or userId % 1 ~= 0 or seen[userId] then
			return false, "InvalidRoster"
		end
		seen[userId] = true
		roster[userId] = true
	end
	match.RosterUserIds = roster
	return true, nil
end

function ObjectiveService:UpdateProgress(player: any, objectiveId: string, amount: number, interactionId: string, matchId: string)
	if not PerformanceDiagnostics.Enabled then
		return self:_updateProgress(player, objectiveId, amount, interactionId, matchId)
	end
	return PerformanceDiagnostics.Measure("ObjectiveService.UpdateProgress", function()
		return self:_updateProgress(player, objectiveId, amount, interactionId, matchId)
	end)
end

function ObjectiveService:_updateProgress(player: any, objectiveId: string, amount: number, interactionId: string, matchId: string)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return false, nil, "InvalidPlayer"
	end
	if typeof(objectiveId) ~= "string" or typeof(interactionId) ~= "string"
		or interactionId == "" or #interactionId > 128
		or not isFiniteNumber(amount) or amount <= 0 then
		return false, nil, "InvalidProgress"
	end
	local match, reason = self:_getMatch(matchId)
	if match == nil then return false, nil, reason end
	if match.RosterUserIds[player.UserId] ~= true then return false, nil, "PlayerNotEligible" end
	local objective = match.Objectives[objectiveId]
	if objective == nil then return false, nil, "ObjectiveNotFound" end
	if objective.State ~= "Available" and objective.State ~= "InProgress" then
		return false, nil, "ObjectiveNotActive"
	end
	local authorizedRole = if objective.ObjectiveType == "Threat" then self._roles:IsThreat(player) else self._roles:IsSurvivor(player)
	if not authorizedRole then return false, nil, "RoleNotAuthorized" end
	local playerInteractions = objective.ProcessedInteractionIds[player.UserId]
	if playerInteractions ~= nil and playerInteractions[interactionId] then
		return false, safeCopy(objective), "DuplicateInteraction"
	end
	local playerInteractionCount = objective.ProcessedInteractionCounts[player.UserId] or 0
	if playerInteractionCount >= MAX_INTERACTIONS_PER_PLAYER
		or objective.ProcessedInteractionCount >= MAX_INTERACTIONS_PER_OBJECTIVE then
		return false, safeCopy(objective), "InteractionLedgerFull"
	end

	if playerInteractions == nil then
		playerInteractions = {}
		objective.ProcessedInteractionIds[player.UserId] = playerInteractions
	end
	playerInteractions[interactionId] = true
	objective.ProcessedInteractionCounts[player.UserId] = playerInteractionCount + 1
	objective.ProcessedInteractionCount += 1
	if objective.Contributors[player.UserId] ~= true then
		objective.Contributors[player.UserId] = true
		objective.ContributorCount += 1
	end
	if PerformanceDiagnostics.Enabled then
		PerformanceDiagnostics.Increment("ObjectiveService.AcceptedInteractions")
	end
	if objective.State == "Available" then objective.State = "InProgress" end
	objective.CurrentProgress = math.min(
		objective.RequiredProgress,
		objective.CurrentProgress + amount
	)

	if objective.CurrentProgress >= objective.RequiredProgress
		and objective.ContributorCount >= objective.RequiredPlayers then
		objective.State = "Completed"
		objective.CompletedAt = self:_now()
		if objective.IsFinalEscape then match.FinalEscapeComplete = true end
		self.ObjectiveChanged:Fire("Completed", matchId, safeCopy(objective))
		self:_unlockDependents(match, objectiveId)
	else
		self.ObjectiveChanged:Fire("ProgressUpdated", matchId, safeCopy(objective))
	end
	return true, safeCopy(objective), nil
end

function ObjectiveService:CompleteObjective(matchId: string, objectiveId: string)
	local match, reason = self:_getMatch(matchId)
	if match == nil then return false, nil, reason end
	local objective = match.Objectives[objectiveId]
	if objective == nil then return false, nil, "ObjectiveNotFound" end
	if objective.State == "Completed" then return true, safeCopy(objective), nil end
	if objective.State ~= "InProgress" or objective.CurrentProgress < objective.RequiredProgress then
		return false, nil, "ObjectiveRequirementsNotMet"
	end
	if objective.ContributorCount < objective.RequiredPlayers then return false, nil, "RequiredPlayersMissing" end
	objective.State = "Completed"
	objective.CompletedAt = self:_now()
	if objective.IsFinalEscape then match.FinalEscapeComplete = true end
	self.ObjectiveChanged:Fire("Completed", matchId, safeCopy(objective))
	self:_unlockDependents(match, objectiveId)
	return true, safeCopy(objective), nil
end

function ObjectiveService:FailObjective(matchId: string, objectiveId: string, reasonCode: string)
	local match, reason = self:_getMatch(matchId)
	if match == nil then return false, nil, reason end
	local objective = match.Objectives[objectiveId]
	if objective == nil then return false, nil, "ObjectiveNotFound" end
	if objective.State == "Completed" or objective.State == "Failed" then
		return false, nil, "ObjectiveAlreadyTerminal"
	end
	local allowedReasons = {
		ThreatInterference = true,
		PhaseExpired = true,
		MatchCancelled = true,
		DependencyFailed = true,
	}
	if allowedReasons[reasonCode] ~= true then return false, nil, "InvalidFailureReason" end
	objective.State = "Failed"
	objective.FailedAt = self:_now()
	objective.FailureReason = reasonCode
	self.ObjectiveChanged:Fire("Failed", matchId, safeCopy(objective))
	return true, safeCopy(objective), nil
end

function ObjectiveService:GetObjectiveSnapshot(matchId: string, objectiveId: string)
	local match, reason = self:_getMatch(matchId)
	if match == nil then return nil, reason end
	local objective = match.Objectives[objectiveId]
	if objective == nil then return nil, "ObjectiveNotFound" end
	return safeCopy(objective), nil
end

function ObjectiveService:GetAllObjectiveSnapshots(matchId: string)
	local match, reason = self:_getMatch(matchId)
	if match == nil then return nil, reason end
	local result = {}
	for _, objective in pairs(match.Objectives) do
		table.insert(result, safeCopy(objective))
	end
	table.sort(result, function(a, b) return a.ObjectiveId < b.ObjectiveId end)
	return result, nil
end

function ObjectiveService:GetOutcomeSnapshot(matchId: string)
	local match, reason = self:_getMatch(matchId)
	if match == nil then return nil, reason end
	return {
		SurvivorEscapeComplete = match.FinalEscapeComplete,
	}, nil
end

function ObjectiveService:ClearObjectives(matchId: string)
	self._matches[matchId] = nil
	return true, nil
end

function ObjectiveService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	table.clear(self._matches)
	self.ObjectiveChanged:Destroy()
	return true
end

return ObjectiveService

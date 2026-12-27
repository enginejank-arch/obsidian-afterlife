--!strict
-- RUINED_SEASON | ObjectiveInteractionService
-- Server-authored ProximityPrompt adapter. The client supplies no progress,
-- item count, target Instance, completion state or operation identifier.
-- Server derives the objective from a tagged marker and validates match,
-- role, phase, version, distance, line of sight and rate limit.

local ObjectiveInteractionService = {}
ObjectiveInteractionService.__index = ObjectiveInteractionService

local MAX_DISTANCE = 10
local COOLDOWN_SECONDS = 1.0

local function exactRole(roleService: any, player: Player, matchId: string, role: string): boolean
	local assignments = roleService:GetAssignments(matchId)
	local assignment = assignments and assignments[player.UserId]
	return assignment ~= nil and assignment.Role == role
end

local function getRoot(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root ~= nil and root:IsA("BasePart") then return root end
	return nil
end

function ObjectiveInteractionService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil and dependencies.RoleService ~= nil, "RoleDependenciesRequired")
	assert(dependencies.MapLoader ~= nil and dependencies.ObjectiveService ~= nil, "ObjectiveDependenciesRequired")
	assert(dependencies.Workspace ~= nil and dependencies.HttpService ~= nil, "WorldDependenciesRequired")
	assert(typeof(dependencies.IsLiveMatch) == "function", "LiveMatchValidatorRequired")
	local self = setmetatable({}, ObjectiveInteractionService)
	self._players = dependencies.Players
	self._roles = dependencies.RoleService
	self._mapLoader = dependencies.MapLoader
	self._objectives = dependencies.ObjectiveService
	self._workspace = dependencies.Workspace
	self._http = dependencies.HttpService
	self._isLiveMatch = dependencies.IsLiveMatch
	self._clock = dependencies.Clock or os.clock
	self._matches = {}
	self._destroyed = false
	return self
end

function ObjectiveInteractionService:InitializeMatch(matchId: string)
	if self._destroyed then return false, "ServiceUnavailable" end
	if typeof(matchId) ~= "string" or #matchId < 1 or #matchId > 64
		or string.match(matchId, "^[%w%-]+$") == nil then return false, "InvalidMatchId" end
	if self._matches[matchId] ~= nil then return false, "AlreadyInitialized" end
	local context, contextReason = self._mapLoader:GetMapContext(matchId)
	if context == nil then return false, contextReason end
	if self._isLiveMatch(matchId, context.MapVersion) ~= true then return false, "MatchNotLive" end
	local markers = context.Model and context.Model:FindFirstChild("ObjectiveMarkers")
	if markers == nil or not markers:IsA("Folder") then return false, "ObjectiveMarkersMissing" end
	local state = { Prompts = {}, Connections = {}, LastUse = {} }
	self._matches[matchId] = state
	for _, marker in ipairs(markers:GetChildren()) do
		if not marker:IsA("BasePart") then continue end
		local objectiveId = marker:GetAttribute("ObjectiveId")
		if typeof(objectiveId) ~= "string" or #objectiveId < 1 or #objectiveId > 64 then
			self:ClearMatch(matchId)
			return false, "InvalidObjectiveMarker"
		end
		local objective, objectiveReason = self._objectives:GetObjectiveSnapshot(matchId, objectiveId)
		if objective == nil or objective.MapVersion ~= context.MapVersion then
			self:ClearMatch(matchId)
			return false, objectiveReason or "ObjectiveMarkerContextMismatch"
		end
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "RUINED_SEASON_OBJECTIVE_PROMPT"
		prompt.ActionText = "Interact"
		prompt.ObjectText = objective.Name
		prompt.HoldDuration = 1.25
		prompt.MaxActivationDistance = 8
		prompt.RequiresLineOfSight = true
		prompt.Parent = marker
		table.insert(state.Prompts, prompt)
		local connection = prompt.Triggered:Connect(function(player)
			self:_handleInteraction(matchId, context, marker, objectiveId, player)
		end)
		table.insert(state.Connections, connection)
	end
	if #state.Prompts == 0 then self:ClearMatch(matchId) return false, "NoObjectiveMarkers" end
	return true, nil
end

function ObjectiveInteractionService:_handleInteraction(matchId: string, context: any, marker: BasePart, objectiveId: string, player: Player)
	if self._destroyed or typeof(player) ~= "Instance" or not player:IsA("Player")
		or player.Parent ~= self._players then return end
	if self._isLiveMatch(matchId, context.MapVersion) ~= true then return end
	if not exactRole(self._roles, player, matchId, "Survivor") then return end
	local root = getRoot(player)
	if root == nil then return end
	local distance = (root.Position - marker.Position).Magnitude
	if distance > MAX_DISTANCE then return end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character, marker }
	params.IgnoreWater = false
	local direction = marker.Position - root.Position
	if direction.Magnitude > 0.05 then
		local obstruction = self._workspace:Raycast(root.Position, direction, params)
		if obstruction ~= nil and (obstruction.Position - marker.Position).Magnitude > 2 then return end
	end

	local state = self._matches[matchId]
	if state == nil then return end
	local byUser = state.LastUse[player.UserId]
	if byUser == nil then
		byUser = {}
		state.LastUse[player.UserId] = byUser
	end
	local now = self._clock()
	if typeof(byUser[objectiveId]) == "number" and now - byUser[objectiveId] < COOLDOWN_SECONDS then return end

	local objective = self._objectives:GetObjectiveSnapshot(matchId, objectiveId)
	if objective == nil or objective.MapId ~= context.MapId
		or objective.MapVersion ~= context.MapVersion
		or (objective.State ~= "Available" and objective.State ~= "InProgress") then return end

	local interactionId = self._http:GenerateGUID(false)
	byUser[objectiveId] = now
	self._objectives:UpdateProgress(player, objectiveId, 1, interactionId, matchId)
end

function ObjectiveInteractionService:ClearMatch(matchId: string)
	local state = self._matches[matchId]
	self._matches[matchId] = nil
	if state == nil then return true, nil end
	for _, connection in ipairs(state.Connections) do
		if connection.Connected then connection:Disconnect() end
	end
	for _, prompt in ipairs(state.Prompts) do
		if prompt.Parent ~= nil then prompt:Destroy() end
	end
	table.clear(state.LastUse)
	return true, nil
end

function ObjectiveInteractionService:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	local ids = {}
	for matchId in pairs(self._matches) do table.insert(ids, matchId) end
	for _, matchId in ipairs(ids) do self:ClearMatch(matchId) end
	return true
end

return ObjectiveInteractionService

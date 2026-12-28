--!strict
-- RUINED_SEASON | ObjectiveInteractionService
-- Studio-only greybox interaction adapter. Client input expresses only a prompt
-- activation; the server resolves the objective, validates state/role/range and
-- derives the progress operation. Replace with the approved item-aware adapter
-- before production; this module intentionally cannot run outside Studio.

local ObjectiveInteractionService = {}
ObjectiveInteractionService.__index = ObjectiveInteractionService

local ACTIVE_PHASES = table.freeze({
	Active = true,
	Escalation = true,
	FinalObjective = true,
})

local GREYBOX_PROGRESS_PER_INTERACTION = 1
local GREYBOX_HOLD_DURATION = 1.25
local GREYBOX_MAX_DISTANCE = 10
local GREYBOX_PLAYER_COOLDOWN = 0.5

local function isPlayer(players: Players, player: any): boolean
	return typeof(player) == "Instance"
		and player:IsA("Player")
		and player.Parent == players
end

function ObjectiveInteractionService.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil, "PlayersRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	assert(dependencies.Workspace ~= nil, "WorkspaceRequired")
	assert(dependencies.ObjectiveService ~= nil, "ObjectiveServiceRequired")
	assert(dependencies.RoleService ~= nil, "RoleServiceRequired")
	assert(dependencies.AllowGreybox == true, "GreyboxInteractionServiceStudioOnly")

	local self = setmetatable({}, ObjectiveInteractionService)
	self._players = dependencies.Players
	self._http = dependencies.HttpService
	self._workspace = dependencies.Workspace
	self._objectives = dependencies.ObjectiveService
	self._roles = dependencies.RoleService
	self._logger = dependencies.Logger
	self._matchId = nil
	self._mapModel = nil
	self._phase = "Lobby"
	self._prompts = {}
	self._connections = {}
	self._lastInteractionAt = {}
	self._destroyed = false
	return self
end

function ObjectiveInteractionService:_log(eventName: string, details: any?)
	if typeof(self._logger) == "function" then
		task.defer(function()
			pcall(self._logger, eventName, details)
		end)
	end
end

function ObjectiveInteractionService:Refresh()
	if self._destroyed or self._matchId == nil then return end
	local phaseActive = ACTIVE_PHASES[self._phase] == true
	for _, entry in ipairs(self._prompts) do
		local objective, reason = self._objectives:GetObjectiveSnapshot(self._matchId, entry.ObjectiveId)
		entry.Prompt.Enabled = phaseActive
			and objective ~= nil
			and (objective.State == "Available" or objective.State == "InProgress")
		if reason ~= nil and reason ~= "ObjectiveNotFound" then
			self:_log("ObjectivePromptRefreshFailed", reason)
		end
	end
end

function ObjectiveInteractionService:SetPhase(phase: string)
	if self._destroyed then return false, "ServiceUnavailable" end
	self._phase = phase
	self:Refresh()
	return true, nil
end

function ObjectiveInteractionService:_handle(player: any, entry: any)
	if self._destroyed or self._matchId == nil or self._mapModel == nil then return end
	if not isPlayer(self._players, player) then return end
	if ACTIVE_PHASES[self._phase] ~= true or not self._roles:IsSurvivor(player) then return end
	if entry.Marker.Parent == nil or not entry.Marker:IsDescendantOf(self._mapModel)
		or entry.Prompt.Parent ~= entry.Marker or not entry.Prompt.Enabled then
		return
	end

	local character = player.Character
	if character == nil then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
		return
	end
	local offset = entry.Marker.Position - root.Position
	if offset.Magnitude > entry.Prompt.MaxActivationDistance + 1 then return end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { character }
	raycastParams.IgnoreWater = true
	local lineOfSight = self._workspace:Raycast(root.Position, offset, raycastParams)
	if lineOfSight == nil or lineOfSight.Instance ~= entry.Marker then return end

	local now = os.clock()
	local lastAt = self._lastInteractionAt[player.UserId] or 0
	if now - lastAt < GREYBOX_PLAYER_COOLDOWN then return end
	self._lastInteractionAt[player.UserId] = now

	local ok, success, _, reason = pcall(function()
		return self._objectives:UpdateProgress(
			player,
			entry.ObjectiveId,
			GREYBOX_PROGRESS_PER_INTERACTION,
			self._http:GenerateGUID(false),
			self._matchId
		)
	end)
	if not ok or success ~= true then
		self:_log("ObjectiveInteractionRejected", reason or "ObjectiveUpdateFailed")
	end
	self:Refresh()
end

function ObjectiveInteractionService:BindMatch(matchId: string, mapModel: Model)
	if self._destroyed then return false, "ServiceUnavailable" end
	if self._matchId ~= nil then return false, "AlreadyBound" end
	if typeof(matchId) ~= "string" or matchId == "" or typeof(mapModel) ~= "Instance"
		or not mapModel:IsA("Model") then
		return false, "InvalidMatchBinding"
	end

	local markerFolder = mapModel:FindFirstChild("ObjectiveInteractionMarkers")
	if markerFolder == nil or not markerFolder:IsA("Folder") then
		return false, "ObjectiveInteractionMarkersMissing"
	end

	local markers = {}
	for _, child in ipairs(markerFolder:GetChildren()) do
		if not child:IsA("BasePart") then return false, "InvalidObjectiveInteractionMarker" end
		local objectiveId = child:GetAttribute("ObjectiveId")
		if typeof(objectiveId) ~= "string" or objectiveId == "" then
			return false, "ObjectiveMarkerIdentityMissing"
		end
		local objective, reason = self._objectives:GetObjectiveSnapshot(matchId, objectiveId)
		if objective == nil then return false, reason or "ObjectiveMarkerNotInGraph" end
		table.insert(markers, { Marker = child, ObjectiveId = objectiveId, Name = objective.Name })
	end
	if #markers == 0 then return false, "NoObjectiveInteractionMarkers" end

	self._matchId = matchId
	self._mapModel = mapModel
	self._phase = "Lobby"
	local bindOk = pcall(function()
		for _, markerData in ipairs(markers) do
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "RUINED_SEASON_OBJECTIVE_PROMPT"
			prompt.ActionText = "Interact"
			prompt.ObjectText = markerData.Name
			prompt.HoldDuration = GREYBOX_HOLD_DURATION
			prompt.MaxActivationDistance = GREYBOX_MAX_DISTANCE
			prompt.RequiresLineOfSight = true
			prompt.Enabled = false
			prompt.Parent = markerData.Marker

			local entry = {
				Marker = markerData.Marker,
				ObjectiveId = markerData.ObjectiveId,
				Prompt = prompt,
				Connection = prompt.Triggered:Connect(function(player)
					self:_handle(player, {
						Marker = markerData.Marker,
						ObjectiveId = markerData.ObjectiveId,
						Prompt = prompt,
					})
				end),
			}
			table.insert(self._prompts, entry)
		end

		table.insert(self._connections, self._objectives.ObjectiveChanged.Event:Connect(function(_, changedMatchId)
			if changedMatchId == self._matchId then self:Refresh() end
		end))
	end)
	if not bindOk then
		self:UnbindMatch(matchId)
		return false, "ObjectiveInteractionBindingFailed"
	end
	self:Refresh()
	return true, nil
end

function ObjectiveInteractionService:UnbindMatch(matchId: string?)
	if self._matchId == nil then return true, nil end
	if matchId ~= nil and matchId ~= self._matchId then return false, "MatchIdMismatch" end
	for _, entry in ipairs(self._prompts) do
		if entry.Connection then entry.Connection:Disconnect() end
		if entry.Prompt.Parent ~= nil then entry.Prompt:Destroy() end
	end
	for _, connection in ipairs(self._connections) do connection:Disconnect() end
	table.clear(self._prompts)
	table.clear(self._connections)
	table.clear(self._lastInteractionAt)
	self._matchId = nil
	self._mapModel = nil
	self._phase = "Lobby"
	return true, nil
end

function ObjectiveInteractionService:Destroy()
	if self._destroyed then return true end
	self:UnbindMatch()
	self._destroyed = true
	return true
end

return ObjectiveInteractionService

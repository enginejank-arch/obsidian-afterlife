--!strict
-- RUINED_SEASON | EscapeCoordinator
-- Per-player extraction commit. Objective completion means extraction readiness,
-- never that a participant has escaped. Durable idempotency is delegated to
-- an injected EscapeRepository; this module fails closed without that adapter.

local EscapeCoordinator = {}
EscapeCoordinator.__index = EscapeCoordinator

local MAX_DISTANCE = 9

local function exactSurvivor(roleService: any, player: Player, matchId: string): boolean
	local assignments = roleService:GetAssignments(matchId)
	local assignment = assignments and assignments[player.UserId]
	return assignment ~= nil and assignment.Role == "Survivor"
end

function EscapeCoordinator.new(dependencies: any)
	assert(typeof(dependencies) == "table", "DependenciesRequired")
	assert(dependencies.Players ~= nil and dependencies.Workspace ~= nil, "WorldDependenciesRequired")
	assert(dependencies.RoleService ~= nil and dependencies.MapLoader ~= nil, "MatchDependenciesRequired")
	assert(dependencies.ObjectiveService ~= nil and dependencies.EscapeRepository ~= nil, "EscapePersistenceRequired")
	assert(typeof(dependencies.IsLiveMatch) == "function", "LiveMatchValidatorRequired")
	assert(dependencies.HttpService ~= nil, "HttpServiceRequired")
	local self = setmetatable({}, EscapeCoordinator)
	self._players = dependencies.Players
	self._workspace = dependencies.Workspace
	self._roles = dependencies.RoleService
	self._mapLoader = dependencies.MapLoader
	self._objectives = dependencies.ObjectiveService
	self._repository = dependencies.EscapeRepository
	self._isLiveMatch = dependencies.IsLiveMatch
	self._http = dependencies.HttpService
	self._destroyed = false
	self.EscapeChanged = Instance.new("BindableEvent")
	return self
end

function EscapeCoordinator:TryEscape(player: Player, matchId: string)
	if self._destroyed then return false, nil, "ServiceUnavailable" end
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= self._players then
		return false, nil, "InvalidPlayer"
	end
	if typeof(matchId) ~= "string" or #matchId < 1 or #matchId > 64
		or string.match(matchId, "^[%w%-]+$") == nil then return false, nil, "InvalidMatchId" end
	if not exactSurvivor(self._roles, player, matchId) then return false, nil, "SurvivorNotAuthorized" end

	local context, contextReason = self._mapLoader:GetMapContext(matchId)
	if context == nil then return false, nil, contextReason end
	if self._isLiveMatch(matchId, context.MapVersion) ~= true then return false, nil, "MatchNotLive" end
	if context.ExtractionMarker == nil or not context.ExtractionMarker:IsA("BasePart") then
		return false, nil, "ExtractionMarkerMissing"
	end

	local objectives, objectiveReason = self._objectives:GetAllObjectiveSnapshots(matchId)
	if objectives == nil then return false, nil, objectiveReason end
	local extractionReady = false
	for _, objective in ipairs(objectives) do
		if objective.ObjectiveType == "FinalEscape" then
			extractionReady = objective.State == "Completed"
			break
		end
	end
	if not extractionReady then return false, nil, "ExtractionNotReady" end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then return false, nil, "CharacterUnavailable" end
	local marker = context.ExtractionMarker
	if (root.Position - marker.Position).Magnitude > MAX_DISTANCE then return false, nil, "OutsideExtractionZone" end
	local direction = marker.Position - root.Position
	if direction.Magnitude > 0.05 then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { character, marker }
		local obstruction = self._workspace:Raycast(root.Position, direction, params)
		if obstruction ~= nil and (obstruction.Position - marker.Position).Magnitude > 2 then
			return false, nil, "ExtractionLineOfSightBlocked"
		end
	end

	local operationId = self._http:GenerateGUID(false)
	local ok, status, record, reason = pcall(function()
		return self._repository:CommitEscape({
			MatchId = matchId,
			UserId = player.UserId,
			MapId = context.MapId,
			MapVersion = context.MapVersion,
			OperationId = operationId,
		})
	end)
	if not ok then return false, nil, "EscapePersistenceUnavailable" end
	if status ~= "Committed" and status ~= "AlreadyCommitted" then
		return false, nil, reason or "EscapeCommitRejected"
	end
	player:SetAttribute("RuinedSeasonEscapedMatchId", matchId)
	local snapshot = {
		MatchId = matchId, UserId = player.UserId, MapId = context.MapId,
		MapVersion = context.MapVersion, Status = status,
		EscapedAt = record and record.EscapedAt or nil,
	}
	self.EscapeChanged:Fire(snapshot)
	return true, snapshot, nil
end

function EscapeCoordinator:Destroy()
	if self._destroyed then return true end
	self._destroyed = true
	self.EscapeChanged:Destroy()
	return true
end

return EscapeCoordinator
